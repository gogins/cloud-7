<CsoundSynthesizer>
<CsMeta prompt>
generate a score in this piece it will consist of three ascending scales C major d sharp major and f major each ascending approximately in eighth notes however they will repeat when they reach CL 11 and the first scale will go at a tempo of say 60 beats per minute the second scale will go at a tempo of 65 beats per minute and the third scale will go at a tempo a 70 beats per minute
</CsMeta>
<CsMeta shader>
void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 uv = fragCoord.xy / iResolution.xy;
  float v = 0.08 + 0.05 * sin(iTime * 0.15 + uv.x * 6.0) * cos(uv.y * 4.0 - iTime * 0.11);
  fragColor = vec4(v * 0.35, v * 0.55, v * 0.75, 1.0);
}
</CsMeta>
<CsMeta score>
; The piano roll follows the notes in CsScore.
</CsMeta>
<CsMeta strudel>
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
  a_env linseg 0, 0.03, 0.1, p3 - 0.08, 0.06, 0.05, 0
  a_sig poscil a_env, cpspch(p4)
  a_l = a_sig * (1 - p5)
  a_r = a_sig * p5
  outs a_l * 1.4, a_r * 1.4
endin

</CsInstruments>
<CsScore>
; Three ascending scales played as simultaneous layers, in eighth notes.
; Each scale restarts from its bottom note after reaching its top, 11 times.
; Layer 1: C major, 60 bpm (eighth = 60/120 s, scale = 4 s)
; Layer 2: D# major, 65 bpm (eighth = 60/130 s, scale = 8*60/130 s)
; Layer 3: F major, 70 bpm (eighth = 60/140 s, scale = 8*60/140 s)

{ 11 CNT
; C major at 60 bpm
i 1 [$CNT.*8*60/120 + 0*60/120] 0.6 8.00 0.3
i 1 [$CNT.*8*60/120 + 1*60/120] 0.6 8.02 0.3
i 1 [$CNT.*8*60/120 + 2*60/120] 0.6 8.04 0.3
i 1 [$CNT.*8*60/120 + 3*60/120] 0.6 8.05 0.3
i 1 [$CNT.*8*60/120 + 4*60/120] 0.6 8.07 0.3
i 1 [$CNT.*8*60/120 + 5*60/120] 0.6 8.09 0.3
i 1 [$CNT.*8*60/120 + 6*60/120] 0.6 8.11 0.3
i 1 [$CNT.*8*60/120 + 7*60/120] 0.6 9.00 0.3
; D sharp (Eb) major at 65 bpm
i 1 [$CNT.*8*60/130 + 0*60/130] 0.55 8.03 0.5
i 1 [$CNT.*8*60/130 + 1*60/130] 0.55 8.05 0.5
i 1 [$CNT.*8*60/130 + 2*60/130] 0.55 8.07 0.5
i 1 [$CNT.*8*60/130 + 3*60/130] 0.55 8.08 0.5
i 1 [$CNT.*8*60/130 + 4*60/130] 0.55 8.10 0.5
i 1 [$CNT.*8*60/130 + 5*60/130] 0.55 9.00 0.5
i 1 [$CNT.*8*60/130 + 6*60/130] 0.55 9.02 0.5
i 1 [$CNT.*8*60/130 + 7*60/130] 0.55 9.03 0.5
; F major at 70 bpm
i 1 [$CNT.*8*60/140 + 0*60/140] 0.5 8.05 0.7
i 1 [$CNT.*8*60/140 + 1*60/140] 0.5 8.07 0.7
i 1 [$CNT.*8*60/140 + 2*60/140] 0.5 8.09 0.7
i 1 [$CNT.*8*60/140 + 3*60/140] 0.5 8.10 0.7
i 1 [$CNT.*8*60/140 + 4*60/140] 0.5 9.00 0.7
i 1 [$CNT.*8*60/140 + 5*60/140] 0.5 9.02 0.7
i 1 [$CNT.*8*60/140 + 6*60/140] 0.5 9.04 0.7
i 1 [$CNT.*8*60/140 + 7*60/140] 0.5 9.05 0.7
}
e
</CsScore>
</CsoundSynthesizer>
