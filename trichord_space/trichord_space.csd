<CsoundSynthesizer>
<CsLicense>
<div class="w3-border w3-panel trichord-box"
                    style="height:25vh;width:50vw;display:block;overflow-y:scroll;color:white;">
                    <h1>Chord Space for Trichords</h1>
                    <h3>Michael Gogins<br>31 January 2021</h3>
                    <p>This program is an interactive 3-dimensional model of a chord space for all
                        3-voice chords in 12-tone equal temperament. A chord is a single point in a
                        space with 1 dimension for each voice of a chord; thus, any chord space for
                        trichords has 3 dimensions. Different equivalence classes divide this space
                        into different quotient spaces (or orbifolds), e.g. octave equivalence
                        produces a cube, permutational equivalence a prism, transpositional
                        equivalence a flat layer, and inversional equivalence a reflection that
                        folds half the space over itself. The chord space at startup is the
                        combination of octave equivalence and permutational equivalence (OP). See:
                        Callendar, Quinn, and Tymoczko, "Generalized Voice-Leading Spaces,"
                        <b><i>Science</i> 320</b>, 2008.
                    </p>
                    <p>Source code for this program <a
                            href="https://github.com/gogins/csound-examples/blob/master/csound-extended-wasm/TrichordSpace.html">may
                            be found here<a />.
                            Source code for the CsoundAC library
                            that implements the chord spaces and transformations <a
                                href="https://github.com/gogins/csound-extended">may be found here</a>.</p>
                    <p>In OP, the augmented triads form a central column (white balls). It is
                        surrounded by 3 columns of major triads (red balls), and 3 columns of minor
                        triads (blue balls); each column is a different voicing of the triad.
                        Neighboring chords are connected by 1-semitone voice-leadings.
                    <p>
                    <p>Clicking on a chord selects it, plays it, and prints information about it
                        in the text area on the left side. Dragging the mouse with the left button
                        down rotates the model, dragging the mouse with the right button down moves
                        the model, and dragging the button with the mouse wheel down moves the model
                        closer to or farther away from the viewer.
                    <p>
                    <p>The following commands are available by using the menu (or key
                        combinations). Please note, pressing the shift key in a key combination makes
                        an up movement into a down movement.
                    </p>
                    <dl>
                        <dt>Equivalence class</dt>
                        <dd>Sets the current equivalence class of the orbifold. The possibilities are OP
                            (octave equivalence and permutational equivalence), OPTg (octave equivalence,
                            permutational equivalence, and transpositional equivalence; maps to normal form),
                            or OPTIg (octave equivalence, permutational equivalence, transpositional
                            equivalence, and inversional equivalence; maps to prime form).
                        <dd>
                        <dt>Play</dt>
                        <dd>Starts running the embedded Csound synthesizer, which will play chords as
                            they are selected.</dt>
                        <dt>Stop</dt>
                        <dd>Stops Csound.</dd>
                        <dt>Transpose [T]</dt>
                        <dd>Transposes the selected chord up (+ key) or down (- key) by 1 semitone.</dd>
                        <dt>Invert [I]</dt>
                        <dd>Inverts the selected chord, i.e. reflects it in the inversion flat that
                            divides each OPTg domain into two OPTIg domains.</dd>
                        <dt>Move voice 1 [1]</dt>
                        <dd>Moves voice 1 of the selected chord up or down by 1 semitone.</dd>
                        <dt>Move voice 2 [2]</dt>
                        <dd>Moves voice 2 of the selected chord up or down by 1 semitone.</dd>
                        <dt>Move voice 3 [3]</dt>
                        <dd>Moves voice 3 of the selected chord up or down by 1 semitone.</dd>
                        <dt>Neo-Riemannian transformations</dt>
                        <dd>
                            <dl>
                                <dt>Relative [R]</dt>
                                <dd>Applies the relative transformation to the selected chord, e.g. I <=> vi./dd>
                                <dt>Parallel [P]</dt>
                                <dd>Applies parallel transformation to the selected chord, e.g. I <=> i.</dd>
                                <dt>Leading-tone exchange [L]</dt>
                                <dd>Applies the leading-tone transformation to the selected chord, e.g. I <=> iii.</dd>
                                <dt>Slide [S]</dt>
                                <dd>Applies the slide transformation to the selected chord, e.g. I <=> i#.</dd>
                                <dt>Nebenverwandt [N]</dt>
                                <dd>Applies the Nebenverwandt transformation to the selected chord, e.g. I <=> iv.</dd>
                                <dt>Hexpole [X]</dt>
                                <dd>Applies the hexpole transformation to the selected chord, e.g. I <=> vib.</dd>
                                <dd></dd>
                            </dl>
                        <dt>Dominant [D]</dt>
                        <dd>Not a neo-Reimannian transformation, but transposes the chord down a
                            perfect fifth, e.g. V => I.</dd>
                    </dl>
                </div>
</CsLicense>
<CsMeta cloud7-element>
trichord-space deps/trichord-space.js
</CsMeta>
<CsMeta cloud7-controls>
folder Master
gk_ReverbSC_feedback 0 1 0.85
gi_ReverbSC_delay_modulation 0 3 0.35
gk_ReverbSC_frequency_cutoff 5000 20000 15000
gk_MasterOutput_level -80 80 0
</CsMeta>

<CsOptions>
-d -f -m195 -odac
</CsOptions>
<CsInstruments>
sr = 48000
ksmps = 128
nchnls = 2
0dbfs = 500000

; Ensure the same random stream for each rendering.
; rand, randh, randi, rnd(x) and birnd(x) are not affected by seed.

;seed 81814
;seed 818145
seed 88818145

connect "FMWaterBell", "outleft", "ReverbSC", "inleft"
connect "FMWaterBell", "outright", "ReverbSC", "inright"
connect "Phaser", "outleft", "ReverbSC", "inleft"
connect "Phaser", "outright", "ReverbSC", "inright"
connect "Sweeper", "outleft", "ReverbSC", "inleft"
connect "Sweeper", "outright", "ReverbSC", "inright"
connect "Shiner", "outleft", "ReverbSC", "inleft"
connect "Shiner", "outright", "ReverbSC", "inright"
connect "ZakianFlute", "outleft", "ReverbSC", "inleft"
connect "ZakianFlute", "outright", "ReverbSC", "inright"
connect "ReverbSC", "outleft", "MasterOutput", "inleft"
connect "ReverbSC", "outright", "MasterOutput", "inright"

alwayson "ReverbSC"
alwayson "MasterOutput"

gk_overlap init 20

prealloc 1, 6
prealloc 2, 6
prealloc 3, 6

//////////////////////////////////////////////
// Original by Steven Yi.
// Adapted by Michael Gogins.
//////////////////////////////////////////////
gk_FMWaterBell_level init 15
gi_FMWaterBell_attack init 0.002
gi_FMWaterBell_release init 0.01
gi_FMWaterBell_sustain init 20
gi_FMWaterBell_sustain_level init .1
gk_FMWaterBell_index init .125
gk_FMWaterBell_crossfade init .05
gk_FMWaterBell_vibrato_depth init 0.
gk_FMWaterBell_vibrato_rate init 6
gk_FMWaterBell_midi_dynamic_range init 127
gi_FMWaterBell_cosine ftgen 0, 0, 65537, 11, 1
instr FMWaterBell, 1, 2, 3
i_instrument = p1
i_time = p2
i_duration = p3
; One of the envelopes in this instrument should be releasing, and use this:
i_sustain = 1000
xtratim gi_FMWaterBell_attack + gi_FMWaterBell_release
i_midi_key = p4
i_midi_dynamic_range = i(gk_FMWaterBell_midi_dynamic_range)
i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.6 - i_midi_dynamic_range / 2)
k_space_front_to_back = p6
k_space_left_to_right = p7
k_space_bottom_to_top = p8
i_phase = p9
i_frequency = cpsmidinn(i_midi_key)
; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
if i_midi_key > 42 goto high_level
i_level_correction = -23.5
goto end_level
high_level:
i_level_correction = -20
end_level:
i_normalization = ampdb(-i_level_correction) / 2
i_amplitude = ampdb(i_midi_velocity) * i_normalization * 1.6
k_gain = ampdb(gk_FMWaterBell_level)
a_signal fmbell	1, i_frequency, gk_FMWaterBell_index, gk_FMWaterBell_crossfade, gk_FMWaterBell_vibrato_depth, gk_FMWaterBell_vibrato_rate, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine ;, gi_FMWaterBell_sustain
;a_envelope linsegr 0, gi_FMWaterBell_attack, 1, i_sustain, gi_FMWaterBell_sustain_level, gi_FMWaterBell_release, 0
a_envelope linsegr 0, gi_FMWaterBell_attack, 1, i_sustain, 1, gi_FMWaterBell_release, 0
; ares transegr ia, idur, itype, ib [, idur2] [, itype] [, ic] ...
; a_envelope transegr 0, gi_FMWaterBell_attack, 12, 1, i_sustain, 12, gi_FMWaterBell_sustain_level, gi_FMWaterBell_release, 12, 0
a_signal = a_signal * i_amplitude * a_envelope * k_gain
a_out_left, a_out_right pan2 a_signal, p7
outleta "outleft", a_out_left
outleta "outright", a_out_right
prints "%24.24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
; printks "%24.24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", 1, nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1), dbamp(rms(a_out_left)), dbamp(rms(a_out_right))
endin

gk_ReverbSC_feedback init 0.85
gi_ReverbSC_delay_modulation init 0.35
gk_ReverbSC_frequency_cutoff init 15000
instr ReverbSC
ainleft inleta "inleft"
ainright inleta "inright"
; aoutL, aoutR reverbsc ainL, ainR, kfblvl, kfco[, israte[, ipitchm[, iskip]]]
aoutleft, aoutright reverbsc ainleft, ainright, gk_ReverbSC_feedback, gk_ReverbSC_frequency_cutoff, sr, gi_ReverbSC_delay_modulation
; printks "%24.24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", 1, nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1), dbamp(rms(aoutleft)), dbamp(rms(aoutright))
outleta "outleft", aoutleft
outleta "outright", aoutright
prints "%24.24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
endin

gk_MasterOutput_level init .5
instr MasterOutput
aleft inleta "inleft"
aright inleta "inright"
kgain = ampdb(gk_MasterOutput_level)
outs aleft * kgain, aright * kgain
prints "%24.24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
endin

instr exitnow
prints "exitnow i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
 exitnow
endin

</CsInstruments>
<CsScore>
i "exitnow" [60 * 60 + 10 ] .1
</CsScore>
</CsoundSynthesizer>