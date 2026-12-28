% Shared by the bespoke verse markups in EOG074, EOG154, and EOG223,
% whose third-verse row pairs a tune note in a fixed-width box with a
% verse column. LilyPond 2.26 changed \fill-line to distribute its glue
% evenly, which shifted the verse column right; this command places the
% left block with its extent starting at the line's left edge (as
% fill-line did, compensating for hcenter-in centering its extent on the
% origin) and centers the verse on the full line width instead.
#(define-markup-command
    (verse-and-note layout props left right)
    (markup? markup?)
    (let* ((lw (ly:output-def-lookup layout 'line-width))
           (left-st (interpret-markup layout props left))
           (right-st (interpret-markup layout props right))
           (rw (interval-length (ly:stencil-extent right-st X))))
      (ly:stencil-add
          (ly:stencil-translate left-st
                                (cons (- (car (ly:stencil-extent left-st X))) 0))
          (ly:stencil-translate right-st
                                (cons (/ (- lw rw) 2) 0)))))
