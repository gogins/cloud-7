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
gk_Duration_factor 0 20 2.4
gk_Angle_xw -180 180 -94.332724
gk_Angle_yw -180 180 -129.433272
gk_Angle_zw -180 180 15
gk_Angle_xy -180 180 77.659963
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
i 11 0 1.666667 67 80 0 0.1727273 0 0 0 1 
i 11 9.371484 1.666667 69 80 0 0.1727273 0 0 0 1 
i 13 13.39888 1.733333 64 80 0 0.2454545 0 0 0 1 
i 2 13.80592 1.733333 64 80 0 0.6818182 0 0 0 1 
i 15 24.23138 1.7 67 80 0 0.3909091 0 0 0 1 
i 18 25.02065 1.766667 62 80 0 0.6090909 0 0 0 1 
i 11 26.34574 1.733333 64 80 0 0.1727273 0 0 0 1 
i 11 26.93343 1.916667 52 80 0 0.1727273 0 0 0 1 
i 14 27.6961 1.633333 71 80 0 0.3181818 0 0 0 1 
i 15 27.92983 1.583333 74 80 0 0.3909091 0 0 0 1 
i 16 28.79068 1.85 59 80 0 0.4636364 0 0 0 1 
i 2 28.80006 1.916667 52 80 0 0.6818182 0 0 0 1 
i 3 29.8274 1.833333 59 80 0 0.7545455 0 0 0 1 
i 15 35.25641 1.583333 74 80 0 0.3909091 0 0 0 1 
i 3 36.1746 1.8 62 80 0 0.7545455 0 0 0 1 
i 16 36.38301 1.6 72 80 0 0.4636364 0 0 0 1 
i 2 36.86048 1.633333 69 80 0 0.6818182 0 0 0 1 
i 3 38.92291 1.85 57 80 0 0.7545455 0 0 0 1 
i 13 39.0976 1.6 72 80 0 0.2454545 0 0 0 1 
i 15 39.34296 1.766667 64 80 0 0.3909091 0 0 0 1 
i 2 40.41203 1.633333 69 80 0 0.6818182 0 0 0 1 
i 15 41.0316 1.816667 57 80 0 0.3909091 0 0 0 1 
i 18 42.41733 1.95 52 80 0 0.6090909 0 0 0 1 
i 3 43.45399 1.55 76 80 0 0.7545455 0 0 0 1 
i 13 44.16504 1.683333 67 80 0 0.2454545 0 0 0 1 
i 13 44.95661 1.883333 55 80 0 0.2454545 0 0 0 1 
i 14 45.28082 1.883333 55 80 0 0.3181818 0 0 0 1 
i 11 45.54431 1.683333 67 80 0 0.1727273 0 0 0 1 
i 2 45.87434 1.533333 76 80 0 0.6818182 0 0 0 1 
i 11 46.80748 2.016667 45 80 0 0.1727273 0 0 0 1 
i 13 47.39568 1.633333 69 80 0 0.2454545 0 0 0 1 
i 15 47.72135 1.783333 60 80 0 0.3909091 0 0 0 1 
i 14 48.10089 1.65 69 80 0 0.3181818 0 0 0 1 
i 3 48.54811 1.8 60 80 0 0.7545455 0 0 0 1 
i 14 49.02033 1.5 79 80 0 0.3181818 0 0 0 1 
i 15 50.31808 1.65 69 80 0 0.3909091 0 0 0 1 
i 14 52.17681 1.566667 76 80 0 0.3181818 0 0 0 1 
i 3 53.09788 1.716667 64 80 0 0.7545455 0 0 0 1 
i 13 53.17123 1.833333 57 80 0 0.2454545 0 0 0 1 
i 15 53.31667 1.816667 57 80 0 0.3909091 0 0 0 1 
i 15 53.31859 1.583333 72 80 0 0.3909091 0 0 0 1 
i 14 55.30107 1.633333 69 80 0 0.3181818 0 0 0 1 
i 11 55.58119 1.7 67 80 0 0.1727273 0 0 0 1 
i 14 55.91628 2.15 40 80 0 0.3181818 0 0 0 1 
i 15 55.95055 3.152784 57 80 0 0.3909091 0 0 0 1 
i 15 56.3492 1.716667 64 80 0 0.3909091 0 0 0 1 
i 17 56.39368 1.7 67 80 0 0.5363636 0 0 0 1 
i 3 57.28745 2.05 45 80 0 0.7545455 0 0 0 1 
i 16 57.47857 1.666667 67 80 0 0.4636364 0 0 0 1 
i 15 58.55868 2.083333 43 80 0 0.3909091 0 0 0 1 
i 17 59.24139 1.633333 69 80 0 0.5363636 0 0 0 1 
i 2 59.51388 1.716667 64 80 0 0.6818182 0 0 0 1 
i 11 60.28515 1.683333 67 80 0 0.1727273 0 0 0 1 
i 16 61.36988 2.183333 36 80 0 0.4636364 0 0 0 1 
i 10 61.69262 1.683333 67 80 0 0.1 0 0 0 1 
i 3 62.3693 1.516667 76 80 0 0.7545455 0 0 0 1 
i 13 63.38308 1.833333 59 80 0 0.2454545 0 0 0 1 
i 14 63.4567 2.033333 47 80 0 0.3181818 0 0 0 1 
i 14 63.52242 1.5 79 80 0 0.3181818 0 0 0 1 
i 15 66.41023 1.533333 76 80 0 0.3909091 0 0 0 1 
i 3 67.00428 1.9 55 80 0 0.7545455 0 0 0 1 
i 14 67.26285 1.666667 67 80 0 0.3181818 0 0 0 1 
i 15 67.59836 1.883333 55 80 0 0.3909091 0 0 0 1 
i 3 67.72059 2.153444 64 80 0 0.7545455 0 0 0 1 
i 3 68.76563 1.55 76 80 0 0.7545455 0 0 0 1 
i 17 70.21486 1.85 59 80 0 0.5363636 0 0 0 1 
i 17 70.27999 1.65 71 80 0 0.5363636 0 0 0 1 
i 13 70.3113 2.15 40 80 0 0.2454545 0 0 0 1 
i 14 70.54259 1.8 60 80 0 0.3181818 0 0 0 1 
i 2 70.88183 1.483333 79 80 0 0.6818182 0 0 0 1 
i 16 71.21288 2.15 40 80 0 0.4636364 0 0 0 1 
i 15 71.34133 2.274853 67 80 0 0.3909091 0 0 0 1 
i 13 71.59513 2.1 43 80 0 0.2454545 0 0 0 1 
i 4 72.2753 1.416667 83 80 0 0.8272727 0 0 0 1 
i 15 73.62189 1.716667 66 80 0 0.3909091 0 0 0 1 
i 16 73.64581 1.666667 67 80 0 0.4636364 0 0 0 1 
i 15 74.29046 2.166667 38 80 0 0.3909091 0 0 0 1 
i 13 74.68833 1.716667 66 80 0 0.2454545 0 0 0 1 
i 3 75.34267 1.366667 86 80 0 0.7545455 0 0 0 1 
i 2 76.56336 1.816667 59 80 0 0.6818182 0 0 0 1 
i 3 76.88903 2.133333 42 80 0 0.7545455 0 0 0 1 
i 2 77.04763 2.066667 43 80 0 0.6818182 0 0 0 1 
i 14 77.27876 1.883333 55 80 0 0.3181818 0 0 0 1 
i 3 77.96154 1.783333 60 80 0 0.7545455 0 0 0 1 
i 14 79.86933 1.433333 81 80 0 0.3181818 0 0 0 1 
i 14 80.48482 2.1 42 80 0 0.3181818 0 0 0 1 
i 2 80.85139 1.683333 66 80 0 0.6818182 0 0 0 1 
i 17 81.39082 1.6 72 80 0 0.5363636 0 0 0 1 
i 18 81.63195 1.65 69 80 0 0.6090909 0 0 0 1 
i 14 82.58519 1.783333 60 80 0 0.3181818 0 0 0 1 
i 18 82.86789 1.8 60 80 0 0.6090909 0 0 0 1 
i 13 83.12998 1.916667 54 80 0 0.2454545 0 0 0 1 
i 14 83.31839 1.766667 62 80 0 0.3181818 0 0 0 1 
i 17 83.77515 1.7 66 80 0 0.5363636 0 0 0 1 
i 11 83.78195 1.65 71 80 0 0.1727273 0 0 0 1 
i 2 83.93932 1.783333 62 80 0 0.6818182 0 0 0 1 
i 18 83.98014 2.116667 42 80 0 0.6090909 0 0 0 1 
i 13 84.68817 1.833333 59 80 0 0.2454545 0 0 0 1 
i 14 84.87503 1.6 74 80 0 0.3181818 0 0 0 1 
i 4 86.24724 1.666667 67 80 0 0.8272727 0 0 0 1 
i 16 86.3948 2.35 26 80 0 0.4636364 0 0 0 1 
i 15 88.09872 1.716667 66 80 0 0.3909091 0 0 0 1 
i 18 88.34021 2.964678 67 80 0 0.6090909 0 0 0 1 
i 18 88.35957 1.9 55 80 0 0.6090909 0 0 0 1 
i 18 88.41955 1.633333 71 80 0 0.6090909 0 0 0 1 
i 2 88.44575 1.616667 71 80 0 0.6818182 0 0 0 1 
i 16 88.72783 1.65 71 80 0 0.4636364 0 0 0 1 
i 2 88.74534 1.766667 64 80 0 0.6818182 0 0 0 1 
i 4 89.03521 1.5 79 80 0 0.8272727 0 0 0 1 
i 2 89.30136 1.666667 67 80 0 0.6818182 0 0 0 1 
i 2 89.61074 2.133333 40 80 0 0.6818182 0 0 0 1 
i 3 90.21575 1.633333 71 80 0 0.7545455 0 0 0 1 
i 2 90.35455 1.633333 71 80 0 0.6818182 0 0 0 1 
i 18 91.75993 1.966667 52 80 0 0.6090909 0 0 0 1 
i 11 92.11278 1.883333 55 80 0 0.1727273 0 0 0 1 
i 11 92.15789 1.916667 52 80 0 0.1727273 0 0 0 1 
i 3 92.43362 2.016667 47 80 0 0.7545455 0 0 0 1 
i 18 92.49041 1.45 83 80 0 0.6090909 0 0 0 1 
i 17 92.87121 1.65 71 80 0 0.5363636 0 0 0 1 
i 4 93.10278 1.75 64 80 0 0.8272727 0 0 0 1 
i 18 93.18879 1.816667 59 80 0 0.6090909 0 0 0 1 
i 4 93.34129 1.5 79 80 0 0.8272727 0 0 0 1 
i 15 93.61183 2.033333 47 80 0 0.3909091 0 0 0 1 
i 15 93.62641 1.783333 62 80 0 0.3909091 0 0 0 1 
i 14 93.68801 2.05 47 80 0 0.3181818 0 0 0 1 
i 13 93.7505 2.216667 35 80 0 0.2454545 0 0 0 1 
i 18 94.02075 1.4 86 80 0 0.6090909 0 0 0 1 
i 18 94.60162 1.8 62 80 0 0.6090909 0 0 0 1 
i 2 94.71854 2.033333 47 80 0 0.6818182 0 0 0 1 
i 15 95.36145 1.65 71 80 0 0.3909091 0 0 0 1 
i 13 95.99528 1.933333 52 80 0 0.2454545 0 0 0 1 
i 2 96.74069 1.366667 86 80 0 0.6818182 0 0 0 1 
i 14 97.3325 1.8 62 80 0 0.3181818 0 0 0 1 
i 14 97.97995 2.133333 40 80 0 0.3181818 0 0 0 1 
i 16 98.10524 1.366667 86 80 0 0.4636364 0 0 0 1 
i 2 98.21684 1.35 86 80 0 0.6818182 0 0 0 1 
i 3 99.34868 1.533333 77 80 0 0.7545455 0 0 0 1 
i 15 99.81108 1.983333 50 80 0 0.3909091 0 0 0 1 
i 13 100.0044 1.966667 50 80 0 0.2454545 0 0 0 1 
i 14 100.0375 1.966667 50 80 0 0.3181818 0 0 0 1 
i 15 100.1716 1.583333 74 80 0 0.3909091 0 0 0 1 
i 3 100.5463 1.633333 69 80 0 0.7545455 0 0 0 1 
i 13 100.5645 2.033333 45 80 0 0.2454545 0 0 0 1 
i 14 100.8248 2.083333 45 80 0 0.3181818 0 0 0 1 
i 11 102.0087 1.85 57 80 0 0.1727273 0 0 0 1 
i 2 103.0035 1.966667 50 80 0 0.6818182 0 0 0 1 
i 14 103.1159 1.883333 57 80 0 0.3181818 0 0 0 1 
i 14 103.6182 1.55 74 80 0 0.3181818 0 0 0 1 
i 3 104.4813 2.083333 43 80 0 0.7545455 0 0 0 1 
i 2 104.79 2.133333 40 80 0 0.6818182 0 0 0 1 
i 13 104.8749 1.566667 74 80 0 0.2454545 0 0 0 1 
i 3 104.9564 1.583333 74 80 0 0.7545455 0 0 0 1 
i 15 105.14 1.366667 86 80 0 0.3909091 0 0 0 1 
i 13 105.2269 1.366667 86 80 0 0.2454545 0 0 0 1 
i 18 106.6889 2.15 38 80 0 0.6090909 0 0 0 1 
i 2 106.919 1.95 50 80 0 0.6818182 0 0 0 1 
i 13 107.0414 2.283333 31 80 0 0.2454545 0 0 0 1 
i 14 107.2956 2.133333 40 80 0 0.3181818 0 0 0 1 
i 3 107.593 1.716667 64 80 0 0.7545455 0 0 0 1 
i 18 107.8428 2 50 80 0 0.6090909 0 0 0 1 
i 17 108.3375 2.166667 38 80 0 0.5363636 0 0 0 1 
i 3 108.6779 1.55 74 80 0 0.7545455 0 0 0 1 
i 14 109.5518 1.4 84 80 0 0.3181818 0 0 0 1 
i 16 110.0406 2.383333 24 80 0 0.4636364 0 0 0 1 
i 17 110.0671 2.3 31 80 0 0.5363636 0 0 0 1 
i 13 110.1439 2.133333 40 80 0 0.2454545 0 0 0 1 
i 11 110.3199 1.483333 79 80 0 0.1727273 0 0 0 1 
i 15 110.9826 1.266667 91 80 0 0.3909091 0 0 0 1 
i 3 111.1916 2.074799 64 80 0 0.7545455 0 0 0 1 
i 14 111.3612 2.216667 33 80 0 0.3181818 0 0 0 1 
i 13 112.0939 1.75 64 80 0 0.2454545 0 0 0 1 
i 4 112.2121 1.416667 81 80 0 0.8272727 0 0 0 1 
i 16 112.4738 1.366667 88 80 0 0.4636364 0 0 0 1 
i 3 112.6704 2 48 80 0 0.7545455 0 0 0 1 
i 17 112.8183 1.7 67 80 0 0.5363636 0 0 0 1 
i 2 113.5342 2.266667 31 80 0 0.6818182 0 0 0 1 
i 3 113.6439 1.583333 72 80 0 0.7545455 0 0 0 1 
i 15 113.8312 1.45 81 80 0 0.3909091 0 0 0 1 
i 3 113.936 1.65 69 80 0 0.7545455 0 0 0 1 
i 18 114.6341 1.566667 76 80 0 0.6090909 0 0 0 1 
i 16 114.6814 2.25 33 80 0 0.4636364 0 0 0 1 
i 14 115.2215 2.4 24 80 0 0.3181818 0 0 0 1 
i 3 115.3484 1.5 79 80 0 0.7545455 0 0 0 1 
i 3 116.1356 3.3015 64 80 0 0.7545455 0 0 0 1 
i 3 116.1981 1.7 67 80 0 0.7545455 0 0 0 1 
i 14 116.4438 1.266667 91 80 0 0.3181818 0 0 0 1 
i 16 116.5509 2.283333 31 80 0 0.4636364 0 0 0 1 
i 15 116.5806 2.216667 33 80 0 0.3909091 0 0 0 1 
i 17 116.9727 2.266667 31 80 0 0.5363636 0 0 0 1 
i 3 117.0802 1.266667 91 80 0 0.7545455 0 0 0 1 
i 18 117.1648 1.65 69 80 0 0.6090909 0 0 0 1 
i 18 117.1877 1.566667 76 80 0 0.6090909 0 0 0 1 
i 2 117.5299 1.816667 57 80 0 0.6818182 0 0 0 1 
i 3 117.557 1.416667 81 80 0 0.7545455 0 0 0 1 
i 16 117.5863 2.216667 33 80 0 0.4636364 0 0 0 1 
i 3 118.4691 2.25 33 80 0 0.7545455 0 0 0 1 
i 2 118.4812 1.616667 69 80 0 0.6818182 0 0 0 1 
i 18 118.5286 1.283333 91 80 0 0.6090909 0 0 0 1 
i 2 118.7057 1.333333 88 80 0 0.6818182 0 0 0 1 
i 2 118.7435 1.433333 81 80 0 0.6818182 0 0 0 1 
i 17 118.9588 2.066667 43 80 0 0.5363636 0 0 0 1 
i 13 118.9757 1.55 76 80 0 0.2454545 0 0 0 1 
i 3 119.072 1.416667 81 80 0 0.7545455 0 0 0 1 
i 11 119.2125 2.283333 31 80 0 0.1727273 0 0 0 1 
i 18 119.6859 1.466667 79 80 0 0.6090909 0 0 0 1 
i 18 119.9659 2.233333 33 80 0 0.6090909 0 0 0 1 
i 15 119.9928 1.633333 69 80 0 0.3909091 0 0 0 1 
i 4 120.1734 1.7 67 80 0 0.8272727 0 0 0 1 
i 2 120.3962 2.216667 33 80 0 0.6818182 0 0 0 1 
i 15 120.4303 1.4 84 80 0 0.3909091 0 0 0 1 
i 5 120.7548 1.4 84 80 0 0.9 0 0 0 1 
i 3 120.8833 1.616667 69 80 0 0.7545455 0 0 0 1 
i 2 120.9362 2 48 80 0 0.6818182 0 0 0 1 
i 2 120.9808 2.2 36 80 0 0.6818182 0 0 0 1 
i 13 121.3058 1.7 67 80 0 0.2454545 0 0 0 1 
i 2 121.6919 1.583333 72 80 0 0.6818182 0 0 0 1 
i 13 122.348 1.566667 76 80 0 0.2454545 0 0 0 1 
i 3 122.4233 1.533333 76 80 0 0.7545455 0 0 0 1 
i 13 122.4794 1.6 72 80 0 0.2454545 0 0 0 1 
i 3 122.7685 1.633333 69 80 0 0.7545455 0 0 0 1 
i 13 123.1573 1.85 57 80 0 0.2454545 0 0 0 1 
i 14 123.8087 1.95 52 80 0 0.3181818 0 0 0 1 
i 15 124.3247 2.133333 40 80 0 0.3909091 0 0 0 1 
i 4 124.6004 1.616667 71 80 0 0.8272727 0 0 0 1 
i 17 125.4182 2.05 45 80 0 0.5363636 0 0 0 1 
i 11 125.6157 1.883333 57 80 0 0.1727273 0 0 0 1 
i 11 125.6547 1.783333 62 80 0 0.1727273 0 0 0 1 
i 3 125.6588 2.066667 45 80 0 0.7545455 0 0 0 1 
i 16 125.7851 1.8 62 80 0 0.4636364 0 0 0 1 
i 15 126.0247 2.2 38 80 0 0.3909091 0 0 0 1 
i 14 126.7312 1.366667 86 80 0 0.3181818 0 0 0 1 
i 4 126.8306 1.4 86 80 0 0.8272727 0 0 0 1 
i 18 127.1664 1.533333 77 80 0 0.6090909 0 0 0 1 
i 15 127.3132 1.383333 86 80 0 0.3909091 0 0 0 1 
i 14 127.3445 1.45 81 80 0 0.3181818 0 0 0 1 
i 13 127.7569 2 50 80 0 0.2454545 0 0 0 1 
i 15 127.7704 1.533333 77 80 0 0.3909091 0 0 0 1 
i 16 128.099 2.183333 38 80 0 0.4636364 0 0 0 1 
i 4 128.232 1.516667 77 80 0 0.8272727 0 0 0 1 
i 14 128.2787 1.85 57 80 0 0.3181818 0 0 0 1 
i 11 128.4532 1.7 65 80 0 0.1727273 0 0 0 1 
i 4 128.8375 1.616667 71 80 0 0.8272727 0 0 0 1 
i 18 128.842 3.810686 45 80 0 0.6090909 0 0 0 1 
i 18 128.9207 1.533333 77 80 0 0.6090909 0 0 0 1 
i 14 129.2174 1.966667 50 80 0 0.3181818 0 0 0 1 
i 13 129.813 1.7 65 80 0 0.2454545 0 0 0 1 
i 4 129.9439 1.483333 81 80 0 0.8272727 0 0 0 1 
i 2 130.0634 2.25 33 80 0 0.6818182 0 0 0 1 
i 2 130.1463 2.05 45 80 0 0.6818182 0 0 0 1 
i 14 130.5086 1.633333 69 80 0 0.3181818 0 0 0 1 
i 3 130.5188 1.95 52 80 0 0.7545455 0 0 0 1 
i 13 130.8838 1.833333 57 80 0 0.2454545 0 0 0 1 
i 2 131.4645 1.683333 69 80 0 0.6818182 0 0 0 1 
i 2 131.4988 1.8 60 80 0 0.6818182 0 0 0 1 
i 13 131.639 1.433333 81 80 0 0.2454545 0 0 0 1 
i 18 131.722 2.183333 36 80 0 0.6090909 0 0 0 1 
i 3 131.9987 2.133333 40 80 0 0.7545455 0 0 0 1 
i 14 132.0139 1.983333 48 80 0 0.3181818 0 0 0 1 
i 13 132.0256 2.333333 28 80 0 0.2454545 0 0 0 1 
i 13 132.0329 2.266667 33 80 0 0.2454545 0 0 0 1 
i 14 132.3605 1.783333 60 80 0 0.3181818 0 0 0 1 
i 18 132.7145 1.633333 69 80 0 0.6090909 0 0 0 1 
i 16 133.154 1.433333 81 80 0 0.4636364 0 0 0 1 
i 14 133.2288 1.833333 57 80 0 0.3181818 0 0 0 1 
i 4 133.4264 2.233333 33 80 0 0.8272727 0 0 0 1 
i 15 133.695 1.6 72 80 0 0.3909091 0 0 0 1 
i 15 134.2635 2.229181 45 80 0 0.3909091 0 0 0 1 
i 3 134.6237 1.666667 69 80 0 0.7545455 0 0 0 1 
i 14 134.7483 1.45 81 80 0 0.3181818 0 0 0 1 
i 2 134.9892 2.083333 43 80 0 0.6818182 0 0 0 1 
i 14 135.2823 3.886703 38 80 0 0.3181818 0 0 0 1 
i 4 135.3265 1.45 83 80 0 0.8272727 0 0 0 1 
i 16 135.4267 1.333333 89 80 0 0.4636364 0 0 0 1 
i 16 135.5486 1.75 62 80 0 0.4636364 0 0 0 1 
i 14 135.6363 1.633333 71 80 0 0.3181818 0 0 0 1 
i 15 136.0433 2.15 38 80 0 0.3909091 0 0 0 1 
i 18 136.3725 2.233333 35 80 0 0.6090909 0 0 0 1 
i 15 136.3962 2.316667 29 80 0 0.3909091 0 0 0 1 
i 15 137.0164 2.033333 47 80 0 0.3909091 0 0 0 1 
i 2 137.195 1.716667 65 80 0 0.6818182 0 0 0 1 
i 4 137.3796 1.866667 55 80 0 0.8272727 0 0 0 1 
i 16 138.8949 1.416667 83 80 0 0.4636364 0 0 0 1 
i 15 139.0505 2.233333 35 80 0 0.3909091 0 0 0 1 
i 16 139.5437 1.266667 91 80 0 0.4636364 0 0 0 1 
i 5 140.0458 1.633333 69 80 0 0.9 0 0 0 1 
i 2 140.1745 1.316667 90 80 0 0.6818182 0 0 0 1 
i 18 140.5467 1.533333 78 80 0 0.6090909 0 0 0 1 
i 3 140.8798 2.183333 37 80 0 0.7545455 0 0 0 1 
i 3 141.1055 2.166667 38 80 0 0.7545455 0 0 0 1 
i 13 141.4145 1.45 81 80 0 0.2454545 0 0 0 1 
i 15 141.4678 1.75 62 80 0 0.3909091 0 0 0 1 
i 2 141.7196 1.966667 50 80 0 0.6818182 0 0 0 1 
i 2 142.0687 3.125049 37 80 0 0.6818182 0 0 0 1 
i 15 142.4573 2 49 80 0 0.3909091 0 0 0 1 
i 2 142.6378 2.15 38 80 0 0.6818182 0 0 0 1 
i 5 142.9333 1.75 62 80 0 0.9 0 0 0 1 
i 15 143.3268 1.35 86 80 0 0.3909091 0 0 0 1 
i 14 143.3409 1.75 62 80 0 0.3181818 0 0 0 1 
i 2 143.3928 2.72733 57 80 0 0.6818182 0 0 0 1 
i 4 143.7309 1.666667 69 80 0 0.8272727 0 0 0 1 
i 15 144.6893 1.65 69 80 0 0.3909091 0 0 0 1 
i 2 144.8157 2.166667 38 80 0 0.6818182 0 0 0 1 
i 18 145.5907 2.05 44 80 0 0.6090909 0 0 0 1 
i 17 146.024 1.833333 59 80 0 0.5363636 0 0 0 1 
i 16 146.0906 1.833333 59 80 0 0.4636364 0 0 0 1 
i 14 146.4924 1.703786 71 80 0 0.3181818 0 0 0 1 
i 13 146.7838 1.6 74 80 0 0.2454545 0 0 0 1 
i 2 146.9685 2.016667 47 80 0 0.6818182 0 0 0 1 
i 3 147.228 2.316667 29 80 0 0.7545455 0 0 0 1 
i 15 147.2748 1.683333 68 80 0 0.3909091 0 0 0 1 
i 11 147.4448 1.866667 56 80 0 0.1727273 0 0 0 1 
i 2 147.5509 1.633333 71 80 0 0.6818182 0 0 0 1 
i 17 147.8348 1.6 74 80 0 0.5363636 0 0 0 1 
i 14 147.9365 1.583333 74 80 0 0.3181818 0 0 0 1 
i 2 148.1239 1.9 53 80 0 0.6818182 0 0 0 1 
i 2 149.4565 2.15 38 80 0 0.6818182 0 0 0 1 
i 13 149.4884 1.733333 65 80 0 0.2454545 0 0 0 1 
i 13 149.9486 1.316667 89 80 0 0.2454545 0 0 0 1 
i 16 150.0391 2.316667 29 80 0 0.4636364 0 0 0 1 
i 18 150.2115 1.383333 86 80 0 0.6090909 0 0 0 1 
i 13 150.5809 2.1 42 80 0 0.2454545 0 0 0 1 
i 3 150.8566 2.133333 41 80 0 0.7545455 0 0 0 1 
i 2 150.9117 2.066667 45 80 0 0.6818182 0 0 0 1 
i 3 151.1553 1.916667 53 80 0 0.7545455 0 0 0 1 
i 2 151.2749 1.916667 53 80 0 0.6818182 0 0 0 1 
i 15 151.4809 1.9 54 80 0 0.3909091 0 0 0 1 
i 4 151.5669 2.25 33 80 0 0.8272727 0 0 0 1 
i 14 151.7541 1.516667 77 80 0 0.3181818 0 0 0 1 
i 13 152.6997 1.583333 73 80 0 0.2454545 0 0 0 1 
i 17 153.2243 1.383333 85 80 0 0.5363636 0 0 0 1 
i 13 153.7156 1.683333 66 80 0 0.2454545 0 0 0 1 
i 16 153.9013 2.25 33 80 0 0.4636364 0 0 0 1 
i 13 154.1755 1.266667 93 80 0 0.2454545 0 0 0 1 
i 11 154.3907 1.683333 66 80 0 0.1727273 0 0 0 1 
i 18 154.442 1.5 78 80 0 0.6090909 0 0 0 1 
i 17 154.8705 2.283333 30 80 0 0.5363636 0 0 0 1 
i 18 155.2397 2.05 45 80 0 0.6090909 0 0 0 1 
i 18 155.2989 1.333333 89 80 0 0.6090909 0 0 0 1 
i 15 155.55 2.116667 41 80 0 0.3909091 0 0 0 1 
i 16 155.6299 1.3 89 80 0 0.4636364 0 0 0 1 
i 14 155.7426 1.733333 65 80 0 0.3181818 0 0 0 1 
i 18 155.8972 1.683333 68 80 0 0.6090909 0 0 0 1 
i 4 156.1807 1.366667 85 80 0 0.8272727 0 0 0 1 
i 3 156.5631 2.05 44 80 0 0.7545455 0 0 0 1 
i 14 156.661 2.133333 41 80 0 0.3181818 0 0 0 1 
i 15 157.1102 2.2 37 80 0 0.3909091 0 0 0 1 
i 16 157.1511 1.8 61 80 0 0.4636364 0 0 0 1 
i 13 157.1572 1.5 77 80 0 0.2454545 0 0 0 1 
i 16 157.2085 1.833333 59 80 0 0.4636364 0 0 0 1 
i 16 157.2124 2.2 37 80 0 0.4636364 0 0 0 1 
i 16 157.2391 1.6 73 80 0 0.4636364 0 0 0 1 
i 13 157.2449 1.666667 68 80 0 0.2454545 0 0 0 1 
i 14 157.3454 3.648517 56 80 0 0.3181818 0 0 0 1 
i 2 157.7244 1.95 53 80 0 0.6818182 0 0 0 1 
i 4 158.5865 2.2 37 80 0 0.8272727 0 0 0 1 
i 15 158.9485 2.033333 47 80 0 0.3909091 0 0 0 1 
i 4 159.3679 2.033333 47 80 0 0.8272727 0 0 0 1 
i 2 159.3752 2.233333 35 80 0 0.6818182 0 0 0 1 
i 14 159.6691 1.95 53 80 0 0.3181818 0 0 0 1 
i 2 159.684 2.066667 44 80 0 0.6818182 0 0 0 1 
i 16 159.8245 2.216667 35 80 0 0.4636364 0 0 0 1 
i 16 160.0239 1.916667 53 80 0 0.4636364 0 0 0 1 
i 2 160.0964 1.333333 89 80 0 0.6818182 0 0 0 1 
i 15 160.1974 1.766667 61 80 0 0.3909091 0 0 0 1 
i 14 160.3312 2.2 37 80 0 0.3181818 0 0 0 1 
i 18 160.3822 1.45 80 80 0 0.6090909 0 0 0 1 
i 17 160.5649 2.3 29 80 0 0.5363636 0 0 0 1 
i 15 160.8014 2 50 80 0 0.3909091 0 0 0 1 
i 4 160.8842 1.55 74 80 0 0.8272727 0 0 0 1 
i 17 161.1491 1.833333 59 80 0 0.5363636 0 0 0 1 
i 18 161.1749 2.596308 38 80 0 0.6090909 0 0 0 1 
i 15 161.2467 2.283333 30 80 0 0.3909091 0 0 0 1 
i 14 161.7332 1.3 90 80 0 0.3181818 0 0 0 1 
i 2 161.7987 2.35 26 80 0 0.6818182 0 0 0 1 
i 5 162.2719 1.516667 78 80 0 0.9 0 0 0 1 
i 3 162.3875 2.180568 74 80 0 0.7545455 0 0 0 1 
i 13 162.9694 1.65 68 80 0 0.2454545 0 0 0 1 
i 13 163.0228 1.533333 78 80 0 0.2454545 0 0 0 1 
i 4 163.067 1.55 74 80 0 0.8272727 0 0 0 1 
i 11 163.1273 2.383333 26 80 0 0.1727273 0 0 0 1 
i 14 163.8585 1.633333 71 80 0 0.3181818 0 0 0 1 
i 3 164.0572 1.983333 50 80 0 0.7545455 0 0 0 1 
i 2 164.5136 2.15 38 80 0 0.6818182 0 0 0 1 
i 3 164.9129 1.316667 90 80 0 0.7545455 0 0 0 1 
i 4 165.0955 2.216667 35 80 0 0.8272727 0 0 0 1 
i 2 165.4684 1.766667 62 80 0 0.6818182 0 0 0 1 
i 15 165.901 1.616667 71 80 0 0.3909091 0 0 0 1 
i 3 166.3231 1.583333 74 80 0 0.7545455 0 0 0 1 
i 16 166.5317 1.816667 59 80 0 0.4636364 0 0 0 1 
i 15 166.5659 2 50 80 0 0.3909091 0 0 0 1 
i 16 166.7818 1.616667 71 80 0 0.4636364 0 0 0 1 
i 15 166.7842 2.05 44 80 0 0.3909091 0 0 0 1 
i 2 166.8134 1.566667 74 80 0 0.6818182 0 0 0 1 
i 13 167.0607 1.55 74 80 0 0.2454545 0 0 0 1 
i 14 167.1727 1.833333 59 80 0 0.3181818 0 0 0 1 
i 10 167.3477 1.65 68 80 0 0.1 0 0 0 1 
i 2 167.5399 2.133333 42 80 0 0.6818182 0 0 0 1 
i 14 167.8178 1.783333 62 80 0 0.3181818 0 0 0 1 
i 18 167.8505 1.45 80 80 0 0.6090909 0 0 0 1 
i 5 167.8907 1.433333 83 80 0 0.9 0 0 0 1 
i 13 168.1876 1.7 66 80 0 0.2454545 0 0 0 1 
i 4 168.2887 2 50 80 0 0.8272727 0 0 0 1 
i 16 168.4434 1.6 74 80 0 0.4636364 0 0 0 1 
i 15 169.3883 1.616667 71 80 0 0.3909091 0 0 0 1 
i 10 169.7297 1.733333 66 80 0 0.1 0 0 0 1 
i 14 170.0362 2 50 80 0 0.3181818 0 0 0 1 
i 2 170.3868 2.316667 30 80 0 0.6818182 0 0 0 1 
i 18 170.3996 1.733333 66 80 0 0.6090909 0 0 0 1 
i 15 170.5207 2.283333 30 80 0 0.3909091 0 0 0 1 
i 14 170.5419 2.066667 44 80 0 0.3181818 0 0 0 1 
i 11 170.672 2.074384 62 80 0 0.1727273 0 0 0 1 
i 4 170.6765 2.05 44 80 0 0.8272727 0 0 0 1 
i 2 170.7749 1.783333 62 80 0 0.6818182 0 0 0 1 
i 14 170.9913 2.2 38 80 0 0.3181818 0 0 0 1 
i 2 171.1415 1.7 65 80 0 0.6818182 0 0 0 1 
i 14 171.2035 2.1 41 80 0 0.3181818 0 0 0 1 
i 11 171.438 1.566667 73 80 0 0.1727273 0 0 0 1 
i 16 171.4575 2.083333 44 80 0 0.4636364 0 0 0 1 
i 17 171.6626 1.266667 92 80 0 0.5363636 0 0 0 1 
i 2 171.7156 1.333333 89 80 0 0.6818182 0 0 0 1 
i 17 171.7605 1.833333 57 80 0 0.5363636 0 0 0 1 
i 2 171.9568 1.933333 53 80 0 0.6818182 0 0 0 1 
i 2 172.2546 1.55 77 80 0 0.6818182 0 0 0 1 
i 2 172.4586 1.666667 68 80 0 0.6818182 0 0 0 1 
i 18 172.5833 1.333333 89 80 0 0.6090909 0 0 0 1 
i 15 172.6489 1.283333 92 80 0 0.3909091 0 0 0 1 
i 14 172.7202 1.833333 57 80 0 0.3181818 0 0 0 1 
i 2 173.0866 1.616667 69 80 0 0.6818182 0 0 0 1 
i 17 173.5808 1.283333 92 80 0 0.5363636 0 0 0 1 
i 14 173.6059 1.65 69 80 0 0.3181818 0 0 0 1 
i 3 174.0364 2.366667 25 80 0 0.7545455 0 0 0 1 
i 3 174.2334 1.566667 73 80 0 0.7545455 0 0 0 1 
i 17 174.2533 2.233333 33 80 0 0.5363636 0 0 0 1 
i 18 174.3815 2.266667 32 80 0 0.6090909 0 0 0 1 
i 4 174.5962 2.016667 45 80 0 0.8272727 0 0 0 1 
i 14 174.6777 2.15 41 80 0 0.3181818 0 0 0 1 
i 15 175.0335 1.266667 92 80 0 0.3909091 0 0 0 1 
i 14 175.195 1.3 89 80 0 0.3181818 0 0 0 1 
i 17 175.2248 2.05 45 80 0 0.5363636 0 0 0 1 
i 13 175.3005 1.65 69 80 0 0.2454545 0 0 0 1 
i 13 175.4586 1.35 89 80 0 0.2454545 0 0 0 1 
i 13 175.7468 1.766667 61 80 0 0.2454545 0 0 0 1 
i 4 175.8787 1.883333 56 80 0 0.8272727 0 0 0 1 
i 13 176.0604 2.2 37 80 0 0.2454545 0 0 0 1 
i 3 176.9003 2.083333 44 80 0 0.7545455 0 0 0 1 
i 5 176.9258 2.033333 47 80 0 0.9 0 0 0 1 
i 2 177.5092 2.1 41 80 0 0.6818182 0 0 0 1 
i 15 178.1603 1.566667 74 80 0 0.3909091 0 0 0 1 
i 13 178.2654 1.792383 74 80 0 0.2454545 0 0 0 1 
i 15 179.1669 1.983333 50 80 0 0.3909091 0 0 0 1 
i 17 179.1888 1.733333 65 80 0 0.5363636 0 0 0 1 
i 13 179.6376 2.016667 47 80 0 0.2454545 0 0 0 1 
i 16 179.7448 1.833333 59 80 0 0.4636364 0 0 0 1 
i 14 179.7503 2.116667 41 80 0 0.3181818 0 0 0 1 
i 13 180.0898 2.233333 35 80 0 0.2454545 0 0 0 1 
i 2 180.0969 2.758173 50 80 0 0.6818182 0 0 0 1 
i 13 180.4042 1.583333 74 80 0 0.2454545 0 0 0 1 
i 2 180.4555 1.45 80 80 0 0.6818182 0 0 0 1 
i 15 181.0589 2.166667 38 80 0 0.3909091 0 0 0 1 
i 15 181.1105 1.85 56 80 0 0.3909091 0 0 0 1 
i 13 181.5109 1.916667 53 80 0 0.2454545 0 0 0 1 
i 18 182.6542 1.983333 50 80 0 0.6090909 0 0 0 1 
i 18 183.0785 1.333333 89 80 0 0.6090909 0 0 0 1 
i 14 183.1712 1.7 65 80 0 0.3181818 0 0 0 1 
i 3 183.4135 2.216667 35 80 0 0.7545455 0 0 0 1 
i 3 183.5619 1.983333 50 80 0 0.7545455 0 0 0 1 
i 16 183.941 1.566667 74 80 0 0.4636364 0 0 0 1 
i 16 184.3232 1.833333 59 80 0 0.4636364 0 0 0 1 
i 14 184.3509 1.883333 56 80 0 0.3181818 0 0 0 1 
i 17 184.5128 1.616667 71 80 0 0.5363636 0 0 0 1 
i 17 184.8324 2.033333 47 80 0 0.5363636 0 0 0 1 
i 5 185.0114 2.033333 47 80 0 0.9 0 0 0 1 
i 16 185.2427 1.783333 62 80 0 0.4636364 0 0 0 1 
i 16 185.3477 1.65 68 80 0 0.4636364 0 0 0 1 
i 13 185.4593 1.533333 77 80 0 0.2454545 0 0 0 1 
i 14 185.4677 1.816667 59 80 0 0.3181818 0 0 0 1 
i 17 186.2566 1.5 77 80 0 0.5363636 0 0 0 1 
i 5 186.3659 1.7 65 80 0 0.9 0 0 0 1 
i 18 186.5209 2.083333 44 80 0 0.6090909 0 0 0 1 
i 15 186.964 1.566667 74 80 0 0.3909091 0 0 0 1 
i 15 186.9801 1.733333 66 80 0 0.3909091 0 0 0 1 
i 2 187.2055 1.45 81 80 0 0.6818182 0 0 0 1 
i 14 187.315 1.766667 62 80 0 0.3181818 0 0 0 1 
i 14 187.8875 1.816667 59 80 0 0.3181818 0 0 0 1 
i 3 188.1248 2.016667 47 80 0 0.7545455 0 0 0 1 
i 3 188.1447 2.033333 45 80 0 0.7545455 0 0 0 1 
i 13 188.1747 1.383333 86 80 0 0.2454545 0 0 0 1 
i 13 189.3404 2.15 38 80 0 0.2454545 0 0 0 1 
i 16 190.3476 1.866667 57 80 0 0.4636364 0 0 0 1 
i 4 190.3815 2.016667 47 80 0 0.8272727 0 0 0 1 
i 4 190.4837 1.833333 57 80 0 0.8272727 0 0 0 1 
i 18 190.5773 1.483333 78 80 0 0.6090909 0 0 0 1 
i 15 191.0345 1.483333 78 80 0 0.3909091 0 0 0 1 
i 5 191.1676 1.966667 50 80 0 0.9 0 0 0 1 
i 17 191.1909 1.5 78 80 0 0.5363636 0 0 0 1 
i 15 191.662 1.35 86 80 0 0.3909091 0 0 0 1 
i 14 192.1566 2.1 43 80 0 0.3181818 0 0 0 1 
i 16 193.0017 1.4 86 80 0 0.4636364 0 0 0 1 
i 16 193.2075 1.6 74 80 0 0.4636364 0 0 0 1 
i 3 193.2512 2.2 38 80 0 0.7545455 0 0 0 1 
i 14 193.4128 1.216667 95 80 0 0.3181818 0 0 0 1 
i 14 193.5902 2.133333 40 80 0 0.3181818 0 0 0 1 
i 4 193.6331 1.783333 62 80 0 0.8272727 0 0 0 1 
i 2 193.6799 1.766667 62 80 0 0.6818182 0 0 0 1 
i 2 193.6967 1.733333 64 80 0 0.6818182 0 0 0 1 
i 11 194.0195 1.983333 50 80 0 0.1727273 0 0 0 1 
i 14 194.064 2.333333 28 80 0 0.3181818 0 0 0 1 
i 11 194.2204 1.916667 52 80 0 0.1727273 0 0 0 1 
i 18 194.2301 2.383333 26 80 0 0.6090909 0 0 0 1 
i 15 194.2512 1.616667 71 80 0 0.3909091 0 0 0 1 
i 16 194.6102 1.733333 64 80 0 0.4636364 0 0 0 1 
i 14 195.2621 1.65 71 80 0 0.3181818 0 0 0 1 
i 2 195.5561 1.633333 71 80 0 0.6818182 0 0 0 1 
i 16 195.6212 2.05 47 80 0 0.4636364 0 0 0 1 
i 15 195.9576 1.333333 88 80 0 0.3909091 0 0 0 1 
i 3 196.1309 1.8 62 80 0 0.7545455 0 0 0 1 
i 16 196.2647 1.783333 62 80 0 0.4636364 0 0 0 1 
i 13 196.5311 1.978806 55 80 0 0.2454545 0 0 0 1 
i 15 196.993 1.483333 79 80 0 0.3909091 0 0 0 1 
i 11 197.3739 1.55 76 80 0 0.1727273 0 0 0 1 
i 2 197.8254 1.333333 88 80 0 0.6818182 0 0 0 1 
i 2 198.5613 1.216667 93 80 0 0.6818182 0 0 0 1 
i 13 199.1695 1.5 79 80 0 0.2454545 0 0 0 1 
i 14 199.1859 2.083333 43 80 0 0.3181818 0 0 0 1 
i 13 199.4205 1.966667 52 80 0 0.2454545 0 0 0 1 
i 3 199.4775 1.75 64 80 0 0.7545455 0 0 0 1 
i 2 199.7567 1.35 88 80 0 0.6818182 0 0 0 1 
i 15 200.4992 1.533333 76 80 0 0.3909091 0 0 0 1 
i 18 201.2785 2.116667 40 80 0 0.6090909 0 0 0 1 
i 17 201.3413 1.9 55 80 0 0.5363636 0 0 0 1 
i 4 201.3786 1.7 67 80 0 0.8272727 0 0 0 1 
i 4 201.6655 2.083333 43 80 0 0.8272727 0 0 0 1 
i 2 201.8851 1.233333 93 80 0 0.6818182 0 0 0 1 
i 16 202.0376 2.016667 45 80 0 0.4636364 0 0 0 1 
i 14 202.2859 1.65 69 80 0 0.3181818 0 0 0 1 
i 16 203.2384 1.716667 66 80 0 0.4636364 0 0 0 1 
i 15 203.3097 1.7 66 80 0 0.3909091 0 0 0 1 
i 16 203.4944 1.416667 83 80 0 0.4636364 0 0 0 1 
i 15 204.3854 2.183333 38 80 0 0.3909091 0 0 0 1 
i 18 204.4751 2.066667 45 80 0 0.6090909 0 0 0 1 
i 11 204.571 1.766667 62 80 0 0.1727273 0 0 0 1 
i 2 204.7646 1.583333 74 80 0 0.6818182 0 0 0 1 
i 3 205.3961 2.2 38 80 0 0.7545455 0 0 0 1 
i 13 205.7829 1.483333 78 80 0 0.2454545 0 0 0 1 
i 11 205.8837 1.916667 54 80 0 0.1727273 0 0 0 1 
i 13 207.2847 1.333333 90 80 0 0.2454545 0 0 0 1 
i 2 207.4769 1.65 71 80 0 0.6818182 0 0 0 1 
i 14 207.7108 1.966667 52 80 0 0.3181818 0 0 0 1 
i 14 208.3167 2.1 43 80 0 0.3181818 0 0 0 1 
i 2 209.6451 2.066667 43 80 0 0.6818182 0 0 0 1 
i 3 210.1336 2.3 31 80 0 0.7545455 0 0 0 1 
i 2 210.2868 2.333333 28 80 0 0.6818182 0 0 0 1 
i 14 210.4453 2.000287 83 80 0 0.3181818 0 0 0 1 
i 16 211.0875 1.766667 64 80 0 0.4636364 0 0 0 1 
i 2 211.1488 1.483333 79 80 0 0.6818182 0 0 0 1 
i 14 211.2045 1.833333 59 80 0 0.3181818 0 0 0 1 
i 11 211.268 2.033333 47 80 0 0.1727273 0 0 0 1 
i 10 211.8177 1.866667 55 80 0 0.1 0 0 0 1 
i 18 211.8856 2.033333 47 80 0 0.6090909 0 0 0 1 
i 11 212.0746 1.45 83 80 0 0.1727273 0 0 0 1 
i 17 212.1876 1.816667 59 80 0 0.5363636 0 0 0 1 
i 2 212.3957 1.35 88 80 0 0.6818182 0 0 0 1 
i 17 212.4279 1.766667 64 80 0 0.5363636 0 0 0 1 
i 13 212.717 2.066667 43 80 0 0.2454545 0 0 0 1 
i 4 212.8838 1.216667 95 80 0 0.8272727 0 0 0 1 
i 14 213.8023 1.95 50 80 0 0.3181818 0 0 0 1 
i 11 214.0283 1.6 74 80 0 0.1727273 0 0 0 1 
i 4 214.2081 2.133333 42 80 0 0.8272727 0 0 0 1 
i 18 214.2436 1.533333 78 80 0 0.6090909 0 0 0 1 
i 14 214.2799 1.883333 55 80 0 0.3181818 0 0 0 1 
i 11 214.2968 2.333333 30 80 0 0.1727273 0 0 0 1 
i 13 214.4666 2.266667 31 80 0 0.2454545 0 0 0 1 
i 11 214.5207 2.1 42 80 0 0.1727273 0 0 0 1 
i 13 214.5806 1.8 62 80 0 0.2454545 0 0 0 1 
i 17 214.6906 1.916667 54 80 0 0.5363636 0 0 0 1 
i 15 214.8067 1.5 78 80 0 0.3909091 0 0 0 1 
i 11 215.0682 1.933333 54 80 0 0.1727273 0 0 0 1 
i 17 215.3751 1.666667 67 80 0 0.5363636 0 0 0 1 
i 14 215.4043 1.266667 91 80 0 0.3181818 0 0 0 1 
i 11 216.2022 1.816667 59 80 0 0.1727273 0 0 0 1 
i 16 216.5811 1.983333 50 80 0 0.4636364 0 0 0 1 
i 13 217.4886 1.8 62 80 0 0.2454545 0 0 0 1 
i 18 217.7857 1.85 59 80 0 0.6090909 0 0 0 1 
i 13 217.9487 1.65 71 80 0 0.2454545 0 0 0 1 
i 18 218.2329 1.633333 71 80 0 0.6090909 0 0 0 1 
i 17 218.3283 1.9 54 80 0 0.5363636 0 0 0 1 
i 3 218.3854 1.833333 59 80 0 0.7545455 0 0 0 1 
i 16 218.4034 1.633333 71 80 0 0.4636364 0 0 0 1 
i 13 218.5586 2.116667 42 80 0 0.2454545 0 0 0 1 
i 2 218.7626 1.783333 62 80 0 0.6818182 0 0 0 1 
i 13 219.0001 1.816667 59 80 0 0.2454545 0 0 0 1 
i 14 220.2548 1.9 54 80 0 0.3181818 0 0 0 1 
i 4 220.6232 1.85 59 80 0 0.8272727 0 0 0 1 
i 11 220.7124 1.683333 67 80 0 0.1727273 0 0 0 1 
i 11 220.85 2.083333 43 80 0 0.1727273 0 0 0 1 
i 4 220.9707 1.366667 86 80 0 0.8272727 0 0 0 1 
i 5 221.0561 1.883333 55 80 0 0.9 0 0 0 1 
i 15 221.2748 1.35 86 80 0 0.3909091 0 0 0 1 
i 3 221.3882 1.7 66 80 0 0.7545455 0 0 0 1 
i 4 221.4983 1.716667 66 80 0 0.8272727 0 0 0 1 
i 13 222.2991 1.216667 95 80 0 0.2454545 0 0 0 1 
i 18 222.338 2.166667 38 80 0 0.6090909 0 0 0 1 
i 17 222.4414 2.116667 42 80 0 0.5363636 0 0 0 1 
i 2 222.9881 1.4 84 80 0 0.6818182 0 0 0 1 
i 2 223.0232 1.333333 88 80 0 0.6818182 0 0 0 1 
i 17 223.1409 1.933333 52 80 0 0.5363636 0 0 0 1 
i 2 223.1956 2.25 35 80 0 0.6818182 0 0 0 1 
i 2 223.5482 1.65 71 80 0 0.6818182 0 0 0 1 
i 3 223.7218 2.316667 28 80 0 0.7545455 0 0 0 1 
i 13 223.8229 2.016667 47 80 0 0.2454545 0 0 0 1 
i 11 223.8924 1.583333 72 80 0 0.1727273 0 0 0 1 
i 14 224.0707 1.666667 67 80 0 0.3181818 0 0 0 1 
i 17 224.421 1.9 55 80 0 0.5363636 0 0 0 1 
i 14 224.7129 1.6 72 80 0 0.3181818 0 0 0 1 
i 2 224.7664 1.833333 59 80 0 0.6818182 0 0 0 1 
i 14 225.0533 1.966667 52 80 0 0.3181818 0 0 0 1 
i 5 226.5452 1.983333 48 80 0 0.9 0 0 0 1 
i 2 226.5465 1.233333 95 80 0 0.6818182 0 0 0 1 
i 16 226.6138 2.016667 47 80 0 0.4636364 0 0 0 1 
i 17 226.7976 1.533333 76 80 0 0.5363636 0 0 0 1 
i 2 227.3234 1.8 60 80 0 0.6818182 0 0 0 1 
i 18 227.989 2.1 43 80 0 0.6090909 0 0 0 1 
i 14 227.989 1.766667 64 80 0 0.3181818 0 0 0 1 
i 13 228.4242 1.333333 88 80 0 0.2454545 0 0 0 1 
i 2 228.6637 1.316667 88 80 0 0.6818182 0 0 0 1 
i 16 228.7633 1.733333 64 80 0 0.4636364 0 0 0 1 
i 13 229.5671 1.466667 79 80 0 0.2454545 0 0 0 1 
i 15 229.8392 1.883333 55 80 0 0.3909091 0 0 0 1 
i 15 230.0886 2.116667 40 80 0 0.3909091 0 0 0 1 
i 14 230.471 1.716667 64 80 0 0.3181818 0 0 0 1 
i 13 230.5334 1.633333 71 80 0 0.2454545 0 0 0 1 
i 13 230.5624 2.116667 40 80 0 0.2454545 0 0 0 1 
i 2 230.9154 1.883333 55 80 0 0.6818182 0 0 0 1 
i 4 231.1508 1.466667 79 80 0 0.8272727 0 0 0 1 
i 11 231.2099 1.65 71 80 0 0.1727273 0 0 0 1 
i 5 231.2244 1.666667 67 80 0 0.9 0 0 0 1 
i 16 231.2507 1.55 74 80 0 0.4636364 0 0 0 1 
i 15 231.7692 2.316667 28 80 0 0.3909091 0 0 0 1 
i 14 232.2136 1.666667 67 80 0 0.3181818 0 0 0 1 
i 11 232.2555 1.75 62 80 0 0.1727273 0 0 0 1 
i 2 232.6 1.783333 62 80 0 0.6818182 0 0 0 1 
i 16 232.9067 1.85 59 80 0 0.4636364 0 0 0 1 
i 11 233.1011 1.916667 52 80 0 0.1727273 0 0 0 1 
i 16 233.1499 1.683333 67 80 0 0.4636364 0 0 0 1 
i 14 233.8571 3.068408 50 80 0 0.3181818 0 0 0 1 
i 15 234.1245 2.083333 42 80 0 0.3909091 0 0 0 1 
i 11 234.5061 2.116667 42 80 0 0.1727273 0 0 0 1 
i 17 234.633 1.783333 62 80 0 0.5363636 0 0 0 1 
i 5 234.6615 1.916667 54 80 0 0.9 0 0 0 1 
i 3 234.8948 1.516667 78 80 0 0.7545455 0 0 0 1 
i 14 235.0976 1.533333 78 80 0 0.3181818 0 0 0 1 
i 2 235.158 1.5 78 80 0 0.6818182 0 0 0 1 
i 15 235.8275 1.85 57 80 0 0.3909091 0 0 0 1 
i 2 235.8757 2.066667 45 80 0 0.6818182 0 0 0 1 
i 2 236.0707 1.966667 50 80 0 0.6818182 0 0 0 1 
i 15 236.3219 1.433333 81 80 0 0.3909091 0 0 0 1 
i 14 236.5761 3.216224 45 80 0 0.3181818 0 0 0 1 
i 11 237.1387 1.766667 62 80 0 0.1727273 0 0 0 1 
i 15 237.1425 1.283333 90 80 0 0.3909091 0 0 0 1 
i 13 237.1654 1.7 66 80 0 0.2454545 0 0 0 1 
i 14 237.265 1.6 74 80 0 0.3181818 0 0 0 1 
i 14 237.6861 1.75 62 80 0 0.3181818 0 0 0 1 
i 16 238.3783 1.683333 66 80 0 0.4636364 0 0 0 1 
i 2 238.487 1.9 54 80 0 0.6818182 0 0 0 1 
i 11 239.109 2.016667 47 80 0 0.1727273 0 0 0 1 
i 3 239.4453 1.5 78 80 0 0.7545455 0 0 0 1 
i 18 239.6837 1.766667 62 80 0 0.6090909 0 0 0 1 
i 2 240.04 1.616667 71 80 0 0.6818182 0 0 0 1 
i 14 241.1183 1.566667 74 80 0 0.3181818 0 0 0 1 
i 15 241.5437 1.3 90 80 0 0.3909091 0 0 0 1 
i 2 241.6139 2.35 26 80 0 0.6818182 0 0 0 1 
i 11 242.6482 1.925718 57 80 0 0.1727273 0 0 0 1 
i 11 243.1273 1.966667 50 80 0 0.1727273 0 0 0 1 
i 14 243.2815 1.933333 54 80 0 0.3181818 0 0 0 1 
i 2 243.3578 1.85 57 80 0 0.6818182 0 0 0 1 
i 16 243.6754 2.15 38 80 0 0.4636364 0 0 0 1 
i 18 244.032 1.466667 81 80 0 0.6090909 0 0 0 1 
i 16 244.1403 1.4 86 80 0 0.4636364 0 0 0 1 
i 4 244.1737 1.883333 54 80 0 0.8272727 0 0 0 1 
i 10 244.1811 1.716667 66 80 0 0.1 0 0 0 1 
i 15 244.3364 2.1 42 80 0 0.3909091 0 0 0 1 
i 3 244.4829 1.9 54 80 0 0.7545455 0 0 0 1 
i 15 244.6336 1.416667 83 80 0 0.3909091 0 0 0 1 
i 2 245.1271 1.633333 69 80 0 0.6818182 0 0 0 1 
i 18 245.2355 1.366667 86 80 0 0.6090909 0 0 0 1 
i 11 245.8043 1.85 57 80 0 0.1727273 0 0 0 1 
i 14 245.8403 2.116667 42 80 0 0.3181818 0 0 0 1 
i 2 245.9319 3.026377 71 80 0 0.6818182 0 0 0 1 
i 14 246.1571 1.416667 83 80 0 0.3181818 0 0 0 1 
i 13 246.3851 1.483333 78 80 0 0.2454545 0 0 0 1 
i 15 246.5231 1.266667 93 80 0 0.3909091 0 0 0 1 
i 2 246.5407 2.033333 45 80 0 0.6818182 0 0 0 1 
i 14 246.6422 1.733333 66 80 0 0.3181818 0 0 0 1 
i 15 247.0089 1.4 86 80 0 0.3909091 0 0 0 1 
i 2 247.0239 1.766667 62 80 0 0.6818182 0 0 0 1 
i 2 247.4768 1.816667 59 80 0 0.6818182 0 0 0 1 
i 13 247.581 2 50 80 0 0.2454545 0 0 0 1 
i 14 247.5855 1.516667 78 80 0 0.3181818 0 0 0 1 
i 15 248.0162 1.483333 78 80 0 0.3909091 0 0 0 1 
i 4 248.332 1.983333 50 80 0 0.8272727 0 0 0 1 
i 14 248.3715 1.616667 71 80 0 0.3181818 0 0 0 1 
i 10 248.7929 1.75 62 80 0 0.1 0 0 0 1 
i 18 249.0094 2.3 30 80 0 0.6090909 0 0 0 1 
i 13 249.1692 1.833333 57 80 0 0.2454545 0 0 0 1 
i 11 249.969 2.25 33 80 0 0.1727273 0 0 0 1 
i 10 250.1578 2.1 42 80 0 0.1 0 0 0 1 
i 3 250.1744 1.883333 54 80 0 0.7545455 0 0 0 1 
i 17 250.3175 2.066667 45 80 0 0.5363636 0 0 0 1 
i 3 250.7335 2.066667 45 80 0 0.7545455 0 0 0 1 
i 14 251.0708 2.083333 42 80 0 0.3181818 0 0 0 1 
i 10 251.2198 1.766667 62 80 0 0.1 0 0 0 1 
i 2 251.7641 2.05 45 80 0 0.6818182 0 0 0 1 
i 2 252.0524 2.93156 54 80 0 0.6818182 0 0 0 1 
i 2 252.1809 1.433333 81 80 0 0.6818182 0 0 0 1 
i 3 252.2213 1.766667 62 80 0 0.7545455 0 0 0 1 
i 3 252.3174 2.083333 42 80 0 0.7545455 0 0 0 1 
i 11 252.5442 1.866667 57 80 0 0.1727273 0 0 0 1 
i 16 252.5694 2.033333 45 80 0 0.4636364 0 0 0 1 
i 3 252.8758 1.733333 66 80 0 0.7545455 0 0 0 1 
i 10 252.9596 1.45 81 80 0 0.1 0 0 0 1 
i 14 253.0637 2.25 33 80 0 0.3181818 0 0 0 1 
i 17 253.3397 1.9 54 80 0 0.5363636 0 0 0 1 
i 13 253.9937 2.016667 45 80 0 0.2454545 0 0 0 1 
i 3 254.0758 1.533333 78 80 0 0.7545455 0 0 0 1 
i 18 254.2186 1.583333 74 80 0 0.6090909 0 0 0 1 
i 14 254.2272 2.016667 47 80 0 0.3181818 0 0 0 1 
i 5 254.2729 1.9 54 80 0 0.9 0 0 0 1 
i 13 254.4088 1.866667 55 80 0 0.2454545 0 0 0 1 
i 16 254.5311 2.15 38 80 0 0.4636364 0 0 0 1 
i 2 255.1747 1.833333 59 80 0 0.6818182 0 0 0 1 
i 17 255.3429 1.683333 67 80 0 0.5363636 0 0 0 1 
i 3 255.558 1.566667 74 80 0 0.7545455 0 0 0 1 
i 16 255.7967 1.7 66 80 0 0.4636364 0 0 0 1 
i 2 256.0017 1.516667 78 80 0 0.6818182 0 0 0 1 
i 13 256.3154 1.507696 79 80 0 0.2454545 0 0 0 1 
i 2 256.349 1.55 74 80 0 0.6818182 0 0 0 1 
i 18 257.215 2.05 47 80 0 0.6090909 0 0 0 1 
i 17 257.3236 1.566667 74 80 0 0.5363636 0 0 0 1 
i 14 257.5309 1.7 66 80 0 0.3181818 0 0 0 1 
i 18 257.7241 1.666667 67 80 0 0.6090909 0 0 0 1 
i 17 257.8903 2.033333 47 80 0 0.5363636 0 0 0 1 
i 3 257.9793 1.433333 83 80 0 0.7545455 0 0 0 1 
i 3 258.0362 2.066667 43 80 0 0.7545455 0 0 0 1 
i 16 258.0764 2.35 26 80 0 0.4636364 0 0 0 1 
i 17 258.183 2.166667 38 80 0 0.5363636 0 0 0 1 
i 16 258.6272 1.766667 62 80 0 0.4636364 0 0 0 1 
i 2 258.7388 1.816667 59 80 0 0.6818182 0 0 0 1 
i 3 258.9407 2.183333 38 80 0 0.7545455 0 0 0 1 
i 14 258.9518 2.016667 47 80 0 0.3181818 0 0 0 1 
i 14 259.2323 2.066667 43 80 0 0.3181818 0 0 0 1 
i 13 259.4123 1.633333 69 80 0 0.2454545 0 0 0 1 
i 18 260.0414 1.683333 67 80 0 0.6090909 0 0 0 1 
i 16 260.1595 1.75 64 80 0 0.4636364 0 0 0 1 
i 14 260.2229 1.216667 93 80 0 0.3181818 0 0 0 1 
i 14 260.6105 1.466667 79 80 0 0.3181818 0 0 0 1 
i 2 260.793 2.1 43 80 0 0.6818182 0 0 0 1 
i 17 260.8508 2.2 37 80 0 0.5363636 0 0 0 1 
i 13 261.1104 1.616667 69 80 0 0.2454545 0 0 0 1 
i 13 261.2486 1.25 93 80 0 0.2454545 0 0 0 1 
i 16 261.2722 2.066667 43 80 0 0.4636364 0 0 0 1 
i 15 261.2924 1.933333 52 80 0 0.3909091 0 0 0 1 
i 17 261.4765 2.083333 43 80 0 0.5363636 0 0 0 1 
i 13 261.5796 1.583333 73 80 0 0.2454545 0 0 0 1 
i 15 261.6379 1.683333 67 80 0 0.3909091 0 0 0 1 
i 17 261.9096 2.05 45 80 0 0.5363636 0 0 0 1 
i 18 262.01 1.4 85 80 0 0.6090909 0 0 0 1 
i 16 262.0338 2.166667 37 80 0 0.4636364 0 0 0 1 
i 18 262.2496 1.583333 73 80 0 0.6090909 0 0 0 1 
i 11 262.437 1.45 81 80 0 0.1727273 0 0 0 1 
i 11 262.8678 1.683333 67 80 0 0.1727273 0 0 0 1 
i 2 262.9136 1.266667 91 80 0 0.6818182 0 0 0 1 
i 14 262.9157 3.047868 57 80 0 0.3181818 0 0 0 1 
i 3 263.6744 1.55 76 80 0 0.7545455 0 0 0 1 
i 2 263.6987 2 49 80 0 0.6818182 0 0 0 1 
i 18 264.2735 1.966667 49 80 0 0.6090909 0 0 0 1 
i 13 264.3798 1.9 55 80 0 0.2454545 0 0 0 1 
i 14 264.727 1.5 78 80 0 0.3181818 0 0 0 1 
i 17 265.4294 2.133333 42 80 0 0.5363636 0 0 0 1 
i 17 265.4457 1.45 81 80 0 0.5363636 0 0 0 1 
i 13 265.4673 1.65 69 80 0 0.2454545 0 0 0 1 
i 11 266.0585 2.1 42 80 0 0.1727273 0 0 0 1 
i 17 266.7596 1.816667 57 80 0 0.5363636 0 0 0 1 
i 3 267.0554 1.966667 50 80 0 0.7545455 0 0 0 1 
i 18 267.1051 2.283333 30 80 0 0.6090909 0 0 0 1 
i 15 267.4014 1.266667 93 80 0 0.3909091 0 0 0 1 
i 17 267.5726 1.533333 78 80 0 0.5363636 0 0 0 1 
i 18 267.7676 1.333333 90 80 0 0.6090909 0 0 0 1 
i 14 268.2152 1.6 73 80 0 0.3181818 0 0 0 1 
i 14 268.3475 1.366667 86 80 0 0.3181818 0 0 0 1 
i 5 268.751 1.833333 57 80 0 0.9 0 0 0 1 
i 16 269.007 1.65 69 80 0 0.4636364 0 0 0 1 
i 17 269.0343 2.15 38 80 0 0.5363636 0 0 0 1 
i 2 269.3883 2.05 45 80 0 0.6818182 0 0 0 1 
i 2 269.9831 2.25 33 80 0 0.6818182 0 0 0 1 
i 14 269.9993 2.1 43 80 0 0.3181818 0 0 0 1 
i 18 270.1358 2.283333 31 80 0 0.6090909 0 0 0 1 
i 4 270.2666 1.8 61 80 0 0.8272727 0 0 0 1 
i 17 271.3596 2.033333 45 80 0 0.5363636 0 0 0 1 
i 13 271.4102 2.133333 40 80 0 0.2454545 0 0 0 1 
i 2 271.8135 1.616667 69 80 0 0.6818182 0 0 0 1 
i 16 271.9459 2.1 43 80 0 0.4636364 0 0 0 1 
i 17 272.1858 1.983333 49 80 0 0.5363636 0 0 0 1 
i 2 272.413 1.233333 93 80 0 0.6818182 0 0 0 1 
i 18 272.787 2.066667 43 80 0 0.6090909 0 0 0 1 
i 15 272.9623 1.416667 81 80 0 0.3909091 0 0 0 1 
i 3 273.1955 1.433333 81 80 0 0.7545455 0 0 0 1 
i 13 273.518 1.25 93 80 0 0.2454545 0 0 0 1 
i 15 273.5703 1.916667 52 80 0 0.3909091 0 0 0 1 
i 3 273.9433 1.3 91 80 0 0.7545455 0 0 0 1 
i 18 274.1614 1.933333 52 80 0 0.6090909 0 0 0 1 
i 11 274.3373 1.566667 73 80 0 0.1727273 0 0 0 1 
i 3 274.5979 1.516667 76 80 0 0.7545455 0 0 0 1 
i 18 274.7406 1.416667 81 80 0 0.6090909 0 0 0 1 
i 16 274.7562 1.55 76 80 0 0.4636364 0 0 0 1 
i 3 274.8126 1.433333 81 80 0 0.7545455 0 0 0 1 
i 11 275.1193 1.433333 83 80 0 0.1727273 0 0 0 1 
i 16 275.3563 2.116667 40 80 0 0.4636364 0 0 0 1 
i 10 275.8463 1.533333 76 80 0 0.1 0 0 0 1 
i 18 276.0504 1.35 88 80 0 0.6090909 0 0 0 1 
i 15 276.5709 1.683333 67 80 0 0.3909091 0 0 0 1 
i 16 277.2846 1.3 91 80 0 0.4636364 0 0 0 1 
i 15 277.3061 2.1 43 80 0 0.3909091 0 0 0 1 
i 14 277.7761 2.166667 37 80 0 0.3181818 0 0 0 1 
i 2 277.8958 1.483333 79 80 0 0.6818182 0 0 0 1 
i 2 278.3073 1.383333 85 80 0 0.6818182 0 0 0 1 
i 15 278.5537 2 49 80 0 0.3909091 0 0 0 1 
i 3 278.6978 2.25 35 80 0 0.7545455 0 0 0 1 
i 15 278.8886 1.616667 71 80 0 0.3909091 0 0 0 1 
i 11 279.0642 1.9 55 80 0 0.1727273 0 0 0 1 
i 14 279.1388 2.083333 43 80 0 0.3181818 0 0 0 1 
i 18 279.1543 1.9 55 80 0 0.6090909 0 0 0 1 
i 16 279.2093 1.983333 49 80 0 0.4636364 0 0 0 1 
i 17 279.4344 2.066667 43 80 0 0.5363636 0 0 0 1 
i 4 279.5084 1.883333 55 80 0 0.8272727 0 0 0 1 
i 13 279.9246 1.683333 67 80 0 0.2454545 0 0 0 1 
i 15 279.9663 1.45 83 80 0 0.3909091 0 0 0 1 
i 15 280.154 1.683333 68 80 0 0.3909091 0 0 0 1 
i 13 280.2399 2 49 80 0 0.2454545 0 0 0 1 
i 18 280.2983 2.2 37 80 0 0.6090909 0 0 0 1 
i 14 280.5109 1.65 68 80 0 0.3181818 0 0 0 1 
i 11 280.5819 2.083333 44 80 0 0.1727273 0 0 0 1 
i 14 281.0688 2.083333 44 80 0 0.3181818 0 0 0 1 
i 14 281.3595 1.616667 71 80 0 0.3181818 0 0 0 1 
i 15 281.6703 2.316667 28 80 0 0.3909091 0 0 0 1 
i 3 281.7392 2.116667 40 80 0 0.7545455 0 0 0 1 
i 14 281.7576 1.6 73 80 0 0.3181818 0 0 0 1 
i 14 281.8507 1.783333 61 80 0 0.3181818 0 0 0 1 
i 2 282.1797 1.5 80 80 0 0.6818182 0 0 0 1 
i 14 282.4589 1.516667 76 80 0 0.3181818 0 0 0 1 
i 16 282.5923 1.283333 92 80 0 0.4636364 0 0 0 1 
i 13 283.4186 1.816667 59 80 0 0.2454545 0 0 0 1 
i 11 283.8654 2.066667 44 80 0 0.1727273 0 0 0 1 
i 16 284.5765 1.9 56 80 0 0.4636364 0 0 0 1 
i 3 284.7082 1.9 56 80 0 0.7545455 0 0 0 1 
i 18 284.7415 1.4 85 80 0 0.6090909 0 0 0 1 
i 3 284.8453 1.806749 71 80 0 0.7545455 0 0 0 1 
i 3 285.0395 1.983333 49 80 0 0.7545455 0 0 0 1 
i 14 285.1405 1.633333 71 80 0 0.3181818 0 0 0 1 
i 15 285.4316 1.466667 80 80 0 0.3909091 0 0 0 1 
i 2 286.129 1.633333 71 80 0 0.6818182 0 0 0 1 
i 13 286.3078 1.683333 67 80 0 0.2454545 0 0 0 1 
i 13 286.3406 2.116667 43 80 0 0.2454545 0 0 0 1 
i 18 286.6739 2.116667 43 80 0 0.6090909 0 0 0 1 
i 11 286.8319 2.083333 43 80 0 0.1727273 0 0 0 1 
i 11 287.2996 2.35 27 80 0 0.1727273 0 0 0 1 
i 13 287.45 2.033333 47 80 0 0.2454545 0 0 0 1 
i 15 287.6764 2.033333 47 80 0 0.3909091 0 0 0 1 
i 4 287.7075 1.95 51 80 0 0.8272727 0 0 0 1 
i 11 287.8025 1.466667 80 80 0 0.1727273 0 0 0 1 
i 11 288.4104 1.333333 87 80 0 0.1727273 0 0 0 1 
i 10 288.939 1.966667 51 80 0 0.1 0 0 0 1 
i 17 288.996 1.366667 87 80 0 0.5363636 0 0 0 1 
i 15 289.7006 2.166667 39 80 0 0.3909091 0 0 0 1 
i 16 289.7755 1.716667 67 80 0 0.4636364 0 0 0 1 
i 15 289.81 2.016667 47 80 0 0.3909091 0 0 0 1 
i 14 289.8979 4.050575 43 80 0 0.3181818 0 0 0 1 
i 16 290.143 2.168865 79 80 0 0.4636364 0 0 0 1 
i 11 290.3277 2.1 43 80 0 0.1727273 0 0 0 1 
i 18 290.3676 1.633333 71 80 0 0.6090909 0 0 0 1 
i 13 290.7479 2.3 31 80 0 0.2454545 0 0 0 1 
i 18 290.9759 2.166667 39 80 0 0.6090909 0 0 0 1 
i 3 291.4616 1.35 87 80 0 0.7545455 0 0 0 1 
i 17 291.6234 2.216667 35 80 0 0.5363636 0 0 0 1 
i 13 292.1882 1.283333 91 80 0 0.2454545 0 0 0 1 
i 13 292.5334 1.366667 87 80 0 0.2454545 0 0 0 1 
i 14 292.9514 2.05 44 80 0 0.3181818 0 0 0 1 
i 15 292.957 1.566667 75 80 0 0.3909091 0 0 0 1 
i 14 293.056 1.6 75 80 0 0.3181818 0 0 0 1 
i 18 293.412 1.916667 55 80 0 0.6090909 0 0 0 1 
i 2 293.552 1.316667 91 80 0 0.6818182 0 0 0 1 
i 14 293.5717 1.933333 51 80 0 0.3181818 0 0 0 1 
i 15 293.6583 1.7 67 80 0 0.3909091 0 0 0 1 
i 15 294.3381 2.083333 43 80 0 0.3909091 0 0 0 1 
i 13 294.5397 1.983333 51 80 0 0.2454545 0 0 0 1 
i 15 294.577 1.966667 51 80 0 0.3909091 0 0 0 1 
i 2 294.8636 2.2 39 80 0 0.6818182 0 0 0 1 
i 13 294.9196 1.7 67 80 0 0.2454545 0 0 0 1 
i 18 294.9491 1.8 63 80 0 0.6090909 0 0 0 1 
i 2 295.0345 1.633333 71 80 0 0.6818182 0 0 0 1 
i 13 295.1137 2.3 31 80 0 0.2454545 0 0 0 1 
i 15 295.5555 2.216667 35 80 0 0.3909091 0 0 0 1 
i 15 295.5975 1.283333 91 80 0 0.3909091 0 0 0 1 
i 11 295.6536 2 51 80 0 0.1727273 0 0 0 1 
i 13 296.3432 2.333333 27 80 0 0.2454545 0 0 0 1 
i 18 297.3102 1.933333 51 80 0 0.6090909 0 0 0 1 
i 16 297.4579 1.766667 63 80 0 0.4636364 0 0 0 1 
i 15 298.6372 1.4 87 80 0 0.3909091 0 0 0 1 
i 11 298.8039 1.883333 55 80 0 0.1727273 0 0 0 1 
i 14 298.8106 2.15 39 80 0 0.3181818 0 0 0 1 
i 16 298.8785 1.366667 87 80 0 0.4636364 0 0 0 1 
i 14 298.9672 1.783333 63 80 0 0.3181818 0 0 0 1 
i 18 299.0151 1.916667 55 80 0 0.6090909 0 0 0 1 
i 13 299.1153 1.9 55 80 0 0.2454545 0 0 0 1 
i 15 299.4037 1.283333 91 80 0 0.3909091 0 0 0 1 
i 3 299.4307 1.583333 75 80 0 0.7545455 0 0 0 1 
i 15 299.4538 2.083333 43 80 0 0.3909091 0 0 0 1 
i 13 299.5229 2.083333 43 80 0 0.2454545 0 0 0 1 
i 18 300.0129 2.3 31 80 0 0.6090909 0 0 0 1 
i 15 300.3208 2.05 44 80 0 0.3909091 0 0 0 1 
i 2 300.3438 2.216667 35 80 0 0.6818182 0 0 0 1 
i 15 301.3235 2.15 39 80 0 0.3909091 0 0 0 1 
i 3 301.4262 1.766667 61 80 0 0.7545455 0 0 0 1 
i 17 302.3968 2.033333 46 80 0 0.5363636 0 0 0 1 
i 16 302.5267 1.816667 58 80 0 0.4636364 0 0 0 1 
i 15 302.9272 2.1 43 80 0 0.3909091 0 0 0 1 
i 17 302.931 1.516667 79 80 0 0.5363636 0 0 0 1 
i 4 303.2169 1.783333 61 80 0 0.8272727 0 0 0 1 
i 11 303.6201 1.366667 85 80 0 0.1727273 0 0 0 1 
i 3 303.7816 1.5 79 80 0 0.7545455 0 0 0 1 
i 13 303.9411 1.566667 73 80 0 0.2454545 0 0 0 1 
i 13 304.029 1.383333 85 80 0 0.2454545 0 0 0 1 
i 15 304.1174 1.366667 85 80 0 0.3909091 0 0 0 1 
i 18 304.6483 1.5 79 80 0 0.6090909 0 0 0 1 
i 3 304.791 2.033333 46 80 0 0.7545455 0 0 0 1 
i 14 305.1436 1.433333 82 80 0 0.3181818 0 0 0 1 
i 2 305.2512 1.816667 58 80 0 0.6818182 0 0 0 1 
i 2 305.5477 1.516667 79 80 0 0.6818182 0 0 0 1 
i 17 305.5952 1.833333 58 80 0 0.5363636 0 0 0 1 
i 11 305.9231 2.15 39 80 0 0.1727273 0 0 0 1 
i 17 305.9669 1.85 56 80 0 0.5363636 0 0 0 1 
i 16 306.0287 1.916667 55 80 0 0.4636364 0 0 0 1 
i 14 306.4848 1.333333 87 80 0 0.3181818 0 0 0 1 
i 3 307.1792 1.533333 75 80 0 0.7545455 0 0 0 1 
i 14 307.2446 1.8 63 80 0 0.3181818 0 0 0 1 
i 2 307.2922 2.016667 47 80 0 0.6818182 0 0 0 1 
i 18 307.4927 1.566667 75 80 0 0.6090909 0 0 0 1 
i 18 307.5905 2.2 39 80 0 0.6090909 0 0 0 1 
i 4 307.6573 1.783333 63 80 0 0.8272727 0 0 0 1 
i 18 307.7672 1.916667 55 80 0 0.6090909 0 0 0 1 
i 15 307.8291 2.266667 32 80 0 0.3909091 0 0 0 1 
i 13 308.1978 1.866667 56 80 0 0.2454545 0 0 0 1 
i 15 308.4741 3.81444 44 80 0 0.3909091 0 0 0 1 
i 3 308.6638 1.466667 80 80 0 0.7545455 0 0 0 1 
i 4 308.9061 1.666667 68 80 0 0.8272727 0 0 0 1 
i 4 308.9639 2.166667 39 80 0 0.8272727 0 0 0 1 
i 15 309.3074 2.083333 43 80 0 0.3909091 0 0 0 1 
i 14 309.5836 1.95 51 80 0 0.3181818 0 0 0 1 
i 3 309.6959 2.033333 47 80 0 0.7545455 0 0 0 1 
i 2 309.9679 1.866667 56 80 0 0.6818182 0 0 0 1 
i 13 310.0004 1.533333 75 80 0 0.2454545 0 0 0 1 
i 17 310.5581 1.6 75 80 0 0.5363636 0 0 0 1 
i 18 310.6165 2.166667 39 80 0 0.6090909 0 0 0 1 
i 3 311.1446 1.95 51 80 0 0.7545455 0 0 0 1 
i 2 311.3645 1.616667 70 80 0 0.6818182 0 0 0 1 
i 4 311.7405 2.133333 39 80 0 0.8272727 0 0 0 1 
i 3 311.8428 1.766667 61 80 0 0.7545455 0 0 0 1 
i 18 311.9225 1.566667 73 80 0 0.6090909 0 0 0 1 
i 15 312.2773 1.916667 55 80 0 0.3909091 0 0 0 1 
i 2 312.425 2.033333 46 80 0 0.6818182 0 0 0 1 
i 16 313.217 2.25 34 80 0 0.4636364 0 0 0 1 
i 13 313.2342 2.133333 39 80 0 0.2454545 0 0 0 1 
i 18 313.3703 1.916667 55 80 0 0.6090909 0 0 0 1 
i 11 313.381 1.35 87 80 0 0.1727273 0 0 0 1 
i 18 313.3861 3.903485 39 80 0 0.6090909 0 0 0 1 
i 14 313.4631 2.066667 43 80 0 0.3181818 0 0 0 1 
i 2 313.8237 1.533333 75 80 0 0.6818182 0 0 0 1 
i 17 314.1606 1.866667 55 80 0 0.5363636 0 0 0 1 
i 4 314.2238 1.783333 61 80 0 0.8272727 0 0 0 1 
i 15 314.617 1.983333 49 80 0 0.3909091 0 0 0 1 
i 11 315.2784 2.233333 34 80 0 0.1727273 0 0 0 1 
i 18 315.3137 1.3 91 80 0 0.6090909 0 0 0 1 
i 3 315.4683 1.65 70 80 0 0.7545455 0 0 0 1 
i 18 315.766 1.383333 85 80 0 0.6090909 0 0 0 1 
i 13 316.2354 1.85 58 80 0 0.2454545 0 0 0 1 
i 15 316.5939 1.8 61 80 0 0.3909091 0 0 0 1 
i 17 317.0606 1.866667 55 80 0 0.5363636 0 0 0 1 
i 2 317.5957 1.766667 61 80 0 0.6818182 0 0 0 1 
i 14 318.4205 1.5 79 80 0 0.3181818 0 0 0 1 
i 13 318.4479 1.533333 76 80 0 0.2454545 0 0 0 1 
i 18 318.4571 1.966667 49 80 0 0.6090909 0 0 0 1 
i 15 318.5513 1.45 82 80 0 0.3909091 0 0 0 1 
i 2 318.5774 2.033333 46 80 0 0.6818182 0 0 0 1 
i 11 318.7899 2.452623 85 80 0 0.1727273 0 0 0 1 
i 2 319.037 1.983333 49 80 0 0.6818182 0 0 0 1 
i 17 319.194 1.883333 55 80 0 0.5363636 0 0 0 1 
i 4 319.6129 2.15 40 80 0 0.8272727 0 0 0 1 
i 15 319.6525 2.133333 40 80 0 0.3909091 0 0 0 1 
i 13 319.7493 3.299744 55 80 0 0.2454545 0 0 0 1 
i 2 320.6794 2.216667 34 80 0 0.6818182 0 0 0 1 
i 2 320.686 1.55 76 80 0 0.6818182 0 0 0 1 
i 18 320.7714 2.266667 31 80 0 0.6090909 0 0 0 1 
i 13 320.7838 1.558949 76 80 0 0.2454545 0 0 0 1 
i 15 320.9987 1.6 73 80 0 0.3909091 0 0 0 1 
i 18 321.1487 2.25 34 80 0 0.6090909 0 0 0 1 
i 2 321.2191 1.65 70 80 0 0.6818182 0 0 0 1 
i 11 321.5701 1.616667 71 80 0 0.1727273 0 0 0 1 
i 18 321.6529 1.966667 51 80 0 0.6090909 0 0 0 1 
i 14 321.7465 1.733333 63 80 0 0.3181818 0 0 0 1 
i 15 322.2472 2.25 32 80 0 0.3909091 0 0 0 1 
i 11 322.4703 1.933333 51 80 0 0.1727273 0 0 0 1 
i 18 322.5623 2.05 44 80 0 0.6090909 0 0 0 1 
i 3 322.6565 1.983333 51 80 0 0.7545455 0 0 0 1 
i 3 322.9516 1.466667 80 80 0 0.7545455 0 0 0 1 
i 13 323.0757 1.95 51 80 0 0.2454545 0 0 0 1 
i 14 323.0983 1.7 67 80 0 0.3181818 0 0 0 1 
i 18 323.5377 1.5 79 80 0 0.6090909 0 0 0 1 
i 3 323.8258 1.383333 87 80 0 0.7545455 0 0 0 1 
i 4 324.2019 1.883333 55 80 0 0.8272727 0 0 0 1 
i 3 324.3225 1.266667 92 80 0 0.7545455 0 0 0 1 
i 14 325.0941 1.75 63 80 0 0.3181818 0 0 0 1 
i 18 326.0539 1.566667 75 80 0 0.6090909 0 0 0 1 
i 2 326.8191 1.716667 64 80 0 0.6818182 0 0 0 1 
i 13 327.1621 2.1 44 80 0 0.2454545 0 0 0 1 
i 14 327.5545 1.433333 82 80 0 0.3181818 0 0 0 1 
i 3 328.2285 1.483333 80 80 0 0.7545455 0 0 0 1 
i 13 328.367 1.55 76 80 0 0.2454545 0 0 0 1 
i 11 328.7197 2.25 32 80 0 0.1727273 0 0 0 1 
i 15 329.2403 2.05 44 80 0 0.3909091 0 0 0 1 
i 14 329.3331 2.016667 46 80 0 0.3181818 0 0 0 1 
i 16 329.3422 2.033333 46 80 0 0.4636364 0 0 0 1 
i 18 329.4216 1.95 52 80 0 0.6090909 0 0 0 1 
i 15 329.5633 1.95 52 80 0 0.3909091 0 0 0 1 
i 13 329.5944 1.566667 73 80 0 0.2454545 0 0 0 1 
i 17 329.7657 2.083333 44 80 0 0.5363636 0 0 0 1 
i 4 330.0458 1.9 56 80 0 0.8272727 0 0 0 1 
i 3 330.1546 1.983333 49 80 0 0.7545455 0 0 0 1 
i 17 330.3785 1.8 61 80 0 0.5363636 0 0 0 1 
i 2 330.8635 3.646716 49 80 0 0.6818182 0 0 0 1 
i 16 330.8744 1.783333 61 80 0 0.4636364 0 0 0 1 
i 18 331.5676 1.75 64 80 0 0.6090909 0 0 0 1 
i 4 331.6025 2 49 80 0 0.8272727 0 0 0 1 
i 18 331.659 1.516667 76 80 0 0.6090909 0 0 0 1 
i 18 331.6819 1.666667 68 80 0 0.6090909 0 0 0 1 
i 3 332.2556 1.733333 64 80 0 0.7545455 0 0 0 1 
i 13 333.3602 1.533333 76 80 0 0.2454545 0 0 0 1 
i 18 333.4727 2.183333 37 80 0 0.6090909 0 0 0 1 
i 3 333.7378 1.85 56 80 0 0.7545455 0 0 0 1 
i 16 334.4726 2.2 37 80 0 0.4636364 0 0 0 1 
i 13 335.3056 1.766667 61 80 0 0.2454545 0 0 0 1 
i 14 335.4441 1.466667 80 80 0 0.3181818 0 0 0 1 
i 18 335.8703 1.4 85 80 0 0.6090909 0 0 0 1 
i 16 336.1126 1.45 80 80 0 0.4636364 0 0 0 1 
i 3 336.5174 1.683333 68 80 0 0.7545455 0 0 0 1 
i 14 336.9642 1.916667 52 80 0 0.3181818 0 0 0 1 
i 15 337.6053 2.133333 40 80 0 0.3909091 0 0 0 1 
i 16 338.6499 1.85 56 80 0 0.4636364 0 0 0 1 
i 16 338.7481 1.516667 76 80 0 0.4636364 0 0 0 1 
i 4 338.7641 1.866667 56 80 0 0.8272727 0 0 0 1 
i 3 339.2296 1.416667 82 80 0 0.7545455 0 0 0 1 
i 16 339.3034 1.933333 52 80 0 0.4636364 0 0 0 1 
i 11 339.5531 2.15 40 80 0 0.1727273 0 0 0 1 
i 15 339.6448 2.083333 44 80 0 0.3909091 0 0 0 1 
i 14 339.6617 1.2 97 80 0 0.3181818 0 0 0 1 
i 2 340.0244 1.633333 70 80 0 0.6818182 0 0 0 1 
i 14 340.3417 1.383333 85 80 0 0.3181818 0 0 0 1 
i 18 340.4605 1.683333 68 80 0 0.6090909 0 0 0 1 
i 17 341.0845 1.233333 94 80 0 0.5363636 0 0 0 1 
i 18 341.4484 1.583333 73 80 0 0.6090909 0 0 0 1 
i 17 341.8683 1.783333 61 80 0 0.5363636 0 0 0 1 
i 15 341.973 1.716667 64 80 0 0.3909091 0 0 0 1 
i 2 342.2309 1.45 80 80 0 0.6818182 0 0 0 1 
i 16 342.7662 1.783333 61 80 0 0.4636364 0 0 0 1 
i 2 342.8409 1.766667 61 80 0 0.6818182 0 0 0 1 
i 3 343.1738 2.2 37 80 0 0.7545455 0 0 0 1 
i 18 343.7678 1.35 88 80 0 0.6090909 0 0 0 1 
i 11 343.7707 2.116667 40 80 0 0.1727273 0 0 0 1 
i 15 344.1021 1.883333 56 80 0 0.3909091 0 0 0 1 
i 14 344.7437 1.533333 76 80 0 0.3181818 0 0 0 1 
i 13 344.7985 1.766667 61 80 0 0.2454545 0 0 0 1 
i 2 345.1434 1.716667 64 80 0 0.6818182 0 0 0 1 
i 18 346.1566 1.833333 59 80 0 0.6090909 0 0 0 1 
i 2 346.3541 1.95 52 80 0 0.6818182 0 0 0 1 
i 13 347.5677 2.1 42 80 0 0.2454545 0 0 0 1 
i 3 347.5732 1.633333 70 80 0 0.7545455 0 0 0 1 
i 18 348.614 2.033333 46 80 0 0.6090909 0 0 0 1 
i 15 348.8139 1.7 66 80 0 0.3909091 0 0 0 1 
i 16 349.4086 1.95 52 80 0 0.4636364 0 0 0 1 
i 18 349.608 1.8 61 80 0 0.6090909 0 0 0 1 
i 4 349.8671 1.8 61 80 0 0.8272727 0 0 0 1 
i 16 349.875 1.716667 64 80 0 0.4636364 0 0 0 1 
i 14 350.0793 1.7 66 80 0 0.3181818 0 0 0 1 
i 2 350.3473 1.95 52 80 0 0.6818182 0 0 0 1 
i 3 350.3705 1.75 64 80 0 0.7545455 0 0 0 1 
i 2 351.6764 1.75 64 80 0 0.6818182 0 0 0 1 
i 4 353.8475 1.7 68 80 0 0.8272727 0 0 0 1 
i 3 353.9445 2.083333 44 80 0 0.7545455 0 0 0 1 
i 14 354.4148 1.616667 71 80 0 0.3181818 0 0 0 1 
i 14 354.4669 1.75 64 80 0 0.3181818 0 0 0 1 
i 18 354.5765 1.833333 59 80 0 0.6090909 0 0 0 1 
i 4 356.0053 1.95 52 80 0 0.8272727 0 0 0 1 
i 4 356.0682 1.733333 64 80 0 0.8272727 0 0 0 1 
i 14 357.0285 1.933333 52 80 0 0.3181818 0 0 0 1 
i 15 357.0694 1.5 80 80 0 0.3909091 0 0 0 1 
i 18 357.6163 2.016667 47 80 0 0.6090909 0 0 0 1 
i 3 358.0256 1.783333 61 80 0 0.7545455 0 0 0 1 
i 4 358.2947 1.916667 52 80 0 0.8272727 0 0 0 1 
i 3 359.1787 1.7 66 80 0 0.7545455 0 0 0 1 
i 11 361.6785 2.033333 46 80 0 0.1727273 0 0 0 1 
i 16 362.1249 1.966667 49 80 0 0.4636364 0 0 0 1 
i 13 362.742 1.766667 61 80 0 0.2454545 0 0 0 1 
i 18 362.7471 1.933333 52 80 0 0.6090909 0 0 0 1 
i 3 362.9028 1.683333 66 80 0 0.7545455 0 0 0 1 
i 15 363.6331 1.433333 83 80 0 0.3909091 0 0 0 1 
i 15 363.7701 1.966667 51 80 0 0.3909091 0 0 0 1 
i 13 365.1801 1.716667 66 80 0 0.2454545 0 0 0 1 
i 4 365.1828 1.783333 63 80 0 0.8272727 0 0 0 1 
i 15 365.4098 2.116667 42 80 0 0.3909091 0 0 0 1 
i 16 365.6835 1.933333 51 80 0 0.4636364 0 0 0 1 
i 15 365.7603 2 51 80 0 0.3909091 0 0 0 1 
i 15 367.0582 1.833333 59 80 0 0.3909091 0 0 0 1 
i 14 367.4927 1.716667 66 80 0 0.3181818 0 0 0 1 
i 15 367.8874 1.616667 71 80 0 0.3909091 0 0 0 1 
i 15 368.525 2.016667 47 80 0 0.3909091 0 0 0 1 
i 14 368.6893 2.133333 39 80 0 0.3181818 0 0 0 1 
i 15 369.4341 2.15 39 80 0 0.3909091 0 0 0 1 
i 15 372.2551 1.816667 59 80 0 0.3909091 0 0 0 1 
i 18 372.3168 1.666667 68 80 0 0.6090909 0 0 0 1 
i 18 372.353 1.6 75 80 0 0.6090909 0 0 0 1 
i 16 372.7209 1.966667 51 80 0 0.4636364 0 0 0 1 
i 13 374.3624 1.933333 51 80 0 0.2454545 0 0 0 1 
i 18 374.8717 1.816667 58 80 0 0.6090909 0 0 0 1 
i 13 375.5298 2.016667 46 80 0 0.2454545 0 0 0 1 
i 4 377.2837 1.666667 70 80 0 0.8272727 0 0 0 1 
i 17 378.4723 2.016667 46 80 0 0.5363636 0 0 0 1 
i 4 379.1502 1.533333 77 80 0 0.8272727 0 0 0 1 
i 2 379.4594 2.05 45 80 0 0.6818182 0 0 0 1 
i 13 379.4861 1.583333 73 80 0 0.2454545 0 0 0 1 
i 3 382.7305 1.566667 73 80 0 0.7545455 0 0 0 1 
i 13 382.9363 2 49 80 0 0.2454545 0 0 0 1 
i 15 383.4155 2 49 80 0 0.3909091 0 0 0 1 
i 15 384.2205 2 48 80 0 0.3909091 0 0 0 1 
i 3 385.0984 1.7 66 80 0 0.7545455 0 0 0 1 
i 4 386.274 1.933333 51 80 0 0.8272727 0 0 0 1 
i 4 387.7274 1.666667 70 80 0 0.8272727 0 0 0 1 
i 16 388.7373 1.816667 58 80 0 0.4636364 0 0 0 1 
i 16 389.0731 1.85 57 80 0 0.4636364 0 0 0 1 
i 15 389.1508 1.85 57 80 0 0.3909091 0 0 0 1 
i 2 391.3612 1.783333 60 80 0 0.6818182 0 0 0 1 
i 13 391.6889 1.95 51 80 0 0.2454545 0 0 0 1 
i 15 393.5984 1.966667 51 80 0 0.3909091 0 0 0 1 
i 17 394.6734 1.983333 48 80 0 0.5363636 0 0 0 1 
i 14 395.9776 2.016667 45 80 0 0.3181818 0 0 0 1 
i 2 399.1735 1.95 51 80 0 0.6818182 0 0 0 1 
i 16 399.7915 1.7 65 80 0 0.4636364 0 0 0 1 
i 4 400.3878 3.20515 53 80 0 0.8272727 0 0 0 1 
i 18 400.553 1.816667 58 80 0 0.6090909 0 0 0 1 
i 16 402.0305 1.783333 61 80 0 0.4636364 0 0 0 1 
i 18 407.1759 1.733333 63 80 0 0.6090909 0 0 0 1 
i 17 409.4219 1.933333 51 80 0 0.5363636 0 0 0 1 
i 4 411.2892 1.916667 54 80 0 0.8272727 0 0 0 1 
i 18 420 1.916667 53 80 0 0.6090909 0 0 0 1
f 0 435.019617
e
</CsScore>
        </CsoundSynthesizer>
