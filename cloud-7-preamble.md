# Instructions for AI agents composing in cloud-7

These instructions apply when you are asked to create or revise a cloud-7 composition.

## What you may touch

- Create and change files only in the cloud-7 directory, and only .csd files.

## The composition

- The canonical artifact is one complete Csound file, `<name>.csd`, with
  `<CsInstruments>` and `<CsScore>`. Do not introduce another score
  representation. MIDI, MusicXML or notation, if wanted, are derived outputs.
- `<CsMeta cloud7-...>` tags may be used to store score generating code, Strudel code, samples, WebGL shader code, and perhaps others.
- Follow Michael Gogins's p-field conventions exactly; see
  `studio-tools/docs/csound-conventions.md`:

  | p1 | p2 | p3 | p4 | p5 | p6 | p7 | p8 | p9 | p10 | p11 |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | instrument | time | duration | MIDI key | MIDI velocity | depth (front to back) | pan (left to right) | height | phase | pitch-class set | homogeneity |

- Each Csound instrument should log its invoking `i` statement using a formatted print string:
```
prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
```

- Set `0dbfs = 1`.
- For a piece with a `<CsMeta cloud7-score>` generator, Play holds Csound past the last notes, their releases, and the reverb tail. Do not compute that hold, or an `f 0` time for it, in the piece. Strudel pieces, and pieces without a `<CsMeta cloud7-score>` element, keep their own duration.
- `<CsMeta cloud7-score-realtime>` holds JavaScript that writes score events to the performing `csound` object during Play. It does not generate or replace `<CsScore>`. Play keeps Csound running so the performance can continue indefinitely.

## CsoundAC

- Use only methods that exist. 
- Prefer explicitly named methods over overloads.

