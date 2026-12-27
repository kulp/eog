% The star marks in EOG083 are a drawn polygon, not a font glyph: the
% Debian forky build of LilyPond 2.26 has an empty font alist (every
% font-family override is fatal), 2.24 and 2.26 disagree on which font
% property selects a face, and no shared font-independent encoding
% existed, so the star is encoded geometrically and identically in both
% versions. Included from each variant's global.ily.
starPolygon = \markup { \polygon #'((0.0 . 0.5) (0.1123 . 0.1545) (0.4755 . 0.1545) (0.1817 . -0.059) (0.2939 . -0.4045) (0.0 . -0.191) (-0.2939 . -0.4045) (-0.1817 . -0.059) (-0.4755 . 0.1545) (-0.1123 . 0.1545)) }
#(define-markup-command (starMark layout props) ()
   (interpret-markup layout props starPolygon))
