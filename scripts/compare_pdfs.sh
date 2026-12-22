#!/bin/sh
# Compare two PDF documents page by page by rasterizing both at a modest
# resolution and counting differing pixels per page. This is meant for
# spotting layout drift between two builds of this book; small amounts of
# anti-aliasing noise are absorbed by the fuzz factor.
#
# Usage: compare_pdfs.sh OLD.pdf NEW.pdf [DPI] [FUZZ] [FLOOR]
#
#   DPI    rasterization resolution in dots per inch (default 100)
#   FUZZ   color distance treated as identical, a percentage (default 12%)
#   FLOOR  per-page differing-pixel percentage below which a page is called
#          identical (default 0.05)
#
# Per page the script reports the percentage of pixels that differ. The
# summary reports the pooled pixel difference, the number of pages called
# identical, and the worst page. The exit status is 1 when any page
# differs by at least FLOOR percent, so the script doubles as a gate.
set -eu

if [ $# -lt 2 ]; then
    echo "Usage: $0 OLD.pdf NEW.pdf [DPI] [FUZZ] [FLOOR]" >&2
    exit 2
fi

OLD=$1
NEW=$2
DPI=${3:-100}
FUZZ=${4:-12%}
FLOOR=${5:-0.05}

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

magick -quiet -density "$DPI" "$OLD" -colorspace Gray -alpha off "$TMP/old-%03d.png"
magick -quiet -density "$DPI" "$NEW" -colorspace Gray -alpha off "$TMP/new-%03d.png"

NO=$(ls "$TMP"/old-*.png | wc -l | tr -d ' ')
NN=$(ls "$TMP"/new-*.png | wc -l | tr -d ' ')
if [ "$NO" != "$NN" ]; then
    echo "Page counts differ: $NO vs $NN." >&2
    exit 1
fi

: > "$TMP/perpage.txt"
i=0
while [ "$i" -lt "$NO" ]; do
    idx=$(printf '%03d' "$i")
    ae=$(magick compare -metric AE -fuzz "$FUZZ" \
        "$TMP/old-$idx.png" "$TMP/new-$idx.png" null: 2>&1 || true)
    dims=$(identify -format '%w %h' "$TMP/old-$idx.png")
    echo "$i $dims $ae" >> "$TMP/perpage.txt"
    i=$((i + 1))
done

awk -v floor="$FLOOR" -v nopages="$NO" '
    {
        total = $2 * $3
        pct = ($4 / total) * 100
        diff += $4
        pix += total
        if (pct < floor) { same++ } else {
            worse++
            printf "page %d: %.4f%% of pixels differ (%d of %d)\n", $1 + 1, pct, $4, total
        }
        if (pct > worstpct) { worstpct = pct; worstpage = $1 }
    }
    END {
        printf "\nSummary over %d pages:\n", nopages
        printf "  pages called identical: %d\n", same
        printf "  pages differing:        %d\n", worse
        printf "  pooled pixel difference: %.4f%%\n", (pix ? (diff / pix) * 100 : 0)
        printf "  worst page:             %d (%.4f%%)\n", worstpage + 1, worstpct
        exit (worse > 0)
    }
' "$TMP/perpage.txt"