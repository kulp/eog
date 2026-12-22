#!/bin/sh
# Generate the dataset for the mismatch-page viewer: per-page difference
# statistics for every page the comparison flags, plus A and B renders of
# those pages at a modest resolution. The dataset is written to OUTDIR and
# is deliberately not committed; the viewer reads it at serve time.
#
# Usage: gen_diff_dataset.sh A.pdf B.pdf OUTDIR [DPI] [FUZZ] [FLOOR]
#
# The statistics come straight from compare_pdfs.sh, so the page list here
# is exactly the comparison's differing-page list at FLOOR.
set -eu

if [ $# -lt 3 ]; then
    echo "Usage: $0 A.pdf B.pdf OUTDIR [DPI] [FUZZ] [FLOOR]" >&2
    exit 2
fi

A=$1
B=$2
OUT=$3
DPI=${4:-100}
FUZZ=${5:-12%}
FLOOR=${6:-8}

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$OUT"

# Whole-document renders first; copying the flagged pages out of them is
# much cheaper than rendering each page twice.
magick -quiet -density "$DPI" "$A" -colorspace Gray -alpha off "$TMP/a-%03d.png"
magick -quiet -density "$DPI" "$B" -colorspace Gray -alpha off "$TMP/b-%03d.png"

sh "$HERE/compare_pdfs.sh" "$A" "$B" "$DPI" "$FUZZ" "$FLOOR" > "$TMP/cmp.out" 2>/dev/null || true

grep -o '^page [0-9]*: [0-9.]*% of pixels differ ([0-9]* of [0-9]*)' "$TMP/cmp.out" |
sed 's/^page \([0-9]*\): \([0-9.]*\)% of pixels differ (\([0-9]*\) of \([0-9]*\))/\1 \2 \3 \4/' > "$TMP/pages.txt"

: > "$OUT/dataset.json"
{
    printf '{\n  "dpi": %s,\n  "fuzz": "%s",\n  "floor": %s,\n  "pages": [\n' \
        "$DPI" "$FUZZ" "$FLOOR"
    first=1
    while read -r num pct ae total; do
        idx=$(printf '%03d' "$num")
        cp "$TMP/a-$idx.png" "$OUT/$idx-a.png"
        cp "$TMP/b-$idx.png" "$OUT/$idx-b.png"
        if [ "$first" -eq 1 ]; then first=0; else printf ',\n'; fi
        printf '    {"page": %d, "pct": %s, "ae": %d, "total": %d, "a": "%s-a.png", "b": "%s-b.png"}' \
            "$num" "$pct" "$ae" "$total" "$idx" "$idx"
    done < "$TMP/pages.txt"
    printf '\n  ]\n}\n'
} >> "$OUT/dataset.json"

echo "Wrote $(wc -l < "$TMP/pages.txt" | tr -d ' ') pages to $OUT"