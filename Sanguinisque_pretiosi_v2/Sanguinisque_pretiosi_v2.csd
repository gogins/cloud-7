<CsoundSynthesizer>
<CsLicense>
JUSTLY-SWIRL -- Pange Lingua; swirl inside the sounding notes

Author:     Michael Gogins
License:    Lesser GNU General Public License version 2.1
Copyright:  2026 Michael Gogins

Variant of justly-swirl.2: drone.csd voice (GEN10 + soft distort) with
bandlimiting and pre-reverb lowpass on every instrument, plus a darker
reverbsc cutoff, so the wet tank stays open without recirculating aliases.

    E 1/1 | F 16/15 | G 6/5 | A 4/3 | B 3/2 | C 8/5 | D 9/5

Outside the canon, accompaniment starts with the cantus and changes only on
cantus onsets: bass re-attacks every note; upper voices may tie. Cantus is
centered; accompaniment pans two voices per side. In section 1 the harmony
changes twice as often as the later return, and each accompaniment voice
takes the nearest chord tone so the parts move by step or hold.

The final Em hold lasts twice the earlier phrase holds (6 vs 3 beats). After
it completes, a four-voice canon enters at delays of 4/3 beat: each voice
begins on its tone of that final Em chord (E Phrygian); only the next
movement modulates up 4 semitones to just G-sharp Phrygian. A bridging
G-sharp hold then yields to section 3 back in E Phrygian, with quartal
voices in parallel block motion under the cantus as the high voice
(centered). The section 3 harmonic tempo is the original phrase rate.

The canon is played by ChebyshevMelody, Shiner, ChebyshevPoly and
FMWaterbell. FMWaterbell has a tolling, lingering attack: a bright FM strike
like a struck bell, a soft sub-octave hum, and high harmonic strike partials
(5, 6, 8 and 10 times the fundamental, all just harmonics) that ring on for
several seconds with a slow, decaying tolling swell before settling into the
soft body. All canon voices share the same dB trim so that they sound
equally loud; only the instruments' own matched output scales differ.

0dbfs = 1. The instruments keep their internal drive scale of 20000 (so the
loudness and the distort drive are unchanged); the master output stage
divides by 20000.
</CsLicense>
<CsMeta cloud7-prompt>
Pange Lingua in just E Phrygian. Sections 1 and 3 use SwirlPad; the middle canon uses FMWaterBell, ChebyshevMelody, Shiner,and ChebyshevPoly with a tolling, lingering attack. Keep the studio form, just intonation, pans, loudness, and 0dbfs. Make canon voices have equal loudness.
</CsMeta>
<CsMeta cloud7-controls>
folder Master
gk_MasterOutput_level -50 50 -9
folder Reverb
gk_DroneField_feedback 0 1 0.9
gk_DroneField_wet 0 1 0.8
gk_DroneField_frequency_cutoff 0 20000 4800
folder SwirlPad
gk_SwirlPad_level -50 50 27.5
folder ChebyshevMelody
gk_ChebyshevMelody_level -50 50 1.5
folder Shiner
gk_Shiner_level -50 50 2
folder ChebyshevPoly
gk_ChebyshevPoly_level -50 50 2
folder FMWaterbell
gk_FMWaterbell_level -50 50 2.5
</CsMeta>
<CsMeta cloud7-score>
async function () {
    const tempo = 25.111111;
    const legato = 1.5;
    const cantusDb = 3;
    const canonEnd = 147;
    const canonLegato = 1.5;
    const canonSectionDb = -4;
    const canonVoiceDb = 0;
    const db = { bass: 6, bari: 4, tenor: 2, alto: 0 };
    const pan = { center: 0.5, bass: 0.185185, bari: 0.342593, tenor: 0.657407, alto: 0.814815 };
    const cantus = [
        [1.5, 2.50, 64, 63], [3.5, 1.85, 65, 61], [4.5, 1.85, 64, 60], [5.5, 1.85, 62, 59],
        [6.5, 1.85, 67, 62], [7.5, 1.85, 67, 61], [8.5, 1.85, 69, 62], [9.5, 1.85, 72, 63],
        [10.5, 3.00, 72, 63], [13, 1.75, 72, 62], [14, 1.75, 74, 63], [15, 1.75, 72, 61],
        [16, 1.75, 72, 60], [17, 1.75, 71, 61], [18, 1.75, 69, 60], [19, 1.75, 72, 62],
        [20, 1.75, 71, 61], [21, 1.75, 69, 60], [22, 3.00, 67, 62], [26, 1.75, 67, 61],
        [27, 1.75, 69, 62], [28, 1.75, 72, 63], [29, 1.75, 71, 62], [30, 1.75, 69, 60],
        [31, 1.75, 67, 61], [32, 1.75, 69, 62], [33, 3.00, 67, 62], [37, 1.75, 69, 62],
        [38, 1.75, 71, 62], [39, 1.75, 67, 60], [40, 1.75, 67, 61], [41, 1.75, 64, 59],
        [42, 1.75, 69, 62], [43, 1.75, 69, 61], [44, 3.00, 62, 60], [48, 1.75, 64, 61],
        [49, 1.75, 67, 62], [50, 1.75, 67, 61], [51, 1.75, 64, 60], [52, 1.75, 67, 62],
        [53, 1.75, 69, 62], [54, 1.75, 69, 61], [55, 3.00, 67, 63], [59, 1.75, 69, 62],
        [60, 1.75, 71, 62], [61, 1.75, 67, 61], [62, 1.75, 69, 62], [63, 1.75, 67, 60],
        [64, 1.75, 65, 61], [65, 1.75, 64, 60], [66, 1.75, 62, 59], [67, 6.00, 64, 64]
    ];
    const timbre = { 1: 2, 2: 3, 3: 4, 4: 5, 5: 5 };
    const beats = (value) => value * 60 / tempo;
    const fmt = (value) => {
        const text = Number(value).toFixed(6).replace(/(\.\d*?)0+$/, "$1").replace(/\.$/, "");
        return text === "-0" ? "0" : text;
    };
    function phrygianKey(imid, itonic) {
        const delta = imid - itonic;
        const ipc = ((delta % 12) + 12) % 12;
        const ioct = Math.trunc(delta / 12);
        const iroot = itonic + 12 * ioct;
        const ratios = { 0: 1, 1: 16 / 15, 3: 6 / 5, 5: 4 / 3, 7: 3 / 2, 8: 8 / 5, 10: 9 / 5 };
        if (ratios[ipc] == null) return imid;
        return iroot + 12 * Math.log(ratios[ipc]) / Math.log(2);
    }
    function harmPitch(indx, ivox, isect) {
        let tones;
        if (isect === 3) {
            if (indx <= 8) tones = [28, 33, 38, 43];
            else if (indx <= 18) tones = [29, 35, 40, 45];
            else if (indx <= 26) tones = [31, 36, 41, 47];
            else if (indx <= 34) tones = [33, 38, 43, 48];
            else if (indx <= 42) tones = [26, 31, 36, 41];
            else tones = [28, 33, 38, 43];
        } else if (indx <= 0) tones = [28, 35, 43, 52];
        else if (indx <= 1) tones = [29, 33, 40, 48];
        else if (indx <= 4) tones = [26, 31, 40, 47];
        else if (indx <= 6) tones = [21, 31, 40, 48];
        else if (indx <= 10) tones = [23, 31, 40, 48];
        else if (indx <= 13) tones = [23, 31, 41, 50];
        else if (indx <= 16) tones = [24, 31, 40, 45];
        else if (indx <= 18) tones = [23, 31, 41, 50];
        else if (indx <= 22) tones = [23, 31, 40, 48];
        else if (indx <= 26) tones = [21, 31, 40, 48];
        else if (indx <= 30) tones = [26, 31, 41, 47];
        else if (indx <= 34) tones = [26, 33, 41, 48];
        else if (indx <= 36) tones = [29, 33, 40, 48];
        else if (indx <= 38) tones = [28, 35, 43, 48];
        else if (indx <= 40) tones = [29, 35, 43, 50];
        else if (indx <= 42) tones = [33, 36, 43, 52];
        else if (indx <= 46) tones = [29, 35, 43, 50];
        else tones = [28, 35, 43, 50];
        return tones[ivox];
    }
    const notes = [];
    function add(instr, startBeat, durBeat, midi, vel, panValue, tonic, extraDb) {
        notes.push({
            instr: instr,
            start: beats(startBeat),
            dur: beats(durBeat),
            key: phrygianKey(midi, tonic),
            vel: vel + extraDb,
            pan: panValue
        });
    }
    function scheduleCantus(entry, xpose, panValue, tonic, vscale, noteLegato, extraDb, xposeAlt, tonicAlt, flute) {
        for (let indx = 0; indx < cantus.length; indx++) {
            const [ist, idu, imid, ivel] = cantus[indx];
            let ix = xpose;
            let iton = tonic;
            if (tonicAlt > 0 && indx > 0) {
                ix = xposeAlt;
                iton = tonicAlt;
            }
            const start = entry + (ist - 1.5);
            let dur = idu + noteLegato;
            let vel = ivel * vscale;
            if (flute > 0) {
                if (start >= canonEnd) continue;
                if (start + dur > canonEnd) dur = canonEnd - start;
                if (indx === 10) vel += 2;
                else if (indx >= 7 && indx <= 9) vel += 1;
                else if (indx >= 11 && indx <= 14) vel -= 1.5;
                else if (indx >= 15 && indx <= 18) vel -= 1;
                else if (indx === 21) vel += 1;
                else if (indx >= 22 && indx <= 24) vel -= 1;
            }
            add(flute > 0 ? timbre[flute] : 1, start, dur, imid + ix, vel, panValue, iton, extraDb);
        }
    }
    function scheduleAccomp(entry, isect, tonic) {
        const last = cantus.length - 1;
        for (let indx = 0; indx < cantus.length; indx++) {
            if (isect === 1 && indx >= last) continue;
            const [ist, idu, , ivel] = cantus[indx];
            add(1, entry + (ist - 1.5), idu + legato, harmPitch(indx, 0, isect), ivel, pan.bass, tonic, db.bass);
        }
        for (const ivox of [1, 2, 3]) {
            let indx = 0;
            const stop = isect === 1 ? last - 1 : last;
            while (indx <= stop) {
                const pitch = harmPitch(indx, ivox, isect);
                let end = indx;
                while (end + 1 <= stop && harmPitch(end + 1, ivox, isect) === pitch) end += 1;
                const start = cantus[indx][0];
                const dur = (cantus[end][0] + cantus[end][1]) - start + legato;
                const voice = ivox === 1 ? "bari" : ivox === 2 ? "tenor" : "alto";
                add(1, entry + (start - 1.5), dur, pitch, cantus[indx][3], pan[voice], tonic, db[voice]);
                indx = end + 1;
            }
        }
    }
    scheduleAccomp(1.5, 1, 4);
    for (const [ist, idu, imid, ivel] of cantus) {
        add(1, ist, idu + legato, imid, ivel, pan.center, 4, cantusDb);
    }
    add(1, 67, 6.0000, 28, 42, pan.bass, 4, db.bass);
    add(1, 67, 7.3333, 35, 40, pan.bari, 4, db.bari);
    add(1, 67, 8.6667, 43, 38, pan.tenor, 4, db.tenor);
    add(1, 67, 10.0000, 50, 36, pan.alto, 4, db.alto);
    // Canon voices: entry beat, transposition, pan, tonic, extra dB, alt transposition, instrument index.
    // Every voice gets the same dB trim (canonVoiceDb) so all voices are equally loud.
    const canon = [
        [73, -24, pan.bass, 8, canonVoiceDb, -20, 1],
        [74.3333, -17, pan.bari, 8, canonVoiceDb, -13, 2],
        [75.6667, -9, pan.tenor, 8, canonVoiceDb, -5, 3],
        [77, -2, pan.center, 8, canonVoiceDb, 2, 5],
        [78.3333, -12, pan.alto, 8, canonVoiceDb, -8, 5]
    ];
    for (const [entry, xpose, panValue, tonic, extraDb, xposeAlt, flute] of canon) {
        scheduleCantus(entry, xpose, panValue, 4, 1, canonLegato, extraDb + canonSectionDb, xposeAlt, tonic, flute);
    }
    add(1, 147, 6, 68, 62, pan.center, 8, cantusDb);
    add(1, 147, 6, 44, 54, pan.bass, 8, db.bass);
    add(1, 147, 6, 49, 52, pan.bari, 8, db.bari);
    add(1, 147, 6, 54, 50, pan.tenor, 8, db.tenor);
    add(1, 147, 6, 59, 50, pan.alto, 8, db.alto);
    scheduleCantus(153, 0, pan.center, 4, 1.05, 1.5, 3, 0, 0, 0);
    scheduleAccomp(153, 3, 4);
    notes.sort((a, b) => a.start - b.start || a.instr - b.instr || a.key - b.key);
    return notes.map((note) =>
        "i " + note.instr + " " + fmt(note.start) + " " + fmt(note.dur) + " " +
        fmt(note.key) + " " + fmt(note.vel) + " 0 " + fmt(note.pan)
    ).join("\n");
}
</CsMeta>
<CsOptions>
-odac -d -m160
</CsOptions>
<CsInstruments>

sr = 48000
ksmps = 10
nchnls = 2
; Standard full-scale convention. The instruments keep their internal drive
; scale of 20000 (same as drone.csd); MasterOutput divides by 20000.
0dbfs = 1

; SwirlPad / ZakianFlute (canon notes) -> DroneField.
connect "SwirlPad", "outleft",  "DroneField",   "inleft"
connect "SwirlPad", "outright", "DroneField",   "inright"
connect "ZakianFlute", "outleft",  "DroneField",   "inleft"
connect "ZakianFlute", "outright", "DroneField",   "inright"
connect "Blower", "outleft",  "DroneField",   "inleft"
connect "Blower", "outright", "DroneField",   "inright"
connect "ChebyshevMelody", "outleft",  "DroneField",   "inleft"
connect "ChebyshevMelody", "outright", "DroneField",   "inright"
connect "ChebyshevPoly", "outleft",  "DroneField",   "inleft"
connect "ChebyshevPoly", "outright", "DroneField",   "inright"
connect "FMModulatedChorus", "outleft",  "DroneField",   "inleft"
connect "FMModulatedChorus", "outright", "DroneField",   "inright"
connect "Shiner", "outleft",  "DroneField",   "inleft"
connect "Shiner", "outright", "DroneField",   "inright"
connect "FilteredSines", "outleft",  "DroneField",   "inleft"
connect "FilteredSines", "outright", "DroneField",   "inright"
connect "FMWaterbell", "outleft",  "DroneField",   "inleft"
connect "FMWaterbell", "outright", "DroneField",   "inright"
connect "DroneField", "outleft",  "MasterOutput", "inleft"
connect "DroneField", "outright", "MasterOutput", "inright"

alwayson "DroneField"
alwayson "MasterOutput"

gk_DroneField_feedback chnexport "gk_DroneField_feedback", 3
gk_DroneField_wet chnexport "gk_DroneField_wet", 3
gk_DroneField_frequency_cutoff chnexport "gk_DroneField_frequency_cutoff", 3
gk_SwirlPad_level chnexport "gk_SwirlPad_level", 3
gk_ChebyshevMelody_level chnexport "gk_ChebyshevMelody_level", 3
gk_Shiner_level chnexport "gk_Shiner_level", 3
gk_ChebyshevPoly_level chnexport "gk_ChebyshevPoly_level", 3
gk_FMWaterbell_level chnexport "gk_FMWaterbell_level", 3
gk_ZakianFlute_midi_dynamic_range chnexport "gk_ZakianFlute_midi_dynamic_range", 3
gk_ZakianFlute_level chnexport "gk_ZakianFlute_level", 3
gk_ZakianFlute_pan chnexport "gk_ZakianFlute_pan", 3
gi_ZakianFLute_seed chnexport "gi_ZakianFLute_seed", 3
gi_ZakianFLute_space_left_to_front chnexport "gi_ZakianFLute_space_left_to_front", 3
gk_MasterOutput_level chnexport "gk_MasterOutput_level", 3
gS_MasterOutput_filename chnexport "gS_MasterOutput_filename", 3

; Level is dB relative to drone.csd's ampdb(velocity) drive (velocity ~60).
; +26.5 dB so sections 1 and 3 match the loudness of section 2's entrance.
gk_SwirlPad_level init 27.5
; Canon flutes +4 dB (same boost previously on FMBell).
gk_ZakianFlute_midi_dynamic_range init 20
gk_ZakianFlute_level init -2.5
gk_ZakianFlute_pan init 0.5
gi_ZakianFLute_seed init 0.5
gi_ZakianFLute_space_left_to_front init 0.5
; Drone-like wet amount; darker tank + softer waveshape to cut edge/grit.
gk_DroneField_feedback init 0.9
gk_DroneField_wet init 0.8
gk_DroneField_frequency_cutoff init 4800
; Headroom for many overlapping voices; set so piece peak is about -6 dBFS.
gk_MasterOutput_level init -9
gS_MasterOutput_filename init ""
; Tempo so last written note-off (beat 226) falls at 9:00; file ends +8 s.
gi_Justly_tempo init 25.111111
; Fixed tonic for the notional just Phrygian scale (E0 MIDI key class).
gi_Justly_tonic init 4
; Extra beats of overlap so just stacks ring into each other.
gi_Justly_legato init 1.5
; Cantus level boost in sections 1 and 3 (dB) above the alto reference.
gi_Justly_cantus_db init 3
; Extra beats so each canon note lasts through the next attack (legato).
gi_Justly_canon_legato init 1.5
; Beat where section 2 / flute canon must be silent (G# reverse-pivot hold).
gi_Justly_canon_end init 147
; Canon voices only: section trim vs accomp/final section.
gi_Justly_canon_section_db init -4.0
; Voice ladder (dB): each lower accomp voice +2 vs the one above (alto = 0).
; Cantus is +gi_Justly_cantus_db above alto. Canon voices all share one
; trim so they are equally loud.
gi_Justly_db_bass init 6
gi_Justly_db_bari init 4
gi_Justly_db_tenor init 2
gi_Justly_db_alto init 0
; Stereo: cantus + highest canon at center; others even between 5° in from hard L/R.
; Field is hard-left=0 … hard-right=1 over 180° (edges at 5/180 and 1-5/180).
gi_Justly_pan_center init 0.5
gi_Justly_pan_bass init 0.185185
gi_Justly_pan_bari init 0.342593
gi_Justly_pan_tenor init 0.657407
gi_Justly_pan_alto init 0.814815
; Pre-reverb send lowpass (Hz): unload alias energy before the tank.
gi_Swirl_pre_reverb_lp init 3200
gi_Flute_pre_reverb_lp init 4200
; Soft distort drive (was 0.08); less grit / foldover on mid-high notes.
gi_Swirl_distort_drive init 0.04
; Softened harmonic skeleton (fewer high partials before distort).
gi_Swirl_harm ftgen 0, 0, 65536, 10, 3, 0, 0, 0.7, 0, 0.35
; Softer Chebyshev transfer (was 13,1,1,0,2,0,1).
gi_Swirl_distort ftgen 0, 0, 65536, 13, 1, 1, 0, 1.1, 0, 0.35
; From patches/ZakianFlute.inc (Lee Zakian / Michael Gogins).
gi_ZakianFLute_f2  ftgen 0, 0, 16, -2, 40, 40, 80, 160, 320, 640, 1280, 2560, 5120, 10240, 10240
gi_ZakianFlute_f26 ftgen 0, 0, 65537, -10, 2000, 489, 74, 219, 125, 9, 33, 5, 5
gi_ZakianFlute_f27 ftgen 0, 0, 65537, -10, 2729, 1926, 346, 662, 537, 110, 61, 29, 7
gi_ZakianFlute_f28 ftgen 0, 0, 65537, -10, 2558, 2012, 390, 361, 534, 139, 53, 22, 10, 13, 10
gi_ZakianFlute_f29 ftgen 0, 0, 65537, -10, 12318, 8844, 1841, 1636, 256, 150, 60, 46, 11
gi_ZakianFlute_f30 ftgen 0, 0, 65537, -10, 1229, 16, 34, 57, 32
gi_ZakianFlute_f31 ftgen 0, 0, 65537, -10, 163, 31, 1, 50, 31
gi_ZakianFlute_f32 ftgen 0, 0, 65537, -10, 4128, 883, 354, 79, 59, 23
gi_ZakianFlute_f33 ftgen 0, 0, 65537, -10, 1924, 930, 251, 50, 25, 14
gi_ZakianFlute_f34 ftgen 0, 0, 65537, -10, 94, 6, 22, 8
gi_ZakianFlute_f35 ftgen 0, 0, 65537, -10, 2661, 87, 33, 18
gi_ZakianFlute_f36 ftgen 0, 0, 65537, -10, 174, 12
gi_ZakianFlute_f37 ftgen 0, 0, 65537, -10, 314, 13
gi_ZakianFlute_wtsin ftgen 0, 0, 65537, 10, 1

; Liber Mode III cantus: start (beats), dur, MIDI, velocity — 52 notes.
; Never use Csound macros in this piece; prefer UDOs (including recursion).
gi_Cantus_nnotes init 52
gi_Cantus ftgen 0, 0, -208, -2, \
    1.5, 2.50, 64, 63, \
    3.5, 1.85, 65, 61, \
    4.5, 1.85, 64, 60, \
    5.5, 1.85, 62, 59, \
    6.5, 1.85, 67, 62, \
    7.5, 1.85, 67, 61, \
    8.5, 1.85, 69, 62, \
    9.5, 1.85, 72, 63, \
    10.5, 3.00, 72, 63, \
    13, 1.75, 72, 62, \
    14, 1.75, 74, 63, \
    15, 1.75, 72, 61, \
    16, 1.75, 72, 60, \
    17, 1.75, 71, 61, \
    18, 1.75, 69, 60, \
    19, 1.75, 72, 62, \
    20, 1.75, 71, 61, \
    21, 1.75, 69, 60, \
    22, 3.00, 67, 62, \
    26, 1.75, 67, 61, \
    27, 1.75, 69, 62, \
    28, 1.75, 72, 63, \
    29, 1.75, 71, 62, \
    30, 1.75, 69, 60, \
    31, 1.75, 67, 61, \
    32, 1.75, 69, 62, \
    33, 3.00, 67, 62, \
    37, 1.75, 69, 62, \
    38, 1.75, 71, 62, \
    39, 1.75, 67, 60, \
    40, 1.75, 67, 61, \
    41, 1.75, 64, 59, \
    42, 1.75, 69, 62, \
    43, 1.75, 69, 61, \
    44, 3.00, 62, 60, \
    48, 1.75, 64, 61, \
    49, 1.75, 67, 62, \
    50, 1.75, 67, 61, \
    51, 1.75, 64, 60, \
    52, 1.75, 67, 62, \
    53, 1.75, 69, 62, \
    54, 1.75, 69, 61, \
    55, 3.00, 67, 63, \
    59, 1.75, 69, 62, \
    60, 1.75, 71, 62, \
    61, 1.75, 67, 61, \
    62, 1.75, 69, 62, \
    63, 1.75, 67, 60, \
    64, 1.75, 65, 61, \
    65, 1.75, 64, 60, \
    66, 1.75, 62, 59, \
    67, 6.00, 64, 64

; Dry + reverbsc * wet; tank cutoff darkened vs drone.csd's 15000.
instr DroneField
    aleftin init 0
    arightin init 0
    aleftin inleta "inleft"
    arightin inleta "inright"
    aleftout, arightout reverbsc aleftin, arightin, gk_DroneField_feedback, gk_DroneField_frequency_cutoff
    aleftoutmix = aleftin + aleftout * gk_DroneField_wet
    arightoutmix = arightin + arightout * gk_DroneField_wet
    outleta "outleft", aleftoutmix
    outleta "outright", arightoutmix
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", \
           nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
endin

instr MasterOutput
    aleft inleta "inleft"
    aright inleta "inright"
    ; Instruments run at an internal scale of 20000; bring to 0dbfs = 1 here.
    k_gain = ampdb(gk_MasterOutput_level) / 20000
    prints "Master gain: %f\n", ampdb(i(gk_MasterOutput_level)) / 20000
    a_output_left = aleft * k_gain
    a_output_right = aright * k_gain
    outs a_output_left, a_output_right
    ; fout in float; internal scale 20000 -> 0dbfs 1, peak toward ~-6 dBFS.
    i_amplitude_adjustment = ampdbfs(-6) / 20000
    i_filename_length strlen gS_MasterOutput_filename
    if i_filename_length > 0 then
        prints sprintf("Output filename: %s\n", gS_MasterOutput_filename)
        fout gS_MasterOutput_filename, 18, aleft * i_amplitude_adjustment, aright * i_amplitude_adjustment
    endif
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", \
           nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
endin

; From patches/ZakianFlute.inc -- (Lee Zakian / M. Gogins). Not used by the score now.
instr ZakianFlute, 6
    i_instrument = p1
    i_time = p2
    if p3 == -1 then
        i_duration = 1000
    else
        i_duration = p3
    endif
    i_midi_key = p4
    i_midi_velocity = p5
    k_space_front_to_back = p6
    if p7 == 0 then
        k_space_left_to_right = gi_ZakianFLute_space_left_to_front
    else
        k_space_left_to_right = p7
    endif
    k_space_bottom_to_top = p8
    i_phase = p9
    i_overall_amps = 65.2
    ; Patch was written for 0dbfs=1 and applies i_amplitude twice; keep that
    ; math, then scale once to this piece's internal scale at the output.
    i_normalization = ampdb(-i_overall_amps) / 2
    i_midi_dynamic_range = i(gk_ZakianFlute_midi_dynamic_range)
    i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
    i_amplitude = ampdb(i_midi_velocity) * i_normalization
    k_gain = ampdb(gk_ZakianFlute_level)
    iHz = cpsmidinn(i_midi_key)
    kHz = k(iHz)
    ip3 = 3
    ip4 init i_amplitude
    ip5 init iHz
    ip6 init 0.5
    ip7 init 0.08
    ip8 init 0.08
    ip9 init 5
    iampscale = ip4
    ifreq = ip5
    ivibdepth = abs(ip6 * ifreq / 100.0)
    iattack = ip7 * (1.1 - 0.2 * gi_ZakianFLute_seed)
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    idecay = ip8 * (1.1 - 0.2 * gi_ZakianFLute_seed)
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    ifiltcut tablei ip9, gi_ZakianFLute_f2
    iattack = (iattack < 6 / kr ? 6 / kr : iattack)
    idecay = (idecay < 6 / kr ? 6 / kr : idecay)
    isustain = i_duration - iattack - idecay
    isustain = (isustain < 5 / kr ? 5 / kr : isustain)
    iatt = iattack / 6
    isus = isustain / 4
    idec = idecay / 6
    iphase = gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    kvibdepth linseg 0.1, 0.8 * ip3, 1, isustain, 1, 0.2 * ip3, 0.7
    kvibdepth = kvibdepth * ivibdepth
    kvibdepthr randi 0.1 * kvibdepth, 5, gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    kvibdepth = kvibdepth + kvibdepthr
    ivibr1 = gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    ivibr2 = gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    if ip6 < 0 goto vibrato1
    kvibrate linseg 2.5 + ivibr1, isustain, 4.5 + ivibr2
    goto vibrato2
vibrato1:
    ivibr3 = gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    kvibrate linseg 3.5 + ivibr1, 0.1, 4.5 + ivibr2, isustain - 0.1, 2.5 + ivibr3
vibrato2:
    kvibrater randi 0.1 * kvibrate, 5, gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    kvibrate = kvibrate + kvibrater
    kvib oscili kvibdepth, kvibrate, gi_ZakianFlute_wtsin
    ifdev1 = -0.03 * gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    ifdev2 = 0.003 * gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    ifdev3 = -0.0015 * gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    ifdev4 = 0.012 * gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    kfreqr linseg ifdev1, iattack, ifdev2, isustain, ifdev3, idecay, ifdev4
    kfreq = kHz * (1 + kfreqr) + kvib
    if ifreq < 427.28 goto range1
    if ifreq < 608.22 goto range2
    if ifreq < 1013.7 goto range3
    goto range4
range1:
    kamp1 linseg 0, iatt, 0.002, iatt, 0.045, iatt, 0.146, iatt, \
        0.272, iatt, 0.072, iatt, 0.043, isus, 0.230, isus, 0.000, isus, \
        0.118, isus, 0.923, idec, 1.191, idec, 0.794, idec, 0.418, idec, \
        0.172, idec, 0.053, idec, 0
    kamp2 linseg 0, iatt, 0.009, iatt, 0.022, iatt, -0.049, iatt, \
        -0.120, iatt, 0.297, iatt, 1.890, isus, 1.543, isus, 0.000, isus, \
        0.546, isus, 0.690, idec, -0.318, idec, -0.326, idec, -0.116, idec, \
        -0.035, idec, -0.020, idec, 0
    kamp3 linseg 0, iatt, 0.005, iatt, -0.026, iatt, 0.023, iatt, \
        0.133, iatt, 0.060, iatt, -1.245, isus, -0.760, isus, 1.000, isus, \
        0.360, isus, -0.526, idec, 0.165, idec, 0.184, idec, 0.060, idec, \
        0.010, idec, 0.013, idec, 0
    iwt1 = gi_ZakianFlute_f26
    iwt2 = gi_ZakianFlute_f27
    iwt3 = gi_ZakianFlute_f28
    inorm = 3949
    goto flute_end
range2:
    kamp1 linseg 0, iatt, 0.000, iatt, -0.005, iatt, 0.000, iatt, \
        0.030, iatt, 0.198, iatt, 0.664, isus, 1.451, isus, 1.782, isus, \
        1.316, isus, 0.817, idec, 0.284, idec, 0.171, idec, 0.082, idec, \
        0.037, idec, 0.012, idec, 0
    kamp2 linseg 0, iatt, 0.000, iatt, 0.320, iatt, 0.882, iatt, \
        1.863, iatt, 4.175, iatt, 4.355, isus, -5.329, isus, -8.303, isus, \
        -1.480, isus, -0.472, idec, 1.819, idec, -0.135, idec, -0.082, idec, \
        -0.170, idec, -0.065, idec, 0
    kamp3 linseg 0, iatt, 1.000, iatt, 0.520, iatt, -0.303, iatt, \
        0.059, iatt, -4.103, iatt, -6.784, isus, 7.006, isus, 11, isus, \
        12.495, isus, -0.562, idec, -4.946, idec, -0.587, idec, 0.440, idec, \
        0.174, idec, -0.027, idec, 0
    iwt1 = gi_ZakianFlute_f29
    iwt2 = gi_ZakianFlute_f30
    iwt3 = gi_ZakianFlute_f31
    inorm = 27668.2
    goto flute_end
range3:
    kamp1 linseg 0, iatt, 0.005, iatt, 0.000, iatt, -0.082, iatt, \
        0.36, iatt, 0.581, iatt, 0.416, isus, 1.073, isus, 0.000, isus, \
        0.356, isus, 0.86, idec, 0.532, idec, 0.162, idec, 0.076, idec, 0.064, \
        idec, 0.031, idec, 0
    kamp2 linseg 0, iatt, -0.005, iatt, 0.000, iatt, 0.205, iatt, \
        -0.284, iatt, -0.208, iatt, 0.326, isus, -0.401, isus, 1.540, isus, \
        0.589, isus, -0.486, idec, -0.016, idec, 0.141, idec, 0.105, idec, \
        -0.003, idec, -0.023, idec, 0
    kamp3 linseg 0, iatt, 0.722, iatt, 1.500, iatt, 3.697, iatt, \
        0.080, iatt, -2.327, iatt, -0.684, isus, -2.638, isus, 0.000, isus, \
        1.347, isus, 0.485, idec, -0.419, idec, -0.700, idec, -0.278, idec, \
        0.167, idec, -0.059, idec, 0
    iwt1 = gi_ZakianFlute_f32
    iwt2 = gi_ZakianFlute_f33
    iwt3 = gi_ZakianFlute_f34
    inorm = 3775
    goto flute_end
range4:
    kamp1 linseg 0, iatt, 0.000, iatt, 0.000, iatt, 0.211, iatt, \
        0.526, iatt, 0.989, iatt, 1.216, isus, 1.727, isus, 1.881, isus, \
        1.462, isus, 1.28, idec, 0.75, idec, 0.34, idec, 0.154, idec, 0.122, \
        idec, 0.028, idec, 0
    kamp2 linseg 0, iatt, 0.500, iatt, 0.000, iatt, 0.181, iatt, \
        0.859, iatt, -0.205, iatt, -0.430, isus, -0.725, isus, -0.544, isus, \
        -0.436, isus, -0.109, idec, -0.03, idec, -0.022, idec, -0.046, idec, \
        -0.071, idec, -0.019, idec, 0
    kamp3 linseg 0, iatt, 0.000, iatt, 1.000, iatt, 0.426, iatt, \
        0.222, iatt, 0.175, iatt, -0.153, isus, 0.355, isus, 0.175, isus, \
        0.16, isus, -0.246, idec, -0.045, idec, -0.072, idec, 0.057, idec, \
        -0.024, idec, 0.002, idec, 0
    iwt1 = gi_ZakianFlute_f35
    iwt2 = gi_ZakianFlute_f36
    iwt3 = gi_ZakianFlute_f37
    inorm = 4909.05
    goto flute_end
flute_end:
    kampr1 randi 0.02 * kamp1, 10, gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    kamp1 = kamp1 + kampr1
    kampr2 randi 0.02 * kamp2, 10, gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    kamp2 = kamp2 + kampr2
    kampr3 randi 0.02 * kamp3, 10, gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed * 105.947)
    kamp3 = kamp3 + kampr3
    awt1 poscil kamp1, kfreq, iwt1, iphase
    awt2 poscil kamp2, kfreq, iwt2, iphase
    awt3 poscil kamp3, kfreq, iwt3, iphase
    asig = awt1 + awt2 + awt3
    asig = asig * (iampscale / inorm)
    kcut linseg 0, iattack, ifiltcut, isustain, ifiltcut, idecay, 0
    afilt tone asig, kcut
    a_signal balance afilt, asig
    i_attack = 0.002
    i_release = 0.01
    i_declick_attack = i_attack
    i_declick_release = i_declick_attack * 2
    xtratim 1
    a_declicking_envelope cossegr 0, i_declick_attack, 1, i_duration, 1, i_declick_release, 0
    a_filtered_envelope tonex a_declicking_envelope, 40, 4
    a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain
    a_signal *= 0.7 * 20000
    ; Bandlimit dense wavetable partials (key-tracked) before the reverb send.
    i_flute_lp = iHz * 8.0
    if i_flute_lp > gi_Flute_pre_reverb_lp then
        i_flute_lp = gi_Flute_pre_reverb_lp
    endif
    if i_flute_lp < 1200 then
        i_flute_lp = 1200
    endif
    a_signal butterlp a_signal, i_flute_lp
    a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", \
           nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
endin

gk_Blower_grainDensity init 28
gk_Blower_grainDuration init 0.16
gk_Blower_grainAmplitudeRange init 80
gk_Blower_grainFrequencyRange init 2
gk_Blower_level init 1.5
gk_Blower_midi_dynamic_range init 127
; Softer grain spectrum (drop upper partials that fold under grain jitter).
gi_Blower_grtab ftgen 0, 0, 65537, 10, 1, .22, .06, 0, .08
gi_Blower_wintab ftgen 0, 0, 65537, 10, 1, 0, .4, 0, .2
instr Blower, 7
;////////////////////////////////////////////
; Original by Hans Mikelson.
; Adapted by Michael Gogins.
;////////////////////////////////////////////
i_instrument = p1
i_time = p2
i_duration = p3
i_midi_key = p4
i_midi_dynamic_range = i(gk_Blower_midi_dynamic_range)
i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
k_space_front_to_back = p6
k_space_left_to_right = p7
k_space_bottom_to_top = p8
i_phase = p9
i_frequency = cpsmidinn(i_midi_key)
; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
i_level_correction = 132
i_normalization = ampdb(-i_level_correction) / 2
i_amplitude = ampdb(i_midi_velocity) * i_normalization
k_gain = ampdb(gk_Blower_level)
iHz = i_frequency
ihertz = iHz
ip4 = i_amplitude
ip5 = iHz
ip6 = gi_Blower_grtab
ip7 = gi_Blower_wintab
ip8 = 0.033
ip8 = .002
ip9 = 150
ip9 = 100
ip10 = 1.6
ip10 = 3
idur = p3
iamp = i_amplitude ; p4
ifqc = iHz ; cpspch(p5)
igrtab = ip6
iwintab = ip7
ifrng = ip8
idens = ip9
ifade = ip10
igdur = 0.2
iattack = 0.5
i_sustain = p3
idecay = 1.5
xtratim iattack + idecay
kenvelope transegr 0.0, iattack / 2.0, 1.5, .5, iattack / 2.0, -1.5, 1, i_sustain, 0.0, 1, idecay / 2.0, 1.5, .5, idecay / 2.0, -1.5, 0
; kamp linseg 0, ifade, 1, idur - 2 * ifade, 1, ifade, 0
kamp = kenvelope
; Amp Fqc Dense AmpOff PitchOff GrDur GrTable WinTable MaxGrDur
aoutl grain ip4, ifqc, gk_Blower_grainDensity, gk_Blower_grainAmplitudeRange, gk_Blower_grainFrequencyRange, gk_Blower_grainDuration, igrtab, iwintab, 5
aoutr grain ip4, ifqc, gk_Blower_grainDensity, gk_Blower_grainAmplitudeRange, gk_Blower_grainFrequencyRange, gk_Blower_grainDuration, igrtab, iwintab, 5
a_signal = aoutl + aoutr
i_attack = .002
i_release = 0.01
xtratim i_attack + i_release
a_declicking linsegr 0, i_attack, 1, i_sustain, 1, i_release, 0
a_signal = a_signal * i_amplitude * a_declicking * k_gain
; Matched to ZakianFlute: 12.88 dB above the shared 0.7*20000 scale.
a_signal *= 70000
i_blower_lp = ifqc * 6.0
if i_blower_lp > 3500 then
    i_blower_lp = 3500
endif
if i_blower_lp < 900 then
    i_blower_lp = 900
endif
a_signal butterlp a_signal, i_blower_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right

prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
endin

gk_ChebyshevMelody_level init 1.5
gi_ChebyshevMelody_attack init 0.003
gi_ChebyshevMelody_release init 0.01
gk_ChebyshevMelody_midi_dynamic_range init 127
gk_ChebyshevMelody_level init 1.5
; Softer waveshape transfer + fewer driver partials (anti-alias).
gi_ChebyshevMelody_chebyshev ftgen 0, 0, 65537, -7, -1, 180, 0.08, 140, 0, 180, 0
gi_ChebyshevMelody_sine ftgen 0, 0, 65537, 10, 1
gi_ChebyshevMelody_cook3 ftgen 0, 0, 65537, 10, 1, .28, 0.1, 0.04, 0.015
instr ChebyshevMelody, 2
;/////////////////////////////////////////////////////
; Original by Jon Nelson.
; Adapted by Michael Gogins.
;/////////////////////////////////////////////////////
i_instrument = p1
i_time = p2
i_sustain = p3
xtratim gi_ChebyshevMelody_attack + gi_ChebyshevMelody_release
i_midi_key = p4
i_midi_dynamic_range = i(gk_ChebyshevMelody_midi_dynamic_range)
i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.6 - i_midi_dynamic_range / 2)
; Spatial location is specified in Ambisonic coordinates.
k_space_front_to_back = p6
; AKA stereo pan.
k_space_left_to_right = p7
k_space_bottom_to_top = p8
i_phase = p9
i_frequency = cpsmidinn(i_midi_key)
; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
i_level_correction = 72
i_normalization = ampdb(-i_level_correction) / 2
i_amplitude = ampdb(i_midi_velocity) * i_normalization
k_gain = ampdb(gk_ChebyshevMelody_level)

iattack = .01
isustain = p3
irelease = .01
p3 = iattack + isustain + irelease
iHz = cpsmidinn(i_midi_key)
iamplitude = ampdb(i_midi_velocity) * 7.
ip6 = gi_ChebyshevMelody_chebyshev
kHz = k(iHz)
idB = i_midi_velocity
i1 = iHz
k100 randi 1,0.05
ak101 poscil 1, 5 + k100, gi_ChebyshevMelody_sine
ak102 linseg 0, .5, 1, p3, 1
k100 = i1 + (ak101 * ak102)
; Envelope for driving oscillator.
ip3 init 3.0
; k1 linenr 0.5, ip3 * .3, ip3 * 2, 0.01
ak1 linseg 0, ip3 * .3, .5, ip3 * 2, 0.01, isustain, 0.01, irelease, 0
; k2 line 1, p3, .5
ak2 linseg 1.0, ip3, .5, isustain, .5, irelease, 0
ak1 = ak2 * ak1
; Amplitude envelope.
ak10 expseg 0.0001, iattack, 1.0, isustain, 0.8, irelease, .0001
ak10 = (ak10 - .0001)
; Power to partials (lower FM index to cut sideband aliasing).
k20 linseg 1.05, iattack, 1.12, (i_sustain + irelease), 1.05
; a1-3 are for cheby with p6=1-4
a1 poscil ak1, k100 - .25, gi_ChebyshevMelody_cook3
; Bandlimit the driver before the waveshape table.
a1 butterlp a1, limit(iHz * 6.0, 900, 6000)
; Tables a1 to fn13, others normalize,
a2 tablei a1, ip6, 1, .5
a3 balance a2, a1
; Milder FM carrier mix; more sine foundation.
a4 foscili 1, k100 + .04, 1, 2.000, k20, gi_ChebyshevMelody_sine
a5 poscil 1, k100, gi_ChebyshevMelody_sine
a6 = ((a3 * .08) + (a4 * .06) + (a5 * .86)) * ak10
a7 comb a6, .5, 1 / i1
a8 = (a6 * .92) + (a7 * .08)
asignal balance a8, a1
a_declicking linsegr 0, gi_ChebyshevMelody_attack, 1, i_sustain, 1, gi_ChebyshevMelody_release, 0
a_signal = asignal * i_amplitude * a_declicking * k_gain
; Matched to ZakianFlute's sustained level: 14.59 dB above the shared 0.7*20000 scale.
a_signal *= 82000
i_cml_lp = iHz * 7.0
if i_cml_lp > gi_Flute_pre_reverb_lp then
    i_cml_lp = gi_Flute_pre_reverb_lp
endif
if i_cml_lp < 1000 then
    i_cml_lp = 1000
endif
a_signal butterlp a_signal, i_cml_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right

prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
endin

gk_ChebyshevPoly_level init 2.0
gk_ChebyshevPoly_Coefficient1 init .55
gk_ChebyshevPoly_Coefficient2 init .95
gk_ChebyshevPoly_Coefficient3 init 0
gk_ChebyshevPoly_Coefficient4 init .05
gk_ChebyshevPoly_Coefficient5 init .008
gk_ChebyshevPoly_Coefficient6 init .005
gk_ChebyshevPoly_Coefficient7 init .004
gk_ChebyshevPoly_Coefficient8 init .03
gk_ChebyshevPoly_Coefficient9 init .004
gk_ChebyshevPoly_Coefficient10 init .015
gi_ChebyshevPoly_attack init 0.003
gi_ChebyshevPoly_release init 0.01
gk_ChebyshevPoly_midi_dynamic_range init 127
gi_ChebyshevPoly_sine ftgen 0, 0, 65536, 10, 1
instr ChebyshevPoly, 4
;////////////////////////////////////////////
; Original by Hans Mikelson.
; Adapted by Michael Gogins.
;////////////////////////////////////////////
i_instrument = p1
i_time = p2
; One of the envelopes in this instrument should be releasing, and use this:
i_sustain = p3
xtratim gi_ChebyshevPoly_attack + gi_ChebyshevPoly_release
i_midi_key = p4
i_midi_dynamic_range = i(gk_ChebyshevPoly_midi_dynamic_range)
i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.6 - i_midi_dynamic_range / 2)
k_space_front_to_back = p6
k_space_left_to_right = p7
k_space_bottom_to_top = p8
i_phase = p9
i_frequency = cpsmidinn(i_midi_key)
; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
i_level_correction = 78.3
i_normalization = ampdb(-i_level_correction) / 2
i_amplitude = ampdb(i_midi_velocity) * i_normalization
k_gain = ampdb(gk_ChebyshevPoly_level)
if p3 > 0 then
iattack init p3 / 4.0
idecay init p3 / 4.0
else
iattack init 1 / 4.0
idecay init 1 / 4.0
endif
aenvelope transegr 0.0, iattack / 2.0, 2.5, i_amplitude / 2.0, iattack / 2.0, -2.5, i_amplitude, i_sustain, 0.0, i_amplitude, idecay / 2.0, 2.5, i_amplitude / 2.0, idecay / 2.0, -2.5, 0.
a_signal poscil3 1, i_frequency, gi_ChebyshevPoly_sine
a_signal chebyshevpoly a_signal, 0, gk_ChebyshevPoly_Coefficient1, gk_ChebyshevPoly_Coefficient2, gk_ChebyshevPoly_Coefficient3, gk_ChebyshevPoly_Coefficient4, gk_ChebyshevPoly_Coefficient5, gk_ChebyshevPoly_Coefficient6, gk_ChebyshevPoly_Coefficient7, gk_ChebyshevPoly_Coefficient8, gk_ChebyshevPoly_Coefficient9, gk_ChebyshevPoly_Coefficient10
; Key-tracked LP after polynomial waveshaping.
i_cpoly_lp = i_frequency * 6.5
if i_cpoly_lp > gi_Flute_pre_reverb_lp then
    i_cpoly_lp = gi_Flute_pre_reverb_lp
endif
if i_cpoly_lp < 900 then
    i_cpoly_lp = 900
endif
a_signal butterlp a_signal, i_cpoly_lp
a_signal *= aenvelope
a_declicking linsegr 0, gi_ChebyshevPoly_attack, 1, i_sustain, 1, gi_ChebyshevPoly_release, 0
a_signal = a_signal * i_amplitude * a_declicking * k_gain
; Matched to ZakianFlute: 21.73 dB above the shared 0.7*20000 scale.
a_signal *= 190000
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right

prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
endin

gk_FMModulatedChorus_level init 1.5
gi_FMModulatedChorus_attack init 0.003
gi_FMModulatedChorus_release init 0.01
gk_FMModulatedChorus_midi_dynamic_range init 127
gi_FMModulatedChorus_ln ftgen 0, 0, 65536, -12, 20.0 ; Unscaled ln(I(x)) from 0 to 20.0.
gi_FMModulatedChorus_cosine ftgen 0, 0, 65536, 11, 1 ; Cosine wave. Get that noise down on the most widely used table!
gi_FMModulatedChorus_sine ftgen 0, 0, 65536, 10, 1
instr FMModulatedChorus, 8
;////////////////////////////////////////////
; Original by Hans Mikelson.
; Adapted by Michael Gogins.
;////////////////////////////////////////////
i_instrument = p1
i_time = p2
i_sustain = p3
xtratim gi_FMModulatedChorus_attack + gi_FMModulatedChorus_release
i_duration = p3
i_midi_key = p4
i_midi_dynamic_range = i(gk_FMModulatedChorus_midi_dynamic_range)
i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.6 - i_midi_dynamic_range / 2)
k_space_front_to_back = p6
k_space_left_to_right = p7
k_space_bottom_to_top = p8
i_phase = p9
i_frequency = cpsmidinn(i_midi_key)
; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
i_level_correction = 85.2
i_normalization = ampdb(-i_level_correction) / 2
i_amplitude = ampdb(i_midi_velocity) * i_normalization
k_gain = ampdb(gk_FMModulatedChorus_level)

i_modr_start = 0.25
i_modr_end = 1.35
; shift it.
ishift = 4.0 / 12000
; convert parameter 5 to oct.
ioct = i_midi_key
akadsr linsegr 0, gi_FMModulatedChorus_attack, 1, i_sustain, 1, gi_FMModulatedChorus_release, 0
; Lower peak index (was 5→2) to shrink FM sideband aliases.
akmodi linseg 0, gi_FMModulatedChorus_attack, 2.4, i_sustain, 1.1, gi_FMModulatedChorus_release, 0
; r moves from i_modr_start to i_modr_end in p3 secs.
akmodr linseg i_modr_start, i_sustain, i_modr_end
a1 = akmodi * (akmodr - 1 / akmodr) / 2
; a1*2 is argument normalized from 0-1.
a1ndx = abs(a1 * 2 / 20)
a2 = akmodi * (akmodr + 1 / akmodr) / 2
a3 tablei a1ndx, gi_FMModulatedChorus_ln, 1
ao1 oscili a1, i_frequency, gi_FMModulatedChorus_cosine
a4 = exp(-0.5 * a3 + ao1)
; Cosine
ao2 oscili a2 * i_frequency, i_frequency, gi_FMModulatedChorus_cosine
; Final output left
aoutl oscili 1 * akadsr * a4, ao2 + cpsmidinn(ioct + ishift), gi_FMModulatedChorus_sine
; Final output right
aoutr oscili 1 * akadsr * a4, ao2 + cpsmidinn(ioct - ishift), gi_FMModulatedChorus_sine
asignal = aoutl + aoutr
a_signal = asignal * i_amplitude

a_declicking linsegr 0, gi_FMModulatedChorus_attack, 1, i_sustain, 1, gi_FMModulatedChorus_release, 0
a_signal = a_signal * i_amplitude * a_declicking * k_gain
; Matched to ZakianFlute: 30.40 dB above the shared 0.7*20000 scale.
a_signal *= 520000
i_fm_lp = i_frequency * 7.0
if i_fm_lp > gi_Flute_pre_reverb_lp then
    i_fm_lp = gi_Flute_pre_reverb_lp
endif
if i_fm_lp < 1000 then
    i_fm_lp = 1000
endif
a_signal butterlp a_signal, i_fm_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right

prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
endin

gk_Shiner_midi_dynamic_range init 127
gk_Shiner_attack init .0125
gk_Shiner_release init .0125
gk_Shiner_level init 2.0
instr Shiner, 3
i_instrument = p1
i_time = p2
i_duration = p3
i_midi_key = p4
i_midi_dynamic_range = i(gk_Shiner_midi_dynamic_range)
i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
k_space_front_to_back = p6
k_space_left_to_right = p7
k_space_bottom_to_top = p8
i_phase = p9
i_frequency = cpsmidinn(i_midi_key)
; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
i_level_correction = 92
i_normalization = ampdb(-i_level_correction) / 2
i_amplitude = ampdb(i_midi_velocity) * i_normalization
k_gain = ampdb(gk_Shiner_level)

iattack = i(gk_Shiner_attack)
idecay = i(gk_Shiner_release)
isustain = p3 - i(gk_Shiner_attack)
xtratim iattack + idecay
kenvelope transeg 0.0, iattack / 2.0, 1.5, i_amplitude / 2.0, iattack / 2.0, -1.5, i_amplitude, isustain, 0.0, i_amplitude, idecay / 2.0, 1.5, i_amplitude / 2.0, idecay / 2.0, -1.5, 0
ihertz = cpsmidinn(i_midi_key)
gk_Harmonics = 1 * 8
; vco2 triangle is already band-limited; still key-track LP after.
asignal vco2 kenvelope * 3.2, ihertz, 12
kgain = ampdb(gk_Shiner_level) * .5
adamping linseg 0, 0.03, 1, p3 - 0.1, 1, 0.07, 0
a_signal = asignal * kgain * adamping
; Matched to ZakianFlute's sustained level: 10.65 dB above the shared 0.7*20000 scale.
a_signal *= 52000
i_shiner_lp = ihertz * 8.0
if i_shiner_lp > 4500 then
    i_shiner_lp = 4500
endif
if i_shiner_lp < 1100 then
    i_shiner_lp = 1100
endif
a_signal butterlp a_signal, i_shiner_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right
prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
endin

gk_FilteredSines_level init 1.5
gi_FilteredSines_attack init 1
gi_FilteredSines_release init 1
instr FilteredSines, 9
; Author: Michael Bergeman
; Modified by: Michael Gogins
xtratim gi_FilteredSines_attack + gi_FilteredSines_release
i_instrument = p1
i_time = p2
i_duration = p3
i_midi_key = p4
i_midi_velocity = p5
k_space_front_to_back = p6
k_space_left_to_right = p7
k_space_bottom_to_top = p8
i_phase = p9
i_overall_amps = 166
i_normalization = ampdb(-i_overall_amps) / 2
i_amplitude = ampdb(i_midi_velocity) * i_normalization
i_frequency = cpsmidinn(i_midi_key)
k_gain = ampdb(gk_FilteredSines_level)
kHz = k(i_frequency)
koctave = octcps(kHz)
iattack init gi_FilteredSines_attack
isustain init p3
irelease init gi_FilteredSines_release
idb = 1.5
; Truncate upper Bergeman partials that alias under bp sweeps.
ibergeman ftgenonce 0, 0, 65537, 10, .28, 1, .55, .4, .35, .2, .04, .12, 0.05
ip5 = ibergeman
ip3 = 5.0
ip6 = 0.9
ip7 = 1.4
kp8 = cpsoct(koctave - .01)
kp9 = cpsoct(koctave + .01)
isc = idb * .333
k1 linseg 40, ip3, 800, p3, 800, 0.06, 0.0
k2 linseg 440, ip3, 220, p3, 220, 0.06, 0.0
k3 linseg 0.0, ip6, 800, ip7, 200.0, p3, 200, 0.06, 0.0
k4 linseg 800, ip3, 40, p3, 40, 0.06, 0.0
k5 linseg 220, ip3, 440, p3, 440, 0.06, 0.0
k6 linseg isc, ip6, p3, ip7, p3, 0.06, 0.0
k7 linseg 0.0, ip6, 1, ip7, .3, p3, .1, 0.06, 0.0
a5 poscil k3, kp8, ip5
a6 poscil k3, kp8 * 0.999, ip5
a7 poscil k3, kp8 * 1.001, ip5
a1 = a5 + a6 + a7
a8 poscil k6, kp9, ip5
a9 poscil k6, kp9 * 0.999, ip5
a10 poscil k6, kp9 * 1.001, ip5
a11 = a8 + a9 + a10
a2 butterbp a1, k1, 40
a3 butterbp a2, k5, k2 * 0.8
a4 balance a3, a1
a12 butterbp a11, k4, 40
a13 butterbp a12, k2, k5 * 0.8
a14 balance a13, a11
a15 reverb2 a4, 5, 0.3
a16 reverb2 a4, 4, 0.2
a17 = (a15 + a4) * k7
a18 = (a16 + a4) * k7
a_signal = (a17 + a18)
i_attack = .002
i_sustain = p3
i_release = 0.01
a_declicking linsegr 0, i_attack, 1, i_sustain, 1, i_release, 0
a_signal = a_signal * i_amplitude * a_declicking * k_gain * 1.88
; Matched to ZakianFlute's sustained level: 32.18 dB above the shared 0.7*20000 scale.
a_signal *= 620000
i_fs_lp = i_frequency * 6.0
if i_fs_lp > 4000 then
    i_fs_lp = 4000
endif
if i_fs_lp < 800 then
    i_fs_lp = 800
endif
a_signal butterlp a_signal, i_fs_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right

prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
endin

; FMWaterbell: sustained FM bell tone for the canon. Harmonic ratios only,
; so the just intonation of the pitch is preserved. A tolling, lingering
; attack: a very bright FM strike (high index) like a struck bell, a soft
; sub-octave hum, and high harmonic strike partials (5, 6, 8 and 10 times the
; fundamental) that ring on for several seconds with a slow, decaying tolling
; swell, then fall away to a soft sine-like body. A detuned twin and a high
; shimmer partial give the watery motion.
gk_FMWaterbell_level init 2.5
gi_FMWaterbell_attack init 0.005
gi_FMWaterbell_release init 0.8
gi_FMWaterbell_sine ftgen 0, 0, 65537, 10, 1
instr FMWaterbell, 5
i_instrument = p1
i_time = p2
i_duration = p3
i_midi_key = p4
i_midi_velocity = p5
k_space_front_to_back = p6
k_space_left_to_right = p7
k_space_bottom_to_top = p8
i_phase = p9
i_frequency = cpsmidinn(i_midi_key)
; Level chosen to sit with the other canon instruments (about Droner's scale).
i_overall_amps = 82
i_normalization = ampdb(-i_overall_amps) / 2
i_amplitude = ampdb(i_midi_velocity) * i_normalization
k_gain = ampdb(gk_FMWaterbell_level)
xtratim gi_FMWaterbell_release
i_sustain = p3
; Strike-to-body index envelope: very bright toll, lingering down to the body.
kindex linseg 6.0, 0.1, 3.6, 1.8, 1.6, i_sustain + gi_FMWaterbell_release, 0.7
; Slow shimmer on the detuned twin.
kshimmer randi 0.15, 0.7, 0.5
a1 foscili 1, i_frequency, 1, 1, kindex, gi_FMWaterbell_sine
a2 foscili 1, i_frequency * 1.0006 + kshimmer, 1, 1, kindex * 0.9, gi_FMWaterbell_sine
a3 foscili 1, i_frequency * 2, 1, 3, kindex * 0.4, gi_FMWaterbell_sine
a4 poscil3 1, i_frequency * 4, gi_FMWaterbell_sine
; High chiming strike partials (harmonics 5, 6, 8, 10) that linger for several seconds.
kstrike expseg 1, 3.5, 0.001, i_sustain + gi_FMWaterbell_release, 0.001
kstrikehi expseg 1, 2.2, 0.001, i_sustain + gi_FMWaterbell_release, 0.001
; Tolling swell: a slow pulse (about 0.9 Hz) whose depth dies away with the strike.
ktolldepth expseg 0.35, 3.5, 0.005, i_sustain + gi_FMWaterbell_release, 0.005
ktoll poscil ktolldepth, 0.9, gi_FMWaterbell_sine
astrike poscil3 1, i_frequency * 5, gi_FMWaterbell_sine
astrike2 poscil3 1, i_frequency * 6, gi_FMWaterbell_sine
astrike3 poscil3 1, i_frequency * 8, gi_FMWaterbell_sine
astrike4 poscil3 1, i_frequency * 10, gi_FMWaterbell_sine
astrikemix = ((astrike * 0.55 + astrike2 * 0.3) * (kstrike - 0.001) + (astrike3 * 0.25 + astrike4 * 0.12) * (kstrikehi - 0.001)) * (1 + ktoll)
; Soft sub-octave hum under the strike, an exact just octave below.
ahum poscil3 1, i_frequency * 0.5, gi_FMWaterbell_sine
ahummix = ahum * (kstrike - 0.001) * (1 + ktoll)
kshimenv linseg 1, 1.5, 0.25, i_sustain + gi_FMWaterbell_release, 0.15
asignal = a1 * 0.36 + a2 * 0.30 + a3 * 0.18 * kshimenv + a4 * 0.08 * kshimenv + astrikemix * 0.22 + ahummix * 0.05
a_declicking linsegr 0, gi_FMWaterbell_attack, 1, i_sustain, 1, gi_FMWaterbell_release, 0
a_signal = asignal * a_declicking * i_amplitude * k_gain * 1.4
a_signal *= 36000
; Allow a little more of the high chime through than the other canon voices.
i_wb_lp = i_frequency * 8.0
if i_wb_lp > gi_Flute_pre_reverb_lp then
    i_wb_lp = gi_Flute_pre_reverb_lp
endif
if i_wb_lp < 1400 then
    i_wb_lp = 1400
endif
a_signal butterlp a_signal, i_wb_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right

prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
endin

; Same voice as drone.csd instr 1: GEN10 harmonics, then distort(..., 0.125, f2).
instr SwirlPad, 1
    i_midi_key = p4
    ivelocity = p5
    ipan = p7
    i_frequency = cpsmidinn(i_midi_key)
    iamp = ampdb(ivelocity) * ampdb(i(gk_SwirlPad_level))
    ; Keep blooms soft, but short enough that section 3 reaches full level
    ; before the canon/reverb wash has died away.
    iattack = 5
    idecay = 8
    if p3 < 12 then
        iattack = p3 * 0.4
        idecay = p3 * 0.4
    endif
    if iattack < 2 then
        iattack = 2
    endif
    if idecay < 3 then
        idecay = 3
    endif
    p3 = p3 + (iattack + idecay) / 2.0
    isustain = p3 - (iattack + idecay)
    if isustain < 0.05 then
        isustain = 0.05
    endif
    kenvelope transeg 0.0, iattack, 0.0, iamp, isustain, 0.0, iamp, idecay, 0.0, 0.0
    asignal poscil3 kenvelope, i_frequency, gi_Swirl_harm
    ; Bandlimit before distort so foldover cannot invent new partials.
    i_swirl_pre = i_frequency * 5.5
    if i_swirl_pre > 5000 then
        i_swirl_pre = 5000
    endif
    if i_swirl_pre < 700 then
        i_swirl_pre = 700
    endif
    asignal butterlp asignal, i_swirl_pre
    ; The voice was tuned with distort at 0dbfs = 20000; with 0dbfs = 1 scale
    ; the signal down so distort sees the same relative drive, then restore.
    asignal = asignal / 20000
    asignal distort asignal, gi_Swirl_distort_drive, gi_Swirl_distort
    asignal = asignal * 20000
    ; Unload waveshape / alias energy before the shared reverb send.
    asignal butterlp asignal, gi_Swirl_pre_reverb_lp
    asignal butterlp asignal, limit(i_frequency * 8.0, 900, gi_Swirl_pre_reverb_lp)
    aleft, aright pan2 asignal, ipan
    outleta "outleft", aleft
    outleta "outright", aright
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", \
           nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
endin


</CsInstruments>
<CsScore>
; Notes are generated by the cloud7-score generator in CsMeta.
</CsScore>
</CsoundSynthesizer>
