#!/usr/bin/env python3
"""Ukur pemakaian token sesi Claude Code di komputer ini, per peran workflow-kit.

  python scripts/usage-report.py [--hari 7] [--mulai YYYY-MM-DD] [--sampai YYYY-MM-DD] [--proyek REGEX] [--rinci 10]

Membaca transkrip di ~/.claude/projects (atau $CLAUDE_CONFIG_DIR/projects) dan hanya mencetak angka: isi percakapan,
prompt, dan nama berkas tidak pernah ditampilkan. Tidak mengubah apa pun. Tanpa paket tambahan (Python 3.8+).

Satuan "unit" = setara token input: input 1, tulis cache 1 jam 2 (5 menit 1,25), baca cache 0,1, keluaran 5. Harga antar model
tidak dibedakan. Cocok untuk membandingkan dua periode (mis. sebelum dan sesudah upgrade kit), bukan untuk tagihan.
"""
import argparse
import collections
import datetime as dt
import glob
import json
import os
import re
import statistics as st
import sys

PERAN = (
    ("Lead", r"Peran:\s*Lead|\bkamu (?:adalah )?lead\b|Lead #\d"),
    ("Dev", r"Peran:\s*Developer|\bkamu (?:adalah )?developer\b"),
    ("QA", r"Peran:\s*QA|\bkamu (?:adalah )?QA\b"),
    ("Arsitek", r"\bkamu (?:adalah )?arsitek\b|Peran:\s*Arsitek"),
)
DINGIN_MENIT = 60


def peran_dari(teks):
    """Peran yang disebut paling awal di prompt pembuka."""
    temu = [(m.start(), nama) for nama, pola in PERAN for m in [re.search(pola, teks, re.I)] if m]
    return min(temu)[1] if temu else "lain"


def teks_prompt(isi):
    if isinstance(isi, str):
        t = isi
    else:
        if any(isinstance(b, dict) and b.get("type") == "tool_result" for b in isi or []):
            return None
        t = "\n".join(b.get("text", "") for b in isi or [] if isinstance(b, dict))
    return re.sub(r"<(system-reminder|ide_[a-z_]+)>.*?</\1>", "", t, flags=re.S).strip()


def panjang(isi):
    if isinstance(isi, str):
        return len(isi)
    return sum(len(b.get("text", "")) for b in isi or [] if isinstance(b, dict))


def waktu(s):
    return dt.datetime.fromisoformat(s.replace("Z", "+00:00"))


def konteks(u):
    return (u.get("input_tokens") or 0) + (u.get("cache_creation_input_tokens") or 0) + (u.get("cache_read_input_tokens") or 0)


def biaya(u):
    rinci = u.get("cache_creation") or {}
    j1, m5 = rinci.get("ephemeral_1h_input_tokens") or 0, rinci.get("ephemeral_5m_input_tokens") or 0
    if j1 + m5 == 0:
        m5 = u.get("cache_creation_input_tokens") or 0
    return {
        "input": u.get("input_tokens") or 0,
        "tulis cache": 2 * j1 + 1.25 * m5,
        "baca cache": 0.1 * (u.get("cache_read_input_tokens") or 0),
        "keluaran": 5 * (u.get("output_tokens") or 0),
    }


def baca_sesi(berkas, mulai, sampai):
    giliran, prompt, hasil, alat = {}, [], collections.Counter(), {}
    aturan = False
    with open(berkas, encoding="utf-8", errors="replace") as f:
        for baris in f:
            # '## Hemat token' = judul bagian di AGENTS.md; muncul bila berkas itu sampai ke konteks sesi.
            if not aturan and "## Hemat token" in baris:
                aturan = True
            if '"type":"user"' not in baris and '"type":"assistant"' not in baris:
                continue
            try:
                d = json.loads(baris)
            except ValueError:
                continue
            pesan, jenis = d.get("message") or {}, d.get("type")
            isi = pesan.get("content")
            if jenis == "user" and not d.get("isMeta"):
                if len(prompt) < 2:
                    t = teks_prompt(isi)
                    if t:
                        prompt.append(t[:6000])
                if isinstance(isi, list) and d.get("timestamp") and mulai <= waktu(d["timestamp"]) < sampai:
                    for b in isi:
                        if isinstance(b, dict) and b.get("type") == "tool_result":
                            n = panjang(b.get("content"))
                            hasil["total"] += n
                            if n > 12000:
                                hasil["besar"] += n
            elif jenis == "assistant" and pesan.get("usage") and d.get("timestamp") and pesan.get("model") != "<synthetic>":
                t = waktu(d["timestamp"])
                if mulai <= t < sampai:
                    giliran[pesan.get("id")] = (t, pesan["usage"])
    return sorted(giliran.values(), key=lambda x: x[0]), "\n".join(prompt), hasil, aturan


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser(description="Ukur pemakaian token sesi Claude Code per peran workflow-kit (hanya angka).")
    ap.add_argument("--hari", type=float, default=7, help="jumlah hari ke belakang (default 7)")
    ap.add_argument("--mulai", help="tanggal awal YYYY-MM-DD (menggantikan --hari)")
    ap.add_argument("--sampai", help="tanggal akhir YYYY-MM-DD, tidak termasuk hari itu (default sekarang)")
    ap.add_argument("--proyek", help="hanya sesi yang prompt pembukanya cocok dengan regex ini, mis. simantara")
    ap.add_argument("--rinci", type=int, default=10, help="jumlah sesi termahal yang ditampilkan (default 10)")
    ap.add_argument("--folder", help="folder transkrip (default ~/.claude/projects)")
    a = ap.parse_args()
    sampai = dt.datetime.fromisoformat(a.sampai).astimezone() if a.sampai else dt.datetime.now().astimezone()
    mulai = dt.datetime.fromisoformat(a.mulai).astimezone() if a.mulai else sampai - dt.timedelta(days=a.hari)
    akar = a.folder or os.path.join(os.environ.get("CLAUDE_CONFIG_DIR") or os.path.expanduser("~/.claude"), "projects")
    if not os.path.isdir(akar):
        sys.exit("GAGAL: folder transkrip tidak ditemukan: " + akar)

    sesi = []
    for berkas in glob.glob(os.path.join(akar, "*", "*.jsonl")):
        if os.path.getmtime(berkas) < mulai.timestamp():
            continue
        g, prompt, hasil, aturan = baca_sesi(berkas, mulai, sampai)
        if not g or (a.proyek and not re.search(a.proyek, prompt, re.I)):
            continue
        bagian, dingin, biaya_dingin, lalu = collections.Counter(), 0, 0, None
        for t, u in g:
            b = biaya(u)
            bagian.update(b)
            k = konteks(u)
            if lalu and (t - lalu[0]).total_seconds() > DINGIN_MENIT * 60 and (u.get("cache_read_input_tokens") or 0) < 0.5 * lalu[1]:
                dingin += 1
                biaya_dingin += b["tulis cache"]
            lalu = (t, k)
        sesi.append({
            "id": os.path.basename(berkas)[:8], "peran": peran_dari(prompt), "unit": sum(bagian.values()), "bagian": bagian, "giliran": len(g),
            "awal": konteks(g[0][1]), "maks": max(konteks(u) for _, u in g), "dingin": dingin, "biaya_dingin": biaya_dingin,
            "hasil": hasil, "aturan": aturan,
        })
    print("Periode {:%Y-%m-%d %H:%M} s.d. {:%Y-%m-%d %H:%M}{}".format(mulai, sampai, " | proyek: " + a.proyek if a.proyek else ""))
    if not sesi:
        print("Tidak ada sesi.")
        return
    total = sum(s["unit"] for s in sesi)
    bagian = sum((s["bagian"] for s in sesi), collections.Counter())
    print("Total {:.1f} juta unit dari {} sesi | {}".format(
        total / 1e6, len(sesi), ", ".join("{} {:.0%}".format(k, v / total) for k, v in bagian.most_common())))
    print()
    print("{:8} {:>5} {:>7} {:>10} {:>10} {:>10} {:>8} {:>8} {:>8} {:>8}".format(
        "Peran", "sesi", "% unit", "unit/sesi", "awal", "maks", "dingin", "% dingin", "AGENTS", "besar"))
    for nama in [p[0] for p in PERAN] + ["lain"]:
        s = [x for x in sesi if x["peran"] == nama]
        if not s:
            continue
        hasil = sum(x["hasil"]["total"] for x in s) or 1
        print("{:8} {:5} {:7.0%} {:>9.2f}j {:>9.0f}k {:>9.0f}k {:8} {:8.0%} {:>8} {:8.0%}".format(
            nama, len(s), sum(x["unit"] for x in s) / total, st.median(x["unit"] for x in s) / 1e6, st.median(x["awal"] for x in s) / 1e3,
            st.median(x["maks"] for x in s) / 1e3, sum(x["dingin"] for x in s), sum(x["biaya_dingin"] for x in s) / total,
            "{}/{}".format(sum(x["aturan"] for x in s), len(s)), sum(x["hasil"]["besar"] for x in s) / hasil))
    print()
    print("unit/sesi, awal, maks = median (j = juta unit, k = ribu token konteks). dingin = giliran setelah jeda > {} menit yang menulis".format(DINGIN_MENIT))
    print("ulang konteks; % dingin = porsinya dari total. AGENTS = sesi yang memuat bagian 'Hemat token'. besar = porsi hasil alat yang")
    print("datang dari keluaran > 12.000 karakter.")
    if a.rinci > 0:
        print()
        print("Sesi termahal:")
        for x in sorted(sesi, key=lambda x: -x["unit"])[:a.rinci]:
            print("  {} {:8} {:5.1%} giliran={:<4} awal={:.0f}k maks={:.0f}k dingin={} AGENTS={}".format(
                x["id"], x["peran"], x["unit"] / total, x["giliran"], x["awal"] / 1e3, x["maks"] / 1e3, x["dingin"], "ya" if x["aturan"] else "tidak"))


if __name__ == "__main__":
    main()
