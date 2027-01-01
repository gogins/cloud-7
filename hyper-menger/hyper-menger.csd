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
gk_Iterations 3 12 7 1
gk_Note_count 200 4000 1200 1
gk_Duration_factor 0 20 6.904327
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
i 14 0 5.130298 60 80 0 0.3181818 0 0 0 1 
i 5 2.36913 5.274138 59 80 0 0.9 0 0 0 1 
i 10 2.510382 5.226192 59 80 0 0.1 0 0 0 1 
i 3 4.474042 5.130298 60 80 0 0.7545455 0 0 0 1 
i 3 5.589557 5.465925 53 80 0 0.7545455 0 0 0 1 
i 3 6.742908 5.945392 45 80 0 0.7545455 0 0 0 1 
i 14 9.329592 5.322085 57 80 0 0.3181818 0 0 0 1 
i 13 9.340311 5.130298 60 80 0 0.2454545 0 0 0 1 
i 16 15.02257 5.034405 64 80 0 0.4636364 0 0 0 1 
i 4 15.06986 4.650831 69 80 0 0.8272727 0 0 0 1 
i 17 15.32399 4.794671 67 80 0 0.5363636 0 0 0 1 
i 14 15.67775 5.513872 52 80 0 0.3181818 0 0 0 1 
i 15 15.94449 5.993339 43 80 0 0.3909091 0 0 0 1 
i 3 18.17363 4.602884 72 80 0 0.7545455 0 0 0 1 
i 4 18.2039 5.274138 59 80 0 0.8272727 0 0 0 1 
i 18 18.52991 5.465925 55 80 0 0.6090909 0 0 0 1 
i 4 18.92592 5.465925 55 80 0 0.8272727 0 0 0 1 
i 4 19.4903 5.609765 52 80 0 0.8272727 0 0 0 1 
i 13 19.56786 4.650831 71 80 0 0.2454545 0 0 0 1 
i 3 20.5106 5.034405 64 80 0 0.7545455 0 0 0 1 
i 13 20.82211 5.561819 52 80 0 0.2454545 0 0 0 1 
i 2 21.64251 4.938511 64 80 0 0.6818182 0 0 0 1 
i 2 21.86511 5.609765 50 80 0 0.6818182 0 0 0 1 
i 15 22.26679 4.602884 74 80 0 0.3909091 0 0 0 1 
i 5 22.74163 4.842618 67 80 0 0.9 0 0 0 1 
i 17 24.27396 4.986458 64 80 0 0.5363636 0 0 0 1 
i 11 24.74313 5.897446 47 80 0 0.1727273 0 0 0 1 
i 2 27.50827 5.753606 50 80 0 0.6818182 0 0 0 1 
i 2 28.42136 5.417979 55 80 0 0.6818182 0 0 0 1 
i 18 30.15738 4.890565 67 80 0 0.6090909 0 0 0 1 
i 4 30.58239 4.890565 67 80 0 0.8272727 0 0 0 1 
i 4 30.99228 5.705659 50 80 0 0.8272727 0 0 0 1 
i 17 31.65188 5.609765 50 80 0 0.5363636 0 0 0 1 
i 18 33.82426 5.705659 50 80 0 0.6090909 0 0 0 1 
i 16 37.63871 5.130298 60 80 0 0.4636364 0 0 0 1 
i 2 37.64628 4.842618 67 80 0 0.6818182 0 0 0 1 
i 14 38.53919 4.698778 69 80 0 0.3181818 0 0 0 1 
i 4 39.00961 4.794671 67 80 0 0.8272727 0 0 0 1 
i 16 39.57714 4.986458 64 80 0 0.4636364 0 0 0 1 
i 3 39.87856 4.890565 67 80 0 0.7545455 0 0 0 1 
i 17 40.5142 5.561819 52 80 0 0.5363636 0 0 0 1 
i 18 41.37496 5.274138 57 80 0 0.6090909 0 0 0 1 
i 11 42.26409 4.842618 67 80 0 0.1727273 0 0 0 1 
i 5 42.60902 5.226192 57 80 0 0.9 0 0 0 1 
i 14 43.36951 4.698778 69 80 0 0.3181818 0 0 0 1 
i 15 43.43131 4.890565 67 80 0 0.3909091 0 0 0 1 
i 11 45.37542 5.417979 55 80 0 0.1727273 0 0 0 1 
i 14 45.45425 6.751612 57 80 0 0.3181818 0 0 0 1 
i 14 45.52172 5.190813 64 80 0 0.3181818 0 0 0 1 
i 3 45.84963 5.370032 55 80 0 0.7545455 0 0 0 1 
i 15 46.45941 5.561819 52 80 0 0.3909091 0 0 0 1 
i 13 47.76788 4.794671 67 80 0 0.2454545 0 0 0 1 
i 2 47.77419 5.082352 64 80 0 0.6818182 0 0 0 1 
i 5 48.21182 5.274138 57 80 0 0.9 0 0 0 1 
i 14 48.70179 5.657712 52 80 0 0.3181818 0 0 0 1 
i 18 48.78755 4.506991 76 80 0 0.6090909 0 0 0 1 
i 14 51.5735 5.178245 60 80 0 0.3181818 0 0 0 1 
i 10 51.9979 5.370032 55 80 0 0.1 0 0 0 1 
i 13 52.19589 4.411098 76 80 0 0.2454545 0 0 0 1 
i 14 52.22806 4.506991 76 80 0 0.3181818 0 0 0 1 
i 11 53.53779 5.513872 52 80 0 0.1727273 0 0 0 1 
i 5 54.08704 5.801552 45 80 0 0.9 0 0 0 1 
i 15 54.31342 4.986458 64 80 0 0.3909091 0 0 0 1 
i 18 54.68169 4.602884 72 80 0 0.6090909 0 0 0 1 
i 17 55.12563 7.146603 45 80 0 0.5363636 0 0 0 1 
i 10 56.01728 4.746725 69 80 0 0.1 0 0 0 1 
i 5 56.0507 4.506991 76 80 0 0.9 0 0 0 1 
i 5 56.40951 5.226192 57 80 0 0.9 0 0 0 1 
i 14 56.49275 9.959736 43 80 0 0.3181818 0 0 0 1 
i 2 57.07289 5.705659 48 80 0 0.6818182 0 0 0 1 
i 10 57.17315 4.842618 67 80 0 0.1 0 0 0 1 
i 11 57.44242 4.794671 67 80 0 0.1727273 0 0 0 1 
i 18 58.19218 4.650831 69 80 0 0.6090909 0 0 0 1 
i 4 58.26029 4.842618 67 80 0 0.8272727 0 0 0 1 
i 4 58.6481 5.513872 52 80 0 0.8272727 0 0 0 1 
i 11 59.44644 5.993339 43 80 0 0.1727273 0 0 0 1 
i 3 59.6892 4.554938 72 80 0 0.7545455 0 0 0 1 
i 18 59.71381 5.362261 64 80 0 0.6090909 0 0 0 1 
i 13 60.53104 4.267257 79 80 0 0.2454545 0 0 0 1 
i 18 60.7486 4.459044 76 80 0 0.6090909 0 0 0 1 
i 2 61.96186 5.178245 60 80 0 0.6818182 0 0 0 1 
i 15 63.30564 5.322085 59 80 0 0.3909091 0 0 0 1 
i 14 63.44564 5.465925 55 80 0 0.3181818 0 0 0 1 
i 2 63.46834 5.322085 59 80 0 0.6818182 0 0 0 1 
i 2 63.69913 5.465925 55 80 0 0.6818182 0 0 0 1 
i 16 64.24081 4.794671 67 80 0 0.4636364 0 0 0 1 
i 3 64.48359 6.089233 40 80 0 0.7545455 0 0 0 1 
i 5 65.42191 5.657712 52 80 0 0.9 0 0 0 1 
i 18 66.40437 5.657712 52 80 0 0.6090909 0 0 0 1 
i 15 66.59418 4.459044 76 80 0 0.3909091 0 0 0 1 
i 10 66.68625 5.130298 60 80 0 0.1 0 0 0 1 
i 10 67.74752 5.513872 52 80 0 0.1 0 0 0 1 
i 4 67.82257 5.753606 48 80 0 0.8272727 0 0 0 1 
i 18 67.85599 4.554938 72 80 0 0.6090909 0 0 0 1 
i 15 68.49163 5.753606 48 80 0 0.3909091 0 0 0 1 
i 3 70.44582 4.506991 76 80 0 0.7545455 0 0 0 1 
i 4 71.0285 5.370032 55 80 0 0.8272727 0 0 0 1 
i 14 71.11426 4.746725 71 80 0 0.3181818 0 0 0 1 
i 4 71.14641 5.561819 52 80 0 0.8272727 0 0 0 1 
i 15 71.47811 5.082352 64 80 0 0.3909091 0 0 0 1 
i 2 71.86781 5.801552 47 80 0 0.6818182 0 0 0 1 
i 15 72.03051 6.041286 43 80 0 0.3909091 0 0 0 1 
i 15 73.40519 5.226192 59 80 0 0.3909091 0 0 0 1 
i 2 75.06743 5.465925 54 80 0 0.6818182 0 0 0 1 
i 10 75.1721 4.506991 74 80 0 0.1 0 0 0 1 
i 11 75.42939 6.041286 42 80 0 0.1727273 0 0 0 1 
i 2 76.06186 4.459044 74 80 0 0.6818182 0 0 0 1 
i 11 76.72083 8.689699 74 80 0 0.1727273 0 0 0 1 
i 15 76.75174 5.465925 54 80 0 0.3909091 0 0 0 1 
i 10 76.8993 4.842618 67 80 0 0.1 0 0 0 1 
i 13 76.95289 5.178245 62 80 0 0.2454545 0 0 0 1 
i 2 77.27071 5.657712 50 80 0 0.6818182 0 0 0 1 
i 18 77.29846 5.465925 54 80 0 0.6090909 0 0 0 1 
i 17 77.33566 5.322085 59 80 0 0.5363636 0 0 0 1 
i 4 77.79599 5.609765 50 80 0 0.8272727 0 0 0 1 
i 17 77.85337 5.274138 57 80 0 0.5363636 0 0 0 1 
i 4 78.70153 5.322085 57 80 0 0.8272727 0 0 0 1 
i 2 78.85035 6.233073 38 80 0 0.6818182 0 0 0 1 
i 10 79.2886 4.171364 81 80 0 0.1 0 0 0 1 
i 15 80.77617 5.082352 62 80 0 0.3909091 0 0 0 1 
i 2 81.78511 5.322085 57 80 0 0.6818182 0 0 0 1 
i 11 82.04806 5.370032 57 80 0 0.1727273 0 0 0 1 
i 18 82.52858 4.650831 69 80 0 0.6090909 0 0 0 1 
i 5 83.00593 5.753606 50 80 0 0.9 0 0 0 1 
i 2 83.81499 5.993339 43 80 0 0.6818182 0 0 0 1 
i 11 84.38126 4.890565 66 80 0 0.1727273 0 0 0 1 
i 4 85.00238 4.602884 74 80 0 0.8272727 0 0 0 1 
i 16 85.38516 5.226192 59 80 0 0.4636364 0 0 0 1 
i 14 86.96604 5.417979 55 80 0 0.3181818 0 0 0 1 
i 15 86.96605 5.370032 55 80 0 0.3909091 0 0 0 1 
i 11 87.68492 5.561819 54 80 0 0.1727273 0 0 0 1 
i 2 87.72906 4.506991 74 80 0 0.6818182 0 0 0 1 
i 2 87.81103 4.171364 83 80 0 0.6818182 0 0 0 1 
i 14 88.26065 6.089233 40 80 0 0.3181818 0 0 0 1 
i 10 88.31741 5.465925 55 80 0 0.1 0 0 0 1 
i 2 88.38866 4.650831 71 80 0 0.6818182 0 0 0 1 
i 3 88.73801 5.609765 52 80 0 0.7545455 0 0 0 1 
i 5 89.78416 5.274138 59 80 0 0.9 0 0 0 1 
i 14 90.09378 4.938511 64 80 0 0.3181818 0 0 0 1 
i 5 90.457 5.513872 52 80 0 0.9 0 0 0 1 
i 3 91.13993 5.226192 59 80 0 0.7545455 0 0 0 1 
i 4 91.30514 6.99569 55 80 0 0.8272727 0 0 0 1 
i 11 91.46343 5.993339 43 80 0 0.1727273 0 0 0 1 
i 4 91.54287 4.650831 71 80 0 0.8272727 0 0 0 1 
i 2 91.83295 5.561819 52 80 0 0.6818182 0 0 0 1 
i 18 92.03663 5.130298 60 80 0 0.6090909 0 0 0 1 
i 18 92.25418 5.657712 52 80 0 0.6090909 0 0 0 1 
i 15 92.43453 4.315204 79 80 0 0.3909091 0 0 0 1 
i 17 94.74754 5.178245 62 80 0 0.5363636 0 0 0 1 
i 10 94.87051 5.178245 62 80 0 0.1 0 0 0 1 
i 10 96.02574 5.370032 55 80 0 0.1 0 0 0 1 
i 3 96.15753 4.459044 74 80 0 0.7545455 0 0 0 1 
i 4 96.4577 5.226192 59 80 0 0.8272727 0 0 0 1 
i 17 96.94893 8.319453 50 80 0 0.5363636 0 0 0 1 
i 11 97.40043 4.459044 74 80 0 0.1727273 0 0 0 1 
i 10 97.72581 5.274138 59 80 0 0.1 0 0 0 1 
i 17 98.29966 5.897446 47 80 0 0.5363636 0 0 0 1 
i 13 98.74864 5.705659 50 80 0 0.2454545 0 0 0 1 
i 2 98.79845 5.561819 53 80 0 0.6818182 0 0 0 1 
i 13 99.89315 4.219311 81 80 0 0.2454545 0 0 0 1 
i 4 100.8334 6.796842 65 80 0 0.8272727 0 0 0 1 
i 11 101.0825 4.411098 77 80 0 0.1727273 0 0 0 1 
i 11 101.9022 5.753606 50 80 0 0.1727273 0 0 0 1 
i 5 101.9684 4.890565 65 80 0 0.9 0 0 0 1 
i 11 102.3096 5.849499 45 80 0 0.1727273 0 0 0 1 
i 18 103.0291 5.322085 57 80 0 0.6090909 0 0 0 1 
i 3 103.1552 5.897446 45 80 0 0.7545455 0 0 0 1 
i 2 103.7366 4.842618 67 80 0 0.6818182 0 0 0 1 
i 13 103.975 5.945392 43 80 0 0.2454545 0 0 0 1 
i 10 104.0809 5.130298 62 80 0 0.1 0 0 0 1 
i 10 104.2058 5.897446 47 80 0 0.1 0 0 0 1 
i 5 104.8963 4.363151 76 80 0 0.9 0 0 0 1 
i 14 105.2008 4.411098 76 80 0 0.3181818 0 0 0 1 
i 14 105.6858 5.226192 59 80 0 0.3181818 0 0 0 1 
i 13 105.8283 5.322085 59 80 0 0.2454545 0 0 0 1 
i 4 105.9531 5.465925 55 80 0 0.8272727 0 0 0 1 
i 2 105.9544 6.185126 38 80 0 0.6818182 0 0 0 1 
i 14 106.3309 5.178245 62 80 0 0.3181818 0 0 0 1 
i 15 106.6707 4.794671 67 80 0 0.3909091 0 0 0 1 
i 17 106.7363 5.705659 50 80 0 0.5363636 0 0 0 1 
i 11 107.3562 5.178245 62 80 0 0.1727273 0 0 0 1 
i 16 107.5422 4.890565 67 80 0 0.4636364 0 0 0 1 
i 14 109.0802 5.897446 45 80 0 0.3181818 0 0 0 1 
i 2 109.6125 5.178245 60 80 0 0.6818182 0 0 0 1 
i 4 109.7846 6.391242 43 80 0 0.8272727 0 0 0 1 
i 5 110.0589 5.130298 60 80 0 0.9 0 0 0 1 
i 15 110.1762 6.254444 69 80 0 0.3909091 0 0 0 1 
i 3 110.2929 4.075471 81 80 0 0.7545455 0 0 0 1 
i 14 110.6624 5.178245 60 80 0 0.3181818 0 0 0 1 
i 14 110.74 5.705659 48 80 0 0.3181818 0 0 0 1 
i 10 111.6266 4.554938 72 80 0 0.1 0 0 0 1 
i 11 111.9847 5.082352 64 80 0 0.1727273 0 0 0 1 
i 14 112.0837 5.993339 43 80 0 0.3181818 0 0 0 1 
i 3 112.1613 7.88609 55 80 0 0.7545455 0 0 0 1 
i 15 112.2729 5.082352 64 80 0 0.3909091 0 0 0 1 
i 2 112.4589 4.986458 64 80 0 0.6818182 0 0 0 1 
i 11 112.5498 5.609765 52 80 0 0.1727273 0 0 0 1 
i 10 112.7478 5.226192 57 80 0 0.1 0 0 0 1 
i 11 112.8455 4.650831 69 80 0 0.1727273 0 0 0 1 
i 10 113.4187 6.376913 33 80 0 0.1 0 0 0 1 
i 2 113.5732 3.979577 84 80 0 0.6818182 0 0 0 1 
i 14 113.9017 6.089233 40 80 0 0.3181818 0 0 0 1 
i 17 114.4497 5.993339 43 80 0 0.5363636 0 0 0 1 
i 18 114.7038 5.753606 48 80 0 0.6090909 0 0 0 1 
i 16 115.5949 4.746725 69 80 0 0.4636364 0 0 0 1 
i 5 115.7027 6.089233 40 80 0 0.9 0 0 0 1 
i 3 116.1529 5.609765 52 80 0 0.7545455 0 0 0 1 
i 13 117.0339 4.554938 72 80 0 0.2454545 0 0 0 1 
i 3 118.0605 4.554938 72 80 0 0.7545455 0 0 0 1 
i 2 118.2106 8.115511 60 80 0 0.6818182 0 0 0 1 
i 2 118.3562 5.322085 57 80 0 0.6818182 0 0 0 1 
i 15 118.5126 5.705659 48 80 0 0.3909091 0 0 0 1 
i 13 118.5618 6.259056 60 80 0 0.2454545 0 0 0 1 
i 14 118.8853 5.849499 45 80 0 0.3181818 0 0 0 1 
i 5 119.8217 5.945392 43 80 0 0.9 0 0 0 1 
i 11 119.9377 4.027524 84 80 0 0.1727273 0 0 0 1 
i 3 119.9995 5.130298 60 80 0 0.7545455 0 0 0 1 
i 11 120.3438 4.315204 79 80 0 0.1727273 0 0 0 1 
i 3 120.6547 5.034405 64 80 0 0.7545455 0 0 0 1 
i 2 120.8578 5.993339 43 80 0 0.6818182 0 0 0 1 
i 13 121.1926 7.520172 64 80 0 0.2454545 0 0 0 1 
i 11 121.1977 7.865275 55 80 0 0.1727273 0 0 0 1 
i 4 121.2582 5.897446 45 80 0 0.8272727 0 0 0 1 
i 17 121.4196 5.609765 52 80 0 0.5363636 0 0 0 1 
i 13 121.4732 4.698778 69 80 0 0.2454545 0 0 0 1 
i 2 122.6007 4.123417 81 80 0 0.6818182 0 0 0 1 
i 5 123.0825 5.130298 60 80 0 0.9 0 0 0 1 
i 18 123.3461 5.849499 45 80 0 0.6090909 0 0 0 1 
i 15 123.3505 4.746725 69 80 0 0.3909091 0 0 0 1 
i 13 124.5688 5.513872 53 80 0 0.2454545 0 0 0 1 
i 14 125.0531 4.698778 69 80 0 0.3181818 0 0 0 1 
i 11 125.1679 6.472806 33 80 0 0.1727273 0 0 0 1 
i 11 125.4983 5.705659 50 80 0 0.1727273 0 0 0 1 
i 10 125.5664 5.034405 62 80 0 0.1 0 0 0 1 
i 4 126.2437 6.42486 33 80 0 0.8272727 0 0 0 1 
i 2 127.1839 5.082352 62 80 0 0.6818182 0 0 0 1 
i 13 128.3328 3.93163 86 80 0 0.2454545 0 0 0 1 
i 18 128.6916 5.226192 59 80 0 0.6090909 0 0 0 1 
i 10 128.8467 4.123417 81 80 0 0.1 0 0 0 1 
i 5 130.0638 5.034405 64 80 0 0.9 0 0 0 1 
i 13 130.6786 5.322085 57 80 0 0.2454545 0 0 0 1 
i 4 131.6176 8.289277 45 80 0 0.8272727 0 0 0 1 
i 3 132.5647 4.027524 84 80 0 0.7545455 0 0 0 1 
i 2 133.0131 5.034405 64 80 0 0.6818182 0 0 0 1 
i 3 133.0238 4.794671 69 80 0 0.7545455 0 0 0 1 
i 11 133.1284 4.171364 81 80 0 0.1727273 0 0 0 1 
i 4 133.5661 6.682487 77 80 0 0.8272727 0 0 0 1 
i 10 134.1418 3.883684 88 80 0 0.1 0 0 0 1 
i 10 134.1462 5.034405 64 80 0 0.1 0 0 0 1 
i 14 134.5277 5.753606 48 80 0 0.3181818 0 0 0 1 
i 17 134.7333 4.746725 69 80 0 0.5363636 0 0 0 1 
i 14 134.8172 6.041286 41 80 0 0.3181818 0 0 0 1 
i 5 134.9357 5.274138 59 80 0 0.9 0 0 0 1 
i 11 135.2939 5.417979 55 80 0 0.1727273 0 0 0 1 
i 11 136.1446 5.801552 47 80 0 0.1727273 0 0 0 1 
i 2 136.1931 5.561819 53 80 0 0.6818182 0 0 0 1 
i 4 136.4283 5.465925 53 80 0 0.8272727 0 0 0 1 
i 2 136.528 6.42486 35 80 0 0.6818182 0 0 0 1 
i 10 136.6553 5.034405 62 80 0 0.1 0 0 0 1 
i 14 136.8508 6.208509 65 80 0 0.3181818 0 0 0 1 
i 4 137.5054 4.890565 65 80 0 0.8272727 0 0 0 1 
i 3 137.8774 5.034405 62 80 0 0.7545455 0 0 0 1 
i 14 138.1921 5.993339 43 80 0 0.3181818 0 0 0 1 
i 15 138.2501 6.376913 35 80 0 0.3909091 0 0 0 1 
i 13 138.2999 5.657712 50 80 0 0.2454545 0 0 0 1 
i 3 138.4317 4.650831 71 80 0 0.7545455 0 0 0 1 
i 14 138.4551 5.465925 53 80 0 0.3181818 0 0 0 1 
i 2 139.2282 5.226192 59 80 0 0.6818182 0 0 0 1 
i 4 139.4312 6.281019 38 80 0 0.8272727 0 0 0 1 
i 5 139.9773 5.370032 55 80 0 0.9 0 0 0 1 
i 14 140.2812 5.801552 45 80 0 0.3181818 0 0 0 1 
i 14 140.4786 7.017749 57 80 0 0.3181818 0 0 0 1 
i 10 140.5322 4.650831 69 80 0 0.1 0 0 0 1 
i 2 140.7094 4.506991 74 80 0 0.6818182 0 0 0 1 
i 13 140.9894 4.794671 69 80 0 0.2454545 0 0 0 1 
i 2 141.6301 4.986458 66 80 0 0.6818182 0 0 0 1 
i 13 142.3357 6.233073 38 80 0 0.2454545 0 0 0 1 
i 18 142.3943 3.93163 86 80 0 0.6090909 0 0 0 1 
i 3 142.7178 4.171364 81 80 0 0.7545455 0 0 0 1 
i 2 142.8036 4.554938 73 80 0 0.6818182 0 0 0 1 
i 13 142.9499 4.411098 78 80 0 0.2454545 0 0 0 1 
i 18 142.9631 3.835737 90 80 0 0.6090909 0 0 0 1 
i 18 144.1083 5.705659 49 80 0 0.6090909 0 0 0 1 
i 5 144.1247 4.986974 69 80 0 0.9 0 0 0 1 
i 13 144.9955 4.938511 66 80 0 0.2454545 0 0 0 1 
i 4 146.0095 4.794671 68 80 0 0.8272727 0 0 0 1 
i 10 146.1167 5.609765 50 80 0 0.1 0 0 0 1 
i 18 146.2378 5.849499 47 80 0 0.6090909 0 0 0 1 
i 11 146.8236 4.459044 74 80 0 0.1727273 0 0 0 1 
i 4 147.0998 3.883684 86 80 0 0.8272727 0 0 0 1 
i 15 147.125 4.842618 68 80 0 0.3909091 0 0 0 1 
i 2 147.2102 4.650831 71 80 0 0.6818182 0 0 0 1 
i 4 147.2903 5.513872 53 80 0 0.8272727 0 0 0 1 
i 14 147.6093 5.178245 62 80 0 0.3181818 0 0 0 1 
i 2 147.6711 7.249353 50 80 0 0.6818182 0 0 0 1 
i 4 147.6762 4.554938 74 80 0 0.8272727 0 0 0 1 
i 18 148.4329 3.739844 89 80 0 0.6090909 0 0 0 1 
i 14 148.4354 5.753606 50 80 0 0.3181818 0 0 0 1 
i 11 148.6359 5.657712 50 80 0 0.1727273 0 0 0 1 
i 16 149.2798 4.650831 71 80 0 0.4636364 0 0 0 1 
i 13 149.6411 4.219311 80 80 0 0.2454545 0 0 0 1 
i 2 149.8208 4.506991 74 80 0 0.6818182 0 0 0 1 
i 15 149.8719 5.657712 50 80 0 0.3909091 0 0 0 1 
i 13 149.9009 5.705659 50 80 0 0.2454545 0 0 0 1 
i 13 149.9224 9.466676 41 80 0 0.2454545 0 0 0 1 
i 4 150.0441 5.082352 62 80 0 0.8272727 0 0 0 1 
i 3 150.0819 4.746725 68 80 0 0.7545455 0 0 0 1 
i 5 150.4792 4.938511 65 80 0 0.9 0 0 0 1 
i 4 150.6601 5.226192 57 80 0 0.8272727 0 0 0 1 
i 18 151.2844 5.034405 65 80 0 0.6090909 0 0 0 1 
i 10 151.4137 5.417979 54 80 0 0.1 0 0 0 1 
i 3 151.7454 4.363151 77 80 0 0.7545455 0 0 0 1 
i 5 151.9699 5.897446 45 80 0 0.9 0 0 0 1 
i 10 151.9781 4.554938 73 80 0 0.1 0 0 0 1 
i 17 152.4996 4.171364 81 80 0 0.5363636 0 0 0 1 
i 17 152.5525 3.835737 89 80 0 0.5363636 0 0 0 1 
i 10 152.946 4.171364 81 80 0 0.1 0 0 0 1 
i 2 153.3326 5.561819 53 80 0 0.6818182 0 0 0 1 
i 10 153.4757 4.938511 65 80 0 0.1 0 0 0 1 
i 15 153.8875 4.027524 85 80 0 0.3909091 0 0 0 1 
i 2 153.9184 4.459044 77 80 0 0.6818182 0 0 0 1 
i 2 154.3504 5.082352 61 80 0 0.6818182 0 0 0 1 
i 2 154.5584 5.417979 54 80 0 0.6818182 0 0 0 1 
i 10 154.7766 5.657712 49 80 0 0.1 0 0 0 1 
i 11 154.8208 5.993339 42 80 0 0.1727273 0 0 0 1 
i 14 154.9355 5.082352 61 80 0 0.3181818 0 0 0 1 
i 14 155.2704 5.226192 57 80 0 0.3181818 0 0 0 1 
i 14 155.6538 5.609765 53 80 0 0.3181818 0 0 0 1 
i 2 155.8606 5.657712 49 80 0 0.6818182 0 0 0 1 
i 11 156.0189 6.472806 32 80 0 0.1727273 0 0 0 1 
i 11 157.2202 6.233073 37 80 0 0.1727273 0 0 0 1 
i 3 157.2725 4.938511 65 80 0 0.7545455 0 0 0 1 
i 10 157.3709 4.746725 68 80 0 0.1 0 0 0 1 
i 14 157.4434 4.315204 77 80 0 0.3181818 0 0 0 1 
i 4 157.7927 4.938511 65 80 0 0.8272727 0 0 0 1 
i 11 158.1093 6.376913 35 80 0 0.1727273 0 0 0 1 
i 15 158.3275 6.42486 35 80 0 0.3909091 0 0 0 1 
i 11 158.3483 4.315204 77 80 0 0.1727273 0 0 0 1 
i 10 158.4378 6.041286 41 80 0 0.1 0 0 0 1 
i 15 158.6888 6.233073 37 80 0 0.3909091 0 0 0 1 
i 3 159.5344 4.411098 77 80 0 0.7545455 0 0 0 1 
i 13 159.8895 5.657712 49 80 0 0.2454545 0 0 0 1 
i 10 160.7029 4.315204 77 80 0 0.1 0 0 0 1 
i 4 160.8227 5.370032 56 80 0 0.8272727 0 0 0 1 
i 10 161.0195 6.472806 32 80 0 0.1 0 0 0 1 
i 4 161.3253 6.185126 38 80 0 0.8272727 0 0 0 1 
i 10 161.6589 8.042606 78 80 0 0.1 0 0 0 1 
i 15 161.6961 4.363151 78 80 0 0.3909091 0 0 0 1 
i 4 162.0089 5.130298 62 80 0 0.8272727 0 0 0 1 
i 11 162.7303 4.794671 68 80 0 0.1727273 0 0 0 1 
i 15 163.0191 4.459044 74 80 0 0.3909091 0 0 0 1 
i 18 163.1332 5.993339 42 80 0 0.6090909 0 0 0 1 
i 2 163.2619 5.417979 54 80 0 0.6818182 0 0 0 1 
i 11 163.3943 4.411098 78 80 0 0.1727273 0 0 0 1 
i 18 163.4454 5.178245 62 80 0 0.6090909 0 0 0 1 
i 4 163.6219 6.376913 35 80 0 0.8272727 0 0 0 1 
i 3 164.0053 4.171364 80 80 0 0.7545455 0 0 0 1 
i 3 164.0356 4.506991 74 80 0 0.7545455 0 0 0 1 
i 18 164.1573 3.979577 86 80 0 0.6090909 0 0 0 1 
i 11 164.5161 7.320336 90 80 0 0.1727273 0 0 0 1 
i 3 164.5476 3.93163 86 80 0 0.7545455 0 0 0 1 
i 18 164.6025 4.938511 66 80 0 0.6090909 0 0 0 1 
i 2 165.1423 6.376913 35 80 0 0.6818182 0 0 0 1 
i 14 165.4986 5.945392 44 80 0 0.3181818 0 0 0 1 
i 11 165.8221 5.178245 62 80 0 0.1727273 0 0 0 1 
i 10 166.1638 5.274138 59 80 0 0.1 0 0 0 1 
i 5 166.4199 5.609765 50 80 0 0.9 0 0 0 1 
i 13 166.4955 4.123417 83 80 0 0.2454545 0 0 0 1 
i 11 166.7509 6.376913 35 80 0 0.1727273 0 0 0 1 
i 11 167.0006 4.986458 66 80 0 0.1727273 0 0 0 1 
i 11 167.1545 4.554938 74 80 0 0.1727273 0 0 0 1 
i 2 167.3336 4.219311 80 80 0 0.6818182 0 0 0 1 
i 18 167.5518 5.370032 56 80 0 0.6090909 0 0 0 1 
i 11 167.7088 5.465925 54 80 0 0.1727273 0 0 0 1 
i 4 167.9446 6.13575 50 80 0 0.8272727 0 0 0 1 
i 15 168.2498 4.602884 74 80 0 0.3909091 0 0 0 1 
i 10 168.6616 4.123417 83 80 0 0.1 0 0 0 1 
i 14 168.7594 6.233073 38 80 0 0.3181818 0 0 0 1 
i 14 169.5413 4.363151 78 80 0 0.3181818 0 0 0 1 
i 17 169.6252 6.616646 30 80 0 0.5363636 0 0 0 1 
i 2 169.7084 3.691897 90 80 0 0.6818182 0 0 0 1 
i 4 169.8124 4.746725 68 80 0 0.8272727 0 0 0 1 
i 13 170.385 5.753606 50 80 0 0.2454545 0 0 0 1 
i 10 170.5515 5.178245 62 80 0 0.1 0 0 0 1 
i 5 170.699 4.075471 83 80 0 0.9 0 0 0 1 
i 14 171.1972 4.554938 73 80 0 0.3181818 0 0 0 1 
i 3 171.2168 3.739844 89 80 0 0.7545455 0 0 0 1 
i 11 171.399 6.520753 32 80 0 0.1727273 0 0 0 1 
i 2 171.795 5.849499 45 80 0 0.6818182 0 0 0 1 
i 16 171.8701 4.816413 81 80 0 0.4636364 0 0 0 1 
i 18 171.8934 6.328966 37 80 0 0.6090909 0 0 0 1 
i 11 172.3089 4.890565 65 80 0 0.1727273 0 0 0 1 
i 18 172.3159 4.506991 73 80 0 0.6090909 0 0 0 1 
i 3 172.4332 5.034405 65 80 0 0.7545455 0 0 0 1 
i 4 172.7863 6.42486 33 80 0 0.8272727 0 0 0 1 
i 15 172.8355 3.835737 89 80 0 0.3909091 0 0 0 1 
i 18 172.8998 5.034405 65 80 0 0.6090909 0 0 0 1 
i 2 173.2946 6.233073 37 80 0 0.6818182 0 0 0 1 
i 11 173.7423 6.233073 37 80 0 0.1727273 0 0 0 1 
i 18 174.2436 5.417979 56 80 0 0.6090909 0 0 0 1 
i 4 174.2928 6.714941 65 80 0 0.8272727 0 0 0 1 
i 13 174.7342 6.233073 37 80 0 0.2454545 0 0 0 1 
i 10 174.8836 4.698778 69 80 0 0.1 0 0 0 1 
i 15 175.4051 3.93163 85 80 0 0.3909091 0 0 0 1 
i 15 175.4512 6.71254 29 80 0 0.3909091 0 0 0 1 
i 13 175.4821 4.219311 80 80 0 0.2454545 0 0 0 1 
i 15 175.6252 5.274138 57 80 0 0.3909091 0 0 0 1 
i 2 175.6366 4.842618 68 80 0 0.6818182 0 0 0 1 
i 5 175.7173 4.554938 73 80 0 0.9 0 0 0 1 
i 10 176.066 4.938511 65 80 0 0.1 0 0 0 1 
i 4 176.073 6.185126 41 80 0 0.8272727 0 0 0 1 
i 14 176.6531 4.267257 80 80 0 0.3181818 0 0 0 1 
i 2 176.6985 7.501255 65 80 0 0.6818182 0 0 0 1 
i 5 177.2534 4.986458 65 80 0 0.9 0 0 0 1 
i 5 177.6053 3.548057 95 80 0 0.9 0 0 0 1 
i 2 177.8392 6.67171 80 80 0 0.6818182 0 0 0 1 
i 3 177.9918 5.274138 59 80 0 0.7545455 0 0 0 1 
i 15 178.0631 5.274138 59 80 0 0.3909091 0 0 0 1 
i 3 178.3916 6.233073 38 80 0 0.7545455 0 0 0 1 
i 2 178.7252 5.513872 53 80 0 0.6818182 0 0 0 1 
i 10 178.864 6.376913 35 80 0 0.1 0 0 0 1 
i 4 179.1061 4.602884 74 80 0 0.8272727 0 0 0 1 
i 13 179.224 3.979577 86 80 0 0.2454545 0 0 0 1 
i 5 179.2984 5.034405 62 80 0 0.9 0 0 0 1 
i 15 179.323 5.322085 56 80 0 0.3909091 0 0 0 1 
i 4 179.4151 6.281019 38 80 0 0.8272727 0 0 0 1 
i 18 179.5904 3.691897 92 80 0 0.6090909 0 0 0 1 
i 14 179.9391 5.417979 56 80 0 0.3181818 0 0 0 1 
i 4 180.8207 3.452163 98 80 0 0.8272727 0 0 0 1 
i 2 180.8415 6.264104 62 80 0 0.6818182 0 0 0 1 
i 14 181.6556 10.68942 41 80 0 0.3181818 0 0 0 1 
i 13 181.6738 4.746725 68 80 0 0.2454545 0 0 0 1 
i 13 181.8359 5.513872 53 80 0 0.2454545 0 0 0 1 
i 18 182.3549 4.411098 77 80 0 0.6090909 0 0 0 1 
i 15 182.3978 6.376913 35 80 0 0.3909091 0 0 0 1 
i 5 182.5504 5.370032 56 80 0 0.9 0 0 0 1 
i 18 182.6078 6.089233 41 80 0 0.6090909 0 0 0 1 
i 4 182.6254 3.835737 89 80 0 0.8272727 0 0 0 1 
i 11 182.7219 4.459044 74 80 0 0.1727273 0 0 0 1 
i 4 182.831 4.267257 80 80 0 0.8272727 0 0 0 1 
i 3 182.8739 4.411098 77 80 0 0.7545455 0 0 0 1 
i 10 183.1394 4.938511 65 80 0 0.1 0 0 0 1 
i 4 183.268 5.609765 50 80 0 0.8272727 0 0 0 1 
i 2 183.6482 5.417979 56 80 0 0.6818182 0 0 0 1 
i 16 184.1098 4.602884 74 80 0 0.4636364 0 0 0 1 
i 11 184.4604 4.027524 86 80 0 0.1727273 0 0 0 1 
i 5 184.7644 3.78779 89 80 0 0.9 0 0 0 1 
i 15 184.8968 4.315204 77 80 0 0.3909091 0 0 0 1 
i 14 185.1162 5.226192 59 80 0 0.3181818 0 0 0 1 
i 13 185.1522 5.178245 62 80 0 0.2454545 0 0 0 1 
i 17 185.2335 3.93163 86 80 0 0.5363636 0 0 0 1 
i 15 185.33 9.800065 50 80 0 0.3909091 0 0 0 1 
i 5 185.8578 3.979577 86 80 0 0.9 0 0 0 1 
i 15 185.8711 3.78779 89 80 0 0.3909091 0 0 0 1 
i 16 185.9757 5.082352 62 80 0 0.4636364 0 0 0 1 
i 3 186.0338 4.902982 74 80 0 0.7545455 0 0 0 1 
i 16 186.3819 6.185126 38 80 0 0.4636364 0 0 0 1 
i 13 186.5155 4.171364 80 80 0 0.2454545 0 0 0 1 
i 4 186.5704 5.226192 59 80 0 0.8272727 0 0 0 1 
i 10 186.8933 4.315204 78 80 0 0.1 0 0 0 1 
i 15 187.1253 4.341542 86 80 0 0.3909091 0 0 0 1 
i 2 187.1739 5.322085 57 80 0 0.6818182 0 0 0 1 
i 4 187.3599 4.411098 78 80 0 0.8272727 0 0 0 1 
i 2 187.7332 6.281019 38 80 0 0.6818182 0 0 0 1 
i 18 187.7628 3.691897 90 80 0 0.6090909 0 0 0 1 
i 18 187.8322 5.178245 62 80 0 0.6090909 0 0 0 1 
i 4 187.9646 6.041286 42 80 0 0.8272727 0 0 0 1 
i 17 188.0416 7.761189 57 80 0 0.5363636 0 0 0 1 
i 4 188.6532 3.883684 86 80 0 0.8272727 0 0 0 1 
i 17 188.8626 5.178245 62 80 0 0.5363636 0 0 0 1 
i 11 188.9263 4.794671 69 80 0 0.1727273 0 0 0 1 
i 2 189.6262 5.417979 54 80 0 0.6818182 0 0 0 1 
i 4 189.7902 4.938511 66 80 0 0.8272727 0 0 0 1 
i 13 189.8463 4.027524 86 80 0 0.2454545 0 0 0 1 
i 11 189.8759 5.178245 62 80 0 0.1727273 0 0 0 1 
i 18 189.9233 6.376913 35 80 0 0.6090909 0 0 0 1 
i 14 190.0197 4.746725 69 80 0 0.3181818 0 0 0 1 
i 3 190.0349 5.513872 54 80 0 0.7545455 0 0 0 1 
i 14 190.4233 5.705659 50 80 0 0.3181818 0 0 0 1 
i 14 190.6011 6.281019 38 80 0 0.3181818 0 0 0 1 
i 11 190.6976 4.267257 78 80 0 0.1727273 0 0 0 1 
i 11 190.7815 4.554938 74 80 0 0.1727273 0 0 0 1 
i 13 191.233 4.411098 78 80 0 0.2454545 0 0 0 1 
i 11 191.3761 6.137179 42 80 0 0.1727273 0 0 0 1 
i 2 191.4833 4.027524 86 80 0 0.6818182 0 0 0 1 
i 4 191.8302 5.513872 54 80 0 0.8272727 0 0 0 1 
i 18 191.9058 4.794671 67 80 0 0.6090909 0 0 0 1 
i 5 191.9872 3.835737 88 80 0 0.9 0 0 0 1 
i 11 192.322 6.185126 38 80 0 0.1727273 0 0 0 1 
i 10 192.4072 6.137179 40 80 0 0.1 0 0 0 1 
i 10 192.5251 4.411098 76 80 0 0.1 0 0 0 1 
i 17 192.7363 4.842618 67 80 0 0.5363636 0 0 0 1 
i 15 192.9627 4.027524 86 80 0 0.3909091 0 0 0 1 
i 17 193.5132 8.02778 38 80 0 0.5363636 0 0 0 1 
i 4 193.8323 6.185126 38 80 0 0.8272727 0 0 0 1 
i 14 193.9981 6.5687 31 80 0 0.3181818 0 0 0 1 
i 2 194.0379 5.274138 59 80 0 0.6818182 0 0 0 1 
i 17 194.041 6.664593 28 80 0 0.5363636 0 0 0 1 
i 10 194.3241 4.315204 79 80 0 0.1 0 0 0 1 
i 4 194.4811 4.411098 76 80 0 0.8272727 0 0 0 1 
i 2 194.654 5.465925 55 80 0 0.6818182 0 0 0 1 
i 11 195.6698 5.849499 47 80 0 0.1727273 0 0 0 1 
i 11 196.2727 6.511055 43 80 0 0.1727273 0 0 0 1 
i 14 196.2828 5.849499 47 80 0 0.3181818 0 0 0 1 
i 2 196.3086 4.219311 79 80 0 0.6818182 0 0 0 1 
i 17 196.4776 5.274138 59 80 0 0.5363636 0 0 0 1 
i 10 196.6813 3.93163 86 80 0 0.1 0 0 0 1 
i 4 197.3012 6.041286 43 80 0 0.8272727 0 0 0 1 
i 18 197.3617 4.842618 67 80 0 0.6090909 0 0 0 1 
i 4 197.6064 6.233073 40 80 0 0.8272727 0 0 0 1 
i 10 197.9942 3.78779 88 80 0 0.1 0 0 0 1 
i 2 198.0156 5.226192 57 80 0 0.6818182 0 0 0 1 
i 13 198.1291 3.979577 84 80 0 0.2454545 0 0 0 1 
i 17 198.8613 6.233073 40 80 0 0.5363636 0 0 0 1 
i 16 199.5076 6.328966 36 80 0 0.4636364 0 0 0 1 
i 15 199.9957 5.130298 60 80 0 0.3909091 0 0 0 1 
i 10 200.1149 6.328966 36 80 0 0.1 0 0 0 1 
i 18 200.3822 5.370032 55 80 0 0.6090909 0 0 0 1 
i 5 200.6288 6.764313 55 80 0 0.9 0 0 0 1 
i 10 200.9145 5.945392 43 80 0 0.1 0 0 0 1 
i 17 201.0317 4.027524 84 80 0 0.5363636 0 0 0 1 
i 11 201.5066 4.363151 76 80 0 0.1727273 0 0 0 1 
i 11 201.8112 5.753606 48 80 0 0.1727273 0 0 0 1 
i 10 201.9839 4.315204 79 80 0 0.1 0 0 0 1 
i 3 202.1592 3.548057 93 80 0 0.7545455 0 0 0 1 
i 14 203.0503 4.650831 71 80 0 0.3181818 0 0 0 1 
i 18 203.3397 8.89299 62 80 0 0.6090909 0 0 0 1 
i 10 203.766 6.328966 38 80 0 0.1 0 0 0 1 
i 16 203.8536 6.42486 33 80 0 0.4636364 0 0 0 1 
i 14 203.8808 6.089233 42 80 0 0.3181818 0 0 0 1 
i 14 204.9256 5.609765 50 80 0 0.3181818 0 0 0 1 
i 10 204.954 4.746725 69 80 0 0.1 0 0 0 1 
i 16 205.0808 5.034405 62 80 0 0.4636364 0 0 0 1 
i 2 205.1419 4.459044 74 80 0 0.6818182 0 0 0 1 
i 11 205.2674 4.411098 78 80 0 0.1727273 0 0 0 1 
i 13 205.4471 3.548057 93 80 0 0.2454545 0 0 0 1 
i 18 205.5638 4.506991 74 80 0 0.6090909 0 0 0 1 
i 2 206.0809 5.945392 45 80 0 0.6818182 0 0 0 1 
i 3 206.096 5.897446 45 80 0 0.7545455 0 0 0 1 
i 11 206.2284 6.185126 38 80 0 0.1727273 0 0 0 1 
i 18 206.3388 5.945392 45 80 0 0.6090909 0 0 0 1 
i 10 206.5242 4.890565 66 80 0 0.1 0 0 0 1 
i 5 206.8502 3.64395 93 80 0 0.9 0 0 0 1 
i 18 207.1188 5.705659 50 80 0 0.6090909 0 0 0 1 
i 4 207.2065 5.849499 45 80 0 0.8272727 0 0 0 1 
i 15 207.5533 6.472806 35 80 0 0.3909091 0 0 0 1 
i 15 207.7747 6.664593 28 80 0 0.3909091 0 0 0 1 
i 2 207.7784 6.472806 35 80 0 0.6818182 0 0 0 1 
i 18 207.8989 4.842618 67 80 0 0.6090909 0 0 0 1 
i 2 208.2116 4.219311 79 80 0 0.6818182 0 0 0 1 
i 4 208.2923 9.142666 64 80 0 0.8272727 0 0 0 1 
i 17 208.4841 6.5687 31 80 0 0.5363636 0 0 0 1 
i 14 209.8978 3.691897 91 80 0 0.3181818 0 0 0 1 
i 5 210.111 5.130298 60 80 0 0.9 0 0 0 1 
i 5 210.1135 4.554938 72 80 0 0.9 0 0 0 1 
i 2 210.3399 4.554938 72 80 0 0.6818182 0 0 0 1 
i 2 210.3475 5.465925 55 80 0 0.6818182 0 0 0 1 
i 11 210.3973 5.274138 59 80 0 0.1727273 0 0 0 1 
i 5 211.1836 5.034405 64 80 0 0.9 0 0 0 1 
i 11 211.3318 8.255046 83 80 0 0.1727273 0 0 0 1 
i 3 211.859 5.657712 52 80 0 0.7545455 0 0 0 1 
i 16 211.8678 4.650831 71 80 0 0.4636364 0 0 0 1 
i 18 212.2033 3.78779 88 80 0 0.6090909 0 0 0 1 
i 15 212.6951 4.554938 74 80 0 0.3909091 0 0 0 1 
i 2 212.7891 4.301913 79 80 0 0.6818182 0 0 0 1 
i 2 212.9682 5.082352 62 80 0 0.6818182 0 0 0 1 
i 5 213.0539 5.130298 62 80 0 0.9 0 0 0 1 
i 10 213.2009 5.561819 54 80 0 0.1 0 0 0 1 
i 15 213.2557 4.363151 78 80 0 0.3909091 0 0 0 1 
i 15 213.4209 5.178245 62 80 0 0.3909091 0 0 0 1 
i 5 213.8605 5.226192 59 80 0 0.9 0 0 0 1 
i 11 213.9702 5.705659 50 80 0 0.1727273 0 0 0 1 
i 18 214.2723 6.616646 30 80 0 0.6090909 0 0 0 1 
i 16 214.5459 5.465925 54 80 0 0.4636364 0 0 0 1 
i 15 214.7446 4.938511 66 80 0 0.3909091 0 0 0 1 
i 10 215.1645 5.226192 59 80 0 0.1 0 0 0 1 
i 2 215.5082 6.376913 35 80 0 0.6818182 0 0 0 1 
i 2 215.5189 6.616646 30 80 0 0.6818182 0 0 0 1 
i 11 216.572 5.990347 66 80 0 0.1727273 0 0 0 1 
i 4 216.7215 5.082352 62 80 0 0.8272727 0 0 0 1 
i 11 216.8665 6.42486 35 80 0 0.1727273 0 0 0 1 
i 4 216.9327 5.753606 50 80 0 0.8272727 0 0 0 1 
i 11 217.021 3.979577 86 80 0 0.1727273 0 0 0 1 
i 15 217.2676 5.753606 50 80 0 0.3909091 0 0 0 1 
i 15 217.4668 8.492327 47 80 0 0.3909091 0 0 0 1 
i 2 217.8117 4.602884 74 80 0 0.6818182 0 0 0 1 
i 17 217.9713 4.171364 83 80 0 0.5363636 0 0 0 1 
i 10 218.4045 4.027524 86 80 0 0.1 0 0 0 1 
i 17 219.1612 5.897446 47 80 0 0.5363636 0 0 0 1 
i 18 219.2243 3.835737 90 80 0 0.6090909 0 0 0 1 
i 18 219.7805 6.185126 38 80 0 0.6090909 0 0 0 1 
i 11 219.9015 4.650831 71 80 0 0.1727273 0 0 0 1 
i 15 220.3581 5.178245 62 80 0 0.3909091 0 0 0 1 
i 11 220.5624 4.506991 74 80 0 0.1727273 0 0 0 1 
i 5 220.5889 6.089233 42 80 0 0.9 0 0 0 1 
i 4 220.6141 4.602884 74 80 0 0.8272727 0 0 0 1 
i 15 221.5587 6.185126 38 80 0 0.3909091 0 0 0 1 
i 18 222.1199 4.698778 71 80 0 0.6090909 0 0 0 1 
i 10 222.3602 5.897446 47 80 0 0.1 0 0 0 1 
i 18 222.6919 5.417979 55 80 0 0.6090909 0 0 0 1 
i 14 222.6969 4.075471 83 80 0 0.3181818 0 0 0 1 
i 18 222.9233 3.979577 86 80 0 0.6090909 0 0 0 1 
i 17 223.2481 6.041286 43 80 0 0.5363636 0 0 0 1 
i 13 223.8679 4.938511 64 80 0 0.2454545 0 0 0 1 
i 11 223.9657 6.281019 36 80 0 0.1727273 0 0 0 1 
i 18 223.9796 4.075471 83 80 0 0.6090909 0 0 0 1 
i 4 224.2627 5.465925 55 80 0 0.8272727 0 0 0 1 
i 11 224.3283 5.801552 47 80 0 0.1727273 0 0 0 1 
i 4 224.4998 4.315204 79 80 0 0.8272727 0 0 0 1 
i 18 224.5257 3.883684 88 80 0 0.6090909 0 0 0 1 
i 13 224.6745 5.705659 48 80 0 0.2454545 0 0 0 1 
i 11 224.9419 5.274138 59 80 0 0.1727273 0 0 0 1 
i 10 225.0484 4.842618 67 80 0 0.1 0 0 0 1 
i 16 225.1588 5.945392 43 80 0 0.4636364 0 0 0 1 
i 11 225.2376 3.739844 91 80 0 0.1727273 0 0 0 1 
i 4 225.7395 4.027524 84 80 0 0.8272727 0 0 0 1 
i 11 226.5694 6.089233 40 80 0 0.1727273 0 0 0 1 
i 16 226.6936 6.089233 40 80 0 0.4636364 0 0 0 1 
i 11 227.0285 4.363151 76 80 0 0.1727273 0 0 0 1 
i 2 227.1741 3.979577 84 80 0 0.6818182 0 0 0 1 
i 14 227.5651 6.041286 43 80 0 0.3181818 0 0 0 1 
i 2 228.1843 4.075471 83 80 0 0.6818182 0 0 0 1 
i 4 228.4694 4.986458 64 80 0 0.8272727 0 0 0 1 
i 13 229.0773 5.465925 55 80 0 0.2454545 0 0 0 1 
i 18 229.1712 3.979577 86 80 0 0.6090909 0 0 0 1 
i 4 229.2229 5.178245 62 80 0 0.8272727 0 0 0 1 
i 4 229.2885 5.513872 52 80 0 0.8272727 0 0 0 1 
i 5 229.3289 6.842115 43 80 0 0.9 0 0 0 1 
i 2 229.7438 5.652164 74 80 0 0.6818182 0 0 0 1 
i 11 229.9355 5.561819 52 80 0 0.1727273 0 0 0 1 
i 5 229.9784 4.986458 64 80 0 0.9 0 0 0 1 
i 4 230.1505 4.650831 71 80 0 0.8272727 0 0 0 1 
i 11 230.474 5.849499 47 80 0 0.1727273 0 0 0 1 
i 13 231.2118 4.171364 83 80 0 0.2454545 0 0 0 1 
i 13 231.3253 5.945392 43 80 0 0.2454545 0 0 0 1 
i 5 231.4237 6.42486 35 80 0 0.9 0 0 0 1 
i 2 231.5624 6.185126 38 80 0 0.6818182 0 0 0 1 
i 15 231.7667 4.650831 71 80 0 0.3909091 0 0 0 1 
i 3 232.4667 6.041286 43 80 0 0.7545455 0 0 0 1 
i 3 232.567 5.417979 55 80 0 0.7545455 0 0 0 1 
i 14 232.9743 4.986458 64 80 0 0.3181818 0 0 0 1 
i 17 232.9857 5.370032 55 80 0 0.5363636 0 0 0 1 
i 4 233.0336 4.027524 86 80 0 0.8272727 0 0 0 1 
i 16 233.1023 5.513872 52 80 0 0.4636364 0 0 0 1 
i 10 233.1477 5.034405 62 80 0 0.1 0 0 0 1 
i 2 233.3867 5.130298 62 80 0 0.6818182 0 0 0 1 
i 5 233.405 6.161077 42 80 0 0.9 0 0 0 1 
i 14 233.4983 5.849499 45 80 0 0.3181818 0 0 0 1 
i 10 233.557 3.883684 86 80 0 0.1 0 0 0 1 
i 10 233.6371 6.472806 33 80 0 0.1 0 0 0 1 
i 14 233.7304 4.890565 66 80 0 0.3181818 0 0 0 1 
i 10 233.7985 3.739844 90 80 0 0.1 0 0 0 1 
i 15 233.9026 10.11576 62 80 0 0.3909091 0 0 0 1 
i 5 234.6044 8.808222 45 80 0 0.9 0 0 0 1 
i 2 234.6788 5.945392 45 80 0 0.6818182 0 0 0 1 
i 4 234.8465 5.178245 62 80 0 0.8272727 0 0 0 1 
i 13 234.955 3.979577 86 80 0 0.2454545 0 0 0 1 
i 11 235.3586 6.808433 26 80 0 0.1727273 0 0 0 1 
i 15 235.4607 5.465925 54 80 0 0.3909091 0 0 0 1 
i 16 235.5604 6.041286 42 80 0 0.4636364 0 0 0 1 
i 10 235.9514 6.85638 26 80 0 0.1 0 0 0 1 
i 3 236.0308 6.185126 38 80 0 0.7545455 0 0 0 1 
i 2 236.4678 4.794671 69 80 0 0.6818182 0 0 0 1 
i 18 236.8241 4.938511 66 80 0 0.6090909 0 0 0 1 
i 3 236.8556 4.411098 78 80 0 0.7545455 0 0 0 1 
i 11 236.9086 5.274138 57 80 0 0.1727273 0 0 0 1 
i 2 237.0051 6.5687 30 80 0 0.6818182 0 0 0 1 
i 5 237.2264 4.363151 78 80 0 0.9 0 0 0 1 
i 5 237.6243 5.753606 50 80 0 0.9 0 0 0 1 
i 4 237.8488 4.075471 83 80 0 0.8272727 0 0 0 1 
i 11 238.1338 4.459044 74 80 0 0.1727273 0 0 0 1 
i 16 238.1654 6.904327 26 80 0 0.4636364 0 0 0 1 
i 2 238.8647 4.602884 74 80 0 0.6818182 0 0 0 1 
i 2 238.9656 4.219311 81 80 0 0.6818182 0 0 0 1 
i 18 239.1869 6.137179 42 80 0 0.6090909 0 0 0 1 
i 5 239.3742 6.281019 38 80 0 0.9 0 0 0 1 
i 14 239.6403 6.281019 38 80 0 0.3181818 0 0 0 1 
i 18 239.9814 7.510537 74 80 0 0.6090909 0 0 0 1 
i 4 240.6101 4.363151 78 80 0 0.8272727 0 0 0 1 
i 14 240.8069 4.794671 69 80 0 0.3181818 0 0 0 1 
i 2 240.9835 6.42486 33 80 0 0.6818182 0 0 0 1 
i 11 241.2281 6.137179 42 80 0 0.1727273 0 0 0 1 
i 2 241.2571 5.801552 47 80 0 0.6818182 0 0 0 1 
i 16 241.5169 3.739844 90 80 0 0.4636364 0 0 0 1 
i 18 241.568 5.274138 57 80 0 0.6090909 0 0 0 1 
i 5 241.6349 5.226192 59 80 0 0.9 0 0 0 1 
i 15 242.2699 5.226192 59 80 0 0.3909091 0 0 0 1 
i 10 242.2894 6.041286 42 80 0 0.1 0 0 0 1 
i 14 242.2944 4.554938 74 80 0 0.3181818 0 0 0 1 
i 2 243.135 5.082352 62 80 0 0.6818182 0 0 0 1 
i 2 243.1382 4.363151 78 80 0 0.6818182 0 0 0 1 
i 10 243.3507 6.616646 30 80 0 0.1 0 0 0 1 
i 15 243.4075 10.09742 33 80 0 0.3909091 0 0 0 1 
i 16 243.4938 6.520753 33 80 0 0.4636364 0 0 0 1 
i 17 243.6647 6.808433 26 80 0 0.5363636 0 0 0 1 
i 11 243.8962 5.513872 54 80 0 0.1727273 0 0 0 1 
i 10 244.0279 5.082352 62 80 0 0.1 0 0 0 1 
i 15 244.6995 4.363151 78 80 0 0.3909091 0 0 0 1 
i 16 244.9404 5.993339 42 80 0 0.4636364 0 0 0 1 
i 17 244.9789 9.260217 54 80 0 0.5363636 0 0 0 1 
i 4 245.2948 7.717554 62 80 0 0.8272727 0 0 0 1 
i 14 246.1625 3.93163 86 80 0 0.3181818 0 0 0 1 
i 15 246.6821 5.801552 47 80 0 0.3909091 0 0 0 1 
i 15 247.6236 5.993339 42 80 0 0.3909091 0 0 0 1 
i 11 247.7314 6.520753 33 80 0 0.1727273 0 0 0 1 
i 15 247.9609 5.897446 45 80 0 0.3909091 0 0 0 1 
i 15 247.9811 5.657712 50 80 0 0.3909091 0 0 0 1 
i 4 248.3191 3.93163 86 80 0 0.8272727 0 0 0 1 
i 4 248.6609 6.42486 33 80 0 0.8272727 0 0 0 1 
i 15 248.7385 5.130298 62 80 0 0.3909091 0 0 0 1 
i 16 248.7851 4.602884 74 80 0 0.4636364 0 0 0 1 
i 2 248.9377 4.746725 69 80 0 0.6818182 0 0 0 1 
i 14 249.5715 6.376913 33 80 0 0.3181818 0 0 0 1 
i 2 249.6932 4.075471 81 80 0 0.6818182 0 0 0 1 
i 10 249.7121 5.753606 49 80 0 0.1 0 0 0 1 
i 13 250.0469 5.897446 45 80 0 0.2454545 0 0 0 1 
i 17 250.18 6.376913 33 80 0 0.5363636 0 0 0 1 
i 18 250.4619 6.041286 42 80 0 0.6090909 0 0 0 1 
i 11 251.583 5.034405 62 80 0 0.1727273 0 0 0 1 
i 18 252.5592 3.835737 90 80 0 0.6090909 0 0 0 1 
i 4 253.169 6.089233 42 80 0 0.8272727 0 0 0 1 
i 10 254.1868 6.664593 30 80 0 0.1 0 0 0 1 
i 4 254.2523 5.034405 62 80 0 0.8272727 0 0 0 1 
i 14 254.5462 6.664593 30 80 0 0.3181818 0 0 0 1 
i 3 254.6919 5.849499 47 80 0 0.7545455 0 0 0 1 
i 2 254.7379 5.993339 43 80 0 0.6818182 0 0 0 1 
i 5 254.7619 4.794671 67 80 0 0.9 0 0 0 1 
i 14 254.9592 7.836077 38 80 0 0.3181818 0 0 0 1 
i 2 255.5217 5.609765 50 80 0 0.6818182 0 0 0 1 
i 4 255.6037 4.459044 74 80 0 0.8272727 0 0 0 1 
i 16 255.6951 6.185126 38 80 0 0.4636364 0 0 0 1 
i 10 255.8194 4.746725 71 80 0 0.1 0 0 0 1 
i 4 255.8232 9.799944 55 80 0 0.8272727 0 0 0 1 
i 5 256.064 4.123417 83 80 0 0.9 0 0 0 1 
i 4 256.0817 5.801552 47 80 0 0.8272727 0 0 0 1 
i 2 256.3068 6.71254 30 80 0 0.6818182 0 0 0 1 
i 2 256.5546 5.322085 59 80 0 0.6818182 0 0 0 1 
i 14 256.5616 5.370032 55 80 0 0.3181818 0 0 0 1 
i 4 256.7445 6.616646 30 80 0 0.8272727 0 0 0 1 
i 10 257.1386 4.075471 83 80 0 0.1 0 0 0 1 
i 5 257.1568 4.459044 74 80 0 0.9 0 0 0 1 
i 2 257.3151 6.42486 35 80 0 0.6818182 0 0 0 1 
i 3 257.5907 5.034405 62 80 0 0.7545455 0 0 0 1 
i 14 258.0321 5.513872 54 80 0 0.3181818 0 0 0 1 
i 14 258.1418 5.226192 59 80 0 0.3181818 0 0 0 1 
i 11 258.2976 5.322085 59 80 0 0.1727273 0 0 0 1 
i 2 258.6223 6.185126 38 80 0 0.6818182 0 0 0 1 
i 2 259.4225 5.034405 64 80 0 0.6818182 0 0 0 1 
i 4 259.9056 3.78779 88 80 0 0.8272727 0 0 0 1 
i 3 260.0166 4.698778 69 80 0 0.7545455 0 0 0 1 
i 11 260.6541 5.513872 52 80 0 0.1727273 0 0 0 1 
i 4 260.8666 4.315204 79 80 0 0.8272727 0 0 0 1 
i 2 260.9921 5.609765 52 80 0 0.6818182 0 0 0 1 
i 17 261.238 6.472806 33 80 0 0.5363636 0 0 0 1 
i 14 261.6448 4.506991 73 80 0 0.3181818 0 0 0 1 
i 5 261.943 5.274138 57 80 0 0.9 0 0 0 1 
i 2 262.1814 5.082352 61 80 0 0.6818182 0 0 0 1 
i 11 262.2993 5.226192 57 80 0 0.1727273 0 0 0 1 
i 14 262.59 4.986458 64 80 0 0.3181818 0 0 0 1 
i 18 262.6077 5.993339 43 80 0 0.6090909 0 0 0 1 
i 14 262.7224 5.561819 52 80 0 0.3181818 0 0 0 1 
i 11 263.1342 3.739844 91 80 0 0.1727273 0 0 0 1 
i 2 263.6475 5.705659 49 80 0 0.6818182 0 0 0 1 
i 3 263.9281 4.075471 81 80 0 0.7545455 0 0 0 1 
i 4 264.0032 5.945392 43 80 0 0.8272727 0 0 0 1 
i 5 264.1034 5.849499 45 80 0 0.9 0 0 0 1 
i 2 264.6684 4.650831 69 80 0 0.6818182 0 0 0 1 
i 14 264.7719 6.089233 42 80 0 0.3181818 0 0 0 1 
i 17 264.8999 6.328966 37 80 0 0.5363636 0 0 0 1 
i 5 265.1395 8.41997 66 80 0 0.9 0 0 0 1 
i 10 265.4869 5.034405 62 80 0 0.1 0 0 0 1 
i 5 265.6982 4.219311 81 80 0 0.9 0 0 0 1 
i 16 266.0911 6.616646 30 80 0 0.4636364 0 0 0 1 
i 3 266.2582 8.695483 69 80 0 0.7545455 0 0 0 1 
i 14 266.5306 5.465925 54 80 0 0.3181818 0 0 0 1 
i 10 266.6737 4.650831 69 80 0 0.1 0 0 0 1 
i 13 266.7103 4.506991 74 80 0 0.2454545 0 0 0 1 
i 14 266.7544 5.609765 50 80 0 0.3181818 0 0 0 1 
i 11 267.0306 6.281019 37 80 0 0.1727273 0 0 0 1 
i 5 267.4134 4.459044 74 80 0 0.9 0 0 0 1 
i 4 267.6032 5.849499 45 80 0 0.8272727 0 0 0 1 
i 3 267.7016 4.459044 74 80 0 0.7545455 0 0 0 1 
i 11 267.7899 6.137179 42 80 0 0.1727273 0 0 0 1 
i 17 268.0207 5.465925 54 80 0 0.5363636 0 0 0 1 
i 2 268.2735 4.602884 73 80 0 0.6818182 0 0 0 1 
i 10 269.0952 5.322085 57 80 0 0.1 0 0 0 1 
i 14 269.3354 5.897446 45 80 0 0.3181818 0 0 0 1 
i 2 269.3512 6.616646 30 80 0 0.6818182 0 0 0 1 
i 2 269.6734 5.178245 61 80 0 0.6818182 0 0 0 1 
i 2 269.8216 6.5687 31 80 0 0.6818182 0 0 0 1 
i 14 271.4322 3.93163 85 80 0 0.3181818 0 0 0 1 
i 14 271.6415 4.650831 69 80 0 0.3181818 0 0 0 1 
i 14 271.9013 4.890565 67 80 0 0.3181818 0 0 0 1 
i 3 272.9235 5.513872 52 80 0 0.7545455 0 0 0 1 
i 2 273.0358 5.993339 43 80 0 0.6818182 0 0 0 1 
i 13 273.3801 5.561819 52 80 0 0.2454545 0 0 0 1 
i 4 273.568 6.281019 37 80 0 0.8272727 0 0 0 1 
i 13 274.2093 5.226192 57 80 0 0.2454545 0 0 0 1 
i 14 274.2282 5.370032 55 80 0 0.3181818 0 0 0 1 
i 4 274.5586 4.890565 67 80 0 0.8272727 0 0 0 1 
i 14 275.3463 6.233073 37 80 0 0.3181818 0 0 0 1 
i 10 275.6054 6.723945 55 80 0 0.1 0 0 0 1 
i 4 275.8513 4.938511 64 80 0 0.8272727 0 0 0 1 
i 10 276.0525 5.082352 61 80 0 0.1 0 0 0 1 
i 14 276.4662 4.650831 71 80 0 0.3181818 0 0 0 1 
i 2 276.4851 6.472806 35 80 0 0.6818182 0 0 0 1 
i 18 277.2374 4.459044 76 80 0 0.6090909 0 0 0 1 
i 4 277.25 6.472806 35 80 0 0.8272727 0 0 0 1 
i 18 277.3749 6.281019 37 80 0 0.6090909 0 0 0 1 
i 2 278.0628 6.332093 67 80 0 0.6818182 0 0 0 1 
i 15 278.5131 6.42486 35 80 0 0.3909091 0 0 0 1 
i 2 278.7647 4.602884 73 80 0 0.6818182 0 0 0 1 
i 14 279.5561 5.801552 47 80 0 0.3181818 0 0 0 1 
i 3 279.6355 6.616646 31 80 0 0.7545455 0 0 0 1 
i 18 279.9552 4.890565 67 80 0 0.6090909 0 0 0 1 
i 16 280.094 6.472806 32 80 0 0.4636364 0 0 0 1 
i 18 280.1867 5.130298 61 80 0 0.6090909 0 0 0 1 
i 14 280.2012 5.753606 49 80 0 0.3181818 0 0 0 1 
i 4 280.2901 5.370032 56 80 0 0.8272727 0 0 0 1 
i 14 280.6577 4.171364 80 80 0 0.3181818 0 0 0 1 
i 17 280.7958 5.322085 56 80 0 0.5363636 0 0 0 1 
i 5 281.8584 5.561819 52 80 0 0.9 0 0 0 1 
i 14 282.716 4.794671 68 80 0 0.3181818 0 0 0 1 
i 2 282.9392 5.370032 56 80 0 0.6818182 0 0 0 1 
i 14 283.8586 5.226192 59 80 0 0.3181818 0 0 0 1 
i 4 284.0358 6.376913 35 80 0 0.8272727 0 0 0 1 
i 14 284.1594 4.459044 76 80 0 0.3181818 0 0 0 1 
i 3 284.329 5.370032 56 80 0 0.7545455 0 0 0 1 
i 13 284.5157 6.041286 44 80 0 0.2454545 0 0 0 1 
i 2 285.5069 4.842618 67 80 0 0.6818182 0 0 0 1 
i 13 285.9875 6.520753 32 80 0 0.2454545 0 0 0 1 
i 5 286.7536 4.506991 75 80 0 0.9 0 0 0 1 
i 4 287.12 7.409833 63 80 0 0.8272727 0 0 0 1 
i 15 287.1522 5.513872 55 80 0 0.3909091 0 0 0 1 
i 17 287.3306 5.513872 55 80 0 0.5363636 0 0 0 1 
i 5 287.7254 5.465925 55 80 0 0.9 0 0 0 1 
i 14 289.2911 5.322085 56 80 0 0.3181818 0 0 0 1 
i 3 289.9148 4.842618 67 80 0 0.7545455 0 0 0 1 
i 13 290.1721 4.459044 75 80 0 0.2454545 0 0 0 1 
i 18 290.9811 4.698778 71 80 0 0.6090909 0 0 0 1 
i 10 291.3544 6.372727 55 80 0 0.1 0 0 0 1 
i 5 292.1755 6.281019 39 80 0 0.9 0 0 0 1 
i 2 292.6225 4.171364 80 80 0 0.6818182 0 0 0 1 
i 3 292.6654 9.344016 56 80 0 0.7545455 0 0 0 1 
i 10 293.0236 4.315204 79 80 0 0.1 0 0 0 1 
i 2 293.3528 5.945392 44 80 0 0.6818182 0 0 0 1 
i 5 293.361 5.226192 59 80 0 0.9 0 0 0 1 
i 15 293.6025 6.908057 56 80 0 0.3909091 0 0 0 1 
i 5 294.7073 3.93163 87 80 0 0.9 0 0 0 1 
i 4 294.8946 5.609765 51 80 0 0.8272727 0 0 0 1 
i 18 294.9305 4.411098 75 80 0 0.6090909 0 0 0 1 
i 10 295.1872 4.986458 63 80 0 0.1 0 0 0 1 
i 18 295.213 9.159665 67 80 0 0.6090909 0 0 0 1 
i 14 295.6727 5.130298 63 80 0 0.3181818 0 0 0 1 
i 4 295.7591 4.794671 68 80 0 0.8272727 0 0 0 1 
i 15 295.9848 4.650831 71 80 0 0.3909091 0 0 0 1 
i 10 296.0643 4.171364 80 80 0 0.1 0 0 0 1 
i 15 296.0807 4.794671 68 80 0 0.3909091 0 0 0 1 
i 11 296.1381 4.938511 67 80 0 0.1727273 0 0 0 1 
i 14 296.4269 6.089233 43 80 0 0.3181818 0 0 0 1 
i 3 296.5656 4.506991 75 80 0 0.7545455 0 0 0 1 
i 18 296.833 5.561819 51 80 0 0.6090909 0 0 0 1 
i 2 297.1105 4.794671 68 80 0 0.6818182 0 0 0 1 
i 2 297.939 5.370032 56 80 0 0.6818182 0 0 0 1 
i 5 298.0507 5.130298 63 80 0 0.9 0 0 0 1 
i 3 298.7525 5.993339 43 80 0 0.7545455 0 0 0 1 
i 11 298.7594 5.845674 51 80 0 0.1727273 0 0 0 1 
i 2 298.7897 6.233073 39 80 0 0.6818182 0 0 0 1 
i 16 298.9398 5.322085 56 80 0 0.4636364 0 0 0 1 
i 14 299.7318 4.698778 71 80 0 0.3181818 0 0 0 1 
i 2 301.0447 5.034405 63 80 0 0.6818182 0 0 0 1 
i 14 301.1431 7.879524 67 80 0 0.3181818 0 0 0 1 
i 16 301.1443 5.849499 46 80 0 0.4636364 0 0 0 1 
i 3 301.1689 5.561819 51 80 0 0.7545455 0 0 0 1 
i 17 301.2295 4.698778 70 80 0 0.5363636 0 0 0 1 
i 11 301.8374 5.753606 49 80 0 0.1727273 0 0 0 1 
i 18 302.1691 7.397016 43 80 0 0.6090909 0 0 0 1 
i 14 302.2737 5.178245 61 80 0 0.3181818 0 0 0 1 
i 10 303.1446 4.027524 85 80 0 0.1 0 0 0 1 
i 15 303.2184 5.465925 55 80 0 0.3909091 0 0 0 1 
i 13 303.796 5.322085 58 80 0 0.2454545 0 0 0 1 
i 15 304.1043 4.746725 70 80 0 0.3909091 0 0 0 1 
i 11 304.5937 5.226192 58 80 0 0.1727273 0 0 0 1 
i 4 304.6832 4.554938 73 80 0 0.8272727 0 0 0 1 
i 13 304.7387 4.842618 67 80 0 0.2454545 0 0 0 1 
i 18 305.2678 5.561819 51 80 0 0.6090909 0 0 0 1 
i 2 305.3643 5.897446 46 80 0 0.6818182 0 0 0 1 
i 11 305.8132 4.506991 73 80 0 0.1727273 0 0 0 1 
i 14 306.0882 5.897446 44 80 0 0.3181818 0 0 0 1 
i 15 306.2483 10.80077 51 80 0 0.3909091 0 0 0 1 
i 17 307.2068 5.513872 55 80 0 0.5363636 0 0 0 1 
i 11 307.2712 11.36198 55 80 0 0.1727273 0 0 0 1 
i 4 307.8185 5.849499 47 80 0 0.8272727 0 0 0 1 
i 2 308.5185 5.561819 51 80 0 0.6818182 0 0 0 1 
i 15 308.5311 4.650831 71 80 0 0.3909091 0 0 0 1 
i 13 309.0709 4.219311 80 80 0 0.2454545 0 0 0 1 
i 17 309.7645 5.609765 51 80 0 0.5363636 0 0 0 1 
i 14 310.2148 6.100808 59 80 0 0.3181818 0 0 0 1 
i 2 310.2633 5.370032 56 80 0 0.6818182 0 0 0 1 
i 5 310.3459 5.705659 51 80 0 0.9 0 0 0 1 
i 14 311.4892 5.034405 63 80 0 0.3181818 0 0 0 1 
i 11 312.4994 4.459044 75 80 0 0.1727273 0 0 0 1 
i 15 312.7125 6.257227 58 80 0 0.3909091 0 0 0 1 
i 2 312.7226 5.753606 49 80 0 0.6818182 0 0 0 1 
i 3 312.9049 5.417979 55 80 0 0.7545455 0 0 0 1 
i 14 313.1533 5.082352 61 80 0 0.3181818 0 0 0 1 
i 11 313.6237 6.137179 39 80 0 0.1727273 0 0 0 1 
i 5 313.8003 5.178245 61 80 0 0.9 0 0 0 1 
i 11 314.1099 5.322085 58 80 0 0.1727273 0 0 0 1 
i 4 314.9335 5.993339 43 80 0 0.8272727 0 0 0 1 
i 17 315.1195 10.67471 49 80 0 0.5363636 0 0 0 1 
i 15 315.8945 5.897446 46 80 0 0.3909091 0 0 0 1 
i 2 316.3649 4.890565 67 80 0 0.6818182 0 0 0 1 
i 2 316.8435 9.092935 61 80 0 0.6818182 0 0 0 1 
i 2 317.0447 4.075471 82 80 0 0.6818182 0 0 0 1 
i 4 317.2988 5.465925 55 80 0 0.8272727 0 0 0 1 
i 18 317.6097 5.274138 58 80 0 0.6090909 0 0 0 1 
i 5 317.9464 5.561819 52 80 0 0.9 0 0 0 1 
i 14 318.0347 5.226192 58 80 0 0.3181818 0 0 0 1 
i 4 318.1268 5.274138 58 80 0 0.8272727 0 0 0 1 
i 11 318.304 5.130298 61 80 0 0.1727273 0 0 0 1 
i 4 318.3759 4.602884 73 80 0 0.8272727 0 0 0 1 
i 5 318.4011 4.219311 79 80 0 0.9 0 0 0 1 
i 15 318.7164 5.178245 61 80 0 0.3909091 0 0 0 1 
i 2 318.7189 4.986458 64 80 0 0.6818182 0 0 0 1 
i 4 318.828 6.137179 40 80 0 0.8272727 0 0 0 1 
i 3 319.3148 4.267257 79 80 0 0.7545455 0 0 0 1 
i 13 319.6188 5.513872 52 80 0 0.2454545 0 0 0 1 
i 5 319.8004 5.178245 61 80 0 0.9 0 0 0 1 
i 11 319.9429 5.753606 49 80 0 0.1727273 0 0 0 1 
i 5 319.9631 4.650831 70 80 0 0.9 0 0 0 1 
i 2 320.3698 6.328966 37 80 0 0.6818182 0 0 0 1 
i 10 320.3931 6.041286 43 80 0 0.1 0 0 0 1 
i 14 320.8383 4.602884 73 80 0 0.3181818 0 0 0 1 
i 14 321.2715 5.082352 61 80 0 0.3181818 0 0 0 1 
i 5 321.4279 6.137179 40 80 0 0.9 0 0 0 1 
i 2 321.7193 7.894084 67 80 0 0.6818182 0 0 0 1 
i 3 321.8069 5.034405 63 80 0 0.7545455 0 0 0 1 
i 18 322.097 9.946382 51 80 0 0.6090909 0 0 0 1 
i 2 322.4678 5.561819 51 80 0 0.6818182 0 0 0 1 
i 4 322.6456 4.698778 71 80 0 0.8272727 0 0 0 1 
i 18 322.9678 5.322085 56 80 0 0.6090909 0 0 0 1 
i 3 323.0422 4.746725 68 80 0 0.7545455 0 0 0 1 
i 2 323.2075 6.328966 39 80 0 0.6818182 0 0 0 1 
i 14 323.3329 5.034405 63 80 0 0.3181818 0 0 0 1 
i 13 323.7245 5.226192 59 80 0 0.2454545 0 0 0 1 
i 18 324.4018 5.417979 55 80 0 0.6090909 0 0 0 1 
i 18 325.5955 5.945392 44 80 0 0.6090909 0 0 0 1 
i 10 325.9455 5.274138 59 80 0 0.1 0 0 0 1 
i 15 326.4613 5.705659 51 80 0 0.3909091 0 0 0 1 
i 2 326.6807 5.370032 56 80 0 0.6818182 0 0 0 1 
i 4 327.3599 9.910192 61 80 0 0.8272727 0 0 0 1 
i 4 327.6582 7.867861 52 80 0 0.8272727 0 0 0 1 
i 18 328.2597 5.226192 58 80 0 0.6090909 0 0 0 1 
i 10 328.6261 6.041286 44 80 0 0.1 0 0 0 1 
i 14 329.1993 4.363151 76 80 0 0.3181818 0 0 0 1 
i 5 329.5815 6.137179 40 80 0 0.9 0 0 0 1 
i 2 329.9087 5.274138 58 80 0 0.6818182 0 0 0 1 
i 14 330.1219 4.219311 80 80 0 0.3181818 0 0 0 1 
i 3 330.5267 7.118447 68 80 0 0.7545455 0 0 0 1 
i 11 331.1075 4.267257 80 80 0 0.1727273 0 0 0 1 
i 15 331.3395 5.226192 58 80 0 0.3909091 0 0 0 1 
i 4 331.6031 5.370032 56 80 0 0.8272727 0 0 0 1 
i 4 331.8194 5.897446 44 80 0 0.8272727 0 0 0 1 
i 18 331.8711 5.945392 44 80 0 0.6090909 0 0 0 1 
i 5 332.6171 5.178245 61 80 0 0.9 0 0 0 1 
i 2 332.812 4.315204 80 80 0 0.6818182 0 0 0 1 
i 15 332.8637 4.554938 73 80 0 0.3909091 0 0 0 1 
i 16 333.0314 6.983105 56 80 0 0.4636364 0 0 0 1 
i 17 333.1771 5.417979 56 80 0 0.5363636 0 0 0 1 
i 2 333.2414 6.328966 37 80 0 0.6818182 0 0 0 1 
i 14 333.5031 7.217225 46 80 0 0.3181818 0 0 0 1 
i 18 333.7219 5.801552 46 80 0 0.6090909 0 0 0 1 
i 15 335.306 5.082352 61 80 0 0.3909091 0 0 0 1 
i 10 335.451 5.945392 44 80 0 0.1 0 0 0 1 
i 17 335.6786 4.267257 80 80 0 0.5363636 0 0 0 1 
i 15 336.0696 4.842618 68 80 0 0.3909091 0 0 0 1 
i 10 336.3786 4.554938 73 80 0 0.1 0 0 0 1 
i 14 336.8295 9.650093 44 80 0 0.3181818 0 0 0 1 
i 14 336.8774 4.986458 64 80 0 0.3181818 0 0 0 1 
i 3 337.6644 5.082352 61 80 0 0.7545455 0 0 0 1 
i 4 337.928 4.986458 64 80 0 0.8272727 0 0 0 1 
i 3 338.3511 4.890565 68 80 0 0.7545455 0 0 0 1 
i 2 338.5188 5.417979 56 80 0 0.6818182 0 0 0 1 
i 11 338.5907 5.082352 61 80 0 0.1727273 0 0 0 1 
i 4 338.6708 5.753606 49 80 0 0.8272727 0 0 0 1 
i 4 338.7887 4.171364 80 80 0 0.8272727 0 0 0 1 
i 10 338.9968 4.650831 70 80 0 0.1 0 0 0 1 
i 3 339.0208 5.034405 64 80 0 0.7545455 0 0 0 1 
i 3 339.1381 4.075471 82 80 0 0.7545455 0 0 0 1 
i 2 339.6375 9.545632 64 80 0 0.6818182 0 0 0 1 
i 2 339.8261 5.226192 58 80 0 0.6818182 0 0 0 1 
i 13 340.2952 4.794671 68 80 0 0.2454545 0 0 0 1 
i 17 340.8993 5.513872 52 80 0 0.5363636 0 0 0 1 
i 16 342.1132 7.176091 56 80 0 0.4636364 0 0 0 1 
i 18 342.1725 4.986458 64 80 0 0.6090909 0 0 0 1 
i 2 342.5527 4.171364 80 80 0 0.6818182 0 0 0 1 
i 10 342.9954 4.650831 71 80 0 0.1 0 0 0 1 
i 4 344.3171 5.082352 61 80 0 0.8272727 0 0 0 1 
i 18 344.7302 5.609765 52 80 0 0.6090909 0 0 0 1 
i 3 345.4017 4.890565 68 80 0 0.7545455 0 0 0 1 
i 14 345.6798 4.986458 64 80 0 0.3181818 0 0 0 1 
i 17 345.7864 5.226192 59 80 0 0.5363636 0 0 0 1 
i 11 345.8394 5.513872 52 80 0 0.1727273 0 0 0 1 
i 15 345.9176 4.794671 68 80 0 0.3909091 0 0 0 1 
i 11 346.149 5.226192 59 80 0 0.1727273 0 0 0 1 
i 15 346.3016 5.274138 59 80 0 0.3909091 0 0 0 1 
i 15 346.5973 5.370032 56 80 0 0.3909091 0 0 0 1 
i 4 346.9732 4.986458 64 80 0 0.8272727 0 0 0 1 
i 10 347.0324 5.034405 64 80 0 0.1 0 0 0 1 
i 14 347.3061 5.130298 61 80 0 0.3181818 0 0 0 1 
i 15 347.5527 4.986458 64 80 0 0.3909091 0 0 0 1 
i 15 347.5647 5.993339 42 80 0 0.3909091 0 0 0 1 
i 11 347.6019 5.130298 61 80 0 0.1727273 0 0 0 1 
i 16 347.8118 4.411098 76 80 0 0.4636364 0 0 0 1 
i 10 348.3333 4.650831 70 80 0 0.1 0 0 0 1 
i 17 349.4463 4.171364 82 80 0 0.5363636 0 0 0 1 
i 13 349.9016 6.175558 73 80 0 0.2454545 0 0 0 1 
i 15 350.6394 5.849499 46 80 0 0.3909091 0 0 0 1 
i 17 351.1786 5.034405 64 80 0 0.5363636 0 0 0 1 
i 2 352.0135 5.417979 54 80 0 0.6818182 0 0 0 1 
i 5 352.5564 5.130298 61 80 0 0.9 0 0 0 1 
i 11 352.8364 5.082352 61 80 0 0.1727273 0 0 0 1 
i 17 352.9398 4.506991 73 80 0 0.5363636 0 0 0 1 
i 13 352.9859 5.801552 47 80 0 0.2454545 0 0 0 1 
i 14 353.0647 5.609765 52 80 0 0.3181818 0 0 0 1 
i 18 353.2993 4.698778 71 80 0 0.6090909 0 0 0 1 
i 17 353.5244 5.513872 52 80 0 0.5363636 0 0 0 1 
i 11 353.9834 6.089233 40 80 0 0.1727273 0 0 0 1 
i 2 354.399 4.890565 68 80 0 0.6818182 0 0 0 1 
i 15 354.638 4.794671 68 80 0 0.3909091 0 0 0 1 
i 17 355.3947 5.082352 61 80 0 0.5363636 0 0 0 1 
i 15 355.6917 5.513872 52 80 0 0.3909091 0 0 0 1 
i 11 356.9479 4.746725 68 80 0 0.1727273 0 0 0 1 
i 10 356.9863 4.794671 68 80 0 0.1 0 0 0 1 
i 2 357.4151 5.753606 49 80 0 0.6818182 0 0 0 1 
i 2 358.798 4.794671 70 80 0 0.6818182 0 0 0 1 
i 2 358.9437 5.736686 73 80 0 0.6818182 0 0 0 1 
i 16 359.7817 5.945392 46 80 0 0.4636364 0 0 0 1 
i 4 359.9419 4.363151 76 80 0 0.8272727 0 0 0 1 
i 2 360.1399 4.459044 76 80 0 0.6818182 0 0 0 1 
i 18 360.1721 4.698778 70 80 0 0.6090909 0 0 0 1 
i 14 360.703 4.842618 66 80 0 0.3181818 0 0 0 1 
i 14 363.1276 4.746725 68 80 0 0.3181818 0 0 0 1 
i 14 363.9922 5.370032 56 80 0 0.3181818 0 0 0 1 
i 10 366.1059 4.890565 66 80 0 0.1 0 0 0 1 
i 5 366.2434 4.794671 68 80 0 0.9 0 0 0 1 
i 14 366.2465 4.506991 75 80 0 0.3181818 0 0 0 1 
i 11 366.49 5.801552 47 80 0 0.1727273 0 0 0 1 
i 5 368.062 5.801552 47 80 0 0.9 0 0 0 1 
i 11 368.1352 5.705659 51 80 0 0.1727273 0 0 0 1 
i 5 370.0881 5.322085 56 80 0 0.9 0 0 0 1 
i 11 370.8782 4.746725 68 80 0 0.1727273 0 0 0 1 
i 14 371.2591 5.609765 51 80 0 0.3181818 0 0 0 1 
i 16 372.0467 4.650831 71 80 0 0.4636364 0 0 0 1 
i 17 372.1155 4.794671 68 80 0 0.5363636 0 0 0 1 
i 15 372.9913 5.034405 63 80 0 0.3909091 0 0 0 1 
i 2 373.301 5.034405 63 80 0 0.6818182 0 0 0 1 
i 5 373.4529 4.650831 70 80 0 0.9 0 0 0 1 
i 16 373.6894 4.698778 70 80 0 0.4636364 0 0 0 1 
i 11 373.8332 5.657712 49 80 0 0.1727273 0 0 0 1 
i 15 374.3913 5.513872 54 80 0 0.3909091 0 0 0 1 
i 14 374.5388 5.897446 46 80 0 0.3181818 0 0 0 1 
i 5 374.6839 5.897446 46 80 0 0.9 0 0 0 1 
i 5 375.1959 5.322085 58 80 0 0.9 0 0 0 1 
i 18 376.2288 4.602884 73 80 0 0.6090909 0 0 0 1 
i 17 378.5349 5.849499 46 80 0 0.5363636 0 0 0 1 
i 16 381.4097 5.753606 49 80 0 0.4636364 0 0 0 1 
i 13 381.7616 5.849499 46 80 0 0.2454545 0 0 0 1 
i 18 381.8001 5.322085 57 80 0 0.6090909 0 0 0 1 
i 18 382.6406 4.890565 65 80 0 0.6090909 0 0 0 1 
i 17 383.5563 5.657712 49 80 0 0.5363636 0 0 0 1 
i 14 383.5903 5.609765 53 80 0 0.3181818 0 0 0 1 
i 5 384.4675 4.554938 72 80 0 0.9 0 0 0 1 
i 15 384.8515 4.794671 70 80 0 0.3909091 0 0 0 1 
i 14 385.8453 7.165978 54 80 0 0.3181818 0 0 0 1 
i 16 385.9853 4.890565 66 80 0 0.4636364 0 0 0 1 
i 17 389.0279 4.842618 69 80 0 0.5363636 0 0 0 1 
i 10 389.2833 5.130298 60 80 0 0.1 0 0 0 1 
i 18 391.8946 4.698778 69 80 0 0.6090909 0 0 0 1 
i 10 392.6633 4.746725 69 80 0 0.1 0 0 0 1 
i 13 393.886 4.890565 65 80 0 0.2454545 0 0 0 1 
i 5 395.9285 4.746725 69 80 0 0.9 0 0 0 1 
i 13 397.4185 5.657712 51 80 0 0.2454545 0 0 0 1 
i 11 397.7118 5.274138 57 80 0 0.1727273 0 0 0 1 
i 3 398.2131 5.657712 51 80 0 0.7545455 0 0 0 1 
i 17 398.4092 4.459044 75 80 0 0.5363636 0 0 0 1 
i 3 399.5468 5.082352 61 80 0 0.7545455 0 0 0 1 
i 5 400.3104 5.178245 61 80 0 0.9 0 0 0 1 
i 3 400.3161 5.561819 53 80 0 0.7545455 0 0 0 1 
i 17 400.8395 5.561819 53 80 0 0.5363636 0 0 0 1 
i 18 401.9683 5.226192 58 80 0 0.6090909 0 0 0 1 
i 13 404.4301 4.890565 65 80 0 0.2454545 0 0 0 1 
i 11 405.1017 8.805949 63 80 0 0.1727273 0 0 0 1 
i 3 406.0375 5.657712 51 80 0 0.7545455 0 0 0 1 
i 18 410.9277 4.554938 72 80 0 0.6090909 0 0 0 1 
i 4 413.3845 5.561819 51 80 0 0.8272727 0 0 0 1 
i 16 413.5768 5.417979 54 80 0 0.4636364 0 0 0 1 
i 13 413.672 5.322085 58 80 0 0.2454545 0 0 0 1 
i 14 416.3199 5.034405 65 80 0 0.3181818 0 0 0 1 
i 5 416.6396 4.890565 66 80 0 0.9 0 0 0 1 
i 2 420 4.602884 73 80 0 0.6818182 0 0 0 1
f 0 437.705834
e
</CsScore>
        </CsoundSynthesizer>
