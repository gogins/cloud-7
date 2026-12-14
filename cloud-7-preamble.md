# Instructions for AI agents composing in cloud-y

These instructions apply when you are asked to create or revise a cloud-7 composition.

## What you may touch

- Create and change files only in the cloud-7 directory, and only .csd files.

## The composition

- The canonical artifact is one complete Csound file, `<name>.csd`, with
  `<CsInstruments>` and `<CsScore>`. Do not introduce another score
  representation. MIDI, MusicXML or notation, if wanted, are derived outputs
  written to `outputs/`.
- `<CsMeta>` tags may be used to store score generating code, Strudel code,samples, WebGL shader code, and perhaps others.
- Follow Michael Gogins's p-field conventions exactly; see
  `studio-tools/docs/csound-conventions.md`:

  | p1 | p2 | p3 | p4 | p5 | p6 | p7 | p8 | p9 | p10 | p11 |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | instrument | time | duration | MIDI key | MIDI velocity | depth (front to back) | pan (left to right) | height | phase | pitch-class set | homogeneity |

- Each Csound instrument should log its invoking `i` statement:

- Set `0dbfs = 1`. 


## CsoundAC

- Use only methods that exist. The ones verified for this studio are listed
  in `studio-tools/docs/csound-conventions.md`. When you need another one,
  check the header in the CsoundAC source (`CsoundAC/*.hpp`) or
  `dir(CsoundAC.<Class>)` first. Do not invent method names.
- Prefer explicitly named methods over overloads.
- Python: create notes with all eleven arguments,
  `score.append(time, duration, 144.0, instrument, key, velocity, phase, pan, depth, height, 4095.0)`,
  and write the score with `score.getCsoundScore(12.0, False)`. A
  default-constructed `CsoundAC.Event()` has uninitialized fields.
- JavaScript: load CsoundAC with `studio-tools/js/csoundac-node.mjs` and pass
  every argument of every call; JavaScript does not fill in C++ defaults.
- C++: `studio run "$S" -- studio-cxx code/NAME-generate.cpp`.

