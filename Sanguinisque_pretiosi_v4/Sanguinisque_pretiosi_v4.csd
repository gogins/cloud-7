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
cantus onsets: bass re-attacks every note; upper voices may tie. Each voice
has its own pan: bass just left of middle, cantus or highest voice just
right of middle, the others alternating further to the sides.

The final Em hold lasts twice the earlier phrase holds (6 vs 3 beats). After
it completes, a four-voice canon enters at delays of 4/3 beat: each voice
begins on its tone of that final Em chord (E Phrygian); only the next
movement modulates up 4 semitones to just G-sharp Phrygian. A bridging
G-sharp hold then yields to section 3 back in E Phrygian, with quartal
voices under the cantus as the high voice (just right of middle).

v4 keeps that form and removes the metallic upper sheen: milder SwirlPad
harmonics and distort, darker SwirlPad and reverb lowpasses, lower Droner
4th and 6th partials, lower ChebyshevPoly high coefficients, and a second
butterlp after every post-waveshape lowpass.
</CsLicense>
<CsMeta cloud7-prompt>
Pange Lingua in just E Phrygian. Sections 1 and 3 use SwirlPad; the middle canon uses ChebyshevMelody, Shiner, ChebyshevPoly, and Droner. Keep the studio form, just intonation, pans, loudness, and 0dbfs. Remove the metallic sheen in the upper frequencies.
</CsMeta>
<CsMeta cloud7-controls>
folder Master
gk_MasterOutput_level -50 50 -9.275859
folder Reverb
gk_DroneField_feedback 0 1 0.93031
gk_DroneField_wet 0 1 0.8
gk_DroneField_frequency_cutoff 0 20000 4800
gi_Flute_pre_reverb_lp 200 12000 2844.710064
folder SwirlPad
gk_SwirlPad_level -50 50 27.5
gi_Swirl_pre_reverb_lp 200 8000 3200
gi_Swirl_distort_drive 0 0.2 0.04
folder ChebyshevMelody
gk_ChebyshevMelody_level -50 50 1.5
gi_ChebyshevMelody_attack 0 0.2 0.003
gi_ChebyshevMelody_release 0 0.2 0.01
gk_ChebyshevMelody_midi_dynamic_range 0 127 127
folder Shiner
gk_Shiner_level -50 50 2
gk_Shiner_attack 0 0.2 0.0125
gk_Shiner_release 0 0.2 0.0125
gk_Shiner_midi_dynamic_range 0 127 127
folder ChebyshevPoly
gk_ChebyshevPoly_level -50 50 2
gk_ChebyshevPoly_Coefficient1 0 1 0.55
gk_ChebyshevPoly_Coefficient2 0 1 0.70
gk_ChebyshevPoly_Coefficient3 0 1 0
gk_ChebyshevPoly_Coefficient4 0 1 0.02
gk_ChebyshevPoly_Coefficient5 0 1 0.004
gk_ChebyshevPoly_Coefficient6 0 1 0.002
gk_ChebyshevPoly_Coefficient7 0 1 0.002
gk_ChebyshevPoly_Coefficient8 0 1 0.012
gk_ChebyshevPoly_Coefficient9 0 1 0.002
gk_ChebyshevPoly_Coefficient10 0 1 0.006
gi_ChebyshevPoly_attack 0 0.2 0.003
gi_ChebyshevPoly_release 0 0.2 0.01
gk_ChebyshevPoly_midi_dynamic_range 0 127 127
folder Droner
gk_Droner_level -50 50 2.5
gk_Droner_partial1 0 1 0.025061
gk_Droner_partial2 0 1 0.104688
gk_Droner_partial3 0 1 0.081937
gk_Droner_partial4 0 1 0.08
gk_Droner_partial5 0 1 0.04
gk_Droner_partial6 0 1 0
gk_Droner_partial7 0 1 0
gk_Droner_partial8 0 1 0
gk_Droner_partial9 0 1 0
gk_Droner_partial10 0 1 0
gi_Droner_waveform 0 2 0 1
</CsMeta>
<CsMeta cloud7-score>
async function () {
    const tempo = 25.111111;
    const legato = 1.5;
    const cantusDb = 3;
    const canonEnd = 147;
    const canonLegato = 1.5;
    const canonSectionDb = -4;
    const db = { bass: 6, bari: 4, tenor: 2, alto: 0 };
    const pan = { bass: 0.42, bari: 0.72, tenor: 0.28, alto: 0.86, cantus: 0.58 };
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
        } else if (indx <= 1) tones = [28, 35, 43, 52];
        else if (indx <= 6) tones = [28, 35, 43, 50];
        else if (indx <= 13) tones = [24, 31, 40, 47];
        else if (indx <= 18) tones = [21, 28, 36, 43];
        else if (indx <= 26) tones = [28, 35, 43, 50];
        else if (indx <= 34) tones = [26, 33, 41, 48];
        else if (indx <= 38) tones = [29, 36, 45, 52];
        else if (indx <= 42) tones = [19, 26, 35, 41];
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
        add(1, ist, idu + legato, imid, ivel, pan.cantus, 4, cantusDb);
    }
    add(1, 67, 6.0000, 28, 42, pan.bass, 4, db.bass);
    add(1, 67, 7.3333, 35, 40, pan.bari, 4, db.bari);
    add(1, 67, 8.6667, 43, 38, pan.tenor, 4, db.tenor);
    add(1, 67, 10.0000, 50, 36, pan.alto, 4, db.alto);
    const canon = [
        [73, -24, pan.bass, 8, -1.97, -20, 1],
        [74.3333, -17, pan.bari, 8, 3.23, -13, 2],
        [75.6667, -9, pan.tenor, 8, 5.74, -5, 3],
        [77, -2, pan.cantus, 8, 4.50, 2, 5],
        [78.3333, -12, pan.alto, 8, 3.64, -8, 5]
    ];
    for (const [entry, xpose, panValue, tonic, extraDb, xposeAlt, flute] of canon) {
        scheduleCantus(entry, xpose, panValue, 4, 1, canonLegato, extraDb + canonSectionDb, xposeAlt, tonic, flute);
    }
    add(1, 147, 6, 68, 62, pan.cantus, 8, cantusDb);
    add(1, 147, 6, 44, 54, pan.bass, 8, db.bass);
    add(1, 147, 6, 49, 52, pan.bari, 8, db.bari);
    add(1, 147, 6, 54, 50, pan.tenor, 8, db.tenor);
    add(1, 147, 6, 59, 50, pan.alto, 8, db.alto);
    scheduleCantus(153, 0, pan.cantus, 4, 1.05, 1.5, 3, 0, 0, 0);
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
; Same full-scale convention as drone.csd so distort sees the same drive.
0dbfs = 20000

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
connect "Droner", "outleft",  "DroneField",   "inleft"
connect "Droner", "outright", "DroneField",   "inright"
connect "DroneField", "outleft",  "MasterOutput", "inleft"
connect "DroneField", "outright", "MasterOutput", "inright"

alwayson "DroneField"
alwayson "MasterOutput"

gk_DroneField_feedback chnexport "gk_DroneField_feedback", 3
gk_DroneField_wet chnexport "gk_DroneField_wet", 3
gk_DroneField_frequency_cutoff chnexport "gk_DroneField_frequency_cutoff", 3
gi_Flute_pre_reverb_lp chnexport "gi_Flute_pre_reverb_lp", 3
gk_SwirlPad_level chnexport "gk_SwirlPad_level", 3
gi_Swirl_pre_reverb_lp chnexport "gi_Swirl_pre_reverb_lp", 3
gi_Swirl_distort_drive chnexport "gi_Swirl_distort_drive", 3
gk_ChebyshevMelody_level chnexport "gk_ChebyshevMelody_level", 3
gi_ChebyshevMelody_attack chnexport "gi_ChebyshevMelody_attack", 3
gi_ChebyshevMelody_release chnexport "gi_ChebyshevMelody_release", 3
gk_ChebyshevMelody_midi_dynamic_range chnexport "gk_ChebyshevMelody_midi_dynamic_range", 3
gk_Shiner_level chnexport "gk_Shiner_level", 3
gk_Shiner_attack chnexport "gk_Shiner_attack", 3
gk_Shiner_release chnexport "gk_Shiner_release", 3
gk_Shiner_midi_dynamic_range chnexport "gk_Shiner_midi_dynamic_range", 3
gk_ChebyshevPoly_level chnexport "gk_ChebyshevPoly_level", 3
gk_ChebyshevPoly_Coefficient1 chnexport "gk_ChebyshevPoly_Coefficient1", 3
gk_ChebyshevPoly_Coefficient2 chnexport "gk_ChebyshevPoly_Coefficient2", 3
gk_ChebyshevPoly_Coefficient3 chnexport "gk_ChebyshevPoly_Coefficient3", 3
gk_ChebyshevPoly_Coefficient4 chnexport "gk_ChebyshevPoly_Coefficient4", 3
gk_ChebyshevPoly_Coefficient5 chnexport "gk_ChebyshevPoly_Coefficient5", 3
gk_ChebyshevPoly_Coefficient6 chnexport "gk_ChebyshevPoly_Coefficient6", 3
gk_ChebyshevPoly_Coefficient7 chnexport "gk_ChebyshevPoly_Coefficient7", 3
gk_ChebyshevPoly_Coefficient8 chnexport "gk_ChebyshevPoly_Coefficient8", 3
gk_ChebyshevPoly_Coefficient9 chnexport "gk_ChebyshevPoly_Coefficient9", 3
gk_ChebyshevPoly_Coefficient10 chnexport "gk_ChebyshevPoly_Coefficient10", 3
gi_ChebyshevPoly_attack chnexport "gi_ChebyshevPoly_attack", 3
gi_ChebyshevPoly_release chnexport "gi_ChebyshevPoly_release", 3
gk_ChebyshevPoly_midi_dynamic_range chnexport "gk_ChebyshevPoly_midi_dynamic_range", 3
gk_Droner_level chnexport "gk_Droner_level", 3
gk_Droner_partial1 chnexport "gk_Droner_partial1", 3
gk_Droner_partial2 chnexport "gk_Droner_partial2", 3
gk_Droner_partial3 chnexport "gk_Droner_partial3", 3
gk_Droner_partial4 chnexport "gk_Droner_partial4", 3
gk_Droner_partial5 chnexport "gk_Droner_partial5", 3
gk_Droner_partial6 chnexport "gk_Droner_partial6", 3
gk_Droner_partial7 chnexport "gk_Droner_partial7", 3
gk_Droner_partial8 chnexport "gk_Droner_partial8", 3
gk_Droner_partial9 chnexport "gk_Droner_partial9", 3
gk_Droner_partial10 chnexport "gk_Droner_partial10", 3
gi_Droner_waveform chnexport "gi_Droner_waveform", 3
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
; Canon voices only (ZakianFlute): section trim vs accomp/final section.
gi_Justly_canon_section_db init -4.0
; Voice ladder (dB): each lower accomp voice +2 vs the one above (alto = 0).
; Cantus is +gi_Justly_cantus_db above alto. Canon p11 vs top voice matches
; accomp vs cantus: (6/4/2/0) − 3 → +3/+1/−1/0.
gi_Justly_db_bass init 6
gi_Justly_db_bari init 4
gi_Justly_db_tenor init 2
gi_Justly_db_alto init 0
; Stereo: bass just left of middle, cantus/highest just right of middle,
; other voices alternating further to the sides. pan2: 0 left, 1 right.
gi_Justly_pan_cantus init 0.58
gi_Justly_pan_bass init 0.42
gi_Justly_pan_bari init 0.72
gi_Justly_pan_tenor init 0.28
gi_Justly_pan_alto init 0.86
; Pre-reverb send lowpass (Hz): unload alias energy before the tank.
gi_Swirl_pre_reverb_lp init 3200
gi_Flute_pre_reverb_lp init 2844.710064
; Soft distort drive; less grit / foldover on mid-high notes.
gi_Swirl_distort_drive init 0.04
; Fewer high partials before distort.
gi_Swirl_harm ftgen 0, 0, 65536, 10, 1, 0, 0, 0.28, 0, 0.10
; Milder Chebyshev transfer. The 0.16 trim after distort keeps the
; original peak, because this table otherwise raises the output.
gi_Swirl_distort ftgen 0, 0, 65536, 13, 1, 1, 0, 0.7, 0, 0.15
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
           "DroneField", p1, p2, p3, p4, p5, p7, active(p1)
endin

instr MasterOutput
    aleft inleta "inleft"
    aright inleta "inright"
    k_gain = ampdb(gk_MasterOutput_level)
    prints "Master gain: %f\n", ampdb(i(gk_MasterOutput_level))
    a_output_left = aleft * k_gain
    a_output_right = aright * k_gain
    outs a_output_left, a_output_right
    ; fout in float; scale 0dbfs=20000 peak toward ~-6 dBFS float files.
    i_amplitude_adjustment = ampdbfs(-6) / 20000
    i_filename_length strlen gS_MasterOutput_filename
    if i_filename_length > 0 then
        prints sprintf("Output filename: %s\n", gS_MasterOutput_filename)
        fout gS_MasterOutput_filename, 18, aleft * i_amplitude_adjustment, aright * i_amplitude_adjustment
    endif
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", \
           "MasterOutput", p1, p2, p3, p4, p5, p7, active(p1)
endin

; From patches/ZakianFlute.inc -- canon-section cantus notes (Lee Zakian / M. Gogins).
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
    ; math, then scale once to this piece's 0dbfs at the output.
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
    a_signal butterlp a_signal, i_flute_lp
    a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
    a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", \
           "ZakianFlute", p1, p2, p3, p4, p5, p7, active(p1)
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
a_signal butterlp a_signal, i_blower_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right

prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", "Blower", p1, p2, p3, p4, p5, p7, active(p1)
;;printks "Blower         i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", 1, p1, p2, p3, p4, p5, p7, active(p1), dbamp(rms(a_out_left)), dbamp(rms(a_out_right))
endin

gk_ChebyshevMelody_level init 1.5
gi_ChebyshevMelody_attack init 0.003
gi_ChebyshevMelody_release init 0.01
gk_ChebyshevMelody_midi_dynamic_range init 127
gk_ChebyshevMelody_level init 1.5
; Softer waveshape transfer + fewer driver partials (anti-alias).
gi_ChebyshevMelody_chebyshev ftgen 0, 0, 65537, -7, -1, 180, 0.08, 140, 0, 180, 0
gi_ChebyshevMelody_sine ftgen 0, 0, 65537, 10, 1
gi_ChebyshevMelody_cook3 ftgen 0, 0, 65537, 10, 1, .16, 0.05, 0.02, 0.006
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
a_signal butterlp a_signal, i_cml_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right

prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", "ChebyshevMelody", p1, p2, p3, p4, p5, p7, active(p1)
;printks "ChebyshevMelody i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", .1, p1, p2, p3, p4, p5, p7, active(p1), dbamp(rms(a_out_left)), dbamp(rms(a_out_right))
endin

gk_ChebyshevPoly_level init 2.0
gk_ChebyshevPoly_Coefficient1 init .55
gk_ChebyshevPoly_Coefficient2 init .70
gk_ChebyshevPoly_Coefficient3 init 0
gk_ChebyshevPoly_Coefficient4 init .02
gk_ChebyshevPoly_Coefficient5 init .004
gk_ChebyshevPoly_Coefficient6 init .002
gk_ChebyshevPoly_Coefficient7 init .002
gk_ChebyshevPoly_Coefficient8 init .012
gk_ChebyshevPoly_Coefficient9 init .002
gk_ChebyshevPoly_Coefficient10 init .006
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
a_signal butterlp a_signal, i_cpoly_lp
a_signal *= aenvelope
a_declicking linsegr 0, gi_ChebyshevPoly_attack, 1, i_sustain, 1, gi_ChebyshevPoly_release, 0
a_signal = a_signal * i_amplitude * a_declicking * k_gain
; Matched to ZakianFlute: 21.73 dB above the shared 0.7*20000 scale.
a_signal *= 190000
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right

prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", "ChebyshevPoly", p1, p2, p3, p4, p5, p7, active(p1)
;;printks "ChebyshevPoly i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", 1, p1, p2, p3, p4, p5, p7, active(p1), dbamp(rms(a_out_left)), dbamp(rms(a_out_right))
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
a_signal butterlp a_signal, i_fm_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right

prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", "FMModulatedChorus", p1, p2, p3, p4, p5, p7, active(p1)
;;printks "FMModulatedChorus i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", 1, p1, p2, p3, p4, p5, p7, active(p1), dbamp(rms(a_out_left)), dbamp(rms(a_out_right))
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
a_signal butterlp a_signal, i_shiner_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right
prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", "Shiner", p1, p2, p3, p4, p5, p7, active(p1)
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
a_signal butterlp a_signal, i_fs_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right

prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", "FilteredSines", p1, p2, p3, p4, p5, p7, active(p1)
endin

gk_Droner_partial1 init .025061
gk_Droner_partial2 init .104688
gk_Droner_partial3 init .081937
gk_Droner_partial4 init .08
gk_Droner_partial5 init .04
gk_Droner_partial6 init 0
gk_Droner_partial7 init 0
gk_Droner_partial8 init 0
gk_Droner_partial9 init 0
gk_Droner_partial10 init 0
gk_Droner_level init 2.5
gi_Droner_waveform init 0
instr Droner, 5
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
; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
i_overall_amps = -20 + 98 + 4
i_normalization = ampdb(-i_overall_amps) / 2
i_amplitude = ampdb(i_midi_velocity) * i_normalization
k_gain = ampdb(gk_Droner_level)
k1 = gk_Droner_partial1
k2 = gk_Droner_partial2
k3 = gk_Droner_partial3
k4 = gk_Droner_partial4
k5 = gk_Droner_partial5
k6 = gk_Droner_partial6
k7 = gk_Droner_partial7
k8 = gk_Droner_partial8
k9 = gk_Droner_partial9
k10 = gk_Droner_partial10
iwaveform = gi_Droner_waveform
iattack = .5
idecay = .5
xtratim iattack + idecay
isustain = p3
aenvelope transegr 0.0, iattack / 2.0, 1.5, 1 / 2.0, iattack / 2.0, -1.5, 1, isustain, 0.0, 1, idecay / 2.0, 1.5, 1 / 2.0, idecay / 2.0, -1.5, 0
ihertz = cpsmidinn(i_midi_key)
isine ftgenonce 0, 0, 65537, 10, 1, 0, .01
if iwaveform == 0 goto i_waveform_0
if iwaveform == 1 goto i_waveform_1
if iwaveform == 2 goto i_waveform_2
i_waveform_0:
asignal poscil3 1, ihertz, isine
goto i_waveform_endif
i_waveform_1:
asignal vco2 1, ihertz, 8 ; integrated saw
goto i_waveform_endif
i_waveform_2:
asignal vco2 1, ihertz, 12 ; triangle
i_waveform_endif:
asignal chebyshevpoly asignal, 0, k1, k2, k3, k4, k5, k6, k7, k8, k9, k10
; Key-tracked LP after chebyshevpoly (and after vco2 paths).
i_droner_lp = ihertz * 6.0
if i_droner_lp > gi_Flute_pre_reverb_lp then
    i_droner_lp = gi_Flute_pre_reverb_lp
endif
if i_droner_lp < 800 then
    i_droner_lp = 800
endif
asignal butterlp asignal, i_droner_lp
asignal butterlp asignal, i_droner_lp
adeclicking linsegr 0, .004, 1, p3 - .014, 1, .1, 0
a_signal = asignal * adeclicking
a_signal = a_signal * i_amplitude * k_gain * 1.4
; Matched to ZakianFlute's sustained level: 7.31 dB above the shared 0.7*20000 scale.
a_signal *= 38000
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_signal butterlp a_signal, gi_Flute_pre_reverb_lp
a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
outleta "outleft", a_out_left
outleta "outright", a_out_right

prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", "Droner", p1, p2, p3, p4, p5, p7, active(p1)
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
    asignal butterlp asignal, i_swirl_pre
    asignal distort asignal, gi_Swirl_distort_drive, gi_Swirl_distort
    asignal *= 0.16
    ; Unload waveshape / alias energy before the shared reverb send.
    asignal butterlp asignal, gi_Swirl_pre_reverb_lp
    asignal butterlp asignal, gi_Swirl_pre_reverb_lp
    asignal butterlp asignal, limit(i_frequency * 8.0, 900, gi_Swirl_pre_reverb_lp)
    asignal butterlp asignal, limit(i_frequency * 8.0, 900, gi_Swirl_pre_reverb_lp)
    aleft, aright pan2 asignal, ipan
    outleta "outleft", aleft
    outleta "outright", aright
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", \
           "SwirlPad", p1, p2, p3, p4, p5, p7, active(p1)
endin


</CsInstruments>
<CsScore>
i 1 3.584071 9.557522 28 69 0 0.42
i 1 3.584071 24.730089 35.01955 67 0 0.72
i 1 3.584071 24.730089 43.156413 65 0 0.28
i 1 3.584071 12.783186 52 63 0 0.86
i 1 3.584071 9.557522 64 66 0 0.58
i 1 8.362832 8.004425 28 67 0 0.42
i 1 8.362832 8.004425 65.117313 64 0 0.58
i 1 10.752212 8.004425 28 66 0 0.42
i 1 10.752212 17.561947 50.175963 60 0 0.86
i 1 10.752212 8.004425 64 63 0 0.58
i 1 13.141593 8.004425 28 65 0 0.42
i 1 13.141593 8.004425 62.175963 62 0 0.58
i 1 15.530974 8.004425 28 68 0 0.42
i 1 15.530974 8.004425 67.156413 65 0 0.58
i 1 17.920354 8.004425 28 67 0 0.42
i 1 17.920354 8.004425 67.156413 64 0 0.58
i 1 20.309735 8.004425 28 68 0 0.42
i 1 20.309735 8.004425 68.98045 65 0 0.58
i 1 22.699115 8.004425 24.136863 69 0 0.42
i 1 22.699115 25.685841 31.156413 67 0 0.72
i 1 22.699115 25.685841 40 65 0 0.28
i 1 22.699115 25.685841 47.01955 63 0 0.86
i 1 22.699115 8.004425 72.136863 66 0 0.58
i 1 25.088496 10.752212 24.136863 69 0 0.42
i 1 25.088496 10.752212 72.136863 66 0 0.58
i 1 31.061947 7.765487 24.136863 68 0 0.42
i 1 31.061947 7.765487 72.136863 65 0 0.58
i 1 33.451328 7.765487 24.136863 69 0 0.42
i 1 33.451328 7.765487 74.175963 66 0 0.58
i 1 35.840708 7.765487 24.136863 67 0 0.42
i 1 35.840708 7.765487 72.136863 64 0 0.58
i 1 38.230089 7.765487 24.136863 66 0 0.42
i 1 38.230089 7.765487 72.136863 63 0 0.58
i 1 40.619469 7.765487 24.136863 67 0 0.42
i 1 40.619469 7.765487 71.01955 64 0 0.58
i 1 43.00885 7.765487 20.98045 66 0 0.42
i 1 43.00885 20.309735 28 64 0 0.72
i 1 43.00885 20.309735 36.136863 62 0 0.28
i 1 43.00885 20.309735 43.156413 60 0 0.86
i 1 43.00885 7.765487 68.98045 63 0 0.58
i 1 45.39823 7.765487 20.98045 68 0 0.42
i 1 45.39823 7.765487 72.136863 65 0 0.58
i 1 47.787611 7.765487 20.98045 67 0 0.42
i 1 47.787611 7.765487 71.01955 64 0 0.58
i 1 50.176991 7.765487 20.98045 66 0 0.42
i 1 50.176991 7.765487 68.98045 63 0 0.58
i 1 52.566372 10.752212 20.98045 68 0 0.42
i 1 52.566372 10.752212 67.156413 65 0 0.58
i 1 62.123894 7.765487 28 67 0 0.42
i 1 62.123894 27.477876 35.01955 65 0 0.72
i 1 62.123894 27.477876 43.156413 63 0 0.28
i 1 62.123894 27.477876 50.175963 61 0 0.86
i 1 62.123894 7.765487 67.156413 64 0 0.58
i 1 64.513275 7.765487 28 68 0 0.42
i 1 64.513275 7.765487 68.98045 65 0 0.58
i 1 66.902655 7.765487 28 69 0 0.42
i 1 66.902655 7.765487 72.136863 66 0 0.58
i 1 69.292036 7.765487 28 68 0 0.42
i 1 69.292036 7.765487 71.01955 65 0 0.58
i 1 71.681416 7.765487 28 66 0 0.42
i 1 71.681416 7.765487 68.98045 63 0 0.58
i 1 74.070797 7.765487 28 67 0 0.42
i 1 74.070797 7.765487 67.156413 64 0 0.58
i 1 76.460177 7.765487 28 68 0 0.42
i 1 76.460177 7.765487 68.98045 65 0 0.58
i 1 78.849558 10.752212 28 68 0 0.42
i 1 78.849558 10.752212 67.156413 65 0 0.58
i 1 88.40708 7.765487 26.175963 68 0 0.42
i 1 88.40708 27.477876 32.98045 66 0 0.72
i 1 88.40708 27.477876 41.117313 64 0 0.28
i 1 88.40708 27.477876 48.136863 62 0 0.86
i 1 88.40708 7.765487 68.98045 65 0 0.58
i 1 90.796461 7.765487 26.175963 68 0 0.42
i 1 90.796461 7.765487 71.01955 65 0 0.58
i 1 93.185841 7.765487 26.175963 66 0 0.42
i 1 93.185841 7.765487 67.156413 63 0 0.58
i 1 95.575222 7.765487 26.175963 67 0 0.42
i 1 95.575222 7.765487 67.156413 64 0 0.58
i 1 97.964602 7.765487 26.175963 65 0 0.42
i 1 97.964602 7.765487 64 62 0 0.58
i 1 100.353983 7.765487 26.175963 68 0 0.42
i 1 100.353983 7.765487 68.98045 65 0 0.58
i 1 102.743363 7.765487 26.175963 67 0 0.42
i 1 102.743363 7.765487 68.98045 64 0 0.58
i 1 105.132744 10.752212 26.175963 66 0 0.42
i 1 105.132744 10.752212 62.175963 63 0 0.58
i 1 114.690266 7.765487 29.117313 67 0 0.42
i 1 114.690266 14.933628 36.136863 65 0 0.72
i 1 114.690266 14.933628 44.98045 63 0 0.28
i 1 114.690266 14.933628 52 61 0 0.86
i 1 114.690266 7.765487 64 64 0 0.58
i 1 117.079647 7.765487 29.117313 68 0 0.42
i 1 117.079647 7.765487 67.156413 65 0 0.58
i 1 119.469027 7.765487 29.117313 67 0 0.42
i 1 119.469027 7.765487 67.156413 64 0 0.58
i 1 121.858408 7.765487 29.117313 66 0 0.42
i 1 121.858408 7.765487 64 63 0 0.58
i 1 124.247788 7.765487 19.156413 68 0 0.42
i 1 124.247788 17.920354 26.175963 66 0 0.72
i 1 124.247788 17.920354 35.01955 64 0 0.28
i 1 124.247788 17.920354 41.117313 62 0 0.86
i 1 124.247788 7.765487 67.156413 65 0 0.58
i 1 126.637169 7.765487 19.156413 68 0 0.42
i 1 126.637169 7.765487 68.98045 65 0 0.58
i 1 129.026549 7.765487 19.156413 67 0 0.42
i 1 129.026549 7.765487 68.98045 64 0 0.58
i 1 131.41593 10.752212 19.156413 69 0 0.42
i 1 131.41593 10.752212 67.156413 66 0 0.58
i 1 140.973452 7.765487 28 68 0 0.42
i 1 140.973452 24.491151 35.01955 66 0 0.72
i 1 140.973452 24.491151 43.156413 64 0 0.28
i 1 140.973452 24.491151 50.175963 62 0 0.86
i 1 140.973452 7.765487 68.98045 65 0 0.58
i 1 143.362832 7.765487 28 68 0 0.42
i 1 143.362832 7.765487 71.01955 65 0 0.58
i 1 145.752213 7.765487 28 67 0 0.42
i 1 145.752213 7.765487 67.156413 64 0 0.58
i 1 148.141594 7.765487 28 68 0 0.42
i 1 148.141594 7.765487 68.98045 65 0 0.58
i 1 150.530974 7.765487 28 66 0 0.42
i 1 150.530974 7.765487 67.156413 63 0 0.58
i 1 152.920355 7.765487 28 67 0 0.42
i 1 152.920355 7.765487 65.117313 64 0 0.58
i 1 155.309735 7.765487 28 66 0 0.42
i 1 155.309735 7.765487 64 63 0 0.58
i 1 157.699116 7.765487 28 65 0 0.42
i 1 157.699116 7.765487 62.175963 62 0 0.58
i 1 160.088496 14.336283 28 48 0 0.42
i 1 160.088496 17.522044 35.01955 44 0 0.72
i 1 160.088496 20.708044 43.156413 40 0 0.28
i 1 160.088496 23.893805 50.175963 36 0 0.86
i 1 160.088496 17.920354 64 67 0 0.58
i 2 174.42478 9.557522 40 57.03 0 0.42
i 3 177.610541 9.557522 47.01955 62.23 0 0.72
i 2 179.203541 8.004425 45.117313 55.03 0 0.42
i 4 180.796541 9.557522 55.156413 64.74 0 0.28
i 2 181.592921 8.004425 44 54.03 0 0.42
i 3 182.389302 8.004425 52.136863 60.23 0 0.72
i 2 183.982302 8.004425 42.175963 53.03 0 0.42
i 5 183.982302 9.557522 62.175963 63.5 0 0.58
i 3 184.778682 8.004425 51.01955 59.23 0 0.72
i 4 185.575302 8.004425 60 62.74 0 0.28
i 2 186.371682 8.004425 47.156413 56.03 0 0.42
i 3 187.168063 8.004425 48.98045 58.23 0 0.72
i 5 187.168063 9.557522 52 62.64 0 0.86
i 4 187.964682 8.004425 59.156413 61.74 0 0.28
i 2 188.761063 8.004425 47.156413 55.03 0 0.42
i 5 188.761063 8.004425 67 61.5 0 0.58
i 3 189.557443 8.004425 54.175963 61.23 0 0.72
i 4 190.354063 8.004425 57.117313 60.74 0 0.28
i 2 191.150443 8.004425 48.98045 56.03 0 0.42
i 5 191.150443 8.004425 66.175963 60.5 0 0.58
i 3 191.946824 8.004425 54.175963 60.23 0 0.72
i 5 191.946824 8.004425 57.117313 60.64 0 0.86
i 4 192.743443 8.004425 62 63.74 0 0.28
i 2 193.539824 8.004425 52.136863 58.03 0 0.42
i 5 193.539824 8.004425 64.136863 59.5 0 0.58
i 3 194.336204 8.004425 56 61.23 0 0.72
i 5 194.336204 8.004425 56 59.64 0 0.86
i 4 195.132824 8.004425 62 62.74 0 0.28
i 2 195.929204 10.752212 52.136863 58.03 0 0.42
i 5 195.929204 8.004425 69.117313 62.5 0 0.58
i 3 196.725585 8.004425 59.156413 63.23 0 0.72
i 5 196.725585 8.004425 54.175963 58.64 0 0.86
i 4 197.522204 8.004425 64.136863 63.74 0 0.28
i 5 198.318585 8.004425 69.117313 61.5 0 0.58
i 3 199.114965 10.752212 59.156413 63.23 0 0.72
i 5 199.114965 8.004425 59.156413 61.64 0 0.86
i 4 199.911585 8.004425 67 65.74 0 0.28
i 5 200.707965 8.004425 71.156413 62.5 0 0.58
i 5 201.504346 8.004425 59.156413 60.64 0 0.86
i 2 201.902656 7.765487 52.136863 57.03 0 0.42
i 4 202.300965 10.752212 67 65.74 0 0.28
i 5 203.097346 8.004425 74 64.5 0 0.58
i 5 203.893727 8.004425 60.98045 61.64 0 0.86
i 2 204.292036 7.765487 54.175963 59.03 0 0.42
i 3 205.088417 7.765487 59.156413 62.23 0 0.72
i 5 205.486727 10.752212 74 64.5 0 0.58
i 5 206.283107 8.004425 64.136863 63.64 0 0.86
i 2 206.681417 7.765487 52.136863 53.53 0 0.42
i 3 207.477797 7.765487 60.98045 64.23 0 0.72
i 4 208.274417 7.765487 67 64.74 0 0.28
i 5 208.672488 10.752212 64.136863 63.64 0 0.86
i 2 209.070797 7.765487 52.136863 52.53 0 0.42
i 3 209.867178 7.765487 59.156413 58.73 0 0.72
i 4 210.663797 7.765487 69.117313 66.74 0 0.28
i 2 211.460178 7.765487 51.01955 53.53 0 0.42
i 5 211.460178 7.765487 74 63.5 0 0.58
i 3 212.256558 7.765487 59.156413 57.73 0 0.72
i 4 213.053178 7.765487 67 61.24 0 0.28
i 2 213.849558 7.765487 48.98045 52.53 0 0.42
i 5 213.849558 7.765487 76.136863 65.5 0 0.58
i 3 214.645939 7.765487 58 58.73 0 0.72
i 5 214.645939 7.765487 64.136863 62.64 0 0.86
i 4 215.442558 7.765487 67 60.24 0 0.28
i 2 216.238939 7.765487 52.136863 55.03 0 0.42
i 5 216.238939 7.765487 74 60 0 0.58
i 3 217.03532 7.765487 56 57.73 0 0.72
i 5 217.03532 7.765487 66.175963 64.64 0 0.86
i 4 217.831939 7.765487 66.175963 61.24 0 0.28
i 2 218.62832 7.765487 51.01955 54.03 0 0.42
i 5 218.62832 7.765487 74 59 0 0.58
i 3 219.4247 7.765487 59.156413 60.23 0 0.72
i 5 219.4247 7.765487 64.136863 59.14 0 0.86
i 4 220.22132 7.765487 64.136863 60.24 0 0.28
i 2 221.0177 7.765487 48.98045 53.03 0 0.42
i 5 221.0177 7.765487 72.98045 60 0 0.58
i 3 221.814081 7.765487 58 59.23 0 0.72
i 5 221.814081 7.765487 64.136863 58.14 0 0.86
i 4 222.6107 7.765487 67 62.74 0 0.28
i 2 223.407081 10.752212 47.156413 55.03 0 0.42
i 5 223.407081 7.765487 71.156413 59 0 0.58
i 3 224.203461 7.765487 56 58.23 0 0.72
i 5 224.203461 7.765487 63.01955 59.14 0 0.86
i 4 225.000081 7.765487 66.175963 61.74 0 0.28
i 5 225.796461 7.765487 74 61.5 0 0.58
i 3 226.592842 10.752212 54.175963 60.23 0 0.72
i 5 226.592842 7.765487 60.98045 58.14 0 0.86
i 4 227.389461 7.765487 64.136863 60.74 0 0.28
i 5 228.185842 7.765487 72.98045 60.5 0 0.58
i 5 228.982222 7.765487 64.136863 60.64 0 0.86
i 4 229.778842 10.752212 62 62.74 0 0.28
i 5 230.575222 7.765487 71.156413 59.5 0 0.58
i 5 231.371603 7.765487 63.01955 59.64 0 0.86
i 2 232.964603 7.765487 47.156413 55.03 0 0.42
i 5 232.964603 10.752212 69.117313 61.5 0 0.58
i 5 233.760983 7.765487 60.98045 58.64 0 0.86
i 2 235.353983 7.765487 48.98045 56.03 0 0.42
i 3 236.150364 7.765487 54.175963 60.23 0 0.72
i 5 236.150364 10.752212 59.156413 60.64 0 0.86
i 2 237.743364 7.765487 52.136863 58.03 0 0.42
i 3 238.539744 7.765487 56 61.23 0 0.72
i 4 239.336364 7.765487 62 62.74 0 0.28
i 2 240.132744 7.765487 51.01955 55.03 0 0.42
i 3 240.929125 7.765487 59.156413 63.23 0 0.72
i 4 241.725744 7.765487 64.136863 63.74 0 0.28
i 2 242.522125 7.765487 48.98045 53.03 0 0.42
i 5 242.522125 7.765487 69.117313 61.5 0 0.58
i 3 243.318506 7.765487 58 60.23 0 0.72
i 4 244.115125 7.765487 67 65.74 0 0.28
i 2 244.911506 7.765487 47.156413 54.03 0 0.42
i 5 244.911506 7.765487 71.156413 62.5 0 0.58
i 3 245.707886 7.765487 56 58.23 0 0.72
i 5 245.707886 7.765487 59.156413 60.64 0 0.86
i 4 246.504506 7.765487 66.175963 62.74 0 0.28
i 2 247.300886 7.765487 48.98045 56.03 0 0.42
i 5 247.300886 7.765487 74 64.5 0 0.58
i 3 248.097267 7.765487 54.175963 59.23 0 0.72
i 5 248.097267 7.765487 60.98045 61.64 0 0.86
i 4 248.893886 7.765487 64.136863 60.74 0 0.28
i 2 249.690267 10.752212 47.156413 56.03 0 0.42
i 5 249.690267 7.765487 72.98045 61.5 0 0.58
i 3 250.486647 7.765487 56 61.23 0 0.72
i 5 250.486647 7.765487 64.136863 63.64 0 0.86
i 4 251.283267 7.765487 62 61.74 0 0.28
i 5 252.079647 7.765487 71.156413 59.5 0 0.58
i 3 252.876028 10.752212 54.175963 61.23 0 0.72
i 5 252.876028 7.765487 63.01955 60.64 0 0.86
i 4 253.672647 7.765487 64.136863 63.74 0 0.28
i 5 254.469028 7.765487 69.117313 60.5 0 0.58
i 5 255.265408 7.765487 60.98045 58.64 0 0.86
i 4 256.062028 10.752212 62 63.74 0 0.28
i 5 256.858408 7.765487 71.156413 62.5 0 0.58
i 5 257.654789 7.765487 59.156413 59.64 0 0.86
i 2 259.247789 7.765487 48.98045 56.03 0 0.42
i 5 259.247789 10.752212 69.117313 62.5 0 0.58
i 5 260.044169 7.765487 60.98045 61.64 0 0.86
i 2 261.637169 7.765487 51.01955 56.03 0 0.42
i 3 262.43355 7.765487 56 61.23 0 0.72
i 5 262.43355 10.752212 59.156413 61.64 0 0.86
i 2 264.02655 7.765487 47.156413 54.03 0 0.42
i 3 264.82293 7.765487 58 61.23 0 0.72
i 4 265.61955 7.765487 64.136863 63.74 0 0.28
i 2 266.41593 7.765487 47.156413 55.03 0 0.42
i 3 267.212311 7.765487 54.175963 59.23 0 0.72
i 4 268.00893 7.765487 66.175963 63.74 0 0.28
i 2 268.805311 7.765487 44 53.03 0 0.42
i 5 268.805311 7.765487 71.156413 62.5 0 0.58
i 3 269.601691 7.765487 54.175963 60.23 0 0.72
i 4 270.398311 7.765487 62 61.74 0 0.28
i 2 271.194691 7.765487 48.98045 56.03 0 0.42
i 5 271.194691 7.765487 72.98045 62.5 0 0.58
i 3 271.991072 7.765487 51.01955 58.23 0 0.72
i 5 271.991072 7.765487 60.98045 61.64 0 0.86
i 4 272.787691 7.765487 62 62.74 0 0.28
i 2 273.584072 7.765487 48.98045 55.03 0 0.42
i 5 273.584072 7.765487 69.117313 60.5 0 0.58
i 3 274.380453 7.765487 56 61.23 0 0.72
i 5 274.380453 7.765487 63.01955 61.64 0 0.86
i 4 275.177072 7.765487 59.156413 60.74 0 0.28
i 2 275.973453 10.752212 42.175963 54.03 0 0.42
i 5 275.973453 7.765487 69.117313 61.5 0 0.58
i 3 276.769833 7.765487 56 60.23 0 0.72
i 5 276.769833 7.765487 59.156413 59.64 0 0.86
i 4 277.566453 7.765487 64.136863 63.74 0 0.28
i 5 278.362833 7.765487 66.175963 59.5 0 0.58
i 3 279.159214 10.752212 48.98045 59.23 0 0.72
i 5 279.159214 7.765487 59.156413 60.64 0 0.86
i 4 279.955833 7.765487 64.136863 62.74 0 0.28
i 5 280.752214 7.765487 71.156413 62.5 0 0.58
i 5 281.548594 7.765487 56 58.64 0 0.86
i 4 282.345214 10.752212 57.117313 61.74 0 0.28
i 5 283.141594 7.765487 71.156413 61.5 0 0.58
i 5 283.937975 7.765487 60.98045 61.64 0 0.86
i 2 285.530975 7.765487 44 55.03 0 0.42
i 5 285.530975 10.752212 64.136863 60.5 0 0.58
i 5 286.327355 7.765487 60.98045 60.64 0 0.86
i 2 287.920355 7.765487 47.156413 56.03 0 0.42
i 3 288.716736 7.765487 51.01955 60.23 0 0.72
i 5 288.716736 10.752212 54.175963 59.64 0 0.86
i 2 290.309736 7.765487 47.156413 55.03 0 0.42
i 3 291.106116 7.765487 54.175963 61.23 0 0.72
i 4 291.902736 7.765487 59.156413 62.74 0 0.28
i 2 292.699116 7.765487 44 54.03 0 0.42
i 3 293.495497 7.765487 54.175963 60.23 0 0.72
i 4 294.292116 7.765487 62 63.74 0 0.28
i 2 295.088497 7.765487 47.156413 56.03 0 0.42
i 5 295.088497 7.765487 66.175963 61.5 0 0.58
i 3 295.884877 7.765487 51.01955 59.23 0 0.72
i 4 296.681497 7.765487 62 62.74 0 0.28
i 2 297.477877 7.765487 48.98045 56.03 0 0.42
i 5 297.477877 7.765487 69.117313 62.5 0 0.58
i 3 298.274258 7.765487 54.175963 61.23 0 0.72
i 5 298.274258 7.765487 56 60.64 0 0.86
i 4 299.070877 7.765487 59.156413 61.74 0 0.28
i 2 299.867258 7.765487 48.98045 55.03 0 0.42
i 5 299.867258 7.765487 69.117313 61.5 0 0.58
i 3 300.663638 7.765487 56 61.23 0 0.72
i 5 300.663638 7.765487 59.156413 61.64 0 0.86
i 4 301.460258 7.765487 62 63.74 0 0.28
i 2 302.256639 10.752212 47.156413 57.03 0 0.42
i 5 302.256639 7.765487 66.175963 60.5 0 0.58
i 3 303.053019 7.765487 56 60.23 0 0.72
i 5 303.053019 7.765487 59.156413 60.64 0 0.86
i 4 303.849639 7.765487 64.136863 63.74 0 0.28
i 5 304.646019 7.765487 69.117313 62.5 0 0.58
i 3 305.4424 10.752212 54.175963 62.23 0 0.72
i 5 305.4424 7.765487 56 59.64 0 0.86
i 4 306.239019 7.765487 64.136863 62.74 0 0.28
i 5 307.0354 7.765487 71.156413 62.5 0 0.58
i 5 307.83178 7.765487 59.156413 61.64 0 0.86
i 4 308.6284 10.752212 62 64.74 0 0.28
i 5 309.42478 7.765487 71.156413 61.5 0 0.58
i 5 310.221161 7.765487 60.98045 61.64 0 0.86
i 2 311.814161 7.765487 48.98045 56.03 0 0.42
i 5 311.814161 10.752212 69.117313 63.5 0 0.58
i 5 312.610541 7.765487 60.98045 60.64 0 0.86
i 2 314.203541 7.765487 51.01955 56.03 0 0.42
i 3 314.999922 7.765487 56 61.23 0 0.72
i 5 314.999922 10.752212 59.156413 62.64 0 0.86
i 2 316.592922 7.765487 47.156413 55.03 0 0.42
i 3 317.389302 7.765487 58 61.23 0 0.72
i 4 318.185922 7.765487 64.136863 63.74 0 0.28
i 2 318.982302 7.765487 48.98045 56.03 0 0.42
i 3 319.778683 7.765487 54.175963 60.23 0 0.72
i 4 320.575302 7.765487 66.175963 63.74 0 0.28
i 2 321.371683 7.765487 47.156413 54.03 0 0.42
i 5 321.371683 7.765487 71.156413 62.5 0 0.58
i 3 322.168063 7.765487 56 61.23 0 0.72
i 4 322.964683 7.765487 62 62.74 0 0.28
i 2 323.761063 7.765487 45.117313 55.03 0 0.42
i 5 323.761063 7.765487 72.98045 62.5 0 0.58
i 3 324.557444 7.765487 54.175963 59.23 0 0.72
i 5 324.557444 7.765487 60.98045 61.64 0 0.86
i 4 325.354063 7.765487 64.136863 63.74 0 0.28
i 2 326.150444 7.765487 44 54.03 0 0.42
i 5 326.150444 7.765487 69.117313 61.5 0 0.58
i 3 326.946824 7.765487 52.136863 60.23 0 0.72
i 5 326.946824 7.765487 63.01955 61.64 0 0.86
i 4 327.743444 7.765487 62 61.74 0 0.28
i 2 328.539824 7.765487 42.175963 53.03 0 0.42
i 5 328.539824 7.765487 71.156413 62.5 0 0.58
i 3 329.336205 7.765487 51.01955 59.23 0 0.72
i 5 329.336205 7.765487 59.156413 60.64 0 0.86
i 4 330.132824 7.765487 60 62.74 0 0.28
i 2 330.929205 17.920354 44 58.03 0 0.42
i 5 330.929205 7.765487 69.117313 60.5 0 0.58
i 3 331.725586 7.765487 48.98045 58.23 0 0.72
i 5 331.725586 7.765487 60.98045 61.64 0 0.86
i 4 332.522205 7.765487 59.156413 61.74 0 0.28
i 5 333.318586 7.765487 67 61.5 0 0.58
i 3 334.114966 17.123974 51.01955 63.23 0 0.72
i 5 334.114966 7.765487 59.156413 59.64 0 0.86
i 4 334.911586 7.765487 57.117313 60.74 0 0.28
i 5 335.707966 7.765487 66.175963 60.5 0 0.58
i 5 336.504347 7.765487 57.117313 60.64 0 0.86
i 4 337.300966 13.937974 59.156413 65.74 0 0.28
i 5 338.097347 7.765487 64.136863 59.5 0 0.58
i 5 338.893727 7.765487 56 59.64 0 0.86
i 5 340.486727 10.752212 66.175963 64.5 0 0.58
i 5 341.283108 7.765487 54.175963 58.64 0 0.86
i 5 343.672488 7.566451 56 63.64 0 0.86
i 1 351.23894 14.336283 44 60 0 0.42
i 1 351.23894 14.336283 48.98045 56 0 0.72
i 1 351.23894 14.336283 54.175963 52 0 0.28
i 1 351.23894 14.336283 59.156413 50 0 0.86
i 1 351.23894 14.336283 68 65 0 0.58
i 1 365.575223 9.557522 28 69 0 0.42
i 1 365.575223 32.256637 32.98045 67 0 0.72
i 1 365.575223 32.256637 38.175963 65 0 0.28
i 1 365.575223 32.256637 43.156413 63 0 0.86
i 1 365.575223 9.557522 64 69.15 0 0.58
i 1 370.353984 8.004425 28 67 0 0.42
i 1 370.353984 8.004425 65.117313 67.05 0 0.58
i 1 372.743364 8.004425 28 66 0 0.42
i 1 372.743364 8.004425 64 66 0 0.58
i 1 375.132745 8.004425 28 65 0 0.42
i 1 375.132745 8.004425 62.175963 64.95 0 0.58
i 1 377.522126 8.004425 28 68 0 0.42
i 1 377.522126 8.004425 67.156413 68.1 0 0.58
i 1 379.911506 8.004425 28 67 0 0.42
i 1 379.911506 8.004425 67.156413 67.05 0 0.58
i 1 382.300887 8.004425 28 68 0 0.42
i 1 382.300887 8.004425 68.98045 68.1 0 0.58
i 1 384.690267 8.004425 28 69 0 0.42
i 1 384.690267 8.004425 72.136863 69.15 0 0.58
i 1 387.079648 10.752212 28 69 0 0.42
i 1 387.079648 10.752212 72.136863 69.15 0 0.58
i 1 393.053099 7.765487 29.117313 68 0 0.42
i 1 393.053099 32.256637 35.01955 66 0 0.72
i 1 393.053099 32.256637 40 64 0 0.28
i 1 393.053099 32.256637 44.98045 62 0 0.86
i 1 393.053099 7.765487 72.136863 68.1 0 0.58
i 1 395.44248 7.765487 29.117313 69 0 0.42
i 1 395.44248 7.765487 74.175963 69.15 0 0.58
i 1 397.83186 7.765487 29.117313 67 0 0.42
i 1 397.83186 7.765487 72.136863 67.05 0 0.58
i 1 400.221241 7.765487 29.117313 66 0 0.42
i 1 400.221241 7.765487 72.136863 66 0 0.58
i 1 402.610621 7.765487 29.117313 67 0 0.42
i 1 402.610621 7.765487 71.01955 67.05 0 0.58
i 1 405.000002 7.765487 29.117313 66 0 0.42
i 1 405.000002 7.765487 68.98045 66 0 0.58
i 1 407.389382 7.765487 29.117313 68 0 0.42
i 1 407.389382 7.765487 72.136863 68.1 0 0.58
i 1 409.778763 7.765487 29.117313 67 0 0.42
i 1 409.778763 7.765487 71.01955 67.05 0 0.58
i 1 412.168143 7.765487 29.117313 66 0 0.42
i 1 412.168143 7.765487 68.98045 66 0 0.58
i 1 414.557524 10.752212 29.117313 68 0 0.42
i 1 414.557524 10.752212 67.156413 68.1 0 0.58
i 1 424.115046 7.765487 31.156413 67 0 0.42
i 1 424.115046 27.477876 36.136863 65 0 0.72
i 1 424.115046 27.477876 41.117313 63 0 0.28
i 1 424.115046 27.477876 47.01955 61 0 0.86
i 1 424.115046 7.765487 67.156413 67.05 0 0.58
i 1 426.504427 7.765487 31.156413 68 0 0.42
i 1 426.504427 7.765487 68.98045 68.1 0 0.58
i 1 428.893807 7.765487 31.156413 69 0 0.42
i 1 428.893807 7.765487 72.136863 69.15 0 0.58
i 1 431.283188 7.765487 31.156413 68 0 0.42
i 1 431.283188 7.765487 71.01955 68.1 0 0.58
i 1 433.672568 7.765487 31.156413 66 0 0.42
i 1 433.672568 7.765487 68.98045 66 0 0.58
i 1 436.061949 7.765487 31.156413 67 0 0.42
i 1 436.061949 7.765487 67.156413 67.05 0 0.58
i 1 438.451329 7.765487 31.156413 68 0 0.42
i 1 438.451329 7.765487 68.98045 68.1 0 0.58
i 1 440.84071 10.752212 31.156413 68 0 0.42
i 1 440.84071 10.752212 67.156413 68.1 0 0.58
i 1 450.398232 7.765487 32.98045 68 0 0.42
i 1 450.398232 27.477876 38.175963 66 0 0.72
i 1 450.398232 27.477876 43.156413 64 0 0.28
i 1 450.398232 27.477876 48.136863 62 0 0.86
i 1 450.398232 7.765487 68.98045 68.1 0 0.58
i 1 452.787613 7.765487 32.98045 68 0 0.42
i 1 452.787613 7.765487 71.01955 68.1 0 0.58
i 1 455.176993 7.765487 32.98045 66 0 0.42
i 1 455.176993 7.765487 67.156413 66 0 0.58
i 1 457.566374 7.765487 32.98045 67 0 0.42
i 1 457.566374 7.765487 67.156413 67.05 0 0.58
i 1 459.955754 7.765487 32.98045 65 0 0.42
i 1 459.955754 7.765487 64 64.95 0 0.58
i 1 462.345135 7.765487 32.98045 68 0 0.42
i 1 462.345135 7.765487 68.98045 68.1 0 0.58
i 1 464.734515 7.765487 32.98045 67 0 0.42
i 1 464.734515 7.765487 68.98045 67.05 0 0.58
i 1 467.123896 10.752212 32.98045 66 0 0.42
i 1 467.123896 10.752212 62.175963 66 0 0.58
i 1 476.681418 7.765487 26.175963 67 0 0.42
i 1 476.681418 27.477876 31.156413 65 0 0.72
i 1 476.681418 27.477876 36.136863 63 0 0.28
i 1 476.681418 27.477876 41.117313 61 0 0.86
i 1 476.681418 7.765487 64 67.05 0 0.58
i 1 479.070799 7.765487 26.175963 68 0 0.42
i 1 479.070799 7.765487 67.156413 68.1 0 0.58
i 1 481.460179 7.765487 26.175963 67 0 0.42
i 1 481.460179 7.765487 67.156413 67.05 0 0.58
i 1 483.84956 7.765487 26.175963 66 0 0.42
i 1 483.84956 7.765487 64 66 0 0.58
i 1 486.23894 7.765487 26.175963 68 0 0.42
i 1 486.23894 7.765487 67.156413 68.1 0 0.58
i 1 488.628321 7.765487 26.175963 68 0 0.42
i 1 488.628321 7.765487 68.98045 68.1 0 0.58
i 1 491.017701 7.765487 26.175963 67 0 0.42
i 1 491.017701 7.765487 68.98045 67.05 0 0.58
i 1 493.407082 10.752212 26.175963 69 0 0.42
i 1 493.407082 10.752212 67.156413 69.15 0 0.58
i 1 502.964604 7.765487 28 68 0 0.42
i 1 502.964604 37.035398 32.98045 66 0 0.72
i 1 502.964604 37.035398 38.175963 64 0 0.28
i 1 502.964604 37.035398 43.156413 62 0 0.86
i 1 502.964604 7.765487 68.98045 68.1 0 0.58
i 1 505.353985 7.765487 28 68 0 0.42
i 1 505.353985 7.765487 71.01955 68.1 0 0.58
i 1 507.743365 7.765487 28 67 0 0.42
i 1 507.743365 7.765487 67.156413 67.05 0 0.58
i 1 510.132746 7.765487 28 68 0 0.42
i 1 510.132746 7.765487 68.98045 68.1 0 0.58
i 1 512.522126 7.765487 28 66 0 0.42
i 1 512.522126 7.765487 67.156413 66 0 0.58
i 1 514.911507 7.765487 28 67 0 0.42
i 1 514.911507 7.765487 65.117313 67.05 0 0.58
i 1 517.300887 7.765487 28 66 0 0.42
i 1 517.300887 7.765487 64 66 0 0.58
i 1 519.690268 7.765487 28 65 0 0.42
i 1 519.690268 7.765487 62.175963 64.95 0 0.58
i 1 522.079648 17.920354 28 70 0 0.42
i 1 522.079648 17.920354 64 70.2 0 0.58
f 0 545.324181
e
</CsScore>
</CsoundSynthesizer>
