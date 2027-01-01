<CsoundSynthesizer>
<CsMeta cloud7-shader>
#version 300 es
        #line 2184
        precision highp float;
        /**
         * These are all of the standard ShaderToy inputs. If any of these are 
         * used in this shader, they must be created and initialized in the 
         * JavaScript code.
         */
        uniform vec3 iResolution;
        // viewport resolution (in pixels)
        uniform float iTime;
        // shader playback time (in seconds)
        uniform float iTimeDelta;
        // render time (in seconds)
        uniform int iFrame;
        // shader playback frame
        uniform float iChannelTime[4];
        // channel playback time (in seconds)
        uniform vec3 iChannelResolution[4];
        // channel resolution (in pixels)
        uniform vec4 iMouse;
        // mouse pixel coords. xy: current (if MLB down), zw: click
        uniform sampler2D iChannel0;
        // input channel. XX = 2D/Cube
        uniform sampler2D iChannel1;
        // input channel. XX = 2D/Cube
        uniform sampler2D iChannel2;
        // input channel. XX = 2D/Cube
        uniform sampler2D iChannel3;
        // input channel. XX = 2D/Cube
        uniform vec4 iDate;
        // (year, month, day, time in seconds)
        uniform float iSampleRate;
        // sound sample rate (i.e., 44100)
        uniform float spectral_tilt;
        uniform float total_loudness;
      
        /**
         * Theoretically, any fragment shader copied from the ShaderToy 
         * editor can replace the body of the mainImage function below, 
         * if all inputs actually used in the shader are defined and bound.
         */

        void mainImage(out vec4 _ufragColor, in vec2 _ufragCoord);
        out vec4 _ushadertoy_out_color;
        void main(){
          (_ushadertoy_out_color = vec4(0.0, 0.0, 0.0, 0.0));
          (_ushadertoy_out_color = vec4(1.0, 1.0, 1.0, 1.0));
          vec4 _ucolor = vec4(0.0, 0.0, 0.0, 1.0);
          mainImage(_ucolor, gl_FragCoord.xy);
          if ((_ushadertoy_out_color.x < 0.0))
          {
            (_ucolor = vec4(1.0, 0.0, 0.0, 1.0));
          }
          if ((_ushadertoy_out_color.y < 0.0))
          {
            (_ucolor = vec4(0.0, 1.0, 0.0, 1.0));
          }
          if ((_ushadertoy_out_color.z < 0.0))
          {
            (_ucolor = vec4(0.0, 0.0, 1.0, 1.0));
          }
          if ((_ushadertoy_out_color.w < 0.0))
          {
            (_ucolor = vec4(1.0, 1.0, 0.0, 1.0));
          }
          (_ushadertoy_out_color = vec4(_ucolor.xyz, 1.0));
        }

        // https://www.shadertoy.com/view/DtsyWl
        // Colourful waves of smoke based upon an example on 
        // GLSL sandbox water turbulence effect by joltz0r and 
        // David Hoskins's implementation https://www.shadertoy.com/view/MdlXz8
        #define TAU 6.28318530718
        #define MAX_ITER 8

        // cosine based palette, 4 vec3 params
        // By Inigo Quilez https://iquilezles.org/articles/palettes/
        vec3 palette( in float t, in vec3 a, in vec3 b, in vec3 c, in vec3 d )
        {
            return a + b*cos( 6.28318*(c*t+d) );
        }

        // All components are in the range [0…1], including hue.
        vec3 rgb2hsv(vec3 c)
        {
            vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
            vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
            vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));

            float d = q.x - min(q.w, q.y);
            float e = 1.0e-10;
            return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
        }

        // All components are in the range [0…1], including hue.
        vec3 hsv2rgb(vec3 c)
        {
            vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
            vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
            return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
        }

        void mainImage( out vec4 fragColor, in vec2 fragCoord )
        {
            float time = iTime * .095 + 23.0;
            vec2 uv = fragCoord/iResolution.xy;;
            vec2 p = mod(uv*TAU, TAU) - 213.0;
            vec2 i = vec2(p);
            float c = 1.0;
            float inten = .005;
            for (int n = 0; n < MAX_ITER; n++) {
                float t = time * (1.0 - (3.5 / float(n + 1)));
                i = p + vec2(cos(t - i.x) + sin(t + i.y), sin(t - i.y) + cos(t + i.x));
                c += 1.0 / length(vec2(p.x / (sin(i.x + t) / inten), p.y / (cos(i.y + t) / inten)));
            }
            c /= float(MAX_ITER);
            c = 1.17 - pow(c, 1.4);
            vec3 colour = vec3(pow(abs(c), 10.0));
            colour = clamp(colour + vec3(0.095), 0.0, 1.0);
            float palettePhase = abs(sin(uv.x * uv.y + iTime * 0.05)) + iTime * 0.1;
            vec3 col = palette(palettePhase, vec3(0.5, 0.5, 0.5), vec3(0.5, 0.5, 0.5), vec3(2.0, 1.0, 0.0), vec3(0.50, 0.20, 0.25));
            col *=  colour;
            col = rgb2hsv(col);
            col.x *= (spectral_tilt * 5.);
            col.z *= (total_loudness * 3.);
            col = hsv2rgb(col);
            fragColor = vec4(col, 1.0);
        }
        
</CsMeta>
<CsMeta cloud7-before>
function() {
                let total_loudness_location = this.uniform_locations['total_loudness'];
                let spectral_tilt_location = this.uniform_locations['spectral_tilt'];
                if (this.analyser) {
                    let spectral_tilt = 0;
                    let total_loudness = 0;
                    this.analyser.getByteFrequencyData(this.frequency_domain_data);
                    for (let i = 0; i < this.frequency_domain_data.length; ++i) {
                        let sample = this.frequency_domain_data[i];
                        // Map frequency domain magnitudes from [0, 255] to [0, 1].
                        sample = sample / 255.;
                        // Reddest is 0, violet is 1.
                        let blueness = i / this.frequency_domain_data.length;
                        spectral_tilt += (sample * blueness);
                        total_loudness += sample;
                    }
                    // Spectral tilt is normalized by loudness.
                    spectral_tilt /= total_loudness;
                    total_loudness /= 100.;
                    /// console.info(`tilt: ${spectral_tilt} loudness: ${total_loudness}`);
                    // Set the uniforms.
                    this.gl.uniform1f(spectral_tilt_location, spectral_tilt);
                    this.gl.uniform1f(total_loudness_location, total_loudness);
                } else {
                    this.gl.uniform1f(spectral_tilt_location, 0);
                    this.gl.uniform1f(total_loudness_location, .75);
                }
            }
</CsMeta>
<CsMeta cloud7-controls>
folder Master
gk_MasterOutput_level -50 50 0
gk_Iterations 3 12 8 1
gk_Note_count 200 4000 1200 1
gk_Duration_factor 0 20 4.56429
gk_Angle_xw -180 180 -17.111517
gk_Angle_yw -180 180 -13.601463
gk_Angle_zw -180 180 -20.621572
gk_Angle_xy -180 180 95.210238
gk_Modulation_level 1 4 2 1
gk_Progression_offset 1 3 2 1
folder Reverbsc
gk_Reverbsc_level -50 50 0
gk_Reverbsc_feedback 0 0.99 0.95
gk_Reverbsc_cutoff 500 20000 6451
gk_Reverbsc_pitch_mod 0 2 0.07
folder Blower
gk_Blower_level -50 50 1.41
gk_Blower_attack 0 2 1.5
gk_Blower_release 0 4 0.1
gk_Blower_grainDensity 0 400 245.730141
gk_Blower_grainDuration 0 0.5 0.037509
gk_Blower_grainAmplitudeRange 0 400 119.453294
gk_Blower_grainFrequencyRange 0 100 50.251773
folder Buzzer
gk_Buzzer_level -50 50 5.1
gk_Buzzer_harmonics 0 20 4.788327
folder Droner
gk_Droner_level -50 50 -4.41
gk_Droner_partial1 0 1 0.430127
gk_Droner_partial2 0 1 0.620838
gk_Droner_partial3 0 1 0.121044
gk_Droner_partial4 0 1 0.384094
gk_Droner_partial5 0 1 0.088163
folder Filtered Sines
gk_FilteredSines_level -50 50 -0.12
folder Zakian Flute
gk_ZakianFlute_level -50 50 2.94
folder FMWaterBell
gk_FMWaterBell_level -50 50 -15.478367
gi_FMWaterBell_attack 0 0.1 0.002
gi_FMWaterBell_release 0 0.1 0.01
gi_FMWaterBell_exponent -30 30 15
gi_FMWaterBell_sustain 0 20 20
gi_FMWaterBell_sustain_level 0 1 0.1
gk_FMWaterBell_crossfade 0 1 0.5
gk_FMWaterBell_index 0 15 0.5
gk_FMWaterBell_vibrato_depth 0 10 0.05
gk_FMWaterBell_vibrato_rate 0 10 6
folder Guitar
gk_Guitar_level -50 50 -7.9
folder Kung2
gk_Kung2_level -50 50 -16.453382
folder Kung4
gk_Kung4_level -50 50 2.28
folder Phaser
gk_Phaser_level -50 50 5.08
gk_Phaser_ratio1 0 5 2
gk_Phaser_ratio2 0 5 3
gk_Phaser_index1 0 15 1.026616
gk_Phaser_index2 0 15 0.533347
folder Plucked
gk_Plucked_level -50 50 -7.9
folder Shiner
gk_Shiner_level -50 50 2.94
gk_Shiner_attack 0 1 0.125
gk_Shiner_release 0 4 0.5
folder SeidelHarmOsc
gk_SeidelHarmOsc_level -50 50 17.36
gk_SeidelHarmOsc_P1 -10 10 0.1
gk_SeidelHarmOsc_P2 -10 10 2.7
gk_SeidelHarmOsc_P3 -10 10 -4
gk_SeidelHarmOsc_P4 -10 10 -4.82
folder Sweeper
gk_Sweeper_level -50 50 -2.28
gk_Sweeper_britel 0 4 0.221149
gk_Sweeper_briteh 0 4 2.430994
gk_Sweeper_britels 0 4 0.352687
gk_Sweeper_britehs 0 4 0.747302
folder TubularBell
gk_TubularBell_level -50 50 -7.9
folder Harpsichord
gk_Harpsichord_level -50 50 -7.9
folder YiString
gk_YiString_level -50 50 -5.09
folder Xing
gk_Xing_level -50 50 -5.4
</CsMeta>
<CsMeta cloud7-score>
async function () {
            cloud5_piece.log("hyper-menger score generator...\n");
            dbg('hyper-menger score generator start');
            try {
                if (typeof PLSystem === 'undefined') {
                    throw new Error('PLSystem.js is still loading; try again in a moment.');
                }
                dbg('awaiting CsoundAC');
                let CsoundAC = (typeof window.CsoundAC !== 'undefined' && window.CsoundAC.PITV)
                    ? window.CsoundAC
                    : await createCsoundAC();
                window.CsoundAC = CsoundAC;
                dbg('CsoundAC ready');

                // The PLSystem instance supplies the score, the chord/scale
                // machinery (PITV), and the harmony events used to conform notes.
                let lsys = new PLSystem.PLSystem();
                lsys.pitv.initialize(4, 84, 1, false);
                lsys.register_chordlindenmayer_commands({
                    durationFactor: 1.5,
                    durationMinimum: 0.12
                });

                const cp = host.control_parameters_addon;
                function param(name, lo, hi, def, integer) {
                    let v = Number(cp[name]);
                    if (!Number.isFinite(v)) v = def;
                    v = Math.max(lo, Math.min(hi, v));
                    return integer ? Math.round(v) : v;
                }
                const depth = param('gk_Iterations', 3, 12, 7, true);
                const noteCountWanted = param('gk_Note_count', 200, 4000, 1200, true);
                const durFactor = param('gk_Duration_factor', 0, 20, 2.4, false);
                const angleXW = param('gk_Angle_xw', -180, 180, 25, false) * Math.PI / 180;
                const angleYW = param('gk_Angle_yw', -180, 180, 35, false) * Math.PI / 180;
                const angleZW = param('gk_Angle_zw', -180, 180, 15, false) * Math.PI / 180;
                const angleXY = param('gk_Angle_xy', -180, 180, 20, false) * Math.PI / 180;
                const modLevel = Math.min(depth, param('gk_Modulation_level', 1, 4, 2, true));
                const progOffset = param('gk_Progression_offset', 1, 3, 2, true);
                // Chord changes are at 3^progLevel equal time steps; cap at 3^6.
                const progLevel = Math.min(6, modLevel + progOffset, depth);
                const tSpan = 420;
                const keyLow = 24;
                const keyHigh = 96;

                // Seeded pseudo-random generator so each rendering is the same.
                let seedState = 88818145 >>> 0;
                function rand() {
                    seedState = (seedState + 0x6D2B79F5) >>> 0;
                    let t = seedState;
                    t = Math.imul(t ^ (t >>> 15), t | 1);
                    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
                    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
                }

                // ---------------------------------------------------------------
                // 4-dimensional Menger sponge {x: time, y: key, z: instrument, w: velocity}.
                // Each level divides the hypercube into 3^4 = 81 cells and keeps the
                // 48 cells that have at most one coordinate in the middle third.
                // A note is a point of the sponge at the requested depth, found by
                // descending `depth` levels through admissible cells.
                // ---------------------------------------------------------------
                const digits = [];
                for (let a = 0; a < 3; a++) for (let b = 0; b < 3; b++)
                    for (let c = 0; c < 3; c++) for (let d = 0; d < 3; d++) {
                        const mids = (a === 1 ? 1 : 0) + (b === 1 ? 1 : 0) + (c === 1 ? 1 : 0) + (d === 1 ? 1 : 0);
                        if (mids <= 1) digits.push([a, b, c, d]);
                    }
                function spongePoint() {
                    const p = [0, 0, 0, 0];
                    let scale = 1;
                    for (let level = 1; level <= depth; level++) {
                        scale /= 3;
                        const dg = digits[(rand() * digits.length) | 0];
                        for (let k = 0; k < 4; k++) p[k] += dg[k] * scale;
                    }
                    for (let k = 0; k < 4; k++) p[k] += 0.5 * scale - 0.5;
                    return p;
                }
                const nNotes = Math.min(noteCountWanted, Math.pow(digits.length, depth));
                const sponge = [];
                for (let i = 0; i < nNotes; i++) sponge.push(spongePoint());

                // ---------------------------------------------------------------
                // Project 4D -> 3D (after Tony Robbins): rotate in four planes,
                // then drop the rotated w, which is replaced by constant loudness.
                // ---------------------------------------------------------------
                function rotate(p, i, j, angle) {
                    const c = Math.cos(angle), s = Math.sin(angle);
                    const a = p[i], b = p[j];
                    p[i] = c * a - s * b;
                    p[j] = s * a + c * b;
                }
                const proj = [];
                for (let i = 0; i < nNotes; i++) {
                    const p = sponge[i].slice();
                    rotate(p, 0, 1, angleXY);
                    rotate(p, 0, 3, angleXW);
                    rotate(p, 1, 3, angleYW);
                    rotate(p, 2, 3, angleZW);
                    proj.push([p[0], p[1], p[2]]);
                }
                // Rescale into the box {time 0..420, key 24..96, insno 1..12}.
                const mn = [Infinity, Infinity, Infinity];
                const mx = [-Infinity, -Infinity, -Infinity];
                for (let i = 0; i < nNotes; i++) {
                    for (let d = 0; d < 3; d++) {
                        if (proj[i][d] < mn[d]) mn[d] = proj[i][d];
                        if (proj[i][d] > mx[d]) mx[d] = proj[i][d];
                    }
                }
                const span = [0, 1, 2].map(function (d) { return Math.max(1e-9, mx[d] - mn[d]); });
                function unit(v, d) { return (v - mn[d]) / span[d]; }

                // Twelve instruments drawn from recent pieces, for insno 1..12.
                // (Orchestra numbers: FMWaterBell 10, Shiner 11, ZakianFlute 13,
                // FilteredSines 14, Kung2 15, Kung4 16, YiString 17, Xing 18,
                // Guitar 2, Plucked 3, TubularBell 4, Harpsichord 5.)
                const instrumentTable = [10, 11, 13, 14, 15, 16, 17, 18, 2, 3, 4, 5];
                const constantVelocity = 80;

                // ---------------------------------------------------------------
                // Turtle, initial key, and chord state.
                // ---------------------------------------------------------------
                const chordVoices = 4;
                const modulationVoices = 3;
                const MAJOR = [0, 2, 4, 5, 7, 9, 11];
                const HMINOR = [0, 2, 3, 5, 7, 8, 11];
                const pcNames = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
                function scalePcs(s) {
                    return (s.minor ? HMINOR : MAJOR).map(function (x) { return (x + s.root) % 12; });
                }
                function chordPcs(s, degree, voices) {
                    const pcs = scalePcs(s);
                    const out = [];
                    for (let k = 0; k < voices; k++) out.push(pcs[(degree - 1 + 2 * k) % 7]);
                    return out;
                }
                function makeScale(s) {
                    return PLSystem.scale_from_template(
                        s.minor ? PLSystem.HARMONIC_MINOR_PITCHES : PLSystem.C_MAJOR_PITCHES, s.root);
                }
                // Modulation: if possible, choose a new scale that contains the
                // current chord (a pivot chord), other than the current scale.
                function chooseModulation(cur, degree) {
                    const pcs = chordPcs(cur, degree, modulationVoices);
                    const cands = [];
                    for (let minor = 0; minor < 2; minor++) {
                        for (let root = 0; root < 12; root++) {
                            if (root === cur.root && (minor === 1) === cur.minor) continue;
                            const cand = { root: root, minor: minor === 1 };
                            const cpcs = scalePcs(cand);
                            if (pcs.every(function (pc) { return cpcs.indexOf(pc) >= 0; })) cands.push(cand);
                        }
                    }
                    if (cands.length === 0) return null;
                    const pick = cands[(rand() * cands.length) | 0];
                    return { scale: pick, degree: scalePcs(pick).indexOf(pcs[0]) + 1 };
                }

                let keyState = { root: 0, minor: false };
                let degree = 1;
                let initialScale = PLSystem.c_major_scale();
                let initialChord = PLSystem.chord_at_scale_degree(initialScale, 1, chordVoices);
                let turtle = PLSystem.prepare_chordl_turtle(
                    new PLSystem.Turtle(new CsoundAC.Event(), initialChord, initialScale));
                turtle.degree = 1;
                turtle.rangeSize = 84;
                turtle.pitv = lsys.pitv;
                lsys.set_turtle(turtle);
                turtle.magnitude[1] = durFactor;
                turtle.note.setStatus(144);
                turtle.note.setVelocity(constantVelocity);
                turtle.note.setPan(0.5);
                turtle.scale = initialScale;
                turtle.chord = initialChord.clone();

                // ---------------------------------------------------------------
                // Notes.
                // ---------------------------------------------------------------
                const baseDuration = 0.5;
                const instrumentCounts = {};
                for (let i = 0; i < nNotes; i++) {
                    const time = unit(proj[i][0], 0) * tSpan;
                    const key = Math.round(keyLow + unit(proj[i][1], 1) * (keyHigh - keyLow));
                    const insIndex = Math.max(1, Math.min(12, Math.round(1 + unit(proj[i][2], 2) * 11)));
                    const instrument = instrumentTable[insIndex - 1];
                    instrumentCounts[instrument] = (instrumentCounts[instrument] || 0) + 1;
                    const duration = baseDuration * durFactor * (1 + (keyHigh - key) / 72);
                    turtle.note.setTime(time);
                    turtle.note.setKey(key);
                    turtle.note.setDuration(Math.max(0.05, duration));
                    turtle.note.setInstrument(instrument);
                    turtle.note.setVelocity(constantVelocity);
                    turtle.note.setPan(0.1 + 0.8 * (insIndex - 1) / 11);
                    lsys.score.append_event(turtle.note.clone());
                }
                for (const ins in instrumentCounts) {
                    host.log(`instrument ${ins}: ${instrumentCounts[ins]} notes\n`);
                }

                // ---------------------------------------------------------------
                // Harmony. Chords change at 3^progLevel equal steps of time; a
                // modulation is attempted at the start of each of the 3^modLevel
                // segments. Root progressions move up by a scale step chosen
                // randomly from {2, 3, 4, 5, 1}.
                // ---------------------------------------------------------------
                const progressionSteps = [2, 3, 4, 5, 1];
                const chordCount = Math.pow(3, progLevel);
                const segmentLength = Math.pow(3, Math.max(0, progLevel - modLevel));
                const chordPeriod = tSpan / chordCount;
                let modCount = 0;
                turtle.scale = initialScale;
                degree = 1;
                for (let h = 0; h <= chordCount; h++) {
                    const tHarm = Math.min(tSpan, h * chordPeriod);
                    if (h > 0) {
                        const step = progressionSteps[(rand() * progressionSteps.length) | 0] - 1;
                        degree = ((degree - 1 + step) % 7) + 1;
                        if (h < chordCount && (h % segmentLength) === 0) {
                            const mod = chooseModulation(keyState, degree);
                            if (mod) {
                                keyState = mod.scale;
                                degree = mod.degree;
                                turtle.scale = makeScale(keyState);
                                modCount += 1;
                                host.log(`modulation ${modCount} at t=${tHarm.toFixed(2)} to ${pcNames[keyState.root]} ${keyState.minor ? 'harmonic minor' : 'major'}\n`);
                            }
                        }
                    }
                    turtle.degree = degree;
                    turtle.chord = PLSystem.chord_at_scale_degree(turtle.scale, degree, chordVoices);
                    turtle.note.setTime(tHarm);
                    lsys.insert_harmony(turtle, turtle.chord, 'Hc', chordVoices);
                }
                host.log(`menger depth=${depth} notes=${nNotes} modulationLevel=${modLevel} progressionLevel=${progLevel} chords=${chordCount + 1} modulations=${modCount}\n`);

                PLSystem.fix_status(lsys.score);
                lsys.score.conformToChords(false, true);
                const notesBeforeTie = lsys.score.size();
                lsys.score.tieOverlappingNotes(true);
                const notesAfterTie = lsys.score.size();
                lsys.score.sort();
                host.log(`tie ${notesBeforeTie}->${notesAfterTie}\n`);

                const drawCount = lsys.score.size();
                dbg('hyper-menger score generator OK notes=' + drawCount);
                return lsys.score;
            } catch (err) {
                dbg('hyper-menger score generator error: ' + (err.stack || err.message || err));
                host.log(`hyper-menger score generator error: ${err.message}\n`);
                console.error(err);
                alert(err.message);
            }
        }
</CsMeta>
<CsMeta cloud7-prompt>
Create a piece generated by a Menger sponge as follows.
- Create an instance of a CsoundAC.PLSystem.
- Use it to generate a 4-dimensional Menger sponge of notes in from 3 to 12 iterations, number set by dat.gui slider. Dimensions mapped {x: time, y: key, z: inso, w: velocity}.
- Project the 4-dimensional sponge onto 3 dimensions {pitch, time, instrument} on angles set by 4 dat.gui sliders. This is inspired by the paintings of Tony Robbins. Dimension w is replaced by a constant loudness after projection.
- Rescale the projection to fit a box {x: 0 to 420 seconds, y: key 24 to 96, z: insno 1 to 12}.
- At a level of iteration set by slider, select a modulation if possible from the current chord and scale to a new scale.
- At a finer level of iteration from 1 to 3 finer than the modulation level, select a root progression by scale step from randomly {2, 3, 4, 5, 1}.
- Assign z to instruments 1 through 12, instruments to be chosen from recent pieces.
</CsMeta>
<CsLicense>
        <div>
            <h1 style="font-size: 15px;">hyper-menger (4-dimensional Menger sponge, projected)</h1>
            <h2 style="font-size: 13px">Michael Gogins<br>
                July 2026</h2>

            <a rel="license" href="http://creativecommons.org/licenses/by-nc-sa/3.0/"><img
                alt="Creative Commons License" style="border-width:0;" src="cc-by-nc-sa.png" /></a>

            <p>This work is licensed under a <a rel="license"
                href="http://creativecommons.org/licenses/by-nc-sa/3.0/">Creative Commons
                Attribution-NonCommercial-ShareAlike 3.0 Unported License.</a>

            <p> Parametric Lindenmayer / Menger sponge score generator with a native
                Csound orchestra (reverbsc; no VST3).
                Play generates the score, collapses dat.gui, shows the score view,
                then starts Csound (no auto-play on load).
            
            <h2 style="font-size:13px">Credits</h2>

            <p>Code for compiling and controlling shaders is adapted from <a
                href="https://www.shadertoy.com">ShaderToy.com</a>.

            <p>The music visualization code is adapted from <a
                href="https://www.shadertoy.com/view/DtsyWl"><b><i>Colourful 
                smoke</i></b></a>
                by <a href="https://www.shadertoy.com/user/motus_art">motus_art</a>.

            <p>Some of the Csound instruments are by me, others are adapted by me from
                patches originally written by others as noted in the orchestra.

            <p>
                
            <a href="http://michaelgogins.tumblr.com">
                <!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd">
                    <svg version="1.1" id="Calque_1" xmlns="http://www.w3.org/2000/svg"
                        xmlns:xlink="http://www.w3.org/1999/xlink" x="0px" y="0px" width="36" height="36"
                        viewBox="0 0 256 256" enable-background="new 0 0 256 256" xml:space="preserve">
                        <g>
                            <g>
                                <g>
                                    <rect x="0.24" y="0.167" fill="#314358" width="255.52" height="256" />
                                </g>
                            </g>
                            <g>
                                <path fill="#FFFFFF"
                                    d="M168.08,170.918c-2.969,1.416-8.647,2.648-12.881,2.754c-12.783,0.342-15.264-8.979-15.367-15.736v-49.705
                h32.065V84.055h-31.954V43.382c0,0-23.008,0-23.383,0c-0.385,0-1.057,0.337-1.152,1.192c-1.368,12.448-7.192,34.296-31.416,43.032
                v20.624h16.16v52.167c0,17.863,13.176,43.24,47.959,42.641c11.736-0.201,24.77-5.113,27.648-9.354L168.08,170.918" />
                            </g>
                        </g>
                    </svg>
            </a>

            <a href="https://github.com/gogins">
                <?xml version="1.0" encoding="UTF-8" standalone="no"?>
                    <svg width="36" height="36" viewBox="0 0 256 250" version="1.1" xmlns="http://www.w3.org/2000/svg"
                        xmlns:xlink="http://www.w3.org/1999/xlink" preserveAspectRatio="xMidYMid">
                        <g>
                            <path
                                d="M128.00106,0 C57.3172926,0 0,57.3066942 0,128.00106 C0,184.555281 36.6761997,232.535542 87.534937,249.460899 C93.9320223,250.645779 96.280588,246.684165 96.280588,243.303333 C96.280588,240.251045 96.1618878,230.167899 96.106777,219.472176 C60.4967585,227.215235 52.9826207,204.369712 52.9826207,204.369712 C47.1599584,189.574598 38.770408,185.640538 38.770408,185.640538 C27.1568785,177.696113 39.6458206,177.859325 39.6458206,177.859325 C52.4993419,178.762293 59.267365,191.04987 59.267365,191.04987 C70.6837675,210.618423 89.2115753,204.961093 96.5158685,201.690482 C97.6647155,193.417512 100.981959,187.77078 104.642583,184.574357 C76.211799,181.33766 46.324819,170.362144 46.324819,121.315702 C46.324819,107.340889 51.3250588,95.9223682 59.5132437,86.9583937 C58.1842268,83.7344152 53.8029229,70.715562 60.7532354,53.0843636 C60.7532354,53.0843636 71.5019501,49.6441813 95.9626412,66.2049595 C106.172967,63.368876 117.123047,61.9465949 128.00106,61.8978432 C138.879073,61.9465949 149.837632,63.368876 160.067033,66.2049595 C184.49805,49.6441813 195.231926,53.0843636 195.231926,53.0843636 C202.199197,70.715562 197.815773,83.7344152 196.486756,86.9583937 C204.694018,95.9223682 209.660343,107.340889 209.660343,121.315702 C209.660343,170.478725 179.716133,181.303747 151.213281,184.472614 C155.80443,188.444828 159.895342,196.234518 159.895342,208.176593 C159.895342,225.303317 159.746968,239.087361 159.746968,243.303333 C159.746968,246.709601 162.05102,250.70089 168.53925,249.443941 C219.370432,232.499507 256,184.536204 256,128.00106 C256,57.3066942 198.691187,0 128.00106,0 Z M47.9405593,182.340212 C47.6586465,182.976105 46.6581745,183.166873 45.7467277,182.730227 C44.8183235,182.312656 44.2968914,181.445722 44.5978808,180.80771 C44.8734344,180.152739 45.876026,179.97045 46.8023103,180.409216 C47.7328342,180.826786 48.2627451,181.702199 47.9405593,182.340212 Z M54.2367892,187.958254 C53.6263318,188.524199 52.4329723,188.261363 51.6232682,187.366874 C50.7860088,186.474504 50.6291553,185.281144 51.2480912,184.70672 C51.8776254,184.140775 53.0349512,184.405731 53.8743302,185.298101 C54.7115892,186.201069 54.8748019,187.38595 54.2367892,187.958254 Z M58.5562413,195.146347 C57.7719732,195.691096 56.4895886,195.180261 55.6968417,194.042013 C54.9125733,192.903764 54.9125733,191.538713 55.713799,190.991845 C56.5086651,190.444977 57.7719732,190.936735 58.5753181,192.066505 C59.3574669,193.22383 59.3574669,194.58888 58.5562413,195.146347 Z M65.8613592,203.471174 C65.1597571,204.244846 63.6654083,204.03712 62.5716717,202.981538 C61.4524999,201.94927 61.1409122,200.484596 61.8446341,199.710926 C62.5547146,198.935137 64.0575422,199.15346 65.1597571,200.200564 C66.2704506,201.230712 66.6095936,202.705984 65.8613592,203.471174 Z M75.3025151,206.281542 C74.9930474,207.284134 73.553809,207.739857 72.1039724,207.313809 C70.6562556,206.875043 69.7087748,205.700761 70.0012857,204.687571 C70.302275,203.678621 71.7478721,203.20382 73.2083069,203.659543 C74.6539041,204.09619 75.6035048,205.261994 75.3025151,206.281542 Z M86.046947,207.473627 C86.0829806,208.529209 84.8535871,209.404622 83.3316829,209.4237 C81.8013,209.457614 80.563428,208.603398 80.5464708,207.564772 C80.5464708,206.498591 81.7483088,205.631657 83.2786917,205.606221 C84.8005962,205.576546 86.046947,206.424403 86.046947,207.473627 Z M96.6021471,207.069023 C96.7844366,208.099171 95.7267341,209.156872 94.215428,209.438785 C92.7295577,209.710099 91.3539086,209.074206 91.1652603,208.052538 C90.9808515,206.996955 92.0576306,205.939253 93.5413813,205.66582 C95.054807,205.402984 96.4092596,206.021919 96.6021471,207.069023 Z"
                                fill="#161614"></path>
                        </g>
                    </svg>
            </a>
        </div>
    
</CsLicense>
          <CsOptions>
          -d -m162 -odac
          </CsOptions>
          <CsInstruments>
          sr = 48000
          ksmps = 128
          nchnls = 2
          0dbfs = 1
          ; Standalone Csound does not inject these cloud-7 globals.
          gi_cloud5_performance_mode init 1
          gS_cloud5_soundfile_name init "parametric-lindenmayer.wav"
          
          ; Ensure the same random stream for each rendering.
          ; rand, randh, randi, rnd(x) and birnd(x) are not affected by seed.
          
          ;seed  81814
          ;seed  818145
          seed  88818145

          connect "Blower", "outleft", "Reverbsc", "inleft"
          connect "Blower", "outright", "Reverbsc", "inright"
          connect "Buzzer", "outleft", "Reverbsc", "inleft"
          connect "Buzzer", "outright", "Reverbsc", "inright"
          connect "Droner", "outleft", "Reverbsc", "inleft"
          connect "Droner", "outright", "Reverbsc", "inright"
          connect "FMWaterBell", "outleft", "Reverbsc", "inleft"
          connect "FMWaterBell", "outright", "Reverbsc", "inright"
          ; Phaser is the one that actually "buzzes" in this piece.
          connect "Phaser", "outleft", "Reverbsc", "inleft"
          connect "Phaser", "outright", "Reverbsc", "inright"
          connect "Sweeper", "outleft", "Reverbsc", "inleft"
          connect "Sweeper", "outright", "Reverbsc", "inright"
          connect "Shiner", "outleft", "Reverbsc", "inleft"
          connect "Shiner", "outright", "Reverbsc", "inright"
          connect "ZakianFlute", "outleft", "Reverbsc", "inleft"
          connect "ZakianFlute", "outright", "Reverbsc", "inright"
          connect "FilteredSines", "outleft", "Reverbsc", "inleft"
          connect "FilteredSines", "outright", "Reverbsc", "inright"
          connect "Guitar", "outleft", "Reverbsc", "inleft"
          connect "Guitar", "outright", "Reverbsc", "inright"
          connect "Harpsichord", "outleft", "Reverbsc", "inleft"
          connect "Harpsichord", "outright", "Reverbsc", "inright"
          connect "Kung2", "outleft", "Reverbsc", "inleft"
          connect "Kung2", "outright", "Reverbsc", "inright"
          connect "Kung4", "outleft", "Reverbsc", "inleft"
          connect "Kung4", "outright", "Reverbsc", "inright"
          connect "Plucked", "outleft", "Reverbsc", "inleft"
          connect "Plucked", "outright", "Reverbsc", "inright"
          connect "SeidelHarmOsc", "outleft", "Reverbsc", "inleft"
          connect "SeidelHarmOsc", "outright", "Reverbsc", "inright"
          connect "TubularBell", "outleft", "Reverbsc", "inleft"
          connect "TubularBell", "outright", "Reverbsc", "inright"
          connect "YiString", "outleft", "Reverbsc", "inleft"
          connect "YiString", "outright", "Reverbsc", "inright"
          connect "Xing", "outleft", "Reverbsc", "inleft"
          connect "Xing", "outright", "Reverbsc", "inright"
          connect "Reverbsc", "outleft", "MasterOutput", "inleft"
          connect "Reverbsc", "outright", "MasterOutput", "inright"
          
          alwayson "Reverbsc"
          alwayson "MasterOutput"
          
          gk_Duration_factor init 2.4
          
          prealloc 1, 50
          prealloc 2, 50
          prealloc 3, 50
          prealloc 4, 50
          prealloc 5, 50
          prealloc 6, 50
          prealloc 7, 50
          prealloc 8, 20
          prealloc 9, 20
        
          gk_Buzzer_attack chnexport "gk_Buzzer_attack", 3
          gk_Buzzer_release chnexport "gk_Buzzer_release", 3
          gk_Buzzer_harmonics chnexport "gk_Buzzer_harmonics", 3
          gk_Buzzer_level chnexport "gk_Buzzer_level", 3
          gk_Buzzer_midi_dynamic_range chnexport "gk_Buzzer_midi_dynamic_range", 3
          gk_Buzzer_attack init .125
          gk_Buzzer_release init .1
          gk_Buzzer_harmonics init 8
          gk_Buzzer_level init 5.1
          gk_Buzzer_midi_dynamic_range init 20
          gi_Buzzer_sine ftgen 0, 0, 65537, 10, 1
          instr Buzzer
          i_instrument = p1
          i_time = p2
          i_duration = p3
          i_midi_key = p4
          i_midi_dynamic_range = i(gk_Buzzer_midi_dynamic_range)
          i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
          k_space_front_to_back = p6
          k_space_left_to_right = p7
          k_space_bottom_to_top = p8
          i_phase = p9
          i_frequency = cpsmidinn(i_midi_key)
          ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
          i_level_correction = 75
          i_normalization = ampdb(-i_level_correction) / 2
          i_amplitude = ampdb(i_midi_velocity) * i_normalization
          k_gain = ampdb(gk_Buzzer_level)
          i_attack = i(gk_Buzzer_attack)
          i_release = i(gk_Buzzer_release)
          i_sustain = p3
          xtratim i_release + 0.02
          a_envelope transegr 0.0, i_attack / 2.0, 1.5, i_amplitude / 2.0, i_attack / 2.0, -1.5, i_amplitude, i_sustain, 0.0, i_amplitude, i_release / 2.0, 1.5, i_amplitude / 2.0, i_release / 2.0, -1.5, 0
          a_signal buzz a_envelope, i_frequency, gk_Buzzer_harmonics, gi_Buzzer_sine
          a_signal = a_signal * k_gain
          prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
          a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
          outleta "outleft", a_out_left
          outleta "outright", a_out_right
          ;printks "Buzzer         i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", 1, p1, p2, p3, p4, p5, p7, active(p1), dbamp(rms(a_out_left)), dbamp(rms(a_out_right))
          endin

          gk_Guitar_midi_dynamic_range chnexport "gk_Guitar_midi_dynamic_range", 3 ; 127
        gk_Guitar_midi_dynamic_range init 30
        gk_Guitar_level chnexport "gk_Guitar_level", 3
        gk_Guitar_level init -7.9
        gk_Guitar_space_left_to_right chnexport "gk_Guitar_space_left_to_right", 3
        gk_Guitar_space_left_to_right init .5
        
        instr Guitar
        ; Michael Gogins
        ; Simple emulation of a Spanish guitar.
        ; Considerably cleaned up after close listening and systematic testing. 
        ; But I think the plain `pluck` opcode is inherently a bit noisy. The 
        ; waveform is just jagged at first.
        i_instrument = p1
        i_time = p2
        ; Make indefinite notes last no longer than the physical decay.
        i_physical_decay = 20
        if p3 == -1 then
        i_duration = i_physical_decay
        else
        i_duration = p3
        endif
        i_midi_key = p4
        i_midi_dynamic_range = i(gk_Guitar_midi_dynamic_range)
        i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
        k_space_front_to_back = p6
        if p7 ==0 then
        k_space_left_to_right = gk_Guitar_space_left_to_right
        else
        k_space_left_to_right = p7
        endif
        k_space_bottom_to_top = p8
        i_phase = p9
        i_frequency = cpsmidinn(i_midi_key)
        ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
        i_level_correction = 73
        i_normalization = ampdb(-i_level_correction) / 2
        i_amplitude = ampdb(i_midi_velocity) * i_normalization
        k_gain = ampdb(gk_Guitar_level)
        i_frequency2 = i_frequency
        a_signal pluck 1.0, i_frequency, i_frequency2, 0, 6
        a_top_body reson a_signal, 110, 80
        a_bottom_body reson a_signal, 220, 100
        a_whole_body reson a_signal, 440, 80
        a_signal = (.6 * a_top_body + .8 * a_bottom_body + .6 * a_whole_body + .4 * a_signal) 
        ; For testing envelopes with a simple signal that lacks confounding artifacts.
        ; a_signal oscils .1, i_frequency2, 0
        ; For testing envelopes with a DC signal (shows only the envelope).
        ; a_signal = .25
        
        ; As with most software instruments that are modeled on an impulse exciting a 
        ; resonator, there should be two envelopes. The "physical" envelope must have a 
        ; fixed decay ending at zero.
        i_declick_minimum = .003
        i_attack = .001 / i_frequency + i_declick_minimum
        i_exponent = 7
        a_physical_envelope transeg 0,   i_attack, i_exponent,  1,   i_physical_decay, -i_exponent,  0
        ; The de-clicking envelope must have attack and release segments that damp 
        ; artifacts in the signal. The duration of these segments depends on 
        ; the behavior of the instrument, and may vary as a function of frequency.
        i_declick_attack = i_attack
        i_declick_release = i_declick_minimum * 2
        ; The end of the note must be extended _past_ the end of the release segment.
        xtratim 0.05
        a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
        ; The envelope of the instrument is the product of the physical envelope times 
        ; the declicking envelope. 
        a_envelope = a_physical_envelope * a_declicking_envelope
        ; That envelope is then low-pass filtered to remove most discontinuities.
        a_filtered_envelope tonex a_envelope, 40, 4
        ; Calibrated so MIDI velocity 80 peaks at -24 dBFS (0dbfs=3).
        i_ref_level_scale = 10.05568606
        a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain *.001 * i_ref_level_scale
        
        a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
        outleta "outleft", a_out_left
        outleta "outright", a_out_right
        prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
        endin

        gk_Plucked_midi_dynamic_range chnexport "gk_Plucked_midi_dynamic_range", 3
        gk_Plucked_midi_dynamic_range init 30
        gk_Plucked_space_left_to_right chnexport "gk_Plucked_space_left_to_right", 3
        gk_Plucked_space_left_to_right init .5
        gk_Plucked_level chnexport "gk_Plucked_level", 3
        gk_Plucked_level init -7.9
        
        gi_Plucked_sine ftgen 0, 0, 65537, 10, 1
        
        instr Plucked
        ; Author: Michael Gogins
        i_instrument = p1
        i_time = p2
        ; Make indefinite notes last no longer than the physical decay.
        i_physical_decay = 20
        if p3 == -1 then
        i_duration = i_physical_decay
        else
        i_duration = p3
        endif
        i_midi_key = p4
        i_midi_dynamic_range = i(gk_Plucked_midi_dynamic_range)
        i_midi_velocity = p5 ;* i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
        i_midi_velocity ampmidid i_midi_velocity, i_midi_dynamic_range
        k_space_front_to_back = p6
        if p7 == 0 then
        k_space_left_to_right = gk_Plucked_space_left_to_right
        else
        k_space_left_to_right = p7
        endif
        k_space_bottom_to_top = p8
        i_phase = p9
        i_detune_cents = 1.5
        i_detune = i_detune_cents / 100
        i_frequency1 = cpsmidinn(i_midi_key - i_detune)
        i_frequency2 = cpsmidinn(i_midi_key)
        i_frequency3 = cpsmidinn(i_midi_key + i_detune)
        ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
        i_overall_amps = 26
        i_normalization = ampdb(-(i_overall_amps)) / 2
        i_amplitude = ampdb(i_midi_velocity) * i_normalization
        k_gain = ampdb(gk_Plucked_level)
        asignal1 wgpluck2 0.1, 1.0, i_frequency1, 0.25, 0.222
        asignal2 wgpluck2 0.1, 1.0, i_frequency2, 0.20, 0.223
        asignal3 wgpluck2 0.1, 1.0, i_frequency3, 0.23, 0.225
        a_signal = (asignal1 + asignal2 + asignal3)
        ; As with most instruments that are based upon an impulse delivered to a 
        ; resonator, there are two envelopes, one for the physical decay with a 
        ; fixed release ending at zero, and one with a release segment to remove 
        ; clicks from the attack and release.
        ;
        ; As with most software instruments that are modeled on an impulse exciting a 
        ; resonator, there should be two envelopes. The "physical" envelope must have a 
        ; fixed decay ending at zero.
        i_declick_minimum = .001
        i_attack = .001 / i_frequency2 + i_declick_minimum
        i_exponent = 7
        a_physical_envelope transeg 0,   i_attack, i_exponent,  1,   i_physical_decay, -i_exponent,  0
        ; The de-clicking envelope must have attack and release segments that damp 
        ; artifacts in the signal. The duration of these segments depends on 
        ; the behavior of the instrument, and may vary as a function of frequency.
        i_declick_attack = i_attack
        i_declick_release = i_declick_minimum * 2
        ; The end of the note must be extended _past_ the end of the release segment.
        xtratim 0.05
        a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
        ; The envelope of the instrument is the product of the physical envelope times 
        ; the declicking envelope. 
        a_envelope = a_physical_envelope * a_declicking_envelope
        ; That envelope is then low-pass filtered to remove most discontinuities.
        a_filtered_envelope tonex a_envelope, 40, 4
        ; Calibrated so MIDI velocity 80 peaks at -24 dBFS (0dbfs=3).
        i_ref_level_scale = 199.87167810
        a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain *.05 * i_ref_level_scale
        
        a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
        outleta "outleft", a_out_left
        outleta "outright", a_out_right
        prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
        endin

        gk_TubularBell_level chnexport "gk_TubularBell_level", 3
        gi_TubularBell_crossfade chnexport "gi_TubularBell_crossfade", 3
        gi_TubularBell_vibrato_depth chnexport "gi_TubularBell_vibrato_depth", 3
        gi_TubularBell_vibrato_rate chnexport "gi_TubularBell_vibrato_rate", 3
        
        gk_TubularBell_level init -7.9
        gi_TubularBell_crossfade init 2
        gi_TubularBell_vibrato_depth init .1
        gi_TubularBell_vibrato_rate init 5
        gk_TubularBell_midi_dynamic_range chnexport "gk_TubularBell_midi_dynamic_range", 3 ; 127
        gk_TubularBell_midi_dynamic_range init 30
        
        gk_TubularBell_space_left_to_right chnexport "gk_TubularBell_space_left_to_right", 3
        gk_TubularBell_space_left_to_right init .5
        
        gi_TubularBell_isine ftgen 0, 0, 65537, 10, 1
        gi_TubularBell_icosine ftgen 0, 0, 65537, 11, 1
        gi_TubularBell_icook3 ftgen 0, 0, 65537, 10, 1, .4, 0.2, 0.1, 0.1, .05
        
        instr TubularBell
        ; Authors: Perry Cook, John ffitch, Michael Gogins
        i_instrument = p1
        i_time = p2
        i_physical_decay = 5
        if p3 == -1 then
        i_duration = i_physical_decay
        else
        i_duration = p3
        endif
        i_midi_key = p4
        i_midi_velocity = p5
        k_space_front_to_back = p6
        if p7 ==0 then
        k_space_left_to_right = gk_TubularBell_space_left_to_right
        else
        k_space_left_to_right = p7
        endif
        k_space_bottom_to_top = p8
        i_phase = p9
        i_frequency = cpsmidinn(i_midi_key)
        ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
        i_overall_amps = 12.5
        i_normalization = ampdb(-i_overall_amps) / 2
        i_midi_dynamic_range = i(gk_TubularBell_midi_dynamic_range)
        i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
        i_amplitude = ampdb(i_midi_velocity) * i_normalization
        k_gain = ampdb(gk_TubularBell_level)
        iattack = 0.002
        isustain = p3
        irelease = 0.05
        iindex = 1
        ifn1 = gi_TubularBell_isine
        ifn2 = gi_TubularBell_icook3
        ifn3 = gi_TubularBell_isine
        ifn4 = gi_TubularBell_isine
        ivibefn = gi_TubularBell_icosine
        a_signal fmbell 1, i_frequency, iindex, gi_TubularBell_crossfade, gi_TubularBell_vibrato_depth, gi_TubularBell_vibrato_rate, ifn1, ifn2, ifn3, ifn4, ivibefn
        i_attack = .002
        i_sustain = i_duration
        i_release = 0.01
        ; As with most software instruments that are modeled on an impulse exciting a 
        ; resonator, there should be two envelopes. The "physical" envelope must have a 
        ; fixed decay ending at zero.
        i_declick_minimum = .001
        i_attack = .001 / i_frequency + i_declick_minimum
        i_exponent = 7
        a_physical_envelope transeg 0,   i_attack, i_exponent,  1,   i_physical_decay, -i_exponent,  0
        ; The de-clicking envelope must have attack and release segments that damp 
        ; artifacts in the signal. The duration of these segments depends on 
        ; the behavior of the instrument, and may vary as a function of frequency.
        i_declick_attack = .004
        i_declick_release = i_declick_minimum * 2
        ; The end of the note must be extended _past_ the end of the release segment.
        xtratim 0.05
        a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
        ; The envelope of the instrument is the product of the physical envelope times 
        ; the declicking envelope. 
        a_envelope = a_physical_envelope * a_declicking_envelope
        ; That envelope is then low-pass filtered to remove most discontinuities.
        a_filtered_envelope tonex a_envelope, 120, 4
        ; Calibrated so MIDI velocity 80 peaks at -24 dBFS (0dbfs=3).
        i_ref_level_scale = 3.03932487
        a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain *.001 * i_ref_level_scale
        
        a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
        outleta "outleft", a_out_left
        outleta "outright", a_out_right
        prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
        endin

        gk_Harpsichord_level chnexport "gk_Harpsichord_level", 3
        gk_Harpsichord_pick chnexport "gk_Harpsichord_pick", 3
        gk_Harpsichord_reflection chnexport "gk_Harpsichord_reflection", 3
        gk_Harpsichord_pluck chnexport "gk_Harpsichord_pluck", 3
        gk_Harpsichord_midi_dynamic_range chnexport "gk_Harpsichord_midi_dynamic_range", 3
        gk_Harpsichord_space_left_to_right chnexport "gk_Harpsichord_space_left_to_right", 3
        
        ; The five voices that were calibrated to peak at -24 dBFS (FMWaterBell,
        ; Guitar, Plucked, TubularBell, Harpsichord) share the same level so that
        ; their loudness is equal.
        gk_Harpsichord_level init -7.9
        gk_Harpsichord_pick init .075
        gk_Harpsichord_reflection init .5
        gk_Harpsichord_pluck init .75
        gk_Harpsichord_midi_dynamic_range init 20
        gk_Harpsichord_space_left_to_right init .5
        
        gi_Harpsichord_harptable ftgen 0, 0, 65537, 7, -1, 1024, 1, 1024, -1
        
        instr Harpsichord
        i_instrument = p1
        i_time = p2
        ; Make indefinite notes last no longer than the physical decay.
        i_physical_decay = 40
        if p3 == -1 then
        i_duration = i_physical_decay
        else
        i_duration = p3
        endif
        i_midi_key = p4
        i_midi_dynamic_range = i(gk_Harpsichord_midi_dynamic_range)
        i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.6 - i_midi_dynamic_range / 2)
        k_space_front_to_back = p6
        if p7 == 0 then
        k_space_left_to_right = gk_Harpsichord_space_left_to_right
        else
        k_space_left_to_right = p7
        endif
        k_space_bottom_to_top = p8
        i_phase = p9
        i_frequency = cpsmidinn(i_midi_key)
        ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
        i_level_correction = 66
        i_normalization = ampdb(-i_level_correction) / 2
        i_amplitude = ampdb(i_midi_velocity) * i_normalization
        k_gain = ampdb(gk_Harpsichord_level)
        iHz = cpsmidinn(i_midi_key)
        kHz = k(iHz)
        a_physical_envelope transeg 1.0, i_physical_decay, -25.0, 0.0
        apluck pluck i_amplitude * k_gain, kHz, iHz, 0, 1
        aharp poscil a_physical_envelope, kHz, gi_Harpsichord_harptable
        aharp2 balance apluck, aharp
        a_signal	= (apluck + aharp2)
        i_attack = .0005
        i_sustain = p3
        i_release = 0.01
        ; The end of the note must be extended _past_ the end of the release segment.
        xtratim 0.05
        i_declick_attack init .0008
        i_declick_release init .01
        a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
        a_envelope = a_declicking_envelope
        a_filtered_envelope tonex a_envelope, 40, 4
        ; Calibrated so MIDI velocity 80 peaks at -24 dBFS (0dbfs=3).
        i_ref_level_scale = 2.70329523
        a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain * i_ref_level_scale
        
        a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
        outleta "outleft", a_out_left
        outleta "outright", a_out_right
        ;printks "Harpsichord      %9.4f   %9.4f\n", 0.5, a_out_left, a_out_right
        prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
        endin

          ; Instrument 6: SeidelHarmOsc (replaces Rhodes/fmrhode).
        gi_SeidelHarmOsc_tabsz init 2^16
        
        gi_SeidelHarmOsc_Sin     ftgen 0, 0, gi_SeidelHarmOsc_tabsz, 9, 1,1,0
        gi_SeidelHarmOsc_Tri     ftgen 0, 0, gi_SeidelHarmOsc_tabsz, 9, 1,1,0,  3,0.333,180,  5,0.2,0,  7,0.143,180, 9,0.111,0, 11,0.091,180, 13,0.077,0, 15,0.067,180, 17,0.059,0, 19,0.053,180, 21,0.048,0, 23,0.043,180, 25,0.04,0, 27,0.037,180, 29,0.034,0, 31,0.032,180
        gi_SeidelHarmOsc_Saw     ftgen 0, 0, gi_SeidelHarmOsc_tabsz, 7, 0, gi_SeidelHarmOsc_tabsz/2, 1, 0, -1, gi_SeidelHarmOsc_tabsz/2, 0
        gi_SeidelHarmOsc_Square  ftgen 0, 0, gi_SeidelHarmOsc_tabsz, 7, 1, gi_SeidelHarmOsc_tabsz/2, 1, 0, -1, gi_SeidelHarmOsc_tabsz/2, -1
        gi_SeidelHarmOsc_Prime   ftgen 0, 0, gi_SeidelHarmOsc_tabsz, 9, 1,1,0,  2,0.5,0,  3,0.3333,0,  5,0.2,0,   7,0.143,0,  11,0.0909,0,  13,0.077,0,   17,0.0588,0,  19,0.0526,0, 23,0.0435,0, 27,0.037,0, 31,0.032,180
        gi_SeidelHarmOsc_Fib     ftgen 0, 0, gi_SeidelHarmOsc_tabsz, 9, 1,1,0,  2,0.5,0,  3,0.3333,0,  5,0.2,0,   8,0.125,0,  13,0.0769,0,  21,0.0476,0,  34,0.0294,0 ;,  55,0.0182,0,  89,0.0112,0, 144,0.0069,0
        
        gi_SeidelHarmOsc_NumTables = 5
        gi_SeidelHarmOsc_List ftgen 1000, 0, gi_SeidelHarmOsc_NumTables, -2, gi_SeidelHarmOsc_Tri, gi_SeidelHarmOsc_Saw, gi_SeidelHarmOsc_Square, gi_SeidelHarmOsc_Prime, gi_SeidelHarmOsc_Fib, gi_SeidelHarmOsc_Sin
        gi_SeidelHarmOsc_Morf ftgen 1001, 0, gi_SeidelHarmOsc_tabsz, 10, 1
        
        gi_SeidelHarmOsc_lforabsz init 2^13
        gi_SeidelHarmOsc_LfoTri ftgen 0, 0, gi_SeidelHarmOsc_lforabsz, 7, 0, gi_SeidelHarmOsc_lforabsz/4, 1, gi_SeidelHarmOsc_lforabsz/2, -1, gi_SeidelHarmOsc_lforabsz/4, 0
        
        gk_SeidelHarmOsc_level chnexport "gk_SeidelHarmOsc_level", 3 ;  0
        gi_SeidelHarmOsc_attack chnexport "gi_SeidelHarmOsc_attack", 3 ;  0.003
        gi_SeidelHarmOsc_petals chnexport "gi_SeidelHarmOsc_petals", 3 ;  2.99
        gi_SeidelHarmOsc_release chnexport "gi_SeidelHarmOsc_release", 3 ;  0.01
        gk_SeidelHarmOsc_midi_dynamic_range chnexport "gk_SeidelHarmOsc_midi_dynamic_range", 3 ;  20
        
        gk_SeidelHarmOsc_level init 17.36
        gi_SeidelHarmOsc_attack init 0.003
        gi_SeidelHarmOsc_petals init 2.99
        gi_SeidelHarmOsc_release init 0.01
        gk_SeidelHarmOsc_midi_dynamic_range init 20
        
        gk_SeidelHarmOsc_P1 chnexport "gk_SeidelHarmOsc_P1", 3
        gk_SeidelHarmOsc_IN1CON chnexport "gk_SeidelHarmOsc_IN1CON", 3
        gk_SeidelHarmOsc_IN1C1 chnexport "gk_SeidelHarmOsc_IN1C1", 3
        
        gk_SeidelHarmOsc_P1 init 0.1
        gk_SeidelHarmOsc_IN1CON init 0.1
        gk_SeidelHarmOsc_IN1C1 init 1
        
        gk_SeidelHarmOsc_P2 chnexport "gk_SeidelHarmOsc_P2", 3
        gk_SeidelHarmOsc_IN2C1 chnexport "gk_SeidelHarmOsc_IN2C1", 3
        gk_SeidelHarmOsc_IN2CON chnexport "gk_SeidelHarmOsc_IN2CON", 3
        
        gk_SeidelHarmOsc_P2 init 2.7
        gk_SeidelHarmOsc_IN2C1 init 1
        gk_SeidelHarmOsc_IN2CON init 0.1
        
        gk_SeidelHarmOsc_P3 chnexport "gk_SeidelHarmOsc_P3", 3
        gk_SeidelHarmOsc_IN3C1 chnexport "gk_SeidelHarmOsc_IN3C1", 3
        gk_SeidelHarmOsc_IN3CON chnexport "gk_SeidelHarmOsc_IN3CON", 3
        
        gk_SeidelHarmOsc_P3 init -4
        gk_SeidelHarmOsc_IN3C1 init 1
        gk_SeidelHarmOsc_IN3CON init 0.1
        
        gk_SeidelHarmOsc_P4 chnexport "gk_SeidelHarmOsc_P4", 3
        gk_SeidelHarmOsc_IN4C1 chnexport "gk_SeidelHarmOsc_IN4C1", 3
        gk_SeidelHarmOsc_IN4CON chnexport "gk_SeidelHarmOsc_IN4CON", 3
        
        gk_SeidelHarmOsc_P4 init -4.82
        gk_SeidelHarmOsc_IN4C1 init 1
        gk_SeidelHarmOsc_IN4CON init 0.1
        
        gi_SeidelHarmOsc_pitch_bend_table ftgen 0, 0, 1024, -7, 1, 1024, 1 
        gi_SeidelHarmOsc_sine ftgen 0, 0, 65537, 10, 1
        
        instr SeidelHarmOsc
        i_instrument = p1
        i_time = p2
        i_sustain = p3
        xtratim gi_SeidelHarmOsc_attack + gi_SeidelHarmOsc_release
        i_midi_key = p4
        i_midi_dynamic_range = i(gk_SeidelHarmOsc_midi_dynamic_range)
        i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.6 - i_midi_dynamic_range / 2)
        // Spatial location is specified in Ambisonic coordinates.
        k_space_front_to_back = p6
        // AKA stereo pan.
        k_space_left_to_right = p7
        k_space_bottom_to_top = p8
        i_phase = p9
        i_frequency = cpsmidinn(i_midi_key)
        // Adjust the following value until "overall amps" at the end of performance is about -6 dB.
        i_level_correction = 87
        i_normalization = ampdb(-i_level_correction) / 2
        i_amplitude = ampdb(i_midi_velocity) * i_normalization
        k_gain = ampdb(gk_SeidelHarmOsc_level)
        ; prints("p1=%f, p2=%f, p3=%f, p4=%f\n", p1, p2, p3, p4)
        ;;;kfreq chnget sprintf("FREQ%d", p4)
        kfreq init i_frequency
        
        kin1con init 0
        kin2con init 0
        kin3con init 0
        kin4con init 0
        
        koff  init 0.001
        koff1 init 0.001
        koff2 init 2 * 0.001
        koff3 init 3 * 0.001
        koff4 init 5 * 0.001
        koffa = scale2(gk_SeidelHarmOsc_P1, 0.001, 0.1, -10, 10)
        if (gk_SeidelHarmOsc_IN1CON == 1) then
        koffb = scale2(gk_SeidelHarmOsc_IN1C1, 0.001, 0.1, 0, 10)
        koff = koffa + koffb
        else
        koff = koffa
        endif
        koff1 = koff
        koff2 = 2 * koff
        koff3 = 3 * koff
        koff4 = 5 * koff
        
        itbl = gi_SeidelHarmOsc_Morf
        kndx init 0
        kndxa = scale2(gk_SeidelHarmOsc_P2, 0, gi_SeidelHarmOsc_NumTables-1.01, -10, 10)
        if (gk_SeidelHarmOsc_IN2CON == 1) then
        kndxb = scale2(gk_SeidelHarmOsc_IN2C1, 0, gi_SeidelHarmOsc_NumTables-1.01, 0, 10)
        kndx = kndxa + kndxb
        else
        kndx = kndxa
        endif
        ftmorf kndx, gi_SeidelHarmOsc_List, gi_SeidelHarmOsc_Morf
        
        kamp init 0.8/9
        
        ; a1 oscil3 kamp, kfreq, itbl
        a2 oscil3 kamp, kfreq+koff1, itbl
        a3 oscil3 kamp, kfreq+koff2, itbl
        a4 oscil3 kamp, kfreq+koff3, itbl
        a5 oscil3 kamp, kfreq+koff4, itbl
        a6 oscil3 kamp, kfreq-koff1, itbl
        a7 oscil3 kamp, kfreq-koff2, itbl
        a8 oscil3 kamp, kfreq-koff3, itbl
        a9 oscil3 kamp, kfreq-koff4, itbl
        
        kdst init 0
        kdsta = scale2(gk_SeidelHarmOsc_P3, 0, 10, -10, 10)
        if (gk_SeidelHarmOsc_IN3CON == 1) then
        kdstb = scale2(gk_SeidelHarmOsc_IN3C1, 0, 10, 0, 10)
        kdst = kdsta + kdstb
        else
        kdst = kdsta
        endif
        
        aL = a2+a4+a6+a8
        aR = a3+a5+a7+a9
        ; Exciter-style grit: distort only above the note band, mix quietly.
        ; Avoids midrange hash sitting on the same partials as the dry tone.
        i_exciter_hz = limit(i_frequency * 4.0, 1200, 6000)
        a_hpL butterhp aL, i_exciter_hz
        a_hpR butterhp aR, i_exciter_hz
        a_gritL distort1 a_hpL, kdst * 0.45, 0.1, 0, 0
        a_gritR distort1 a_hpR, kdst * 0.45, 0.1, 0, 0
        a_gritL butterhp a_gritL, i_exciter_hz
        a_gritR butterhp a_gritR, i_exciter_hz
        aoutL = aL + a_gritL * 0.22
        aoutR = aR + a_gritR * 0.22
        aoutL butterlp aoutL, 14000
        aoutR butterlp aoutR, 14000
        
        kpana = scale2(gk_SeidelHarmOsc_P4, 0, 7, -10, 10)
        if (gk_SeidelHarmOsc_IN4CON == 1) then
        kpanb = scale2(gk_SeidelHarmOsc_IN4C1, 0, 5, 0, 10)
        kpan = kpana + kpanb
        else
        kpan = kpana
        endif
        if (kpan == 0) then
        kext = 0
        else
        kext = 0.1
        endif
        klfoL oscili 0.49, kpan-kext, gi_SeidelHarmOsc_LfoTri, 90
        klfoR oscili 0.49, kpan+kext, gi_SeidelHarmOsc_LfoTri, 270
        klfoL += 0.5
        klfoR += 0.5
        aoutL1, aoutR1 pan2 aoutL, klfoL
        aoutL2, aoutR2 pan2 aoutR, klfoR
        aoutL = aoutL1+aoutL2
        aoutR = aoutR1+aoutR2
        
        aenv madsr 0.07,0,1,0.1
        a_out_left = aoutL * aenv * k_gain * i_amplitude
        a_out_right = aoutR * aenv * k_gain * i_amplitude
        ;;; outs aoutL*aenv, aoutR*aenv
        ;;; a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
        outleta "outleft", a_out_left
        outleta "outright", a_out_right
        ;printks "WGPluck      %9.4f   %9.4f\n", 0.5, a_out_left, a_out_right
        prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
        endin
        
          gk_Phaser_attack chnexport "gk_Phaser_attack", 3 ;  .125
          gk_Phaser_release chnexport "gk_Phaser_release", 3 ;  .125
          gk_Phaser_ratio1 chnexport "gk_Phaser_ratio1", 3 ;  1
          gk_Phaser_ratio2 chnexport "gk_Phaser_ratio2", 3 ;  1/5
          gk_Phaser_index1 chnexport "gk_Phaser_index1", 3 ;  1.01
          gk_Phaser_index2 chnexport "gk_Phaser_index2", 3 ;  .103
          gk_Phaser_level chnexport "gk_Phaser_level", 3 ;  0.5
          gk_Phaser_midi_dynamic_range chnexport "gk_Phaser_midi_dynamic_range", 3 ;  20
          gk_Phaser_attack init .125
          gk_Phaser_release init .125
          gk_Phaser_ratio1 init 1
          gk_Phaser_ratio2 init 1/5
          gk_Phaser_index1 init 1.01
          gk_Phaser_index2 init .103
          gk_Phaser_level init 5.08
          gk_Phaser_midi_dynamic_range init 20
          gi_Phaser_sine ftgen 0,0,65537,10,1
          instr Phaser
          i_instrument = p1
          i_time = p2
          i_duration = p3
          i_midi_key = p4
          i_midi_dynamic_range = i(gk_Phaser_midi_dynamic_range)
          i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
          k_space_front_to_back = p6
          k_space_left_to_right = p7
          k_space_bottom_to_top = p8
          i_phase = p9
          i_frequency = cpsmidinn(i_midi_key)
          ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
          i_level_correction = 81
          i_normalization = ampdb(-i_level_correction) / 2
          i_amplitude = ampdb(i_midi_velocity) * i_normalization
          k_gain = ampdb(gk_Phaser_level)
          i_attack = i(gk_Phaser_attack)
          i_release = i(gk_Phaser_release)
          i_sustain = 1000
          xtratim i_release + 0.02
          a_envelope transegr 0.0, i_attack / 2.0, 1.5, i_amplitude / 2.0, i_attack / 2.0, -1.5, i_amplitude, i_sustain, 0.0, i_amplitude, i_release / 2.0, 1.5, i_amplitude / 2.0, i_release / 2.0, -1.5, 0
          a1,a2 crosspm gk_Phaser_ratio1, gk_Phaser_ratio2, gk_Phaser_index1, gk_Phaser_index2, i_frequency, gi_Phaser_sine, gi_Phaser_sine
          a_signal = (a1 + a2) * k_gain * a_envelope
          prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
          a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
          outleta "outleft", a_out_left
          outleta "outright", a_out_right
          ;printks "Phaser         i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", 1, p1, p2, p3, p4, p5, p7, active(p1), dbamp(rms(aleft)), dbamp(rms(aright))
          endin
          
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
          gk_Droner_level chnexport "gk_Droner_level", 3
          gi_Droner_waveform chnexport "gi_Droner_waveform", 3
          gk_Droner_partial1 init .5
          gk_Droner_partial2 init .05
          gk_Droner_partial3 init .1
          gk_Droner_partial4 init .2
          gk_Droner_partial5 init .1
          gk_Droner_partial6 init 0
          gk_Droner_partial7 init 0
          gk_Droner_partial8 init 0
          gk_Droner_partial9 init 0
          gk_Droner_partial10 init 0
          gk_Droner_level init -4.41
          gi_Droner_waveform init 0
          gk_Droner_space_left_to_right chnexport "gk_Droner_space_left_to_right", 3
          gk_Droner_space_left_to_right init .5
          gi_Droner_sine ftgen 0, 0, 65537, 10, 1, 0, .02
          instr Droner
          i_instrument = p1
          i_time = p2
          ; Make indefinite notes last no longer than the physical decay.
          i_physical_decay = 200000
          if p3 == -1 then
          i_duration = i_physical_decay
          else
          i_duration = p3
          endif
          i_midi_key = p4
          i_midi_velocity = p5
          k_space_front_to_back = p6
          if p7 ==0 then
          k_space_left_to_right = gk_Droner_space_left_to_right
          else
          k_space_left_to_right = p7
          endif
          k_space_bottom_to_top = p8
          i_phase = p9
          i_frequency = cpsmidinn(i_midi_key)
          ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
          i_overall_amps = 19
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
          idecay = .1
          isustain = p3
          aenvelope transegr 0.0, iattack / 2.0, 1.5, 1 / 2.0, iattack / 2.0, -1.5, 1, isustain, 0.0, 1, idecay / 2.0, 1.5, 1 / 2.0, idecay / 2.0, -1.5, 0
          ihertz = cpsmidinn(i_midi_key)
          if iwaveform == 0 goto i_waveform_0
          if iwaveform == 1 goto i_waveform_1
          if iwaveform == 2 goto i_waveform_2
          i_waveform_0:
          asignal poscil3 1, ihertz, gi_Droner_sine
          goto i_waveform_endif
          i_waveform_1:
          asignal vco2 1, ihertz, 8 ; integrated saw
          goto i_waveform_endif
          i_waveform_2:
          asignal vco2 1, ihertz, 12 ; triangle
          i_waveform_endif:
          a_signal chebyshevpoly asignal, 0, k1, k2, k3, k4, k5, k6, k7, k8, k9, k10
          ;adeclicking linsegr 0, .004, 1, p3 - .014, 1, .1, 0
          ;a_signal = asignal * adeclicking
          ;
          ; The de-clicking envelope must have attack and release segments that damp 
          ; artifacts in the signal. The duration of these segments depends on 
          ; the behavior of the instrument, and may vary as a function of frequency.
          i_declick_attack = .005
          i_declick_release = .01
          ; The end of the note must be extended _past_ the end of the release segment.
          xtratim 0.12
          a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
          ; The envelope of the instrument is the product of the physical envelope times 
          ; the declicking envelope. 
          a_envelope = aenvelope * a_declicking_envelope
          ; That envelope is then low-pass filtered to remove most discontinuities.
          a_filtered_envelope tonex a_envelope, 40, 4
          a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain *.001
          prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
          a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
          outleta "outleft", a_out_left
          outleta "outright", a_out_right
          endin
            
          gk_Sweeper_midi_dynamic_range chnexport "gk_Sweeper_midi_dynamic_range", 3 ;  127
          gk_Sweeper_attack chnexport "gk_Sweeper_attack", 3 ;  .125
          gk_Sweeper_release chnexport "gk_Sweeper_release", 3 ;  .25
          gk_Sweeper_britel chnexport "gk_Sweeper_britel", 3 ;  0.1
          gk_Sweeper_briteh chnexport "gk_Sweeper_briteh", 3 ;  2.9
          gk_Sweeper_britels chnexport "gk_Sweeper_britels", 3 ;  2
          gk_Sweeper_britehs chnexport "gk_Sweeper_britehs", 3 ;  1
          gk_Sweeper_level chnexport "gk_Sweeper_level", 3 ;  0
          gk_Sweeper_midi_dynamic_range init 20
          gk_Sweeper_attack init .125
          gk_Sweeper_release init .1
          gk_Sweeper_britel init .01
          gk_Sweeper_briteh init 5
          gk_Sweeper_britels init .5
          gk_Sweeper_britehs init 1.75
          gk_Sweeper_level init -2.28
          gk_Sweeper_space_left_to_right chnexport "gk_Sweeper_space_left_to_right", 3
          gk_Sweeper_space_left_to_right init .5
          gi_Sweeper_sine ftgen 0, 0, 65537, 10, 1
          gi_Sweeper_octfn ftgen 0, 0, 65537, -19, 1, 0.5, 270, 0.5
          instr Sweeper
          //////////////////////////////////////////////
          // Original by Iain McCurdy.
          // Adapted by Michael Gogins.
          //////////////////////////////////////////////
          i_instrument = p1
          i_time = p2
          i_duration = p3
          i_midi_key = p4
          i_midi_dynamic_range = i(gk_Sweeper_midi_dynamic_range)
          i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
          k_space_front_to_back = p6
          if p7 ==0 then
          k_space_left_to_right = gk_Sweeper_space_left_to_right
          else
          k_space_left_to_right = p7
          endif
          k_space_bottom_to_top = p8
          i_phase = p9
          i_frequency = cpsmidinn(i_midi_key)
          ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
          i_level_correction = 34.2
          i_normalization = ampdb(-i_level_correction) / 2
          i_amplitude = ampdb(i_midi_velocity) * i_normalization
          k_gain = ampdb(gk_Sweeper_level)
          iattack = i(gk_Sweeper_attack)
          irelease = i(gk_Sweeper_release)
          isustain = p3
          kenvelope transegr 0.0, iattack / 2.0, 1.5, i_amplitude / 2.0, iattack / 2.0, -1.5, i_amplitude, isustain, 0.0, i_amplitude, irelease / 2.0, 1.5, i_amplitude / 2.0, irelease / 2.0, -1.5, 0
          ihertz = i_frequency
          icps = ihertz
          kamp expseg 0.001,0.02,0.2,p3-0.01,0.001
          ktonemoddep jspline 0.01,0.05,0.2
          ktonemodrte jspline 6,0.1,0.2
          ktone poscil3 ktonemoddep, ktonemodrte, gi_Sweeper_sine
          ; kres rspline krangeMin, krangeMax, kcpsMin, kcpsMax
          kbrite rspline gk_Sweeper_britel, gk_Sweeper_briteh, gk_Sweeper_britels, gk_Sweeper_britehs
          ibasfreq init icps
          ioctcnt init 3
          iphs init 0
          a1 hsboscil kenvelope, ktone, kbrite, ibasfreq, gi_Sweeper_sine, gi_Sweeper_octfn, ioctcnt, iphs
          amod poscil3 0.25, ibasfreq*(1/3), gi_Sweeper_sine
          arm = a1*amod
          kmix expseg 0.001, 0.01, rnd(1), rnd(3)+0.3, 0.001
          kmix=.25
          a1 ntrpol a1, arm, kmix
          kpanrte jspline 5, 0.05, 0.1
          kpandep jspline 0.9, 0.2, 0.4
          kpan poscil3 kpandep, kpanrte, gi_Sweeper_sine
          ;a1,a2 pan2 a1, kpan
          a1,a2 pan2 a1, k_space_left_to_right
          aleft delay a1, rnd(0.1)
          aright delay a2, rnd(0.11)
          a_signal = (aleft + aright)
          ; As with most software instruments that are modeled on an impulse exciting a 
          ; resonator, there should be two envelopes. The "physical" envelope must have a 
          ; fixed decay ending at zero.
          i_declick_minimum = .003
          i_attack = .001 / i_frequency + i_declick_minimum
          i_declick_attack = i_attack
          i_declick_release = i_declick_minimum * 2
          ; The end of the note must be extended _past_ the end of the release segment.
          xtratim irelease + 0.02
          a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
          ; The envelope of the instrument is the product of the physical envelope times 
          ; the declicking envelope. 
          a_envelope = a_declicking_envelope
          ; That envelope is then low-pass filtered to remove most discontinuities.
          a_filtered_envelope tonex a_envelope, 40, 4
          a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain *.001
          prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
          a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
          outleta "outleft", a_out_left
          outleta "outright", a_out_right
          ; (A direct "outs" here bypassed the master level; all sound now goes through MasterOutput.)
          endin
            
          //////////////////////////////////////////////
          // Original by Steven Yi.
          // Adapted by Michael Gogins.
          //////////////////////////////////////////////
          gk_FMWaterBell_level chnexport "gk_FMWaterBell_level", 3 ; 0
          gi_FMWaterBell_attack chnexport "gi_FMWaterBell_attack", 3 ; 0.002
          gi_FMWaterBell_release chnexport "gi_FMWaterBell_release", 3 ; 0.01
          gi_FMWaterBell_sustain chnexport "gi_FMWaterBell_sustain", 3 ; 20
          gi_FMWaterBell_sustain_level chnexport "gi_FMWaterBell_sustain_level", 3 ; .1
          gk_FMWaterBell_index chnexport "gk_FMWaterBell_index", 3 ; .5
          gk_FMWaterBell_crossfade chnexport "gk_FMWaterBell_crossfade", 3 ; .5
          gk_FMWaterBell_vibrato_depth chnexport "gk_FMWaterBell_vibrato_depth", 3 ; 0.05
          gk_FMWaterBell_vibrato_rate chnexport "gk_FMWaterBell_vibrato_rate", 3 ; 6
          gk_FMWaterBell_midi_dynamic_range chnexport "gk_FMWaterBell_midi_dynamic_range", 3 ; 20
          gk_FMWaterBell_level init -7.9
          gi_FMWaterBell_attack init 0.002
          gi_FMWaterBell_release init 0.01
          gi_FMWaterBell_sustain init 20
          gi_FMWaterBell_sustain_level init .1
          gk_FMWaterBell_index init .5
          gk_FMWaterBell_crossfade init .5
          gk_FMWaterBell_vibrato_depth init 0.05
          gk_FMWaterBell_vibrato_rate init 6
          gk_FMWaterBell_midi_dynamic_range init 20
          gk_FMWaterBell_space_left_to_right chnexport "gk_FMWaterBell_space_left_to_right", 3
          gk_FMWaterBell_space_left_to_right init .5
          gi_FMWaterBell_cosine ftgen 0, 0, 65537, 11, 1
          instr FMWaterBell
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
          if p7 == 0 then
          k_space_left_to_right = gk_FMWaterBell_space_left_to_right
          else
          k_space_left_to_right = p7
          endif
          k_space_bottom_to_top = p8
          i_phase = p9
          i_frequency = cpsmidinn(i_midi_key)
          ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
          i_level_correction = 80
          i_normalization = ampdb(-i_level_correction) / 2
          i_amplitude = ampdb(i_midi_velocity) * i_normalization * 1.6
          k_gain = ampdb(gk_FMWaterBell_level)
          i_releasing_attack = 3 / min(i_frequency, 256)
          i_releasing_release = .01
          a_signal fmbell	1, i_frequency, gk_FMWaterBell_index, gk_FMWaterBell_crossfade, gk_FMWaterBell_vibrato_depth, gk_FMWaterBell_vibrato_rate, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine ;, gi_FMWaterBell_sustain
          a_envelope transeg 0, gi_FMWaterBell_attack, 6,  1, gi_FMWaterBell_sustain, -6,  0
          a_declicking cossegr 0, i_releasing_attack, 1, gi_FMWaterBell_sustain - 1, 1, i_releasing_release, 0
          ;;;a_signal = a_signal * i_amplitude * a_envelope * a_declicking * k_gain
          ; Calibrated so MIDI velocity 80 peaks at -24 dBFS (0dbfs=3), independent of gk_*_level.
          i_ref_level_scale = 6.76429068
          a_signal = a_signal * i_amplitude * a_envelope * a_declicking * k_gain * i_ref_level_scale
          a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
          outleta "outleft", a_out_left
          outleta "outright", a_out_right
          prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
          ;printks "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", 1, nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1), dbamp(rms(a_out_left)), dbamp(rms(a_out_right))
          endin
            
        gk_Shiner_midi_dynamic_range chnexport "gk_Shiner_midi_dynamic_range", 3 ;  127
        gk_Shiner_attack chnexport "gk_Shiner_attack", 3 ;  .0125
        gk_Shiner_release chnexport "gk_Shiner_release", 3 ;  .0125
        gk_Shiner_level chnexport "gk_Shiner_level", 3 ;  0.5
        gk_Shiner_midi_dynamic_range init 20
        gk_Shiner_attack init .0125
        gk_Shiner_release init .0125
        gk_Shiner_level init 2.94
        gk_Shiner_front_to_back chnexport "gk_Shiner_front_to_back", 3 ;  0
        gk_Shiner_left_to_right chnexport "gk_Shiner_left_to_right", 3 ;  0.5
        gk_Shiner_bottom_to_top chnexport "gk_Shiner_bottom_to_top", 3 ;  0
        gk_Shiner_front_to_back init 0
        gk_Shiner_left_to_right init 0.5
        gk_Shiner_bottom_to_top init 0
        instr Shiner
        i_instrument = p1
        i_time = p2
        ; Make indefinite notes last no longer than the physical decay.
        i_physical_decay = 20
        if p3 == -1 then
        i_duration = i_physical_decay
        else
        i_duration = p3
        endif
        i_midi_key = p4
        i_midi_dynamic_range = i(gk_Shiner_midi_dynamic_range)
        i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
        k_space_front_to_back = p6
        if p7 ==0 then
        k_space_left_to_right = gk_Shiner_left_to_right
        else
        k_space_left_to_right = p7
        endif
        k_space_bottom_to_top = p8
        i_phase = p9
        i_frequency = cpsmidinn(i_midi_key)
        ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
        i_level_correction = 42.5
        i_normalization = ampdb(-i_level_correction) / 2
        i_amplitude = ampdb(i_midi_velocity) * i_normalization
        k_gain = ampdb(gk_Shiner_level)
        iattack = i(gk_Shiner_attack)
        idecay = i(gk_Shiner_release)
        isustain = i_duration
        a_physical_envelope transeg 0.0, iattack / 2.0, 1.5, i_amplitude / 2.0, iattack / 2.0, -1.5, i_amplitude, isustain, 0.0, i_amplitude, idecay / 2.0, 1.5, i_amplitude / 2.0, idecay / 2.0, -1.5, 0
        ihertz = cpsmidinn(i_midi_key)
        gk_Harmonics = 1 * 20
        a_signal vco2 4, ihertz, 12
        kgain = ampdb(gk_Shiner_level) * .5
        ; The end of the note must be extended _past_ the end of the release segment.
        xtratim 0.05
        a_declicking_envelope cossegr 0, .005, 1,  i_duration, 1,  .01, 0
        ; The envelope of the instrument is the product of the physical envelope times 
        ; the declicking envelope. 
        a_envelope = a_physical_envelope * a_declicking_envelope
        ; That envelope is then low-pass filtered to remove most discontinuities.
        a_filtered_envelope tonex a_envelope, 40, 4
        a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain *.001
        prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
        a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
        outleta "outleft", a_out_left
        outleta "outright", a_out_right
        endin
        
        gk_Blower_grainDensity chnexport "gk_Blower_grainDensity", 3
        gk_Blower_grainDuration chnexport "gk_Blower_grainDuration", 3
        gk_Blower_grainAmplitudeRange chnexport "gk_Blower_grainAmplitudeRange", 3
        gk_Blower_grainFrequencyRange chnexport "gk_Blower_grainFrequencyRange", 3
        gk_Blower_attack chnexport "gk_Blower_attack", 3
        gk_Blower_release chnexport "gk_Blower_release", 3
        gk_Blower_level chnexport "gk_Blower_level", 3
        gk_Blower_midi_dynamic_range chnexport "gk_Blower_midi_dynamic_range", 3
        gk_Blower_grainDensity init 40
        gk_Blower_grainDuration init 0.2
        gk_Blower_grainAmplitudeRange init 100
        gk_Blower_grainFrequencyRange init 3
        gk_Blower_attack init 1.5 
        gk_Blower_release init 0.1
        gk_Blower_level init 1.41
        gk_Blower_midi_dynamic_range init 20
        gk_Blower_space_left_to_right chnexport "gk_Blower_space_left_to_right", 3
        gk_Blower_space_left_to_right init .5
        gi_Blower_grtab ftgen 0, 0, 65537, 10, 1, .3, .1, 0, .2, .02, 0, .1, .04
        gi_Blower_wintab ftgen 0, 0, 65537, 10, 1, 0, .5, 0, .33, 0, .25, 0, .2, 0, .167
        instr Blower
        //////////////////////////////////////////////
        // Original by Hans Mikelson.
        // Adapted by Michael Gogins.
        //////////////////////////////////////////////
        i_instrument = p1
        i_time = p2
        i_duration = p3
        i_midi_key = p4
        i_midi_dynamic_range = i(gk_Blower_midi_dynamic_range)
        i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
        k_space_front_to_back = p6
        if p7 ==0 then
        k_space_left_to_right = gk_Blower_space_left_to_right
        else
        k_space_left_to_right = p7
        endif
        k_space_bottom_to_top = p8
        i_phase = p9
        i_frequency = cpsmidinn(i_midi_key)
        ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
        i_level_correction = 123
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
        iattack = i(gk_Blower_attack)
        i_sustain = p3
        idecay = i(gk_Blower_release)
        xtratim idecay + 0.02
        kenvelope transegr 0.0, iattack / 2.0, 1.5, .5, iattack / 2.0, -1.5, 1, i_sustain, 0.0, 1, idecay / 2.0, 1.5, .5, idecay / 2.0, -1.5, 0
        ; Amp Fqc Dense AmpOff PitchOff GrDur GrTable WinTable MaxGrDur
        // Maybe frequency range should really be pitch range?
        aoutl grain ip4, ifqc, gk_Blower_grainDensity, gk_Blower_grainAmplitudeRange, gk_Blower_grainFrequencyRange, gk_Blower_grainDuration, igrtab, iwintab, 0.5
        aoutr grain ip4, ifqc, gk_Blower_grainDensity, gk_Blower_grainAmplitudeRange, gk_Blower_grainFrequencyRange, gk_Blower_grainDuration, igrtab, iwintab, 0.5
        a_signal = aoutl + aoutr
        i_attack = .002
        i_release = 0.01
        ; xtratim i_attack + i_release
        a_declicking linsegr 0, i_attack, 1, i_sustain, 1, i_release, 0
        ; print iattack, idecay
        a_signal = a_signal * i_amplitude * k_gain * kenvelope
        prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
        a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
        outleta "outleft", a_out_left
        outleta "outright", a_out_right
        ;printks "Blower         i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", 1, p1, p2, p3, p4, p5, p7, active(p1), dbamp(rms(a_out_left)), dbamp(rms(a_out_right))
        endin
          
          gk_ZakianFlute_midi_dynamic_range chnexport "gk_ZakianFlute_midi_dynamic_range", 3 ;  20
          gk_ZakianFlute_level chnexport "gk_ZakianFlute_level", 3 ;  0
          gk_ZakianFlute_pan chnexport "gk_ZakianFlute_pan", 3 ;  .5
          gi_ZakianFLute_seed chnexport "gi_ZakianFLute_seed", 3 ;  .5
          gi_ZakianFLute_space_left_to_front chnexport "gi_ZakianFLute_space_left_to_front", 3 ;  .5
          gk_ZakianFlute_midi_dynamic_range init 20
          gk_ZakianFlute_level init 2.94
          gk_ZakianFlute_pan init .5
          gi_ZakianFLute_seed init .5
          gi_ZakianFLute_space_left_to_front init .5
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
          instr ZakianFlute
          ; Author: Lee Zakian
          ; Adapted by: Michael Gogins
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
          i_normalization = ampdb(-i_overall_amps) / 2
          i_midi_dynamic_range = i(gk_ZakianFlute_midi_dynamic_range)
          i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
          i_amplitude = ampdb(i_midi_velocity) * i_normalization
          k_gain = ampdb(gk_ZakianFlute_level)
          ;;;xtratim iattack + irelease
          iHz = cpsmidinn(i_midi_key)
          kHz = k(iHz)
          // Bug?
          aenvelope transeg 1.0, 20.0, -10.0, 0.05
          ///aenvelope transegr 1.0, 20.0, -10.0, 0.05
          ip3 = 3;;; (p3 < 3.0 ? p3 : 3.0)
          ; parameters
          ; p4 overall amplitude scaling factor
          ip4 init i_amplitude
          ; p5 pitch in Hertz (normal pitch range: C4-C7)
          ip5 init iHz
          ; p6 percent vibrato depth, recommended values in range [-1., +1.]
          ip6 init 0.5
          ; 0.0 -> no vibrato
          ; +1. -> 1% vibrato depth, where vibrato rate increases slightly
          ; -1. -> 1% vibrato depth, where vibrato rate decreases slightly
          ; p7 attack time in seconds
          ; recommended value: .12 for slurred notes, .06 for tongued notes
          ; (.03 for short notes)
          ip7 init .08
          ; p8 decay time in seconds
          ; recommended value: .1 (.05 for short notes)
          ip8 init .08
          ; p9 overall brightness / filter cutoff factor
          ; 1 -> least bright / minimum filter cutoff frequency (40 Hz)
          ; 9 -> brightest / maximum filter cutoff frequency (10,240Hz)
          ip9 init 5
          ; initial variables
          iampscale = ip4 ; overall amplitude scaling factor
          ifreq = ip5 ; pitch in Hertz
          ivibdepth = abs(ip6*ifreq/100.0) ; vibrato depth relative to fundamental frequency
          iattack = ip7 * (1.1 - .2*gi_ZakianFLute_seed) ; attack time with up to +-10% random deviation
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947) ; reset gi_ZakianFLute_seed
          idecay = ip8 * (1.1 - .2*gi_ZakianFLute_seed) ; decay time with up to +-10% random deviation
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          ifiltcut tablei ip9, gi_ZakianFLute_f2 ; lowpass filter cutoff frequency
          iattack = (iattack < 6/kr ? 6/kr : iattack) ; minimal attack length
          idecay = (idecay < 6/kr ? 6/kr : idecay) ; minimal decay length
          isustain = i_duration - iattack - idecay
          ;;;p3 = (isustain < 5/kr ? iattack+idecay+5/kr : i_duration) ; minimal sustain length
          isustain = (isustain < 5/kr ? 5/kr : isustain)
          iatt = iattack/6
          isus = isustain/4
          idec = idecay/6
          iphase = gi_ZakianFLute_seed ; use same phase for all wavetables
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          ; vibrato block
          ; kvibdepth linseg .1, .8*p3, 1, .2*p3, .7
          kvibdepth linseg .1, .8*ip3, 1, isustain, 1, .2*ip3, .7
          kvibdepth = kvibdepth* ivibdepth ; vibrato depth
          kvibdepthr randi .1*kvibdepth, 5, gi_ZakianFLute_seed ; up to 10% vibrato depth variation
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          kvibdepth = kvibdepth + kvibdepthr
          ivibr1 = gi_ZakianFLute_seed ; vibrato rate
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          ivibr2 = gi_ZakianFLute_seed
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          if ip6 < 0 goto vibrato1
          kvibrate linseg 2.5+ivibr1, isustain, 4.5+ivibr2 ; if p6 positive vibrato gets faster
          goto vibrato2
          vibrato1:
          ivibr3 = gi_ZakianFLute_seed
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          kvibrate linseg 3.5+ivibr1, .1, 4.5+ivibr2,isustain-.1, 2.5+ivibr3 ; if p6 negative vibrato gets slower
          vibrato2:
          kvibrater randi .1*kvibrate, 5, gi_ZakianFLute_seed ; up to 10% vibrato rate variation
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          kvibrate = kvibrate + kvibrater
          kvib oscili kvibdepth, kvibrate, gi_ZakianFlute_wtsin
          ifdev1 = -.03 * gi_ZakianFLute_seed ; frequency deviation
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          ifdev2 = .003 * gi_ZakianFLute_seed
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          ifdev3 = -.0015 * gi_ZakianFLute_seed
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          ifdev4 = .012 * gi_ZakianFLute_seed
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          kfreqr linseg ifdev1, iattack, ifdev2, isustain, ifdev3, idecay, ifdev4
          kfreq = kHz * (1 + kfreqr) + kvib
          if ifreq < 427.28 goto range1 ; (cpspch(8.08) + cpspch(8.09))/2
          if ifreq < 608.22 goto range2 ; (cpspch(9.02) + cpspch(9.03))/2
          if ifreq < 1013.7 goto range3 ; (cpspch(9.11) + cpspch(10.00))/2
          goto range4
          ; wavetable amplitude envelopes
          range1: ; for low range tones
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
          iwt1 = gi_ZakianFlute_f26 ; wavetable numbers
          iwt2 = gi_ZakianFlute_f27
          iwt3 = gi_ZakianFlute_f28
          inorm = 3949
          goto end
          range2: ; for low mid-range tones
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
          goto end
          range3: ; for high mid-range tones
          kamp1 linseg 0, iatt, 0.005, iatt, 0.000, iatt, -0.082, iatt, \
          0.36, iatt, 0.581, iatt, 0.416, isus, 1.073, isus, 0.000, isus, \
          0.356, isus, .86, idec, 0.532, idec, 0.162, idec, 0.076, idec, 0.064, \
          idec, 0.031, idec, 0
          kamp2 linseg 0, iatt, -0.005, iatt, 0.000, iatt, 0.205, iatt, \
          -0.284, iatt, -0.208, iatt, 0.326, isus, -0.401, isus, 1.540, isus, \
          0.589, isus, -0.486, idec, -0.016, idec, 0.141, idec, 0.105, idec, \
          -0.003, idec, -0.023, idec, 0
          kamp3 linseg 0, iatt, 0.722, iatt, 1.500, iatt, 3.697, iatt, \
          0.080, iatt, -2.327, iatt, -0.684, isus, -2.638, isus, 0.000, isus, \
          1.347, isus, 0.485, idec, -0.419, idec, -.700, idec, -0.278, idec, \
          0.167, idec, -0.059, idec, 0
          iwt1 = gi_ZakianFlute_f32
          iwt2 = gi_ZakianFlute_f33
          iwt3 = gi_ZakianFlute_f34
          inorm = 3775
          goto end
          range4: ; for high range tones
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
          goto end
          end:
          kampr1 randi .02*kamp1, 10, gi_ZakianFLute_seed ; up to 2% wavetable amplitude variation
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          kamp1 = kamp1 + kampr1
          kampr2 randi .02*kamp2, 10, gi_ZakianFLute_seed ; up to 2% wavetable amplitude variation
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          kamp2 = kamp2 + kampr2
          kampr3 randi .02*kamp3, 10, gi_ZakianFLute_seed ; up to 2% wavetable amplitude variation
          gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
          kamp3 = kamp3 + kampr3
          awt1 poscil kamp1, kfreq, iwt1, iphase ; wavetable lookup
          awt2 poscil kamp2, kfreq, iwt2, iphase
          awt3 poscil kamp3, kfreq, iwt3, iphase
          asig = awt1 + awt2 + awt3
          asig = asig*(iampscale/inorm)
          kcut linseg 0, iattack, ifiltcut, isustain, ifiltcut, idecay, 0 ; lowpass filter for brightness control
          afilt tone asig, kcut
          a_signal balance afilt, asig
          i_attack = .002
          i_sustain = i_duration
          i_release = 0.01
          i_declick_attack = i_attack
          i_declick_release = i_declick_attack * 2
          ; The end of the note must be extended _past_ the end of the release segment.
          xtratim 0.05
          a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
          ; That envelope is then low-pass filtered to remove most discontinuities.
          a_filtered_envelope tonex a_declicking_envelope, 40, 4
          a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain 
          prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
          a_signal *= .7
          a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
          outleta "outleft", a_out_left
          outleta "outright", a_out_right
          endin
            
        
          gk_FilteredSines_level chnexport "gk_FilteredSines_level", 3
        gi_FilteredSines_attack chnexport "gi_FilteredSines_attack", 3
        gi_FilteredSines_release chnexport "gi_FilteredSines_release", 3
        
        gk_FilteredSines_level init -0.12
        gi_FilteredSines_attack init 1
          gi_FilteredSines_release init 0.1
        
        gi_FilteredSines_bergeman ftgen 0, 0, 65537, 10, .28, 1, .74, .66, .78, .48, .05, .33, 0.12, .08, .01, .54, 0.19, .08, .05, 0.16, .01, 0.11, .3, .02, 0.2 ; Bergeman f1
        
        instr FilteredSines
        ; Author: Michael Bergeman
        ; Modified by: Michael Gogins
        xtratim gi_FilteredSines_release + 0.02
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
        ip5 = gi_FilteredSines_bergeman
        ip3 = 5.0
        ip6 = 0.9
        ip7 = 1.4
        kp8 = cpsoct(koctave - .01)
        k1 linseg 40, ip3, 800, p3, 800, 0.06, 0.0
        k2 linseg 440, ip3, 220, p3, 220, 0.06, 0.0
        k3 linseg 0.0, ip6, 800, ip7, 200.0, p3, 200, 0.06, 0.0
        k5 linseg 220, ip3, 440, p3, 440, 0.06, 0.0
        k7 linseg 0.0, ip6, 1, ip7, .3, p3, .1, 0.06, 0.0
        a5 poscil k3, kp8, ip5
        a6 poscil k3, kp8 * 0.999, ip5
        a7 poscil k3, kp8 * 1.001, ip5
        a1 = a5 + a6 + a7
        a2 butterbp a1, k1, 40
        a3 butterbp a2, k5, k2 * 0.8
        a4 balance a3, a1
        ; The piece reverb is Reverbsc. Per-note reverb2 made the dense ending
        ; too heavy for browser Csound, and the second filter bank was unused.
        a_signal = a4 * k7 * 2
        i_attack = .002
        i_sustain = p3
        i_release = 0.01
        xtratim (i_attack + i_release)
        a_declicking linsegr 0, i_attack, 1, i_sustain, 1, i_release, 0
        a_signal = a_signal * i_amplitude * a_declicking * k_gain * 1.88
        
        a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
        outleta "outleft", a_out_left
        outleta "outright", a_out_right
          prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
          endin

        
                /**
         * This is yet another attempt to adapt this beautiful sound for use in 
         * wider contexts. 
         *
         * pluck takes a control-rate frequency, so vibrato is applied at the
         * orchestra control rate. Running this opcode at sample rate made the
         * dense ending too heavy for browser Csound.
         */
        gi_Kung2_detune_cents chnexport "gk_Kung2_detune_cents", 3
        gi_Kung2_detune_cents init 8
        gk_Kung2_level chnexport "gk_Kung2_level", 3
        gk_Kung2_level init -0.19
        gk_Kung2_midi_dynamic_range chnexport "gk_Kung2_midi_dynamic_range", 3
        gk_Kung2_midi_dynamic_range init 30
        gk_Kung2_space_left_to_right chnexport "gk_Kung2_space_left_to_right", 3
        gk_Kung2_space_left_to_right init .5
        gi_Kung2_sine ftgen 0, 0, 65537, 10, 1
        opcode Kung2_, aa, 0
        i_instrument = p1
        i_time = p2
        ; Make indefinite notes last no longer than the physical decay.
        i_instrument_duration = 999999
        if p3 == -1 then
        i_duration = i_instrument_duration
        else
        i_duration = p3
        endif
        i_midi_key = p4
        i_midi_dynamic_range = i(gk_Kung2_midi_dynamic_range)
        i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
        k_space_front_to_back = p6
        if p7 ==0 then
        k_space_left_to_right = gk_Kung2_space_left_to_right
        else
        k_space_left_to_right = p7
        endif
        k_space_bottom_to_top = p8
        i_phase = p9
        i_frequency = cpsmidinn(i_midi_key)
        ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
        i_level_correction = 21 + 51 + 7
        i_normalization = ampdb(-i_level_correction) / 2
        i_amplitude = ampdb(i_midi_velocity) * i_normalization
        k_gain = ampdb(gk_Kung2_level)
        ishift = gi_Kung2_detune_cents/12000
        ipch = cpsmidinn(i_midi_key)
        ioct = octmidinn(i_midi_key)
        i_vibrato_frequency = (i_midi_key / 127) * 2
        kvib poscil3 1/120, i_vibrato_frequency, gi_Kung2_sine
        ag pluck 1, cpsoct(ioct+kvib), 1000, gi_Kung2_sine, 1
        agleft pluck 1, cpsoct(ioct+ishift), 1000, gi_Kung2_sine, 1
        agright pluck 1, cpsoct(ioct-ishift), 1000, gi_Kung2_sine, 1
        i_physical_decay = 20
        ; As with most software instruments that are modeled on an impulse exciting a 
        ; resonator, there should be two envelopes. The "physical" envelope must have a 
        ; fixed decay ending at zero.
        i_declick_minimum = .003
        i_attack = .001 / i_frequency + i_declick_minimum
        i_exponent = 3
        a_physical_envelope transeg 0,   i_attack, i_exponent,  1,   i_physical_decay, -i_exponent,  0
        a_declicking_envelope cossegr 0, .006, 1, i_instrument_duration, 1,  .06, 0
        a_envelope = a_physical_envelope * a_declicking_envelope
        a_filtered_envelope tonex a_envelope, 30, 3
        xtratim 0.08
        ag = a_declicking_envelope * ag
        agleft = a_declicking_envelope * agleft
        agright = a_declicking_envelope * agright
        adump delayr 0.3
        ad1 deltap3 0.1
        ad2 deltap3 0.2
        delayw ag
        a_out_left = agleft + ad1
        a_out_right = agright + ad2
        a_filtered_declicking tonex a_declicking_envelope, 30, 4
        a_out_left = a_out_left * k_gain * i_amplitude * a_filtered_declicking
        a_out_right = a_out_right * k_gain * i_amplitude * a_filtered_declicking 
        xout a_out_left, a_out_right
        endop
        
        instr Kung2
        a_out_left, a_out_right Kung2_
        outleta "outleft", a_out_left 
        outleta "outright", a_out_right
        prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
        endin
        
        gi_Kung4_detune_cents chnexport "gk_Kung4_detune_cents", 3
        gi_Kung4_detune_cents init 8
        gk_Kung4_level chnexport "gk_Kung4_level", 3
        gk_Kung4_level init 2.28
        gk_Kung4_midi_dynamic_range chnexport "gk_Kung4_midi_dynamic_range", 3
        gk_Kung4_midi_dynamic_range init 30
        gk_Kung4_space_left_to_right chnexport "gk_Kung4_space_left_to_right", 3
        gk_Kung4_space_left_to_right init .5
        gi_Kung4_modulation_ratio_start chnexport "gi_Kung4_modulation_ratio_start", 3
        gi_Kung4_modulation_ratio_start init 1.7
        gi_Kung4_modulation_ratio_end chnexport "gi_Kung4_modulation_ratio_end", 3
        gi_Kung4_modulation_ratio_end init .5
        
        gi_Kung4_sine ftgen 0, 0, 65537, 10, 1
        gi_Kung4_cosine ftgen 0, 0, 65537, 11, 1
        gi_Kung4_ln ftgen 0, 9, 65537, -12, 20.0  ;unscaled ln(I(x)) from 0 to 20.0
        /**
         * This is yet another attempt to adapt this beautiful sound for use in 
         * wider contexts.
         */
        instr Kung4
        i_instrument = p1
        i_time = p2
        ; Make indefinite notes last no longer than the physical decay.
        i_instrument_duration = 999999
        if p3 == -1 then
        i_duration = i_instrument_duration
        else
        i_duration = p3
        endif
        ;print i_duration
        i_midi_key = p4
        i_midi_dynamic_range = i(gk_Kung4_midi_dynamic_range)
        i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
        k_space_front_to_back = p6
        if p7 ==0 then
        k_space_left_to_right = gk_Kung4_space_left_to_right
        else
        k_space_left_to_right = p7
        endif
        k_space_bottom_to_top = p8
        i_phase = p9
        i_frequency = cpsmidinn(i_midi_key)
        ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
        i_level_correction = 130 + 8 + 6
        i_normalization = ampdb(-i_level_correction) / 2
        i_amplitude = ampdb(i_midi_velocity) * i_normalization
        k_gain = ampdb(gk_Kung4_level)
        ishift = gi_Kung4_detune_cents/12000
        ipch = cpsmidinn(i_midi_key)
        ioct = octmidinn(i_midi_key)
        kvib poscil 1/120, ipch/50, gi_Kung4_sine
        ; The instrument envelope should observe limits.
        if (i_duration > 10) then
        i_instrument_attack = 10 / 3
        elseif (i_duration < 1) then
        i_instrument_attack = 1 / 3
        else
        i_instrument_attack = i_duration / 3
        endif
        ;print i_instrument_attack
        ;i_instrument_duration -= (2 * i_instrument_attack)
        aadsr linsegr 0, i_instrument_attack, 1.0, i_duration, 1.0, 0.1, 0 ;ADSR envelope
        amodi linseg 0, i_instrument_attack, 5, i_duration, 3, i_instrument_attack, 0 ;ADSR envelope for I
        amodr linseg gi_Kung4_modulation_ratio_start, i_duration, gi_Kung4_modulation_ratio_end ;r moves from p6->p7 in p3 sec.
        a1 = amodi*(amodr-1/amodr)/2
        a1ndx = abs(a1*2/20) ;a1*2 is normalized from 0-1.
        a2 = amodi*(amodr+1/amodr)/2
        a3 tablei a1ndx, gi_Kung4_ln, 1 ;lookup tbl in f3, normal index
        ao1 poscil a1, ipch, gi_Kung4_cosine ;cosine
        a4 = exp(-0.5*a3+ao1)
        ao2 poscil a2*ipch, ipch, gi_Kung4_cosine ;cosine
        a_out_left poscil 1000*aadsr*a4, ao2+cpsoct(ioct+ishift), gi_Kung4_sine ;fnl outleft
        a_out_right poscil 1000*aadsr*a4, ao2+cpsoct(ioct-ishift), gi_Kung4_sine ;fnl outright
        i_declick_minimum = .003
        i_attack = .001 / i_frequency + i_declick_minimum
        i_exponent = 7
        a_physical_envelope = aadsr ;  transeg 0,   i_attack, i_exponent,  1,   i_duration, -i_exponent,  0
        ; The de-clicking envelope must have attack and release segments that damp 
        ; artifacts in the signal. The duration of these segments depends on 
        ; the behavior of the instrument, and may vary as a function of frequency.
        i_declick_attack = i_attack
        i_declick_release = i_declick_minimum * 2
        ; The end of the note must be extended _past_ the end of the release segment.
        xtratim 0.12
        ;print i_declick_attack
        ;print i_declick_release
        ;print i_duration
        a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
        ; The envelope of the instrument is the product of the physical envelope times 
        ; the declicking envelope. 
        a_envelope = a_physical_envelope * a_declicking_envelope
        ; That envelope is then low-pass filtered to remove most discontinuities.
        a_filtered_envelope tonex a_envelope, 40, 4
        a_out_left = a_out_left * i_amplitude * a_filtered_envelope * k_gain 
        a_out_right = a_out_right * i_amplitude * a_filtered_envelope * k_gain 
        
        outleta "outleft", a_out_left 
        outleta "outright", a_out_right
        prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
        endin
        gk_YiString_midi_dynamic_range chnexport "gk_YiString_midi_dynamic_range", 3 ;  127
        gk_YiString_level chnexport "gk_YiString_level", 3 ;  0
        gk_YiString_reverb_send chnexport "gk_YiString_reverb_send", 3 ;  .5
        gk_YiString_chorus_send chnexport "gk_YiString_chorus_send", 3 ;  .5
        gi_YiString_overlap chnexport "gi_YiString_overlap", 3 ;  .1
        
        gk_YiString_midi_dynamic_range init 20
        gk_YiString_level init -5.09
        gk_YiString_reverb_send init .5
        gk_YiString_chorus_send init .5
        gi_YiString_overlap init .1
        
        gk_YiString_space_left_to_right chnexport "gk_YiString_space_left_to_right", 3
        gk_YiString_space_left_to_right init .5
        
        instr YiString
        //////////////////////////////////////////////
        // Original by Steven Yi.
        // Adapted by Michael Gogins.
        //////////////////////////////////////////////
        i_instrument = p1
        i_time = p2
        ; Make indefinite notes last no longer than the physical decay.
        i_physical_duration = 20000
        if p3 == -1 then
        i_duration = i_physical_duration
        else
        i_duration = p3
        endif
        i_midi_key = p4
        i_midi_dynamic_range = i(gk_YiString_midi_dynamic_range)
        i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
        k_space_front_to_back = p6
        k_space_left_to_right = p7
        k_space_bottom_to_top = p8
        i_phase = p9
        i_frequency = cpsmidinn(i_midi_key)
        ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
        i_level_correction = 62.25
        i_normalization = ampdb(-i_level_correction) / 2
        i_amplitude = ampdb(i_midi_velocity) * i_normalization
        k_gain = ampdb(gk_YiString_level)
        iattack = gi_YiString_overlap
        isustain = i_duration
        idecay = gi_YiString_overlap
        xtratim 0.22
        a_physical_envelope transeg 0.0, iattack / 2.0, 1.5, i_amplitude / 2.0, iattack / 2.0, -1.5, i_amplitude, isustain, 0.0, i_amplitude, idecay / 2.0, 1.5, i_amplitude / 2.0, idecay / 2.0, -1.5, 0
        ;ampenv = madsr:a(1, 0.1, 0.95, 0.5)
        a_signal = vco2(1, i_frequency)
        a_signal = moogladder(a_signal, 6000, 0.1)
        
        ; The de-clicking envelope must have attack and release segments that damp 
        ; artifacts in the signal. The duration of these segments depends on 
        ; the behavior of the instrument, and may vary as a function of frequency.
        i_declick_attack = iattack
        i_declick_release = i_declick_attack * 2
        ; The end of the note must be extended _past_ the end of the release segment.
        xtratim 0.22
        a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
        ; The envelope of the instrument is the product of the physical envelope times 
        ; the declicking envelope. 
        a_envelope = a_physical_envelope * a_declicking_envelope
        ; That envelope is then low-pass filtered to remove most discontinuities.
        a_filtered_envelope tonex a_envelope, 40, 4
        ; Envelope already includes amplitude; send dry signal to the reverb bus
        ; (chorus outlets are unused in this piece).
        a_signal = a_signal * a_filtered_envelope * k_gain
        a_out_left, a_out_right pan2 a_signal, p7
        outleta "outleft", a_out_left
        outleta "outright", a_out_right
        ;printks "YiString         %9.4f  %9.4f\n", 0.5, a_out_left, a_out_right
        prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
        endin
        gk_Xing_level chnexport "gk_Xing_level", 3
        
        gk_Xing_level init -5.4
        
        gi_Xing_isine ftgen 0, 0, 65537, 10, 1
        
        instr Xing
        ; Author: Andrew Horner
        i_instrument = p1
        i_time = p2
        i_duration = p3
        i_midi_key = p4
        i_midi_velocity = p5
        k_space_front_to_back = p6
        k_space_left_to_right = p7
        k_space_bottom_to_top = p8
        i_phase = p9
        i_overall_amps = 75
        i_normalization = ampdb(-i_overall_amps) / 2
        i_amplitude = ampdb(i_midi_velocity) * i_normalization
        i_frequency = cpsmidinn(i_midi_key)
        k_gain = ampdb(gk_Xing_level)
        iinstrument = p1
        istarttime = p2
        ioctave = p4
        idur = p3
        kfreq = k(i_frequency)
        iamp = 1
        inorm = 32310
        aamp1 linseg 0,.001,5200,.001,800,.001,3000,.0025,1100,.002,2800,.0015,1500,.001,2100,.011,1600,.03,1400,.95,700,1,320,1,180,1,90,1,40,1,20,1,12,1,6,1,3,1,0,1,0
        adevamp1 linseg 0, .05, .3, idur - .05, 0
        adev1 poscil adevamp1, 6.7, gi_Xing_isine, .8
        amp1 = aamp1 * (1 + adev1)
        aamp2 linseg 0,.0009,22000,.0005,7300,.0009,11000,.0004,5500,.0006,15000,.0004,5500,.0008,2200,.055,7300,.02,8500,.38,5000,.5,300,.5,73,.5,5.,5,0,1,1
        adevamp2 linseg 0,.12,.5,idur-.12,0
        adev2 poscil adevamp2, 10.5, gi_Xing_isine, 0
        amp2 = aamp2 * (1 + adev2)
        aamp3 linseg 0,.001,3000,.001,1000,.0017,12000,.0013,3700,.001,12500,.0018,3000,.0012,1200,.001,1400,.0017,6000,.0023,200,.001,3000,.001,1200,.0015,8000,.001,1800,.0015,6000,.08,1200,.2,200,.2,40,.2,10,.4,0,1,0
        adevamp3 linseg 0, .02, .8, idur - .02, 0
        adev3 poscil adevamp3, 70, gi_Xing_isine ,0
        amp3 = aamp3 * (1 + adev3)
        awt1 poscil amp1, i_frequency, gi_Xing_isine
        awt2 poscil amp2, 2.7 * i_frequency, gi_Xing_isine
        awt3 poscil amp3, 4.95 * i_frequency, gi_Xing_isine
        asig = awt1 + awt2 + awt3
        arel linenr 1,0, idur, .06
        a_signal = asig * arel * (iamp / inorm)
        i_attack = .002
        i_sustain = p3
        i_release = 0.01
        xtratim i_attack + i_release
        a_declicking linsegr 0, i_attack, 1, i_sustain, 1, i_release, 0
        a_signal = a_signal * i_amplitude * a_declicking * k_gain
        
        a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
        outleta "outleft", a_out_left
        outleta "outright", a_out_right
        prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
        endin

        ; Native reverbsc (Sean Costello FDN; replaces freeverb / VST3 Mverb2020).
        gk_Reverbsc_level chnexport "gk_Reverbsc_level", 3 ; 0
        gk_Reverbsc_feedback chnexport "gk_Reverbsc_feedback", 3 ; 0.95
        gk_Reverbsc_cutoff chnexport "gk_Reverbsc_cutoff", 3 ; 6451
        gk_Reverbsc_pitch_mod chnexport "gk_Reverbsc_pitch_mod", 3 ; 0.07
        gk_Reverbsc_level init 0
        gk_Reverbsc_feedback init 0.95
        gk_Reverbsc_cutoff init 6451
        gk_Reverbsc_pitch_mod init 0.07

        instr Reverbsc
        k_gain = ampdb(gk_Reverbsc_level)
        a_in_left inleta "inleft"
        a_in_right inleta "inright"
        a_rev_left, a_rev_right reverbsc a_in_left, a_in_right, gk_Reverbsc_feedback, gk_Reverbsc_cutoff, sr, i(gk_Reverbsc_pitch_mod)
        ; Wet/dry blend ~ similar to former Mverb Mix 0.17.
        a_out_left = (a_in_left * 0.83 + a_rev_left * 0.17) * k_gain
        a_out_right = (a_in_right * 0.83 + a_rev_right * 0.17) * k_gain
        outleta "outleft", a_out_left
        outleta "outright", a_out_right
        prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
        endin

          gk_MasterOutput_level chnexport "gk_MasterOutput_level", 3 ; 0
          gS_MasterOutput_filename chnexport "gS_MasterOutput_filename", 3 ; ""
          
          gk_MasterOutput_level init 0
          gS_MasterOutput_filename init ""
        
          chn_k "gk_MasterOutput_output_level_left", 3
          chn_k "gk_MasterOutput_output_level_right", 3
        
          instr MasterOutput
          aleft inleta "inleft"
          aright inleta "inright"
          ; The instruments were calibrated for 0dbfs = 3; with 0dbfs = 1 the
          ; fixed factor 1/3 keeps the overall level the same.
          k_gain = ampdb(gk_MasterOutput_level) / 3
          printks2 "Master gain: %f\n", k_gain
          aleft butterlp aleft, 18000
          aright butterlp aright, 18000
          a_scaled_left = aleft * k_gain
          a_scaled_right = aright * k_gain
          ; Loudness ceiling: the maximum level of the whole piece is -6 dBFS.
          ; A short look-ahead peak limiter rides the gain down only when the
          ; mix would exceed the ceiling; everything below it is left untouched.
          i_ceiling = ampdb(-6)
          i_lookahead = 0.005
          a_abs_left = abs(a_scaled_left)
          a_abs_right = abs(a_scaled_right)
          a_magnitude max a_abs_left, a_abs_right
          a_envelope follow2 a_magnitude, 0.0005, 0.3
          a_floor = i_ceiling
          a_envelope_floored max a_envelope, a_floor
          a_limit_gain = i_ceiling / a_envelope_floored
          a_delayed_left delay a_scaled_left, i_lookahead
          a_delayed_right delay a_scaled_right, i_lookahead
          a_limited_left = a_delayed_left * a_limit_gain
          a_limited_right = a_delayed_right * a_limit_gain
          ; Safety: soft-clip anything that slips past the limiter attack.
          a_out_left clip a_limited_left, 0, i_ceiling, 0.8
          a_out_right clip a_limited_right, 0, i_ceiling, 0.8
          outs a_out_left, a_out_right
        ; k_times times 
        ; printks "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", 1, nstrstr(p1), p1, k_times, p3, p4, p5, p7, active(p1), k(a_left), k(a_right)
        if gi_cloud5_performance_mode == 2 || gi_cloud5_performance_mode == 4 then
        fout gS_cloud5_soundfile_name, 19, a_out_left, a_out_right
        endif
          prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
          gk_MasterOutput_output_level_left = dbfsamp(rms(a_out_left))
          gk_MasterOutput_output_level_right = dbfsamp(rms(a_out_right))
          chnset gk_MasterOutput_output_level_left, "gk_MasterOutput_output_level_left"
          chnset gk_MasterOutput_output_level_right, "gk_MasterOutput_output_level_right"
          ;;; printks "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", 1, nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1), gk_MasterOutput_output_level_left, gk_MasterOutput_output_level_right
          endin
          
          </CsInstruments>
          <CsScore>
i 16 0 3.835272 47 80 0 0.4636364 0 0 0 1 
i 18 0.2561366 2.472324 91 80 0 0.6090909 0 0 0 1 
i 2 0.3201708 2.472324 91 80 0 0.6818182 0 0 0 1 
i 4 0.3842049 3.137949 71 80 0 0.8272727 0 0 0 1 
i 15 0.4482391 2.440627 91 80 0 0.3909091 0 0 0 1 
i 16 0.4482391 3.04286 72 80 0 0.4636364 0 0 0 1 
i 10 0.5763074 3.391521 60 80 0 0.1 0 0 0 1 
i 17 0.6403415 2.440627 91 80 0 0.5363636 0 0 0 1 
i 17 0.7043757 2.313841 95 80 0 0.5363636 0 0 0 1 
i 13 0.7684098 3.267941 76 80 0 0.2454545 0 0 0 1 
i 4 0.9605123 2.377234 95 80 0 0.8272727 0 0 0 1 
i 10 0.9605123 4.247325 35 80 0 0.1 0 0 0 1 
i 10 0.9605123 3.074557 71 80 0 0.1 0 0 0 1 
i 11 1.088581 2.884378 76 80 0 0.1727273 0 0 0 1 
i 14 1.088581 3.48661 59 80 0 0.3181818 0 0 0 1 
i 5 1.088581 2.884378 76 80 0 0.9 0 0 0 1 
i 16 1.53682 2.59911 88 80 0 0.4636364 0 0 0 1 
i 13 1.600854 2.920563 91 80 0 0.2454545 0 0 0 1 
i 14 1.792956 5.088747 64 80 0 0.3181818 0 0 0 1 
i 2 2.049093 2.884378 76 80 0 0.6818182 0 0 0 1 
i 14 2.113127 4.12054 40 80 0 0.3181818 0 0 0 1 
i 10 2.817503 4.601116 40 80 0 0.1 0 0 0 1 
i 14 3.329776 4.215629 35 80 0 0.3181818 0 0 0 1 
i 10 3.39381 3.359825 64 80 0 0.1 0 0 0 1 
i 14 3.842049 2.345538 95 80 0 0.3181818 0 0 0 1 
i 3 3.906083 3.803575 48 80 0 0.7545455 0 0 0 1 
i 14 3.906083 4.469201 28 80 0 0.3181818 0 0 0 1 
i 18 3.906083 4.02545 40 80 0 0.6090909 0 0 0 1 
i 15 3.970117 4.374111 31 80 0 0.3909091 0 0 0 1 
i 16 4.098186 3.993754 43 80 0 0.4636364 0 0 0 1 
i 17 4.098186 4.469201 28 80 0 0.5363636 0 0 0 1 
i 11 4.290288 3.866968 47 80 0 0.1727273 0 0 0 1 
i 2 4.354322 2.820985 79 80 0 0.6818182 0 0 0 1 
i 14 4.418356 3.645093 52 80 0 0.3181818 0 0 0 1 
i 2 4.482391 3.866968 47 80 0 0.6818182 0 0 0 1 
i 11 4.610459 4.088843 40 80 0 0.1727273 0 0 0 1 
i 16 4.738527 2.852681 79 80 0 0.4636364 0 0 0 1 
i 10 5.058698 2.725895 83 80 0 0.1 0 0 0 1 
i 2 5.058698 4.91744 28 80 0 0.6818182 0 0 0 1 
i 11 6.147279 3.5817 55 80 0 0.1727273 0 0 0 1 
i 15 6.403415 2.377234 95 80 0 0.3909091 0 0 0 1 
i 13 6.659552 3.866968 47 80 0 0.2454545 0 0 0 1 
i 17 6.851654 3.898664 47 80 0 0.5363636 0 0 0 1 
i 14 8.004269 2.694199 83 80 0 0.3181818 0 0 0 1 
i 2 8.004269 3.04286 72 80 0 0.6818182 0 0 0 1 
i 16 10.18143 2.472324 91 80 0 0.4636364 0 0 0 1 
i 15 10.82177 3.233039 65 80 0 0.3909091 0 0 0 1 
i 14 10.88581 4.532594 24 80 0 0.3181818 0 0 0 1 
i 14 11.27001 3.803575 48 80 0 0.3181818 0 0 0 1 
i 4 11.39808 7.547329 41 80 0 0.8272727 0 0 0 1 
i 14 11.46211 2.630806 84 80 0 0.3181818 0 0 0 1 
i 15 11.46211 4.347545 45 80 0 0.3909091 0 0 0 1 
i 13 11.46211 4.405808 29 80 0 0.2454545 0 0 0 1 
i 15 11.52615 2.472324 89 80 0 0.3909091 0 0 0 1 
i 2 11.65422 4.405808 29 80 0 0.6818182 0 0 0 1 
i 11 11.78228 2.472324 89 80 0 0.1727273 0 0 0 1 
i 16 11.84632 3.993754 41 80 0 0.4636364 0 0 0 1 
i 3 12.55069 4.500897 26 80 0 0.7545455 0 0 0 1 
i 14 13.57524 4.12054 38 80 0 0.3181818 0 0 0 1 
i 18 13.76734 2.916074 77 80 0 0.6090909 0 0 0 1 
i 18 13.83138 4.500897 26 80 0 0.6090909 0 0 0 1 
i 15 13.89541 2.884378 77 80 0 0.3909091 0 0 0 1 
i 18 13.89541 3.993754 41 80 0 0.6090909 0 0 0 1 
i 5 14.21558 2.377234 93 80 0 0.9 0 0 0 1 
i 2 14.27962 2.535717 89 80 0 0.6818182 0 0 0 1 
i 4 14.27962 4.088843 38 80 0 0.8272727 0 0 0 1 
i 11 14.79189 2.694199 81 80 0 0.1727273 0 0 0 1 
i 4 14.85592 3.740182 50 80 0 0.8272727 0 0 0 1 
i 5 14.91996 3.137949 69 80 0 0.9 0 0 0 1 
i 14 14.91996 3.48661 57 80 0 0.3181818 0 0 0 1 
i 14 15.11206 2.345538 93 80 0 0.3181818 0 0 0 1 
i 14 15.3682 4.02545 41 80 0 0.3181818 0 0 0 1 
i 17 15.43223 2.345538 93 80 0 0.5363636 0 0 0 1 
i 4 15.49626 3.962057 45 80 0 0.8272727 0 0 0 1 
i 11 15.88047 3.803575 48 80 0 0.1727273 0 0 0 1 
i 11 15.9445 3.011164 72 80 0 0.1727273 0 0 0 1 
i 4 17.16115 4.247325 33 80 0 0.8272727 0 0 0 1 
i 2 17.35326 2.50402 89 80 0 0.6818182 0 0 0 1 
i 14 17.54536 2.345538 93 80 0 0.3181818 0 0 0 1 
i 5 17.54536 4.374111 29 80 0 0.9 0 0 0 1 
i 4 18.12166 2.852681 77 80 0 0.8272727 0 0 0 1 
i 3 19.08218 4.374111 29 80 0 0.7545455 0 0 0 1 
i 13 19.40235 2.313841 93 80 0 0.2454545 0 0 0 1 
i 16 19.91462 3.803575 48 80 0 0.4636364 0 0 0 1 
i 14 20.04269 2.535717 89 80 0 0.3181818 0 0 0 1 
i 11 20.17076 2.472324 89 80 0 0.1727273 0 0 0 1 
i 13 20.23479 3.866968 45 80 0 0.2454545 0 0 0 1 
i 15 20.49093 3.898664 45 80 0 0.3909091 0 0 0 1 
i 18 21.83565 2.852681 79 80 0 0.6090909 0 0 0 1 
i 10 22.21985 3.866968 47 80 0 0.1 0 0 0 1 
i 14 22.79616 3.074557 71 80 0 0.3181818 0 0 0 1 
i 3 23.6286 2.282145 98 80 0 0.7545455 0 0 0 1 
i 18 23.94877 2.535717 88 80 0 0.6090909 0 0 0 1 
i 5 25.48559 2.884378 76 80 0 0.9 0 0 0 1 
i 4 25.8698 2.789288 79 80 0 0.8272727 0 0 0 1 
i 5 25.99787 2.567413 86 80 0 0.9 0 0 0 1 
i 18 26.0619 4.374111 29 80 0 0.6090909 0 0 0 1 
i 13 26.4461 2.345538 93 80 0 0.2454545 0 0 0 1 
i 4 27.47065 2.50402 89 80 0 0.8272727 0 0 0 1 
i 18 27.53469 3.233039 65 80 0 0.6090909 0 0 0 1 
i 14 27.91889 2.567413 86 80 0 0.3181818 0 0 0 1 
i 3 28.75133 2.535717 89 80 0 0.7545455 0 0 0 1 
i 14 28.8794 3.962057 45 80 0 0.3181818 0 0 0 1 
i 2 29.45571 3.359825 62 80 0 0.6818182 0 0 0 1 
i 5 29.71185 3.613396 53 80 0 0.9 0 0 0 1 
i 18 29.71185 3.740182 50 80 0 0.6090909 0 0 0 1 
i 10 29.90395 2.50402 89 80 0 0.1 0 0 0 1 
i 16 29.90395 2.282145 98 80 0 0.4636364 0 0 0 1 
i 13 30.9285 4.56429 26 80 0 0.2454545 0 0 0 1 
i 4 31.1206 4.152236 36 80 0 0.8272727 0 0 0 1 
i 18 31.18463 2.50402 89 80 0 0.6090909 0 0 0 1 
i 16 31.18463 3.962057 45 80 0 0.4636364 0 0 0 1 
i 14 31.5048 4.12054 40 80 0 0.3181818 0 0 0 1 
i 11 31.56884 3.803575 48 80 0 0.1727273 0 0 0 1 
i 16 31.76094 4.152236 36 80 0 0.4636364 0 0 0 1 
i 13 32.08111 2.954183 93 80 0 0.2454545 0 0 0 1 
i 11 32.20918 2.919922 88 80 0 0.1727273 0 0 0 1 
i 16 32.20918 2.313841 93 80 0 0.4636364 0 0 0 1 
i 4 32.40128 3.835272 45 80 0 0.8272727 0 0 0 1 
i 4 32.59338 4.247325 33 80 0 0.8272727 0 0 0 1 
i 15 32.65742 4.374111 29 80 0 0.3909091 0 0 0 1 
i 13 32.65742 3.740182 52 80 0 0.2454545 0 0 0 1 
i 5 32.72145 2.282145 96 80 0 0.9 0 0 0 1 
i 18 32.72145 2.282145 96 80 0 0.6090909 0 0 0 1 
i 3 32.72145 2.345538 93 80 0 0.7545455 0 0 0 1 
i 11 32.72145 3.296432 64 80 0 0.1727273 0 0 0 1 
i 3 32.72145 3.803575 48 80 0 0.7545455 0 0 0 1 
i 18 32.72145 2.852681 77 80 0 0.6090909 0 0 0 1 
i 2 32.72145 3.771879 48 80 0 0.6818182 0 0 0 1 
i 13 32.78549 3.930361 45 80 0 0.2454545 0 0 0 1 
i 4 33.36179 4.057147 40 80 0 0.8272727 0 0 0 1 
i 2 33.36179 3.993754 41 80 0 0.6818182 0 0 0 1 
i 11 33.48986 2.852681 77 80 0 0.1727273 0 0 0 1 
i 15 34.1302 4.56429 24 80 0 0.3909091 0 0 0 1 
i 3 34.45037 4.500897 28 80 0 0.7545455 0 0 0 1 
i 18 34.51441 4.02545 41 80 0 0.6090909 0 0 0 1 
i 4 34.57844 3.752366 88 80 0 0.8272727 0 0 0 1 
i 11 34.64248 2.979467 76 80 0 0.1727273 0 0 0 1 
i 5 34.64248 4.152236 36 80 0 0.9 0 0 0 1 
i 14 34.96265 3.137949 69 80 0 0.3181818 0 0 0 1 
i 17 35.02668 2.725895 81 80 0 0.5363636 0 0 0 1 
i 14 35.02668 3.011164 72 80 0 0.3181818 0 0 0 1 
i 3 35.73106 3.740182 52 80 0 0.7545455 0 0 0 1 
i 4 36.05123 2.377234 93 80 0 0.8272727 0 0 0 1 
i 16 36.05123 4.12054 40 80 0 0.4636364 0 0 0 1 
i 10 36.1793 3.359825 64 80 0 0.1 0 0 0 1 
i 18 36.1793 2.789288 81 80 0 0.6090909 0 0 0 1 
i 3 36.1793 3.233039 65 80 0 0.7545455 0 0 0 1 
i 15 36.1793 4.469201 28 80 0 0.3909091 0 0 0 1 
i 2 36.5635 4.215629 35 80 0 0.6818182 0 0 0 1 
i 4 36.94771 2.820985 79 80 0 0.8272727 0 0 0 1 
i 13 37.84418 3.137949 71 80 0 0.2454545 0 0 0 1 
i 5 37.97225 3.296432 64 80 0 0.9 0 0 0 1 
i 10 38.93276 2.345538 95 80 0 0.1 0 0 0 1 
i 2 39.63714 4.56429 24 80 0 0.6818182 0 0 0 1 
i 17 40.14941 3.993754 43 80 0 0.5363636 0 0 0 1 
i 15 40.21345 4.56429 24 80 0 0.3909091 0 0 0 1 
i 18 40.21345 4.057147 40 80 0 0.6090909 0 0 0 1 
i 11 40.21345 4.02545 40 80 0 0.1727273 0 0 0 1 
i 4 40.27748 3.613396 55 80 0 0.8272727 0 0 0 1 
i 2 40.98186 3.296432 64 80 0 0.6818182 0 0 0 1 
i 17 41.23799 4.374111 31 80 0 0.5363636 0 0 0 1 
i 15 41.4301 2.789288 79 80 0 0.3909091 0 0 0 1 
i 15 41.4301 2.377234 95 80 0 0.3909091 0 0 0 1 
i 14 41.4301 4.215629 35 80 0 0.3181818 0 0 0 1 
i 4 41.4301 4.469201 28 80 0 0.8272727 0 0 0 1 
i 18 41.4301 3.708486 52 80 0 0.6090909 0 0 0 1 
i 14 41.55816 3.264735 65 80 0 0.3181818 0 0 0 1 
i 4 41.8143 4.279022 33 80 0 0.8272727 0 0 0 1 
i 10 41.87834 2.50402 89 80 0 0.1 0 0 0 1 
i 17 41.94237 3.993754 41 80 0 0.5363636 0 0 0 1 
i 15 41.94237 4.342415 33 80 0 0.3909091 0 0 0 1 
i 17 42.51868 4.405808 29 80 0 0.5363636 0 0 0 1 
i 4 42.58271 2.947771 74 80 0 0.8272727 0 0 0 1 
i 18 42.64674 2.535717 89 80 0 0.6090909 0 0 0 1 
i 13 42.96692 2.535717 89 80 0 0.2454545 0 0 0 1 
i 3 42.96692 4.56429 24 80 0 0.7545455 0 0 0 1 
i 3 43.15902 3.233039 65 80 0 0.7545455 0 0 0 1 
i 3 43.79936 4.342415 33 80 0 0.7545455 0 0 0 1 
i 2 44.31163 4.247325 33 80 0 0.6818182 0 0 0 1 
i 13 44.37567 3.708486 50 80 0 0.2454545 0 0 0 1 
i 4 44.88794 2.282145 96 80 0 0.8272727 0 0 0 1 
i 3 45.08004 4.510516 57 80 0 0.7545455 0 0 0 1 
i 17 45.27215 3.866968 45 80 0 0.5363636 0 0 0 1 
i 2 45.40021 2.567413 86 80 0 0.6818182 0 0 0 1 
i 3 45.40021 3.391521 60 80 0 0.7545455 0 0 0 1 
i 18 45.46425 2.282145 96 80 0 0.6090909 0 0 0 1 
i 14 45.78442 4.469201 26 80 0 0.3181818 0 0 0 1 
i 14 46.10459 2.630806 84 80 0 0.3181818 0 0 0 1 
i 2 46.16862 3.328128 62 80 0 0.6818182 0 0 0 1 
i 5 46.42476 3.328128 62 80 0 0.9 0 0 0 1 
i 11 46.55283 4.057147 41 80 0 0.1727273 0 0 0 1 
i 16 50.07471 2.884378 77 80 0 0.4636364 0 0 0 1 
i 17 50.13874 2.947771 74 80 0 0.5363636 0 0 0 1 
i 18 50.45891 3.803575 48 80 0 0.6090909 0 0 0 1 
i 14 50.58698 2.440627 93 80 0 0.3181818 0 0 0 1 
i 14 50.77908 4.02545 41 80 0 0.3181818 0 0 0 1 
i 3 51.16329 4.500897 26 80 0 0.7545455 0 0 0 1 
i 11 51.29136 3.074557 69 80 0 0.1727273 0 0 0 1 
i 16 51.35539 4.374111 29 80 0 0.4636364 0 0 0 1 
i 18 52.82818 2.377234 93 80 0 0.6090909 0 0 0 1 
i 2 56.28602 8.088092 29 80 0 0.6818182 0 0 0 1 
i 18 56.67022 2.313841 93 80 0 0.6090909 0 0 0 1 
i 16 56.79829 2.377234 93 80 0 0.4636364 0 0 0 1 
i 16 57.11846 4.02545 41 80 0 0.4636364 0 0 0 1 
i 4 57.43863 3.233039 65 80 0 0.8272727 0 0 0 1 
i 11 57.69477 3.993754 41 80 0 0.1727273 0 0 0 1 
i 11 58.07898 2.884378 77 80 0 0.1727273 0 0 0 1 
i 2 58.14301 3.803575 50 80 0 0.6818182 0 0 0 1 
i 17 59.10352 3.835272 46 80 0 0.5363636 0 0 0 1 
i 18 59.29562 4.56429 26 80 0 0.6090909 0 0 0 1 
i 13 60.96051 4.405808 29 80 0 0.2454545 0 0 0 1 
i 10 61.60085 2.313841 94 80 0 0.1 0 0 0 1 
i 15 61.98506 4.121822 41 80 0 0.3909091 0 0 0 1 
i 18 62.68943 2.345538 93 80 0 0.6090909 0 0 0 1 
i 11 63.13767 2.472324 89 80 0 0.1727273 0 0 0 1 
i 18 65.37887 4.56429 24 80 0 0.6090909 0 0 0 1 
i 5 65.63501 2.979467 74 80 0 0.9 0 0 0 1 
i 15 65.76307 2.852681 77 80 0 0.3909091 0 0 0 1 
i 2 65.82711 4.02545 41 80 0 0.6818182 0 0 0 1 
i 17 66.01921 2.313841 93 80 0 0.5363636 0 0 0 1 
i 4 66.14728 3.993754 41 80 0 0.8272727 0 0 0 1 
i 17 66.53148 4.310718 33 80 0 0.5363636 0 0 0 1 
i 5 66.72359 2.472324 89 80 0 0.9 0 0 0 1 
i 14 66.85165 4.342415 33 80 0 0.3181818 0 0 0 1 
i 15 67.29989 2.789288 81 80 0 0.3909091 0 0 0 1 
i 5 72.23052 2.313841 93 80 0 0.9 0 0 0 1 
i 14 72.35859 2.377234 93 80 0 0.3181818 0 0 0 1 
i 18 73.89541 3.993754 43 80 0 0.6090909 0 0 0 1 
i 11 74.66382 4.342415 31 80 0 0.1727273 0 0 0 1 
i 18 75.43223 2.852681 79 80 0 0.6090909 0 0 0 1 
i 17 75.43223 4.374111 31 80 0 0.5363636 0 0 0 1 
i 14 79.85059 3.137949 69 80 0 0.3181818 0 0 0 1 
i 2 79.85059 3.962057 45 80 0 0.6818182 0 0 0 1 
i 11 79.97866 3.803575 48 80 0 0.1727273 0 0 0 1 
i 4 80.87513 2.535717 89 80 0 0.8272727 0 0 0 1 
i 10 81.1953 4.500897 26 80 0 0.1 0 0 0 1 
i 11 81.57951 4.374111 29 80 0 0.1727273 0 0 0 1 
i 14 82.15582 4.56429 24 80 0 0.3181818 0 0 0 1 
i 15 82.34792 2.852681 77 80 0 0.3909091 0 0 0 1 
i 10 82.79616 2.472324 89 80 0 0.1 0 0 0 1 
i 4 82.86019 3.962057 45 80 0 0.8272727 0 0 0 1 
i 5 83.11633 2.472324 89 80 0 0.9 0 0 0 1 
i 4 84.20491 2.282145 96 80 0 0.8272727 0 0 0 1 
i 18 84.20491 2.535717 89 80 0 0.6090909 0 0 0 1 
i 4 84.58911 2.472324 89 80 0 0.8272727 0 0 0 1 
i 18 85.93383 2.282145 96 80 0 0.6090909 0 0 0 1 
i 18 86.51014 4.532594 24 80 0 0.6090909 0 0 0 1 
i 17 87.72679 4.469201 26 80 0 0.5363636 0 0 0 1 
i 13 88.11099 2.852681 77 80 0 0.2454545 0 0 0 1 
i 5 88.11099 2.884378 77 80 0 0.9 0 0 0 1 
i 2 88.23906 3.866968 45 80 0 0.6818182 0 0 0 1 
i 18 88.30309 4.500897 27 80 0 0.6090909 0 0 0 1 
i 18 88.4952 4.374111 29 80 0 0.6090909 0 0 0 1 
i 14 88.62327 4.70903 75 80 0 0.3181818 0 0 0 1 
i 11 89.00747 2.884378 77 80 0 0.1727273 0 0 0 1 
i 5 89.83991 2.345538 93 80 0 0.9 0 0 0 1 
i 18 89.96798 4.342415 33 80 0 0.6090909 0 0 0 1 
i 16 90.03202 3.993754 41 80 0 0.4636364 0 0 0 1 
i 10 91.69691 2.408931 93 80 0 0.1 0 0 0 1 
i 15 91.88901 2.313841 93 80 0 0.3909091 0 0 0 1 
i 14 91.88901 3.613396 53 80 0 0.3181818 0 0 0 1 
i 5 91.95304 3.613396 53 80 0 0.9 0 0 0 1 
i 5 92.14514 4.500897 27 80 0 0.9 0 0 0 1 
i 2 92.72145 4.532594 24 80 0 0.6818182 0 0 0 1 
i 11 92.72145 2.979467 75 80 0 0.1727273 0 0 0 1 
i 15 92.72145 4.500897 27 80 0 0.3909091 0 0 0 1 
i 10 92.84952 4.342415 33 80 0 0.1 0 0 0 1 
i 15 93.10566 4.310718 33 80 0 0.3909091 0 0 0 1 
i 10 93.29776 3.613396 53 80 0 0.1 0 0 0 1 
i 14 93.29776 4.057147 39 80 0 0.3181818 0 0 0 1 
i 3 93.42583 2.567413 88 80 0 0.7545455 0 0 0 1 
i 5 93.68196 3.106253 71 80 0 0.9 0 0 0 1 
i 17 93.87407 3.866968 47 80 0 0.5363636 0 0 0 1 
i 11 94.25827 2.852681 79 80 0 0.1727273 0 0 0 1 
i 13 94.51441 7.703887 31 80 0 0.2454545 0 0 0 1 
i 18 94.57844 2.345538 95 80 0 0.6090909 0 0 0 1 
i 4 94.57844 3.5817 55 80 0 0.8272727 0 0 0 1 
i 2 94.64248 2.440627 91 80 0 0.6818182 0 0 0 1 
i 16 94.70651 2.345538 95 80 0 0.4636364 0 0 0 1 
i 11 94.77054 3.296432 64 80 0 0.1727273 0 0 0 1 
i 13 94.83458 3.645093 52 80 0 0.2454545 0 0 0 1 
i 14 95.09072 6.487238 31 80 0 0.3181818 0 0 0 1 
i 15 95.34685 2.50402 88 80 0 0.3909091 0 0 0 1 
i 10 95.53895 3.803575 48 80 0 0.1 0 0 0 1 
i 3 95.79509 2.820985 79 80 0 0.7545455 0 0 0 1 
i 14 96.11526 2.948412 76 80 0 0.3181818 0 0 0 1 
i 2 96.5635 3.835272 47 80 0 0.6818182 0 0 0 1 
i 5 96.62753 2.979467 76 80 0 0.9 0 0 0 1 
i 2 97.07577 4.057147 40 80 0 0.6818182 0 0 0 1 
i 5 97.13981 4.088843 40 80 0 0.9 0 0 0 1 
i 14 97.20384 3.328128 64 80 0 0.3181818 0 0 0 1 
i 2 97.26788 3.264735 64 80 0 0.6818182 0 0 0 1 
i 10 97.26788 3.011164 72 80 0 0.1 0 0 0 1 
i 16 97.33191 6.293212 24 80 0 0.4636364 0 0 0 1 
i 17 97.65208 4.152236 36 80 0 0.5363636 0 0 0 1 
i 3 98.03629 2.50402 88 80 0 0.7545455 0 0 0 1 
i 18 98.42049 2.852681 79 80 0 0.6090909 0 0 0 1 
i 14 98.42049 4.057147 40 80 0 0.3181818 0 0 0 1 
i 14 98.42049 3.5817 55 80 0 0.3181818 0 0 0 1 
i 18 98.42049 2.472324 91 80 0 0.6090909 0 0 0 1 
i 5 98.42049 3.201342 67 80 0 0.9 0 0 0 1 
i 15 98.48453 4.500897 28 80 0 0.3909091 0 0 0 1 
i 11 98.9968 2.789288 79 80 0 0.1727273 0 0 0 1 
i 4 98.9968 2.789288 79 80 0 0.8272727 0 0 0 1 
i 2 99.76521 2.852681 79 80 0 0.6818182 0 0 0 1 
i 2 99.89328 3.740182 52 80 0 0.6818182 0 0 0 1 
i 3 100.0213 5.700598 72 80 0 0.7545455 0 0 0 1 
i 16 100.2134 3.993754 43 80 0 0.4636364 0 0 0 1 
i 3 100.3415 2.377234 95 80 0 0.7545455 0 0 0 1 
i 5 100.5977 2.535717 88 80 0 0.9 0 0 0 1 
i 10 101.4941 4.374111 31 80 0 0.1 0 0 0 1 
i 18 101.5582 6.044129 47 80 0 0.6090909 0 0 0 1 
i 11 102.3906 4.437504 28 80 0 0.1727273 0 0 0 1 
i 2 102.4546 2.282145 96 80 0 0.6818182 0 0 0 1 
i 15 102.7108 3.866968 47 80 0 0.3909091 0 0 0 1 
i 11 103.4152 4.02545 40 80 0 0.1727273 0 0 0 1 
i 13 103.6073 2.535717 88 80 0 0.2454545 0 0 0 1 
i 18 103.6713 4.56429 24 80 0 0.6090909 0 0 0 1 
i 2 103.7353 3.613396 55 80 0 0.6818182 0 0 0 1 
i 14 103.9915 5.212326 48 80 0 0.3181818 0 0 0 1 
i 10 104.0555 4.500897 28 80 0 0.1 0 0 0 1 
i 15 104.1836 4.215629 35 80 0 0.3909091 0 0 0 1 
i 4 104.2476 4.342415 31 80 0 0.8272727 0 0 0 1 
i 18 104.8239 4.137853 91 80 0 0.6090909 0 0 0 1 
i 15 104.8239 2.408931 91 80 0 0.3909091 0 0 0 1 
i 16 104.952 2.408931 91 80 0 0.4636364 0 0 0 1 
i 3 104.952 3.771879 48 80 0 0.7545455 0 0 0 1 
i 11 104.952 3.233039 67 80 0 0.1727273 0 0 0 1 
i 11 105.08 3.962057 43 80 0 0.1727273 0 0 0 1 
i 11 105.2721 4.247325 35 80 0 0.1727273 0 0 0 1 
i 11 105.2721 3.771879 48 80 0 0.1727273 0 0 0 1 
i 16 105.4002 4.310718 31 80 0 0.4636364 0 0 0 1 
i 14 105.5283 3.264735 64 80 0 0.3181818 0 0 0 1 
i 10 106.2967 3.48661 59 80 0 0.1 0 0 0 1 
i 16 106.873 3.011164 72 80 0 0.4636364 0 0 0 1 
i 2 107.1291 3.771879 48 80 0 0.6818182 0 0 0 1 
i 11 107.1932 3.074557 71 80 0 0.1727273 0 0 0 1 
i 18 107.1932 2.947771 76 80 0 0.6090909 0 0 0 1 
i 17 107.1932 3.866968 47 80 0 0.5363636 0 0 0 1 
i 14 107.3212 3.201342 67 80 0 0.3181818 0 0 0 1 
i 3 107.4493 2.979467 76 80 0 0.7545455 0 0 0 1 
i 2 107.4493 3.708486 52 80 0 0.6818182 0 0 0 1 
i 4 107.5774 3.676789 52 80 0 0.8272727 0 0 0 1 
i 14 107.6414 3.5817 55 80 0 0.3181818 0 0 0 1 
i 4 107.6414 3.233039 67 80 0 0.8272727 0 0 0 1 
i 13 107.6414 3.941262 79 80 0 0.2454545 0 0 0 1 
i 5 108.4739 3.074557 71 80 0 0.9 0 0 0 1 
i 17 108.794 4.437504 28 80 0 0.5363636 0 0 0 1 
i 14 110.1387 4.469201 27 80 0 0.3181818 0 0 0 1 
i 11 110.3949 2.472324 90 80 0 0.1727273 0 0 0 1 
i 14 110.5229 3.106253 69 80 0 0.3181818 0 0 0 1 
i 11 110.9712 2.757592 81 80 0 0.1727273 0 0 0 1 
i 15 111.0352 3.264735 66 80 0 0.3909091 0 0 0 1 
i 11 111.0352 4.12054 39 80 0 0.1727273 0 0 0 1 
i 18 112.1878 4.500897 27 80 0 0.6090909 0 0 0 1 
i 16 113.5966 4.247325 33 80 0 0.4636364 0 0 0 1 
i 10 114.7492 3.391521 60 80 0 0.1 0 0 0 1 
i 2 115.0053 2.789288 81 80 0 0.6818182 0 0 0 1 
i 11 115.5176 3.993754 42 80 0 0.1727273 0 0 0 1 
i 18 118.079 3.5817 54 80 0 0.6090909 0 0 0 1 
i 3 119.2316 4.532594 24 80 0 0.7545455 0 0 0 1 
i 14 119.2316 4.310718 33 80 0 0.3181818 0 0 0 1 
i 2 119.3597 3.233039 66 80 0 0.6818182 0 0 0 1 
i 3 119.7439 3.04286 75 80 0 0.7545455 0 0 0 1 
i 5 119.7439 3.613396 54 80 0 0.9 0 0 0 1 
i 18 120.4482 2.313841 95 80 0 0.6090909 0 0 0 1 
i 15 120.5123 4.374111 30 80 0 0.3909091 0 0 0 1 
i 13 120.8324 3.613396 54 80 0 0.2454545 0 0 0 1 
i 17 121.1526 4.710313 79 80 0 0.5363636 0 0 0 1 
i 15 121.2807 2.757592 83 80 0 0.3909091 0 0 0 1 
i 11 121.3447 3.771879 51 80 0 0.1727273 0 0 0 1 
i 4 122.8815 4.374111 30 80 0 0.8272727 0 0 0 1 
i 14 123.778 3.201342 67 80 0 0.3181818 0 0 0 1 
i 14 123.842 3.771879 51 80 0 0.3181818 0 0 0 1 
i 10 124.2263 3.962057 43 80 0 0.1 0 0 0 1 
i 11 124.2263 3.866968 47 80 0 0.1727273 0 0 0 1 
i 3 124.2903 4.310718 31 80 0 0.7545455 0 0 0 1 
i 2 124.5464 4.500897 28 80 0 0.6818182 0 0 0 1 
i 17 124.8026 2.345538 93 80 0 0.5363636 0 0 0 1 
i 18 124.9306 2.694199 81 80 0 0.6090909 0 0 0 1 
i 10 125.1227 3.866968 45 80 0 0.1 0 0 0 1 
i 13 125.1868 3.803575 48 80 0 0.2454545 0 0 0 1 
i 16 125.3789 4.342415 31 80 0 0.4636364 0 0 0 1 
i 11 125.571 2.535717 88 80 0 0.1727273 0 0 0 1 
i 18 125.571 3.835272 45 80 0 0.6090909 0 0 0 1 
i 4 125.699 2.789288 79 80 0 0.8272727 0 0 0 1 
i 16 125.699 2.282145 96 80 0 0.4636364 0 0 0 1 
i 2 125.699 2.535717 88 80 0 0.6818182 0 0 0 1 
i 4 125.7631 2.472324 91 80 0 0.8272727 0 0 0 1 
i 13 125.8911 2.377234 93 80 0 0.2454545 0 0 0 1 
i 10 125.9552 3.423218 60 80 0 0.1 0 0 0 1 
i 5 126.0832 3.074557 69 80 0 0.9 0 0 0 1 
i 18 126.0832 2.440627 91 80 0 0.6090909 0 0 0 1 
i 14 126.0832 6.071337 31 80 0 0.3181818 0 0 0 1 
i 15 126.1473 2.377234 93 80 0 0.3909091 0 0 0 1 
i 17 126.1473 6.519576 31 80 0 0.5363636 0 0 0 1 
i 17 126.4674 3.04286 72 80 0 0.5363636 0 0 0 1 
i 3 126.5955 3.233039 67 80 0 0.7545455 0 0 0 1 
i 13 126.6596 4.56429 24 80 0 0.2454545 0 0 0 1 
i 13 126.7236 3.72131 91 80 0 0.2454545 0 0 0 1 
i 2 126.8517 3.866968 45 80 0 0.6818182 0 0 0 1 
i 18 127.2359 2.820985 79 80 0 0.6090909 0 0 0 1 
i 4 127.2999 2.282145 96 80 0 0.8272727 0 0 0 1 
i 10 127.428 3.708486 52 80 0 0.1 0 0 0 1 
i 17 127.428 2.567413 88 80 0 0.5363636 0 0 0 1 
i 16 127.8762 2.820985 79 80 0 0.4636364 0 0 0 1 
i 15 128.1964 3.233039 67 80 0 0.3909091 0 0 0 1 
i 2 128.2604 4.215629 33 80 0 0.6818182 0 0 0 1 
i 18 128.4525 2.567413 88 80 0 0.6090909 0 0 0 1 
i 17 128.9007 2.789288 79 80 0 0.5363636 0 0 0 1 
i 13 129.0288 2.282145 96 80 0 0.2454545 0 0 0 1 
i 11 129.0288 3.237527 79 80 0 0.1727273 0 0 0 1 
i 13 129.0288 3.993754 43 80 0 0.2454545 0 0 0 1 
i 14 129.0288 3.740182 52 80 0 0.3181818 0 0 0 1 
i 18 129.0288 4.12054 40 80 0 0.6090909 0 0 0 1 
i 3 129.0928 4.405808 28 80 0 0.7545455 0 0 0 1 
i 4 129.2209 2.789288 79 80 0 0.8272727 0 0 0 1 
i 13 129.413 3.550003 55 80 0 0.2454545 0 0 0 1 
i 14 129.7332 2.852681 78 80 0 0.3181818 0 0 0 1 
i 2 130.0534 4.406449 30 80 0 0.6818182 0 0 0 1 
i 10 130.1174 3.074557 69 80 0 0.1 0 0 0 1 
i 10 130.1174 3.803575 48 80 0 0.1 0 0 0 1 
i 14 130.1174 4.310718 33 80 0 0.3181818 0 0 0 1 
i 11 130.3735 3.645093 54 80 0 0.1727273 0 0 0 1 
i 13 130.8858 2.440627 90 80 0 0.2454545 0 0 0 1 
i 11 131.27 3.04286 72 80 0 0.1727273 0 0 0 1 
i 15 131.27 2.345538 93 80 0 0.3909091 0 0 0 1 
i 18 131.4621 2.345538 93 80 0 0.6090909 0 0 0 1 
i 2 132.4226 4.532594 24 80 0 0.6818182 0 0 0 1 
i 18 132.4226 4.405808 30 80 0 0.6090909 0 0 0 1 
i 2 132.6147 4.469201 27 80 0 0.6818182 0 0 0 1 
i 11 133.7673 3.898664 45 80 0 0.1727273 0 0 0 1 
i 3 134.2156 4.469201 27 80 0 0.7545455 0 0 0 1 
i 13 134.4077 3.613396 54 80 0 0.2454545 0 0 0 1 
i 17 134.7279 2.345538 93 80 0 0.5363636 0 0 0 1 
i 5 134.92 3.740182 52 80 0 0.9 0 0 0 1 
i 15 134.92 4.469201 28 80 0 0.3909091 0 0 0 1 
i 18 134.92 4.247325 33 80 0 0.6090909 0 0 0 1 
i 5 135.9445 3.550003 55 80 0 0.9 0 0 0 1 
i 16 135.9445 2.852681 79 80 0 0.4636364 0 0 0 1 
i 10 136.4568 2.535717 88 80 0 0.1 0 0 0 1 
i 14 136.4568 3.328128 64 80 0 0.3181818 0 0 0 1 
i 15 136.905 4.02545 40 80 0 0.3909091 0 0 0 1 
i 13 136.9691 2.979467 76 80 0 0.2454545 0 0 0 1 
i 11 137.6734 2.408931 91 80 0 0.1727273 0 0 0 1 
i 4 138.0576 3.835272 45 80 0 0.8272727 0 0 0 1 
i 14 138.2497 3.550003 55 80 0 0.3181818 0 0 0 1 
i 15 138.2497 4.310718 31 80 0 0.3909091 0 0 0 1 
i 10 138.762 3.423218 60 80 0 0.1 0 0 0 1 
i 18 138.826 3.803575 48 80 0 0.6090909 0 0 0 1 
i 17 138.826 4.469201 28 80 0 0.5363636 0 0 0 1 
i 16 139.7866 4.437504 28 80 0 0.4636364 0 0 0 1 
i 2 139.8506 2.377234 93 80 0 0.6818182 0 0 0 1 
i 4 139.8506 3.708486 52 80 0 0.8272727 0 0 0 1 
i 3 139.9146 4.02545 40 80 0 0.7545455 0 0 0 1 
i 11 140.1067 2.59911 85 80 0 0.1727273 0 0 0 1 
i 4 140.555 2.757592 82 80 0 0.8272727 0 0 0 1 
i 10 141.1313 2.630806 85 80 0 0.1 0 0 0 1 
i 14 141.2593 4.405808 30 80 0 0.3181818 0 0 0 1 
i 11 142.0918 4.342415 30 80 0 0.1727273 0 0 0 1 
i 3 142.2199 3.835272 46 80 0 0.7545455 0 0 0 1 
i 4 142.7962 2.820985 78 80 0 0.8272727 0 0 0 1 
i 13 143.5646 2.313841 94 80 0 0.2454545 0 0 0 1 
i 5 143.5646 2.694199 82 80 0 0.9 0 0 0 1 
i 3 143.5646 4.500897 25 80 0 0.7545455 0 0 0 1 
i 2 143.8207 3.962057 42 80 0 0.6818182 0 0 0 1 
i 14 145.0374 3.898664 46 80 0 0.3181818 0 0 0 1 
i 11 145.2935 2.979467 75 80 0 0.1727273 0 0 0 1 
i 3 145.3575 4.310718 33 80 0 0.7545455 0 0 0 1 
i 18 146.4461 3.04286 72 80 0 0.6090909 0 0 0 1 
i 11 148.111 2.377234 93 80 0 0.1727273 0 0 0 1 
i 2 149.0075 3.04286 72 80 0 0.6818182 0 0 0 1 
i 3 149.7759 3.803575 48 80 0 0.7545455 0 0 0 1 
i 4 150.1601 4.057147 39 80 0 0.8272727 0 0 0 1 
i 4 150.7364 3.866968 46 80 0 0.8272727 0 0 0 1 
i 4 151.3127 2.979467 73 80 0 0.8272727 0 0 0 1 
i 2 152.0171 2.725895 82 80 0 0.6818182 0 0 0 1 
i 10 152.6574 2.377234 93 80 0 0.1 0 0 0 1 
i 11 154.5784 4.56429 25 80 0 0.1727273 0 0 0 1 
i 2 154.7705 2.472324 89 80 0 0.6818182 0 0 0 1 
i 4 155.0907 2.884378 77 80 0 0.8272727 0 0 0 1 
i 2 155.4749 2.789288 81 80 0 0.6818182 0 0 0 1 
i 3 155.9232 4.374111 29 80 0 0.7545455 0 0 0 1 
i 10 157.1398 4.532594 25 80 0 0.1 0 0 0 1 
i 10 157.7161 2.535717 89 80 0 0.1 0 0 0 1 
i 4 158.8687 3.460044 77 80 0 0.8272727 0 0 0 1 
i 4 159.0608 2.820985 81 80 0 0.8272727 0 0 0 1 
i 14 159.445 2.282145 96 80 0 0.3181818 0 0 0 1 
i 3 159.5091 3.835272 45 80 0 0.7545455 0 0 0 1 
i 11 160.2775 2.440627 93 80 0 0.1727273 0 0 0 1 
i 10 163.159 4.310718 34 80 0 0.1 0 0 0 1 
i 13 163.9915 3.866968 46 80 0 0.2454545 0 0 0 1 
i 14 164.6958 2.947771 75 80 0 0.3181818 0 0 0 1 
i 11 165.5923 2.947771 75 80 0 0.1727273 0 0 0 1 
i 4 166.1046 4.374111 29 80 0 0.8272727 0 0 0 1 
i 2 167.0011 2.440627 93 80 0 0.6818182 0 0 0 1 
i 4 167.0651 4.057147 41 80 0 0.8272727 0 0 0 1 
i 11 168.6019 2.59911 85 80 0 0.1727273 0 0 0 1 
i 11 169.6905 2.979467 73 80 0 0.1727273 0 0 0 1 
i 10 171.2273 2.345538 94 80 0 0.1 0 0 0 1 
i 4 171.2273 3.011164 72 80 0 0.8272727 0 0 0 1 
i 14 171.4194 3.993754 42 80 0 0.3181818 0 0 0 1 
i 2 171.4835 4.310718 34 80 0 0.6818182 0 0 0 1 
i 4 171.6115 4.12054 39 80 0 0.8272727 0 0 0 1 
i 14 171.8036 4.437504 27 80 0 0.3181818 0 0 0 1 
i 11 171.8677 2.820985 78 80 0 0.1727273 0 0 0 1 
i 2 172.1878 2.694199 82 80 0 0.6818182 0 0 0 1 
i 13 172.3799 4.310718 34 80 0 0.2454545 0 0 0 1 
i 15 172.508 4.279022 34 80 0 0.3909091 0 0 0 1 
i 2 172.9562 3.011164 72 80 0 0.6818182 0 0 0 1 
i 14 173.8527 2.59911 87 80 0 0.3181818 0 0 0 1 
i 4 174.6852 3.866968 46 80 0 0.8272727 0 0 0 1 
i 2 174.9413 3.866968 46 80 0 0.6818182 0 0 0 1 
i 11 174.9413 5.205273 27 80 0 0.1727273 0 0 0 1 
i 13 175.2615 4.057147 39 80 0 0.2454545 0 0 0 1 
i 4 175.5816 4.532594 24 80 0 0.8272727 0 0 0 1 
i 3 176.0299 2.345538 94 80 0 0.7545455 0 0 0 1 
i 13 176.8623 2.282145 97 80 0 0.2454545 0 0 0 1 
i 5 177.8869 4.152236 37 80 0 0.9 0 0 0 1 
i 4 177.9509 5.414047 78 80 0 0.8272727 0 0 0 1 
i 3 178.4632 3.835272 46 80 0 0.7545455 0 0 0 1 
i 15 179.6158 4.152236 37 80 0 0.3909091 0 0 0 1 
i 14 179.7439 4.215629 34 80 0 0.3181818 0 0 0 1 
i 11 180.7684 2.852681 78 80 0 0.1727273 0 0 0 1 
i 2 181.4728 2.535717 87 80 0 0.6818182 0 0 0 1 
i 11 181.4728 3.930361 46 80 0 0.1727273 0 0 0 1 
i 11 181.6009 4.310718 33 80 0 0.1727273 0 0 0 1 
i 2 181.6009 4.500897 25 80 0 0.6818182 0 0 0 1 
i 3 181.857 2.947771 77 80 0 0.7545455 0 0 0 1 
i 10 181.857 2.820985 81 80 0 0.1 0 0 0 1 
i 10 182.4333 2.282145 97 80 0 0.1 0 0 0 1 
i 13 182.7535 2.440627 93 80 0 0.2454545 0 0 0 1 
i 14 183.1377 4.405808 29 80 0 0.3181818 0 0 0 1 
i 3 183.1377 3.993754 41 80 0 0.7545455 0 0 0 1 
i 4 183.9701 2.820985 81 80 0 0.8272727 0 0 0 1 
i 18 184.9306 2.282145 97 80 0 0.6090909 0 0 0 1 
i 18 184.9306 4.088843 41 80 0 0.6090909 0 0 0 1 
i 4 184.9306 4.310718 33 80 0 0.8272727 0 0 0 1 
i 13 185.0587 4.02545 41 80 0 0.2454545 0 0 0 1 
i 3 185.2508 3.011164 73 80 0 0.7545455 0 0 0 1 
i 10 185.635 4.532594 25 80 0 0.1 0 0 0 1 
i 4 186.7876 2.852681 77 80 0 0.8272727 0 0 0 1 
i 5 188.0043 4.500897 28 80 0 0.9 0 0 0 1 
i 5 188.3244 2.50402 89 80 0 0.9 0 0 0 1 
i 2 190.2455 2.313841 93 80 0 0.6818182 0 0 0 1 
i 4 190.2455 3.930361 45 80 0 0.8272727 0 0 0 1 
i 2 191.0139 3.866968 45 80 0 0.6818182 0 0 0 1 
i 15 191.6542 4.469201 28 80 0 0.3909091 0 0 0 1 
i 14 197.4173 2.345538 93 80 0 0.3181818 0 0 0 1 
i 4 198.5059 4.02545 40 80 0 0.8272727 0 0 0 1 
i 14 198.5699 2.282145 96 80 0 0.3181818 0 0 0 1 
i 5 200.4269 2.947771 76 80 0 0.9 0 0 0 1 
i 2 203.3084 2.852681 79 80 0 0.6818182 0 0 0 1 
i 14 203.9488 3.866968 45 80 0 0.3181818 0 0 0 1 
i 14 205.9338 2.345538 93 80 0 0.3181818 0 0 0 1 
i 2 212.7215 2.440627 91 80 0 0.6818182 0 0 0 1 
i 13 214.8346 4.374111 31 80 0 0.2454545 0 0 0 1 
i 10 217.8442 2.852681 79 80 0 0.1 0 0 0 1 
i 11 218.9328 2.884378 76 80 0 0.1727273 0 0 0 1 
i 10 219.5731 2.884378 76 80 0 0.1 0 0 0 1 
i 11 226.5528 4.469201 28 80 0 0.1727273 0 0 0 1 
i 10 228.2177 3.835272 46 80 0 0.1 0 0 0 1 
i 2 229.8826 2.377234 94 80 0 0.6818182 0 0 0 1 
i 4 231.1633 3.866968 46 80 0 0.8272727 0 0 0 1 
i 4 231.4835 2.282145 96 80 0 0.8272727 0 0 0 1 
i 18 233.4045 4.02545 40 80 0 0.6090909 0 0 0 1 
i 10 233.7247 4.185215 40 80 0 0.1 0 0 0 1 
i 15 233.8527 4.152236 39 80 0 0.3909091 0 0 0 1 
i 2 234.4931 2.472324 92 80 0 0.6818182 0 0 0 1 
i 11 234.6211 4.088843 39 80 0 0.1727273 0 0 0 1 
i 3 234.8773 2.852681 80 80 0 0.7545455 0 0 0 1 
i 13 235.5816 2.820985 80 80 0 0.2454545 0 0 0 1 
i 14 235.6457 2.440627 92 80 0 0.3181818 0 0 0 1 
i 11 236.0939 2.947771 75 80 0 0.1727273 0 0 0 1 
i 3 237.1825 3.011164 75 80 0 0.7545455 0 0 0 1 
i 11 237.1825 4.057147 40 80 0 0.1727273 0 0 0 1 
i 11 237.4386 2.50402 88 80 0 0.1727273 0 0 0 1 
i 3 238.3351 4.405808 28 80 0 0.7545455 0 0 0 1 
i 10 238.3991 3.898664 44 80 0 0.1 0 0 0 1 
i 2 238.4632 4.310718 32 80 0 0.6818182 0 0 0 1 
i 4 238.9114 4.374111 31 80 0 0.8272727 0 0 0 1 
i 14 239.1035 4.195475 75 80 0 0.3181818 0 0 0 1 
i 13 241.4088 4.374111 31 80 0 0.2454545 0 0 0 1 
i 3 241.793 3.962057 43 80 0 0.7545455 0 0 0 1 
i 11 241.9851 3.962057 43 80 0 0.1727273 0 0 0 1 
i 2 242.1131 2.345538 94 80 0 0.6818182 0 0 0 1 
i 11 242.1131 4.152236 39 80 0 0.1727273 0 0 0 1 
i 2 242.3693 5.147651 46 80 0 0.6818182 0 0 0 1 
i 5 242.9456 4.279022 34 80 0 0.9 0 0 0 1 
i 5 244.8666 2.59911 85 80 0 0.9 0 0 0 1 
i 10 244.9947 4.532594 25 80 0 0.1 0 0 0 1 
i 4 244.9947 4.342415 31 80 0 0.8272727 0 0 0 1 
i 3 246.0192 2.472324 91 80 0 0.7545455 0 0 0 1 
i 3 247.2999 2.345538 94 80 0 0.7545455 0 0 0 1 
i 11 247.556 3.835272 46 80 0 0.1727273 0 0 0 1 
i 14 247.556 3.993754 43 80 0 0.3181818 0 0 0 1 
i 11 248.3244 2.630806 85 80 0 0.1727273 0 0 0 1 
i 11 248.6446 4.057147 40 80 0 0.1727273 0 0 0 1 
i 10 250.4376 4.500897 25 80 0 0.1 0 0 0 1 
i 3 253.8954 2.313841 94 80 0 0.7545455 0 0 0 1 
i 14 254.0235 4.02545 40 80 0 0.3181818 0 0 0 1 
i 2 255.8164 3.011164 73 80 0 0.6818182 0 0 0 1 
i 3 257.7375 2.50402 88 80 0 0.7545455 0 0 0 1 
i 2 259.4664 2.979467 75 80 0 0.6818182 0 0 0 1 
i 4 259.7225 2.694199 83 80 0 0.8272727 0 0 0 1 
i 13 261.0032 2.50402 88 80 0 0.2454545 0 0 0 1 
i 5 262.1558 3.866968 47 80 0 0.9 0 0 0 1 
i 11 264.461 2.313841 94 80 0 0.1727273 0 0 0 1 
i 3 264.461 2.377234 94 80 0 0.7545455 0 0 0 1 
i 4 264.5251 4.56429 25 80 0 0.8272727 0 0 0 1 
i 2 264.8453 4.500897 25 80 0 0.6818182 0 0 0 1 
i 4 265.9979 4.247325 34 80 0 0.8272727 0 0 0 1 
i 4 266.5742 4.310718 31 80 0 0.8272727 0 0 0 1 
i 5 267.8549 2.377234 94 80 0 0.9 0 0 0 1 
i 10 268.111 2.947771 76 80 0 0.1 0 0 0 1 
i 14 268.2391 4.500897 25 80 0 0.3181818 0 0 0 1 
i 3 268.3031 2.472324 91 80 0 0.7545455 0 0 0 1 
i 14 268.4312 4.057147 40 80 0 0.3181818 0 0 0 1 
i 5 268.6233 4.057147 40 80 0 0.9 0 0 0 1 
i 13 268.6233 3.962057 43 80 0 0.2454545 0 0 0 1 
i 2 269.4557 2.789288 79 80 0 0.6818182 0 0 0 1 
i 3 269.5838 2.282145 97 80 0 0.7545455 0 0 0 1 
i 11 269.5838 2.535717 88 80 0 0.1727273 0 0 0 1 
i 18 269.6478 3.993754 43 80 0 0.6090909 0 0 0 1 
i 2 269.7759 4.405808 28 80 0 0.6818182 0 0 0 1 
i 14 269.7759 3.866968 46 80 0 0.3181818 0 0 0 1 
i 2 270.8004 4.342415 31 80 0 0.6818182 0 0 0 1 
i 14 273.4258 2.345538 94 80 0 0.3181818 0 0 0 1 
i 4 273.5539 2.282145 97 80 0 0.8272727 0 0 0 1 
i 15 274.3223 2.440627 91 80 0 0.3909091 0 0 0 1 
i 5 274.7065 4.310718 31 80 0 0.9 0 0 0 1 
i 13 274.7705 3.011164 73 80 0 0.2454545 0 0 0 1 
i 4 274.8986 3.835272 47 80 0 0.8272727 0 0 0 1 
i 11 274.9626 4.500897 25 80 0 0.1727273 0 0 0 1 
i 11 274.9626 2.694199 83 80 0 0.1727273 0 0 0 1 
i 10 275.2188 3.866968 47 80 0 0.1 0 0 0 1 
i 11 275.2828 3.898664 44 80 0 0.1727273 0 0 0 1 
i 11 275.4749 4.374111 32 80 0 0.1727273 0 0 0 1 
i 3 275.9872 4.56429 25 80 0 0.7545455 0 0 0 1 
i 2 276.3714 2.757592 80 80 0 0.6818182 0 0 0 1 
i 10 276.4995 4.279022 32 80 0 0.1 0 0 0 1 
i 11 276.6275 4.247325 35 80 0 0.1727273 0 0 0 1 
i 4 276.9477 2.757592 80 80 0 0.8272727 0 0 0 1 
i 5 277.2679 4.247325 35 80 0 0.9 0 0 0 1 
i 3 277.9723 3.803575 49 80 0 0.7545455 0 0 0 1 
i 4 278.4205 2.50402 88 80 0 0.8272727 0 0 0 1 
i 11 278.4205 2.472324 92 80 0 0.1727273 0 0 0 1 
i 2 278.6126 4.342415 32 80 0 0.6818182 0 0 0 1 
i 10 278.6766 4.152236 37 80 0 0.1 0 0 0 1 
i 13 278.9968 4.532594 25 80 0 0.2454545 0 0 0 1 
i 13 279.5091 2.916074 76 80 0 0.2454545 0 0 0 1 
i 4 279.9573 4.56429 25 80 0 0.8272727 0 0 0 1 
i 14 280.1494 3.645093 55 80 0 0.3181818 0 0 0 1 
i 17 280.2134 3.993754 43 80 0 0.5363636 0 0 0 1 
i 13 280.3415 3.613396 55 80 0 0.2454545 0 0 0 1 
i 4 280.4055 4.247325 34 80 0 0.8272727 0 0 0 1 
i 10 280.4055 4.057147 39 80 0 0.1 0 0 0 1 
i 11 281.174 4.374111 31 80 0 0.1727273 0 0 0 1 
i 18 281.174 3.296432 63 80 0 0.6090909 0 0 0 1 
i 14 281.302 3.740182 49 80 0 0.3181818 0 0 0 1 
i 11 281.4941 2.789288 79 80 0 0.1727273 0 0 0 1 
i 4 281.6862 2.820985 79 80 0 0.8272727 0 0 0 1 
i 13 281.6862 3.803575 49 80 0 0.2454545 0 0 0 1 
i 14 281.6862 2.313841 94 80 0 0.3181818 0 0 0 1 
i 16 281.7503 2.947771 75 80 0 0.4636364 0 0 0 1 
i 15 282.1345 4.374111 31 80 0 0.3909091 0 0 0 1 
i 18 282.1345 4.500897 25 80 0 0.6090909 0 0 0 1 
i 10 282.3266 2.820985 79 80 0 0.1 0 0 0 1 
i 3 283.2231 4.469201 27 80 0 0.7545455 0 0 0 1 
i 18 283.4792 3.993754 43 80 0 0.6090909 0 0 0 1 
i 16 283.5432 4.215629 34 80 0 0.4636364 0 0 0 1 
i 15 283.8634 2.282145 97 80 0 0.3909091 0 0 0 1 
i 2 283.8634 2.535717 87 80 0 0.6818182 0 0 0 1 
i 10 284.1836 3.843608 73 80 0 0.1 0 0 0 1 
i 11 284.3116 3.328128 63 80 0 0.1727273 0 0 0 1 
i 11 284.6318 2.852681 79 80 0 0.1727273 0 0 0 1 
i 18 284.6318 2.472324 91 80 0 0.6090909 0 0 0 1 
i 11 284.6958 3.835272 46 80 0 0.1727273 0 0 0 1 
i 4 285.08 2.852681 79 80 0 0.8272727 0 0 0 1 
i 17 285.08 4.374111 31 80 0 0.5363636 0 0 0 1 
i 13 285.1441 2.979467 73 80 0 0.2454545 0 0 0 1 
i 15 285.1441 2.916074 75 80 0 0.3909091 0 0 0 1 
i 3 286.4888 3.708486 51 80 0 0.7545455 0 0 0 1 
i 18 286.5528 3.328128 63 80 0 0.6090909 0 0 0 1 
i 13 286.6809 5.350013 79 80 0 0.2454545 0 0 0 1 
i 4 287.1291 3.201342 67 80 0 0.8272727 0 0 0 1 
i 17 288.0896 2.472324 91 80 0 0.5363636 0 0 0 1 
i 3 288.666 2.884378 79 80 0 0.7545455 0 0 0 1 
i 13 288.9861 3.866968 44 80 0 0.2454545 0 0 0 1 
i 2 289.0502 4.56429 24 80 0 0.6818182 0 0 0 1 
i 14 289.1782 3.866968 44 80 0 0.3181818 0 0 0 1 
i 17 289.3063 4.532594 24 80 0 0.5363636 0 0 0 1 
i 14 290.1387 2.313841 92 80 0 0.3181818 0 0 0 1 
i 5 290.3308 2.377234 92 80 0 0.9 0 0 0 1 
i 4 290.5229 2.50402 91 80 0 0.8272727 0 0 0 1 
i 13 290.5229 4.500897 27 80 0 0.2454545 0 0 0 1 
i 15 290.587 3.803575 48 80 0 0.3909091 0 0 0 1 
i 2 290.7791 2.757592 80 80 0 0.6818182 0 0 0 1 
i 11 290.7791 3.04286 72 80 0 0.1727273 0 0 0 1 
i 10 290.9072 3.296432 63 80 0 0.1 0 0 0 1 
i 16 291.5475 3.011164 72 80 0 0.4636364 0 0 0 1 
i 3 291.6756 4.500897 27 80 0 0.7545455 0 0 0 1 
i 10 291.6756 2.725895 80 80 0 0.1 0 0 0 1 
i 15 291.6756 2.313841 92 80 0 0.3909091 0 0 0 1 
i 15 291.6756 4.02545 43 80 0 0.3909091 0 0 0 1 
i 2 291.9317 6.974869 55 80 0 0.6818182 0 0 0 1 
i 11 292.2519 3.771879 48 80 0 0.1727273 0 0 0 1 
i 11 292.8282 4.258868 68 80 0 0.1727273 0 0 0 1 
i 14 292.8282 4.02545 43 80 0 0.3181818 0 0 0 1 
i 17 293.5326 2.313841 92 80 0 0.5363636 0 0 0 1 
i 4 293.5966 2.408931 92 80 0 0.8272727 0 0 0 1 
i 10 293.5966 2.630806 84 80 0 0.1 0 0 0 1 
i 10 294.0448 3.074557 68 80 0 0.1 0 0 0 1 
i 11 294.1729 3.866968 44 80 0 0.1727273 0 0 0 1 
i 11 294.301 3.48661 56 80 0 0.1727273 0 0 0 1 
i 5 294.8132 2.313841 92 80 0 0.9 0 0 0 1 
i 3 294.9413 2.345538 92 80 0 0.7545455 0 0 0 1 
i 13 295.0053 3.201342 67 80 0 0.2454545 0 0 0 1 
i 5 295.1334 2.979467 75 80 0 0.9 0 0 0 1 
i 2 295.1334 2.884378 79 80 0 0.6818182 0 0 0 1 
i 16 295.1334 3.835272 44 80 0 0.4636364 0 0 0 1 
i 15 295.1974 2.979467 75 80 0 0.3909091 0 0 0 1 
i 5 295.3895 4.02545 43 80 0 0.9 0 0 0 1 
i 4 295.7737 3.5817 56 80 0 0.8272727 0 0 0 1 
i 14 295.9658 4.12054 37 80 0 0.3181818 0 0 0 1 
i 10 296.0939 2.472324 89 80 0 0.1 0 0 0 1 
i 4 296.222 7.096525 32 80 0 0.8272727 0 0 0 1 
i 14 297.2465 4.500897 25 80 0 0.3181818 0 0 0 1 
i 3 297.8869 3.993754 41 80 0 0.7545455 0 0 0 1 
i 15 298.8474 4.500897 25 80 0 0.3909091 0 0 0 1 
i 14 299.0395 3.296432 65 80 0 0.3181818 0 0 0 1 
i 16 299.4237 4.279022 32 80 0 0.4636364 0 0 0 1 
i 5 300.3202 3.613396 53 80 0 0.9 0 0 0 1 
i 14 300.7044 3.011164 73 80 0 0.3181818 0 0 0 1 
i 2 300.7684 4.057147 39 80 0 0.6818182 0 0 0 1 
i 17 301.7289 2.789288 80 80 0 0.5363636 0 0 0 1 
i 11 302.3052 3.835272 44 80 0 0.1727273 0 0 0 1 
i 10 302.8815 4.56429 24 80 0 0.1 0 0 0 1 
i 11 303.778 4.532594 24 80 0 0.1727273 0 0 0 1 
i 15 304.2903 3.962057 44 80 0 0.3909091 0 0 0 1 
i 17 305.699 2.979467 75 80 0 0.5363636 0 0 0 1 
i 11 305.7631 4.02545 41 80 0 0.1727273 0 0 0 1 
i 2 305.8911 3.328128 63 80 0 0.6818182 0 0 0 1 
i 13 305.9552 2.282145 96 80 0 0.2454545 0 0 0 1 
i 13 306.1473 4.532594 24 80 0 0.2454545 0 0 0 1 
i 14 306.1473 3.296432 63 80 0 0.3181818 0 0 0 1 
i 11 306.2113 4.310718 32 80 0 0.1727273 0 0 0 1 
i 4 306.3394 3.866968 44 80 0 0.8272727 0 0 0 1 
i 2 306.4034 4.342415 31 80 0 0.6818182 0 0 0 1 
i 3 306.9157 3.993754 43 80 0 0.7545455 0 0 0 1 
i 4 307.2359 2.282145 96 80 0 0.8272727 0 0 0 1 
i 14 307.2359 3.04286 72 80 0 0.3181818 0 0 0 1 
i 2 307.556 2.377234 92 80 0 0.6818182 0 0 0 1 
i 3 307.6201 4.532594 24 80 0 0.7545455 0 0 0 1 
i 10 308.2604 11.90293 44 80 0 0.1 0 0 0 1 
i 17 309.1569 2.757592 80 80 0 0.5363636 0 0 0 1 
i 11 309.2209 3.803575 48 80 0 0.1727273 0 0 0 1 
i 15 309.7332 4.088843 39 80 0 0.3909091 0 0 0 1 
i 4 310.5656 4.374111 31 80 0 0.8272727 0 0 0 1 
i 13 310.9498 3.233039 67 80 0 0.2454545 0 0 0 1 
i 16 311.0779 3.803575 48 80 0 0.4636364 0 0 0 1 
i 2 311.1419 4.12054 37 80 0 0.6818182 0 0 0 1 
i 5 311.206 2.789288 80 80 0 0.9 0 0 0 1 
i 2 311.27 4.374111 29 80 0 0.6818182 0 0 0 1 
i 18 311.4621 4.469201 29 80 0 0.6090909 0 0 0 1 
i 2 311.5261 4.310718 32 80 0 0.6818182 0 0 0 1 
i 15 311.5261 4.057147 41 80 0 0.3909091 0 0 0 1 
i 15 311.7182 2.535717 89 80 0 0.3909091 0 0 0 1 
i 5 311.7182 2.535717 89 80 0 0.9 0 0 0 1 
i 2 311.7823 2.50402 89 80 0 0.6818182 0 0 0 1 
i 16 312.1665 3.866968 44 80 0 0.4636364 0 0 0 1 
i 5 312.2305 4.057147 41 80 0 0.9 0 0 0 1 
i 18 312.5507 2.789288 80 80 0 0.6090909 0 0 0 1 
i 2 312.6788 4.057788 41 80 0 0.6818182 0 0 0 1 
i 4 312.8068 3.011164 73 80 0 0.8272727 0 0 0 1 
i 10 313.063 4.56429 24 80 0 0.1 0 0 0 1 
i 11 313.2551 3.645093 53 80 0 0.1727273 0 0 0 1 
i 15 313.2551 2.313841 92 80 0 0.3909091 0 0 0 1 
i 18 313.3831 2.884378 77 80 0 0.6090909 0 0 0 1 
i 4 313.8314 4.532594 25 80 0 0.8272727 0 0 0 1 
i 4 314.2156 4.953625 41 80 0 0.8272727 0 0 0 1 
i 5 314.5998 2.694199 80 80 0 0.9 0 0 0 1 
i 11 314.5998 3.740182 49 80 0 0.1727273 0 0 0 1 
i 15 314.5998 2.852681 77 80 0 0.3909091 0 0 0 1 
i 17 314.6638 2.535717 89 80 0 0.5363636 0 0 0 1 
i 11 314.92 4.02545 41 80 0 0.1727273 0 0 0 1 
i 18 314.984 3.011164 73 80 0 0.6090909 0 0 0 1 
i 3 315.1761 4.374111 29 80 0 0.7545455 0 0 0 1 
i 11 315.4963 4.251173 44 80 0 0.1727273 0 0 0 1 
i 2 315.7524 2.50402 89 80 0 0.6818182 0 0 0 1 
i 17 315.7524 3.04286 72 80 0 0.5363636 0 0 0 1 
i 5 315.7524 3.803575 48 80 0 0.9 0 0 0 1 
i 13 315.8164 4.763446 44 80 0 0.2454545 0 0 0 1 
i 3 315.9445 3.137949 68 80 0 0.7545455 0 0 0 1 
i 14 315.9445 3.011164 73 80 0 0.3181818 0 0 0 1 
i 3 316.1366 2.947771 77 80 0 0.7545455 0 0 0 1 
i 13 316.1366 4.437504 29 80 0 0.2454545 0 0 0 1 
i 16 316.3287 2.820985 79 80 0 0.4636364 0 0 0 1 
i 10 316.6489 2.820985 79 80 0 0.1 0 0 0 1 
i 11 316.7769 2.789288 80 80 0 0.1727273 0 0 0 1 
i 14 316.841 3.550003 56 80 0 0.3181818 0 0 0 1 
i 18 316.905 3.993754 43 80 0 0.6090909 0 0 0 1 
i 2 316.9691 2.757592 80 80 0 0.6818182 0 0 0 1 
i 5 317.6094 3.898664 44 80 0 0.9 0 0 0 1 
i 3 317.6734 2.313841 92 80 0 0.7545455 0 0 0 1 
i 2 317.8015 4.374111 31 80 0 0.6818182 0 0 0 1 
i 14 317.8015 4.437504 27 80 0 0.3181818 0 0 0 1 
i 16 317.9936 3.803575 48 80 0 0.4636364 0 0 0 1 
i 3 318.762 3.803575 48 80 0 0.7545455 0 0 0 1 
i 14 319.1462 2.50402 91 80 0 0.3181818 0 0 0 1 
i 11 319.3383 4.183933 36 80 0 0.1727273 0 0 0 1 
i 2 319.9787 3.898664 44 80 0 0.6818182 0 0 0 1 
i 4 320.1067 2.662503 84 80 0 0.8272727 0 0 0 1 
i 10 320.619 3.328128 63 80 0 0.1 0 0 0 1 
i 4 321.3234 2.789288 80 80 0 0.8272727 0 0 0 1 
i 11 321.4514 3.835272 44 80 0 0.1727273 0 0 0 1 
i 13 321.5795 2.884378 79 80 0 0.2454545 0 0 0 1 
i 13 321.7076 2.725895 82 80 0 0.2454545 0 0 0 1 
i 11 321.8997 2.916074 75 80 0 0.1727273 0 0 0 1 
i 4 322.0277 4.057147 39 80 0 0.8272727 0 0 0 1 
i 15 322.0277 3.011164 73 80 0 0.3909091 0 0 0 1 
i 18 322.0277 4.500897 25 80 0 0.6090909 0 0 0 1 
i 14 322.0918 4.057147 39 80 0 0.3181818 0 0 0 1 
i 2 322.6041 4.247325 34 80 0 0.6818182 0 0 0 1 
i 5 322.7321 4.500897 25 80 0 0.9 0 0 0 1 
i 14 322.7962 2.59911 85 80 0 0.3181818 0 0 0 1 
i 16 322.7962 3.835272 46 80 0 0.4636364 0 0 0 1 
i 2 322.7962 3.106253 70 80 0 0.6818182 0 0 0 1 
i 11 323.0523 4.279022 34 80 0 0.1727273 0 0 0 1 
i 4 323.1804 2.884378 79 80 0 0.8272727 0 0 0 1 
i 4 323.1804 2.282145 97 80 0 0.8272727 0 0 0 1 
i 13 323.1804 3.771879 49 80 0 0.2454545 0 0 0 1 
i 2 323.5646 3.011164 73 80 0 0.6818182 0 0 0 1 
i 2 324.0128 3.962057 43 80 0 0.6818182 0 0 0 1 
i 17 324.2049 2.947771 75 80 0 0.5363636 0 0 0 1 
i 10 324.333 3.803575 49 80 0 0.1 0 0 0 1 
i 14 324.5251 3.264735 67 80 0 0.3181818 0 0 0 1 
i 14 324.5251 4.342415 31 80 0 0.3181818 0 0 0 1 
i 13 324.9733 4.02545 43 80 0 0.2454545 0 0 0 1 
i 14 324.9733 3.740182 49 80 0 0.3181818 0 0 0 1 
i 16 324.9733 2.884378 79 80 0 0.4636364 0 0 0 1 
i 4 325.3575 3.803575 49 80 0 0.8272727 0 0 0 1 
i 10 325.3575 4.405808 31 80 0 0.1 0 0 0 1 
i 10 325.3575 4.12054 37 80 0 0.1 0 0 0 1 
i 11 325.4856 4.437504 27 80 0 0.1727273 0 0 0 1 
i 13 325.5496 2.852681 79 80 0 0.2454545 0 0 0 1 
i 2 325.6777 8.80401 67 80 0 0.6818182 0 0 0 1 
i 14 326.0619 4.314566 43 80 0 0.3181818 0 0 0 1 
i 2 326.5101 4.152236 37 80 0 0.6818182 0 0 0 1 
i 4 326.5101 4.310718 31 80 0 0.8272727 0 0 0 1 
i 13 326.6382 3.613396 55 80 0 0.2454545 0 0 0 1 
i 2 327.2785 4.854688 31 80 0 0.6818182 0 0 0 1 
i 14 327.6628 2.472324 91 80 0 0.3181818 0 0 0 1 
i 4 327.7908 3.803575 48 80 0 0.8272727 0 0 0 1 
i 5 327.7908 4.02545 43 80 0 0.9 0 0 0 1 
i 14 328.111 3.835272 44 80 0 0.3181818 0 0 0 1 
i 10 328.5592 3.04286 72 80 0 0.1 0 0 0 1 
i 4 328.8794 2.820985 79 80 0 0.8272727 0 0 0 1 
i 4 328.9434 4.500897 27 80 0 0.8272727 0 0 0 1 
i 4 330.1601 3.04286 72 80 0 0.8272727 0 0 0 1 
i 2 331.6969 4.500897 27 80 0 0.6818182 0 0 0 1 
i 2 332.4013 3.771879 48 80 0 0.6818182 0 0 0 1 
i 10 332.4013 2.377234 92 80 0 0.1 0 0 0 1 
i 11 334.8986 2.440627 91 80 0 0.1727273 0 0 0 1 
i 18 335.2828 2.440627 91 80 0 0.6090909 0 0 0 1 
i 11 335.2828 2.313841 92 80 0 0.1727273 0 0 0 1 
i 2 335.539 3.962057 43 80 0 0.6818182 0 0 0 1 
i 15 337.2038 3.866968 44 80 0 0.3909091 0 0 0 1 
i 2 337.2679 3.613396 53 80 0 0.6818182 0 0 0 1 
i 18 337.46 2.535717 89 80 0 0.6090909 0 0 0 1 
i 18 338.4205 3.011164 72 80 0 0.6090909 0 0 0 1 
i 18 340.9178 4.342415 32 80 0 0.6090909 0 0 0 1 
i 16 341.0459 4.500897 26 80 0 0.4636364 0 0 0 1 
i 11 342.1985 2.884378 77 80 0 0.1727273 0 0 0 1 
i 11 342.1985 3.676789 53 80 0 0.1727273 0 0 0 1 
i 18 342.2625 2.979467 75 80 0 0.6090909 0 0 0 1 
i 18 342.5827 3.803575 48 80 0 0.6090909 0 0 0 1 
i 18 342.6467 4.532594 24 80 0 0.6090909 0 0 0 1 
i 15 344.0555 4.310718 32 80 0 0.3909091 0 0 0 1 
i 11 344.3757 2.50402 89 80 0 0.1727273 0 0 0 1 
i 10 345.6564 4.56429 24 80 0 0.1 0 0 0 1 
i 15 345.7204 4.500897 27 80 0 0.3909091 0 0 0 1 
i 2 346.1046 3.04286 72 80 0 0.6818182 0 0 0 1 
i 18 346.1046 3.550003 56 80 0 0.6090909 0 0 0 1 
i 11 346.2967 3.04286 72 80 0 0.1727273 0 0 0 1 
i 13 347.0651 2.313841 92 80 0 0.2454545 0 0 0 1 
i 17 352.508 4.057147 41 80 0 0.5363636 0 0 0 1 
i 11 353.2124 2.345538 94 80 0 0.1727273 0 0 0 1 
i 10 354.7492 3.993754 43 80 0 0.1 0 0 0 1 
i 15 355.9018 4.500897 26 80 0 0.3909091 0 0 0 1 
i 4 356.0299 2.313841 94 80 0 0.8272727 0 0 0 1 
i 16 357.8228 2.345538 94 80 0 0.4636364 0 0 0 1 
i 3 357.9509 3.708486 50 80 0 0.7545455 0 0 0 1 
i 5 358.3351 4.057147 41 80 0 0.9 0 0 0 1 
i 15 358.3991 3.835272 46 80 0 0.3909091 0 0 0 1 
i 14 359.6798 4.374111 29 80 0 0.3181818 0 0 0 1 
i 5 359.8079 3.708486 50 80 0 0.9 0 0 0 1 
i 4 360.064 4.500897 26 80 0 0.8272727 0 0 0 1 
i 14 360.7684 2.313841 94 80 0 0.3181818 0 0 0 1 
i 2 360.8324 3.550003 55 80 0 0.6818182 0 0 0 1 
i 4 360.8965 3.550003 55 80 0 0.8272727 0 0 0 1 
i 5 361.4088 2.440627 91 80 0 0.9 0 0 0 1 
i 4 361.4728 3.866968 46 80 0 0.8272727 0 0 0 1 
i 14 361.793 3.993754 41 80 0 0.3181818 0 0 0 1 
i 5 362.2412 2.979467 74 80 0 0.9 0 0 0 1 
i 4 363.5219 2.377234 92 80 0 0.8272727 0 0 0 1 
i 4 363.9701 3.835272 44 80 0 0.8272727 0 0 0 1 
i 18 363.9701 2.440627 92 80 0 0.6090909 0 0 0 1 
i 10 364.6745 2.377234 92 80 0 0.1 0 0 0 1 
i 5 367.6841 3.550003 56 80 0 0.9 0 0 0 1 
i 14 368.3244 2.852681 77 80 0 0.3181818 0 0 0 1 
i 4 368.5165 2.50402 89 80 0 0.8272727 0 0 0 1 
i 15 368.6446 2.282145 98 80 0 0.3909091 0 0 0 1 
i 14 368.7086 3.233039 65 80 0 0.3181818 0 0 0 1 
i 14 368.7086 4.405808 29 80 0 0.3181818 0 0 0 1 
i 4 369.4771 3.866968 46 80 0 0.8272727 0 0 0 1 
i 10 370.0534 5.434202 41 80 0 0.1 0 0 0 1 
i 2 371.8463 3.613396 53 80 0 0.6818182 0 0 0 1 
i 15 372.6147 2.852681 77 80 0 0.3909091 0 0 0 1 
i 18 372.7428 3.898664 46 80 0 0.6090909 0 0 0 1 
i 14 373.191 2.979467 74 80 0 0.3181818 0 0 0 1 
i 4 373.3831 4.152236 36 80 0 0.8272727 0 0 0 1 
i 11 373.3831 2.535717 87 80 0 0.1727273 0 0 0 1 
i 17 373.5112 2.50402 91 80 0 0.5363636 0 0 0 1 
i 2 373.5752 2.345538 95 80 0 0.6818182 0 0 0 1 
i 18 373.7033 3.835272 47 80 0 0.6090909 0 0 0 1 
i 14 373.8954 6.214154 79 80 0 0.3181818 0 0 0 1 
i 10 373.8954 4.342415 31 80 0 0.1 0 0 0 1 
i 14 373.9594 7.196744 47 80 0 0.3181818 0 0 0 1 
i 4 374.0875 2.979467 75 80 0 0.8272727 0 0 0 1 
i 14 374.1515 4.56429 24 80 0 0.3181818 0 0 0 1 
i 15 374.2796 2.789288 79 80 0 0.3909091 0 0 0 1 
i 3 374.4077 4.500897 27 80 0 0.7545455 0 0 0 1 
i 14 374.4077 3.233039 67 80 0 0.3181818 0 0 0 1 
i 5 374.5358 3.04286 72 80 0 0.9 0 0 0 1 
i 14 374.5358 3.137949 71 80 0 0.3181818 0 0 0 1 
i 4 374.5998 3.011164 72 80 0 0.8272727 0 0 0 1 
i 14 374.92 3.011164 72 80 0 0.3181818 0 0 0 1 
i 5 374.984 4.090126 43 80 0 0.9 0 0 0 1 
i 14 374.984 4.500897 27 80 0 0.3181818 0 0 0 1 
i 10 375.048 4.12054 39 80 0 0.1 0 0 0 1 
i 10 375.048 2.567413 87 80 0 0.1 0 0 0 1 
i 17 375.1121 4.088843 39 80 0 0.5363636 0 0 0 1 
i 2 375.2401 4.02545 43 80 0 0.6818182 0 0 0 1 
i 13 376.0726 3.264735 67 80 0 0.2454545 0 0 0 1 
i 11 376.7129 3.645093 55 80 0 0.1727273 0 0 0 1 
i 11 376.7769 4.310718 31 80 0 0.1727273 0 0 0 1 
i 11 376.841 4.437504 27 80 0 0.1727273 0 0 0 1 
i 11 376.841 3.296432 63 80 0 0.1727273 0 0 0 1 
i 16 376.841 3.835272 47 80 0 0.4636364 0 0 0 1 
i 3 377.1612 2.884378 79 80 0 0.7545455 0 0 0 1 
i 18 377.1612 2.440627 91 80 0 0.6090909 0 0 0 1 
i 4 377.1612 4.088843 39 80 0 0.8272727 0 0 0 1 
i 14 377.3533 3.993754 43 80 0 0.3181818 0 0 0 1 
i 15 377.3533 3.930361 43 80 0 0.3909091 0 0 0 1 
i 14 377.3533 3.740182 51 80 0 0.3181818 0 0 0 1 
i 11 377.4173 3.962057 43 80 0 0.1727273 0 0 0 1 
i 10 377.8655 3.233039 67 80 0 0.1 0 0 0 1 
i 17 377.9936 2.440627 91 80 0 0.5363636 0 0 0 1 
i 18 377.9936 3.962057 43 80 0 0.6090909 0 0 0 1 
i 11 378.1857 4.532594 24 80 0 0.1727273 0 0 0 1 
i 3 378.3138 2.535717 87 80 0 0.7545455 0 0 0 1 
i 17 378.3138 2.884378 79 80 0 0.5363636 0 0 0 1 
i 13 378.5059 4.374111 31 80 0 0.2454545 0 0 0 1 
i 13 378.698 3.106253 71 80 0 0.2454545 0 0 0 1 
i 4 378.698 2.979467 74 80 0 0.8272727 0 0 0 1 
i 18 378.9541 4.215629 35 80 0 0.6090909 0 0 0 1 
i 10 379.0822 2.852681 77 80 0 0.1 0 0 0 1 
i 4 379.3383 3.645093 53 80 0 0.8272727 0 0 0 1 
i 2 379.8506 3.264735 65 80 0 0.6818182 0 0 0 1 
i 17 379.9146 2.852681 77 80 0 0.5363636 0 0 0 1 
i 10 380.2348 3.962057 43 80 0 0.1 0 0 0 1 
i 5 380.2988 4.469201 26 80 0 0.9 0 0 0 1 
i 16 380.4269 4.532594 26 80 0 0.4636364 0 0 0 1 
i 15 382.1558 4.313283 41 80 0 0.3909091 0 0 0 1 
i 15 382.3479 3.835272 47 80 0 0.3909091 0 0 0 1 
i 3 382.412 3.106253 71 80 0 0.7545455 0 0 0 1 
i 3 382.476 4.342415 31 80 0 0.7545455 0 0 0 1 
i 4 383.2444 4.310718 31 80 0 0.8272727 0 0 0 1 
i 18 383.6926 3.803575 50 80 0 0.6090909 0 0 0 1 
i 15 383.7567 2.408931 92 80 0 0.3909091 0 0 0 1 
i 15 383.7567 4.152236 36 80 0 0.3909091 0 0 0 1 
i 15 383.7567 4.310718 32 80 0 0.3909091 0 0 0 1 
i 3 383.8847 3.011164 72 80 0 0.7545455 0 0 0 1 
i 14 383.8847 3.296432 63 80 0 0.3181818 0 0 0 1 
i 10 384.1409 4.310718 32 80 0 0.1 0 0 0 1 
i 18 384.2689 3.011164 72 80 0 0.6090909 0 0 0 1 
i 10 384.397 3.137949 68 80 0 0.1 0 0 0 1 
i 3 384.461 4.310718 32 80 0 0.7545455 0 0 0 1 
i 15 384.461 2.979467 75 80 0 0.3909091 0 0 0 1 
i 14 384.7812 2.789288 80 80 0 0.3181818 0 0 0 1 
i 16 384.9733 2.377234 92 80 0 0.4636364 0 0 0 1 
i 18 385.0374 2.472324 91 80 0 0.6090909 0 0 0 1 
i 14 385.0374 4.469201 27 80 0 0.3181818 0 0 0 1 
i 14 385.0374 4.279022 32 80 0 0.3181818 0 0 0 1 
i 5 385.2295 4.057147 39 80 0 0.9 0 0 0 1 
i 3 385.2935 6.326191 27 80 0 0.7545455 0 0 0 1 
i 18 385.4216 2.535717 87 80 0 0.6090909 0 0 0 1 
i 14 385.4216 4.183933 36 80 0 0.3181818 0 0 0 1 
i 10 385.4856 6.105598 39 80 0 0.1 0 0 0 1 
i 16 385.8698 2.59911 87 80 0 0.4636364 0 0 0 1 
i 5 386.1259 2.50402 91 80 0 0.9 0 0 0 1 
i 5 386.19 4.374111 31 80 0 0.9 0 0 0 1 
i 3 386.6382 2.440627 91 80 0 0.7545455 0 0 0 1 
i 16 386.8303 2.852681 79 80 0 0.4636364 0 0 0 1 
i 15 387.0224 3.04286 72 80 0 0.3909091 0 0 0 1 
i 2 387.2145 2.282145 96 80 0 0.6818182 0 0 0 1 
i 2 387.2785 2.630806 84 80 0 0.6818182 0 0 0 1 
i 2 387.4066 4.500897 27 80 0 0.6818182 0 0 0 1 
i 4 387.6628 3.645093 55 80 0 0.8272727 0 0 0 1 
i 2 387.7908 4.342415 31 80 0 0.6818182 0 0 0 1 
i 10 388.3031 3.011164 72 80 0 0.1 0 0 0 1 
i 14 388.4952 3.233039 67 80 0 0.3181818 0 0 0 1 
i 14 388.4952 2.694199 80 80 0 0.3181818 0 0 0 1 
i 15 388.4952 2.345538 92 80 0 0.3909091 0 0 0 1 
i 3 388.7513 2.820985 79 80 0 0.7545455 0 0 0 1 
i 4 388.7513 2.820985 79 80 0 0.8272727 0 0 0 1 
i 14 388.7513 3.898664 44 80 0 0.3181818 0 0 0 1 
i 2 388.8794 3.645093 55 80 0 0.6818182 0 0 0 1 
i 18 388.8794 3.011164 72 80 0 0.6090909 0 0 0 1 
i 16 389.0075 3.993754 43 80 0 0.4636364 0 0 0 1 
i 11 389.0715 2.345538 92 80 0 0.1727273 0 0 0 1 
i 18 389.3276 2.50402 91 80 0 0.6090909 0 0 0 1 
i 16 389.9039 4.500897 27 80 0 0.4636364 0 0 0 1 
i 16 390.8004 2.852681 79 80 0 0.4636364 0 0 0 1 
i 10 391.953 2.440627 91 80 0 0.1 0 0 0 1 
i 14 392.1451 2.535717 87 80 0 0.3181818 0 0 0 1 
i 11 392.5293 4.500897 27 80 0 0.1727273 0 0 0 1 
i 11 392.5934 2.789288 80 80 0 0.1727273 0 0 0 1 
i 17 392.8495 2.345538 92 80 0 0.5363636 0 0 0 1 
i 17 393.2978 4.310718 32 80 0 0.5363636 0 0 0 1 
i 15 393.5539 4.342415 31 80 0 0.3909091 0 0 0 1 
i 16 393.682 4.374111 31 80 0 0.4636364 0 0 0 1 
i 2 393.9381 3.771879 48 80 0 0.6818182 0 0 0 1 
i 4 394.1302 3.264735 65 80 0 0.8272727 0 0 0 1 
i 3 394.4504 4.532594 26 80 0 0.7545455 0 0 0 1 
i 14 394.9626 3.04286 74 80 0 0.3181818 0 0 0 1 
i 10 397.3959 4.310718 32 80 0 0.1 0 0 0 1 
i 11 397.9723 2.979467 74 80 0 0.1727273 0 0 0 1 
i 5 398.1003 4.56429 26 80 0 0.9 0 0 0 1 
i 10 398.1003 3.835272 47 80 0 0.1 0 0 0 1 
i 15 398.2924 4.310718 32 80 0 0.3909091 0 0 0 1 
i 18 399.8292 4.057147 41 80 0 0.6090909 0 0 0 1 
i 17 400.4696 2.472324 89 80 0 0.5363636 0 0 0 1 
i 10 400.8538 4.500897 26 80 0 0.1 0 0 0 1 
i 15 400.8538 2.59911 86 80 0 0.3909091 0 0 0 1 
i 18 400.9819 2.820985 80 80 0 0.6090909 0 0 0 1 
i 2 402.0064 3.5817 56 80 0 0.6818182 0 0 0 1 
i 13 403.095 2.852681 77 80 0 0.2454545 0 0 0 1 
i 11 403.3511 2.282145 98 80 0 0.1727273 0 0 0 1 
i 5 403.6713 4.279022 32 80 0 0.9 0 0 0 1 
i 5 404.5037 3.930361 44 80 0 0.9 0 0 0 1 
i 13 404.5037 3.04286 74 80 0 0.2454545 0 0 0 1 
i 14 404.5037 4.247325 35 80 0 0.3181818 0 0 0 1 
i 2 404.5678 3.993754 41 80 0 0.6818182 0 0 0 1 
i 14 404.6318 4.310718 32 80 0 0.3181818 0 0 0 1 
i 18 404.8239 3.962057 44 80 0 0.6090909 0 0 0 1 
i 18 404.8879 2.725895 83 80 0 0.6090909 0 0 0 1 
i 5 404.8879 4.437504 29 80 0 0.9 0 0 0 1 
i 14 404.952 2.979467 74 80 0 0.3181818 0 0 0 1 
i 17 405.5923 2.630806 86 80 0 0.5363636 0 0 0 1 
i 2 405.6564 2.440627 92 80 0 0.6818182 0 0 0 1 
i 13 405.6564 4.532594 26 80 0 0.2454545 0 0 0 1 
i 18 405.6564 8.823523 26 80 0 0.6090909 0 0 0 1 
i 3 405.7204 3.930361 44 80 0 0.7545455 0 0 0 1 
i 4 405.7844 4.437504 29 80 0 0.8272727 0 0 0 1 
i 5 405.9765 2.630806 86 80 0 0.9 0 0 0 1 
i 4 406.0406 2.852681 77 80 0 0.8272727 0 0 0 1 
i 15 406.0406 2.725895 83 80 0 0.3909091 0 0 0 1 
i 15 406.0406 2.662503 86 80 0 0.3909091 0 0 0 1 
i 5 406.1686 2.694199 83 80 0 0.9 0 0 0 1 
i 11 406.1686 4.310718 32 80 0 0.1727273 0 0 0 1 
i 3 406.3607 3.04286 74 80 0 0.7545455 0 0 0 1 
i 4 406.5528 3.898664 44 80 0 0.8272727 0 0 0 1 
i 18 406.6169 2.440627 92 80 0 0.6090909 0 0 0 1 
i 18 406.809 3.04286 74 80 0 0.6090909 0 0 0 1 
i 5 407.3853 4.02545 41 80 0 0.9 0 0 0 1 
i 11 407.8975 2.440627 92 80 0 0.1727273 0 0 0 1 
i 5 408.0896 3.296432 65 80 0 0.9 0 0 0 1 
i 10 408.0896 3.04286 74 80 0 0.1 0 0 0 1 
i 14 408.0896 2.535717 89 80 0 0.3181818 0 0 0 1 
i 16 408.3458 2.59911 86 80 0 0.4636364 0 0 0 1 
i 11 408.5379 2.725895 83 80 0 0.1727273 0 0 0 1 
i 4 408.9221 3.676789 53 80 0 0.8272727 0 0 0 1 
i 14 409.2423 3.835272 47 80 0 0.3181818 0 0 0 1 
i 11 409.4344 3.48661 59 80 0 0.1727273 0 0 0 1 
i 17 409.4984 4.374111 29 80 0 0.5363636 0 0 0 1 
i 11 409.5624 3.993754 41 80 0 0.1727273 0 0 0 1 
i 3 409.9466 3.708486 50 80 0 0.7545455 0 0 0 1 
i 15 410.0747 7.100372 44 80 0 0.3909091 0 0 0 1 
i 15 410.2028 3.04286 72 80 0 0.3909091 0 0 0 1 
i 15 410.651 4.500897 26 80 0 0.3909091 0 0 0 1 
i 3 410.715 4.310718 32 80 0 0.7545455 0 0 0 1 
i 4 411.3554 2.535717 89 80 0 0.8272727 0 0 0 1 
i 14 412.8922 2.50402 89 80 0 0.3181818 0 0 0 1 
i 11 413.2764 4.500897 26 80 0 0.1727273 0 0 0 1 
i 10 413.4045 3.454914 56 80 0 0.1 0 0 0 1 
i 13 414.365 4.088843 38 80 0 0.2454545 0 0 0 1 
i 10 414.8773 2.345538 92 80 0 0.1 0 0 0 1 
i 3 414.8773 2.50402 91 80 0 0.7545455 0 0 0 1 
i 4 415.0053 2.377234 92 80 0 0.8272727 0 0 0 1 
i 18 415.0694 4.532594 24 80 0 0.6090909 0 0 0 1 
i 18 415.1334 2.535717 87 80 0 0.6090909 0 0 0 1 
i 18 415.2615 3.264735 67 80 0 0.6090909 0 0 0 1 
i 10 415.3255 3.835272 44 80 0 0.1 0 0 0 1 
i 17 415.3895 4.374111 31 80 0 0.5363636 0 0 0 1 
i 11 415.4536 3.04286 72 80 0 0.1727273 0 0 0 1 
i 14 415.9658 2.979467 75 80 0 0.3181818 0 0 0 1 
i 14 415.9658 3.866968 44 80 0 0.3181818 0 0 0 1 
i 13 416.0299 2.979467 75 80 0 0.2454545 0 0 0 1 
i 10 416.0939 3.169646 68 80 0 0.1 0 0 0 1 
i 11 416.222 2.852681 79 80 0 0.1727273 0 0 0 1 
i 14 416.222 3.771879 48 80 0 0.3181818 0 0 0 1 
i 10 416.5422 4.310718 32 80 0 0.1 0 0 0 1 
i 11 416.5422 4.310718 32 80 0 0.1727273 0 0 0 1 
i 11 416.7343 4.532594 24 80 0 0.1727273 0 0 0 1 
i 3 417.0544 4.374111 31 80 0 0.7545455 0 0 0 1 
i 10 417.1185 5.861004 75 80 0 0.1 0 0 0 1 
i 13 417.8869 4.500897 27 80 0 0.2454545 0 0 0 1 
i 2 418.3351 2.282145 96 80 0 0.6818182 0 0 0 1 
i 17 418.3351 2.947771 75 80 0 0.5363636 0 0 0 1 
i 2 418.5272 3.233039 67 80 0 0.6818182 0 0 0 1 
i 18 418.5272 4.469201 27 80 0 0.6090909 0 0 0 1 
i 2 418.6553 2.820985 79 80 0 0.6818182 0 0 0 1 
i 14 418.6553 3.518307 56 80 0 0.3181818 0 0 0 1 
i 5 418.7193 4.532594 24 80 0 0.9 0 0 0 1 
i 16 418.7193 3.835272 44 80 0 0.4636364 0 0 0 1 
i 17 418.7834 3.866968 44 80 0 0.5363636 0 0 0 1 
i 16 418.8474 3.993754 43 80 0 0.4636364 0 0 0 1 
i 14 419.4237 2.884378 79 80 0 0.3181818 0 0 0 1 
i 18 419.4237 4.342415 31 80 0 0.6090909 0 0 0 1 
i 18 419.6158 2.472324 91 80 0 0.6090909 0 0 0 1 
i 11 419.8079 2.979467 75 80 0 0.1727273 0 0 0 1 
i 5 419.8719 2.852681 79 80 0 0.9 0 0 0 1 
i 14 419.8719 4.12054 39 80 0 0.3181818 0 0 0 1
f 0 437.09539
e
</CsScore>
        </CsoundSynthesizer>
