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
gk_Angle_xw -180 180 -38.171846
gk_Angle_yw -180 180 -129.433272
gk_Angle_zw -180 180 180
gk_Angle_xy -180 180 90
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
i 16 0 3.328128 64 80 0 0.4636364 0 0 0 1 
i 14 0.1280672 3.423218 60 80 0 0.3181818 0 0 0 1 
i 4 0.1673749 3.550003 55 80 0 0.8272727 0 0 0 1 
i 13 1.238406 3.708486 52 80 0 0.2454545 0 0 0 1 
i 5 6.395752 3.106253 71 80 0 0.9 0 0 0 1 
i 17 6.943737 3.359825 64 80 0 0.5363636 0 0 0 1 
i 10 8.433627 3.962057 43 80 0 0.1 0 0 0 1 
i 11 9.58581 3.391521 60 80 0 0.1727273 0 0 0 1 
i 5 9.946976 3.676789 52 80 0 0.9 0 0 0 1 
i 4 12.06896 3.708486 50 80 0 0.8272727 0 0 0 1 
i 17 12.77967 3.930361 45 80 0 0.5363636 0 0 0 1 
i 15 13.57069 3.613396 53 80 0 0.3909091 0 0 0 1 
i 5 13.8786 3.169646 69 80 0 0.9 0 0 0 1 
i 2 15.71021 3.423218 60 80 0 0.6818182 0 0 0 1 
i 18 15.72036 3.835272 45 80 0 0.6090909 0 0 0 1 
i 13 17.89306 3.359825 62 80 0 0.2454545 0 0 0 1 
i 18 18.08474 3.993754 41 80 0 0.6090909 0 0 0 1 
i 2 18.11137 4.182954 57 80 0 0.6818182 0 0 0 1 
i 3 18.39983 3.011164 72 80 0 0.7545455 0 0 0 1 
i 13 18.9233 3.296432 65 80 0 0.2454545 0 0 0 1 
i 18 19.36499 3.264735 65 80 0 0.6090909 0 0 0 1 
i 5 20.14966 3.201342 69 80 0 0.9 0 0 0 1 
i 4 20.36733 3.233039 65 80 0 0.8272727 0 0 0 1 
i 14 20.46053 3.613396 53 80 0 0.3181818 0 0 0 1 
i 11 20.46243 3.550003 57 80 0 0.1727273 0 0 0 1 
i 18 20.68518 3.866968 45 80 0 0.6090909 0 0 0 1 
i 3 23.87587 3.518307 59 80 0 0.7545455 0 0 0 1 
i 18 24.36616 3.296432 64 80 0 0.6090909 0 0 0 1 
i 13 24.82052 3.04286 74 80 0 0.2454545 0 0 0 1 
i 18 25.5082 4.057147 40 80 0 0.6090909 0 0 0 1 
i 14 25.86556 3.169646 67 80 0 0.3181818 0 0 0 1 
i 15 30.20083 3.835272 47 80 0 0.3909091 0 0 0 1 
i 14 30.24774 3.169646 69 80 0 0.3181818 0 0 0 1 
i 15 32.16769 3.233039 65 80 0 0.3909091 0 0 0 1 
i 18 32.86488 6.480514 45 80 0 0.6090909 0 0 0 1 
i 11 33.39004 5.423723 69 80 0 0.1727273 0 0 0 1 
i 18 33.69287 3.011164 72 80 0 0.6090909 0 0 0 1 
i 2 34.01009 3.48661 57 80 0 0.6818182 0 0 0 1 
i 17 34.45156 3.866968 45 80 0 0.5363636 0 0 0 1 
i 2 35.17009 3.106253 69 80 0 0.6818182 0 0 0 1 
i 16 35.85713 3.993754 41 80 0 0.4636364 0 0 0 1 
i 4 36.10798 3.137949 69 80 0 0.8272727 0 0 0 1 
i 17 37.5518 4.02545 40 80 0 0.5363636 0 0 0 1 
i 10 37.94614 3.296432 64 80 0 0.1 0 0 0 1 
i 18 39.4428 4.226716 64 80 0 0.6090909 0 0 0 1 
i 18 39.45907 2.947771 76 80 0 0.6090909 0 0 0 1 
i 3 39.75642 3.898664 47 80 0 0.7545455 0 0 0 1 
i 15 39.75895 3.740182 52 80 0 0.3909091 0 0 0 1 
i 18 39.87222 3.074557 71 80 0 0.6090909 0 0 0 1 
i 15 40.06263 3.771879 48 80 0 0.3909091 0 0 0 1 
i 2 40.55377 3.201342 67 80 0 0.6818182 0 0 0 1 
i 11 40.72579 3.771879 48 80 0 0.1727273 0 0 0 1 
i 2 42.15546 3.454914 57 80 0 0.6818182 0 0 0 1 
i 17 43.41647 3.740182 50 80 0 0.5363636 0 0 0 1 
i 10 45.63314 3.328128 62 80 0 0.1 0 0 0 1 
i 18 46.95163 3.169646 69 80 0 0.6090909 0 0 0 1 
i 2 47.78851 3.708486 50 80 0 0.6818182 0 0 0 1 
i 13 48.53683 3.169646 69 80 0 0.2454545 0 0 0 1 
i 18 49.23656 2.979467 74 80 0 0.6090909 0 0 0 1 
i 18 49.84456 3.011164 72 80 0 0.6090909 0 0 0 1 
i 11 50.42276 6.312324 53 80 0 0.1727273 0 0 0 1 
i 14 52.08193 3.454914 57 80 0 0.3181818 0 0 0 1 
i 10 52.09736 3.613396 53 80 0 0.1 0 0 0 1 
i 14 52.13814 3.296432 63 80 0 0.3181818 0 0 0 1 
i 2 52.17682 3.454914 57 80 0 0.6818182 0 0 0 1 
i 3 53.14345 3.48661 57 80 0 0.7545455 0 0 0 1 
i 16 53.22016 3.074557 69 80 0 0.4636364 0 0 0 1 
i 2 55.19612 2.947771 75 80 0 0.6818182 0 0 0 1 
i 15 56.19128 3.613396 53 80 0 0.3909091 0 0 0 1 
i 10 56.54189 3.137949 69 80 0 0.1 0 0 0 1 
i 11 57.08586 3.866968 46 80 0 0.1727273 0 0 0 1 
i 3 57.361 3.771879 50 80 0 0.7545455 0 0 0 1 
i 15 57.70125 4.02545 41 80 0 0.3909091 0 0 0 1 
i 18 58.10891 3.201342 67 80 0 0.6090909 0 0 0 1 
i 16 59.39085 2.947771 74 80 0 0.4636364 0 0 0 1 
i 11 59.89552 3.993754 41 80 0 0.1727273 0 0 0 1 
i 3 60.37206 3.201342 67 80 0 0.7545455 0 0 0 1 
i 10 60.69055 3.898664 46 80 0 0.1 0 0 0 1 
i 4 60.73725 3.5817 55 80 0 0.8272727 0 0 0 1 
i 18 61.20471 2.916074 77 80 0 0.6090909 0 0 0 1 
i 11 63.06254 3.708486 50 80 0 0.1727273 0 0 0 1 
i 18 63.50548 3.011164 72 80 0 0.6090909 0 0 0 1 
i 14 64.08369 3.264735 65 80 0 0.3181818 0 0 0 1 
i 4 64.09447 3.201342 69 80 0 0.8272727 0 0 0 1 
i 11 64.88253 3.5817 57 80 0 0.1727273 0 0 0 1 
i 4 65.492 3.550003 57 80 0 0.8272727 0 0 0 1 
i 17 66.02245 3.676789 53 80 0 0.5363636 0 0 0 1 
i 3 66.18559 2.852681 77 80 0 0.7545455 0 0 0 1 
i 13 66.28661 2.820985 81 80 0 0.2454545 0 0 0 1 
i 15 67.15498 4.499584 77 80 0 0.3909091 0 0 0 1 
i 14 67.38977 4.02545 41 80 0 0.3181818 0 0 0 1 
i 4 67.46626 2.916074 77 80 0 0.8272727 0 0 0 1 
i 16 68.03982 3.074557 69 80 0 0.4636364 0 0 0 1 
i 10 68.08886 3.835272 45 80 0 0.1 0 0 0 1 
i 18 68.36021 3.835272 45 80 0 0.6090909 0 0 0 1 
i 18 68.45234 3.011164 72 80 0 0.6090909 0 0 0 1 
i 13 69.93463 3.011164 72 80 0 0.2454545 0 0 0 1 
i 3 70.19689 3.454914 57 80 0 0.7545455 0 0 0 1 
i 10 70.56863 4.183933 36 80 0 0.1 0 0 0 1 
i 13 71.165 3.137949 69 80 0 0.2454545 0 0 0 1 
i 11 71.17452 3.645093 53 80 0 0.1727273 0 0 0 1 
i 4 72.72463 3.454914 57 80 0 0.8272727 0 0 0 1 
i 2 73.65195 3.201342 67 80 0 0.6818182 0 0 0 1 
i 4 73.95966 3.391521 60 80 0 0.8272727 0 0 0 1 
i 13 74.42923 3.011164 72 80 0 0.2454545 0 0 0 1 
i 16 74.46009 3.423218 60 80 0 0.4636364 0 0 0 1 
i 5 74.5964 3.613396 55 80 0 0.9 0 0 0 1 
i 2 75.01336 3.835272 45 80 0 0.6818182 0 0 0 1 
i 2 75.16594 2.947771 75 80 0 0.6818182 0 0 0 1 
i 18 75.52775 4.12054 39 80 0 0.6090909 0 0 0 1 
i 15 75.57 2.916074 75 80 0 0.3909091 0 0 0 1 
i 3 75.91828 3.962057 43 80 0 0.7545455 0 0 0 1 
i 14 77.02672 3.328128 63 80 0 0.3181818 0 0 0 1 
i 15 77.11738 3.296432 63 80 0 0.3909091 0 0 0 1 
i 11 77.63028 3.074557 69 80 0 0.1727273 0 0 0 1 
i 3 78.3038 4.088843 38 80 0 0.7545455 0 0 0 1 
i 18 78.36424 3.613396 53 80 0 0.6090909 0 0 0 1 
i 11 78.62566 3.708486 50 80 0 0.1727273 0 0 0 1 
i 16 78.96548 2.947771 74 80 0 0.4636364 0 0 0 1 
i 18 78.97879 3.893401 50 80 0 0.6090909 0 0 0 1 
i 4 79.49909 3.106253 69 80 0 0.8272727 0 0 0 1 
i 10 81.146 2.820985 81 80 0 0.1 0 0 0 1 
i 14 81.24385 3.645093 53 80 0 0.3181818 0 0 0 1 
i 3 81.39411 3.962057 45 80 0 0.7545455 0 0 0 1 
i 11 81.40087 3.296432 65 80 0 0.1727273 0 0 0 1 
i 4 82.57925 2.979467 74 80 0 0.8272727 0 0 0 1 
i 18 82.96958 2.916074 77 80 0 0.6090909 0 0 0 1 
i 3 83.14922 3.423218 60 80 0 0.7545455 0 0 0 1 
i 2 83.16486 3.359825 62 80 0 0.6818182 0 0 0 1 
i 11 83.43177 3.676789 53 80 0 0.1727273 0 0 0 1 
i 5 83.82844 2.947771 74 80 0 0.9 0 0 0 1 
i 5 84.55457 3.676789 53 80 0 0.9 0 0 0 1 
i 13 85.27713 4.12054 38 80 0 0.2454545 0 0 0 1 
i 16 86.01087 3.454914 57 80 0 0.4636364 0 0 0 1 
i 11 86.34118 3.898664 45 80 0 0.1727273 0 0 0 1 
i 15 87.15735 3.930361 45 80 0 0.3909091 0 0 0 1 
i 14 87.33549 2.725895 81 80 0 0.3181818 0 0 0 1 
i 15 87.37501 3.771879 48 80 0 0.3909091 0 0 0 1 
i 10 87.785 3.454914 57 80 0 0.1 0 0 0 1 
i 5 88.36384 4.057147 39 80 0 0.9 0 0 0 1 
i 2 88.9505 3.930361 45 80 0 0.6818182 0 0 0 1 
i 3 89.37401 3.740182 51 80 0 0.7545455 0 0 0 1 
i 5 89.83112 3.835272 45 80 0 0.9 0 0 0 1 
i 11 90.07478 5.36409 57 80 0 0.1727273 0 0 0 1 
i 11 90.73012 3.106253 69 80 0 0.1727273 0 0 0 1 
i 14 91.25698 3.550003 57 80 0 0.3181818 0 0 0 1 
i 2 91.30304 3.740182 51 80 0 0.6818182 0 0 0 1 
i 14 91.55812 3.676789 51 80 0 0.3181818 0 0 0 1 
i 17 91.71746 3.074557 69 80 0 0.5363636 0 0 0 1 
i 3 91.82948 4.12054 39 80 0 0.7545455 0 0 0 1 
i 4 91.83538 3.740182 51 80 0 0.8272727 0 0 0 1 
i 14 91.9979 3.011164 72 80 0 0.3181818 0 0 0 1 
i 10 92.41592 3.930361 45 80 0 0.1 0 0 0 1 
i 10 92.56955 2.757592 81 80 0 0.1 0 0 0 1 
i 2 92.8912 3.04286 72 80 0 0.6818182 0 0 0 1 
i 17 93.07084 3.676789 51 80 0 0.5363636 0 0 0 1 
i 2 93.91595 3.5817 55 80 0 0.6818182 0 0 0 1 
i 5 95.3137 3.771879 48 80 0 0.9 0 0 0 1 
i 4 95.67613 3.613396 55 80 0 0.8272727 0 0 0 1 
i 5 95.88895 3.264735 64 80 0 0.9 0 0 0 1 
i 18 96.73682 4.02545 40 80 0 0.6090909 0 0 0 1 
i 14 97.76071 2.916074 76 80 0 0.3181818 0 0 0 1 
i 4 97.9171 3.391521 60 80 0 0.8272727 0 0 0 1 
i 10 98.2136 4.088843 40 80 0 0.1 0 0 0 1 
i 4 98.66057 3.740182 52 80 0 0.8272727 0 0 0 1 
i 11 100.7236 3.328128 64 80 0 0.1727273 0 0 0 1 
i 10 100.9563 3.48661 59 80 0 0.1 0 0 0 1 
i 3 102.3916 3.613396 55 80 0 0.7545455 0 0 0 1 
i 5 102.6759 3.233039 67 80 0 0.9 0 0 0 1 
i 11 103.2184 3.106253 71 80 0 0.1727273 0 0 0 1 
i 15 104.1694 3.5817 55 80 0 0.3909091 0 0 0 1 
i 4 104.5504 3.48661 59 80 0 0.8272727 0 0 0 1 
i 14 105.2769 3.645093 52 80 0 0.3181818 0 0 0 1 
i 4 105.4534 3.898664 47 80 0 0.8272727 0 0 0 1 
i 2 105.8366 3.296432 64 80 0 0.6818182 0 0 0 1 
i 2 105.8824 3.645093 52 80 0 0.6818182 0 0 0 1 
i 14 106.1303 4.02545 40 80 0 0.3181818 0 0 0 1 
i 14 107.1062 3.423218 60 80 0 0.3181818 0 0 0 1 
i 3 107.3011 2.820985 79 80 0 0.7545455 0 0 0 1 
i 17 107.5348 3.771879 48 80 0 0.5363636 0 0 0 1 
i 4 108.0503 3.423218 60 80 0 0.8272727 0 0 0 1 
i 4 108.15 3.550003 55 80 0 0.8272727 0 0 0 1 
i 11 108.1946 3.423218 60 80 0 0.1727273 0 0 0 1 
i 14 108.4733 3.835272 47 80 0 0.3181818 0 0 0 1 
i 5 108.9193 3.518307 57 80 0 0.9 0 0 0 1 
i 2 108.945 3.391521 60 80 0 0.6818182 0 0 0 1 
i 5 109.3345 3.898664 45 80 0 0.9 0 0 0 1 
i 17 109.8305 3.613396 54 80 0 0.5363636 0 0 0 1 
i 11 110.366 3.740182 51 80 0 0.1727273 0 0 0 1 
i 11 110.6723 3.04286 72 80 0 0.1727273 0 0 0 1 
i 4 110.8428 3.898664 45 80 0 0.8272727 0 0 0 1 
i 2 110.8487 3.48661 57 80 0 0.6818182 0 0 0 1 
i 2 111.1769 3.645093 54 80 0 0.6818182 0 0 0 1 
i 4 111.1881 3.803575 48 80 0 0.8272727 0 0 0 1 
i 18 111.4612 4.02545 42 80 0 0.6090909 0 0 0 1 
i 14 111.5235 3.803575 48 80 0 0.3181818 0 0 0 1 
i 11 112.2551 2.789288 81 80 0 0.1727273 0 0 0 1 
i 3 112.2729 3.233039 66 80 0 0.7545455 0 0 0 1 
i 13 112.9477 3.233039 66 80 0 0.2454545 0 0 0 1 
i 10 113.5134 3.454914 57 80 0 0.1 0 0 0 1 
i 5 114.2146 3.454914 57 80 0 0.9 0 0 0 1 
i 3 114.5367 2.916074 75 80 0 0.7545455 0 0 0 1 
i 4 114.7486 3.328128 63 80 0 0.8272727 0 0 0 1 
i 14 114.8251 3.201342 66 80 0 0.3181818 0 0 0 1 
i 11 115.4031 3.423218 60 80 0 0.1727273 0 0 0 1 
i 15 116.2859 9.872194 51 80 0 0.3909091 0 0 0 1 
i 3 116.9448 3.740182 51 80 0 0.7545455 0 0 0 1 
i 3 117.2462 2.820985 78 80 0 0.7545455 0 0 0 1 
i 5 117.2694 3.233039 66 80 0 0.9 0 0 0 1 
i 13 117.4805 3.930361 45 80 0 0.2454545 0 0 0 1 
i 14 118.026 3.169646 69 80 0 0.3181818 0 0 0 1 
i 17 118.1792 3.771879 48 80 0 0.5363636 0 0 0 1 
i 2 119.2189 3.423218 60 80 0 0.6818182 0 0 0 1 
i 14 119.786 3.898664 47 80 0 0.3181818 0 0 0 1 
i 5 119.8903 3.201342 67 80 0 0.9 0 0 0 1 
i 13 120.0471 2.59911 87 80 0 0.2454545 0 0 0 1 
i 14 120.235 4.057147 39 80 0 0.3181818 0 0 0 1 
i 11 121.5888 3.137949 71 80 0 0.1727273 0 0 0 1 
i 11 121.9289 2.852681 78 80 0 0.1727273 0 0 0 1 
i 10 122.0332 2.789288 79 80 0 0.1 0 0 0 1 
i 16 122.335 3.708486 51 80 0 0.4636364 0 0 0 1 
i 14 123.5878 2.820985 79 80 0 0.3181818 0 0 0 1 
i 2 123.5963 3.328128 63 80 0 0.6818182 0 0 0 1 
i 14 123.979 2.567413 87 80 0 0.3181818 0 0 0 1 
i 18 124.169 3.898664 47 80 0 0.6090909 0 0 0 1 
i 3 125.0644 3.5817 55 80 0 0.7545455 0 0 0 1 
i 18 125.6164 3.708486 52 80 0 0.6090909 0 0 0 1 
i 5 125.6756 3.169646 67 80 0 0.9 0 0 0 1 
i 14 125.8565 3.106253 69 80 0 0.3181818 0 0 0 1 
i 18 125.892 3.930361 43 80 0 0.6090909 0 0 0 1 
i 13 125.9321 2.567413 88 80 0 0.2454545 0 0 0 1 
i 18 126.0192 3.233039 67 80 0 0.6090909 0 0 0 1 
i 17 126.1572 2.630806 84 80 0 0.5363636 0 0 0 1 
i 3 126.1711 3.074557 69 80 0 0.7545455 0 0 0 1 
i 17 126.3034 3.137949 69 80 0 0.5363636 0 0 0 1 
i 14 127.2187 2.535717 88 80 0 0.3181818 0 0 0 1 
i 3 127.5583 3.962057 43 80 0 0.7545455 0 0 0 1 
i 14 128.3136 5.418403 60 80 0 0.3181818 0 0 0 1 
i 13 129.3046 3.930361 43 80 0 0.2454545 0 0 0 1 
i 10 129.6993 2.694199 81 80 0 0.1 0 0 0 1 
i 2 130.7315 2.820985 78 80 0 0.6818182 0 0 0 1 
i 5 130.8942 6.622586 63 80 0 0.9 0 0 0 1 
i 14 131.1336 3.930361 45 80 0 0.3181818 0 0 0 1 
i 3 131.4504 3.550003 57 80 0 0.7545455 0 0 0 1 
i 4 131.462 2.59911 87 80 0 0.8272727 0 0 0 1 
i 16 131.4633 3.296432 63 80 0 0.4636364 0 0 0 1 
i 10 132.1151 2.852681 78 80 0 0.1 0 0 0 1 
i 11 132.7934 3.296432 63 80 0 0.1727273 0 0 0 1 
i 14 133.087 3.676789 51 80 0 0.3181818 0 0 0 1 
i 14 133.375 3.169646 69 80 0 0.3181818 0 0 0 1 
i 5 133.799 3.740182 51 80 0 0.9 0 0 0 1 
i 4 134.6219 3.423218 60 80 0 0.8272727 0 0 0 1 
i 2 135.0688 2.757592 81 80 0 0.6818182 0 0 0 1 
i 5 135.0862 2.757592 81 80 0 0.9 0 0 0 1 
i 10 135.1293 3.328128 64 80 0 0.1 0 0 0 1 
i 14 135.1821 4.02545 40 80 0 0.3181818 0 0 0 1 
i 3 136.683 2.820985 79 80 0 0.7545455 0 0 0 1 
i 17 136.7762 2.757592 81 80 0 0.5363636 0 0 0 1 
i 13 136.9486 3.518307 57 80 0 0.2454545 0 0 0 1 
i 3 137.0556 3.803575 48 80 0 0.7545455 0 0 0 1 
i 4 137.3364 3.04286 72 80 0 0.8272727 0 0 0 1 
i 2 137.5239 4.279022 33 80 0 0.6818182 0 0 0 1 
i 10 137.6146 4.02545 40 80 0 0.1 0 0 0 1 
i 18 137.8777 2.59911 88 80 0 0.6090909 0 0 0 1 
i 11 137.9372 2.820985 79 80 0 0.1727273 0 0 0 1 
i 18 137.9561 3.740182 52 80 0 0.6090909 0 0 0 1 
i 4 138.0433 3.454914 57 80 0 0.8272727 0 0 0 1 
i 2 138.0603 3.391521 60 80 0 0.6818182 0 0 0 1 
i 4 138.7331 2.50402 88 80 0 0.8272727 0 0 0 1 
i 5 139.0163 4.215629 33 80 0 0.9 0 0 0 1 
i 14 139.0971 3.962057 43 80 0 0.3181818 0 0 0 1 
i 11 139.1307 4.247325 33 80 0 0.1727273 0 0 0 1 
i 13 139.2689 3.740182 52 80 0 0.2454545 0 0 0 1 
i 11 140.2803 3.485565 61 80 0 0.1727273 0 0 0 1 
i 2 140.2904 3.423218 61 80 0 0.6818182 0 0 0 1 
i 2 140.3295 3.328128 63 80 0 0.6818182 0 0 0 1 
i 4 140.341 4.183933 37 80 0 0.8272727 0 0 0 1 
i 11 141.0937 3.835272 46 80 0 0.1727273 0 0 0 1 
i 14 141.2609 3.866968 46 80 0 0.3181818 0 0 0 1 
i 17 141.6459 2.535717 87 80 0 0.5363636 0 0 0 1 
i 5 141.9388 2.916074 75 80 0 0.9 0 0 0 1 
i 14 142.8465 2.820985 78 80 0 0.3181818 0 0 0 1 
i 13 143.1755 3.423218 61 80 0 0.2454545 0 0 0 1 
i 13 143.3055 4.152236 37 80 0 0.2454545 0 0 0 1 
i 15 143.7518 3.106253 70 80 0 0.3909091 0 0 0 1 
i 4 143.7584 3.5817 54 80 0 0.8272727 0 0 0 1 
i 13 143.9074 2.916074 75 80 0 0.2454545 0 0 0 1 
i 13 144.098 4.057147 39 80 0 0.2454545 0 0 0 1 
i 13 144.162 3.169646 70 80 0 0.2454545 0 0 0 1 
i 2 144.3271 4.098452 66 80 0 0.6818182 0 0 0 1 
i 3 144.4494 3.106253 70 80 0 0.7545455 0 0 0 1 
i 14 144.8119 3.233039 66 80 0 0.3181818 0 0 0 1 
i 14 145.7521 3.676789 51 80 0 0.3181818 0 0 0 1 
i 14 146.209 3.48661 57 80 0 0.3181818 0 0 0 1 
i 10 147.4508 3.423218 60 80 0 0.1 0 0 0 1 
i 3 147.5315 4.374111 29 80 0 0.7545455 0 0 0 1 
i 13 147.6196 2.472324 89 80 0 0.2454545 0 0 0 1 
i 13 147.7614 3.137949 69 80 0 0.2454545 0 0 0 1 
i 14 147.8278 3.074557 69 80 0 0.3181818 0 0 0 1 
i 14 148.0698 2.662503 84 80 0 0.3181818 0 0 0 1 
i 4 148.8667 2.979467 75 80 0 0.8272727 0 0 0 1 
i 15 149.0265 3.391521 60 80 0 0.3909091 0 0 0 1 
i 2 149.2459 4.152236 36 80 0 0.6818182 0 0 0 1 
i 15 149.319 3.5817 57 80 0 0.3909091 0 0 0 1 
i 2 149.3361 3.169646 69 80 0 0.6818182 0 0 0 1 
i 17 149.4717 2.440627 93 80 0 0.5363636 0 0 0 1 
i 14 149.4956 3.835272 45 80 0 0.3181818 0 0 0 1 
i 2 149.5218 2.820985 81 80 0 0.6818182 0 0 0 1 
i 3 149.5398 3.04286 72 80 0 0.7545455 0 0 0 1 
i 11 150.0142 3.106253 69 80 0 0.1727273 0 0 0 1 
i 5 150.248 3.233039 65 80 0 0.9 0 0 0 1 
i 18 150.5259 3.011164 73 80 0 0.6090909 0 0 0 1 
i 13 151.0935 2.916074 77 80 0 0.2454545 0 0 0 1 
i 4 151.113 3.359825 61 80 0 0.8272727 0 0 0 1 
i 3 151.151 3.137949 69 80 0 0.7545455 0 0 0 1 
i 2 151.1971 2.852681 77 80 0 0.6818182 0 0 0 1 
i 13 152.0566 2.50402 89 80 0 0.2454545 0 0 0 1 
i 4 152.2789 2.694199 82 80 0 0.8272727 0 0 0 1 
i 14 152.4027 3.5817 57 80 0 0.3181818 0 0 0 1 
i 2 152.5373 3.803575 49 80 0 0.6818182 0 0 0 1 
i 11 152.8047 3.613396 53 80 0 0.1727273 0 0 0 1 
i 5 154.0976 2.947771 77 80 0 0.9 0 0 0 1 
i 16 154.2014 2.535717 89 80 0 0.4636364 0 0 0 1 
i 18 154.3214 3.04286 73 80 0 0.6090909 0 0 0 1 
i 10 154.4901 3.264735 65 80 0 0.1 0 0 0 1 
i 18 154.552 2.630806 85 80 0 0.6090909 0 0 0 1 
i 3 155.0892 4.247325 34 80 0 0.7545455 0 0 0 1 
i 13 155.3159 3.391521 61 80 0 0.2454545 0 0 0 1 
i 2 155.3694 3.359825 61 80 0 0.6818182 0 0 0 1 
i 10 155.43 2.630806 85 80 0 0.1 0 0 0 1 
i 4 155.4563 3.137949 69 80 0 0.8272727 0 0 0 1 
i 17 156.0761 3.106253 69 80 0 0.5363636 0 0 0 1 
i 11 156.3288 2.662503 84 80 0 0.1727273 0 0 0 1 
i 14 156.3375 3.328128 65 80 0 0.3181818 0 0 0 1 
i 13 156.5602 2.725895 81 80 0 0.2454545 0 0 0 1 
i 15 156.6501 2.440627 93 80 0 0.3909091 0 0 0 1 
i 3 157.1803 3.423218 60 80 0 0.7545455 0 0 0 1 
i 4 157.4347 3.676789 53 80 0 0.8272727 0 0 0 1 
i 11 157.8498 2.884378 77 80 0 0.1727273 0 0 0 1 
i 14 157.913 3.201342 69 80 0 0.3181818 0 0 0 1 
i 2 158.0466 3.676789 53 80 0 0.6818182 0 0 0 1 
i 5 158.1209 2.59911 85 80 0 0.9 0 0 0 1 
i 2 158.1588 3.328128 65 80 0 0.6818182 0 0 0 1 
i 11 158.2338 4.152236 37 80 0 0.1727273 0 0 0 1 
i 2 159.055 4.02545 41 80 0 0.6818182 0 0 0 1 
i 5 159.2317 3.423218 60 80 0 0.9 0 0 0 1 
i 16 159.8471 2.408931 93 80 0 0.4636364 0 0 0 1 
i 4 159.913 2.694199 81 80 0 0.8272727 0 0 0 1 
i 18 159.9902 2.662503 84 80 0 0.6090909 0 0 0 1 
i 2 160.4498 4.215629 33 80 0 0.6818182 0 0 0 1 
i 18 160.4642 3.296432 65 80 0 0.6090909 0 0 0 1 
i 11 160.5018 3.740182 49 80 0 0.1727273 0 0 0 1 
i 13 160.5187 4.183933 36 80 0 0.2454545 0 0 0 1 
i 3 160.8404 4.12054 37 80 0 0.7545455 0 0 0 1 
i 2 160.9469 2.947771 75 80 0 0.6818182 0 0 0 1 
i 2 161.613 4.215629 34 80 0 0.6818182 0 0 0 1 
i 4 161.8193 3.5817 54 80 0 0.8272727 0 0 0 1 
i 14 161.8791 4.247325 34 80 0 0.3181818 0 0 0 1 
i 17 162.0701 2.345538 94 80 0 0.5363636 0 0 0 1 
i 11 162.5929 3.106253 70 80 0 0.1727273 0 0 0 1 
i 10 162.7874 3.771879 49 80 0 0.1 0 0 0 1 
i 2 163.0124 4.02545 42 80 0 0.6818182 0 0 0 1 
i 14 163.1549 3.454914 58 80 0 0.3181818 0 0 0 1 
i 11 163.3609 3.930361 46 80 0 0.1727273 0 0 0 1 
i 5 163.4603 3.993754 42 80 0 0.9 0 0 0 1 
i 10 163.5277 3.074557 70 80 0 0.1 0 0 0 1 
i 15 164.7673 4.12054 37 80 0 0.3909091 0 0 0 1 
i 2 165.1877 3.740182 49 80 0 0.6818182 0 0 0 1 
i 3 165.2299 2.916074 75 80 0 0.7545455 0 0 0 1 
i 17 165.3143 3.328128 63 80 0 0.5363636 0 0 0 1 
i 14 165.392 3.930361 46 80 0 0.3181818 0 0 0 1 
i 4 165.959 2.408931 93 80 0 0.8272727 0 0 0 1 
i 5 165.9873 2.725895 82 80 0 0.9 0 0 0 1 
i 3 166.3388 3.359825 61 80 0 0.7545455 0 0 0 1 
i 4 166.8158 4.215629 34 80 0 0.8272727 0 0 0 1 
i 11 167.1598 4.088843 41 80 0 0.1727273 0 0 0 1 
i 10 167.2258 3.48661 58 80 0 0.1 0 0 0 1 
i 15 167.4546 3.5817 57 80 0 0.3909091 0 0 0 1 
i 5 167.5407 3.740182 49 80 0 0.9 0 0 0 1 
i 13 167.5926 2.916074 77 80 0 0.2454545 0 0 0 1 
i 11 168.088 3.296432 65 80 0 0.1727273 0 0 0 1 
i 4 168.2689 3.359825 61 80 0 0.8272727 0 0 0 1 
i 18 168.6421 3.550003 57 80 0 0.6090909 0 0 0 1 
i 11 168.8156 3.722447 53 80 0 0.1727273 0 0 0 1 
i 11 169.005 3.359825 61 80 0 0.1727273 0 0 0 1 
i 4 169.1612 3.898664 45 80 0 0.8272727 0 0 0 1 
i 13 169.4866 3.740182 49 80 0 0.2454545 0 0 0 1 
i 10 169.7645 4.12054 37 80 0 0.1 0 0 0 1 
i 10 169.8311 2.694199 82 80 0 0.1 0 0 0 1 
i 14 169.8596 3.328128 65 80 0 0.3181818 0 0 0 1 
i 14 170.0075 3.962057 45 80 0 0.3181818 0 0 0 1 
i 2 170.0437 3.201342 69 80 0 0.6818182 0 0 0 1 
i 11 170.3402 3.169646 69 80 0 0.1727273 0 0 0 1 
i 17 170.3875 3.613396 53 80 0 0.5363636 0 0 0 1 
i 4 170.4217 2.962996 77 80 0 0.8272727 0 0 0 1 
i 3 170.5361 2.852681 77 80 0 0.7545455 0 0 0 1 
i 17 170.7267 4.437504 29 80 0 0.5363636 0 0 0 1 
i 2 172.3491 3.613396 54 80 0 0.6818182 0 0 0 1 
i 4 172.392 2.535717 87 80 0 0.8272727 0 0 0 1 
i 4 172.6044 3.359825 63 80 0 0.8272727 0 0 0 1 
i 16 173.0547 3.391521 60 80 0 0.4636364 0 0 0 1 
i 18 173.3728 3.454914 58 80 0 0.6090909 0 0 0 1 
i 4 174.0237 3.550003 58 80 0 0.8272727 0 0 0 1 
i 11 174.1577 3.011164 72 80 0 0.1727273 0 0 0 1 
i 15 174.1596 3.48661 58 80 0 0.3909091 0 0 0 1 
i 14 174.3136 3.918588 58 80 0 0.3181818 0 0 0 1 
i 14 175.1868 3.04286 72 80 0 0.3181818 0 0 0 1 
i 14 175.6154 2.947771 75 80 0 0.3181818 0 0 0 1 
i 11 176.0637 3.978872 78 80 0 0.1727273 0 0 0 1 
i 17 176.1123 3.676789 51 80 0 0.5363636 0 0 0 1 
i 4 176.1649 3.233039 66 80 0 0.8272727 0 0 0 1 
i 15 176.5535 2.567413 87 80 0 0.3909091 0 0 0 1 
i 13 176.6157 4.247325 34 80 0 0.2454545 0 0 0 1 
i 15 176.9956 2.884378 78 80 0 0.3909091 0 0 0 1 
i 11 177.9293 2.408931 94 80 0 0.1727273 0 0 0 1 
i 13 178.0031 3.391521 61 80 0 0.2454545 0 0 0 1 
i 15 178.5267 2.345538 94 80 0 0.3909091 0 0 0 1 
i 15 178.7355 3.708486 51 80 0 0.3909091 0 0 0 1 
i 13 179.0191 2.59911 85 80 0 0.2454545 0 0 0 1 
i 2 179.0582 2.789288 82 80 0 0.6818182 0 0 0 1 
i 2 179.1037 2.947771 75 80 0 0.6818182 0 0 0 1 
i 10 179.4467 3.04286 73 80 0 0.1 0 0 0 1 
i 11 179.456 2.725895 82 80 0 0.1727273 0 0 0 1 
i 2 179.8759 3.645093 54 80 0 0.6818182 0 0 0 1 
i 17 180.0367 2.916074 75 80 0 0.5363636 0 0 0 1 
i 18 180.0617 3.708486 51 80 0 0.6090909 0 0 0 1 
i 3 180.8875 3.04286 73 80 0 0.7545455 0 0 0 1 
i 4 181.0038 3.106253 70 80 0 0.8272727 0 0 0 1 
i 2 181.2757 2.440627 90 80 0 0.6818182 0 0 0 1 
i 11 181.326 2.916074 75 80 0 0.1727273 0 0 0 1 
i 15 181.4429 2.947771 75 80 0 0.3909091 0 0 0 1 
i 4 181.896 3.5817 57 80 0 0.8272727 0 0 0 1 
i 16 182.7676 3.771879 49 80 0 0.4636364 0 0 0 1 
i 16 183.3563 2.662503 85 80 0 0.4636364 0 0 0 1 
i 15 183.4694 2.694199 82 80 0 0.3909091 0 0 0 1 
i 18 183.7181 3.708486 53 80 0 0.6090909 0 0 0 1 
i 15 184.0565 2.820985 81 80 0 0.3909091 0 0 0 1 
i 4 184.0664 3.04286 73 80 0 0.8272727 0 0 0 1 
i 16 184.5753 2.282145 97 80 0 0.4636364 0 0 0 1 
i 5 184.7306 4.342415 33 80 0 0.9 0 0 0 1 
i 5 185.2118 2.282145 97 80 0 0.9 0 0 0 1 
i 4 185.5389 2.947771 77 80 0 0.8272727 0 0 0 1 
i 15 185.8238 2.852681 77 80 0 0.3909091 0 0 0 1 
i 10 185.8703 3.201342 69 80 0 0.1 0 0 0 1 
i 14 186.1617 3.5817 57 80 0 0.3181818 0 0 0 1 
i 14 186.7361 3.233039 65 80 0 0.3181818 0 0 0 1 
i 18 186.7482 2.662503 84 80 0 0.6090909 0 0 0 1 
i 11 186.7575 3.740182 52 80 0 0.1727273 0 0 0 1 
i 3 187.021 4.02545 41 80 0 0.7545455 0 0 0 1 
i 16 187.0707 3.296432 64 80 0 0.4636364 0 0 0 1 
i 14 187.3414 4.057147 40 80 0 0.3181818 0 0 0 1 
i 16 187.3807 4.284956 40 80 0 0.4636364 0 0 0 1 
i 17 187.4813 4.437504 28 80 0 0.5363636 0 0 0 1 
i 4 187.6066 5.016709 76 80 0 0.8272727 0 0 0 1 
i 10 187.8049 4.437504 28 80 0 0.1 0 0 0 1 
i 15 188.2926 4.400721 88 80 0 0.3909091 0 0 0 1 
i 4 188.531 3.898664 45 80 0 0.8272727 0 0 0 1 
i 10 189.1324 2.725895 81 80 0 0.1 0 0 0 1 
i 14 189.2711 3.866968 45 80 0 0.3181818 0 0 0 1 
i 5 189.3759 3.423218 60 80 0 0.9 0 0 0 1 
i 4 189.4729 3.5817 57 80 0 0.8272727 0 0 0 1 
i 11 189.5156 3.074557 69 80 0 0.1727273 0 0 0 1 
i 14 189.5469 3.423218 60 80 0 0.3181818 0 0 0 1 
i 13 189.9416 3.011164 72 80 0 0.2454545 0 0 0 1 
i 16 189.9522 2.757592 81 80 0 0.4636364 0 0 0 1 
i 10 190.4934 3.5817 57 80 0 0.1 0 0 0 1 
i 17 190.653 3.83024 57 80 0 0.5363636 0 0 0 1 
i 15 190.6623 3.48661 57 80 0 0.3909091 0 0 0 1 
i 16 190.8696 3.48661 57 80 0 0.4636364 0 0 0 1 
i 4 191.4493 4.342415 33 80 0 0.8272727 0 0 0 1 
i 14 191.6737 3.771879 48 80 0 0.3181818 0 0 0 1 
i 14 191.795 4.183933 36 80 0 0.3181818 0 0 0 1 
i 4 192.1145 2.852681 77 80 0 0.8272727 0 0 0 1 
i 13 192.1849 3.645093 53 80 0 0.2454545 0 0 0 1 
i 4 192.5121 3.328128 64 80 0 0.8272727 0 0 0 1 
i 13 193.1589 3.106253 69 80 0 0.2454545 0 0 0 1 
i 18 193.2211 2.535717 88 80 0 0.6090909 0 0 0 1 
i 4 193.373 3.550003 57 80 0 0.8272727 0 0 0 1 
i 15 193.6104 4.469201 28 80 0 0.3909091 0 0 0 1 
i 16 193.7369 3.074557 69 80 0 0.4636364 0 0 0 1 
i 10 194.541 3.04286 72 80 0 0.1 0 0 0 1 
i 5 194.6368 4.310718 33 80 0 0.9 0 0 0 1 
i 2 194.8008 3.803575 48 80 0 0.6818182 0 0 0 1 
i 17 194.8082 3.5817 57 80 0 0.5363636 0 0 0 1 
i 14 195.0296 3.233039 65 80 0 0.3181818 0 0 0 1 
i 14 195.0766 2.377234 93 80 0 0.3181818 0 0 0 1 
i 4 195.1431 2.979467 76 80 0 0.8272727 0 0 0 1 
i 2 195.2372 4.183933 36 80 0 0.6818182 0 0 0 1 
i 14 195.3714 3.740182 52 80 0 0.3181818 0 0 0 1 
i 18 195.4266 4.12054 40 80 0 0.6090909 0 0 0 1 
i 10 195.621 4.247325 33 80 0 0.1 0 0 0 1 
i 5 195.7858 4.02545 41 80 0 0.9 0 0 0 1 
i 13 195.7909 4.215629 33 80 0 0.2454545 0 0 0 1 
i 11 195.8046 4.02545 41 80 0 0.1727273 0 0 0 1 
i 13 196.0138 3.930361 45 80 0 0.2454545 0 0 0 1 
i 3 196.5198 3.011164 72 80 0 0.7545455 0 0 0 1 
i 18 196.5384 4.342415 33 80 0 0.6090909 0 0 0 1 
i 2 196.5491 3.550003 57 80 0 0.6818182 0 0 0 1 
i 13 196.8059 2.567413 88 80 0 0.2454545 0 0 0 1 
i 11 196.9276 3.898664 45 80 0 0.1727273 0 0 0 1 
i 5 197.3254 4.12054 40 80 0 0.9 0 0 0 1 
i 15 197.6381 4.374111 31 80 0 0.3909091 0 0 0 1 
i 11 197.9811 6.640266 43 80 0 0.1727273 0 0 0 1 
i 13 199.1136 2.662503 84 80 0 0.2454545 0 0 0 1 
i 14 199.2971 3.708486 52 80 0 0.3181818 0 0 0 1 
i 10 199.322 2.472324 91 80 0 0.1 0 0 0 1 
i 18 199.7622 3.423218 60 80 0 0.6090909 0 0 0 1 
i 17 199.7671 2.757592 81 80 0 0.5363636 0 0 0 1 
i 11 200.6737 3.48661 57 80 0 0.1727273 0 0 0 1 
i 2 200.9089 2.757592 81 80 0 0.6818182 0 0 0 1 
i 18 201.3992 2.630806 84 80 0 0.6090909 0 0 0 1 
i 11 201.4554 7.776804 40 80 0 0.1727273 0 0 0 1 
i 4 201.5193 3.454914 57 80 0 0.8272727 0 0 0 1 
i 10 201.6815 3.04286 72 80 0 0.1 0 0 0 1 
i 18 202.3616 2.884378 76 80 0 0.6090909 0 0 0 1 
i 14 202.7881 2.979467 76 80 0 0.3181818 0 0 0 1 
i 10 202.8542 4.762573 40 80 0 0.1 0 0 0 1 
i 13 202.9601 3.328128 64 80 0 0.2454545 0 0 0 1 
i 15 203.0831 3.613396 55 80 0 0.3909091 0 0 0 1 
i 11 203.394 2.725895 81 80 0 0.1727273 0 0 0 1 
i 10 203.8361 4.405808 28 80 0 0.1 0 0 0 1 
i 18 203.9056 2.725895 81 80 0 0.6090909 0 0 0 1 
i 11 204.1233 3.676789 52 80 0 0.1727273 0 0 0 1 
i 5 204.5309 2.789288 79 80 0 0.9 0 0 0 1 
i 16 204.5698 4.247325 33 80 0 0.4636364 0 0 0 1 
i 5 204.9623 2.884378 76 80 0 0.9 0 0 0 1 
i 10 205.2814 3.803575 48 80 0 0.1 0 0 0 1 
i 14 205.6155 4.02545 40 80 0 0.3181818 0 0 0 1 
i 11 205.8473 3.04286 72 80 0 0.1727273 0 0 0 1 
i 11 206.2573 3.454914 57 80 0 0.1727273 0 0 0 1 
i 14 206.2812 4.215629 33 80 0 0.3181818 0 0 0 1 
i 10 206.2907 3.137949 69 80 0 0.1 0 0 0 1 
i 2 207.1421 2.789288 79 80 0 0.6818182 0 0 0 1 
i 2 207.459 3.708486 50 80 0 0.6818182 0 0 0 1 
i 11 207.4805 3.328128 62 80 0 0.1727273 0 0 0 1 
i 5 207.9964 3.106253 70 80 0 0.9 0 0 0 1 
i 3 208.0126 5.114065 53 80 0 0.7545455 0 0 0 1 
i 18 208.2039 3.264735 65 80 0 0.6090909 0 0 0 1 
i 11 208.3992 4.215629 34 80 0 0.1727273 0 0 0 1 
i 14 208.8214 2.789288 81 80 0 0.3181818 0 0 0 1 
i 4 209.0693 3.454914 58 80 0 0.8272727 0 0 0 1 
i 3 209.7189 3.835272 46 80 0 0.7545455 0 0 0 1 
i 4 209.9586 3.676789 53 80 0 0.8272727 0 0 0 1 
i 15 210.0313 3.201342 69 80 0 0.3909091 0 0 0 1 
i 4 210.1262 4.12054 38 80 0 0.8272727 0 0 0 1 
i 16 210.1336 3.613396 53 80 0 0.4636364 0 0 0 1 
i 3 210.5884 3.48661 58 80 0 0.7545455 0 0 0 1 
i 5 210.6245 2.567413 86 80 0 0.9 0 0 0 1 
i 11 211.3276 4.02545 41 80 0 0.1727273 0 0 0 1 
i 3 211.3631 2.884378 77 80 0 0.7545455 0 0 0 1 
i 11 211.7346 3.48661 58 80 0 0.1727273 0 0 0 1 
i 17 211.823 4.532594 26 80 0 0.5363636 0 0 0 1 
i 17 211.9576 3.359825 62 80 0 0.5363636 0 0 0 1 
i 17 212.3276 2.567413 86 80 0 0.5363636 0 0 0 1 
i 4 212.353 2.567413 86 80 0 0.8272727 0 0 0 1 
i 17 212.3957 3.296432 65 80 0 0.5363636 0 0 0 1 
i 14 212.4111 3.518307 57 80 0 0.3181818 0 0 0 1 
i 14 212.5041 4.247325 34 80 0 0.3181818 0 0 0 1 
i 3 212.8215 2.50402 88 80 0 0.7545455 0 0 0 1 
i 13 212.8691 3.423218 60 80 0 0.2454545 0 0 0 1 
i 18 213.3306 4.152236 36 80 0 0.6090909 0 0 0 1 
i 5 213.356 3.962057 43 80 0 0.9 0 0 0 1 
i 2 214.0819 3.676789 52 80 0 0.6818182 0 0 0 1 
i 16 214.1804 4.183933 36 80 0 0.4636364 0 0 0 1 
i 17 214.2765 2.947771 76 80 0 0.5363636 0 0 0 1 
i 5 214.39 3.391521 60 80 0 0.9 0 0 0 1 
i 15 215.107 2.567413 88 80 0 0.3909091 0 0 0 1 
i 11 215.3497 3.771879 48 80 0 0.1727273 0 0 0 1 
i 11 215.9858 4.532594 24 80 0 0.1727273 0 0 0 1 
i 4 216.1491 2.757592 82 80 0 0.8272727 0 0 0 1 
i 15 216.2882 3.866968 46 80 0 0.3909091 0 0 0 1 
i 15 216.5223 3.201342 67 80 0 0.3909091 0 0 0 1 
i 13 217.2292 2.789288 79 80 0 0.2454545 0 0 0 1 
i 4 217.5044 3.011164 72 80 0 0.8272727 0 0 0 1 
i 15 217.6086 4.057147 40 80 0 0.3909091 0 0 0 1 
i 14 217.8607 3.676789 52 80 0 0.3181818 0 0 0 1 
i 11 217.8696 4.452854 64 80 0 0.1727273 0 0 0 1 
i 3 217.8844 3.962057 43 80 0 0.7545455 0 0 0 1 
i 16 217.9564 3.233039 67 80 0 0.4636364 0 0 0 1 
i 4 218.0196 2.916074 76 80 0 0.8272727 0 0 0 1 
i 4 218.1139 3.359825 62 80 0 0.8272727 0 0 0 1 
i 14 218.302 4.374111 31 80 0 0.3181818 0 0 0 1 
i 5 218.3375 4.183933 38 80 0 0.9 0 0 0 1 
i 14 218.8155 3.962057 43 80 0 0.3181818 0 0 0 1 
i 11 219.1238 4.183933 38 80 0 0.1727273 0 0 0 1 
i 2 219.1526 3.04286 74 80 0 0.6818182 0 0 0 1 
i 18 219.478 4.088843 38 80 0 0.6090909 0 0 0 1 
i 11 219.5404 3.866968 46 80 0 0.1727273 0 0 0 1 
i 18 219.7464 2.535717 88 80 0 0.6090909 0 0 0 1 
i 10 219.7851 2.630806 86 80 0 0.1 0 0 0 1 
i 18 219.8117 3.518307 58 80 0 0.6090909 0 0 0 1 
i 11 220.2445 2.725895 82 80 0 0.1727273 0 0 0 1 
i 14 220.257 3.296432 64 80 0 0.3181818 0 0 0 1 
i 18 220.2711 3.328128 62 80 0 0.6090909 0 0 0 1 
i 15 220.3276 3.518307 58 80 0 0.3909091 0 0 0 1 
i 17 220.5093 3.930361 43 80 0 0.5363636 0 0 0 1 
i 13 221.2479 3.328128 62 80 0 0.2454545 0 0 0 1 
i 17 221.5091 3.391521 62 80 0 0.5363636 0 0 0 1 
i 10 221.7078 4.057147 40 80 0 0.1 0 0 0 1 
i 15 221.7492 3.423218 62 80 0 0.3909091 0 0 0 1 
i 10 221.891 3.296432 64 80 0 0.1 0 0 0 1 
i 5 222.01 4.057147 40 80 0 0.9 0 0 0 1 
i 11 222.0273 3.328128 62 80 0 0.1727273 0 0 0 1 
i 5 222.7327 3.233039 67 80 0 0.9 0 0 0 1 
i 14 223.1461 4.152236 36 80 0 0.3181818 0 0 0 1 
i 5 223.197 3.106253 69 80 0 0.9 0 0 0 1 
i 17 223.4866 2.694199 81 80 0 0.5363636 0 0 0 1 
i 4 223.5796 2.535717 88 80 0 0.8272727 0 0 0 1 
i 10 223.6664 3.423218 60 80 0 0.1 0 0 0 1 
i 18 224.3492 2.630806 84 80 0 0.6090909 0 0 0 1 
i 15 225.2814 3.454914 57 80 0 0.3909091 0 0 0 1 
i 4 225.3512 3.676789 52 80 0 0.8272727 0 0 0 1 
i 18 225.9968 2.535717 88 80 0 0.6090909 0 0 0 1 
i 11 226.3865 3.48661 57 80 0 0.1727273 0 0 0 1 
i 16 226.5758 3.930361 43 80 0 0.4636364 0 0 0 1 
i 10 226.5965 3.011164 72 80 0 0.1 0 0 0 1 
i 5 226.6147 4.088843 40 80 0 0.9 0 0 0 1 
i 11 227.1707 4.271246 45 80 0 0.1727273 0 0 0 1 
i 14 227.3571 3.296432 64 80 0 0.3181818 0 0 0 1 
i 11 227.7724 4.057147 40 80 0 0.1727273 0 0 0 1 
i 16 228.0378 3.518307 57 80 0 0.4636364 0 0 0 1 
i 16 228.2384 4.215629 34 80 0 0.4636364 0 0 0 1 
i 4 228.3941 4.057147 40 80 0 0.8272727 0 0 0 1 
i 5 229.3474 2.757592 82 80 0 0.9 0 0 0 1 
i 2 229.6177 2.662503 84 80 0 0.6818182 0 0 0 1 
i 5 229.7929 4.215629 34 80 0 0.9 0 0 0 1 
i 15 229.8813 6.216938 34 80 0 0.3909091 0 0 0 1 
i 14 230.3648 3.962057 43 80 0 0.3181818 0 0 0 1 
i 17 230.6163 3.740182 52 80 0 0.5363636 0 0 0 1 
i 5 230.6953 3.930361 43 80 0 0.9 0 0 0 1 
i 16 230.768 3.740182 52 80 0 0.4636364 0 0 0 1 
i 2 231.0242 5.544504 40 80 0 0.6818182 0 0 0 1 
i 13 231.2329 3.074557 70 80 0 0.2454545 0 0 0 1 
i 3 231.8526 4.437504 28 80 0 0.7545455 0 0 0 1 
i 2 232.3562 2.884378 76 80 0 0.6818182 0 0 0 1 
i 13 232.3591 3.803575 48 80 0 0.2454545 0 0 0 1 
i 14 232.55 3.48661 58 80 0 0.3181818 0 0 0 1 
i 14 232.6863 4.310718 31 80 0 0.3181818 0 0 0 1 
i 17 232.7258 2.662503 84 80 0 0.5363636 0 0 0 1 
i 10 233.174 3.391521 60 80 0 0.1 0 0 0 1 
i 11 233.3843 2.852681 80 80 0 0.1727273 0 0 0 1 
i 5 233.5168 4.469201 27 80 0 0.9 0 0 0 1 
i 15 233.523 4.459299 39 80 0 0.3909091 0 0 0 1 
i 4 233.811 4.152236 39 80 0 0.8272727 0 0 0 1 
i 11 233.8349 3.898664 44 80 0 0.1727273 0 0 0 1 
i 3 233.8788 3.993754 44 80 0 0.7545455 0 0 0 1 
i 5 233.9668 4.12054 39 80 0 0.9 0 0 0 1 
i 13 234.2814 3.137949 68 80 0 0.2454545 0 0 0 1 
i 10 234.3271 2.947771 75 80 0 0.1 0 0 0 1 
i 16 234.5703 4.56429 27 80 0 0.4636364 0 0 0 1 
i 18 234.7349 3.645093 52 80 0 0.6090909 0 0 0 1 
i 5 234.8666 4.057147 40 80 0 0.9 0 0 0 1 
i 2 234.9784 3.074557 71 80 0 0.6818182 0 0 0 1 
i 13 235.2051 3.106253 71 80 0 0.2454545 0 0 0 1 
i 11 235.3053 3.423218 63 80 0 0.1727273 0 0 0 1 
i 2 235.3537 3.5817 56 80 0 0.6818182 0 0 0 1 
i 2 235.4226 4.310718 32 80 0 0.6818182 0 0 0 1 
i 10 235.9199 3.264735 64 80 0 0.1 0 0 0 1 
i 11 236.1768 2.662503 87 80 0 0.1727273 0 0 0 1 
i 13 236.4249 2.59911 87 80 0 0.2454545 0 0 0 1 
i 10 236.4288 3.391521 63 80 0 0.1 0 0 0 1 
i 10 236.6813 4.405808 28 80 0 0.1 0 0 0 1 
i 16 236.7597 2.694199 83 80 0 0.4636364 0 0 0 1 
i 18 236.8641 2.884378 76 80 0 0.6090909 0 0 0 1 
i 15 236.9334 3.613396 56 80 0 0.3909091 0 0 0 1 
i 10 237.7868 3.169646 68 80 0 0.1 0 0 0 1 
i 18 237.918 3.233039 68 80 0 0.6090909 0 0 0 1 
i 11 238.1329 3.201342 68 80 0 0.1727273 0 0 0 1 
i 14 238.2925 2.852681 80 80 0 0.3181818 0 0 0 1 
i 15 238.6198 2.50402 91 80 0 0.3909091 0 0 0 1 
i 11 239.0879 2.694199 83 80 0 0.1727273 0 0 0 1 
i 3 239.4164 4.152236 39 80 0 0.7545455 0 0 0 1 
i 14 239.4745 3.074557 71 80 0 0.3181818 0 0 0 1 
i 13 239.5525 3.740182 51 80 0 0.2454545 0 0 0 1 
i 17 239.9624 3.898664 46 80 0 0.5363636 0 0 0 1 
i 15 239.9914 3.613396 55 80 0 0.3909091 0 0 0 1 
i 4 240.0034 4.02545 43 80 0 0.8272727 0 0 0 1 
i 18 240.6066 4.088843 39 80 0 0.6090909 0 0 0 1 
i 10 240.734 3.454914 59 80 0 0.1 0 0 0 1 
i 2 241.0316 2.852681 79 80 0 0.6818182 0 0 0 1 
i 2 241.1119 4.183933 39 80 0 0.6818182 0 0 0 1 
i 11 241.1747 3.835272 47 80 0 0.1727273 0 0 0 1 
i 11 241.2146 3.930361 43 80 0 0.1727273 0 0 0 1 
i 11 241.908 3.454914 59 80 0 0.1727273 0 0 0 1 
i 10 243.6331 3.106253 70 80 0 0.1 0 0 0 1 
i 3 243.7235 2.884378 76 80 0 0.7545455 0 0 0 1 
i 10 243.7833 4.02545 40 80 0 0.1 0 0 0 1 
i 11 243.9505 3.423218 61 80 0 0.1727273 0 0 0 1 
i 18 244.0251 3.391521 61 80 0 0.6090909 0 0 0 1 
i 2 244.1599 3.898664 46 80 0 0.6818182 0 0 0 1 
i 2 244.1751 3.423218 61 80 0 0.6818182 0 0 0 1 
i 2 244.311 3.613396 55 80 0 0.6818182 0 0 0 1 
i 2 244.5084 3.518307 58 80 0 0.6818182 0 0 0 1 
i 14 244.5483 3.04286 73 80 0 0.3181818 0 0 0 1 
i 14 244.6394 3.993754 43 80 0 0.3181818 0 0 0 1 
i 4 244.6819 2.789288 79 80 0 0.8272727 0 0 0 1 
i 15 244.8499 4.310718 31 80 0 0.3909091 0 0 0 1 
i 10 245.0397 4.215629 34 80 0 0.1 0 0 0 1 
i 18 245.3759 2.440627 91 80 0 0.6090909 0 0 0 1 
i 18 245.6663 2.725895 82 80 0 0.6090909 0 0 0 1 
i 10 246.1346 4.370333 37 80 0 0.1 0 0 0 1 
i 14 246.1579 3.740182 49 80 0 0.3181818 0 0 0 1 
i 2 246.5735 3.264735 64 80 0 0.6818182 0 0 0 1 
i 16 246.8783 3.201342 67 80 0 0.4636364 0 0 0 1 
i 11 247.4256 2.535717 88 80 0 0.1727273 0 0 0 1 
i 14 247.6773 2.59911 85 80 0 0.3181818 0 0 0 1 
i 13 247.7836 3.866968 46 80 0 0.2454545 0 0 0 1 
i 4 248.1169 3.518307 58 80 0 0.8272727 0 0 0 1 
i 15 248.2154 3.866968 46 80 0 0.3909091 0 0 0 1 
i 4 248.3925 2.567413 88 80 0 0.8272727 0 0 0 1 
i 15 249.2194 3.993754 43 80 0 0.3909091 0 0 0 1 
i 16 249.2437 2.50402 88 80 0 0.4636364 0 0 0 1 
i 11 249.2547 8.07432 31 80 0 0.1727273 0 0 0 1 
i 17 249.7915 3.5817 55 80 0 0.5363636 0 0 0 1 
i 11 249.9073 2.789288 79 80 0 0.1727273 0 0 0 1 
i 11 249.9903 3.208565 76 80 0 0.1727273 0 0 0 1 
i 16 250.3585 3.04286 73 80 0 0.4636364 0 0 0 1 
i 18 250.5265 4.58021 46 80 0 0.6090909 0 0 0 1 
i 17 250.7389 3.328128 64 80 0 0.5363636 0 0 0 1 
i 15 250.8353 4.342415 31 80 0 0.3909091 0 0 0 1 
i 10 251.069 2.50402 88 80 0 0.1 0 0 0 1 
i 2 251.2197 3.391521 61 80 0 0.6818182 0 0 0 1 
i 10 251.8104 4.057147 40 80 0 0.1 0 0 0 1 
i 16 252.2673 3.423218 61 80 0 0.4636364 0 0 0 1 
i 14 253.1341 2.630806 85 80 0 0.3181818 0 0 0 1 
i 10 253.2375 6.057036 61 80 0 0.1 0 0 0 1 
i 10 253.8123 4.310718 31 80 0 0.1 0 0 0 1 
i 4 253.8263 3.708486 52 80 0 0.8272727 0 0 0 1 
i 3 254.2491 3.758874 80 80 0 0.7545455 0 0 0 1 
i 13 255.3812 3.740182 49 80 0 0.2454545 0 0 0 1 
i 14 255.7143 4.310718 32 80 0 0.3181818 0 0 0 1 
i 14 256.0516 5.602505 64 80 0 0.3181818 0 0 0 1 
i 17 256.1169 3.771879 49 80 0 0.5363636 0 0 0 1 
i 10 256.2257 3.04286 73 80 0 0.1 0 0 0 1 
i 3 256.2528 3.866968 46 80 0 0.7545455 0 0 0 1 
i 14 256.2771 3.423218 61 80 0 0.3181818 0 0 0 1 
i 2 256.5009 5.121916 68 80 0 0.6818182 0 0 0 1 
i 4 256.5512 3.359825 61 80 0 0.8272727 0 0 0 1 
i 14 256.8145 2.535717 88 80 0 0.3181818 0 0 0 1 
i 18 257.8528 4.215629 34 80 0 0.6090909 0 0 0 1 
i 14 258.629 3.233039 68 80 0 0.3181818 0 0 0 1 
i 14 259.3306 3.106253 71 80 0 0.3181818 0 0 0 1 
i 11 260.2909 3.898664 44 80 0 0.1727273 0 0 0 1 
i 14 260.7227 3.708486 51 80 0 0.3181818 0 0 0 1 
i 4 260.9287 4.279022 32 80 0 0.8272727 0 0 0 1 
i 5 261.225 2.694199 83 80 0 0.9 0 0 0 1 
i 3 261.2457 4.405808 28 80 0 0.7545455 0 0 0 1 
i 14 261.2823 3.962057 44 80 0 0.3181818 0 0 0 1 
i 13 261.5574 3.201342 68 80 0 0.2454545 0 0 0 1 
i 3 261.9454 2.820985 80 80 0 0.7545455 0 0 0 1 
i 11 261.9691 2.472324 92 80 0 0.1727273 0 0 0 1 
i 3 262.0207 4.342415 32 80 0 0.7545455 0 0 0 1 
i 14 262.3769 2.820985 80 80 0 0.3181818 0 0 0 1 
i 2 262.587 3.708486 51 80 0 0.6818182 0 0 0 1 
i 15 263.1462 3.708486 51 80 0 0.3909091 0 0 0 1 
i 13 263.6489 3.011164 75 80 0 0.2454545 0 0 0 1 
i 3 263.8166 3.771879 51 80 0 0.7545455 0 0 0 1 
i 11 263.9013 3.454914 59 80 0 0.1727273 0 0 0 1 
i 18 264.0336 3.676789 52 80 0 0.6090909 0 0 0 1 
i 15 264.6084 3.550003 55 80 0 0.3909091 0 0 0 1 
i 15 264.8455 4.469201 28 80 0 0.3909091 0 0 0 1 
i 2 264.9353 3.106253 70 80 0 0.6818182 0 0 0 1 
i 2 264.9615 3.48661 58 80 0 0.6818182 0 0 0 1 
i 2 265.1139 3.233039 67 80 0 0.6818182 0 0 0 1 
i 4 265.5856 3.962057 43 80 0 0.8272727 0 0 0 1 
i 11 266.1716 3.5817 55 80 0 0.1727273 0 0 0 1 
i 15 266.2 3.771879 49 80 0 0.3909091 0 0 0 1 
i 13 266.4468 4.279022 34 80 0 0.2454545 0 0 0 1 
i 3 266.9159 2.662503 85 80 0 0.7545455 0 0 0 1 
i 10 266.9905 3.645093 52 80 0 0.1 0 0 0 1 
i 14 267.2551 3.930361 43 80 0 0.3181818 0 0 0 1 
i 5 267.3342 2.757592 82 80 0 0.9 0 0 0 1 
i 10 267.558 3.962057 43 80 0 0.1 0 0 0 1 
i 15 268.1011 4.247325 34 80 0 0.3909091 0 0 0 1 
i 14 268.1943 3.676789 52 80 0 0.3181818 0 0 0 1 
i 10 268.2993 3.074557 70 80 0 0.1 0 0 0 1 
i 18 268.6632 4.469201 28 80 0 0.6090909 0 0 0 1 
i 4 268.7729 3.676789 52 80 0 0.8272727 0 0 0 1 
i 11 269.4133 3.740182 49 80 0 0.1727273 0 0 0 1 
i 14 269.8002 5.961691 46 80 0 0.3181818 0 0 0 1 
i 4 269.8898 4.215629 34 80 0 0.8272727 0 0 0 1 
i 11 269.9775 4.405808 28 80 0 0.1727273 0 0 0 1 
i 2 270.1996 3.898664 46 80 0 0.6818182 0 0 0 1 
i 3 270.3444 3.074557 70 80 0 0.7545455 0 0 0 1 
i 13 270.5048 4.657855 70 80 0 0.2454545 0 0 0 1 
i 3 271.0217 4.342415 31 80 0 0.7545455 0 0 0 1 
i 2 271.4642 4.374111 31 80 0 0.6818182 0 0 0 1 
i 10 271.9693 3.201342 67 80 0 0.1 0 0 0 1 
i 2 272.0152 3.550003 55 80 0 0.6818182 0 0 0 1 
i 11 272.4486 4.152236 37 80 0 0.1727273 0 0 0 1 
i 2 272.6853 4.02545 40 80 0 0.6818182 0 0 0 1 
i 13 272.746 3.898664 46 80 0 0.2454545 0 0 0 1 
i 14 273.0834 2.567413 88 80 0 0.3181818 0 0 0 1 
i 13 273.3576 3.645093 52 80 0 0.2454545 0 0 0 1 
i 14 273.4892 3.233039 67 80 0 0.3181818 0 0 0 1 
i 14 273.5773 3.264735 64 80 0 0.3181818 0 0 0 1 
i 5 273.6017 4.215629 34 80 0 0.9 0 0 0 1 
i 4 273.675 3.676789 52 80 0 0.8272727 0 0 0 1 
i 2 273.9719 3.264735 64 80 0 0.6818182 0 0 0 1 
i 2 274.1334 4.12054 37 80 0 0.6818182 0 0 0 1 
i 13 274.3147 3.359825 61 80 0 0.2454545 0 0 0 1 
i 3 274.5829 3.645093 52 80 0 0.7545455 0 0 0 1 
i 2 274.667 3.993754 43 80 0 0.6818182 0 0 0 1 
i 4 275.3384 3.423218 61 80 0 0.8272727 0 0 0 1 
i 17 275.7503 3.708486 52 80 0 0.5363636 0 0 0 1 
i 11 275.8227 7.758849 44 80 0 0.1727273 0 0 0 1 
i 18 275.8933 4.183933 37 80 0 0.6090909 0 0 0 1 
i 18 275.9888 4.716147 56 80 0 0.6090909 0 0 0 1 
i 4 276.1932 3.771879 49 80 0 0.8272727 0 0 0 1 
i 3 277.0151 2.59911 85 80 0 0.7545455 0 0 0 1 
i 16 277.8025 3.676789 52 80 0 0.4636364 0 0 0 1 
i 4 277.804 2.662503 85 80 0 0.8272727 0 0 0 1 
i 18 278.0764 4.215629 35 80 0 0.6090909 0 0 0 1 
i 10 278.2112 3.359825 61 80 0 0.1 0 0 0 1 
i 5 278.5377 3.074557 71 80 0 0.9 0 0 0 1 
i 2 278.9044 3.518307 56 80 0 0.6818182 0 0 0 1 
i 15 279.8235 2.535717 88 80 0 0.3909091 0 0 0 1 
i 16 280.1329 4.247325 34 80 0 0.4636364 0 0 0 1 
i 15 280.2026 4.279022 34 80 0 0.3909091 0 0 0 1 
i 4 280.6172 2.979467 73 80 0 0.8272727 0 0 0 1 
i 11 281.2227 4.152236 37 80 0 0.1727273 0 0 0 1 
i 14 281.6004 3.518307 58 80 0 0.3181818 0 0 0 1 
i 5 281.695 3.454914 58 80 0 0.9 0 0 0 1 
i 14 281.8423 3.835272 46 80 0 0.3181818 0 0 0 1 
i 2 282.3026 3.803575 49 80 0 0.6818182 0 0 0 1 
i 5 282.358 3.866968 46 80 0 0.9 0 0 0 1 
i 4 282.3956 4.279022 34 80 0 0.8272727 0 0 0 1 
i 17 282.5133 3.518307 58 80 0 0.5363636 0 0 0 1 
i 4 282.7606 2.884378 79 80 0 0.8272727 0 0 0 1 
i 4 282.7762 3.898664 46 80 0 0.8272727 0 0 0 1 
i 4 282.8028 3.550003 55 80 0 0.8272727 0 0 0 1 
i 11 283.369 3.676789 51 80 0 0.1727273 0 0 0 1 
i 13 283.3884 3.454914 58 80 0 0.2454545 0 0 0 1 
i 10 283.4935 4.057147 39 80 0 0.1 0 0 0 1 
i 5 283.5085 3.708486 51 80 0 0.9 0 0 0 1 
i 5 283.5501 4.405808 31 80 0 0.9 0 0 0 1 
i 14 283.6936 4.183933 37 80 0 0.3181818 0 0 0 1 
i 14 283.9821 4.215629 34 80 0 0.3181818 0 0 0 1 
i 15 284.2471 3.866968 46 80 0 0.3909091 0 0 0 1 
i 13 284.3606 3.359825 61 80 0 0.2454545 0 0 0 1 
i 14 284.3707 3.169646 67 80 0 0.3181818 0 0 0 1 
i 10 284.3819 3.264735 67 80 0 0.1 0 0 0 1 
i 14 284.478 2.757592 82 80 0 0.3181818 0 0 0 1 
i 18 284.7646 3.676789 51 80 0 0.6090909 0 0 0 1 
i 18 285.4227 3.04286 72 80 0 0.6090909 0 0 0 1 
i 5 286.0261 4.183933 36 80 0 0.9 0 0 0 1 
i 2 286.1505 3.803575 48 80 0 0.6818182 0 0 0 1 
i 17 286.1634 3.676789 51 80 0 0.5363636 0 0 0 1 
i 13 286.2446 3.011164 72 80 0 0.2454545 0 0 0 1 
i 14 286.2699 2.59911 87 80 0 0.3181818 0 0 0 1 
i 16 286.7634 3.740182 51 80 0 0.4636364 0 0 0 1 
i 10 287.0301 2.852681 79 80 0 0.1 0 0 0 1 
i 14 287.95 3.04286 72 80 0 0.3181818 0 0 0 1 
i 11 288.0916 3.962057 43 80 0 0.1727273 0 0 0 1 
i 15 288.3364 4.228789 51 80 0 0.3909091 0 0 0 1 
i 3 288.3902 3.296432 63 80 0 0.7545455 0 0 0 1 
i 17 288.654 4.12054 39 80 0 0.5363636 0 0 0 1 
i 15 288.6713 4.247325 32 80 0 0.3909091 0 0 0 1 
i 18 289.4467 4.342415 31 80 0 0.6090909 0 0 0 1 
i 4 289.7428 3.645093 55 80 0 0.8272727 0 0 0 1 
i 2 289.7438 4.057147 39 80 0 0.6818182 0 0 0 1 
i 14 289.8715 3.771879 48 80 0 0.3181818 0 0 0 1 
i 3 289.9144 4.152236 36 80 0 0.7545455 0 0 0 1 
i 10 290.004 4.183933 36 80 0 0.1 0 0 0 1 
i 18 290.3797 3.645093 55 80 0 0.6090909 0 0 0 1 
i 10 290.9537 3.645093 55 80 0 0.1 0 0 0 1 
i 14 291.112 3.518307 56 80 0 0.3181818 0 0 0 1 
i 13 292.2741 2.947771 75 80 0 0.2454545 0 0 0 1 
i 4 292.4875 4.279022 32 80 0 0.8272727 0 0 0 1 
i 10 293.2263 2.567413 87 80 0 0.1 0 0 0 1 
i 4 293.2414 3.233039 67 80 0 0.8272727 0 0 0 1 
i 4 293.7615 4.152236 36 80 0 0.8272727 0 0 0 1 
i 10 294.0499 3.803575 48 80 0 0.1 0 0 0 1 
i 11 294.5675 7.053666 56 80 0 0.1727273 0 0 0 1 
i 10 295.3781 2.852681 79 80 0 0.1 0 0 0 1 
i 14 295.4967 3.137949 68 80 0 0.3181818 0 0 0 1 
i 10 295.7158 3.645093 53 80 0 0.1 0 0 0 1 
i 13 296.5086 4.342415 32 80 0 0.2454545 0 0 0 1 
i 10 296.5183 3.296432 65 80 0 0.1 0 0 0 1 
i 18 296.6878 2.884378 77 80 0 0.6090909 0 0 0 1 
i 15 296.8911 3.550003 56 80 0 0.3909091 0 0 0 1 
i 18 297.0658 3.169646 68 80 0 0.6090909 0 0 0 1 
i 10 297.1639 2.979467 73 80 0 0.1 0 0 0 1 
i 14 298.2863 4.057147 41 80 0 0.3181818 0 0 0 1 
i 4 298.4722 3.5817 56 80 0 0.8272727 0 0 0 1 
i 10 299.6555 4.215629 32 80 0 0.1 0 0 0 1 
i 3 299.6591 4.215629 32 80 0 0.7545455 0 0 0 1 
i 2 299.8066 3.550003 56 80 0 0.6818182 0 0 0 1 
i 14 299.8345 6.154932 68 80 0 0.3181818 0 0 0 1 
i 3 300.567 3.993754 41 80 0 0.7545455 0 0 0 1 
i 16 300.784 3.550003 56 80 0 0.4636364 0 0 0 1 
i 14 300.8077 3.518307 56 80 0 0.3181818 0 0 0 1 
i 11 301.2984 4.152236 36 80 0 0.1727273 0 0 0 1 
i 3 301.4377 3.550003 56 80 0 0.7545455 0 0 0 1 
i 14 302.1722 3.423218 60 80 0 0.3181818 0 0 0 1 
i 11 302.2145 6.941461 56 80 0 0.1727273 0 0 0 1 
i 17 302.9842 3.074557 68 80 0 0.5363636 0 0 0 1 
i 16 302.9926 3.898664 44 80 0 0.4636364 0 0 0 1 
i 3 303.1854 3.423218 60 80 0 0.7545455 0 0 0 1 
i 18 303.9863 3.993754 41 80 0 0.6090909 0 0 0 1 
i 18 303.998 4.279022 32 80 0 0.6090909 0 0 0 1 
i 15 304.1586 3.645093 53 80 0 0.3909091 0 0 0 1 
i 5 304.6554 4.310718 32 80 0 0.9 0 0 0 1 
i 4 305.4891 3.391521 60 80 0 0.8272727 0 0 0 1 
i 4 305.7074 3.796895 72 80 0 0.8272727 0 0 0 1 
i 13 307.0703 4.045855 75 80 0 0.2454545 0 0 0 1 
i 18 307.621 3.676789 51 80 0 0.6090909 0 0 0 1 
i 4 308.8506 3.866968 44 80 0 0.8272727 0 0 0 1 
i 4 309.5175 3.708486 51 80 0 0.8272727 0 0 0 1 
i 11 309.6521 3.04286 72 80 0 0.1727273 0 0 0 1 
i 2 309.7248 3.866968 44 80 0 0.6818182 0 0 0 1 
i 14 309.8423 3.518307 56 80 0 0.3181818 0 0 0 1 
i 11 309.8582 3.201342 67 80 0 0.1727273 0 0 0 1 
i 2 309.8954 4.593545 55 80 0 0.6818182 0 0 0 1 
i 4 309.9197 3.550003 56 80 0 0.8272727 0 0 0 1 
i 14 310.2128 3.613396 55 80 0 0.3181818 0 0 0 1 
i 3 310.2631 3.645093 55 80 0 0.7545455 0 0 0 1 
i 16 310.488 2.852681 79 80 0 0.4636364 0 0 0 1 
i 18 311.1076 3.011164 72 80 0 0.6090909 0 0 0 1 
i 3 311.5886 3.993754 41 80 0 0.7545455 0 0 0 1 
i 16 311.8914 2.979467 73 80 0 0.4636364 0 0 0 1 
i 2 312.0668 3.5817 56 80 0 0.6818182 0 0 0 1 
i 3 312.623 3.296432 65 80 0 0.7545455 0 0 0 1 
i 14 312.7044 3.996155 65 80 0 0.3181818 0 0 0 1 
i 4 312.738 3.747649 68 80 0 0.8272727 0 0 0 1 
i 10 313.1011 4.247325 32 80 0 0.1 0 0 0 1 
i 15 313.6303 3.676789 53 80 0 0.3909091 0 0 0 1 
i 4 313.9779 3.803575 48 80 0 0.8272727 0 0 0 1 
i 10 314.1842 3.740182 49 80 0 0.1 0 0 0 1 
i 2 314.2184 2.979467 73 80 0 0.6818182 0 0 0 1 
i 11 314.4168 2.947771 77 80 0 0.1727273 0 0 0 1 
i 2 315.7415 3.359825 61 80 0 0.6818182 0 0 0 1 
i 4 316.7493 3.898664 44 80 0 0.8272727 0 0 0 1 
i 2 317.393 3.48661 56 80 0 0.6818182 0 0 0 1 
i 4 317.6194 3.359825 63 80 0 0.8272727 0 0 0 1 
i 5 318.3066 3.835272 44 80 0 0.9 0 0 0 1 
i 10 319.4093 3.740182 51 80 0 0.1 0 0 0 1 
i 2 319.6232 3.993754 43 80 0 0.6818182 0 0 0 1 
i 14 319.829 2.820985 79 80 0 0.3181818 0 0 0 1 
i 4 320.0668 3.48661 56 80 0 0.8272727 0 0 0 1 
i 15 320.5655 3.423218 60 80 0 0.3909091 0 0 0 1 
i 14 320.7101 3.550003 56 80 0 0.3181818 0 0 0 1 
i 18 320.9345 3.391521 60 80 0 0.6090909 0 0 0 1 
i 2 320.944 3.359825 63 80 0 0.6818182 0 0 0 1 
i 14 321.1535 3.930361 44 80 0 0.3181818 0 0 0 1 
i 3 321.1672 2.789288 80 80 0 0.7545455 0 0 0 1 
i 14 321.1697 3.962057 43 80 0 0.3181818 0 0 0 1 
i 11 321.3899 3.835272 44 80 0 0.1727273 0 0 0 1 
i 11 321.8718 3.835272 46 80 0 0.1727273 0 0 0 1 
i 11 322.0738 3.04286 73 80 0 0.1727273 0 0 0 1 
i 10 322.3245 4.02545 43 80 0 0.1 0 0 0 1 
i 16 322.7032 2.916074 75 80 0 0.4636364 0 0 0 1 
i 14 322.7277 3.04286 73 80 0 0.3181818 0 0 0 1 
i 4 323.2583 3.233039 67 80 0 0.8272727 0 0 0 1 
i 5 323.3648 4.088843 39 80 0 0.9 0 0 0 1 
i 2 323.6212 3.201342 67 80 0 0.6818182 0 0 0 1 
i 4 323.9409 3.106253 70 80 0 0.8272727 0 0 0 1 
i 2 324.3659 3.676789 51 80 0 0.6818182 0 0 0 1 
i 11 325.1468 3.962057 43 80 0 0.1727273 0 0 0 1 
i 13 325.6739 3.454914 58 80 0 0.2454545 0 0 0 1 
i 18 326.069 3.423218 61 80 0 0.6090909 0 0 0 1 
i 5 326.8311 3.708486 51 80 0 0.9 0 0 0 1 
i 2 327.3848 2.884378 79 80 0 0.6818182 0 0 0 1 
i 14 327.4017 3.550003 56 80 0 0.3181818 0 0 0 1 
i 2 327.7426 2.789288 80 80 0 0.6818182 0 0 0 1 
i 14 327.7472 3.613396 55 80 0 0.3181818 0 0 0 1 
i 2 328.7035 3.5817 55 80 0 0.6818182 0 0 0 1 
i 18 328.7726 4.915844 56 80 0 0.6090909 0 0 0 1 
i 10 329.1133 3.645093 55 80 0 0.1 0 0 0 1 
i 2 330.0472 3.296432 63 80 0 0.6818182 0 0 0 1 
i 10 330.7885 2.947771 75 80 0 0.1 0 0 0 1 
i 2 331.5028 3.550003 56 80 0 0.6818182 0 0 0 1 
i 4 331.7816 3.518307 56 80 0 0.8272727 0 0 0 1 
i 4 331.9172 3.962057 43 80 0 0.8272727 0 0 0 1 
i 11 332.1284 3.201342 67 80 0 0.1727273 0 0 0 1 
i 11 333.1176 2.789288 80 80 0 0.1727273 0 0 0 1 
i 5 333.1476 3.328128 63 80 0 0.9 0 0 0 1 
i 10 333.3598 3.5817 55 80 0 0.1 0 0 0 1 
i 11 333.889 3.771879 48 80 0 0.1727273 0 0 0 1 
i 10 333.9534 3.423218 60 80 0 0.1 0 0 0 1 
i 10 334.3581 3.296432 63 80 0 0.1 0 0 0 1 
i 5 334.6145 3.423218 60 80 0 0.9 0 0 0 1 
i 3 334.8102 3.233039 67 80 0 0.7545455 0 0 0 1 
i 5 334.9932 3.613396 55 80 0 0.9 0 0 0 1 
i 16 335.031 3.550003 56 80 0 0.4636364 0 0 0 1 
i 18 335.7462 3.866968 44 80 0 0.6090909 0 0 0 1 
i 14 335.912 3.676789 51 80 0 0.3181818 0 0 0 1 
i 14 336.2358 3.296432 63 80 0 0.3181818 0 0 0 1 
i 18 337.2278 2.884378 77 80 0 0.6090909 0 0 0 1 
i 11 337.5575 3.074557 68 80 0 0.1727273 0 0 0 1 
i 2 337.6519 3.771879 48 80 0 0.6818182 0 0 0 1 
i 16 337.8679 2.884378 77 80 0 0.4636364 0 0 0 1 
i 2 338.3576 3.011164 72 80 0 0.6818182 0 0 0 1 
i 14 339.8783 3.328128 62 80 0 0.3181818 0 0 0 1 
i 14 340.7401 4.02545 41 80 0 0.3181818 0 0 0 1 
i 16 340.9667 3.359825 62 80 0 0.4636364 0 0 0 1 
i 3 341.062 4.12054 38 80 0 0.7545455 0 0 0 1 
i 3 341.155 2.694199 80 80 0 0.7545455 0 0 0 1 
i 10 341.5523 3.645093 53 80 0 0.1 0 0 0 1 
i 16 341.6007 2.694199 80 80 0 0.4636364 0 0 0 1 
i 18 341.6057 3.518307 56 80 0 0.6090909 0 0 0 1 
i 3 341.8095 3.074557 68 80 0 0.7545455 0 0 0 1 
i 11 341.9629 3.233039 65 80 0 0.1727273 0 0 0 1 
i 10 342.1926 3.359825 62 80 0 0.1 0 0 0 1 
i 14 342.6263 3.962057 44 80 0 0.3181818 0 0 0 1 
i 15 343.0654 3.48661 56 80 0 0.3909091 0 0 0 1 
i 13 343.39 4.815002 44 80 0 0.2454545 0 0 0 1 
i 11 343.8015 3.708486 51 80 0 0.1727273 0 0 0 1 
i 10 344.0513 3.835272 44 80 0 0.1 0 0 0 1 
i 18 344.2789 3.296432 63 80 0 0.6090909 0 0 0 1 
i 3 344.408 3.645093 53 80 0 0.7545455 0 0 0 1 
i 14 344.8831 3.328128 63 80 0 0.3181818 0 0 0 1 
i 13 344.9573 3.423218 60 80 0 0.2454545 0 0 0 1 
i 11 345.2356 2.947771 75 80 0 0.1727273 0 0 0 1 
i 4 345.3552 3.264735 65 80 0 0.8272727 0 0 0 1 
i 2 345.3556 3.771879 48 80 0 0.6818182 0 0 0 1 
i 15 345.3727 3.613396 53 80 0 0.3909091 0 0 0 1 
i 16 345.5164 3.645093 53 80 0 0.4636364 0 0 0 1 
i 13 345.7343 3.328128 63 80 0 0.2454545 0 0 0 1 
i 2 346.414 2.884378 77 80 0 0.6818182 0 0 0 1 
i 16 346.5118 3.930361 44 80 0 0.4636364 0 0 0 1 
i 18 346.8216 3.708486 51 80 0 0.6090909 0 0 0 1 
i 17 347.0015 4.749477 41 80 0 0.5363636 0 0 0 1 
i 15 347.3929 3.454914 56 80 0 0.3909091 0 0 0 1 
i 18 347.4244 2.947771 74 80 0 0.6090909 0 0 0 1 
i 17 347.9121 3.708486 50 80 0 0.5363636 0 0 0 1 
i 4 348.272 3.518307 56 80 0 0.8272727 0 0 0 1 
i 15 348.3284 3.48661 58 80 0 0.3909091 0 0 0 1 
i 14 348.7703 3.328128 62 80 0 0.3181818 0 0 0 1 
i 2 349.0051 3.106253 70 80 0 0.6818182 0 0 0 1 
i 18 349.7372 3.264735 65 80 0 0.6090909 0 0 0 1 
i 4 350.6778 3.011164 74 80 0 0.8272727 0 0 0 1 
i 13 350.8196 3.296432 65 80 0 0.2454545 0 0 0 1 
i 2 350.8634 3.233039 65 80 0 0.6818182 0 0 0 1 
i 3 351.5677 3.169646 68 80 0 0.7545455 0 0 0 1 
i 3 351.9739 3.454914 58 80 0 0.7545455 0 0 0 1 
i 2 352.0346 3.613396 53 80 0 0.6818182 0 0 0 1 
i 13 352.0498 3.04286 74 80 0 0.2454545 0 0 0 1 
i 14 352.5132 3.391521 62 80 0 0.3181818 0 0 0 1 
i 4 352.5401 3.137949 68 80 0 0.8272727 0 0 0 1 
i 17 352.8146 2.916074 75 80 0 0.5363636 0 0 0 1 
i 10 352.9879 3.423218 62 80 0 0.1 0 0 0 1 
i 2 354.0999 3.613396 55 80 0 0.6818182 0 0 0 1 
i 14 355.1724 3.740182 50 80 0 0.3181818 0 0 0 1 
i 4 355.202 3.233039 67 80 0 0.8272727 0 0 0 1 
i 18 355.3392 6.283757 43 80 0 0.6090909 0 0 0 1 
i 2 355.5169 3.708486 51 80 0 0.6818182 0 0 0 1 
i 10 356.2517 3.233039 67 80 0 0.1 0 0 0 1 
i 10 356.3362 3.328128 63 80 0 0.1 0 0 0 1 
i 5 356.3781 3.613396 55 80 0 0.9 0 0 0 1 
i 4 356.9104 3.423218 62 80 0 0.8272727 0 0 0 1 
i 15 357.1112 2.884378 79 80 0 0.3909091 0 0 0 1 
i 14 359.1641 2.789288 79 80 0 0.3181818 0 0 0 1 
i 14 359.2687 3.137949 70 80 0 0.3181818 0 0 0 1 
i 18 359.5527 5.856109 70 80 0 0.6090909 0 0 0 1 
i 13 359.8959 3.5817 55 80 0 0.2454545 0 0 0 1 
i 13 360.0066 3.708486 50 80 0 0.2454545 0 0 0 1 
i 4 361.3245 2.884378 77 80 0 0.8272727 0 0 0 1 
i 10 361.4885 2.820985 79 80 0 0.1 0 0 0 1 
i 2 362.0906 3.835272 46 80 0 0.6818182 0 0 0 1 
i 2 363.019 3.518307 56 80 0 0.6818182 0 0 0 1 
i 14 363.0824 3.264735 65 80 0 0.3181818 0 0 0 1 
i 18 363.6344 2.820985 80 80 0 0.6090909 0 0 0 1 
i 2 363.7299 2.884378 77 80 0 0.6818182 0 0 0 1 
i 3 363.7405 3.771879 48 80 0 0.7545455 0 0 0 1 
i 11 363.8679 3.264735 65 80 0 0.1727273 0 0 0 1 
i 11 364.5237 3.423218 60 80 0 0.1727273 0 0 0 1 
i 2 364.7441 3.328128 62 80 0 0.6818182 0 0 0 1 
i 15 364.944 3.074557 68 80 0 0.3909091 0 0 0 1 
i 16 365.1243 2.916074 77 80 0 0.4636364 0 0 0 1 
i 13 365.5068 3.169646 68 80 0 0.2454545 0 0 0 1 
i 4 365.9924 3.359825 62 80 0 0.8272727 0 0 0 1 
i 3 366.1575 3.201342 68 80 0 0.7545455 0 0 0 1 
i 3 366.9311 3.898664 44 80 0 0.7545455 0 0 0 1 
i 10 368.3416 3.201342 67 80 0 0.1 0 0 0 1 
i 17 368.6 3.48661 58 80 0 0.5363636 0 0 0 1 
i 14 370.0595 3.926193 62 80 0 0.3181818 0 0 0 1 
i 11 370.4276 4.02545 41 80 0 0.1727273 0 0 0 1 
i 3 370.7129 3.676789 53 80 0 0.7545455 0 0 0 1 
i 17 372.0822 3.359825 62 80 0 0.5363636 0 0 0 1 
i 16 373.2466 3.137949 70 80 0 0.4636364 0 0 0 1 
i 14 375.6051 3.930361 43 80 0 0.3181818 0 0 0 1 
i 16 376.215 3.930361 43 80 0 0.4636364 0 0 0 1 
i 14 376.6824 2.820985 79 80 0 0.3181818 0 0 0 1 
i 18 376.7321 3.296432 63 80 0 0.6090909 0 0 0 1 
i 5 376.9134 2.947771 75 80 0 0.9 0 0 0 1 
i 16 376.9944 3.296432 63 80 0 0.4636364 0 0 0 1 
i 15 378.837 3.264735 65 80 0 0.3909091 0 0 0 1 
i 11 379.8283 3.423218 62 80 0 0.1727273 0 0 0 1 
i 15 380.5118 3.771879 50 80 0 0.3909091 0 0 0 1 
i 5 380.9518 2.852681 77 80 0 0.9 0 0 0 1 
i 13 381.3019 3.676789 53 80 0 0.2454545 0 0 0 1 
i 4 381.9778 3.613396 53 80 0 0.8272727 0 0 0 1 
i 4 382.8106 3.518307 59 80 0 0.8272727 0 0 0 1 
i 10 384.3462 3.233039 67 80 0 0.1 0 0 0 1 
i 3 384.421 3.137949 68 80 0 0.7545455 0 0 0 1 
i 18 384.9081 3.233039 67 80 0 0.6090909 0 0 0 1 
i 3 385.8388 2.979467 75 80 0 0.7545455 0 0 0 1 
i 2 386.2562 3.074557 68 80 0 0.6818182 0 0 0 1 
i 16 386.3232 3.106253 68 80 0 0.4636364 0 0 0 1 
i 15 387.1884 3.169646 68 80 0 0.3909091 0 0 0 1 
i 14 387.3181 3.169646 68 80 0 0.3181818 0 0 0 1 
i 2 387.602 3.518307 56 80 0 0.6818182 0 0 0 1 
i 14 387.9955 3.803575 48 80 0 0.3181818 0 0 0 1 
i 3 388.4124 3.264735 67 80 0 0.7545455 0 0 0 1 
i 15 388.6362 3.011164 72 80 0 0.3909091 0 0 0 1 
i 4 389.7442 4.52912 60 80 0 0.8272727 0 0 0 1 
i 14 390.1081 3.676789 51 80 0 0.3181818 0 0 0 1 
i 17 390.2916 3.074557 68 80 0 0.5363636 0 0 0 1 
i 15 393.0032 3.169646 68 80 0 0.3909091 0 0 0 1 
i 15 394.3409 3.04286 74 80 0 0.3909091 0 0 0 1 
i 17 394.6243 2.979467 74 80 0 0.5363636 0 0 0 1 
i 2 394.6507 3.233039 65 80 0 0.6818182 0 0 0 1 
i 10 395.6097 3.740182 50 80 0 0.1 0 0 0 1 
i 4 396.6658 3.391521 62 80 0 0.8272727 0 0 0 1 
i 5 397.4232 3.803575 50 80 0 0.9 0 0 0 1 
i 18 397.792 3.137949 68 80 0 0.6090909 0 0 0 1 
i 15 398.3554 3.550003 56 80 0 0.3909091 0 0 0 1 
i 2 399.8339 2.947771 74 80 0 0.6818182 0 0 0 1 
i 3 400.6078 3.074557 71 80 0 0.7545455 0 0 0 1 
i 17 400.7827 2.916074 77 80 0 0.5363636 0 0 0 1 
i 18 401.3432 3.866968 47 80 0 0.6090909 0 0 0 1 
i 3 401.615 3.645093 53 80 0 0.7545455 0 0 0 1 
i 2 401.7301 3.518307 56 80 0 0.6818182 0 0 0 1 
i 2 402.6148 3.645093 53 80 0 0.6818182 0 0 0 1 
i 4 404.2173 3.518307 56 80 0 0.8272727 0 0 0 1 
i 5 404.5518 2.884378 77 80 0 0.9 0 0 0 1 
i 10 405.8619 3.169646 68 80 0 0.1 0 0 0 1 
i 10 406.1233 3.645093 53 80 0 0.1 0 0 0 1 
i 13 406.7786 3.233039 65 80 0 0.2454545 0 0 0 1 
i 11 409.8341 3.803575 48 80 0 0.1727273 0 0 0 1 
i 11 411.3514 3.296432 65 80 0 0.1727273 0 0 0 1 
i 11 412.7574 3.740182 50 80 0 0.1727273 0 0 0 1 
i 13 414.26 3.803575 48 80 0 0.2454545 0 0 0 1 
i 3 415.2848 3.201342 67 80 0 0.7545455 0 0 0 1 
i 13 416.0914 3.518307 56 80 0 0.2454545 0 0 0 1 
i 16 419.1147 3.106253 68 80 0 0.4636364 0 0 0 1 
i 4 420 3.48661 56 80 0 0.8272727 0 0 0 1
f 0 436.58956
e
</CsScore>
        </CsoundSynthesizer>
