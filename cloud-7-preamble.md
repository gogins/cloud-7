# Instructions for AI agents composing in cloud-7

These instructions apply when you are asked to create or revise a cloud-7 composition.

Treat the compositional prompt as a cumulative, chronologically ordered specification of the composition. All compositional instructions remain operative unless explicitly modified or superseded by subsequent instructions.

When new instructions are appended, interpret them in the context of the entire accumulated prompt and the current realization of the composition. Modify or extend the existing composition to satisfy the complete specification, preserving previously realized musical properties, structural relationships, and generative procedures except where changes are required by the new instructions.

Prefer incremental modification to wholesale regeneration. Do not silently disregard, reinterpret, or weaken earlier instructions. Where instructions conflict, give precedence to the most recent applicable instruction.

Preserve the complete accumulated compositional prompt verbatim alongside each successive realization, as an integral part of the composition itself.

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

## Porting Csound instrument definitions

The following apply when you are prompted to port a .csd file or Csound instrument definition for use in a cloud-7 composition.

- In general, follow the pattern of the .inc files in gogins/csound-ac/patches; this is more fully described in gogins/csound-ac/patches/modular_csound.pdf.

- An instrument will have a string name in camel case.

- Use the p-field convention and log message convention defined above. Translate my standard p-fields units to the units used within the ported instrument definition.

- Use the signal flow graph opcodes for receiving audio input and sending audio output. Change all other audio output opcodes to use outleta.

- Analyze the Csound code for aliasing, clicks, and other artifacts, and remove them if that is possible without breaking the sound of the code.

- Audio output should be -6 dBFS for MIDI velocity 80 (p-field 5).

- If the code uses p-fields with semantics beyond my standard, analyze the meaning of those fields and translate them to global variables written just above insdef, with the variable prefixed by rate and instrument name, e.g. gkInsName_channel. Variables are linked with control channels and may be read or set by dat.gui controls in cloud-7 pieces.

- Similarly, move function tables out of the score and create them as global variables just above insdef.

- Use audio rate envelopes and modulators wherever possible.

