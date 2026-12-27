<CsoundSynthesizer>
<CsMeta cloud7-shader>
void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 uv = fragCoord.xy / iResolution.xy;
  float v = 0.08 + 0.05 * sin(iTime * 0.15 + uv.x * 6.0) * cos(uv.y * 4.0 - iTime * 0.11);
  fragColor = vec4(v * 0.35, v * 0.55, v * 0.75, 1.0);
}
</CsMeta>
<CsMeta cloud7-score>
; woo hoo The piano roll follows the notes in CsScore.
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

instr 1
  a_env linseg 0, 0.03, 0.2, p3 - 0.08, 0.12, 0.05, 0
  a_sig poscil a_env, cpspch(p4)
  outs a_sig, a_sig
endin

</CsInstruments>
<CsScore>
i 1 0 1.5 8.00
i 1 1.5 1.5 8.03
i 1 3 2 8.07
i 1 5 3 9.00
e
</CsScore>
</CsoundSynthesizer>
