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
      \fill-line {
        \lower #2.0 \fromproperty #'header:alternate
        \raise #0.7 \smaller \bold \mysubtitle
        \lower #2.0 \fromproperty #'header:composer
      }
    }
  }
}

bookTitleMarkup = \markup { }
oddHeaderMarkup = \markup { }
evenHeaderMarkup = \markup { }

% LilyPond 2.26 widened the default margins; restore the 2.24 values.
top-margin = 3\mm
bottom-margin = 6\mm
top-system-spacing.basic-distance = 1
top-markup-spacing.basic-distance = 0
left-margin = 6\mm
right-margin = 6\mm
inner-margin = 10\mm
outer-margin = 20\mm
binding-offset = 0\mm
