\include "common/global.ily"
\paper {
  \include "common/paper.ily"
  ragged-bottom = ##t
  ragged-last-bottom = ##t
  \include "override/override-EOG052.ily"
  page-count = ##f
}

\header{
  %gospel
  hymnnumber = "52"
  title = "Hark! Hark! Hear the Glad Tidings"
  tunename = ""
  meter = "P. M."
  poet = "" % see https://hymnary.org/text/hark_hark_hear_the_blest_tidings
  composer = "German" % scant information at hymnary.org -- see https://hymnary.org/tune/hark_hark_hear_the_blest_tidings_33323
  tagline = ##f
}

% for fermata in MIDI
ta = { \tempo 4=70 }
tb = { \tempo 4=35 }


global = {
  \include "common/overrides.ily"
  \override Staff.TimeSignature.style = #'numbered
  \time 3/8
  \override Score.MetronomeMark.transparent = ##t % hide all fermata changes too
  \ta
  \key g \major
  \autoBeamOff
}

notesSoprano = {
\global
\relative c'' {

  % Spelled out from \changePitch \patternAA / \patternAB / ... : the 2.26
  % bar check misfires on repeated \changePitch calls over grace patterns,
  % so the pitches and rhythms the pattern imposes are written directly.
  b4 r8 | b4 r8 | b8 a8 b8 | d4 c8
  a4 r8 | a4 r8 | a8 g8 a8 | b4 r8
  b4 r8 | b4 \grace { b8 } r8 | b8 a8 b8 | d4 c8
  \grace { a16 } a8 gis8 a8 | d8 c8 a8 | g4 r8
  e'4 r8 | d4 r8 | c4 r8 | b4 r8
  \grace { b16 } a8 gis8 a8 | d8 c8 a8 | g4 r8

  \bar "|."

}
}

notesAlto = {
\global
\relative e' {

  g4 r8 | g4 r8 | g8 d8 g8 | b4 a8
  d,4 r8 | d4 r8 | d8 d8 fis8 | g4 r8
  g4 r8 | g4 \grace { g8 } r8 | g8 d8 g8 | b4 a8
  \grace { fis16 } fis8 eis8 fis8 | g8 d8 fis8 | g4 r8
  c4 r8 | b4 r8 | a4 r8 | g4 r8
  \grace { g16 } fis8 eis8 fis8 | fis8 d8 fis8 | g4 r8

}
}

notesTenor = {
\global
\relative a {

  d4 r8 | d4 r8 | d8 d8 d8 | d4 d8
  fis,4 r8 | fis4 r8 | fis8 e8 fis8 | g4 r8
  d'4 r8 | d4 \grace { d8 } r8 | d8 d8 d8 | d4 d8
  \grace { \tweak Stem.direction #DOWN d16 } d8 d8 d8 | b8 a8 c8 | b4 r8
  c4 r8 | d4 r8 | d4 r8 | d4 r8
  \grace { \tweak Stem.direction #DOWN d16 } d8 d8 d8 | a8 fis8 c'8 | b4 r8

}
}

notesBass = {
\global
\relative f {

  g4 r8 | g4 r8 | g8 fis8 g8 | fis4 d8
  d4 r8 | d4 r8 | d8 d8 d8 | g,4 r8
  g'4 r8 | g4 \grace { g8 } r8 | g8 fis8 g8 | fis4 d8
  \grace { \tweak Stem.direction #DOWN d16 } d8 d8 d8 | d8 d8 d8 | g,4 r8
  c4 r8 | g'4 r8 | fis4 r8 | g4 r8
  \grace { \tweak Stem.direction #DOWN g16 } d8 d8 d8 | d8 d8 d8 | g4 r8

}
}

wordsA = \lyricmode {
\set stanza = "1."

Hark! Hark! Hear the glad ti -- dings, \bar "."
Soon, soon, Je -- sus will come, %{HIDE>%} \set includeGraceNotes = ##t %{<HIDE%} \bar "."
Robed, robed, in hon -- or and glo -- ry, \bar "."
To gath -- er His ran -- somed ones home. \bar "."
Yes, yes, oh, yes, to gath -- er His ran -- somed ones home. \bar "."

}

wordsB = \lyricmode {
\set stanza = "2."

Joy, joy, sound it more loud -- ly,
Sing, sing, glo -- ry to God;
Soon, soon, Je -- sus is com -- ing,
Pub -- lish the ti -- dings a -- broad.
Yes, yes, oh, yes, pub -- lish the ti -- dings a -- broad.

}

wordsC = \lyricmode {
\set stanza = "3."

Now, now, thro’ a glass dark -- ly,
Shine, shine, vi -- sions to come;
Soon, soon, we shall be -- hold Him,
Cloud -- less and bright in our home.
Yes, yes, oh, yes, cloud -- less and bright in our home.

}

wordsD = \lyricmode {
\set stanza = "4."

Long, long, have we been wait -- ing,
Who, who, love His blest name;
Now, now, we are de -- light -- ing,
Je -- sus is near to pro -- claim.
Yes, yes, oh, yes, Je -- sus is near to pro -- claim.

}

wordsE = \lyricmode {
\set stanza = "5."

Still, still, rest on the prom -- ise,
Cling, cling, fast to His word;
Wait, wait, if He should %{HIDE>%} \set includeGraceNotes = ##t %{<HIDE%} tar -- ry,
We’ll pa -- tient -- ly wait for the Lord.
Yes, yes, oh, yes, we’ll pa -- tient -- ly wait for the Lord. %{HIDE>%} \set includeGraceNotes = ##f %{<HIDE%}

}

\score {
  \context ChoirStaff <<
    \context Staff = upper <<
      \set Staff.autoBeaming = ##f
      \set ChoirStaff.systemStartDelimiter = #'SystemStartBar
      \set ChoirStaff.printPartCombineTexts = ##f
      \partCombine #'(2 . 11) \notesSoprano \notesAlto
      \context NullVoice = sopranos { \voiceOne << \notesSoprano >> }
      \context Lyrics = one   \lyricsto sopranos \wordsA
      \context Lyrics = two   \lyricsto sopranos \wordsB
      \context Lyrics = three \lyricsto sopranos \wordsC
      \context Lyrics = four  \lyricsto sopranos \wordsD
      \context Lyrics = five  \lyricsto sopranos \wordsE
    >>
    \context Staff = men <<
      \set Staff.autoBeaming = ##f
      \clef bass
      \set ChoirStaff.printPartCombineTexts = ##f
      \partCombine #'(2 . 11) \notesTenor \notesBass
    >>
  >>
  \layout {
    \include "common/layout.ily"
  }
  #(cond ((ly:get-option 'eog-midi-permitted) #{ \midi{
    \include "common/midi.ily"
  } #}))
}

\version "2.22.0"  % necessary for upgrading to future LilyPond versions.

% vi:set et ts=2 sw=2 ai nocindent syntax=lilypond:
