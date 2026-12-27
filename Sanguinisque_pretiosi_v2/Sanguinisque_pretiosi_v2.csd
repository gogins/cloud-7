<CsoundSynthesizer>
<CsMeta cloud7-prompt>
perform close but not parallel voice leadings in the first third of this piece before the Canon. do not touch the cantus.
</CsMeta>
<CsMeta cloud7-shader>
void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 uv = fragCoord.xy / iResolution.xy;
  float v = 0.08 + 0.05 * sin(iTime * 0.15 + uv.x * 6.0) * cos(uv.y * 4.0 - iTime * 0.11);
  fragColor = vec4(v * 0.35, v * 0.55, v * 0.75, 1.0);
}
</CsMeta>
<CsMeta cloud7-score>
; The piano roll follows the notes in CsScore.
</CsMeta>
<CsMeta cloud7-strudel>
note("c4 eb4 g4 c5").slow(2)
</CsMeta>
<CsOptions>
-odac -m0
</CsOptions>
<CsInstruments>
sr = 48000
ksmps = 64
nchnls = 2
0dbfs = 1

; Cantus instrument (unchanged sound; only logging added).
instr 1
  prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
  a_env linseg 0, 0.03, 0.2, p3 - 0.08, 0.12, 0.05, 0
  a_sig poscil a_env, cpspch(p4)
  outs a_sig, a_sig
endin

; Accompanying voice for the voice leading. p4 = pitch (pch), p5 = velocity, p7 = pan.
instr 2
  prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
  i_amp = 0.12 * p5 / 127
  a_env linseg 0, 0.05, i_amp, p3 - 0.15, i_amp * 0.7, 0.1, 0
  a_sig poscil a_env, cpspch(p4)
  a_left = a_sig * sqrt(1 - p7)
  a_right = a_sig * sqrt(p7)
  outs a_left, a_right
endin

</CsInstruments>
<CsScore>
; Cantus (untouched)
i 1 0 1.5 8.00
i 1 1.5 1.5 8.03
i 1 3 2 8.07
i 1 5 3 9.00

; Added voices in the first third (0 to about 2.67 s).
; Upper voice 1: G4 held across the change (oblique motion against the cantus).
i 2 0 1.5 8.07 90 0.35
i 2 1.5 1.1667 8.07 90 0.35
; Upper voice 2: Eb5 falls to Bb4 (contrary motion against the cantus rising C to Eb).
i 2 0 1.5 9.03 80 0.65
i 2 1.5 1.1667 8.10 80 0.65
e
</CsScore>
</CsoundSynthesizer>
