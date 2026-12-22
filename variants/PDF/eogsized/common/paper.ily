#(set! paper-alist (cons '("eogsized" . (cons (* 127 mm) (* 199 mm))) paper-alist))
#(set-paper-size "eogsized")
indent        = 0\cm
%top-margin    = 1\cm
%bottom-margin = 1\cm
ragged-bottom = ##f
ragged-last-bottom = ##f
%annotate-spacing = ##t
print-page-number = ##f
print-first-page-number = ##f

#(define-markup-command
    (mysubtitle layout props) ; params
    () ; param types
    (interpret-markup layout props
     (let ((tune (chain-assoc-get 'header:tunename props))
           (meter (chain-assoc-get 'header:meter props)))
      (if (string-null? tune)
       (if (string-null? meter)
        (markup "")
        (markup (#:concat ( "(" meter ")")))
       )
       (if (string-null? meter)
         (markup (#:concat ( "(" tune ".)")))
         (markup (#:concat ( "(" tune ". " meter ")")))
         )
       ))))

#(define-markup-command
    (mytitle layout props) ; params
    () ; param types
    (interpret-markup layout props
     (let ((title    (chain-assoc-get 'header:title       props))
           (markedup (chain-assoc-get 'header:markuptitle props)))
      (if (boolean? markedup)
       (markup title)
       (markup markedup)
       ))))

scoreTitleMarkup = \markup {
  \override #'(baseline-skip . 3.5)
  \column {
    \override #'(baseline-skip . 3.5)
    \column {
      \fill-line {
        \huge \larger \larger \bold {
          \concat { "  " \fromproperty #'header:hymnnumber }
          \mytitle
          \null
        }
      }
      \fill-line {
        \lower #2.0 \fromproperty #'header:poet
        \raise #0.7 \smaller \bold \mysubtitle
        \lower #2.0 \fromproperty #'header:composer
      }
    }
  }
}

bookTitleMarkup = \markup { }
oddHeaderMarkup = \markup { }
evenHeaderMarkup = \markup
\fill-line {
  \unless \on-first-page-of-part \lower #3.5 \huge \larger \larger \bold \fromproperty #'header:title
}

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
