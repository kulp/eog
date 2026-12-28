#(set! paper-alist (cons '("eogsized" . (cons (* 127 mm) (* 199 mm))) paper-alist))
#(set-paper-size "eogsized")
indent        = 0\cm
%top-margin    = 1\cm
%bottom-margin = 1\cm
ragged-bottom = ##f
ragged-last-bottom = ##f
%annotate-spacing = ##t
page-count = 1
print-page-number = ##f
print-first-page-number = ##f

#(define-markup-command
    (mysubtitle layout props) ; params
    () ; param types
    (interpret-markup layout props
      (markup (#:concat ( "(" (chain-assoc-get 'header:meter props) ")")))
      ))

% As in paper.ily: LilyPond 2.26 changed \fill-line to distribute its glue
% evenly, pushing the composer off the right edge. Lay the row out
% explicitly instead: alternate at the left, composer flush right, and the
% subtitle centered on the full line width, as in 2.24.
#(define-markup-command
    (poet-sub-composer layout props poet sub composer)
    (markup? markup? markup?)
    (let* ((lw (ly:output-def-lookup layout 'line-width))
           (poet-st (interpret-markup layout props poet))
           (sub-st (interpret-markup layout props sub))
           (comp-st (interpret-markup layout props composer))
           (cw (interval-length (ly:stencil-extent comp-st X)))
           (sw (interval-length (ly:stencil-extent sub-st X))))
      (ly:stencil-add
        (ly:stencil-add
          (ly:stencil-translate poet-st (cons 0 -2.0))
          (ly:stencil-translate sub-st (cons (/ (- lw sw) 2) 0.7)))
        (ly:stencil-translate comp-st (cons (- lw cw)  -2.0)))))
scoreTitleMarkup = \markup {
  \override #'(baseline-skip . 3.5)
  \column {
    \override #'(baseline-skip . 3.5)
    \column {
      \fill-line {
        \huge \larger \larger \bold {
          \concat { "  " \fromproperty #'header:hymnnumber }
          \fromproperty #'header:tunename
          \null
        }
      }
      \poet-sub-composer
        \fromproperty #'header:alternate
        \smaller \bold \mysubtitle
        \fromproperty #'header:composer
    }
  }
}

bookTitleMarkup = \markup { }
oddHeaderMarkup = \markup { }
evenHeaderMarkup = \markup { }

% Set margins to accommodate differences between LilyPond 2.24 and 2.26.
% From https://lilypond.org/doc/v2.26/Documentation/changes/major-changes-in-lilypond
% there are slightly different values from the ones that pass `make check_book`.
top-margin = 3\mm       % 5\mm per docs
bottom-margin = 4\mm    % 6\mm per docs
top-system-spacing.basic-distance = 1
top-markup-spacing.basic-distance = 0
left-margin = 6\mm      % 10\mm per docs
right-margin = 6\mm     % 10\mm per docs
inner-margin = 10\mm
outer-margin = 20\mm
binding-offset = 0\mm
