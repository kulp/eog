This project maintains [Lilypond] source files for the hymns in the Echoes of
Grace hymnbook published by [Bible Truth Publishers]. From these source files
are derived sheet music PDFs and audio files, which are [hosted] online for use
by anyone. Printed hymnbooks in several formats are also available for [order].

All copyright is expressly disclaimed by the maintainer. Individual hymn
tunes may be subject to copyright, and efforts have been made not to
infringe upon such.

Soli Deo gloria!

Darren Kulp (darren@kulp.ch)

[Bible Truth Publishers]: https://bibletruthpublishers.com
[hosted]: http://purl.org/echoesofgrace/
[order]: http://purl.org/echoesofgrace/order
[Lilypond]: https://lilypond.org

## Building with LilyPond 2.24 or 2.26

The book builds under two LilyPond generations, each carried by its own
branch: `podman-containerfile` uses LilyPond 2.24.1 and `lilypond-2.26`
uses LilyPond 2.26.0. Run `scripts/build_with_lilypond.sh VERSION`, with
VERSION either `2.24` or `2.26`, from a clean tree to check out the
matching branch and build the image tagged
`localhost/eog-build:lilypond-VERSION`. Equivalently, check the branch out
yourself and run `podman build` there. The 2.26 branch preserves the 2.24
page count and page-tree structure of `toplevel.pdf`, but its system
placement drifts from 2.24; `scripts/compare_pdfs.sh` on the
`compare-pdf` branch measures that drift.
