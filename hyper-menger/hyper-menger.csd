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
i 18 0 3.233039 67 80 0 0.6090909 0 0 0 1 
i 2 1.019531 2.757592 83 80 0 0.6818182 0 0 0 1 
i 11 3.871238 3.137949 71 80 0 0.1727273 0 0 0 1 
i 11 4.199238 3.550003 55 80 0 0.1727273 0 0 0 1 
i 16 8.336216 3.296432 64 80 0 0.4636364 0 0 0 1 
i 18 9.291444 3.898664 47 80 0 0.6090909 0 0 0 1 
i 16 11.59642 4.02545 41 80 0 0.4636364 0 0 0 1 
i 15 12.36786 2.916074 77 80 0 0.3909091 0 0 0 1 
i 2 14.29183 2.694199 81 80 0 0.6818182 0 0 0 1 
i 2 14.60619 3.391521 60 80 0 0.6818182 0 0 0 1 
i 11 15.06259 3.391521 60 80 0 0.1727273 0 0 0 1 
i 14 15.57619 2.789288 81 80 0 0.3181818 0 0 0 1 
i 14 16.44418 3.708486 50 80 0 0.3181818 0 0 0 1 
i 18 16.76847 3.771879 48 80 0 0.6090909 0 0 0 1 
i 17 16.88184 3.359825 62 80 0 0.5363636 0 0 0 1 
i 14 18.16227 3.48661 57 80 0 0.3181818 0 0 0 1 
i 17 18.17901 2.789288 81 80 0 0.5363636 0 0 0 1 
i 14 18.82317 2.947771 74 80 0 0.3181818 0 0 0 1 
i 17 18.8595 2.852681 77 80 0 0.5363636 0 0 0 1 
i 14 18.89085 3.106253 69 80 0 0.3181818 0 0 0 1 
i 13 19.88562 3.454914 57 80 0 0.2454545 0 0 0 1 
i 16 21.00535 4.02545 40 80 0 0.4636364 0 0 0 1 
i 13 21.56303 3.993754 43 80 0 0.2454545 0 0 0 1 
i 11 21.98064 4.437504 28 80 0 0.1727273 0 0 0 1 
i 15 23.32941 2.694199 83 80 0 0.3909091 0 0 0 1 
i 14 23.60988 2.820985 79 80 0 0.3181818 0 0 0 1 
i 11 23.61367 4.247325 35 80 0 0.1727273 0 0 0 1 
i 15 23.99597 4.02545 40 80 0 0.3909091 0 0 0 1 
i 17 24.47214 2.820985 79 80 0 0.5363636 0 0 0 1 
i 2 24.70323 3.993754 43 80 0 0.6818182 0 0 0 1 
i 2 25.58071 2.916074 76 80 0 0.6818182 0 0 0 1 
i 14 26.00237 2.884378 77 80 0 0.3181818 0 0 0 1 
i 14 26.16526 2.757592 81 80 0 0.3181818 0 0 0 1 
i 3 27.3808 3.708486 50 80 0 0.7545455 0 0 0 1 
i 18 27.54105 4.02545 41 80 0 0.6090909 0 0 0 1 
i 14 27.7083 4.437504 29 80 0 0.3181818 0 0 0 1 
i 15 28.54081 3.676789 53 80 0 0.3909091 0 0 0 1 
i 11 29.21584 4.152236 38 80 0 0.1727273 0 0 0 1 
i 15 29.48039 3.962057 45 80 0 0.3909091 0 0 0 1 
i 15 30.23095 2.916074 77 80 0 0.3909091 0 0 0 1 
i 13 31.61157 2.852681 77 80 0 0.2454545 0 0 0 1 
i 3 32.19593 3.011164 72 80 0 0.7545455 0 0 0 1 
i 16 33.27579 2.725895 81 80 0 0.4636364 0 0 0 1 
i 14 33.89946 3.898664 45 80 0 0.3181818 0 0 0 1 
i 16 33.92408 4.310718 33 80 0 0.4636364 0 0 0 1 
i 16 34.34926 4.12054 40 80 0 0.4636364 0 0 0 1 
i 17 34.46734 3.993754 41 80 0 0.5363636 0 0 0 1 
i 17 34.86225 4.247325 33 80 0 0.5363636 0 0 0 1 
i 13 35.39301 2.884378 77 80 0 0.2454545 0 0 0 1 
i 14 36.90498 3.613396 55 80 0 0.3181818 0 0 0 1 
i 13 37.01483 2.789288 79 80 0 0.2454545 0 0 0 1 
i 18 38.1555 3.866968 47 80 0 0.6090909 0 0 0 1 
i 16 38.25908 2.852681 79 80 0 0.4636364 0 0 0 1 
i 15 38.27887 4.374111 31 80 0 0.3909091 0 0 0 1 
i 18 39.0447 3.613396 55 80 0 0.6090909 0 0 0 1 
i 15 39.39077 2.789288 79 80 0 0.3909091 0 0 0 1 
i 16 40.07543 3.169646 67 80 0 0.4636364 0 0 0 1 
i 18 42.41127 6.280039 57 80 0 0.6090909 0 0 0 1 
i 15 42.4386 3.137949 69 80 0 0.3909091 0 0 0 1 
i 18 42.99638 4.56429 24 80 0 0.6090909 0 0 0 1 
i 14 43.42968 3.676789 53 80 0 0.3181818 0 0 0 1 
i 14 45.14087 3.423218 60 80 0 0.3181818 0 0 0 1 
i 14 45.25523 3.454914 57 80 0 0.3181818 0 0 0 1 
i 11 45.91409 2.852681 77 80 0 0.1727273 0 0 0 1 
i 17 46.17714 4.057147 41 80 0 0.5363636 0 0 0 1 
i 15 46.36123 7.20909 33 80 0 0.3909091 0 0 0 1 
i 15 46.61739 4.02545 41 80 0 0.3909091 0 0 0 1 
i 14 46.63314 4.12054 38 80 0 0.3181818 0 0 0 1 
i 13 47.11059 3.137949 69 80 0 0.2454545 0 0 0 1 
i 2 48.06262 4.279022 33 80 0 0.6818182 0 0 0 1 
i 13 48.86919 4.057147 41 80 0 0.2454545 0 0 0 1 
i 2 49.17064 2.630806 84 80 0 0.6818182 0 0 0 1 
i 14 49.42506 3.740182 50 80 0 0.3181818 0 0 0 1 
i 15 49.48638 2.630806 84 80 0 0.3909091 0 0 0 1 
i 2 49.75203 3.866968 45 80 0 0.6818182 0 0 0 1 
i 15 50.12024 4.088843 38 80 0 0.3909091 0 0 0 1 
i 2 51.87313 4.469201 27 80 0 0.6818182 0 0 0 1 
i 15 53.19026 4.026313 81 80 0 0.3909091 0 0 0 1 
i 14 53.23012 3.296432 63 80 0 0.3181818 0 0 0 1 
i 13 54.06331 3.04286 72 80 0 0.2454545 0 0 0 1 
i 15 54.29611 3.930361 45 80 0 0.3909091 0 0 0 1 
i 2 54.31064 3.930361 45 80 0 0.6818182 0 0 0 1 
i 18 54.46498 4.02545 41 80 0 0.6090909 0 0 0 1 
i 2 54.6273 4.374111 29 80 0 0.6818182 0 0 0 1 
i 13 54.98042 4.437504 27 80 0 0.2454545 0 0 0 1 
i 14 55.01311 4.500897 27 80 0 0.3181818 0 0 0 1 
i 15 55.03485 4.02545 41 80 0 0.3909091 0 0 0 1 
i 3 55.80214 2.916074 75 80 0 0.7545455 0 0 0 1 
i 17 55.90176 4.500897 27 80 0 0.5363636 0 0 0 1 
i 13 56.22292 2.535717 87 80 0 0.2454545 0 0 0 1 
i 14 56.29039 4.310718 33 80 0 0.3181818 0 0 0 1 
i 11 56.29612 2.725895 81 80 0 0.1727273 0 0 0 1 
i 15 57.24468 5.849104 74 80 0 0.3909091 0 0 0 1 
i 17 57.61464 3.993754 41 80 0 0.5363636 0 0 0 1 
i 16 58.81445 2.757592 82 80 0 0.4636364 0 0 0 1 
i 4 59.10616 4.152236 38 80 0 0.8272727 0 0 0 1 
i 13 60.08817 2.59911 86 80 0 0.2454545 0 0 0 1 
i 14 60.58918 3.708486 50 80 0 0.3181818 0 0 0 1 
i 18 60.75301 4.279022 34 80 0 0.6090909 0 0 0 1 
i 15 61.04289 8.048842 26 80 0 0.3909091 0 0 0 1 
i 2 61.07614 3.898664 46 80 0 0.6818182 0 0 0 1 
i 2 62.76803 3.04286 72 80 0 0.6818182 0 0 0 1 
i 14 62.87738 3.04286 72 80 0 0.3181818 0 0 0 1 
i 17 62.87932 2.662503 84 80 0 0.5363636 0 0 0 1 
i 14 63.84239 3.296432 65 80 0 0.3181818 0 0 0 1 
i 16 64.3635 4.469201 26 80 0 0.4636364 0 0 0 1 
i 15 64.8852 2.408931 93 80 0 0.3909091 0 0 0 1 
i 18 65.18899 2.567413 86 80 0 0.6090909 0 0 0 1 
i 17 66.82042 3.011164 72 80 0 0.5363636 0 0 0 1 
i 15 66.9332 3.106253 69 80 0 0.3909091 0 0 0 1 
i 13 67.02647 3.898664 45 80 0 0.2454545 0 0 0 1 
i 18 67.27468 3.04286 72 80 0 0.6090909 0 0 0 1 
i 2 67.66378 3.04286 72 80 0 0.6818182 0 0 0 1 
i 3 68.07603 3.962057 45 80 0 0.7545455 0 0 0 1 
i 14 68.38379 2.725895 81 80 0 0.3181818 0 0 0 1 
i 13 68.55417 3.04286 72 80 0 0.2454545 0 0 0 1 
i 13 69.23688 2.630806 84 80 0 0.2454545 0 0 0 1 
i 18 69.75766 2.725895 81 80 0 0.6090909 0 0 0 1 
i 15 69.90165 4.374111 29 80 0 0.3909091 0 0 0 1 
i 17 70.13036 4.437504 29 80 0 0.5363636 0 0 0 1 
i 4 70.16534 4.215629 33 80 0 0.8272727 0 0 0 1 
i 2 70.70773 4.405808 29 80 0 0.6818182 0 0 0 1 
i 18 72.09384 2.979467 74 80 0 0.6090909 0 0 0 1 
i 2 72.44725 2.662503 84 80 0 0.6818182 0 0 0 1 
i 2 72.54232 2.725895 81 80 0 0.6818182 0 0 0 1 
i 13 73.48929 4.152236 36 80 0 0.2454545 0 0 0 1 
i 2 73.99924 4.310718 31 80 0 0.6818182 0 0 0 1 
i 2 74.1105 3.169646 67 80 0 0.6818182 0 0 0 1 
i 18 74.61803 2.884378 79 80 0 0.6090909 0 0 0 1 
i 15 74.70554 2.852681 79 80 0 0.3909091 0 0 0 1 
i 18 75.32902 3.708486 51 80 0 0.6090909 0 0 0 1 
i 13 76.8181 2.820985 79 80 0 0.2454545 0 0 0 1 
i 15 76.8432 3.169646 67 80 0 0.3909091 0 0 0 1 
i 18 76.86265 3.328128 63 80 0 0.6090909 0 0 0 1 
i 18 77.02909 3.074557 69 80 0 0.6090909 0 0 0 1 
i 17 77.74332 2.916074 75 80 0 0.5363636 0 0 0 1 
i 15 78.03104 4.405808 29 80 0 0.3909091 0 0 0 1 
i 13 78.21627 3.074557 69 80 0 0.2454545 0 0 0 1 
i 3 79.16139 3.898664 45 80 0 0.7545455 0 0 0 1 
i 18 79.32681 3.835272 45 80 0 0.6090909 0 0 0 1 
i 2 79.8368 3.359825 62 80 0 0.6818182 0 0 0 1 
i 3 80.02382 3.391521 60 80 0 0.7545455 0 0 0 1 
i 13 80.42027 3.04286 72 80 0 0.2454545 0 0 0 1 
i 15 80.46329 2.979467 74 80 0 0.3909091 0 0 0 1 
i 4 81.1317 3.550003 57 80 0 0.8272727 0 0 0 1 
i 15 81.15471 3.898664 45 80 0 0.3909091 0 0 0 1 
i 17 82.22112 4.02545 41 80 0 0.5363636 0 0 0 1 
i 16 82.75138 4.342415 33 80 0 0.4636364 0 0 0 1 
i 14 83.10017 2.694199 81 80 0 0.3181818 0 0 0 1 
i 3 83.25314 5.872399 36 80 0 0.7545455 0 0 0 1 
i 13 83.36853 4.310718 33 80 0 0.2454545 0 0 0 1 
i 3 84.5869 4.532594 24 80 0 0.7545455 0 0 0 1 
i 16 84.69773 3.676789 53 80 0 0.4636364 0 0 0 1 
i 2 84.84072 3.264735 65 80 0 0.6818182 0 0 0 1 
i 13 85.44079 2.852681 77 80 0 0.2454545 0 0 0 1 
i 18 85.63228 2.725895 81 80 0 0.6090909 0 0 0 1 
i 14 85.6585 3.740182 50 80 0 0.3181818 0 0 0 1 
i 17 86.27984 3.708486 50 80 0 0.5363636 0 0 0 1 
i 2 86.70806 3.613396 53 80 0 0.6818182 0 0 0 1 
i 2 87.01484 6.383232 33 80 0 0.6818182 0 0 0 1 
i 3 87.60536 2.59911 86 80 0 0.7545455 0 0 0 1 
i 4 87.61283 3.930361 45 80 0 0.8272727 0 0 0 1 
i 15 87.7563 2.852681 77 80 0 0.3909091 0 0 0 1 
i 16 88.00823 2.472324 89 80 0 0.4636364 0 0 0 1 
i 18 88.0465 3.771879 48 80 0 0.6090909 0 0 0 1 
i 15 88.08396 3.795508 69 80 0 0.3909091 0 0 0 1 
i 17 88.08436 4.469201 26 80 0 0.5363636 0 0 0 1 
i 18 88.2608 2.59911 87 80 0 0.6090909 0 0 0 1 
i 3 88.31716 3.106253 69 80 0 0.7545455 0 0 0 1 
i 4 88.41046 2.694199 81 80 0 0.8272727 0 0 0 1 
i 3 88.47507 3.645093 53 80 0 0.7545455 0 0 0 1 
i 13 88.86446 2.947771 75 80 0 0.2454545 0 0 0 1 
i 14 89.13559 3.264735 65 80 0 0.3181818 0 0 0 1 
i 15 89.2458 2.979467 75 80 0 0.3909091 0 0 0 1 
i 13 89.41655 3.866968 45 80 0 0.2454545 0 0 0 1 
i 16 89.98844 2.916074 75 80 0 0.4636364 0 0 0 1 
i 2 91.07915 3.391521 60 80 0 0.6818182 0 0 0 1 
i 13 91.48901 3.296432 63 80 0 0.2454545 0 0 0 1 
i 15 91.79556 3.962057 45 80 0 0.3909091 0 0 0 1 
i 13 92.31461 3.993754 41 80 0 0.2454545 0 0 0 1 
i 18 92.36035 4.247325 33 80 0 0.6090909 0 0 0 1 
i 13 92.40257 3.011164 72 80 0 0.2454545 0 0 0 1 
i 16 92.43499 3.074557 69 80 0 0.4636364 0 0 0 1 
i 13 92.73562 4.437504 27 80 0 0.2454545 0 0 0 1 
i 3 93.00893 3.04286 72 80 0 0.7545455 0 0 0 1 
i 14 93.01506 3.04286 72 80 0 0.3181818 0 0 0 1 
i 16 93.21389 2.567413 87 80 0 0.4636364 0 0 0 1 
i 4 93.41124 2.662503 84 80 0 0.8272727 0 0 0 1 
i 17 93.67405 2.472324 91 80 0 0.5363636 0 0 0 1 
i 15 93.73783 4.152236 36 80 0 0.3909091 0 0 0 1 
i 15 93.79142 4.279022 35 80 0 0.3909091 0 0 0 1 
i 17 94.2154 4.057147 40 80 0 0.5363636 0 0 0 1 
i 11 94.2728 2.852681 79 80 0 0.1727273 0 0 0 1 
i 16 94.29342 3.962057 43 80 0 0.4636364 0 0 0 1 
i 15 94.37235 2.59911 88 80 0 0.3909091 0 0 0 1 
i 14 94.67835 2.884378 76 80 0 0.3181818 0 0 0 1 
i 11 94.82041 3.835272 47 80 0 0.1727273 0 0 0 1 
i 11 94.84564 2.59911 88 80 0 0.1727273 0 0 0 1 
i 17 95.36746 2.979467 76 80 0 0.5363636 0 0 0 1 
i 13 95.39062 2.662503 84 80 0 0.2454545 0 0 0 1 
i 15 95.41909 3.074557 71 80 0 0.3909091 0 0 0 1 
i 3 95.91744 4.247325 35 80 0 0.7545455 0 0 0 1 
i 13 96.27357 2.725895 83 80 0 0.2454545 0 0 0 1 
i 15 96.72127 2.408931 91 80 0 0.3909091 0 0 0 1 
i 4 97.11306 2.440627 91 80 0 0.8272727 0 0 0 1 
i 15 97.23211 2.59911 88 80 0 0.3909091 0 0 0 1 
i 2 97.64285 2.884378 76 80 0 0.6818182 0 0 0 1 
i 3 97.82569 3.137949 71 80 0 0.7545455 0 0 0 1 
i 2 98.20123 7.77866 40 80 0 0.6818182 0 0 0 1 
i 16 98.44658 3.04286 72 80 0 0.4636364 0 0 0 1 
i 3 99.02252 4.152236 36 80 0 0.7545455 0 0 0 1 
i 4 99.02675 2.947771 76 80 0 0.8272727 0 0 0 1 
i 18 99.38246 4.405808 28 80 0 0.6090909 0 0 0 1 
i 17 99.68815 2.789288 79 80 0 0.5363636 0 0 0 1 
i 14 100.1269 3.962057 43 80 0 0.3181818 0 0 0 1 
i 18 100.3878 2.820985 79 80 0 0.6090909 0 0 0 1 
i 15 100.5493 4.310718 31 80 0 0.3909091 0 0 0 1 
i 14 100.5861 3.04286 72 80 0 0.3181818 0 0 0 1 
i 18 101.0686 2.440627 91 80 0 0.6090909 0 0 0 1 
i 17 101.3202 4.183933 36 80 0 0.5363636 0 0 0 1 
i 16 102.2317 4.342415 31 80 0 0.4636364 0 0 0 1 
i 4 102.6025 3.772978 88 80 0 0.8272727 0 0 0 1 
i 13 102.6902 3.454914 59 80 0 0.2454545 0 0 0 1 
i 11 103.1107 3.233039 67 80 0 0.1727273 0 0 0 1 
i 11 103.1292 2.884378 76 80 0 0.1727273 0 0 0 1 
i 15 103.3976 4.02545 40 80 0 0.3909091 0 0 0 1 
i 4 103.5265 2.472324 91 80 0 0.8272727 0 0 0 1 
i 18 103.5396 3.835272 47 80 0 0.6090909 0 0 0 1 
i 15 103.6345 3.930361 43 80 0 0.3909091 0 0 0 1 
i 4 103.7304 4.215629 35 80 0 0.8272727 0 0 0 1 
i 16 103.8073 3.169646 67 80 0 0.4636364 0 0 0 1 
i 17 103.8393 6.365935 35 80 0 0.5363636 0 0 0 1 
i 18 104.1123 2.59911 88 80 0 0.6090909 0 0 0 1 
i 14 104.2612 2.789288 79 80 0 0.3181818 0 0 0 1 
i 18 104.321 4.02545 40 80 0 0.6090909 0 0 0 1 
i 17 104.6648 2.789288 79 80 0 0.5363636 0 0 0 1 
i 14 104.8238 3.106253 71 80 0 0.3181818 0 0 0 1 
i 16 105.1397 3.137949 71 80 0 0.4636364 0 0 0 1 
i 3 105.3926 3.708486 52 80 0 0.7545455 0 0 0 1 
i 13 105.8176 3.771879 48 80 0 0.2454545 0 0 0 1 
i 14 106.0286 3.454914 59 80 0 0.3181818 0 0 0 1 
i 4 106.2509 3.550003 55 80 0 0.8272727 0 0 0 1 
i 17 106.6777 2.884378 76 80 0 0.5363636 0 0 0 1 
i 17 106.8392 4.310718 31 80 0 0.5363636 0 0 0 1 
i 2 106.8629 2.725895 83 80 0 0.6818182 0 0 0 1 
i 2 106.9128 3.04286 72 80 0 0.6818182 0 0 0 1 
i 16 106.9431 3.740182 52 80 0 0.4636364 0 0 0 1 
i 18 107.1577 2.440627 91 80 0 0.6090909 0 0 0 1 
i 2 107.2525 2.979467 76 80 0 0.6818182 0 0 0 1 
i 3 107.2808 3.074557 71 80 0 0.7545455 0 0 0 1 
i 15 107.5962 3.04286 72 80 0 0.3909091 0 0 0 1 
i 17 107.9616 3.48661 59 80 0 0.5363636 0 0 0 1 
i 14 108.5173 3.898664 47 80 0 0.3181818 0 0 0 1 
i 15 109.0033 3.740182 51 80 0 0.3909091 0 0 0 1 
i 2 109.0204 3.106253 69 80 0 0.6818182 0 0 0 1 
i 16 109.1859 4.152236 36 80 0 0.4636364 0 0 0 1 
i 17 110.3055 3.835272 45 80 0 0.5363636 0 0 0 1 
i 3 110.4153 2.472324 90 80 0 0.7545455 0 0 0 1 
i 13 110.613 3.48661 57 80 0 0.2454545 0 0 0 1 
i 11 110.7788 2.852681 78 80 0 0.1727273 0 0 0 1 
i 18 111.0737 2.567413 87 80 0 0.6090909 0 0 0 1 
i 14 112.0085 4.469201 27 80 0 0.3181818 0 0 0 1 
i 17 112.1237 2.757592 81 80 0 0.5363636 0 0 0 1 
i 2 112.6922 4.279022 33 80 0 0.6818182 0 0 0 1 
i 2 112.8349 4.310214 87 80 0 0.6818182 0 0 0 1 
i 2 113.0318 2.377234 93 80 0 0.6818182 0 0 0 1 
i 14 113.0493 2.694199 81 80 0 0.3181818 0 0 0 1 
i 2 113.535 3.740182 51 80 0 0.6818182 0 0 0 1 
i 18 114.2888 2.694199 81 80 0 0.6090909 0 0 0 1 
i 2 114.3536 4.057147 39 80 0 0.6818182 0 0 0 1 
i 3 114.4097 4.279022 33 80 0 0.7545455 0 0 0 1 
i 2 114.4119 3.5817 54 80 0 0.6818182 0 0 0 1 
i 3 114.6829 3.645093 54 80 0 0.7545455 0 0 0 1 
i 14 115.0181 3.267081 69 80 0 0.3181818 0 0 0 1 
i 4 115.8508 3.518307 57 80 0 0.8272727 0 0 0 1 
i 2 116.2364 2.916074 75 80 0 0.6818182 0 0 0 1 
i 3 116.4838 4.342415 30 80 0 0.7545455 0 0 0 1 
i 4 116.5825 3.169646 69 80 0 0.8272727 0 0 0 1 
i 17 116.657 4.12054 39 80 0 0.5363636 0 0 0 1 
i 13 116.696 3.137949 69 80 0 0.2454545 0 0 0 1 
i 4 116.9014 4.12054 39 80 0 0.8272727 0 0 0 1 
i 17 117.0639 3.169646 69 80 0 0.5363636 0 0 0 1 
i 18 117.1279 2.59911 87 80 0 0.6090909 0 0 0 1 
i 3 117.1871 2.725895 81 80 0 0.7545455 0 0 0 1 
i 11 117.3512 3.613396 54 80 0 0.1727273 0 0 0 1 
i 2 117.4311 5.042845 30 80 0 0.6818182 0 0 0 1 
i 14 117.513 3.930361 45 80 0 0.3181818 0 0 0 1 
i 2 117.9027 4.183933 36 80 0 0.6818182 0 0 0 1 
i 2 118.1052 3.106253 69 80 0 0.6818182 0 0 0 1 
i 14 118.1822 3.328128 63 80 0 0.3181818 0 0 0 1 
i 16 118.4455 4.088843 39 80 0 0.4636364 0 0 0 1 
i 14 118.6273 2.50402 90 80 0 0.3181818 0 0 0 1 
i 2 118.6542 3.993754 42 80 0 0.6818182 0 0 0 1 
i 3 118.956 3.676789 51 80 0 0.7545455 0 0 0 1 
i 18 119.4706 3.137949 71 80 0 0.6090909 0 0 0 1 
i 2 119.9931 4.704328 39 80 0 0.6818182 0 0 0 1 
i 14 120.0943 3.835272 47 80 0 0.3181818 0 0 0 1 
i 15 120.5156 3.04286 75 80 0 0.3909091 0 0 0 1 
i 17 120.7916 2.916074 75 80 0 0.5363636 0 0 0 1 
i 18 120.8936 2.725895 83 80 0 0.6090909 0 0 0 1 
i 15 121.2485 4.12054 39 80 0 0.3909091 0 0 0 1 
i 16 122.0962 3.074557 71 80 0 0.4636364 0 0 0 1 
i 13 122.1723 2.662503 87 80 0 0.2454545 0 0 0 1 
i 4 122.1809 2.630806 87 80 0 0.8272727 0 0 0 1 
i 3 122.4424 3.359825 63 80 0 0.7545455 0 0 0 1 
i 3 122.5746 3.074557 71 80 0 0.7545455 0 0 0 1 
i 13 122.6037 3.835272 47 80 0 0.2454545 0 0 0 1 
i 18 123.3217 2.567413 87 80 0 0.6090909 0 0 0 1 
i 2 123.3309 4.02545 42 80 0 0.6818182 0 0 0 1 
i 13 123.5565 2.979467 75 80 0 0.2454545 0 0 0 1 
i 16 123.7163 3.169646 67 80 0 0.4636364 0 0 0 1 
i 14 123.8508 4.183933 39 80 0 0.3181818 0 0 0 1 
i 2 124.3808 2.662503 87 80 0 0.6818182 0 0 0 1 
i 2 124.8765 3.740182 52 80 0 0.6818182 0 0 0 1 
i 3 125.9458 2.472324 91 80 0 0.7545455 0 0 0 1 
i 4 126.0017 4.588362 36 80 0 0.8272727 0 0 0 1 
i 2 126.0408 2.59911 88 80 0 0.6818182 0 0 0 1 
i 14 126.3653 3.740182 52 80 0 0.3181818 0 0 0 1 
i 4 126.7238 3.518307 57 80 0 0.8272727 0 0 0 1 
i 14 126.9751 4.088843 40 80 0 0.3181818 0 0 0 1 
i 3 127.019 2.916074 76 80 0 0.7545455 0 0 0 1 
i 13 127.0698 3.962057 43 80 0 0.2454545 0 0 0 1 
i 5 127.2266 3.518307 57 80 0 0.9 0 0 0 1 
i 2 127.4389 3.835272 45 80 0 0.6818182 0 0 0 1 
i 2 128.2705 4.469201 28 80 0 0.6818182 0 0 0 1 
i 2 128.5608 3.962057 43 80 0 0.6818182 0 0 0 1 
i 17 129.5551 4.088843 40 80 0 0.5363636 0 0 0 1 
i 3 129.7905 3.962057 42 80 0 0.7545455 0 0 0 1 
i 14 130.2061 2.884378 78 80 0 0.3181818 0 0 0 1 
i 15 130.2548 2.947771 75 80 0 0.3909091 0 0 0 1 
i 2 131.1102 3.803575 48 80 0 0.6818182 0 0 0 1 
i 14 132.2872 3.074557 69 80 0 0.3181818 0 0 0 1 
i 17 132.6874 2.820985 78 80 0 0.5363636 0 0 0 1 
i 13 133.8931 2.725895 81 80 0 0.2454545 0 0 0 1 
i 2 134.0473 4.310718 33 80 0 0.6818182 0 0 0 1 
i 15 134.1995 3.993754 42 80 0 0.3909091 0 0 0 1 
i 14 134.2963 3.835272 45 80 0 0.3181818 0 0 0 1 
i 5 134.3656 3.803575 48 80 0 0.9 0 0 0 1 
i 17 135.0531 3.835272 45 80 0 0.5363636 0 0 0 1 
i 14 135.4347 3.106253 69 80 0 0.3181818 0 0 0 1 
i 11 135.4747 3.264735 64 80 0 0.1727273 0 0 0 1 
i 2 135.5011 2.630806 84 80 0 0.6818182 0 0 0 1 
i 16 135.5332 3.803575 48 80 0 0.4636364 0 0 0 1 
i 4 135.5498 3.740182 52 80 0 0.8272727 0 0 0 1 
i 13 135.6146 3.074557 69 80 0 0.2454545 0 0 0 1 
i 17 135.7274 2.852681 79 80 0 0.5363636 0 0 0 1 
i 11 136.5325 4.183933 36 80 0 0.1727273 0 0 0 1 
i 16 136.8518 3.835272 45 80 0 0.4636364 0 0 0 1 
i 15 138.1131 3.930361 43 80 0 0.3909091 0 0 0 1 
i 14 139.2638 2.820985 79 80 0 0.3181818 0 0 0 1 
i 17 139.4681 2.884378 76 80 0 0.5363636 0 0 0 1 
i 17 139.5268 3.169646 67 80 0 0.5363636 0 0 0 1 
i 18 139.8512 3.074557 69 80 0 0.6090909 0 0 0 1 
i 17 140.284 3.645093 54 80 0 0.5363636 0 0 0 1 
i 17 140.5358 2.535717 87 80 0 0.5363636 0 0 0 1 
i 14 140.5873 2.377234 94 80 0 0.3181818 0 0 0 1 
i 13 140.6232 4.279022 34 80 0 0.2454545 0 0 0 1 
i 17 140.7901 2.59911 85 80 0 0.5363636 0 0 0 1 
i 13 141.8129 3.074557 70 80 0 0.2454545 0 0 0 1 
i 16 142.4958 2.59911 85 80 0 0.4636364 0 0 0 1 
i 3 143.0837 3.803575 49 80 0 0.7545455 0 0 0 1 
i 16 143.1269 3.613396 54 80 0 0.4636364 0 0 0 1 
i 18 143.1542 4.405808 30 80 0 0.6090909 0 0 0 1 
i 17 143.3217 3.993754 42 80 0 0.5363636 0 0 0 1 
i 15 143.3935 3.898664 46 80 0 0.3909091 0 0 0 1 
i 18 143.5907 3.771879 49 80 0 0.6090909 0 0 0 1 
i 18 143.6753 3.613396 54 80 0 0.6090909 0 0 0 1 
i 2 143.7188 3.993754 42 80 0 0.6818182 0 0 0 1 
i 17 143.9013 2.757592 82 80 0 0.5363636 0 0 0 1 
i 13 144.0297 4.02545 42 80 0 0.2454545 0 0 0 1 
i 13 144.0716 3.011164 73 80 0 0.2454545 0 0 0 1 
i 11 144.1892 3.898664 46 80 0 0.1727273 0 0 0 1 
i 4 144.3873 3.48661 58 80 0 0.8272727 0 0 0 1 
i 17 145.9115 2.852681 77 80 0 0.5363636 0 0 0 1 
i 16 146.1738 3.740182 51 80 0 0.4636364 0 0 0 1 
i 2 146.9051 3.993754 41 80 0 0.6818182 0 0 0 1 
i 13 147.0888 3.993754 41 80 0 0.2454545 0 0 0 1 
i 2 147.5992 3.233039 65 80 0 0.6818182 0 0 0 1 
i 2 148.0635 3.962057 45 80 0 0.6818182 0 0 0 1 
i 14 148.7397 3.930361 45 80 0 0.3181818 0 0 0 1 
i 14 148.7624 3.48661 57 80 0 0.3181818 0 0 0 1 
i 14 149.0535 4.215629 33 80 0 0.3181818 0 0 0 1 
i 15 149.5044 4.374111 29 80 0 0.3909091 0 0 0 1 
i 17 149.5542 3.771879 48 80 0 0.5363636 0 0 0 1 
i 2 149.5929 4.405808 29 80 0 0.6818182 0 0 0 1 
i 14 149.6148 3.296432 63 80 0 0.3181818 0 0 0 1 
i 2 150.3717 2.662503 85 80 0 0.6818182 0 0 0 1 
i 2 150.4906 3.074557 70 80 0 0.6818182 0 0 0 1 
i 14 150.4921 3.48661 58 80 0 0.3181818 0 0 0 1 
i 14 151.5032 8.633689 53 80 0 0.3181818 0 0 0 1 
i 4 151.719 2.979467 73 80 0 0.8272727 0 0 0 1 
i 16 152.0504 2.440627 93 80 0 0.4636364 0 0 0 1 
i 14 152.3867 3.264735 65 80 0 0.3181818 0 0 0 1 
i 2 153.7289 4.088843 41 80 0 0.6818182 0 0 0 1 
i 5 153.8389 3.550003 57 80 0 0.9 0 0 0 1 
i 3 154.1753 3.930361 45 80 0 0.7545455 0 0 0 1 
i 11 154.3046 4.437504 29 80 0 0.1727273 0 0 0 1 
i 13 154.3311 2.630806 85 80 0 0.2454545 0 0 0 1 
i 2 154.5284 2.535717 89 80 0 0.6818182 0 0 0 1 
i 14 154.5291 3.454914 58 80 0 0.3181818 0 0 0 1 
i 5 155.3114 2.884378 77 80 0 0.9 0 0 0 1 
i 14 155.6118 2.979467 73 80 0 0.3181818 0 0 0 1 
i 2 156.0216 6.059565 29 80 0 0.6818182 0 0 0 1 
i 16 156.2241 4.12054 37 80 0 0.4636364 0 0 0 1 
i 2 156.4264 4.951591 45 80 0 0.6818182 0 0 0 1 
i 14 156.4766 2.820985 81 80 0 0.3181818 0 0 0 1 
i 16 156.9523 3.011164 73 80 0 0.4636364 0 0 0 1 
i 16 157.6187 2.852681 77 80 0 0.4636364 0 0 0 1 
i 4 157.8992 3.296432 65 80 0 0.8272727 0 0 0 1 
i 16 158.5992 2.757592 81 80 0 0.4636364 0 0 0 1 
i 4 158.8346 2.377234 93 80 0 0.8272727 0 0 0 1 
i 2 159.0965 2.820985 81 80 0 0.6818182 0 0 0 1 
i 18 159.6535 2.789288 81 80 0 0.6090909 0 0 0 1 
i 18 159.6918 2.472324 89 80 0 0.6090909 0 0 0 1 
i 18 159.8484 4.088843 41 80 0 0.6090909 0 0 0 1 
i 17 160.284 3.106253 69 80 0 0.5363636 0 0 0 1 
i 14 160.6864 5.023752 85 80 0 0.3181818 0 0 0 1 
i 18 161.2372 4.279022 34 80 0 0.6090909 0 0 0 1 
i 2 161.605 2.535717 87 80 0 0.6818182 0 0 0 1 
i 17 162.0136 3.613396 54 80 0 0.5363636 0 0 0 1 
i 11 162.0155 2.630806 85 80 0 0.1727273 0 0 0 1 
i 14 162.2463 3.5817 54 80 0 0.3181818 0 0 0 1 
i 18 162.9239 2.979467 73 80 0 0.6090909 0 0 0 1 
i 18 163.302 2.97425 82 80 0 0.6090909 0 0 0 1 
i 3 163.3794 2.757592 82 80 0 0.7545455 0 0 0 1 
i 11 163.734 4.374111 30 80 0 0.1727273 0 0 0 1 
i 18 163.8514 4.057147 39 80 0 0.6090909 0 0 0 1 
i 2 164.1642 2.757592 82 80 0 0.6818182 0 0 0 1 
i 14 164.6412 3.962057 42 80 0 0.3181818 0 0 0 1 
i 4 164.923 2.50402 90 80 0 0.8272727 0 0 0 1 
i 16 165.2791 3.48661 58 80 0 0.4636364 0 0 0 1 
i 3 166.0088 3.708486 53 80 0 0.7545455 0 0 0 1 
i 3 166.4114 2.725895 82 80 0 0.7545455 0 0 0 1 
i 17 167.0611 2.916074 77 80 0 0.5363636 0 0 0 1 
i 18 167.0891 2.535717 89 80 0 0.6090909 0 0 0 1 
i 14 167.191 4.057147 41 80 0 0.3181818 0 0 0 1 
i 4 167.4326 3.613396 53 80 0 0.8272727 0 0 0 1 
i 16 167.9934 3.930361 45 80 0 0.4636364 0 0 0 1 
i 3 168.3371 2.757592 81 80 0 0.7545455 0 0 0 1 
i 14 168.6049 3.898664 45 80 0 0.3181818 0 0 0 1 
i 16 169.1401 3.803575 49 80 0 0.4636364 0 0 0 1 
i 18 169.7727 2.440627 93 80 0 0.6090909 0 0 0 1 
i 2 169.8255 4.088843 41 80 0 0.6818182 0 0 0 1 
i 2 170.048 3.201342 69 80 0 0.6818182 0 0 0 1 
i 18 170.1048 3.898664 45 80 0 0.6090909 0 0 0 1 
i 14 170.1056 3.866968 46 80 0 0.3181818 0 0 0 1 
i 3 170.1533 2.979467 73 80 0 0.7545455 0 0 0 1 
i 18 170.2799 3.645093 53 80 0 0.6090909 0 0 0 1 
i 3 170.5744 2.345538 94 80 0 0.7545455 0 0 0 1 
i 13 170.784 3.993754 41 80 0 0.2454545 0 0 0 1 
i 15 170.9156 4.057147 41 80 0 0.3909091 0 0 0 1 
i 16 171.5033 2.884378 78 80 0 0.4636364 0 0 0 1 
i 17 171.6615 3.993754 42 80 0 0.5363636 0 0 0 1 
i 4 172.1594 3.993754 42 80 0 0.8272727 0 0 0 1 
i 3 172.5335 2.947771 75 80 0 0.7545455 0 0 0 1 
i 18 173.2392 2.535717 87 80 0 0.6090909 0 0 0 1 
i 10 173.3321 2.916074 75 80 0 0.1 0 0 0 1 
i 14 174.2437 2.789288 82 80 0 0.3181818 0 0 0 1 
i 18 174.2837 3.613396 54 80 0 0.6090909 0 0 0 1 
i 11 174.5998 2.947771 75 80 0 0.1727273 0 0 0 1 
i 16 174.804 3.296432 63 80 0 0.4636364 0 0 0 1 
i 17 175.2065 4.057147 39 80 0 0.5363636 0 0 0 1 
i 17 175.3357 2.313841 94 80 0 0.5363636 0 0 0 1 
i 2 175.9711 3.866968 46 80 0 0.6818182 0 0 0 1 
i 2 176.019 2.884378 78 80 0 0.6818182 0 0 0 1 
i 15 176.0555 3.771879 48 80 0 0.3909091 0 0 0 1 
i 15 176.2179 3.106253 70 80 0 0.3909091 0 0 0 1 
i 14 176.4474 6.381819 34 80 0 0.3181818 0 0 0 1 
i 4 176.8207 3.5817 54 80 0 0.8272727 0 0 0 1 
i 13 177.005 4.570181 75 80 0 0.2454545 0 0 0 1 
i 4 177.4036 2.50402 90 80 0 0.8272727 0 0 0 1 
i 4 177.4546 3.233039 66 80 0 0.8272727 0 0 0 1 
i 14 178.2486 3.550003 58 80 0 0.3181818 0 0 0 1 
i 4 178.5902 3.676789 51 80 0 0.8272727 0 0 0 1 
i 3 178.6616 2.979467 73 80 0 0.7545455 0 0 0 1 
i 11 179.2872 4.310718 34 80 0 0.1727273 0 0 0 1 
i 4 180.222 2.947771 75 80 0 0.8272727 0 0 0 1 
i 18 180.328 3.5817 54 80 0 0.6090909 0 0 0 1 
i 3 180.371 2.345538 94 80 0 0.7545455 0 0 0 1 
i 18 180.6147 4.279022 34 80 0 0.6090909 0 0 0 1 
i 15 180.7984 3.328128 63 80 0 0.3909091 0 0 0 1 
i 17 181.0644 4.12054 37 80 0 0.5363636 0 0 0 1 
i 2 181.6308 4.183933 37 80 0 0.6818182 0 0 0 1 
i 2 181.7774 2.345538 94 80 0 0.6818182 0 0 0 1 
i 14 181.9008 3.48661 58 80 0 0.3181818 0 0 0 1 
i 2 182.3162 3.866968 46 80 0 0.6818182 0 0 0 1 
i 15 183.1281 4.12054 37 80 0 0.3909091 0 0 0 1 
i 2 183.2517 4.532594 25 80 0 0.6818182 0 0 0 1 
i 16 183.2872 2.820985 81 80 0 0.4636364 0 0 0 1 
i 3 183.5968 2.947771 77 80 0 0.7545455 0 0 0 1 
i 17 183.9725 3.106253 70 80 0 0.5363636 0 0 0 1 
i 17 184.8745 3.708486 53 80 0 0.5363636 0 0 0 1 
i 15 185.354 3.835272 46 80 0 0.3909091 0 0 0 1 
i 17 185.7917 4.56429 25 80 0 0.5363636 0 0 0 1 
i 11 185.8132 3.962057 45 80 0 0.1727273 0 0 0 1 
i 4 186.2356 2.947771 77 80 0 0.8272727 0 0 0 1 
i 17 186.3293 3.328128 65 80 0 0.5363636 0 0 0 1 
i 16 186.5993 4.279022 33 80 0 0.4636364 0 0 0 1 
i 11 186.7874 2.757592 81 80 0 0.1727273 0 0 0 1 
i 16 186.8323 2.662503 84 80 0 0.4636364 0 0 0 1 
i 18 186.8362 2.916074 76 80 0 0.6090909 0 0 0 1 
i 4 187.1024 2.916074 76 80 0 0.8272727 0 0 0 1 
i 3 187.359 4.310718 33 80 0 0.7545455 0 0 0 1 
i 17 187.4243 4.500897 28 80 0 0.5363636 0 0 0 1 
i 2 187.5079 2.50402 89 80 0 0.6818182 0 0 0 1 
i 17 188.1237 4.152236 36 80 0 0.5363636 0 0 0 1 
i 3 188.525 3.454914 57 80 0 0.7545455 0 0 0 1 
i 4 189.2705 3.5817 57 80 0 0.8272727 0 0 0 1 
i 17 189.341 4.088843 40 80 0 0.5363636 0 0 0 1 
i 4 189.366 3.106253 69 80 0 0.8272727 0 0 0 1 
i 18 189.8187 4.02545 41 80 0 0.6090909 0 0 0 1 
i 13 190.146 4.374111 29 80 0 0.2454545 0 0 0 1 
i 14 190.1476 2.789288 81 80 0 0.3181818 0 0 0 1 
i 14 190.5746 3.803575 48 80 0 0.3181818 0 0 0 1 
i 3 190.837 3.740182 52 80 0 0.7545455 0 0 0 1 
i 17 193.2356 4.02545 41 80 0 0.5363636 0 0 0 1 
i 2 193.4182 3.137949 69 80 0 0.6818182 0 0 0 1 
i 3 193.6636 2.757592 81 80 0 0.7545455 0 0 0 1 
i 3 193.6961 3.866968 45 80 0 0.7545455 0 0 0 1 
i 13 195.468 3.233039 65 80 0 0.2454545 0 0 0 1 
i 15 195.5215 3.359825 64 80 0 0.3909091 0 0 0 1 
i 15 195.6174 2.440627 93 80 0 0.3909091 0 0 0 1 
i 16 195.7238 3.5817 57 80 0 0.4636364 0 0 0 1 
i 4 196.0891 3.803575 48 80 0 0.8272727 0 0 0 1 
i 13 196.1909 2.979467 76 80 0 0.2454545 0 0 0 1 
i 14 196.7475 4.310718 33 80 0 0.3181818 0 0 0 1 
i 4 198.4407 2.50402 88 80 0 0.8272727 0 0 0 1 
i 13 198.8654 3.201342 67 80 0 0.2454545 0 0 0 1 
i 15 199.0655 2.59911 88 80 0 0.3909091 0 0 0 1 
i 3 199.714 2.947771 76 80 0 0.7545455 0 0 0 1 
i 3 200.0697 4.12054 40 80 0 0.7545455 0 0 0 1 
i 2 200.316 4.532594 24 80 0 0.6818182 0 0 0 1 
i 16 200.4304 3.359825 64 80 0 0.4636364 0 0 0 1 
i 16 200.4913 2.757592 81 80 0 0.4636364 0 0 0 1 
i 18 202.6589 3.169646 67 80 0 0.6090909 0 0 0 1 
i 4 203.6036 3.613396 55 80 0 0.8272727 0 0 0 1 
i 4 204.1815 4.02545 40 80 0 0.8272727 0 0 0 1 
i 4 204.9092 2.979467 76 80 0 0.8272727 0 0 0 1 
i 17 205.2394 3.106253 69 80 0 0.5363636 0 0 0 1 
i 14 205.488 4.310718 31 80 0 0.3181818 0 0 0 1 
i 13 206.0319 3.074557 69 80 0 0.2454545 0 0 0 1 
i 15 206.4102 2.789288 79 80 0 0.3909091 0 0 0 1 
i 14 207.4695 3.962057 45 80 0 0.3181818 0 0 0 1 
i 18 208.5355 2.757592 81 80 0 0.6090909 0 0 0 1 
i 15 208.9676 2.345538 94 80 0 0.3909091 0 0 0 1 
i 4 209.1518 2.852681 77 80 0 0.8272727 0 0 0 1 
i 16 210.1829 2.725895 82 80 0 0.4636364 0 0 0 1 
i 17 210.5676 4.56429 26 80 0 0.5363636 0 0 0 1 
i 17 211.0082 3.106253 70 80 0 0.5363636 0 0 0 1 
i 11 211.0783 4.405808 29 80 0 0.1727273 0 0 0 1 
i 3 211.1156 2.884378 77 80 0 0.7545455 0 0 0 1 
i 3 211.5561 4.02545 41 80 0 0.7545455 0 0 0 1 
i 18 211.8776 3.233039 65 80 0 0.6090909 0 0 0 1 
i 11 211.9504 3.106253 70 80 0 0.1727273 0 0 0 1 
i 13 212.0671 3.328128 62 80 0 0.2454545 0 0 0 1 
i 18 212.1095 4.183933 38 80 0 0.6090909 0 0 0 1 
i 14 212.4693 2.694199 82 80 0 0.3181818 0 0 0 1 
i 16 213.4106 3.264735 64 80 0 0.4636364 0 0 0 1 
i 17 213.9909 3.233039 67 80 0 0.5363636 0 0 0 1 
i 2 214.2253 3.04286 72 80 0 0.6818182 0 0 0 1 
i 5 214.6838 4.183933 36 80 0 0.9 0 0 0 1 
i 4 216.3208 4.088843 40 80 0 0.8272727 0 0 0 1 
i 2 217.2689 2.916074 76 80 0 0.6818182 0 0 0 1 
i 14 217.7039 3.771879 48 80 0 0.3181818 0 0 0 1 
i 3 217.9457 2.50402 88 80 0 0.7545455 0 0 0 1 
i 14 218.0557 2.440627 91 80 0 0.3181818 0 0 0 1 
i 4 218.6134 2.50402 88 80 0 0.8272727 0 0 0 1 
i 14 218.7986 4.215629 34 80 0 0.3181818 0 0 0 1 
i 3 219.847 4.057147 40 80 0 0.7545455 0 0 0 1 
i 11 219.8792 3.930361 43 80 0 0.1727273 0 0 0 1 
i 17 220.4271 4.02545 40 80 0 0.5363636 0 0 0 1 
i 2 221.3555 3.676789 52 80 0 0.6818182 0 0 0 1 
i 2 221.8854 2.757592 82 80 0 0.6818182 0 0 0 1 
i 4 222.0593 3.771879 50 80 0 0.8272727 0 0 0 1 
i 11 222.5049 4.057147 40 80 0 0.1727273 0 0 0 1 
i 2 222.5369 3.993754 43 80 0 0.6818182 0 0 0 1 
i 18 222.8329 3.328128 62 80 0 0.6090909 0 0 0 1 
i 14 223.5133 4.088843 40 80 0 0.3181818 0 0 0 1 
i 18 224.2511 6.202348 43 80 0 0.6090909 0 0 0 1 
i 16 224.3378 3.074557 69 80 0 0.4636364 0 0 0 1 
i 16 224.9882 4.12054 40 80 0 0.4636364 0 0 0 1 
i 2 225.7466 3.708486 52 80 0 0.6818182 0 0 0 1 
i 16 225.8566 3.201342 67 80 0 0.4636364 0 0 0 1 
i 2 226.4775 2.852681 79 80 0 0.6818182 0 0 0 1 
i 13 226.719 3.866968 45 80 0 0.2454545 0 0 0 1 
i 16 227.3091 2.852681 79 80 0 0.4636364 0 0 0 1 
i 11 227.6854 2.725895 81 80 0 0.1727273 0 0 0 1 
i 17 227.785 3.645093 52 80 0 0.5363636 0 0 0 1 
i 14 227.9008 3.740182 52 80 0 0.3181818 0 0 0 1 
i 3 228.0366 2.408931 91 80 0 0.7545455 0 0 0 1 
i 13 228.376 3.169646 67 80 0 0.2454545 0 0 0 1 
i 15 228.5833 4.057147 40 80 0 0.3909091 0 0 0 1 
i 11 229.0897 3.803575 48 80 0 0.1727273 0 0 0 1 
i 14 229.671 4.405808 28 80 0 0.3181818 0 0 0 1 
i 10 229.6803 2.725895 82 80 0 0.1 0 0 0 1 
i 2 229.7632 3.898664 46 80 0 0.6818182 0 0 0 1 
i 17 230.3912 3.822257 67 80 0 0.5363636 0 0 0 1 
i 16 231.5225 2.59911 88 80 0 0.4636364 0 0 0 1 
i 2 231.8258 3.233039 67 80 0 0.6818182 0 0 0 1 
i 13 231.9646 4.183933 36 80 0 0.2454545 0 0 0 1 
i 10 231.9779 2.884378 76 80 0 0.1 0 0 0 1 
i 13 233.3564 3.962057 44 80 0 0.2454545 0 0 0 1 
i 17 234.3349 2.757592 80 80 0 0.5363636 0 0 0 1 
i 14 235.4904 2.725895 83 80 0 0.3181818 0 0 0 1 
i 15 235.7061 3.993754 44 80 0 0.3909091 0 0 0 1 
i 11 235.9171 2.852681 80 80 0 0.1727273 0 0 0 1 
i 17 236.0413 3.074557 71 80 0 0.5363636 0 0 0 1 
i 11 236.2547 3.04286 75 80 0 0.1727273 0 0 0 1 
i 2 236.3565 3.106253 71 80 0 0.6818182 0 0 0 1 
i 15 236.7081 7.32642 39 80 0 0.3909091 0 0 0 1 
i 14 236.7491 4.088843 39 80 0 0.3181818 0 0 0 1 
i 17 237.1394 2.852681 80 80 0 0.5363636 0 0 0 1 
i 15 237.1632 4.342415 32 80 0 0.3909091 0 0 0 1 
i 11 237.2995 4.405808 28 80 0 0.1727273 0 0 0 1 
i 16 237.4897 4.088843 39 80 0 0.4636364 0 0 0 1 
i 17 237.9534 5.288157 27 80 0 0.5363636 0 0 0 1 
i 4 238.1351 3.708486 51 80 0 0.8272727 0 0 0 1 
i 14 239.1106 2.820985 79 80 0 0.3181818 0 0 0 1 
i 16 239.2708 4.469201 27 80 0 0.4636364 0 0 0 1 
i 2 239.4758 3.454914 59 80 0 0.6818182 0 0 0 1 
i 14 239.5166 3.993754 43 80 0 0.3181818 0 0 0 1 
i 15 239.809 4.811298 43 80 0 0.3909091 0 0 0 1 
i 13 239.8976 3.454914 59 80 0 0.2454545 0 0 0 1 
i 13 240.159 4.405808 31 80 0 0.2454545 0 0 0 1 
i 13 240.3262 3.074557 71 80 0 0.2454545 0 0 0 1 
i 18 240.5949 4.247325 34 80 0 0.6090909 0 0 0 1 
i 18 241.7566 3.494906 79 80 0 0.6090909 0 0 0 1 
i 14 242.2707 2.884378 79 80 0 0.3181818 0 0 0 1 
i 3 242.5671 3.708486 51 80 0 0.7545455 0 0 0 1 
i 18 242.6385 3.930361 43 80 0 0.6090909 0 0 0 1 
i 18 243.1022 3.866968 46 80 0 0.6090909 0 0 0 1 
i 3 243.8366 4.183933 37 80 0 0.7545455 0 0 0 1 
i 2 244.3999 7.817468 37 80 0 0.6818182 0 0 0 1 
i 17 244.869 3.074557 70 80 0 0.5363636 0 0 0 1 
i 13 244.981 3.803575 49 80 0 0.2454545 0 0 0 1 
i 14 245.3049 3.264735 64 80 0 0.3181818 0 0 0 1 
i 16 245.6885 2.694199 82 80 0 0.4636364 0 0 0 1 
i 16 245.9069 2.852681 79 80 0 0.4636364 0 0 0 1 
i 13 246.2326 3.993754 43 80 0 0.2454545 0 0 0 1 
i 13 246.2855 2.789288 79 80 0 0.2454545 0 0 0 1 
i 15 246.2958 4.057147 40 80 0 0.3909091 0 0 0 1 
i 17 247.423 3.866968 46 80 0 0.5363636 0 0 0 1 
i 17 247.624 2.820985 79 80 0 0.5363636 0 0 0 1 
i 2 247.9722 3.993754 43 80 0 0.6818182 0 0 0 1 
i 18 248.3393 3.137949 70 80 0 0.6090909 0 0 0 1 
i 14 248.4915 2.567413 88 80 0 0.3181818 0 0 0 1 
i 14 248.8748 3.835272 46 80 0 0.3181818 0 0 0 1 
i 16 248.9217 3.04286 73 80 0 0.4636364 0 0 0 1 
i 2 249.0368 3.106253 70 80 0 0.6818182 0 0 0 1 
i 16 249.8155 2.852681 79 80 0 0.4636364 0 0 0 1 
i 14 250.9245 3.676789 52 80 0 0.3181818 0 0 0 1 
i 15 251.0495 4.12054 37 80 0 0.3909091 0 0 0 1 
i 11 252.1121 3.011164 73 80 0 0.1727273 0 0 0 1 
i 4 252.2506 3.676789 52 80 0 0.8272727 0 0 0 1 
i 18 252.2555 2.820985 79 80 0 0.6090909 0 0 0 1 
i 10 252.3581 3.359825 61 80 0 0.1 0 0 0 1 
i 13 252.5379 3.898664 46 80 0 0.2454545 0 0 0 1 
i 13 252.5568 2.440627 91 80 0 0.2454545 0 0 0 1 
i 17 252.6351 2.757592 82 80 0 0.5363636 0 0 0 1 
i 17 252.9588 2.59911 85 80 0 0.5363636 0 0 0 1 
i 2 253.0133 3.201342 67 80 0 0.6818182 0 0 0 1 
i 14 254.1046 4.247325 34 80 0 0.3181818 0 0 0 1 
i 17 254.2287 2.852681 80 80 0 0.5363636 0 0 0 1 
i 17 254.2628 3.391521 61 80 0 0.5363636 0 0 0 1 
i 2 254.6349 3.074557 70 80 0 0.6818182 0 0 0 1 
i 11 254.6525 4.500897 25 80 0 0.1727273 0 0 0 1 
i 14 254.9099 3.074557 70 80 0 0.3181818 0 0 0 1 
i 17 255.1742 4.469201 28 80 0 0.5363636 0 0 0 1 
i 11 255.2823 3.898664 44 80 0 0.1727273 0 0 0 1 
i 15 255.4426 2.408931 92 80 0 0.3909091 0 0 0 1 
i 2 255.7588 2.313841 94 80 0 0.6818182 0 0 0 1 
i 18 256.0005 2.50402 88 80 0 0.6090909 0 0 0 1 
i 13 256.1316 2.916074 76 80 0 0.2454545 0 0 0 1 
i 2 257.4369 3.48661 58 80 0 0.6818182 0 0 0 1 
i 17 257.9028 3.771879 49 80 0 0.5363636 0 0 0 1 
i 14 257.9617 2.50402 88 80 0 0.3181818 0 0 0 1 
i 3 258.2287 3.676789 52 80 0 0.7545455 0 0 0 1 
i 2 258.2294 3.676789 52 80 0 0.6818182 0 0 0 1 
i 14 258.8485 2.947771 76 80 0 0.3181818 0 0 0 1 
i 2 258.9411 4.374111 32 80 0 0.6818182 0 0 0 1 
i 15 259.0662 3.993754 44 80 0 0.3909091 0 0 0 1 
i 3 259.2175 4.183933 37 80 0 0.7545455 0 0 0 1 
i 14 259.8501 2.725895 83 80 0 0.3181818 0 0 0 1 
i 18 259.9856 4.294257 63 80 0 0.6090909 0 0 0 1 
i 4 260.0556 2.852681 80 80 0 0.8272727 0 0 0 1 
i 18 260.165 4.02545 40 80 0 0.6090909 0 0 0 1 
i 15 260.1958 4.342415 32 80 0 0.3909091 0 0 0 1 
i 11 260.2529 3.011164 75 80 0 0.1727273 0 0 0 1 
i 16 260.2848 4.183933 39 80 0 0.4636364 0 0 0 1 
i 11 260.3853 2.757592 80 80 0 0.1727273 0 0 0 1 
i 2 260.4356 2.979467 75 80 0 0.6818182 0 0 0 1 
i 14 260.7142 2.630806 87 80 0 0.3181818 0 0 0 1 
i 18 261.0463 3.48661 59 80 0 0.6090909 0 0 0 1 
i 5 261.2213 4.152236 39 80 0 0.9 0 0 0 1 
i 17 261.2437 5.597346 39 80 0 0.5363636 0 0 0 1 
i 18 261.4423 3.074557 71 80 0 0.6090909 0 0 0 1 
i 11 261.4624 3.169646 68 80 0 0.1727273 0 0 0 1 
i 15 262.4184 3.835272 47 80 0 0.3909091 0 0 0 1 
i 16 262.5946 2.757592 80 80 0 0.4636364 0 0 0 1 
i 4 262.9478 3.866968 47 80 0 0.8272727 0 0 0 1 
i 2 263.7886 2.820985 80 80 0 0.6818182 0 0 0 1 
i 18 264.7413 4.342415 31 80 0 0.6090909 0 0 0 1 
i 4 265.0362 3.708486 52 80 0 0.8272727 0 0 0 1 
i 13 265.119 3.074557 70 80 0 0.2454545 0 0 0 1 
i 15 265.4337 4.437504 28 80 0 0.3909091 0 0 0 1 
i 18 265.5119 3.48661 58 80 0 0.6090909 0 0 0 1 
i 17 265.9294 2.789288 79 80 0 0.5363636 0 0 0 1 
i 18 266.3963 2.662503 85 80 0 0.6090909 0 0 0 1 
i 10 266.6284 3.771879 49 80 0 0.1 0 0 0 1 
i 3 266.6423 2.757592 82 80 0 0.7545455 0 0 0 1 
i 2 266.6683 4.342415 31 80 0 0.6818182 0 0 0 1 
i 2 266.6812 3.613396 55 80 0 0.6818182 0 0 0 1 
i 2 267.6053 5.911217 46 80 0 0.6818182 0 0 0 1 
i 14 267.6889 3.835272 46 80 0 0.3181818 0 0 0 1 
i 15 268.3209 3.169646 67 80 0 0.3909091 0 0 0 1 
i 13 268.3919 3.740182 49 80 0 0.2454545 0 0 0 1 
i 15 268.4022 3.296432 64 80 0 0.3909091 0 0 0 1 
i 11 268.7158 3.074557 70 80 0 0.1727273 0 0 0 1 
i 2 270.0435 2.789288 79 80 0 0.6818182 0 0 0 1 
i 2 270.7844 2.916074 76 80 0 0.6818182 0 0 0 1 
i 11 271.2097 3.04286 73 80 0 0.1727273 0 0 0 1 
i 15 271.4404 2.757592 82 80 0 0.3909091 0 0 0 1 
i 17 272.2372 4.183933 37 80 0 0.5363636 0 0 0 1 
i 14 272.7238 2.820985 79 80 0 0.3181818 0 0 0 1 
i 18 273.1205 2.757592 82 80 0 0.6090909 0 0 0 1 
i 2 275.1587 4.374111 32 80 0 0.6818182 0 0 0 1 
i 14 275.2651 4.057147 40 80 0 0.3181818 0 0 0 1 
i 16 275.3775 2.662503 85 80 0 0.4636364 0 0 0 1 
i 2 275.9381 2.789288 80 80 0 0.6818182 0 0 0 1 
i 2 276.0766 4.215629 35 80 0 0.6818182 0 0 0 1 
i 15 276.47 2.820985 80 80 0 0.3909091 0 0 0 1 
i 18 276.5719 2.789288 80 80 0 0.6090909 0 0 0 1 
i 14 276.5939 3.074557 71 80 0 0.3181818 0 0 0 1 
i 3 277.1299 2.884378 76 80 0 0.7545455 0 0 0 1 
i 18 277.8033 2.630806 85 80 0 0.6090909 0 0 0 1 
i 18 278.2514 3.613396 56 80 0 0.6090909 0 0 0 1 
i 14 278.6365 2.789288 80 80 0 0.3181818 0 0 0 1 
i 10 278.9673 3.296432 64 80 0 0.1 0 0 0 1 
i 2 279.2493 3.923805 73 80 0 0.6818182 0 0 0 1 
i 17 279.4709 3.04286 73 80 0 0.5363636 0 0 0 1 
i 18 279.5643 3.296432 64 80 0 0.6090909 0 0 0 1 
i 11 280.2301 2.662503 85 80 0 0.1727273 0 0 0 1 
i 14 280.8572 2.820985 79 80 0 0.3181818 0 0 0 1 
i 16 280.8841 4.215629 34 80 0 0.4636364 0 0 0 1 
i 3 281.25 7.954778 79 80 0 0.7545455 0 0 0 1 
i 3 281.4241 3.645093 55 80 0 0.7545455 0 0 0 1 
i 16 281.4478 2.535717 87 80 0 0.4636364 0 0 0 1 
i 17 281.7172 2.852681 79 80 0 0.5363636 0 0 0 1 
i 17 281.8082 3.835272 46 80 0 0.5363636 0 0 0 1 
i 17 282.1025 3.740182 49 80 0 0.5363636 0 0 0 1 
i 4 282.1572 3.898664 46 80 0 0.8272727 0 0 0 1 
i 2 282.5839 3.06424 91 80 0 0.6818182 0 0 0 1 
i 16 283.0196 4.405808 31 80 0 0.4636364 0 0 0 1 
i 18 283.9757 4.215629 34 80 0 0.6090909 0 0 0 1 
i 11 284.2238 2.820985 79 80 0 0.1727273 0 0 0 1 
i 18 285.0109 2.947771 75 80 0 0.6090909 0 0 0 1 
i 15 285.0921 4.342415 31 80 0 0.3909091 0 0 0 1 
i 16 285.2024 3.201342 67 80 0 0.4636364 0 0 0 1 
i 15 285.2418 4.183933 36 80 0 0.3909091 0 0 0 1 
i 14 286.1286 4.057147 39 80 0 0.3181818 0 0 0 1 
i 2 286.3371 2.313841 92 80 0 0.6818182 0 0 0 1 
i 18 286.4242 3.847382 80 80 0 0.6090909 0 0 0 1 
i 2 286.5579 3.803575 48 80 0 0.6818182 0 0 0 1 
i 4 286.7042 3.5817 55 80 0 0.8272727 0 0 0 1 
i 15 287.3832 3.5817 55 80 0 0.3909091 0 0 0 1 
i 14 287.7524 3.993754 43 80 0 0.3181818 0 0 0 1 
i 13 287.8473 4.405808 31 80 0 0.2454545 0 0 0 1 
i 16 288.3887 2.408931 92 80 0 0.4636364 0 0 0 1 
i 14 288.7065 2.535717 87 80 0 0.3181818 0 0 0 1 
i 16 289.1125 7.272822 39 80 0 0.4636364 0 0 0 1 
i 10 289.1428 2.820985 79 80 0 0.1 0 0 0 1 
i 17 289.2161 2.662503 84 80 0 0.5363636 0 0 0 1 
i 2 289.2951 2.947771 75 80 0 0.6818182 0 0 0 1 
i 17 290.1632 2.408931 92 80 0 0.5363636 0 0 0 1 
i 2 290.5667 4.803054 51 80 0 0.6818182 0 0 0 1 
i 18 291.2554 2.59911 87 80 0 0.6090909 0 0 0 1 
i 15 291.3118 4.247325 32 80 0 0.3909091 0 0 0 1 
i 11 291.756 4.469201 27 80 0 0.1727273 0 0 0 1 
i 16 291.7733 3.645093 55 80 0 0.4636364 0 0 0 1 
i 4 291.7782 2.345538 92 80 0 0.8272727 0 0 0 1 
i 13 291.8135 4.088843 39 80 0 0.2454545 0 0 0 1 
i 3 292.0161 3.740182 51 80 0 0.7545455 0 0 0 1 
i 3 292.3057 4.12054 39 80 0 0.7545455 0 0 0 1 
i 16 292.4018 2.694199 80 80 0 0.4636364 0 0 0 1 
i 13 292.555 3.074557 68 80 0 0.2454545 0 0 0 1 
i 14 292.7372 3.645093 55 80 0 0.3181818 0 0 0 1 
i 17 292.7816 4.342415 31 80 0 0.5363636 0 0 0 1 
i 14 292.8746 2.884378 79 80 0 0.3181818 0 0 0 1 
i 18 293.2752 4.247325 32 80 0 0.6090909 0 0 0 1 
i 13 293.3805 3.898664 44 80 0 0.2454545 0 0 0 1 
i 15 293.9858 2.820985 79 80 0 0.3909091 0 0 0 1 
i 15 293.9992 3.011164 72 80 0 0.3909091 0 0 0 1 
i 4 294.1641 2.408931 92 80 0 0.8272727 0 0 0 1 
i 14 294.5361 3.233039 67 80 0 0.3181818 0 0 0 1 
i 17 294.5895 3.074557 68 80 0 0.5363636 0 0 0 1 
i 11 294.6805 3.676789 51 80 0 0.1727273 0 0 0 1 
i 2 294.8817 3.771879 48 80 0 0.6818182 0 0 0 1 
i 18 294.9161 2.789288 80 80 0 0.6090909 0 0 0 1 
i 16 295.7557 4.152236 37 80 0 0.4636364 0 0 0 1 
i 14 295.8031 2.567413 89 80 0 0.3181818 0 0 0 1 
i 16 295.9114 3.708486 53 80 0 0.4636364 0 0 0 1 
i 16 296.0571 3.296432 65 80 0 0.4636364 0 0 0 1 
i 2 296.6854 3.930361 44 80 0 0.6818182 0 0 0 1 
i 3 297.4642 2.567413 89 80 0 0.7545455 0 0 0 1 
i 14 297.4869 3.993754 41 80 0 0.3181818 0 0 0 1 
i 13 297.5743 2.630806 85 80 0 0.2454545 0 0 0 1 
i 14 297.6562 2.947771 77 80 0 0.3181818 0 0 0 1 
i 17 298.0049 2.50402 89 80 0 0.5363636 0 0 0 1 
i 2 298.0388 2.820985 80 80 0 0.6818182 0 0 0 1 
i 15 298.4785 3.993754 41 80 0 0.3909091 0 0 0 1 
i 11 298.5706 2.757592 80 80 0 0.1727273 0 0 0 1 
i 2 298.9625 2.345538 92 80 0 0.6818182 0 0 0 1 
i 15 299.6886 3.137949 68 80 0 0.3909091 0 0 0 1 
i 16 300.3094 2.50402 89 80 0 0.4636364 0 0 0 1 
i 2 300.3522 3.740182 49 80 0 0.6818182 0 0 0 1 
i 15 300.5598 2.820985 80 80 0 0.3909091 0 0 0 1 
i 18 300.5642 2.440627 92 80 0 0.6090909 0 0 0 1 
i 10 301.0246 3.454914 56 80 0 0.1 0 0 0 1 
i 3 301.1228 3.201342 68 80 0 0.7545455 0 0 0 1 
i 2 301.3451 2.979467 75 80 0 0.6818182 0 0 0 1 
i 11 301.4221 4.342415 32 80 0 0.1727273 0 0 0 1 
i 2 301.5084 4.279022 32 80 0 0.6818182 0 0 0 1 
i 4 301.5731 2.694199 80 80 0 0.8272727 0 0 0 1 
i 16 301.8503 4.279022 32 80 0 0.4636364 0 0 0 1 
i 16 301.9856 2.725895 80 80 0 0.4636364 0 0 0 1 
i 15 302.0545 2.884378 77 80 0 0.3909091 0 0 0 1 
i 18 302.1614 2.725895 80 80 0 0.6090909 0 0 0 1 
i 13 302.6143 2.440627 92 80 0 0.2454545 0 0 0 1 
i 18 302.6234 3.676789 51 80 0 0.6090909 0 0 0 1 
i 11 303.0756 2.59911 87 80 0 0.1727273 0 0 0 1 
i 18 303.1463 3.898664 44 80 0 0.6090909 0 0 0 1 
i 14 303.2046 2.916074 75 80 0 0.3181818 0 0 0 1 
i 18 303.3981 7.625559 36 80 0 0.6090909 0 0 0 1 
i 2 303.4014 2.440627 92 80 0 0.6818182 0 0 0 1 
i 11 303.7606 3.233039 65 80 0 0.1727273 0 0 0 1 
i 13 304.0835 2.59911 87 80 0 0.2454545 0 0 0 1 
i 18 304.5992 2.313841 92 80 0 0.6090909 0 0 0 1 
i 3 305.472 2.59911 87 80 0 0.7545455 0 0 0 1 
i 4 305.6565 4.183933 36 80 0 0.8272727 0 0 0 1 
i 17 306.0447 2.757592 80 80 0 0.5363636 0 0 0 1 
i 16 306.3348 3.106253 68 80 0 0.4636364 0 0 0 1 
i 15 306.4389 4.02545 43 80 0 0.3909091 0 0 0 1 
i 13 306.6524 3.454914 56 80 0 0.2454545 0 0 0 1 
i 3 306.6538 3.740182 51 80 0 0.7545455 0 0 0 1 
i 13 307.6301 2.884378 79 80 0 0.2454545 0 0 0 1 
i 13 308.1608 3.011164 72 80 0 0.2454545 0 0 0 1 
i 16 308.186 3.359825 63 80 0 0.4636364 0 0 0 1 
i 11 308.469 2.59911 87 80 0 0.1727273 0 0 0 1 
i 17 308.5131 2.59911 87 80 0 0.5363636 0 0 0 1 
i 15 308.9638 2.916074 75 80 0 0.3909091 0 0 0 1 
i 2 309.4263 3.011164 72 80 0 0.6818182 0 0 0 1 
i 14 309.4945 2.377234 92 80 0 0.3181818 0 0 0 1 
i 11 309.6633 4.310718 32 80 0 0.1727273 0 0 0 1 
i 18 309.8005 2.884378 79 80 0 0.6090909 0 0 0 1 
i 3 310.3666 3.04286 72 80 0 0.7545455 0 0 0 1 
i 16 310.8146 4.310718 32 80 0 0.4636364 0 0 0 1 
i 16 311.0124 3.201342 67 80 0 0.4636364 0 0 0 1 
i 2 311.0353 2.979467 75 80 0 0.6818182 0 0 0 1 
i 17 311.4328 4.057147 41 80 0 0.5363636 0 0 0 1 
i 15 311.7215 4.342415 32 80 0 0.3909091 0 0 0 1 
i 16 311.7428 4.02545 41 80 0 0.4636364 0 0 0 1 
i 3 311.7572 2.884378 77 80 0 0.7545455 0 0 0 1 
i 15 312.0431 2.630806 85 80 0 0.3909091 0 0 0 1 
i 13 312.1703 2.630806 85 80 0 0.2454545 0 0 0 1 
i 14 312.3875 3.359825 61 80 0 0.3181818 0 0 0 1 
i 16 313.1102 3.708486 53 80 0 0.4636364 0 0 0 1 
i 2 313.1485 2.630806 85 80 0 0.6818182 0 0 0 1 
i 4 313.2192 3.137949 68 80 0 0.8272727 0 0 0 1 
i 16 313.524 3.930361 44 80 0 0.4636364 0 0 0 1 
i 14 313.5508 3.201342 68 80 0 0.3181818 0 0 0 1 
i 15 313.9129 3.359825 61 80 0 0.3909091 0 0 0 1 
i 2 313.9409 3.962057 44 80 0 0.6818182 0 0 0 1 
i 17 313.9613 3.676789 53 80 0 0.5363636 0 0 0 1 
i 18 314.0132 3.48661 56 80 0 0.6090909 0 0 0 1 
i 10 314.0851 3.708486 53 80 0 0.1 0 0 0 1 
i 17 314.2801 2.440627 92 80 0 0.5363636 0 0 0 1 
i 16 314.314 2.662503 84 80 0 0.4636364 0 0 0 1 
i 16 315.2209 3.011164 73 80 0 0.4636364 0 0 0 1 
i 17 315.2578 3.866968 44 80 0 0.5363636 0 0 0 1 
i 13 315.2928 2.694199 80 80 0 0.2454545 0 0 0 1 
i 2 315.3582 4.437504 29 80 0 0.6818182 0 0 0 1 
i 18 315.4369 2.947771 77 80 0 0.6090909 0 0 0 1 
i 18 315.4552 4.437504 29 80 0 0.6090909 0 0 0 1 
i 16 315.805 4.057147 41 80 0 0.4636364 0 0 0 1 
i 2 315.8887 3.423218 60 80 0 0.6818182 0 0 0 1 
i 15 315.9751 3.898664 44 80 0 0.3909091 0 0 0 1 
i 11 316.1245 2.757592 80 80 0 0.1727273 0 0 0 1 
i 13 316.1408 2.630806 85 80 0 0.2454545 0 0 0 1 
i 17 317.0224 2.820985 79 80 0 0.5363636 0 0 0 1 
i 17 317.0483 4.12054 39 80 0 0.5363636 0 0 0 1 
i 18 317.1136 4.057147 39 80 0 0.6090909 0 0 0 1 
i 18 317.5979 3.169646 68 80 0 0.6090909 0 0 0 1 
i 4 317.9334 4.02545 43 80 0 0.8272727 0 0 0 1 
i 16 318.5973 4.500897 27 80 0 0.4636364 0 0 0 1 
i 14 318.7202 2.757592 80 80 0 0.3181818 0 0 0 1 
i 15 318.995 3.201342 67 80 0 0.3909091 0 0 0 1 
i 14 318.9968 3.645093 55 80 0 0.3181818 0 0 0 1 
i 14 320.0494 2.662503 84 80 0 0.3181818 0 0 0 1 
i 16 320.0546 2.408931 92 80 0 0.4636364 0 0 0 1 
i 15 320.0568 4.565244 79 80 0 0.3909091 0 0 0 1 
i 16 320.1605 3.613396 55 80 0 0.4636364 0 0 0 1 
i 18 320.4445 4.9281 79 80 0 0.6090909 0 0 0 1 
i 17 320.5907 3.5817 55 80 0 0.5363636 0 0 0 1 
i 14 320.758 3.233039 67 80 0 0.3181818 0 0 0 1 
i 16 320.8953 3.296432 63 80 0 0.4636364 0 0 0 1 
i 14 320.9522 4.215629 32 80 0 0.3181818 0 0 0 1 
i 18 321.0781 3.48661 56 80 0 0.6090909 0 0 0 1 
i 11 321.3229 7.636166 43 80 0 0.1727273 0 0 0 1 
i 18 321.4779 3.898664 44 80 0 0.6090909 0 0 0 1 
i 14 322.8179 4.46037 58 80 0 0.3181818 0 0 0 1 
i 14 323.1659 4.215629 34 80 0 0.3181818 0 0 0 1 
i 15 323.1714 2.50402 91 80 0 0.3909091 0 0 0 1 
i 3 323.243 3.423218 61 80 0 0.7545455 0 0 0 1 
i 13 323.4667 4.469201 27 80 0 0.2454545 0 0 0 1 
i 17 323.4824 4.215629 34 80 0 0.5363636 0 0 0 1 
i 15 323.5228 4.152236 37 80 0 0.3909091 0 0 0 1 
i 11 323.6714 2.59911 85 80 0 0.1727273 0 0 0 1 
i 18 323.9457 2.916074 75 80 0 0.6090909 0 0 0 1 
i 11 324.0841 3.011164 73 80 0 0.1727273 0 0 0 1 
i 15 324.098 3.454914 58 80 0 0.3909091 0 0 0 1 
i 13 324.4055 3.898664 46 80 0 0.2454545 0 0 0 1 
i 14 324.6892 2.979467 73 80 0 0.3181818 0 0 0 1 
i 18 324.7451 2.979467 73 80 0 0.6090909 0 0 0 1 
i 3 324.7979 3.169646 67 80 0 0.7545455 0 0 0 1 
i 14 325.049 2.59911 85 80 0 0.3181818 0 0 0 1 
i 18 325.6858 4.152236 37 80 0 0.6090909 0 0 0 1 
i 14 325.6924 3.074557 70 80 0 0.3181818 0 0 0 1 
i 14 325.7581 2.757592 82 80 0 0.3181818 0 0 0 1 
i 16 326.2826 4.088843 39 80 0 0.4636364 0 0 0 1 
i 18 326.3506 4.310718 31 80 0 0.6090909 0 0 0 1 
i 2 326.5801 3.708486 51 80 0 0.6818182 0 0 0 1 
i 13 326.7112 3.011164 72 80 0 0.2454545 0 0 0 1 
i 14 327.0375 5.338393 39 80 0 0.3181818 0 0 0 1 
i 14 327.0707 3.296432 63 80 0 0.3181818 0 0 0 1 
i 11 327.3627 2.852681 79 80 0 0.1727273 0 0 0 1 
i 16 327.5241 3.858309 75 80 0 0.4636364 0 0 0 1 
i 16 327.5632 4.247325 32 80 0 0.4636364 0 0 0 1 
i 2 327.9293 3.233039 67 80 0 0.6818182 0 0 0 1 
i 14 328.0258 3.011164 72 80 0 0.3181818 0 0 0 1 
i 17 328.6706 3.676789 51 80 0 0.5363636 0 0 0 1 
i 16 328.7463 3.866968 44 80 0 0.4636364 0 0 0 1 
i 2 328.8625 2.313841 92 80 0 0.6818182 0 0 0 1 
i 13 329.0754 4.12054 39 80 0 0.2454545 0 0 0 1 
i 18 329.1189 3.48661 56 80 0 0.6090909 0 0 0 1 
i 18 329.1209 3.993754 43 80 0 0.6090909 0 0 0 1 
i 14 329.2455 2.979467 75 80 0 0.3181818 0 0 0 1 
i 4 329.3423 3.676789 51 80 0 0.8272727 0 0 0 1 
i 14 329.3748 4.02545 43 80 0 0.3181818 0 0 0 1 
i 2 329.6321 2.694199 80 80 0 0.6818182 0 0 0 1 
i 17 329.8439 5.628811 32 80 0 0.5363636 0 0 0 1 
i 10 329.8799 2.694199 80 80 0 0.1 0 0 0 1 
i 13 330.3126 3.296432 63 80 0 0.2454545 0 0 0 1 
i 3 330.4888 4.057147 39 80 0 0.7545455 0 0 0 1 
i 3 330.879 4.279022 32 80 0 0.7545455 0 0 0 1 
i 16 331.364 2.852681 79 80 0 0.4636364 0 0 0 1 
i 14 331.3848 2.535717 87 80 0 0.3181818 0 0 0 1 
i 4 331.4901 2.947771 75 80 0 0.8272727 0 0 0 1 
i 11 331.5189 3.233039 67 80 0 0.1727273 0 0 0 1 
i 15 331.5809 3.359825 63 80 0 0.3909091 0 0 0 1 
i 13 331.6386 4.215629 32 80 0 0.2454545 0 0 0 1 
i 18 332.0415 4.057147 39 80 0 0.6090909 0 0 0 1 
i 2 332.4037 2.630806 84 80 0 0.6818182 0 0 0 1 
i 17 332.5918 4.12054 39 80 0 0.5363636 0 0 0 1 
i 2 333.3018 3.04286 72 80 0 0.6818182 0 0 0 1 
i 2 333.4828 3.454914 56 80 0 0.6818182 0 0 0 1 
i 17 333.9002 2.567413 87 80 0 0.5363636 0 0 0 1 
i 18 333.9092 2.59911 87 80 0 0.6090909 0 0 0 1 
i 13 334.528 2.725895 80 80 0 0.2454545 0 0 0 1 
i 2 334.682 2.947771 75 80 0 0.6818182 0 0 0 1 
i 17 335.0148 3.676789 51 80 0 0.5363636 0 0 0 1 
i 14 335.1618 4.183933 36 80 0 0.3181818 0 0 0 1 
i 11 335.321 2.947771 75 80 0 0.1727273 0 0 0 1 
i 14 335.5885 4.247325 32 80 0 0.3181818 0 0 0 1 
i 14 336.6433 3.296432 63 80 0 0.3181818 0 0 0 1 
i 16 336.8375 4.152236 36 80 0 0.4636364 0 0 0 1 
i 11 337.1729 2.535717 89 80 0 0.1727273 0 0 0 1 
i 3 337.1947 2.852681 77 80 0 0.7545455 0 0 0 1 
i 17 337.4398 3.5817 56 80 0 0.5363636 0 0 0 1 
i 3 338.2281 3.740182 50 80 0 0.7545455 0 0 0 1 
i 15 338.4308 3.137949 68 80 0 0.3909091 0 0 0 1 
i 2 339.0591 3.359825 62 80 0 0.6818182 0 0 0 1 
i 2 339.3239 4.057147 41 80 0 0.6818182 0 0 0 1 
i 2 339.6032 4.215629 32 80 0 0.6818182 0 0 0 1 
i 3 339.8219 3.106253 68 80 0 0.7545455 0 0 0 1 
i 15 339.9889 4.057147 41 80 0 0.3909091 0 0 0 1 
i 4 340.1622 4.215629 32 80 0 0.8272727 0 0 0 1 
i 17 340.3459 4.374111 29 80 0 0.5363636 0 0 0 1 
i 16 341.0399 7.554921 32 80 0 0.4636364 0 0 0 1 
i 16 341.0764 4.02545 41 80 0 0.4636364 0 0 0 1 
i 2 341.2509 2.59911 86 80 0 0.6818182 0 0 0 1 
i 11 341.5179 3.676789 53 80 0 0.1727273 0 0 0 1 
i 14 341.6278 4.12054 38 80 0 0.3181818 0 0 0 1 
i 15 341.7209 2.757592 80 80 0 0.3909091 0 0 0 1 
i 2 341.9576 2.884378 77 80 0 0.6818182 0 0 0 1 
i 15 342.3587 3.930361 44 80 0 0.3909091 0 0 0 1 
i 15 342.8036 3.771879 48 80 0 0.3909091 0 0 0 1 
i 2 342.8304 2.947771 75 80 0 0.6818182 0 0 0 1 
i 2 342.9552 3.074557 68 80 0 0.6818182 0 0 0 1 
i 14 343.1449 2.884378 77 80 0 0.3181818 0 0 0 1 
i 17 343.1531 3.835272 44 80 0 0.5363636 0 0 0 1 
i 11 343.1545 2.662503 84 80 0 0.1727273 0 0 0 1 
i 4 343.5338 3.993754 41 80 0 0.8272727 0 0 0 1 
i 18 343.7233 2.916074 75 80 0 0.6090909 0 0 0 1 
i 18 343.8843 4.374111 29 80 0 0.6090909 0 0 0 1 
i 13 344.0926 6.150008 32 80 0 0.2454545 0 0 0 1 
i 2 344.2346 3.898664 44 80 0 0.6818182 0 0 0 1 
i 3 344.5276 3.04286 72 80 0 0.7545455 0 0 0 1 
i 13 344.8044 3.201342 68 80 0 0.2454545 0 0 0 1 
i 14 345.7655 4.437504 27 80 0 0.3181818 0 0 0 1 
i 17 346.4227 2.50402 89 80 0 0.5363636 0 0 0 1 
i 11 346.5934 4.02545 41 80 0 0.1727273 0 0 0 1 
i 18 347.1993 3.740182 51 80 0 0.6090909 0 0 0 1 
i 15 347.2701 4.405808 29 80 0 0.3909091 0 0 0 1 
i 16 347.4143 2.548435 92 80 0 0.4636364 0 0 0 1 
i 15 347.4175 2.377234 92 80 0 0.3909091 0 0 0 1 
i 13 347.4543 3.074557 70 80 0 0.2454545 0 0 0 1 
i 15 347.573 6.027516 50 80 0 0.3909091 0 0 0 1 
i 14 348.4129 3.866968 46 80 0 0.3181818 0 0 0 1 
i 15 348.4187 2.820985 80 80 0 0.3909091 0 0 0 1 
i 17 349.2513 5.851648 41 80 0 0.5363636 0 0 0 1 
i 18 349.4726 4.215629 34 80 0 0.6090909 0 0 0 1 
i 2 349.6108 3.740182 50 80 0 0.6818182 0 0 0 1 
i 3 349.7276 4.088843 38 80 0 0.7545455 0 0 0 1 
i 15 349.9907 4.088843 38 80 0 0.3909091 0 0 0 1 
i 18 350.5032 2.630806 86 80 0 0.6090909 0 0 0 1 
i 16 350.7647 3.866968 46 80 0 0.4636364 0 0 0 1 
i 17 351.104 3.613396 53 80 0 0.5363636 0 0 0 1 
i 13 352.1397 3.771879 50 80 0 0.2454545 0 0 0 1 
i 18 352.1784 3.04286 74 80 0 0.6090909 0 0 0 1 
i 3 352.6644 2.820985 79 80 0 0.7545455 0 0 0 1 
i 16 352.7688 4.02545 43 80 0 0.4636364 0 0 0 1 
i 2 353.1052 2.789288 79 80 0 0.6818182 0 0 0 1 
i 15 353.285 2.50402 91 80 0 0.3909091 0 0 0 1 
i 3 354.3769 3.04286 74 80 0 0.7545455 0 0 0 1 
i 16 354.8829 3.011164 74 80 0 0.4636364 0 0 0 1 
i 15 354.9294 3.04286 74 80 0 0.3909091 0 0 0 1 
i 15 355.168 2.884378 79 80 0 0.3909091 0 0 0 1 
i 13 355.4208 3.011164 74 80 0 0.2454545 0 0 0 1 
i 14 355.5023 3.074557 70 80 0 0.3181818 0 0 0 1 
i 2 355.5087 3.106253 70 80 0 0.6818182 0 0 0 1 
i 16 356.1904 3.645093 55 80 0 0.4636364 0 0 0 1 
i 18 356.5434 2.630806 86 80 0 0.6090909 0 0 0 1 
i 2 356.5951 3.011164 74 80 0 0.6818182 0 0 0 1 
i 2 356.6971 3.48661 58 80 0 0.6818182 0 0 0 1 
i 15 357.1327 4.183933 38 80 0 0.3909091 0 0 0 1 
i 4 357.2169 4.152236 38 80 0 0.8272727 0 0 0 1 
i 18 358.3801 2.884378 77 80 0 0.6090909 0 0 0 1 
i 14 358.6174 2.567413 86 80 0 0.3181818 0 0 0 1 
i 13 359.1752 2.947771 74 80 0 0.2454545 0 0 0 1 
i 14 360.6706 3.708486 50 80 0 0.3181818 0 0 0 1 
i 18 361.3456 2.440627 91 80 0 0.6090909 0 0 0 1 
i 17 361.9654 4.279022 34 80 0 0.5363636 0 0 0 1 
i 14 362.5054 4.088843 38 80 0 0.3181818 0 0 0 1 
i 13 362.7312 4.342415 31 80 0 0.2454545 0 0 0 1 
i 2 363.7724 2.440627 92 80 0 0.6818182 0 0 0 1 
i 2 364.3847 3.708486 50 80 0 0.6818182 0 0 0 1 
i 16 364.5056 3.866968 44 80 0 0.4636364 0 0 0 1 
i 14 365.3255 2.50402 89 80 0 0.3181818 0 0 0 1 
i 14 365.6843 3.419849 80 80 0 0.3181818 0 0 0 1 
i 14 365.8615 3.740182 50 80 0 0.3181818 0 0 0 1 
i 18 365.8746 2.947771 74 80 0 0.6090909 0 0 0 1 
i 2 366.0071 3.169646 68 80 0 0.6818182 0 0 0 1 
i 4 366.0089 2.282145 96 80 0 0.8272727 0 0 0 1 
i 2 366.6556 3.993754 41 80 0 0.6818182 0 0 0 1 
i 14 366.9345 2.884378 77 80 0 0.3181818 0 0 0 1 
i 15 367.2644 3.454914 56 80 0 0.3909091 0 0 0 1 
i 18 367.3303 3.835272 44 80 0 0.6090909 0 0 0 1 
i 14 367.8942 3.391521 60 80 0 0.3181818 0 0 0 1 
i 14 368.1334 3.518307 56 80 0 0.3181818 0 0 0 1 
i 4 369.2796 3.835272 46 80 0 0.8272727 0 0 0 1 
i 2 370.325 3.835272 46 80 0 0.6818182 0 0 0 1 
i 15 370.9522 2.757592 82 80 0 0.3909091 0 0 0 1 
i 18 371.1069 3.676789 53 80 0 0.6090909 0 0 0 1 
i 2 372.2626 2.408931 91 80 0 0.6818182 0 0 0 1 
i 16 372.3978 3.5817 55 80 0 0.4636364 0 0 0 1 
i 14 372.6806 3.993754 41 80 0 0.3181818 0 0 0 1 
i 14 372.8129 2.979467 74 80 0 0.3181818 0 0 0 1 
i 18 373.0991 2.59911 86 80 0 0.6090909 0 0 0 1 
i 15 373.7353 3.993754 43 80 0 0.3909091 0 0 0 1 
i 15 374.0538 3.898664 47 80 0 0.3909091 0 0 0 1 
i 2 375.6888 3.676789 51 80 0 0.6818182 0 0 0 1 
i 3 376.2873 3.454914 59 80 0 0.7545455 0 0 0 1 
i 14 376.83 2.979467 75 80 0 0.3181818 0 0 0 1 
i 2 376.9004 2.472324 91 80 0 0.6818182 0 0 0 1 
i 4 377.0187 3.454914 59 80 0 0.8272727 0 0 0 1 
i 14 377.0207 3.676789 51 80 0 0.3181818 0 0 0 1 
i 17 377.893 2.535717 87 80 0 0.5363636 0 0 0 1 
i 18 378.1737 4.02545 43 80 0 0.6090909 0 0 0 1 
i 4 378.45 3.771879 48 80 0 0.8272727 0 0 0 1 
i 2 378.6289 3.5817 55 80 0 0.6818182 0 0 0 1 
i 15 379.0479 2.979467 74 80 0 0.3909091 0 0 0 1 
i 13 379.4566 2.377234 95 80 0 0.2454545 0 0 0 1 
i 18 379.7011 2.567413 86 80 0 0.6090909 0 0 0 1 
i 14 379.8782 3.04286 74 80 0 0.3181818 0 0 0 1 
i 18 381.0441 3.550003 55 80 0 0.6090909 0 0 0 1 
i 15 381.1815 3.613396 53 80 0 0.3909091 0 0 0 1 
i 14 381.6129 3.074557 71 80 0 0.3181818 0 0 0 1 
i 16 381.6618 4.12054 38 80 0 0.4636364 0 0 0 1 
i 15 382.5278 3.454914 59 80 0 0.3909091 0 0 0 1 
i 15 382.6125 2.757592 83 80 0 0.3909091 0 0 0 1 
i 18 382.8456 4.279022 35 80 0 0.6090909 0 0 0 1 
i 2 383.1699 3.613396 53 80 0 0.6818182 0 0 0 1 
i 18 383.3733 3.708486 50 80 0 0.6090909 0 0 0 1 
i 2 383.5569 3.962057 43 80 0 0.6818182 0 0 0 1 
i 14 384.3279 2.757592 80 80 0 0.3181818 0 0 0 1 
i 3 384.6066 3.930361 44 80 0 0.7545455 0 0 0 1 
i 18 385.6781 3.5817 55 80 0 0.6090909 0 0 0 1 
i 15 386.5406 3.48661 56 80 0 0.3909091 0 0 0 1 
i 16 387.0964 3.613396 55 80 0 0.4636364 0 0 0 1 
i 18 387.1757 3.930361 44 80 0 0.6090909 0 0 0 1 
i 17 387.2894 3.613396 55 80 0 0.5363636 0 0 0 1 
i 16 387.5923 2.345538 92 80 0 0.4636364 0 0 0 1 
i 2 387.7993 2.979467 75 80 0 0.6818182 0 0 0 1 
i 3 389.3656 2.313841 92 80 0 0.7545455 0 0 0 1 
i 17 390.1009 5.946759 44 80 0 0.5363636 0 0 0 1 
i 3 390.1192 3.454914 56 80 0 0.7545455 0 0 0 1 
i 2 390.137 4.247325 32 80 0 0.6818182 0 0 0 1 
i 15 391.3073 2.694199 80 80 0 0.3909091 0 0 0 1 
i 18 391.3149 3.645093 55 80 0 0.6090909 0 0 0 1 
i 2 391.662 2.282145 96 80 0 0.6818182 0 0 0 1 
i 3 392.9142 2.408931 92 80 0 0.7545455 0 0 0 1 
i 15 393.5078 4.088843 39 80 0 0.3909091 0 0 0 1 
i 15 394.5286 4.088843 38 80 0 0.3909091 0 0 0 1 
i 14 395.0389 2.820985 80 80 0 0.3181818 0 0 0 1 
i 16 398.6262 3.866968 47 80 0 0.4636364 0 0 0 1 
i 3 399.1315 2.789288 80 80 0 0.7545455 0 0 0 1 
i 15 401.5865 3.645093 53 80 0 0.3909091 0 0 0 1 
i 3 401.6314 2.852681 77 80 0 0.7545455 0 0 0 1 
i 14 404.438 4.057147 41 80 0 0.3181818 0 0 0 1 
i 16 404.7622 3.771879 50 80 0 0.4636364 0 0 0 1 
i 18 405.7889 4.02545 41 80 0 0.6090909 0 0 0 1 
i 17 409.5118 4.152236 38 80 0 0.5363636 0 0 0 1 
i 4 409.5539 3.708486 50 80 0 0.8272727 0 0 0 1 
i 15 409.5665 4.152236 38 80 0 0.3909091 0 0 0 1 
i 14 409.7293 2.979467 74 80 0 0.3181818 0 0 0 1 
i 15 410.2054 3.48661 56 80 0 0.3909091 0 0 0 1 
i 3 412.9045 3.48661 56 80 0 0.7545455 0 0 0 1 
i 3 412.9765 3.613396 53 80 0 0.7545455 0 0 0 1 
i 15 414.5836 3.993754 41 80 0 0.3909091 0 0 0 1 
i 18 420 3.708486 51 80 0 0.6090909 0 0 0 1
f 0 436.811436
e
</CsScore>
        </CsoundSynthesizer>
