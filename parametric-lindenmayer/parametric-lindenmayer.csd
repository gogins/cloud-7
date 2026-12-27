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
gk_Iterations 2 20 10 1
gk_Duration_factor 0 20 2.4
gk_Harmony_count 1 500 140 1
gk_Score_duration 30 900 165
gk_Base_tilt 0 360 90
gk_Score_instrument 1 18 10 1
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
function plsRescaleDimension(score, dimension, rescaleMinimum, rescaleRange, minimum, range) {
            PLSystem.rescale_score_dimension(
                score, dimension, rescaleMinimum, rescaleRange, minimum, range);
        }
function plsCloseGaps(score, maxGap = 0.2) {
            score.sort();
            const n = score.size();
            if (n < 2) {
                return;
            }
            let shift = 0;
            let clusterEnd = score.get(0).getTime() + score.get(0).getDuration();
            const clusterEps = 0.05;
            for (let i = 0; i < n; i++) {
                const note = score.get(i);
                let t = note.getTime() - shift;
                if (i > 0 && t > clusterEnd + maxGap) {
                    const closeBy = t - clusterEnd - maxGap;
                    shift += closeBy;
                    t -= closeBy;
                }
                note.setTime(t);
                if (t <= clusterEnd + clusterEps) {
                    clusterEnd = Math.max(clusterEnd, t + note.getDuration());
                } else {
                    clusterEnd = t + note.getDuration();
                }
            }
        }

            cloud5_piece.log("score_generator_function_addon...\n");
            dbg('score_generator_function_addon start');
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

                let lsys = new PLSystem.PLSystem();
                lsys.pitv.initialize(4, 84, 1, false);
                lsys.register_chordlindenmayer_commands({
                    durationFactor: 1.5,
                    durationMinimum: 0.12
                });

                // Sierpinski arrowhead in the plane → (time, key). Token rewrite
                // (not string concat); iteration count from Master control.
                const iterationsRaw = Number(host.control_parameters_addon.gk_Iterations);
                const iterations = Math.max(2, Math.min(20,
                    Number.isFinite(iterationsRaw) ? Math.round(iterationsRaw) : 9));
                // Odd/even iteration counts flip which side is vertical; we normalize
                // after drawing so the apex is always at earliest time.
                const baseTiltRaw = Number(host.control_parameters_addon.gk_Base_tilt);
                const baseTiltDeg = Number.isFinite(baseTiltRaw) ? baseTiltRaw : 90;
                const baseTilt = baseTiltDeg * Math.PI / 180;
                const turn = 60 * Math.PI / 180;
                const step = 1;
                const tSpan = 140;

                // Generated base duration; gk_Duration_factor applied in post-process.
                const baseNoteDur = 0.08 * 1.75;
                const durFactorRaw = Number(host.control_parameters_addon.gk_Duration_factor);
                const durFactor = (Number.isFinite(durFactorRaw) && durFactorRaw > 0) ? durFactorRaw : 1;
                // Total score duration (seconds); needed here to express the shear in seconds.
                const scoreDurRaw = Number(host.control_parameters_addon.gk_Score_duration);
                const scoreDuration = (Number.isFinite(scoreDurRaw) && scoreDurRaw > 0)
                    ? scoreDurRaw : (165);

                // Modulation happens at recursion level 3 (the third rewriting pass).
                // Each production applied at that level emits a zero-length 'M' marker
                // token; the marker does not move the turtle but records where on the
                // path (and therefore at what time) a modulation is due.
                //
                // Every token also remembers the recursion level at which it was
                // created (tokLevels). Each drawn segment 'F' therefore knows its
                // level, and that level selects the instrument (sound) of the note
                // at the vertex the segment reaches.
                //
                // The axiom begins with the parametric symbol S(3), the global shear
                // operator. 'S' is a rewriting-rule symbol that rewrites to itself,
                // carrying its parameter (tokParams) through every rewriting pass.
                // The parameter is the shear in seconds. The shear is the parametric
                // rule that translation in time is a function of pitch: higher
                // pitches are pushed farther forward, and the highest pitch is
                // extended by 3 seconds relative to the lowest. Pitch itself is
                // unchanged. The lowest pitch keeps its time.
                const modulationLevel = 3;
                let toks = ['S', 'X'];
                let tokLevels = [0, 0];
                let tokParams = [3, 0];
                for (let i = 0; i < iterations; i++) {
                    const level = i + 1;
                    const next = [];
                    const nextLevels = [];
                    const nextParams = [];
                    function emit(token, tokenLevel, tokenParam) {
                        next.push(token);
                        nextLevels.push(tokenLevel);
                        nextParams.push(tokenParam || 0);
                    }
                    for (let j = 0; j < toks.length; j++) {
                        const ch = toks[j];
                        if (ch === 'S') {
                            // Shear rule: S(s) -> S(s) (global operator persists).
                            emit('S', 0, tokParams[j]);
                        } else if (ch === 'X') {
                            if (level === modulationLevel) emit('M', level);
                            emit('Y', level); emit('F', level); emit('+', level);
                            emit('X', level); emit('F', level); emit('+', level);
                            emit('Y', level);
                        } else if (ch === 'Y') {
                            if (level === modulationLevel) emit('M', level);
                            emit('X', level); emit('F', level); emit('-', level);
                            emit('Y', level); emit('F', level); emit('-', level);
                            emit('X', level);
                        } else {
                            emit(ch, tokLevels[j], tokParams[j]);
                        }
                    }
                    toks = next;
                    tokLevels = nextLevels;
                    tokParams = nextParams;
                }

                // Turtle interpretation of the rewritten string. x is time and y is
                // pitch. mirrorSign flips the time axis. The drawing itself is
                // unsheared; 'S(s)' supplies the shear parameter s (seconds) by which
                // the later note times are translated as a function of each note's
                // pitch.
                function interpretTurtle(mirrorSign) {
                    let heading = baseTilt;
                    let px = 0;
                    let py = 0;
                    let shear = 0;
                    const gx = [0];
                    const gy = [0];
                    // Recursion level of the segment that reached each vertex.
                    const gl = [1];
                    const gm = [];
                    for (let j = 0; j < toks.length; j++) {
                        const ch = toks[j];
                        if (ch === 'F') {
                            px += step * mirrorSign * Math.cos(heading);
                            py += step * Math.sin(heading);
                            gx.push(px);
                            gy.push(py);
                            gl.push(Math.max(1, tokLevels[j]));
                        } else if (ch === '+') {
                            heading += turn;
                        } else if (ch === '-') {
                            heading -= turn;
                        } else if (ch === 'M') {
                            gm.push(gx.length - 1);
                        } else if (ch === 'S') {
                            shear = tokParams[j];
                        }
                    }
                    return { xs: gx, ys: gy, levels: gl, mods: gm, shear: shear };
                }
                function boundsOf(g) {
                    let bMinX = Infinity, bMaxX = -Infinity, bMinY = Infinity, bMaxY = -Infinity;
                    for (let i = 0; i < g.xs.length; i++) {
                        if (g.xs[i] < bMinX) bMinX = g.xs[i];
                        if (g.xs[i] > bMaxX) bMaxX = g.xs[i];
                        if (g.ys[i] < bMinY) bMinY = g.ys[i];
                        if (g.ys[i] > bMaxY) bMaxY = g.ys[i];
                    }
                    return { minX: bMinX, maxX: bMaxX, minY: bMinY, maxY: bMaxY };
                }

                // Pass 1: unsheared drawing, used to decide whether to mirror so that
                // the tall (vertical) side is at max time (the right side).
                let mirrorSign = 1;
                let geom = interpretTurtle(1);
                let bnd = boundsOf(geom);
                {
                    const epsX = 1e-6 * Math.max(1e-9, bnd.maxX - bnd.minX);
                    let leftMinY = Infinity, leftMaxY = -Infinity;
                    let rightMinY = Infinity, rightMaxY = -Infinity;
                    for (let i = 0; i < geom.xs.length; i++) {
                        if (geom.xs[i] <= bnd.minX + epsX) {
                            if (geom.ys[i] < leftMinY) leftMinY = geom.ys[i];
                            if (geom.ys[i] > leftMaxY) leftMaxY = geom.ys[i];
                        }
                        if (geom.xs[i] >= bnd.maxX - epsX) {
                            if (geom.ys[i] < rightMinY) rightMinY = geom.ys[i];
                            if (geom.ys[i] > rightMaxY) rightMaxY = geom.ys[i];
                        }
                    }
                    const leftSpan = leftMaxY - leftMinY;
                    const rightSpan = rightMaxY - rightMinY;
                    if (leftSpan > rightSpan) {
                        mirrorSign = -1;
                        geom = interpretTurtle(-1);
                        bnd = boundsOf(geom);
                    }
                }
                // Bounds of the triangle; these define the time and pitch
                // normalization. The shear is applied after each note has its pitch.
                const unsheared = { minX: bnd.minX, maxX: bnd.maxX, minY: bnd.minY, maxY: bnd.maxY };
                const unshearedSpanX = Math.max(1e-9, unsheared.maxX - unsheared.minX);
                const geomHeight = Math.max(1e-9, unsheared.maxY - unsheared.minY);
                // The shear parameter (seconds) comes from the S(s) symbol of the L-system.
                const shearSeconds = geom.shear;

                const xs = geom.xs;
                const ys = geom.ys;
                const vertLevels = geom.levels;
                const modVertices = geom.mods;
                const minX = unsheared.minX;
                const minY = unsheared.minY;
                const spanX = unshearedSpanX;
                const spanY = geomHeight;
                // Times (in generator units) at which the level-3 modulations fall,
                // sorted so that they can be consumed in harmony order.
                const modTimes = modVertices
                    .map(function (v) { return ((xs[v] - minX) / spanX) * tSpan; })
                    .sort(function (a, b) { return a - b; });
                // Provisional KEY span; after conform, rescale to 7 octaves + 12-TET.
                const kMin = 24;
                const kSpan = 84;
                // Orchestra sounding instruments 1–18 (see Master gk_Score_instrument),
                // except instrument 12 (Blower), which is never used. There is also no
                // Bower in this orchestra.
                // gk_Score_instrument is the sound used at the deepest recursion
                // level (default 10, FMWaterBell). Those notes are first in time and
                // the most numerous. Each shallower level steps to the next allowed
                // instrument (wrapping), so every level of recursion has a different
                // sound (up to 17 levels before any sound repeats).
                const blowerInstrument = 12;
                const allowedInstruments = [];
                for (let n = 1; n <= 18; n++) {
                    if (n !== blowerInstrument) allowedInstruments.push(n);
                }
                const instrRaw = Number(host.control_parameters_addon.gk_Score_instrument);
                const scoreInstr = Math.max(1, Math.min(18,
                    Number.isFinite(instrRaw) ? Math.round(instrRaw) : 10));
                // Index of the first allowed instrument >= the requested one.
                let startIndex = 0;
                for (let n = 0; n < allowedInstruments.length; n++) {
                    if (allowedInstruments[n] >= scoreInstr) { startIndex = n; break; }
                    startIndex = n;
                }
                function instrumentForLevel(level) {
                    return allowedInstruments[(startIndex + (iterations - level)) % allowedInstruments.length];
                }
                const nVerts = xs.length;

                // Sevenths for sounding harmony; triad (same root/degree) for modulation choice.
                const chordVoices = 4;
                const modulationVoices = 3;
                let initialScale = PLSystem.c_major_scale();
                let initialChord = PLSystem.chord_at_scale_degree(initialScale, 1, chordVoices);
                let turtle = PLSystem.prepare_chordl_turtle(
                    new PLSystem.Turtle(new CsoundAC.Event(), initialChord, initialScale));
                turtle.degree = 1;
                turtle.rangeSize = 84;
                turtle.pitv = lsys.pitv;
                lsys.set_turtle(turtle);

                // Key state for the level-3 modulations: each modulation moves the
                // tonic down a minor third (three semitones) and flips the mode
                // (major -> minor -> major ...),
                // e.g. C major -> A minor -> F# major -> D# minor -> B major ...
                const pcNames = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'];
                let modRoot = 0;
                let modMinor = false;
                let modCount = 0;
                function nextThirdLowerScale() {
                    // Go down a third, and alternate between major and minor.
                    // Build the scale from pitch classes. The named Scale constructor
                    // looks the name up and can spin forever revoicing it.
                    const interval = 3;
                    modRoot = (modRoot - interval + 12) % 12;
                    modMinor = !modMinor;
                    const template = modMinor ? PLSystem.HARMONIC_MINOR_PITCHES : PLSystem.C_MAJOR_PITCHES;
                    return PLSystem.scale_from_template(template, modRoot);
                }

                let chordSerial = 0;
                // Gentle diatonic motion (mostly neighbors / stay); large leaps rarer.
                const rootSteps = [0, 0, 1, -1, 1, -1, 4, -3];

                turtle.magnitude[1] = durFactor;
                turtle.note.setDuration(baseNoteDur);
                turtle.note.setStatus(144);
                turtle.note.setVelocity(72);
                turtle.note.setPan(0.5);
                turtle.scale = initialScale;
                turtle.chord = initialChord.clone();

                let tGen = performance.now();
                const levelNoteCounts = {};
                for (let i = 0; i < nVerts; i++) {
                    const time = ((xs[i] - minX) / spanX) * tSpan;
                    const key = kMin + ((geom.ys[i] - minY) / spanY) * kSpan;
                    const vertexLevel = vertLevels[i];
                    const vertexInstr = instrumentForLevel(vertexLevel);
                    levelNoteCounts[vertexLevel] = (levelNoteCounts[vertexLevel] || 0) + 1;
                    turtle.note.setTime(time);
                    turtle.note.setKey(key);
                    turtle.note.setDuration(baseNoteDur);
                    turtle.note.setInstrument(vertexInstr);
                    lsys.score.append_event(turtle.note.clone());
                }
                for (const lvl in levelNoteCounts) {
                    host.log(`recursion level ${lvl}: instrument ${instrumentForLevel(Number(lvl))}, ${levelNoteCounts[lvl]} notes\n`);
                }
                // Harmony must be time-ordered. The arrowhead path folds in x, so
                // writing chords during path traversal scrambled the timeline.
                const harmonyCountRaw = Number(host.control_parameters_addon.gk_Harmony_count);
                const harmonyCount = Math.max(1, Math.min(500,
                    Number.isFinite(harmonyCountRaw) ? Math.round(harmonyCountRaw) : 120));
                const harmonyPeriod = tSpan / harmonyCount;
                turtle.scale = initialScale;
                turtle.degree = 1;
                turtle.chord = initialChord.clone();
                let modPtr = 0;
                for (let h = 0; h <= harmonyCount; h++) {
                    const tHarm = Math.min(tSpan, h * harmonyPeriod);
                    turtle.note.setTime(tHarm);
                    if (h === 0) {
                        turtle.degree = 1;
                        turtle.chord = PLSystem.chord_at_scale_degree(
                            turtle.scale, 1, chordVoices);
                    } else {
                        const rootStep = rootSteps[(Math.random() * rootSteps.length) | 0];
                        turtle.degree = PLSystem.equivalent_degree(
                            turtle.scale, PLSystem.ensure_turtle_degree(turtle) + rootStep);
                        turtle.chord = PLSystem.chord_at_scale_degree(
                            turtle.scale, turtle.degree, chordVoices);
                        chordSerial += 1;
                        // Level-3 modulation: one pending modulation per harmony step.
                        if (modPtr < modTimes.length && modTimes[modPtr] <= tHarm) {
                            modPtr += 1;
                            modCount += 1;
                            let newScale = nextThirdLowerScale();
                            if (!newScale) {
                                const result = PLSystem.modulate_scale(
                                    turtle, modulationVoices, 1);
                                if (result && result.newScale != null) {
                                    newScale = result.newScale;
                                }
                            }
                            if (newScale) {
                                turtle.scale = newScale;
                                turtle.degree = 1;
                                turtle.chord = PLSystem.chord_at_scale_degree(
                                    turtle.scale, 1, chordVoices);
                            }
                            host.log(`modulation ${modCount} at t=${tHarm.toFixed(2)} to ${pcNames[modRoot]} ${modMinor ? 'minor' : 'major'}\n`);
                        }
                    }
                    lsys.insert_harmony(turtle, turtle.chord, 'Hc', chordVoices);
                }
                host.log(`level-${modulationLevel} modulation markers=${modTimes.length}, applied=${modCount}\n`);
                const scoreCount = lsys.score.size();
                host.log(`generate: ${(performance.now() - tGen).toFixed(0)}ms, ${scoreCount} notes, ${harmonyCount + 1} harmony steps (time-ordered).\n`);
                host.log(`bbox x=${spanX.toFixed(2)} y=${spanY.toFixed(2)} vertices=${nVerts}\n`);

                tGen = performance.now();
                PLSystem.fix_status(lsys.score);
                plsRescaleDimension(lsys.score, 0, true, false, 0, 0);
                // Pitch → 7 octaves (MIDI 24–108), then snap to 12-TET integers.
                plsRescaleDimension(lsys.score, 4, true, true, 24, 84);
                {
                    const nSnap = lsys.score.size();
                    for (let i = 0; i < nSnap; i++) {
                        const e = lsys.score.get(i);
                        e.setKey(Math.round(e.getKey()));
                    }
                }
                // Keep chosen instrument numbers; do not rescale channel/instr.
                plsRescaleDimension(lsys.score, 5, true, true, 60, 14);
                // 1) Multiply generated durations by gk_Duration_factor.
                {
                    const nDur = lsys.score.size();
                    for (let i = 0; i < nDur; i++) {
                        const e = lsys.score.get(i);
                        e.setDuration(e.getDuration() * durFactor);
                    }
                }
                // 2) Fit the unsheared timeline to gk_Score_duration. The shear
                // that follows extends higher pitches past this duration.
                if (typeof lsys.score.setDurationFromZero === 'function') {
                    lsys.score.setDurationFromZero(scoreDuration);
                } else {
                    lsys.score.setDuration(scoreDuration);
                }
                // 3) Conform to harmony, then tie overlapping notes.
                lsys.score.conformToChords(false, true);
                const notesBeforeTie = lsys.score.size();
                lsys.score.tieOverlappingNotes(true);
                const notesAfterTie = lsys.score.size();
                // 4) Interpret the shear operator S(s). Translation in time is a
                // function of the note pitch: higher pitches are pushed farther
                // forward. The lowest pitch keeps its time; the highest pitch is
                // extended by shearSeconds. Time is not rescaled afterward, so
                // that extension remains in the performed score.
                {
                    const nShear = lsys.score.size();
                    let pitchMin = Infinity;
                    let pitchMax = -Infinity;
                    for (let i = 0; i < nShear; i++) {
                        const e = lsys.score.get(i);
                        if (!e.isNote()) continue;
                        const key = e.getKey();
                        if (key < pitchMin) pitchMin = key;
                        if (key > pitchMax) pitchMax = key;
                    }
                    const pitchSpan = Math.max(1e-9, pitchMax - pitchMin);
                    for (let i = 0; i < nShear; i++) {
                        const e = lsys.score.get(i);
                        if (!e.isNote()) continue;
                        const forward = shearSeconds * (e.getKey() - pitchMin) / pitchSpan;
                        e.setTime(e.getTime() + forward);
                    }
                    lsys.score.sort();
                    host.log(`L-system shear: pitch ${pitchMin} stays, pitch ${pitchMax} extended by ${shearSeconds}s\n`);
                }
                host.log(`post-process: ${(performance.now() - tGen).toFixed(0)}ms, baseDur=${baseNoteDur}, gk_Duration_factor=${durFactor}, tie ${notesBeforeTie}->${notesAfterTie}.\n`);

                const scoreForDraw = lsys.score;
                const drawCount = scoreForDraw.size();
                let kLo = Infinity, kHi = -Infinity, tLo = Infinity, tHi = -Infinity;
                for (let i = 0; i < drawCount; i++) {
                    const e = scoreForDraw.get(i);
                    const k = e.getKey(), t = e.getTime();
                    if (k < kLo) kLo = k;
                    if (k > kHi) kHi = k;
                    if (t < tLo) tLo = t;
                    if (t > tHi) tHi = t;
                }
                host.log(`span time=[${tLo.toFixed(2)}, ${tHi.toFixed(2)}] key=[${kLo.toFixed(2)}, ${kHi.toFixed(2)}]\n`);

                // Score view / dat.gui are updated by Play after this returns,
                // before Csound starts — do not auto-show or auto-play here.
                dbg('score_generator_function_addon OK notes=' + drawCount);
                return lsys.score;
            } catch (err) {
                dbg('score_generator_function_addon error: ' + (err.stack || err.message || err));
                host.log(`score_generator_function_addon error: ${err.message}\n`);
                console.error(err);
                alert(err.message);
            }
        }
</CsMeta>
<CsMeta cloud7-prompt>
At level 3 of recursion, modulate to the next key one third lower, alternating between major and minor. Use different sounds at each level of recursion by varying the instrument. Use FMWaterBell, but don't use Blower or Bower. Equalize the loudness of the voices. Rescale loudness so maximum is -6 dB. Use a global shear transformation that extends the highest pitch in time: push higher pitches farther forward in time, by 3 seconds at the highest pitch relative to the lowest pitch, without altering the pitches. Implement this shear in the parametric L-system rules by making the translation in time a function of the pitch.
</CsMeta>
<CsLicense>
        <div>
            <h1 style="font-size: 15px;">cloud5-example-parametric-lindenmayer (Sierpinski, SeidelHarmOsc)</h1>
            <h2 style="font-size: 13px">Michael Gogins<br>
                July 2026</h2>

            <a rel="license" href="http://creativecommons.org/licenses/by-nc-sa/3.0/"><img
                alt="Creative Commons License" style="border-width:0;" src="cc-by-nc-sa.png" /></a>

            <p>This work is licensed under a <a rel="license"
                href="http://creativecommons.org/licenses/by-nc-sa/3.0/">Creative Commons
                Attribution-NonCommercial-ShareAlike 3.0 Unported License.</a>

            <p> Parametric Lindenmayer / Sierpinski score generator with a native
                Csound orchestra (SeidelHarmOsc, reverbsc; no VST3).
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
i 10 1.482353 10.53201 67 60 0 0.5 0 0 0 1 
i 11 1.643257 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 1.965065 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 2.286874 1.682285 67 60 0 0.5 0 0 0 1 
i 14 2.608682 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 3.252299 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 3.468225 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 3.825327 6.187601 65 60 0 0.5 0 0 0 1 
i 11 3.825327 6.187601 65 60 0 0.5 0 0 0 1 
i 13 3.825327 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 3.825327 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 3.895915 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 4.217724 1.682285 67 60 0 0.5 0 0 0 1 
i 13 4.468944 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 4.539532 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 5.11256 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 5.11256 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 5.183148 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 5.756177 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 5.826765 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 6.148573 5.865793 67 60 0 0.5 0 0 0 1 
i 13 6.399793 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 6.399793 0.3950519 65 60 0 0.5 0 0 0 1 
i 16 6.399793 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 6.470382 0.3950519 67 60 0 0.5 0 0 0 1 
i 16 6.470382 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 7.04341 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 7.113998 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 7.687027 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 7.687027 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 7.757615 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 7.757615 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 8.330643 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 8.401232 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 8.97426 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 8.97426 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 8.97426 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 9.044848 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 9.044848 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 9.044848 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 9.617876 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 9.688465 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 9.743487 2.164998 64 60 0 0.5 0 0 0 1 
i 11 9.904391 2.004093 64 60 0 0.5 0 0 0 1 
i 13 10.2262 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 10.2262 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 10.33208 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 10.33208 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 10.86982 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 10.9757 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 11.12104 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 11.27778 1.199573 71 60 0 0.5 0 0 0 1 
i 11 11.43868 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 11.44284 1.843189 62 60 0 0.5 0 0 0 1 
i 17 11.44284 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 11.51343 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 11.51343 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 11.51343 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 11.61931 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 11.61931 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 11.61931 0.3950519 67 60 0 0.5 0 0 0 1 
i 17 11.76049 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 11.76465 1.682285 62 60 0 0.5 0 0 0 1 
i 10 12.03144 1.521381 65 60 0 0.5 0 0 0 1 
i 11 12.0823 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 12.08646 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 12.17262 7.31393 69 60 0 0.5 0 0 0 1 
i 11 12.33352 1.360477 69 60 0 0.5 0 0 0 1 
i 13 12.33352 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 12.51415 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 12.73008 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 12.83596 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 12.97714 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 12.97714 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 13.15777 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 13.28338 2.486806 64 60 0 0.5 0 0 0 1 
i 10 13.38926 2.486806 67 60 0 0.5 0 0 0 1 
i 11 13.44428 2.325902 64 60 0 0.5 0 0 0 1 
i 13 13.44428 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 13.55016 1.360477 67 60 0 0.5 0 0 0 1 
i 13 13.55016 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 13.62075 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 13.94256 5.543985 69 60 0 0.5 0 0 0 1 
i 13 14.0879 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 14.0879 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 14.0879 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 14.19378 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 14.26437 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 14.26437 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 14.73152 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 14.8374 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 14.90799 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 15.15921 0.7168602 67 60 0 0.5 0 0 0 1 
i 13 15.37513 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 15.37513 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 15.46545 1.360477 62 60 0 0.5 0 0 0 1 
i 14 15.48101 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 15.5516 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 15.5516 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 15.57133 3.774039 65 60 0 0.5 0 0 0 1 
i 11 15.62635 1.038668 62 60 0 0.5 0 0 0 1 
i 11 15.73223 1.038668 65 60 0 0.5 0 0 0 1 
i 13 15.94816 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 16.05404 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 16.19522 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 16.66237 5.543985 64 60 0 0.5 0 0 0 1 
i 11 16.66237 0.7168602 64 60 0 0.5 0 0 0 1 
i 13 16.66237 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 16.66237 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 16.66237 0.3950519 64 60 0 0.5 0 0 0 1 
i 16 16.69766 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 16.83884 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 16.83884 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 16.83884 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 16.83884 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 17.01947 1.682285 65 60 0 0.5 0 0 0 1 
i 13 17.30598 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 17.34128 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 17.48245 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 17.62779 4.57856 64 60 0 0.5 0 0 0 1 
i 14 17.9496 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 17.98489 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 18.12607 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 18.12607 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 18.59321 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 18.62851 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 18.76969 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 18.95032 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 19.00534 2.64771 62 60 0 0.5 0 0 0 1 
i 11 19.16624 2.325902 62 60 0 0.5 0 0 0 1 
i 13 19.16624 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 19.16624 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 19.18181 2.64771 67 60 0 0.5 0 0 0 1 
i 13 19.23683 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 19.23683 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 19.23683 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 19.32299 2.64771 71 60 0 0.5 0 0 0 1 
i 11 19.34271 2.325902 67 60 0 0.5 0 0 0 1 
i 13 19.34271 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 19.34271 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 19.34271 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 19.48389 2.325902 71 60 0 0.5 0 0 0 1 
i 13 19.48389 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 19.48389 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 19.80986 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 19.88045 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 19.98633 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 20.12751 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 20.45348 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 20.45348 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 20.52406 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 20.52406 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 20.62995 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 20.62995 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 20.77112 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 20.77112 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 21.09709 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 21.16768 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 21.27356 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 21.34831 1.360477 60 60 0 0.5 0 0 0 1 
i 11 21.34831 1.360477 60 60 0 0.5 0 0 0 1 
i 13 21.41474 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 21.52478 0.7168602 65 60 0 0.5 0 0 0 1 
i 11 21.52478 0.7168602 65 60 0 0.5 0 0 0 1 
i 10 21.66596 1.360477 69 60 0 0.5 0 0 0 1 
i 11 21.66596 1.360477 69 60 0 0.5 0 0 0 1 
i 14 21.67012 0.3950519 60 60 0 0.5 0 0 0 1 
i 18 21.67012 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 21.8113 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 21.8113 0.3950519 64 60 0 0.5 0 0 0 1 
i 16 21.8113 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 21.84659 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 21.84659 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 21.84659 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 21.98777 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 21.98777 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 21.98777 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 21.98777 0.3950519 69 60 0 0.5 0 0 0 1 
i 18 21.98777 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 22.31374 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 22.54523 1.360477 62 60 0 0.5 0 0 0 1 
i 13 22.63139 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 22.70613 1.038668 62 60 0 0.5 0 0 0 1 
i 10 22.86288 1.360477 71 60 0 0.5 0 0 0 1 
i 10 22.96876 1.360477 74 60 0 0.5 0 0 0 1 
i 11 23.02378 1.038668 71 60 0 0.5 0 0 0 1 
i 13 23.02794 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 23.02794 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 23.12966 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 23.34559 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 23.45147 0.3950519 74 60 0 0.5 0 0 0 1 
i 10 23.60097 3.613135 60 60 0 0.5 0 0 0 1 
i 11 23.60097 3.613135 60 60 0 0.5 0 0 0 1 
i 13 23.60097 0.3950519 60 60 0 0.5 0 0 0 1 
i 11 23.77328 0.3950519 74 60 0 0.5 0 0 0 1 
i 10 23.91862 1.521381 69 60 0 0.5 0 0 0 1 
i 13 23.91862 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 24.0245 3.774039 72 60 0 0.5 0 0 0 1 
i 11 24.0245 1.360477 72 60 0 0.5 0 0 0 1 
i 13 24.0245 0.3950519 72 60 0 0.5 0 0 0 1 
i 11 24.24043 1.038668 69 60 0 0.5 0 0 0 1 
i 13 24.24459 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 24.24459 0.3950519 60 60 0 0.5 0 0 0 1 
i 15 24.24459 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 24.56224 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 24.56224 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 24.63698 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 24.66812 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 24.79789 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 24.8882 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 25.02938 2.486806 64 60 0 0.5 0 0 0 1 
i 10 25.27644 3.774039 71 60 0 0.5 0 0 0 1 
i 11 25.27644 2.64771 71 60 0 0.5 0 0 0 1 
i 13 25.27644 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 25.31173 0.3950519 72 60 0 0.5 0 0 0 1 
i 11 25.35119 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 25.53182 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 25.53182 0.3950519 60 60 0 0.5 0 0 0 1 
i 11 25.63354 2.004093 72 60 0 0.5 0 0 0 1 
i 14 25.673 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 25.92006 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 25.92006 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 25.95535 0.3950519 72 60 0 0.5 0 0 0 1 
i 11 25.99481 1.360477 64 60 0 0.5 0 0 0 1 
i 13 26.17544 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 26.31661 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 26.56367 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 26.59897 0.3950519 72 60 0 0.5 0 0 0 1 
i 16 26.78376 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 26.81905 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 26.81905 0.3950519 60 60 0 0.5 0 0 0 1 
i 15 26.81905 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 26.94466 1.682285 59 60 0 0.5 0 0 0 1 
i 13 26.96023 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 27.20729 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 27.20729 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 27.20729 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 27.21145 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 27.24258 0.3950519 72 60 0 0.5 0 0 0 1 
i 16 27.24258 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 27.37236 1.360477 62 60 0 0.5 0 0 0 1 
i 11 27.42738 1.038668 59 60 0 0.5 0 0 0 1 
i 13 27.42738 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 27.53326 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 27.63498 1.521381 74 60 0 0.5 0 0 0 1 
i 11 27.63498 1.360477 74 60 0 0.5 0 0 0 1 
i 13 27.85091 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 27.85507 0.7168602 62 60 0 0.5 0 0 0 1 
i 13 27.95679 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 28.07099 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 28.17271 0.7168602 71 60 0 0.5 0 0 0 1 
i 14 28.17688 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 28.32221 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 28.4281 1.360477 60 60 0 0.5 0 0 0 1 
i 11 28.4281 1.360477 60 60 0 0.5 0 0 0 1 
i 10 28.48312 1.199573 57 60 0 0.5 0 0 0 1 
i 14 28.49452 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 28.56927 1.360477 64 60 0 0.5 0 0 0 1 
i 11 28.56927 1.360477 64 60 0 0.5 0 0 0 1 
i 13 28.60041 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 28.60041 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 28.64402 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 28.74574 1.360477 69 60 0 0.5 0 0 0 1 
i 11 28.74574 1.360477 69 60 0 0.5 0 0 0 1 
i 13 28.7499 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 28.85163 1.360477 72 60 0 0.5 0 0 0 1 
i 11 28.85163 1.360477 72 60 0 0.5 0 0 0 1 
i 13 28.89108 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 28.96583 0.7168602 57 60 0 0.5 0 0 0 1 
i 13 29.06755 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 29.17343 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 29.28764 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 29.28764 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 29.39352 0.3950519 60 60 0 0.5 0 0 0 1 
i 15 29.39352 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 29.51913 2.486806 59 60 0 0.5 0 0 0 1 
i 13 29.5347 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 29.5347 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 29.62501 6.026697 62 60 0 0.5 0 0 0 1 
i 11 29.68004 2.325902 59 60 0 0.5 0 0 0 1 
i 13 29.71117 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 29.71117 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 29.78592 4.256752 62 60 0 0.5 0 0 0 1 
i 13 29.81705 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 29.81705 0.3950519 72 60 0 0.5 0 0 0 1 
i 15 29.81705 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 29.94266 2.486806 71 60 0 0.5 0 0 0 1 
i 13 30.00184 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 30.04854 6.026697 74 60 0 0.5 0 0 0 1 
i 11 30.10356 2.325902 71 60 0 0.5 0 0 0 1 
i 13 30.10773 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 30.20945 2.969518 74 60 0 0.5 0 0 0 1 
i 13 30.42537 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 30.53126 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 30.64546 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 30.64546 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 30.75134 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 30.75134 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 31.06899 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 31.06899 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 31.17487 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 31.17487 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 31.28908 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 31.39496 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 31.7012 1.521381 57 60 0 0.5 0 0 0 1 
i 13 31.71261 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 31.80708 0.555956 60 60 0 0.5 0 0 0 1 
i 13 31.81849 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 31.8621 0.7168602 57 60 0 0.5 0 0 0 1 
i 13 31.8621 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 31.8621 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 31.8621 0.3950519 57 60 0 0.5 0 0 0 1 
i 11 31.96799 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 31.96799 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 31.96799 0.3950519 60 60 0 0.5 0 0 0 1 
i 16 31.96799 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 32.03858 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 32.03858 0.3950519 62 60 0 0.5 0 0 0 1 
i 17 32.03858 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 32.12473 1.521381 69 60 0 0.5 0 0 0 1 
i 10 32.23061 0.555956 72 60 0 0.5 0 0 0 1 
i 11 32.28563 1.360477 69 60 0 0.5 0 0 0 1 
i 13 32.28563 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 32.28563 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 32.28563 0.3950519 69 60 0 0.5 0 0 0 1 
i 17 32.28563 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 32.39152 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 32.39152 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 32.39152 0.3950519 72 60 0 0.5 0 0 0 1 
i 15 32.39152 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 32.4621 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 32.50572 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 32.62717 0.7168602 65 60 0 0.5 0 0 0 1 
i 13 32.68219 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 32.82753 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 32.92925 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 33.05902 1.360477 59 60 0 0.5 0 0 0 1 
i 13 33.10572 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 33.10988 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 33.21993 1.038668 59 60 0 0.5 0 0 0 1 
i 14 33.21993 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 33.23549 1.360477 64 60 0 0.5 0 0 0 1 
i 13 33.32581 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 33.34138 1.360477 67 60 0 0.5 0 0 0 1 
i 14 33.3964 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 33.42753 2.64771 74 60 0 0.5 0 0 0 1 
i 10 33.48255 1.360477 71 60 0 0.5 0 0 0 1 
i 14 33.50228 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 33.64346 0.7168602 71 60 0 0.5 0 0 0 1 
i 13 33.64346 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 33.71821 0.7168602 64 60 0 0.5 0 0 0 1 
i 14 33.74934 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 33.82409 0.7168602 67 60 0 0.5 0 0 0 1 
i 13 33.86354 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 33.96943 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 34.04001 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 34.11476 1.360477 57 60 0 0.5 0 0 0 1 
i 11 34.11476 1.360477 57 60 0 0.5 0 0 0 1 
i 13 34.1459 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 34.28707 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 34.29123 1.360477 62 60 0 0.5 0 0 0 1 
i 13 34.39295 0.3950519 74 60 0 0.5 0 0 0 1 
i 10 34.39712 1.360477 65 60 0 0.5 0 0 0 1 
i 11 34.39712 1.038668 65 60 0 0.5 0 0 0 1 
i 13 34.43657 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 34.43657 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 34.53829 1.360477 69 60 0 0.5 0 0 0 1 
i 11 34.53829 1.360477 69 60 0 0.5 0 0 0 1 
i 14 34.61304 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 34.61304 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 34.64417 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 34.71892 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 34.80508 2.486806 72 60 0 0.5 0 0 0 1 
i 13 34.8601 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 34.8601 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 34.8601 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 34.96598 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 35.03657 0.3950519 74 60 0 0.5 0 0 0 1 
i 15 35.03657 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 35.08019 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 35.25666 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 35.28779 1.682285 72 60 0 0.5 0 0 0 1 
i 10 35.31168 2.64771 59 60 0 0.5 0 0 0 1 
i 13 35.36254 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 35.47258 2.325902 59 60 0 0.5 0 0 0 1 
i 10 35.48815 1.521381 64 60 0 0.5 0 0 0 1 
i 13 35.50372 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 35.59403 2.64771 67 60 0 0.5 0 0 0 1 
i 13 35.6096 0.3950519 72 60 0 0.5 0 0 0 1 
i 11 35.64906 1.360477 64 60 0 0.5 0 0 0 1 
i 13 35.68019 0.3950519 74 60 0 0.5 0 0 0 1 
i 10 35.73521 2.64771 71 60 0 0.5 0 0 0 1 
i 11 35.75494 2.325902 67 60 0 0.5 0 0 0 1 
i 13 35.79439 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 35.79439 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 35.89611 2.325902 71 60 0 0.5 0 0 0 1 
i 10 35.91168 1.521381 76 60 0 0.5 0 0 0 1 
i 13 35.97086 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 35.97086 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 36.07258 1.360477 76 60 0 0.5 0 0 0 1 
i 14 36.07675 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 36.21792 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 36.21792 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 36.25322 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 36.39439 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 36.39439 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 36.43801 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 36.61448 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 36.7048 3.774039 62 60 0 0.5 0 0 0 1 
i 13 36.72036 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 36.81068 3.774039 65 60 0 0.5 0 0 0 1 
i 13 36.86154 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 36.8657 1.038668 62 60 0 0.5 0 0 0 1 
i 13 36.89683 0.3950519 72 60 0 0.5 0 0 0 1 
i 11 36.97158 3.613135 65 60 0 0.5 0 0 0 1 
i 13 37.03801 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 37.08163 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 37.08163 0.3950519 59 60 0 0.5 0 0 0 1 
i 16 37.08163 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 37.12833 3.774039 74 60 0 0.5 0 0 0 1 
i 13 37.18751 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 37.18751 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 37.18751 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 37.28923 2.325902 74 60 0 0.5 0 0 0 1 
i 13 37.29339 0.3950519 65 60 0 0.5 0 0 0 1 
i 16 37.29339 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 37.36398 0.3950519 67 60 0 0.5 0 0 0 1 
i 16 37.36398 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 37.50516 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 37.50516 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 37.50516 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 37.61104 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 37.61104 0.3950519 74 60 0 0.5 0 0 0 1 
i 16 37.61104 0.3950519 74 60 0 0.5 0 0 0 1 
i 10 37.65465 4.900368 57 60 0 0.5 0 0 0 1 
i 11 37.65465 4.900368 57 60 0 0.5 0 0 0 1 
i 13 37.65465 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 37.76054 4.900368 60 60 0 0.5 0 0 0 1 
i 13 37.83112 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 37.93701 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 38.07818 4.900368 69 60 0 0.5 0 0 0 1 
i 11 38.07818 4.900368 69 60 0 0.5 0 0 0 1 
i 13 38.07818 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 38.08235 0.3950519 60 60 0 0.5 0 0 0 1 
i 11 38.15293 2.325902 62 60 0 0.5 0 0 0 1 
i 10 38.18407 4.900368 72 60 0 0.5 0 0 0 1 
i 11 38.18407 4.900368 72 60 0 0.5 0 0 0 1 
i 13 38.18407 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 38.25465 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 38.29827 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 38.29827 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 38.40415 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 38.47474 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 38.58062 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 38.58062 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 38.7218 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 38.7218 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 38.72596 3.934943 60 60 0 0.5 0 0 0 1 
i 13 38.82768 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 38.82768 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 38.89827 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 38.94189 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 39.00415 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 39.04777 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 39.11836 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 39.16506 1.682285 77 60 0 0.5 0 0 0 1 
i 13 39.22424 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 39.36542 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 39.4713 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 39.54189 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 39.5855 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 39.5855 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 39.5855 0.3950519 57 60 0 0.5 0 0 0 1 
i 11 39.64777 1.360477 77 60 0 0.5 0 0 0 1 
i 13 39.64777 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 39.69139 0.3950519 60 60 0 0.5 0 0 0 1 
i 15 39.69139 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 39.76197 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 39.76197 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 39.8637 1.038668 74 60 0 0.5 0 0 0 1 
i 13 39.86786 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 39.86786 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 39.86786 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 39.99763 2.486806 55 60 0 0.5 0 0 0 1 
i 13 40.00903 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 40.00903 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 40.00903 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 40.11492 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 40.11492 0.3950519 72 60 0 0.5 0 0 0 1 
i 15 40.11492 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 40.15853 0.3950519 55 60 0 0.5 0 0 0 1 
i 14 40.1855 0.3950519 74 60 0 0.5 0 0 0 1 
i 15 40.1855 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 40.22912 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 40.29139 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 40.31528 2.486806 64 60 0 0.5 0 0 0 1 
i 13 40.335 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 40.42116 2.486806 67 60 0 0.5 0 0 0 1 
i 11 40.47618 2.325902 64 60 0 0.5 0 0 0 1 
i 13 40.47618 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 40.48034 2.004093 55 60 0 0.5 0 0 0 1 
i 11 40.58206 2.325902 67 60 0 0.5 0 0 0 1 
i 13 40.58206 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 40.65265 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 40.7388 3.774039 76 60 0 0.5 0 0 0 1 
i 13 40.75853 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 40.80215 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 40.87274 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 40.87274 0.3950519 57 60 0 0.5 0 0 0 1 
i 11 40.89971 3.613135 76 60 0 0.5 0 0 0 1 
i 13 40.89971 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 40.97862 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 40.97862 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 41.1198 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 41.1198 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 41.22568 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 41.22568 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 41.29627 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 41.29627 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 41.40215 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 41.40215 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 41.44577 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 41.51635 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 41.54333 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 41.54333 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 41.62224 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 41.76341 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 41.8693 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 41.93988 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 42.04577 0.3950519 72 60 0 0.5 0 0 0 1 
i 1 42.08938 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 42.08938 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 42.15997 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 42.15997 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 42.15997 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 42.18694 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 42.26585 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 42.26585 0.3950519 60 60 0 0.5 0 0 0 1 
i 17 42.26585 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 42.28558 1.521381 56 60 0 0.5 0 0 0 1 
i 13 42.40703 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 42.40703 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 42.40703 0.3950519 64 60 0 0.5 0 0 0 1 
i 16 42.40703 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 42.44648 1.360477 56 60 0 0.5 0 0 0 1 
i 13 42.51291 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 42.51291 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 42.51291 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 42.5835 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 42.5835 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 42.5835 0.3950519 69 60 0 0.5 0 0 0 1 
i 17 42.5835 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 42.68938 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 42.68938 0.3950519 72 60 0 0.5 0 0 0 1 
i 15 42.68938 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 42.76829 0.3950519 56 60 0 0.5 0 0 0 1 
i 1 42.83056 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 42.83056 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 42.83056 0.3950519 76 60 0 0.5 0 0 0 1 
i 15 42.83056 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 43.41191 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 43.41191 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 43.47418 0.3950519 76 60 0 0.5 0 0 0 1 
i 10 43.50223 4.900368 54 60 0 0.5 0 0 0 1 
i 10 43.6434 4.900368 58 60 0 0.5 0 0 0 1 
i 11 43.66313 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 43.80431 1.682285 58 60 0 0.5 0 0 0 1 
i 13 43.98494 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 44.11779 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 44.11779 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 44.12611 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 44.30675 3.613135 54 60 0 0.5 0 0 0 1 
i 10 44.31399 6.026697 77 60 0 0.5 0 0 0 1 
i 11 44.47489 5.865793 77 60 0 0.5 0 0 0 1 
i 15 44.62855 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 44.76973 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 44.76973 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 44.7967 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 45.27217 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 45.41335 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 45.44032 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 45.44032 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 45.44032 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 45.73516 2.64771 58 60 0 0.5 0 0 0 1 
i 13 45.91579 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 45.91579 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 46.05696 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 46.08394 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 46.5594 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 46.70058 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 46.72755 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 46.72755 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 46.76285 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 46.92375 2.325902 78 60 0 0.5 0 0 0 1 
i 13 47.20302 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 47.20302 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 47.3442 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 47.3442 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 47.3442 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 47.37117 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 47.40646 1.360477 78 60 0 0.5 0 0 0 1 
i 13 47.40646 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 47.84664 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 47.98781 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 48.01479 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 48.01479 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 48.01479 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 48.01479 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 48.05008 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 48.13315 1.360477 53 60 0 0.5 0 0 0 1 
i 11 48.13315 1.360477 53 60 0 0.5 0 0 0 1 
i 10 48.23903 1.360477 56 60 0 0.5 0 0 0 1 
i 11 48.23903 1.360477 56 60 0 0.5 0 0 0 1 
i 14 48.45496 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 48.56084 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 48.56084 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 48.6584 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 48.6937 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 48.90962 4.739464 75 60 0 0.5 0 0 0 1 
i 11 48.90962 4.900368 75 60 0 0.5 0 0 0 1 
i 13 49.09858 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 49.20446 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 49.23143 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 49.23143 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 49.29478 2.64771 54 60 0 0.5 0 0 0 1 
i 14 49.30202 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 49.43595 2.64771 58 60 0 0.5 0 0 0 1 
i 11 49.45568 2.325902 54 60 0 0.5 0 0 0 1 
i 11 49.59686 2.325902 58 60 0 0.5 0 0 0 1 
i 13 49.77749 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 49.77749 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 49.87505 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 49.91866 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 49.91866 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 49.91866 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 49.94564 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 50.14183 2.64771 78 60 0 0.5 0 0 0 1 
i 11 50.30274 2.325902 78 60 0 0.5 0 0 0 1 
i 13 50.4211 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 50.51866 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 50.51866 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 50.51866 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 50.56228 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 50.62455 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 50.62455 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 50.76988 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 50.93079 1.682285 73 60 0 0.5 0 0 0 1 
i 13 51.06472 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 51.06472 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 51.16228 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 51.2059 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 51.2059 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 51.26816 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 51.4135 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 51.67304 2.486806 53 60 0 0.5 0 0 0 1 
i 11 51.67304 2.325902 53 60 0 0.5 0 0 0 1 
i 13 51.67304 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 51.73531 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 51.77893 1.038668 56 60 0 0.5 0 0 0 1 
i 11 51.77893 1.038668 56 60 0 0.5 0 0 0 1 
i 13 51.77893 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 51.8059 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 51.8059 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 51.88481 1.199573 59 60 0 0.5 0 0 0 1 
i 11 51.88481 1.360477 59 60 0 0.5 0 0 0 1 
i 13 51.88481 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 51.91178 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 51.91178 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 52.05712 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 52.31666 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 52.31666 0.3950519 53 60 0 0.5 0 0 0 1 
i 17 52.31666 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 52.42254 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 52.42254 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 52.42254 0.3950519 56 60 0 0.5 0 0 0 1 
i 16 52.42254 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 52.44951 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 52.5201 1.038668 77 60 0 0.5 0 0 0 1 
i 11 52.5201 1.038668 77 60 0 0.5 0 0 0 1 
i 13 52.5201 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 52.52842 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 52.52842 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 52.62598 1.360477 80 60 0 0.5 0 0 0 1 
i 13 52.62598 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 52.94779 1.038668 80 60 0 0.5 0 0 0 1 
i 13 52.96028 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 52.97584 1.360477 58 60 0 0.5 0 0 0 1 
i 13 53.09313 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 53.09313 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 53.09313 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 53.13675 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 53.16372 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 53.16372 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 53.16372 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 53.2696 0.3950519 80 60 0 0.5 0 0 0 1 
i 17 53.2696 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 53.45856 0.7168602 58 60 0 0.5 0 0 0 1 
i 10 53.50525 1.360477 73 60 0 0.5 0 0 0 1 
i 13 53.60389 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 53.60389 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 53.66616 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 53.68173 2.64771 78 60 0 0.5 0 0 0 1 
i 14 53.78036 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 53.84263 1.360477 78 60 0 0.5 0 0 0 1 
i 13 53.84263 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 53.961 1.521381 54 60 0 0.5 0 0 0 1 
i 11 53.961 1.360477 54 60 0 0.5 0 0 0 1 
i 11 53.98797 0.7168602 73 60 0 0.5 0 0 0 1 
i 10 54.01602 1.360477 51 60 0 0.5 0 0 0 1 
i 10 54.13747 1.521381 59 60 0 0.5 0 0 0 1 
i 11 54.13747 1.360477 59 60 0 0.5 0 0 0 1 
i 13 54.17692 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 54.2828 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 54.30978 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 54.45927 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 54.48625 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 54.49873 0.7168602 51 60 0 0.5 0 0 0 1 
i 14 54.62742 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 54.70217 1.521381 75 60 0 0.5 0 0 0 1 
i 11 54.70217 1.360477 75 60 0 0.5 0 0 0 1 
i 10 54.78833 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 54.87864 5.061272 80 60 0 0.5 0 0 0 1 
i 13 54.92642 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 54.92642 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 54.92642 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 55.02398 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 55.10289 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 55.10289 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 55.12986 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 55.15791 3.934943 56 60 0 0.5 0 0 0 1 
i 11 55.20045 4.57856 80 60 0 0.5 0 0 0 1 
i 13 55.20045 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 55.21293 4.900368 53 60 0 0.5 0 0 0 1 
i 11 55.21293 2.969518 53 60 0 0.5 0 0 0 1 
i 10 55.38941 1.360477 58 60 0 0.5 0 0 0 1 
i 11 55.38941 1.360477 58 60 0 0.5 0 0 0 1 
i 11 55.45167 0.7168602 78 60 0 0.5 0 0 0 1 
i 13 55.53474 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 55.64063 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 55.6676 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 55.6676 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 55.71121 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 55.77348 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 55.77348 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 55.84407 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 55.91882 1.360477 73 60 0 0.5 0 0 0 1 
i 11 55.91882 1.360477 73 60 0 0.5 0 0 0 1 
i 11 55.96243 1.038668 56 60 0 0.5 0 0 0 1 
i 10 56.05999 4.900368 77 60 0 0.5 0 0 0 1 
i 11 56.05999 2.969518 77 60 0 0.5 0 0 0 1 
i 13 56.17836 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 56.17836 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 56.24063 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 56.26868 2.64771 51 60 0 0.5 0 0 0 1 
i 13 56.35483 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 56.35483 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 56.3818 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 56.42958 2.325902 51 60 0 0.5 0 0 0 1 
i 13 56.48768 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 56.55103 2.64771 59 60 0 0.5 0 0 0 1 
i 11 56.71193 1.360477 59 60 0 0.5 0 0 0 1 
i 13 56.75139 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 56.82198 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 56.88424 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 56.88424 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 56.92786 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 57.02542 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 57.02542 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 57.03374 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 57.11573 2.64771 75 60 0 0.5 0 0 0 1 
i 13 57.1313 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 57.1313 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 57.24967 1.682285 56 60 0 0.5 0 0 0 1 
i 11 57.27664 2.325902 75 60 0 0.5 0 0 0 1 
i 13 57.395 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 57.395 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 57.46559 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 57.46559 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 57.46559 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 57.57148 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 57.59845 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 57.66904 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 57.67736 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 57.67736 0.3950519 59 60 0 0.5 0 0 0 1 
i 16 57.67736 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 57.77492 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 58.03862 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 58.10921 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 58.14034 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 58.21509 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 58.24206 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 58.24206 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 58.24206 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 58.30125 1.038668 63 60 0 0.5 0 0 0 1 
i 13 58.31265 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 58.32097 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 58.32097 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 58.41853 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 58.41853 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 58.41853 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 58.41853 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 58.43102 1.682285 53 60 0 0.5 0 0 0 1 
i 13 58.75283 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 58.75283 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 58.78396 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 58.78812 3.613135 54 60 0 0.5 0 0 0 1 
i 11 58.78812 3.613135 54 60 0 0.5 0 0 0 1 
i 14 58.78812 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 58.88568 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 58.9293 1.360477 58 60 0 0.5 0 0 0 1 
i 11 58.9293 1.360477 58 60 0 0.5 0 0 0 1 
i 13 58.9293 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 58.9293 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 58.95627 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 59.03518 1.360477 61 60 0 0.5 0 0 0 1 
i 14 59.03518 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 59.06215 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 59.27808 1.682285 77 60 0 0.5 0 0 0 1 
i 11 59.35699 1.038668 61 60 0 0.5 0 0 0 1 
i 13 59.39644 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 59.43174 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 59.45871 1.360477 73 60 0 0.5 0 0 0 1 
i 11 59.45871 1.360477 73 60 0 0.5 0 0 0 1 
i 13 59.45871 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 59.45871 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 59.57291 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 59.59988 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 59.59988 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 59.63518 3.613135 78 60 0 0.5 0 0 0 1 
i 11 59.63518 3.613135 78 60 0 0.5 0 0 0 1 
i 14 59.63518 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 59.6788 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 59.77636 1.360477 82 60 0 0.5 0 0 0 1 
i 11 59.77636 1.360477 82 60 0 0.5 0 0 0 1 
i 13 59.77636 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 59.77636 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 59.80857 4.900368 51 60 0 0.5 0 0 0 1 
i 11 59.96947 3.291327 51 60 0 0.5 0 0 0 1 
i 13 59.96947 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 59.96947 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 59.96947 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 59.98504 1.360477 56 60 0 0.5 0 0 0 1 
i 13 60.07535 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 60.07535 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 60.09092 1.360477 59 60 0 0.5 0 0 0 1 
i 13 60.10233 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 60.14594 0.7168602 56 60 0 0.5 0 0 0 1 
i 13 60.14594 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 60.14594 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 60.2321 1.360477 63 60 0 0.5 0 0 0 1 
i 13 60.2435 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 60.25182 1.038668 59 60 0 0.5 0 0 0 1 
i 14 60.25182 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 60.25182 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 60.2788 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 60.393 0.7168602 63 60 0 0.5 0 0 0 1 
i 13 60.393 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 60.41997 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 60.61309 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 60.65563 3.130422 75 60 0 0.5 0 0 0 1 
i 13 60.71897 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 60.78956 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 60.81653 2.969518 75 60 0 0.5 0 0 0 1 
i 13 60.81653 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 60.81653 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 60.81653 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 60.8321 1.360477 80 60 0 0.5 0 0 0 1 
i 13 60.89544 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 60.92241 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 60.92241 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 60.993 1.038668 80 60 0 0.5 0 0 0 1 
i 13 60.993 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 60.993 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 60.993 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 61.03662 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 61.18195 1.360477 58 60 0 0.5 0 0 0 1 
i 11 61.18195 1.360477 58 60 0 0.5 0 0 0 1 
i 13 61.2567 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 61.2567 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 61.28784 1.360477 61 60 0 0.5 0 0 0 1 
i 11 61.28784 1.360477 61 60 0 0.5 0 0 0 1 
i 13 61.36259 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 61.36259 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 61.46015 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 61.50376 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 61.50376 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 61.56603 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 61.60965 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 61.63662 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 61.66883 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 61.71137 1.360477 73 60 0 0.5 0 0 0 1 
i 11 61.71137 1.360477 73 60 0 0.5 0 0 0 1 
i 13 61.82973 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 61.90032 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 62.0062 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 62.02901 1.360477 82 60 0 0.5 0 0 0 1 
i 11 62.02901 1.360477 82 60 0 0.5 0 0 0 1 
i 13 62.03317 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 62.03317 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 62.10376 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 62.10376 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 62.13181 0.8777643 53 60 0 0.5 0 0 0 1 
i 13 62.14738 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 62.20965 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 62.20965 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 62.2377 0.8777643 56 60 0 0.5 0 0 0 1 
i 13 62.25326 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 62.29272 0.7168602 53 60 0 0.5 0 0 0 1 
i 10 62.34358 0.8777643 59 60 0 0.5 0 0 0 1 
i 13 62.35082 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 62.35082 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 62.3986 0.7168602 56 60 0 0.5 0 0 0 1 
i 10 62.48475 2.64771 63 60 0 0.5 0 0 0 1 
i 11 62.50448 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 62.54394 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 62.54394 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 62.54394 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 62.61453 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 62.61453 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 62.61453 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 62.64566 2.325902 63 60 0 0.5 0 0 0 1 
i 13 62.67679 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 62.72041 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 62.72041 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 62.72041 0.3950519 56 60 0 0.5 0 0 0 1 
i 17 62.72041 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 62.74738 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 62.76711 2.64771 71 60 0 0.5 0 0 0 1 
i 13 62.82629 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 62.82629 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 62.82629 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 62.85326 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 62.92801 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 62.96747 0.3950519 63 60 0 0.5 0 0 0 1 
i 18 62.96747 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 62.97887 0.8777643 77 60 0 0.5 0 0 0 1 
i 13 62.99444 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 63.08475 0.8777643 80 60 0 0.5 0 0 0 1 
i 11 63.13978 0.7168602 77 60 0 0.5 0 0 0 1 
i 13 63.18755 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 63.19064 1.521381 83 60 0 0.5 0 0 0 1 
i 11 63.24566 0.7168602 80 60 0 0.5 0 0 0 1 
i 18 63.24982 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 63.35154 1.038668 83 60 0 0.5 0 0 0 1 
i 13 63.391 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 63.391 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 63.391 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 63.46158 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 63.46158 0.3950519 77 60 0 0.5 0 0 0 1 
i 17 63.46158 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 63.50936 1.038668 51 60 0 0.5 0 0 0 1 
i 13 63.56747 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 63.56747 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 63.56747 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 63.56747 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 63.57163 1.682285 71 60 0 0.5 0 0 0 1 
i 13 63.61108 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 63.83117 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 63.89344 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 64.19552 1.360477 75 60 0 0.5 0 0 0 1 
i 13 64.2547 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 64.2547 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 64.31697 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 64.35642 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 64.4042 1.360477 49 60 0 0.5 0 0 0 1 
i 11 64.4042 1.360477 49 60 0 0.5 0 0 0 1 
i 13 64.4042 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 64.44258 2.486806 82 60 0 0.5 0 0 0 1 
i 13 64.53705 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 64.54538 1.360477 53 60 0 0.5 0 0 0 1 
i 11 64.54538 0.7168602 53 60 0 0.5 0 0 0 1 
i 11 64.60348 2.325902 82 60 0 0.5 0 0 0 1 
i 14 64.67823 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 64.82773 1.360477 61 60 0 0.5 0 0 0 1 
i 11 64.82773 1.360477 61 60 0 0.5 0 0 0 1 
i 13 64.82773 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 64.92529 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 65.00004 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 65.04782 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 65.04782 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 65.14538 1.360477 70 60 0 0.5 0 0 0 1 
i 13 65.14538 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 65.18899 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 65.18899 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 65.25126 1.199573 73 60 0 0.5 0 0 0 1 
i 11 65.25126 1.360477 73 60 0 0.5 0 0 0 1 
i 13 65.25126 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 65.46718 1.038668 70 60 0 0.5 0 0 0 1 
i 13 65.47135 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 65.47135 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 65.47135 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 65.5108 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 65.5689 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 65.60112 5.061272 51 60 0 0.5 0 0 0 1 
i 11 65.76202 4.900368 51 60 0 0.5 0 0 0 1 
i 13 65.76202 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 65.78899 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 65.78899 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 65.89487 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 66.02465 5.061272 63 60 0 0.5 0 0 0 1 
i 11 66.18555 2.64771 63 60 0 0.5 0 0 0 1 
i 13 66.18555 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 66.21252 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 66.21252 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 66.307 3.774039 71 60 0 0.5 0 0 0 1 
i 13 66.40564 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 66.40564 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 66.44818 5.061272 75 60 0 0.5 0 0 0 1 
i 11 66.4679 2.64771 71 60 0 0.5 0 0 0 1 
i 13 66.4679 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 66.60908 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 66.62465 3.774039 80 60 0 0.5 0 0 0 1 
i 10 66.73053 5.061272 83 60 0 0.5 0 0 0 1 
i 11 66.78555 3.613135 80 60 0 0.5 0 0 0 1 
i 13 66.78555 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 66.82917 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 66.82917 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 66.89143 4.900368 83 60 0 0.5 0 0 0 1 
i 13 66.89143 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 66.93089 4.57856 75 60 0 0.5 0 0 0 1 
i 13 67.04925 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 67.11152 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 67.11152 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 67.2527 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 67.42917 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 67.42917 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 67.47278 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 67.53505 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 67.53505 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 67.69287 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 67.69287 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 67.69287 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 67.75514 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 67.89631 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 67.97522 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 68.07278 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 68.1164 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 68.1164 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 68.1164 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 68.13613 2.808614 59 60 0 0.5 0 0 0 1 
i 13 68.17867 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 68.33649 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 68.39875 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 68.39875 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 68.39875 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 68.53993 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 68.53993 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 68.61884 1.360477 59 60 0 0.5 0 0 0 1 
i 13 68.61884 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 68.7164 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 68.7164 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 68.7164 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 68.76002 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 68.82228 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 68.82228 0.3950519 83 60 0 0.5 0 0 0 1 
i 16 68.82228 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 68.9801 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 68.9801 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 69.04237 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 69.08182 2.004093 63 60 0 0.5 0 0 0 1 
i 13 69.18355 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 69.26246 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 69.36002 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 69.36418 0.7168602 71 60 0 0.5 0 0 0 1 
i 14 69.40363 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 69.4659 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 69.62372 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 69.68599 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 69.8116 2.64771 70 60 0 0.5 0 0 0 1 
i 13 69.82716 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 69.82716 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 69.90607 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 69.9725 2.325902 70 60 0 0.5 0 0 0 1 
i 13 70.00363 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 70.00363 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 70.04725 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 70.10952 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 70.10952 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 70.22788 0.7168602 59 60 0 0.5 0 0 0 1 
i 10 70.23513 2.64771 82 60 0 0.5 0 0 0 1 
i 13 70.26734 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 70.26734 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 70.26734 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 70.29431 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 70.35765 1.360477 49 60 0 0.5 0 0 0 1 
i 11 70.39603 2.325902 82 60 0 0.5 0 0 0 1 
i 13 70.47078 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 70.49051 0.8777643 71 60 0 0.5 0 0 0 1 
i 10 70.49883 1.360477 53 60 0 0.5 0 0 0 1 
i 11 70.51856 1.038668 49 60 0 0.5 0 0 0 1 
i 14 70.54969 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 70.54969 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 70.65141 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 70.65973 1.038668 53 60 0 0.5 0 0 0 1 
i 10 70.6753 1.360477 58 60 0 0.5 0 0 0 1 
i 13 70.69087 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 70.69087 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 70.71784 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 70.7334 1.199573 87 60 0 0.5 0 0 0 1 
i 13 70.75313 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 70.78118 1.360477 61 60 0 0.5 0 0 0 1 
i 11 70.8362 1.038668 58 60 0 0.5 0 0 0 1 
i 13 70.84037 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 70.89431 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 70.92236 1.360477 65 60 0 0.5 0 0 0 1 
i 13 70.93793 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 70.93793 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 70.94209 1.038668 61 60 0 0.5 0 0 0 1 
i 15 70.97322 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 70.98154 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 71.02824 2.486806 68 60 0 0.5 0 0 0 1 
i 11 71.08326 1.038668 65 60 0 0.5 0 0 0 1 
i 13 71.1144 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 71.1144 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 71.1144 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 71.15801 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 71.18915 1.682285 68 60 0 0.5 0 0 0 1 
i 10 71.20471 1.360477 73 60 0 0.5 0 0 0 1 
i 11 71.21612 0.7168602 87 60 0 0.5 0 0 0 1 
i 13 71.26389 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 71.36145 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 71.36145 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 71.36145 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 71.36562 1.038668 73 60 0 0.5 0 0 0 1 
i 13 71.39675 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 71.39675 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 71.40507 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 71.45177 2.486806 80 60 0 0.5 0 0 0 1 
i 13 71.51095 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 71.55457 1.360477 51 60 0 0.5 0 0 0 1 
i 11 71.55457 1.360477 51 60 0 0.5 0 0 0 1 
i 13 71.55457 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 71.55457 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 71.58154 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 71.61267 2.325902 80 60 0 0.5 0 0 0 1 
i 10 71.62824 1.360477 85 60 0 0.5 0 0 0 1 
i 14 71.66045 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 71.68742 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 71.78915 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 71.82136 1.038668 54 60 0 0.5 0 0 0 1 
i 10 71.83692 1.360477 59 60 0 0.5 0 0 0 1 
i 11 71.83692 1.360477 59 60 0 0.5 0 0 0 1 
i 13 71.83692 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 71.83692 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 71.93448 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 71.9781 1.360477 63 60 0 0.5 0 0 0 1 
i 11 71.9781 1.360477 63 60 0 0.5 0 0 0 1 
i 13 71.9781 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 71.9781 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 71.98226 1.038668 54 60 0 0.5 0 0 0 1 
i 13 72.00507 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 72.11095 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 72.15457 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 72.19819 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 72.26045 1.360477 71 60 0 0.5 0 0 0 1 
i 11 72.26045 1.360477 71 60 0 0.5 0 0 0 1 
i 13 72.26045 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 72.26045 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 72.40163 1.360477 75 60 0 0.5 0 0 0 1 
i 11 72.40163 1.360477 75 60 0 0.5 0 0 0 1 
i 13 72.40163 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 72.40163 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 72.43276 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 72.48054 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 72.5781 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 72.5781 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 72.61031 1.360477 49 60 0 0.5 0 0 0 1 
i 13 72.62172 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 72.68398 1.360477 83 60 0 0.5 0 0 0 1 
i 11 72.68398 1.360477 83 60 0 0.5 0 0 0 1 
i 13 72.68398 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 72.68398 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 72.75149 3.774039 53 60 0 0.5 0 0 0 1 
i 11 72.77122 1.360477 49 60 0 0.5 0 0 0 1 
i 13 72.77122 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 72.77122 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 72.77122 0.3950519 49 60 0 0.5 0 0 0 1 
i 17 72.77122 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 72.79819 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 72.82516 1.360477 87 60 0 0.5 0 0 0 1 
i 11 72.82516 1.360477 87 60 0 0.5 0 0 0 1 
i 14 72.82516 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 72.82932 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 72.90407 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 72.91239 3.613135 53 60 0 0.5 0 0 0 1 
i 13 72.91239 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 72.91239 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 72.91239 0.3950519 53 60 0 0.5 0 0 0 1 
i 17 72.91239 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 72.92796 1.521381 58 60 0 0.5 0 0 0 1 
i 10 72.99022 2.164998 78 60 0 0.5 0 0 0 1 
i 10 73.03384 0.555956 61 60 0 0.5 0 0 0 1 
i 13 73.04525 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 73.08886 0.7168602 58 60 0 0.5 0 0 0 1 
i 13 73.08886 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 73.08886 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 73.08886 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 73.11999 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 73.17502 1.521381 65 60 0 0.5 0 0 0 1 
i 11 73.19474 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 73.19474 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 73.19474 0.3950519 61 60 0 0.5 0 0 0 1 
i 16 73.19474 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 73.22172 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 73.30895 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 73.3276 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 73.33592 1.360477 65 60 0 0.5 0 0 0 1 
i 14 73.33592 0.3950519 65 60 0 0.5 0 0 0 1 
i 17 73.33592 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 73.35149 1.521381 70 60 0 0.5 0 0 0 1 
i 10 73.45737 1.521381 73 60 0 0.5 0 0 0 1 
i 13 73.46877 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 73.47294 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 73.51239 1.360477 70 60 0 0.5 0 0 0 1 
i 13 73.51239 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 73.51239 0.3950519 70 60 0 0.5 0 0 0 1 
i 16 73.51239 0.3950519 70 60 0 0.5 0 0 0 1 
i 17 73.51239 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 73.55601 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 73.61827 0.7168602 73 60 0 0.5 0 0 0 1 
i 13 73.61827 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 73.61827 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 73.61827 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 73.63076 0.3950519 46 60 0 0.5 0 0 0 1 
i 11 73.63076 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 73.73248 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 73.77502 0.555956 82 60 0 0.5 0 0 0 1 
i 17 73.79474 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 73.82696 2.486806 47 60 0 0.5 0 0 0 1 
i 10 73.8809 1.521381 85 60 0 0.5 0 0 0 1 
i 11 73.93592 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 73.93592 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 73.93592 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 73.93592 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 73.96813 8.44026 51 60 0 0.5 0 0 0 1 
i 13 73.97954 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 73.98786 0.7168602 47 60 0 0.5 0 0 0 1 
i 11 74.0418 1.360477 85 60 0 0.5 0 0 0 1 
i 13 74.0418 0.3950519 85 60 0 0.5 0 0 0 1 
i 17 74.0418 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 74.05429 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 74.11655 1.038668 78 60 0 0.5 0 0 0 1 
i 13 74.12904 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 74.12904 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 74.15601 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 74.19962 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 74.19962 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 74.25049 2.486806 59 60 0 0.5 0 0 0 1 
i 13 74.26189 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 74.39166 4.417656 63 60 0 0.5 0 0 0 1 
i 11 74.41139 2.325902 59 60 0 0.5 0 0 0 1 
i 14 74.41139 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 74.43836 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 74.45084 1.682285 51 60 0 0.5 0 0 0 1 
i 11 74.55257 4.256752 63 60 0 0.5 0 0 0 1 
i 13 74.55257 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 74.55257 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 74.56813 2.486806 68 60 0 0.5 0 0 0 1 
i 11 74.5837 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 74.63148 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 74.68542 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 74.72904 2.325902 68 60 0 0.5 0 0 0 1 
i 13 74.72904 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 74.72904 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 74.77265 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 74.81519 8.44026 75 60 0 0.5 0 0 0 1 
i 13 74.84324 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 74.95328 1.360477 47 60 0 0.5 0 0 0 1 
i 11 74.9761 3.291327 75 60 0 0.5 0 0 0 1 
i 14 74.9761 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 74.99166 2.486806 80 60 0 0.5 0 0 0 1 
i 13 75.05501 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 75.15257 2.325902 80 60 0 0.5 0 0 0 1 
i 13 75.15257 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 75.15257 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 75.19618 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 75.23872 2.486806 87 60 0 0.5 0 0 0 1 
i 15 75.27509 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 75.37265 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 75.39962 2.325902 87 60 0 0.5 0 0 0 1 
i 13 75.39962 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 75.39962 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 75.41627 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 75.41627 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 75.48686 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 75.48686 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 75.48686 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 75.61971 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 75.69862 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 75.69862 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 75.75364 0.7168602 56 60 0 0.5 0 0 0 1 
i 13 75.79618 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 75.8398 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 75.8398 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 75.8398 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 75.91871 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 76.01627 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 76.01627 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 76.01627 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 76.04324 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 76.04432 2.64771 46 60 0 0.5 0 0 0 1 
i 13 76.05989 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 76.13047 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 76.1502 2.64771 49 60 0 0.5 0 0 0 1 
i 11 76.20522 2.325902 46 60 0 0.5 0 0 0 1 
i 13 76.23636 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 76.26333 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 76.26333 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 76.31111 2.325902 49 60 0 0.5 0 0 0 1 
i 10 76.32667 2.64771 54 60 0 0.5 0 0 0 1 
i 13 76.34224 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 76.38169 5.865793 51 60 0 0.5 0 0 0 1 
i 13 76.4398 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 76.4398 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 76.4398 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 76.46785 2.64771 58 60 0 0.5 0 0 0 1 
i 13 76.48342 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 76.48758 2.325902 54 60 0 0.5 0 0 0 1 
i 13 76.52703 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 76.52703 0.3950519 46 60 0 0.5 0 0 0 1 
i 11 76.62875 2.325902 58 60 0 0.5 0 0 0 1 
i 14 76.63291 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 76.65573 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 76.65989 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 76.68686 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 76.68686 0.3950519 87 60 0 0.5 0 0 0 1 
i 15 76.68686 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 76.7035 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 76.80939 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 76.80939 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 76.81663 0.555956 77 60 0 0.5 0 0 0 1 
i 10 76.89138 2.64771 70 60 0 0.5 0 0 0 1 
i 13 76.90695 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 76.95056 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 76.95056 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 76.99726 2.64771 73 60 0 0.5 0 0 0 1 
i 11 77.05228 2.325902 70 60 0 0.5 0 0 0 1 
i 14 77.05644 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 77.08342 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 77.12703 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 77.12703 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 77.15817 2.325902 73 60 0 0.5 0 0 0 1 
i 13 77.17065 0.3950519 46 60 0 0.5 0 0 0 1 
i 10 77.17373 2.64771 78 60 0 0.5 0 0 0 1 
i 10 77.21735 2.004093 61 60 0 0.5 0 0 0 1 
i 13 77.27653 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 77.31491 2.64771 82 60 0 0.5 0 0 0 1 
i 13 77.33047 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 77.33464 2.325902 78 60 0 0.5 0 0 0 1 
i 13 77.34712 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 77.37409 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 77.37409 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 77.42079 2.64771 85 60 0 0.5 0 0 0 1 
i 13 77.453 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 77.47581 2.325902 82 60 0 0.5 0 0 0 1 
i 13 77.47997 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 77.47997 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 77.55056 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 77.58169 2.325902 85 60 0 0.5 0 0 0 1 
i 13 77.59418 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 77.65644 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 77.65644 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 77.70006 1.360477 61 60 0 0.5 0 0 0 1 
i 13 77.70006 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 77.71563 1.682285 66 60 0 0.5 0 0 0 1 
i 13 77.77065 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 77.79762 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 77.81427 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 77.81427 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 77.9035 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 77.9035 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 77.92015 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 77.92015 0.3950519 49 60 0 0.5 0 0 0 1 
i 16 77.92015 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 77.99074 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 77.99074 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 78.01771 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 78.09662 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 78.09662 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 78.09662 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 78.12359 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 78.19418 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 78.19834 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 78.23779 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 78.23779 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 78.23779 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 78.30006 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 78.34368 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 78.41427 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 78.41427 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 78.41427 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 78.44124 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 78.49318 3.774039 47 60 0 0.5 0 0 0 1 
i 13 78.49318 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 78.51599 4.57856 75 60 0 0.5 0 0 0 1 
i 16 78.52015 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 78.54712 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 78.63435 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 78.66132 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 78.66132 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 78.66132 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 78.70494 4.900368 53 60 0 0.5 0 0 0 1 
i 13 78.70494 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 78.76721 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 78.76721 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 78.76721 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 78.81082 3.774039 56 60 0 0.5 0 0 0 1 
i 11 78.81082 3.613135 56 60 0 0.5 0 0 0 1 
i 13 78.81082 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 78.81498 3.291327 47 60 0 0.5 0 0 0 1 
i 14 78.83779 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 78.83779 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 78.84196 0.3950519 66 60 0 0.5 0 0 0 1 
i 11 78.91671 1.360477 59 60 0 0.5 0 0 0 1 
i 13 78.91671 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 78.94368 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 78.94368 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 78.94368 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 79.02675 4.57856 53 60 0 0.5 0 0 0 1 
i 10 79.05788 3.774039 63 60 0 0.5 0 0 0 1 
i 13 79.05788 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 79.07761 3.613135 59 60 0 0.5 0 0 0 1 
i 13 79.08485 0.3950519 82 60 0 0.5 0 0 0 1 
i 16 79.08485 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 79.12847 4.900368 65 60 0 0.5 0 0 0 1 
i 11 79.12847 1.360477 65 60 0 0.5 0 0 0 1 
i 13 79.12847 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 79.13679 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 79.19074 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 79.19074 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 79.19074 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 79.23435 3.774039 68 60 0 0.5 0 0 0 1 
i 11 79.23435 3.613135 68 60 0 0.5 0 0 0 1 
i 13 79.23435 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 79.27797 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 79.27797 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 79.34024 3.774039 71 60 0 0.5 0 0 0 1 
i 13 79.34024 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 79.34856 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 79.37969 3.291327 63 60 0 0.5 0 0 0 1 
i 13 79.45444 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 79.45444 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 79.48141 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 79.552 4.900368 77 60 0 0.5 0 0 0 1 
i 13 79.552 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 79.56032 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 79.65788 3.774039 80 60 0 0.5 0 0 0 1 
i 11 79.65788 3.613135 80 60 0 0.5 0 0 0 1 
i 13 79.65788 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 79.66204 3.291327 71 60 0 0.5 0 0 0 1 
i 14 79.7015 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 79.76376 3.774039 83 60 0 0.5 0 0 0 1 
i 11 79.76376 3.613135 83 60 0 0.5 0 0 0 1 
i 13 79.76376 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 79.77209 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 79.78041 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 79.87381 4.57856 77 60 0 0.5 0 0 0 1 
i 13 79.87797 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 79.87797 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 79.90494 3.774039 87 60 0 0.5 0 0 0 1 
i 13 79.90494 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 79.92159 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 79.98385 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 79.99217 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 80.09806 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 80.12503 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 80.12503 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 80.19562 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 80.20394 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 80.22675 3.291327 87 60 0 0.5 0 0 0 1 
i 13 80.3015 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 80.3015 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 80.34512 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 80.40738 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 80.40738 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 80.4157 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 80.42403 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 80.42403 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 80.52159 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 80.52575 2.004093 59 60 0 0.5 0 0 0 1 
i 14 80.54856 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 80.5652 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 80.5652 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 80.5652 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 80.62747 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 80.63579 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 80.63579 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 80.73751 3.291327 65 60 0 0.5 0 0 0 1 
i 13 80.74167 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 80.74167 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 80.74167 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 80.76864 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 80.83923 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 80.84756 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 80.84756 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 80.94512 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 80.98873 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 80.98873 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 81.051 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 81.05932 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 81.05932 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 81.06764 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 81.1652 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 81.1652 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 81.1652 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 81.19217 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 81.20882 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 81.27108 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 81.27108 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 81.27941 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 81.28357 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 81.38529 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 81.41226 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 81.41226 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 81.41226 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 81.44447 0.7168602 44 60 0 0.5 0 0 0 1 
i 13 81.48285 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 81.48285 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 81.49117 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 81.58873 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 81.58873 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 81.58873 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 81.63235 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 81.69461 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 81.69461 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 81.69461 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 81.70294 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 81.71126 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 81.71126 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 81.80882 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 81.83579 0.3950519 87 60 0 0.5 0 0 0 1 
i 15 81.83579 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 81.85244 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 81.85244 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 81.9147 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 81.92302 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 81.92302 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 81.99777 2.486806 46 60 0 0.5 0 0 0 1 
i 11 81.99777 2.325902 46 60 0 0.5 0 0 0 1 
i 13 82.02891 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 82.02891 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 82.05588 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 82.10366 1.360477 49 60 0 0.5 0 0 0 1 
i 11 82.10366 1.360477 49 60 0 0.5 0 0 0 1 
i 13 82.12647 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 82.13479 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 82.13479 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 82.23235 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 82.27597 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 82.27597 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 82.28013 1.360477 54 60 0 0.5 0 0 0 1 
i 11 82.28013 1.360477 54 60 0 0.5 0 0 0 1 
i 13 82.31958 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 82.33823 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 82.34655 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 82.34655 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 82.4213 1.360477 58 60 0 0.5 0 0 0 1 
i 11 82.4213 1.360477 58 60 0 0.5 0 0 0 1 
i 13 82.42546 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 82.45244 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 82.45244 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 82.47941 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 82.52719 1.360477 61 60 0 0.5 0 0 0 1 
i 11 82.52719 1.360477 61 60 0 0.5 0 0 0 1 
i 13 82.55832 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 82.55832 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 82.56664 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 82.60193 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 82.69949 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 82.69949 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 82.70366 1.360477 66 60 0 0.5 0 0 0 1 
i 11 82.70366 1.360477 66 60 0 0.5 0 0 0 1 
i 13 82.74311 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 82.77008 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 82.77008 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 82.84483 1.360477 70 60 0 0.5 0 0 0 1 
i 11 82.84483 1.360477 70 60 0 0.5 0 0 0 1 
i 13 82.84899 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 82.87597 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 82.87597 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 82.95071 1.360477 73 60 0 0.5 0 0 0 1 
i 11 82.95071 1.360477 73 60 0 0.5 0 0 0 1 
i 2 82.9632 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 82.9632 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 82.9632 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 82.98185 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 82.98185 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 82.99017 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 83.02546 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 83.06908 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 83.06908 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 83.06908 0.3950519 49 60 0 0.5 0 0 0 1 
i 16 83.06908 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 83.12302 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 83.12302 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 83.12719 1.360477 78 60 0 0.5 0 0 0 1 
i 11 83.12719 1.360477 78 60 0 0.5 0 0 0 1 
i 13 83.16664 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 83.21026 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 83.21026 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 83.21026 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 83.21026 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 83.24555 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 83.24555 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 83.26836 1.360477 82 60 0 0.5 0 0 0 1 
i 11 83.26836 1.360477 82 60 0 0.5 0 0 0 1 
i 13 83.27252 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 83.37424 1.360477 85 60 0 0.5 0 0 0 1 
i 11 83.37424 1.360477 85 60 0 0.5 0 0 0 1 
i 13 83.38673 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 83.38673 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 83.38673 0.3950519 58 60 0 0.5 0 0 0 1 
i 18 83.38673 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 83.4137 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 83.44899 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 83.49261 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 83.49261 0.3950519 61 60 0 0.5 0 0 0 1 
i 17 83.49261 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 83.51542 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 83.59017 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 83.60682 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 83.63379 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 83.63379 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 83.63379 0.3950519 65 60 0 0.5 0 0 0 1 
i 16 83.63379 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 83.66908 0.3950519 66 60 0 0.5 0 0 0 1 
i 14 83.66908 0.3950519 66 60 0 0.5 0 0 0 1 
i 15 83.66908 0.3950519 66 60 0 0.5 0 0 0 1 
i 10 83.67632 1.199573 89 60 0 0.5 0 0 0 1 
i 13 83.69605 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 83.81026 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 83.81026 0.3950519 70 60 0 0.5 0 0 0 1 
i 16 83.81026 0.3950519 70 60 0 0.5 0 0 0 1 
i 17 83.81026 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 83.83723 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 83.91614 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 83.91614 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 83.91614 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 84.05732 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 84.05732 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 84.05732 0.3950519 77 60 0 0.5 0 0 0 1 
i 18 84.05732 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 84.09261 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 84.09261 0.3950519 78 60 0 0.5 0 0 0 1 
i 16 84.09261 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 84.15904 0.7168602 89 60 0 0.5 0 0 0 1 
i 13 84.23379 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 84.23379 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 84.23379 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 84.28573 2.64771 47 60 0 0.5 0 0 0 1 
i 11 84.28573 2.64771 47 60 0 0.5 0 0 0 1 
i 13 84.28573 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 84.28573 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 84.33967 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 84.33967 0.3950519 85 60 0 0.5 0 0 0 1 
i 16 84.33967 0.3950519 85 60 0 0.5 0 0 0 1 
i 2 84.48085 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 84.57116 1.360477 87 60 0 0.5 0 0 0 1 
i 11 84.73207 1.038668 87 60 0 0.5 0 0 0 1 
i 13 84.92934 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 85.05387 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 85.10997 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 85.27088 1.521381 43 60 0 0.5 0 0 0 1 
i 13 85.57296 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 85.57296 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 85.57296 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 85.73278 1.521381 88 60 0 0.5 0 0 0 1 
i 11 85.73278 1.360477 88 60 0 0.5 0 0 0 1 
i 13 85.73278 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 85.73278 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 85.75359 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 86.0754 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 86.21658 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 86.3764 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 86.39721 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 86.6287 1.360477 45 60 0 0.5 0 0 0 1 
i 11 86.7896 1.038668 45 60 0 0.5 0 0 0 1 
i 13 86.7896 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 86.7896 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 86.94943 7.153026 86 60 0 0.5 0 0 0 1 
i 11 86.94943 3.291327 86 60 0 0.5 0 0 0 1 
i 13 86.94943 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 86.94943 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 86.94943 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 87.05531 2.486806 89 60 0 0.5 0 0 0 1 
i 11 87.05531 0.7168602 89 60 0 0.5 0 0 0 1 
i 13 87.43322 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 87.59305 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 87.68444 1.521381 43 60 0 0.5 0 0 0 1 
i 11 87.68444 1.360477 43 60 0 0.5 0 0 0 1 
i 13 87.69893 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 87.82562 1.521381 47 60 0 0.5 0 0 0 1 
i 11 87.82562 1.038668 47 60 0 0.5 0 0 0 1 
i 13 88.00625 0.3950519 43 60 0 0.5 0 0 0 1 
i 16 88.00625 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 88.02074 1.360477 89 60 0 0.5 0 0 0 1 
i 13 88.14743 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 88.14743 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 88.14743 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 88.23666 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 88.23666 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 88.34255 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 88.64987 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 88.79104 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 88.88028 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 88.98616 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 89.04226 1.360477 45 60 0 0.5 0 0 0 1 
i 11 89.04226 1.360477 45 60 0 0.5 0 0 0 1 
i 10 89.27268 1.521381 88 60 0 0.5 0 0 0 1 
i 11 89.27268 1.360477 88 60 0 0.5 0 0 0 1 
i 13 89.36407 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 89.36407 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 89.5239 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 89.5239 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 89.5239 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 89.59448 0.3950519 88 60 0 0.5 0 0 0 1 
i 16 89.59448 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 90.00769 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 90.098 1.360477 43 60 0 0.5 0 0 0 1 
i 13 90.16751 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 90.2381 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 90.23918 1.360477 47 60 0 0.5 0 0 0 1 
i 11 90.25891 1.038668 43 60 0 0.5 0 0 0 1 
i 11 90.40008 1.038668 47 60 0 0.5 0 0 0 1 
i 11 90.48932 3.613135 86 60 0 0.5 0 0 0 1 
i 10 90.57964 1.199573 84 60 0 0.5 0 0 0 1 
i 13 90.58072 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 90.58072 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 90.58072 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 90.5952 1.360477 89 60 0 0.5 0 0 0 1 
i 11 90.5952 1.360477 89 60 0 0.5 0 0 0 1 
i 13 90.72189 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 90.72189 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 90.74054 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 90.81113 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 90.91701 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 90.91701 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 91.06235 0.7168602 84 60 0 0.5 0 0 0 1 
i 10 91.29492 1.360477 45 60 0 0.5 0 0 0 1 
i 11 91.29492 1.360477 45 60 0 0.5 0 0 0 1 
i 13 91.29492 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 91.45475 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 91.56063 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 91.68624 1.360477 88 60 0 0.5 0 0 0 1 
i 11 91.84714 1.038668 88 60 0 0.5 0 0 0 1 
i 13 91.93854 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 91.93854 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 92.09836 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 92.09836 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 92.16895 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 92.16895 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 92.16895 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 92.35066 2.64771 43 60 0 0.5 0 0 0 1 
i 10 92.49184 1.199573 47 60 0 0.5 0 0 0 1 
i 11 92.51157 1.360477 43 60 0 0.5 0 0 0 1 
i 13 92.51157 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 92.65274 1.038668 47 60 0 0.5 0 0 0 1 
i 13 92.65274 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 92.67139 3.774039 84 60 0 0.5 0 0 0 1 
i 11 92.67139 3.613135 84 60 0 0.5 0 0 0 1 
i 13 92.67139 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 92.74198 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 92.84786 1.360477 89 60 0 0.5 0 0 0 1 
i 11 92.84786 1.360477 89 60 0 0.5 0 0 0 1 
i 13 92.84786 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 92.84894 2.325902 48 60 0 0.5 0 0 0 1 
i 13 93.15518 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 93.15518 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 93.15518 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 93.29636 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 93.29636 0.3950519 47 60 0 0.5 0 0 0 1 
i 16 93.29636 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 93.31501 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 93.31501 0.3950519 84 60 0 0.5 0 0 0 1 
i 17 93.33165 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 93.3856 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 93.3856 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 93.49148 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 93.49148 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 93.65346 1.038668 48 60 0 0.5 0 0 0 1 
i 13 93.7988 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 93.9389 1.199573 88 60 0 0.5 0 0 0 1 
i 13 93.93997 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 93.95862 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 94.0998 1.038668 88 60 0 0.5 0 0 0 1 
i 13 94.0998 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 94.12061 0.7168602 43 60 0 0.5 0 0 0 1 
i 13 94.20568 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 94.26178 4.417656 47 60 0 0.5 0 0 0 1 
i 11 94.26178 1.038668 47 60 0 0.5 0 0 0 1 
i 14 94.44242 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 94.52749 2.164998 91 60 0 0.5 0 0 0 1 
i 11 94.52749 1.038668 91 60 0 0.5 0 0 0 1 
i 13 94.60224 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 94.60224 0.3950519 84 60 0 0.5 0 0 0 1 
i 17 94.60224 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 94.61889 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 94.61889 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 94.69364 1.360477 41 60 0 0.5 0 0 0 1 
i 11 94.69364 1.360477 41 60 0 0.5 0 0 0 1 
i 13 94.74342 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 94.74342 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 94.74342 0.3950519 88 60 0 0.5 0 0 0 1 
i 16 94.74342 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 94.83481 1.360477 45 60 0 0.5 0 0 0 1 
i 11 94.83481 1.360477 45 60 0 0.5 0 0 0 1 
i 10 95.01128 1.360477 50 60 0 0.5 0 0 0 1 
i 11 95.01128 1.360477 50 60 0 0.5 0 0 0 1 
i 13 95.01544 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 95.15662 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 95.22721 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 95.24586 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 95.33309 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 95.49292 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 95.54794 1.038668 88 60 0 0.5 0 0 0 1 
i 11 95.54902 2.969518 47 60 0 0.5 0 0 0 1 
i 13 95.65906 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 95.65906 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 95.80024 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 95.80024 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 95.81472 0.7168602 91 60 0 0.5 0 0 0 1 
i 15 95.87082 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 95.88947 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 95.88947 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 95.89055 1.521381 43 60 0 0.5 0 0 0 1 
i 13 95.97671 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 95.97671 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 96.03065 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 96.05146 1.360477 43 60 0 0.5 0 0 0 1 
i 10 96.06702 1.521381 48 60 0 0.5 0 0 0 1 
i 14 96.13653 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 96.22793 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 96.28187 1.360477 86 60 0 0.5 0 0 0 1 
i 11 96.28187 1.360477 86 60 0 0.5 0 0 0 1 
i 13 96.37326 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 96.38775 1.360477 89 60 0 0.5 0 0 0 1 
i 11 96.38775 1.360477 89 60 0 0.5 0 0 0 1 
i 13 96.51444 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 96.54974 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 96.58919 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 96.60368 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 96.70956 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 96.7501 0.555956 40 60 0 0.5 0 0 0 1 
i 11 96.87154 0.7168602 48 60 0 0.5 0 0 0 1 
i 13 97.01688 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 97.01688 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 97.1072 1.360477 41 60 0 0.5 0 0 0 1 
i 13 97.15806 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 97.15806 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 97.19335 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 97.2473 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 97.2473 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 97.2473 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 97.24837 6.670314 45 60 0 0.5 0 0 0 1 
i 11 97.2681 1.038668 41 60 0 0.5 0 0 0 1 
i 10 97.33761 1.521381 84 60 0 0.5 0 0 0 1 
i 13 97.35318 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 97.35318 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 97.40928 1.682285 45 60 0 0.5 0 0 0 1 
i 10 97.42484 1.360477 50 60 0 0.5 0 0 0 1 
i 10 97.47879 1.521381 88 60 0 0.5 0 0 0 1 
i 11 97.49852 1.360477 84 60 0 0.5 0 0 0 1 
i 10 97.58467 1.521381 91 60 0 0.5 0 0 0 1 
i 11 97.58575 1.038668 50 60 0 0.5 0 0 0 1 
i 13 97.58991 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 97.63969 1.360477 88 60 0 0.5 0 0 0 1 
i 13 97.73109 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 97.74557 1.360477 91 60 0 0.5 0 0 0 1 
i 13 97.80167 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 97.82032 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 97.90756 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 97.9615 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 98.06738 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 98.19823 1.360477 40 60 0 0.5 0 0 0 1 
i 11 98.19823 1.360477 40 60 0 0.5 0 0 0 1 
i 16 98.19823 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 98.26774 1.682285 83 60 0 0.5 0 0 0 1 
i 10 98.30411 1.360477 43 60 0 0.5 0 0 0 1 
i 11 98.30411 1.360477 43 60 0 0.5 0 0 0 1 
i 13 98.30411 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 98.30411 0.3950519 43 60 0 0.5 0 0 0 1 
i 16 98.30411 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 98.3747 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 98.3747 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 98.42865 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 98.46394 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 98.46394 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 98.48059 1.360477 48 60 0 0.5 0 0 0 1 
i 11 98.48059 1.360477 48 60 0 0.5 0 0 0 1 
i 13 98.48059 0.3950519 48 60 0 0.5 0 0 0 1 
i 15 98.48059 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 98.48059 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 98.60512 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 98.60512 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 98.69543 1.360477 86 60 0 0.5 0 0 0 1 
i 13 98.711 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 98.711 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 98.75045 1.038668 83 60 0 0.5 0 0 0 1 
i 10 98.80132 1.360477 89 60 0 0.5 0 0 0 1 
i 13 98.84185 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 98.85634 1.038668 86 60 0 0.5 0 0 0 1 
i 10 98.94249 1.360477 93 60 0 0.5 0 0 0 1 
i 13 98.94773 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 98.96222 1.038668 89 60 0 0.5 0 0 0 1 
i 13 99.01832 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 99.1034 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 99.1242 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 99.17815 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 99.28403 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 99.34013 4.57856 45 60 0 0.5 0 0 0 1 
i 10 99.35986 1.521381 41 60 0 0.5 0 0 0 1 
i 13 99.4252 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 99.52076 1.360477 41 60 0 0.5 0 0 0 1 
i 13 99.52076 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 99.52076 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 99.57162 1.360477 47 60 0 0.5 0 0 0 1 
i 10 99.64529 1.360477 81 60 0 0.5 0 0 0 1 
i 13 99.64529 0.3950519 81 60 0 0.5 0 0 0 1 
i 16 99.64529 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 99.66194 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 99.66194 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 99.6775 1.521381 50 60 0 0.5 0 0 0 1 
i 14 99.73252 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 99.74701 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 99.75117 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 99.75117 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 99.75117 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 99.75117 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 99.75117 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 99.83841 1.360477 50 60 0 0.5 0 0 0 1 
i 13 99.83841 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 99.83841 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 99.89235 1.360477 88 60 0 0.5 0 0 0 1 
i 11 99.89235 1.360477 88 60 0 0.5 0 0 0 1 
i 13 99.89235 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 99.89235 0.3950519 88 60 0 0.5 0 0 0 1 
i 16 99.89235 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 99.9671 1.038668 81 60 0 0.5 0 0 0 1 
i 10 99.99823 1.360477 91 60 0 0.5 0 0 0 1 
i 11 99.99823 1.360477 91 60 0 0.5 0 0 0 1 
i 13 99.99823 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 99.99823 0.3950519 91 60 0 0.5 0 0 0 1 
i 16 99.99823 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 100.0543 1.038668 47 60 0 0.5 0 0 0 1 
i 13 100.1644 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 100.2889 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 100.3056 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 100.482 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 100.536 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 100.6118 1.360477 40 60 0 0.5 0 0 0 1 
i 13 100.6418 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 100.7177 1.360477 43 60 0 0.5 0 0 0 1 
i 11 100.7727 0.7168602 40 60 0 0.5 0 0 0 1 
i 13 100.7727 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 100.7727 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 100.8422 1.521381 83 60 0 0.5 0 0 0 1 
i 11 100.8786 1.038668 43 60 0 0.5 0 0 0 1 
i 13 100.8786 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 100.8786 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 100.8786 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 100.8941 1.360477 48 60 0 0.5 0 0 0 1 
i 10 100.9481 1.521381 86 60 0 0.5 0 0 0 1 
i 13 100.9492 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 100.9492 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 101.0031 1.360477 83 60 0 0.5 0 0 0 1 
i 13 101.0031 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 101.0031 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 101.0353 1.360477 52 60 0 0.5 0 0 0 1 
i 10 101.054 1.521381 89 60 0 0.5 0 0 0 1 
i 11 101.0551 0.7168602 48 60 0 0.5 0 0 0 1 
i 13 101.0551 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 101.0551 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 101.109 1.360477 86 60 0 0.5 0 0 0 1 
i 14 101.109 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 101.1951 1.521381 93 60 0 0.5 0 0 0 1 
i 15 101.1962 0.3950519 52 60 0 0.5 0 0 0 1 
i 11 101.2149 1.360477 89 60 0 0.5 0 0 0 1 
i 13 101.2149 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 101.2149 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 101.3561 1.360477 93 60 0 0.5 0 0 0 1 
i 13 101.3561 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 101.3561 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 101.4163 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 101.518 0.7168602 52 60 0 0.5 0 0 0 1 
i 13 101.5222 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 101.5928 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 101.6467 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 101.6987 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 101.7526 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 101.7734 2.004093 41 60 0 0.5 0 0 0 1 
i 11 101.7734 2.004093 41 60 0 0.5 0 0 0 1 
i 13 101.8585 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 101.9852 1.360477 47 60 0 0.5 0 0 0 1 
i 11 101.9852 1.360477 47 60 0 0.5 0 0 0 1 
i 13 101.9997 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 102.0589 6.026697 81 60 0 0.5 0 0 0 1 
i 10 102.0911 1.360477 50 60 0 0.5 0 0 0 1 
i 11 102.0911 1.360477 50 60 0 0.5 0 0 0 1 
i 13 102.0952 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 102.0952 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 102.1647 1.360477 84 60 0 0.5 0 0 0 1 
i 11 102.2198 1.360477 81 60 0 0.5 0 0 0 1 
i 13 102.2198 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 102.2198 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 102.2198 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 102.2364 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 102.2364 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 102.3059 1.360477 88 60 0 0.5 0 0 0 1 
i 13 102.307 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 102.307 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 102.3256 1.038668 84 60 0 0.5 0 0 0 1 
i 13 102.3256 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 102.3256 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 102.4118 1.360477 91 60 0 0.5 0 0 0 1 
i 13 102.4129 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 102.4129 0.3950519 50 60 0 0.5 0 0 0 1 
i 11 102.4668 1.038668 88 60 0 0.5 0 0 0 1 
i 13 102.4668 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 102.4668 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 102.4668 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 102.5727 1.038668 91 60 0 0.5 0 0 0 1 
i 13 102.5727 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 102.5727 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 102.5727 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 102.7388 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 102.8634 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 102.8645 4.900368 40 60 0 0.5 0 0 0 1 
i 13 102.88 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 102.9506 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 102.9693 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 103.0254 4.57856 40 60 0 0.5 0 0 0 1 
i 13 103.0565 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 103.1104 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 103.1468 0.8777643 48 60 0 0.5 0 0 0 1 
i 13 103.2163 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 103.2558 1.360477 83 60 0 0.5 0 0 0 1 
i 11 103.2558 1.360477 83 60 0 0.5 0 0 0 1 
i 10 103.288 4.900368 52 60 0 0.5 0 0 0 1 
i 11 103.3077 0.7168602 48 60 0 0.5 0 0 0 1 
i 13 103.3472 0.3950519 40 60 0 0.5 0 0 0 1 
i 18 103.3472 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 103.3617 1.360477 86 60 0 0.5 0 0 0 1 
i 11 103.3617 1.360477 86 60 0 0.5 0 0 0 1 
i 13 103.3825 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 103.3825 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 103.3825 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 103.4489 1.038668 52 60 0 0.5 0 0 0 1 
i 10 103.4675 2.004093 89 60 0 0.5 0 0 0 1 
i 11 103.4675 2.004093 89 60 0 0.5 0 0 0 1 
i 13 103.507 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 103.507 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 103.5236 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 103.5236 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 103.5236 0.3950519 45 60 0 0.5 0 0 0 1 
i 17 103.5236 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 103.5776 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 103.6087 4.900368 93 60 0 0.5 0 0 0 1 
i 11 103.6087 4.900368 93 60 0 0.5 0 0 0 1 
i 13 103.6295 0.3950519 48 60 0 0.5 0 0 0 1 
i 15 103.6295 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 103.6295 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 103.6835 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 103.6835 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 103.7707 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 103.7707 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 103.7893 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 103.7893 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 103.8288 1.682285 81 60 0 0.5 0 0 0 1 
i 14 103.9305 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 103.9908 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 104.1506 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 104.2212 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 104.3271 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 104.4143 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 104.4174 0.8777643 84 60 0 0.5 0 0 0 1 
i 13 104.433 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 104.5586 0.8777643 88 60 0 0.5 0 0 0 1 
i 13 104.5741 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 104.5783 0.7168602 84 60 0 0.5 0 0 0 1 
i 13 104.6344 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 104.6344 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 104.7195 0.7168602 88 60 0 0.5 0 0 0 1 
i 11 104.7361 3.291327 52 60 0 0.5 0 0 0 1 
i 13 104.7942 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 104.7942 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 104.7942 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 104.9001 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 104.9001 0.3950519 84 60 0 0.5 0 0 0 1 
i 16 104.9001 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 105.0413 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 105.0413 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 105.0413 0.3950519 88 60 0 0.5 0 0 0 1 
i 17 105.0413 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 105.0579 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 105.0766 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 105.0766 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 105.2178 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 105.2178 0.3950519 93 60 0 0.5 0 0 0 1 
i 18 105.2178 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 105.278 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 105.4378 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 105.7015 0.3950519 52 60 0 0.5 0 0 0 1 
i 11 105.7596 2.325902 81 60 0 0.5 0 0 0 1 
i 13 105.8614 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 105.9216 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 105.9216 0.3950519 40 60 0 0.5 0 0 0 1 
i 15 105.9216 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 106.0815 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 106.2787 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 106.3452 0.3950519 52 60 0 0.5 0 0 0 1 
i 15 106.3452 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 106.505 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 106.505 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 106.5652 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 106.6867 1.360477 48 60 0 0.5 0 0 0 1 
i 13 106.7251 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 106.8476 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 106.9888 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 107.1486 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 107.1694 0.7168602 48 60 0 0.5 0 0 0 1 
i 13 107.2089 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 107.2089 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 107.3687 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 107.3687 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 107.4601 1.521381 38 60 0 0.5 0 0 0 1 
i 11 107.4601 1.360477 38 60 0 0.5 0 0 0 1 
i 10 107.566 1.521381 41 60 0 0.5 0 0 0 1 
i 11 107.566 1.360477 41 60 0 0.5 0 0 0 1 
i 13 107.6324 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 107.6324 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 107.7819 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 107.7922 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 107.7922 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 107.7922 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 107.8836 1.521381 50 60 0 0.5 0 0 0 1 
i 11 107.8836 1.360477 50 60 0 0.5 0 0 0 1 
i 13 107.8878 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 107.922 6.187601 83 60 0 0.5 0 0 0 1 
i 11 108.0829 1.360477 83 60 0 0.5 0 0 0 1 
i 13 108.0829 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 108.2043 1.360477 91 60 0 0.5 0 0 0 1 
i 13 108.2054 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 108.3455 1.360477 95 60 0 0.5 0 0 0 1 
i 13 108.3652 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 108.4255 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 108.4255 0.3950519 38 60 0 0.5 0 0 0 1 
i 11 108.5064 1.038668 95 60 0 0.5 0 0 0 1 
i 13 108.5064 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 108.5314 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 108.5314 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 108.5314 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 108.6871 0.7168602 91 60 0 0.5 0 0 0 1 
i 13 108.7265 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 108.7265 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 108.794 0.7168602 53 60 0 0.5 0 0 0 1 
i 10 108.8179 1.360477 40 60 0 0.5 0 0 0 1 
i 11 108.8179 1.360477 40 60 0 0.5 0 0 0 1 
i 13 108.849 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 108.849 0.3950519 50 60 0 0.5 0 0 0 1 
i 16 108.849 0.3950519 50 60 0 0.5 0 0 0 1 
i 16 108.9549 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 108.9777 1.521381 81 60 0 0.5 0 0 0 1 
i 11 108.9777 1.360477 81 60 0 0.5 0 0 0 1 
i 14 109.0089 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 109.1003 1.360477 48 60 0 0.5 0 0 0 1 
i 11 109.1003 1.360477 48 60 0 0.5 0 0 0 1 
i 13 109.1397 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 109.15 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 109.15 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 109.2414 1.360477 52 60 0 0.5 0 0 0 1 
i 11 109.2414 1.360477 52 60 0 0.5 0 0 0 1 
i 13 109.2995 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 109.3701 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 109.4013 1.521381 93 60 0 0.5 0 0 0 1 
i 11 109.4013 1.360477 93 60 0 0.5 0 0 0 1 
i 13 109.4221 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 109.5632 0.3950519 52 60 0 0.5 0 0 0 1 
i 11 109.6919 3.291327 83 60 0 0.5 0 0 0 1 
i 13 109.7231 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 109.7833 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 109.7833 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 109.8736 2.64771 38 60 0 0.5 0 0 0 1 
i 13 109.9432 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 109.9432 0.3950519 81 60 0 0.5 0 0 0 1 
i 16 109.9432 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 109.9795 2.64771 41 60 0 0.5 0 0 0 1 
i 16 110.0137 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 110.0346 2.325902 38 60 0 0.5 0 0 0 1 
i 13 110.0657 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 110.0657 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 110.1404 2.325902 41 60 0 0.5 0 0 0 1 
i 10 110.1944 1.360477 79 60 0 0.5 0 0 0 1 
i 11 110.1944 1.038668 79 60 0 0.5 0 0 0 1 
i 13 110.2069 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 110.2069 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 110.2972 2.64771 50 60 0 0.5 0 0 0 1 
i 13 110.3564 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 110.3667 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 110.3667 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 110.3667 0.3950519 93 60 0 0.5 0 0 0 1 
i 16 110.3667 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 110.4031 2.64771 53 60 0 0.5 0 0 0 1 
i 11 110.4581 2.325902 50 60 0 0.5 0 0 0 1 
i 13 110.4622 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 110.564 1.682285 53 60 0 0.5 0 0 0 1 
i 10 110.6179 1.360477 91 60 0 0.5 0 0 0 1 
i 11 110.6179 1.360477 91 60 0 0.5 0 0 0 1 
i 13 110.6574 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 110.7591 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 110.7799 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 110.8858 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 110.92 1.199573 95 60 0 0.5 0 0 0 1 
i 13 110.9397 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 111 0.3950519 38 60 0 0.5 0 0 0 1 
i 15 111 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 111.0809 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 111.1059 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 111.1059 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 111.1059 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 111.1598 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 111.1598 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 111.301 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 111.301 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 111.3913 4.900368 81 60 0 0.5 0 0 0 1 
i 11 111.4027 0.7168602 95 60 0 0.5 0 0 0 1 
i 13 111.4235 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 111.4235 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 111.4235 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 111.5294 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 111.5294 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 111.5522 4.57856 81 60 0 0.5 0 0 0 1 
i 13 111.5833 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 111.5833 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 111.6436 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 111.7245 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 111.7495 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 111.8148 4.095847 93 60 0 0.5 0 0 0 1 
i 13 111.874 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 111.8896 2.325902 86 60 0 0.5 0 0 0 1 
i 13 111.9446 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 111.9757 3.934943 93 60 0 0.5 0 0 0 1 
i 13 112.0505 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 112.0671 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 112.173 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 112.2975 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 112.3173 2.004093 89 60 0 0.5 0 0 0 1 
i 10 112.3578 1.360477 40 60 0 0.5 0 0 0 1 
i 11 112.3578 1.360477 40 60 0 0.5 0 0 0 1 
i 13 112.3578 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 112.3578 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 112.3723 1.038668 86 60 0 0.5 0 0 0 1 
i 10 112.3775 1.199573 36 60 0 0.5 0 0 0 1 
i 10 112.4637 1.360477 43 60 0 0.5 0 0 0 1 
i 11 112.4637 1.360477 43 60 0 0.5 0 0 0 1 
i 13 112.4637 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 112.4637 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 112.4948 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 112.5176 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 112.5176 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 112.5176 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 112.5384 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 112.5882 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 112.5882 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 112.6402 1.360477 48 60 0 0.5 0 0 0 1 
i 11 112.6402 1.360477 48 60 0 0.5 0 0 0 1 
i 14 112.6402 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 112.7813 1.360477 52 60 0 0.5 0 0 0 1 
i 11 112.7813 1.360477 52 60 0 0.5 0 0 0 1 
i 13 112.7813 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 112.7813 0.3950519 52 60 0 0.5 0 0 0 1 
i 15 112.8 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 112.8602 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 112.9412 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 112.9412 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 112.9412 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 113.0014 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 113.1073 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 113.1218 1.038668 89 60 0 0.5 0 0 0 1 
i 13 113.1612 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 113.182 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 113.2318 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 113.2838 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 113.3377 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 113.4135 1.360477 38 60 0 0.5 0 0 0 1 
i 13 113.4249 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 113.5194 1.360477 41 60 0 0.5 0 0 0 1 
i 11 113.5536 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 113.5744 1.038668 38 60 0 0.5 0 0 0 1 
i 13 113.5744 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 113.5744 0.3950519 38 60 0 0.5 0 0 0 1 
i 17 113.5744 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 113.5848 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 113.6595 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 113.6803 0.7168602 41 60 0 0.5 0 0 0 1 
i 13 113.6803 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 113.6803 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 113.6803 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 113.6803 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 113.7343 1.360477 79 60 0 0.5 0 0 0 1 
i 11 113.7343 1.360477 79 60 0 0.5 0 0 0 1 
i 14 113.7343 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 113.8049 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 113.8049 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 113.8371 1.360477 50 60 0 0.5 0 0 0 1 
i 10 113.9107 1.360477 84 60 0 0.5 0 0 0 1 
i 11 113.9107 1.360477 84 60 0 0.5 0 0 0 1 
i 14 113.9107 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 113.943 1.360477 53 60 0 0.5 0 0 0 1 
i 11 113.9772 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 113.998 1.038668 50 60 0 0.5 0 0 0 1 
i 13 113.998 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 113.998 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 113.998 0.3950519 50 60 0 0.5 0 0 0 1 
i 17 113.998 0.3950519 50 60 0 0.5 0 0 0 1 
i 11 114.1039 1.038668 53 60 0 0.5 0 0 0 1 
i 13 114.1039 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 114.1039 0.3950519 53 60 0 0.5 0 0 0 1 
i 17 114.1039 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 114.1381 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 114.1578 1.360477 91 60 0 0.5 0 0 0 1 
i 11 114.1578 1.360477 91 60 0 0.5 0 0 0 1 
i 13 114.1578 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 114.1578 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 114.2181 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 114.2284 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 114.2284 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 114.3239 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 114.3779 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 114.4485 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 114.4651 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 114.4693 1.521381 36 60 0 0.5 0 0 0 1 
i 11 114.4693 1.360477 36 60 0 0.5 0 0 0 1 
i 13 114.5357 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 114.5544 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 114.626 1.682285 45 60 0 0.5 0 0 0 1 
i 10 114.7163 2.64771 43 60 0 0.5 0 0 0 1 
i 11 114.7163 2.64771 43 60 0 0.5 0 0 0 1 
i 13 114.7475 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 114.7869 1.038668 45 60 0 0.5 0 0 0 1 
i 13 114.7911 0.3950519 36 60 0 0.5 0 0 0 1 
i 14 114.7911 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 114.8014 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 114.872 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 114.8928 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 115.0018 0.555956 83 60 0 0.5 0 0 0 1 
i 10 115.034 1.521381 52 60 0 0.5 0 0 0 1 
i 11 115.034 1.360477 52 60 0 0.5 0 0 0 1 
i 14 115.0381 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 115.0537 1.360477 48 60 0 0.5 0 0 0 1 
i 13 115.0921 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 115.0921 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 115.0921 0.3950519 81 60 0 0.5 0 0 0 1 
i 17 115.0921 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 115.0932 1.038668 40 60 0 0.5 0 0 0 1 
i 10 115.1077 1.360477 86 60 0 0.5 0 0 0 1 
i 11 115.1627 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 115.1627 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 115.1627 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 115.2135 1.360477 89 60 0 0.5 0 0 0 1 
i 13 115.2146 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 115.2146 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 115.2541 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 115.2686 1.038668 86 60 0 0.5 0 0 0 1 
i 13 115.2686 0.3950519 86 60 0 0.5 0 0 0 1 
i 17 115.2686 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 115.3558 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 115.3558 0.3950519 52 60 0 0.5 0 0 0 1 
i 11 115.3744 0.7168602 89 60 0 0.5 0 0 0 1 
i 13 115.3744 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 115.3744 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 115.4253 1.360477 95 60 0 0.5 0 0 0 1 
i 13 115.4347 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 115.5156 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 115.5156 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 115.5156 0.3950519 93 60 0 0.5 0 0 0 1 
i 16 115.5156 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 115.5364 0.7168602 48 60 0 0.5 0 0 0 1 
i 13 115.5759 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 115.5862 1.038668 95 60 0 0.5 0 0 0 1 
i 17 115.5862 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 115.6818 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 115.7357 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 115.7524 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 115.8271 1.360477 38 60 0 0.5 0 0 0 1 
i 11 115.8271 1.360477 38 60 0 0.5 0 0 0 1 
i 13 115.8582 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 115.9122 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 115.933 2.486806 41 60 0 0.5 0 0 0 1 
i 11 115.933 2.325902 41 60 0 0.5 0 0 0 1 
i 10 115.9869 2.64771 79 60 0 0.5 0 0 0 1 
i 11 115.9869 2.64771 79 60 0 0.5 0 0 0 1 
i 13 115.9994 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 116.0181 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 116.1447 1.360477 47 60 0 0.5 0 0 0 1 
i 11 116.1447 1.360477 47 60 0 0.5 0 0 0 1 
i 13 116.1489 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 116.1489 0.3950519 38 60 0 0.5 0 0 0 1 
i 15 116.1489 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 116.1634 1.521381 84 60 0 0.5 0 0 0 1 
i 11 116.1634 1.360477 84 60 0 0.5 0 0 0 1 
i 13 116.2298 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 116.2506 1.360477 50 60 0 0.5 0 0 0 1 
i 11 116.2506 1.038668 50 60 0 0.5 0 0 0 1 
i 13 116.2548 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 116.2548 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 116.3087 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 116.3087 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 116.3254 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 116.3254 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 116.3565 2.486806 53 60 0 0.5 0 0 0 1 
i 11 116.3565 2.325902 53 60 0 0.5 0 0 0 1 
i 10 116.4105 1.521381 91 60 0 0.5 0 0 0 1 
i 11 116.4105 1.360477 91 60 0 0.5 0 0 0 1 
i 10 116.4655 1.360477 88 60 0 0.5 0 0 0 1 
i 15 116.4666 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 116.481 1.521381 93 60 0 0.5 0 0 0 1 
i 11 116.481 1.360477 93 60 0 0.5 0 0 0 1 
i 13 116.4852 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 116.4852 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 116.5724 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 116.5724 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 116.6264 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 116.6783 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 116.6783 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 116.6783 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 116.7323 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 116.7925 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 116.8029 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 116.8029 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 116.8828 2.64771 36 60 0 0.5 0 0 0 1 
i 13 116.8984 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 116.9482 0.7168602 88 60 0 0.5 0 0 0 1 
i 13 116.9524 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 116.969 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 117.024 2.64771 40 60 0 0.5 0 0 0 1 
i 11 117.0437 2.325902 36 60 0 0.5 0 0 0 1 
i 13 117.1102 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 117.1288 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 117.1849 2.325902 40 60 0 0.5 0 0 0 1 
i 10 117.2005 1.360477 45 60 0 0.5 0 0 0 1 
i 13 117.2161 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 117.3064 2.64771 48 60 0 0.5 0 0 0 1 
i 13 117.3219 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 117.3614 1.038668 45 60 0 0.5 0 0 0 1 
i 14 117.3656 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 117.3759 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 117.4465 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 117.4475 2.64771 52 60 0 0.5 0 0 0 1 
i 11 117.4673 2.325902 48 60 0 0.5 0 0 0 1 
i 13 117.5067 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 117.5067 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 117.5212 1.360477 86 60 0 0.5 0 0 0 1 
i 11 117.5212 1.360477 86 60 0 0.5 0 0 0 1 
i 13 117.542 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 117.542 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 117.596 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 117.596 0.3950519 79 60 0 0.5 0 0 0 1 
i 15 117.596 0.3950519 79 60 0 0.5 0 0 0 1 
i 11 117.6085 2.325902 52 60 0 0.5 0 0 0 1 
i 10 117.6271 2.486806 89 60 0 0.5 0 0 0 1 
i 11 117.6271 2.325902 89 60 0 0.5 0 0 0 1 
i 13 117.6832 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 117.6832 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 117.7891 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 117.8389 1.360477 95 60 0 0.5 0 0 0 1 
i 11 117.8389 1.360477 95 60 0 0.5 0 0 0 1 
i 13 117.843 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 117.843 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 117.843 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 117.8472 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 117.9303 0.3950519 52 60 0 0.5 0 0 0 1 
i 11 117.9447 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 117.9489 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 117.9489 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 117.9656 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 117.9656 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 118.0081 1.682285 77 60 0 0.5 0 0 0 1 
i 13 118.0092 0.3950519 36 60 0 0.5 0 0 0 1 
i 10 118.1057 1.199573 98 60 0 0.5 0 0 0 1 
i 13 118.1503 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 118.1607 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 118.1607 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 118.1607 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 118.2396 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 118.2562 2.64771 43 60 0 0.5 0 0 0 1 
i 11 118.2562 2.64771 43 60 0 0.5 0 0 0 1 
i 13 118.2562 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 118.3974 2.64771 47 60 0 0.5 0 0 0 1 
i 11 118.3974 1.360477 47 60 0 0.5 0 0 0 1 
i 13 118.3974 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 118.4327 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 118.4711 1.360477 81 60 0 0.5 0 0 0 1 
i 13 118.4866 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 118.4908 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 118.5739 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 118.577 2.164998 84 60 0 0.5 0 0 0 1 
i 11 118.5884 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 118.5925 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 118.632 1.038668 81 60 0 0.5 0 0 0 1 
i 13 118.6528 0.3950519 36 60 0 0.5 0 0 0 1 
i 15 118.6528 0.3950519 36 60 0 0.5 0 0 0 1 
i 16 118.6528 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 118.6631 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 118.6798 1.521381 55 60 0 0.5 0 0 0 1 
i 11 118.6798 1.360477 55 60 0 0.5 0 0 0 1 
i 13 118.6798 0.3950519 55 60 0 0.5 0 0 0 1 
i 11 118.7379 2.004093 84 60 0 0.5 0 0 0 1 
i 13 118.794 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 118.794 0.3950519 40 60 0 0.5 0 0 0 1 
i 16 118.794 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 118.8043 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 118.8126 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 118.8946 1.360477 93 60 0 0.5 0 0 0 1 
i 13 118.8998 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 118.8998 0.3950519 43 60 0 0.5 0 0 0 1 
i 16 118.8998 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 118.9102 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 118.9538 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 118.9538 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 119.0005 2.64771 96 60 0 0.5 0 0 0 1 
i 13 119.041 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 119.041 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 119.0555 1.038668 93 60 0 0.5 0 0 0 1 
i 13 119.0597 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 119.0597 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 119.0763 0.3950519 48 60 0 0.5 0 0 0 1 
i 15 119.0763 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 119.0763 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 119.1344 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 119.1614 2.325902 96 60 0 0.5 0 0 0 1 
i 13 119.2175 0.3950519 52 60 0 0.5 0 0 0 1 
i 15 119.2175 0.3950519 52 60 0 0.5 0 0 0 1 
i 16 119.2175 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 119.2361 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 119.2361 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 119.3234 0.3950519 55 60 0 0.5 0 0 0 1 
i 14 119.3234 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 119.367 1.360477 38 60 0 0.5 0 0 0 1 
i 11 119.367 1.360477 38 60 0 0.5 0 0 0 1 
i 13 119.367 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 119.3773 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 119.3773 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 119.4729 4.900368 41 60 0 0.5 0 0 0 1 
i 11 119.4729 4.900368 41 60 0 0.5 0 0 0 1 
i 13 119.4729 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 119.4832 0.3950519 96 60 0 0.5 0 0 0 1 
i 10 119.5268 2.64771 79 60 0 0.5 0 0 0 1 
i 11 119.5268 2.004093 79 60 0 0.5 0 0 0 1 
i 13 119.5268 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 119.5435 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 119.668 2.64771 83 60 0 0.5 0 0 0 1 
i 11 119.668 0.7168602 83 60 0 0.5 0 0 0 1 
i 10 119.6836 1.682285 88 60 0 0.5 0 0 0 1 
i 13 119.6846 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 119.7033 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 119.7905 1.360477 50 60 0 0.5 0 0 0 1 
i 11 119.7905 1.360477 50 60 0 0.5 0 0 0 1 
i 13 119.7905 0.3950519 50 60 0 0.5 0 0 0 1 
i 11 119.8445 1.360477 88 60 0 0.5 0 0 0 1 
i 13 119.8445 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 119.8964 4.900368 53 60 0 0.5 0 0 0 1 
i 11 119.8964 4.900368 53 60 0 0.5 0 0 0 1 
i 13 119.8964 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 119.9503 2.64771 91 60 0 0.5 0 0 0 1 
i 11 119.9503 2.64771 91 60 0 0.5 0 0 0 1 
i 13 119.9503 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 120.0064 1.038668 47 60 0 0.5 0 0 0 1 
i 13 120.0106 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 120.0106 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 120.0656 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 120.0915 2.64771 95 60 0 0.5 0 0 0 1 
i 11 120.0915 1.360477 95 60 0 0.5 0 0 0 1 
i 13 120.0915 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 120.1165 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 120.1165 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 120.1268 0.3950519 96 60 0 0.5 0 0 0 1 
i 13 120.1704 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 120.1704 0.3950519 79 60 0 0.5 0 0 0 1 
i 15 120.1704 0.3950519 79 60 0 0.5 0 0 0 1 
i 16 120.1704 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 120.1871 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 120.1871 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 120.2265 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 120.3116 0.3950519 83 60 0 0.5 0 0 0 1 
i 16 120.3116 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 120.3169 2.486806 33 60 0 0.5 0 0 0 1 
i 14 120.3283 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 120.3469 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 120.3469 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 120.3469 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 120.4227 2.486806 36 60 0 0.5 0 0 0 1 
i 13 120.4341 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 120.4341 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 120.4497 0.8777643 55 60 0 0.5 0 0 0 1 
i 13 120.4778 0.3950519 33 60 0 0.5 0 0 0 1 
i 13 120.4881 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 120.4881 0.3950519 88 60 0 0.5 0 0 0 1 
i 16 120.4881 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 120.54 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 120.54 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 120.5639 2.486806 40 60 0 0.5 0 0 0 1 
i 11 120.5836 1.360477 36 60 0 0.5 0 0 0 1 
i 13 120.5836 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 120.594 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 120.594 0.3950519 91 60 0 0.5 0 0 0 1 
i 16 120.594 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 120.6106 0.3950519 55 60 0 0.5 0 0 0 1 
i 11 120.6334 1.682285 83 60 0 0.5 0 0 0 1 
i 11 120.7248 2.325902 40 60 0 0.5 0 0 0 1 
i 13 120.7248 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 120.7351 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 120.7351 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 120.7351 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 120.7404 2.486806 45 60 0 0.5 0 0 0 1 
i 10 120.7435 4.900368 77 60 0 0.5 0 0 0 1 
i 13 120.7435 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 120.7601 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 120.7704 0.3950519 96 60 0 0.5 0 0 0 1 
i 16 120.7704 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 120.7996 2.004093 33 60 0 0.5 0 0 0 1 
i 10 120.8463 2.486806 48 60 0 0.5 0 0 0 1 
i 11 120.9013 2.325902 45 60 0 0.5 0 0 0 1 
i 13 120.9013 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 120.9324 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 120.9552 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 120.9874 2.486806 52 60 0 0.5 0 0 0 1 
i 11 121.0072 1.360477 48 60 0 0.5 0 0 0 1 
i 13 121.0072 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 121.0611 1.360477 86 60 0 0.5 0 0 0 1 
i 13 121.0611 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 121.0653 4.57856 77 60 0 0.5 0 0 0 1 
i 15 121.1214 0.3950519 33 60 0 0.5 0 0 0 1 
i 11 121.1483 2.325902 52 60 0 0.5 0 0 0 1 
i 13 121.1483 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 121.1639 2.486806 57 60 0 0.5 0 0 0 1 
i 10 121.167 4.900368 89 60 0 0.5 0 0 0 1 
i 11 121.167 1.360477 89 60 0 0.5 0 0 0 1 
i 13 121.167 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 121.1836 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 121.2273 0.3950519 36 60 0 0.5 0 0 0 1 
i 14 121.2273 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 121.2376 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 121.3248 0.7168602 57 60 0 0.5 0 0 0 1 
i 13 121.3684 0.3950519 40 60 0 0.5 0 0 0 1 
i 15 121.3684 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 121.3788 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 121.3829 1.038668 86 60 0 0.5 0 0 0 1 
i 14 121.3871 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 121.4037 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 121.4037 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 121.4037 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 121.4577 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 121.4577 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 121.4846 1.360477 98 60 0 0.5 0 0 0 1 
i 11 121.4846 1.360477 98 60 0 0.5 0 0 0 1 
i 13 121.4846 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 121.5449 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 121.5449 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 121.5449 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 121.5988 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 121.5988 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 121.6508 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 121.6508 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 121.7006 1.038668 95 60 0 0.5 0 0 0 1 
i 14 121.7047 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 121.765 0.3950519 33 60 0 0.5 0 0 0 1 
i 11 121.7795 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 121.792 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 121.792 0.3950519 52 60 0 0.5 0 0 0 1 
i 15 121.792 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 121.8106 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 121.8106 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 121.8273 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 121.8273 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 121.8709 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 121.8812 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 121.8812 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 121.9684 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 121.9684 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 122.011 2.486806 81 60 0 0.5 0 0 0 1 
i 13 122.012 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 122.0224 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 122.0307 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 122.0473 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 122.1169 2.486806 84 60 0 0.5 0 0 0 1 
i 13 122.1283 0.3950519 98 60 0 0.5 0 0 0 1 
i 14 122.1283 0.3950519 98 60 0 0.5 0 0 0 1 
i 11 122.1719 2.325902 81 60 0 0.5 0 0 0 1 
i 13 122.1719 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 122.1885 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 122.1927 0.7168602 36 60 0 0.5 0 0 0 1 
i 10 122.258 2.486806 88 60 0 0.5 0 0 0 1 
i 11 122.2778 2.325902 84 60 0 0.5 0 0 0 1 
i 13 122.2778 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 122.2902 1.360477 57 60 0 0.5 0 0 0 1 
i 13 122.2944 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 122.4086 0.3950519 33 60 0 0.5 0 0 0 1 
i 14 122.4086 0.3950519 33 60 0 0.5 0 0 0 1 
i 11 122.4189 2.325902 88 60 0 0.5 0 0 0 1 
i 13 122.4189 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 122.4345 2.486806 93 60 0 0.5 0 0 0 1 
i 13 122.4356 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 122.4542 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 122.4709 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 122.5145 0.3950519 36 60 0 0.5 0 0 0 1 
i 10 122.5404 2.486806 96 60 0 0.5 0 0 0 1 
i 11 122.5954 2.325902 93 60 0 0.5 0 0 0 1 
i 13 122.5954 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 122.612 0.3950519 57 60 0 0.5 0 0 0 1 
i 11 122.6162 0.7168602 48 60 0 0.5 0 0 0 1 
i 10 122.6401 1.521381 35 60 0 0.5 0 0 0 1 
i 13 122.6557 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 122.6557 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 122.6743 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 122.6743 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 122.691 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 122.691 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 122.7013 2.325902 96 60 0 0.5 0 0 0 1 
i 13 122.7013 0.3950519 96 60 0 0.5 0 0 0 1 
i 10 122.746 1.521381 38 60 0 0.5 0 0 0 1 
i 11 122.776 3.291327 89 60 0 0.5 0 0 0 1 
i 11 122.801 1.360477 35 60 0 0.5 0 0 0 1 
i 13 122.8155 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 122.8155 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 122.8155 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 122.8321 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 122.8321 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 122.9069 1.360477 38 60 0 0.5 0 0 0 1 
i 13 122.9214 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 122.9214 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 122.9225 1.521381 43 60 0 0.5 0 0 0 1 
i 14 122.938 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 123.0625 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 123.0625 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 123.0625 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 123.0636 1.521381 47 60 0 0.5 0 0 0 1 
i 13 123.0792 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 123.0792 0.3950519 52 60 0 0.5 0 0 0 1 
i 11 123.0834 1.360477 43 60 0 0.5 0 0 0 1 
i 15 123.0978 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 123.1145 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 123.1145 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 123.1228 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 123.1695 1.521381 50 60 0 0.5 0 0 0 1 
i 11 123.2245 1.360477 47 60 0 0.5 0 0 0 1 
i 13 123.2287 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 123.239 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 123.239 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 123.239 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 123.2557 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 123.2557 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 123.3179 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 123.3304 1.360477 50 60 0 0.5 0 0 0 1 
i 13 123.3346 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 123.3449 0.3950519 96 60 0 0.5 0 0 0 1 
i 14 123.3449 0.3950519 96 60 0 0.5 0 0 0 1 
i 15 123.3449 0.3950519 96 60 0 0.5 0 0 0 1 
i 10 123.346 1.521381 55 60 0 0.5 0 0 0 1 
i 13 123.4052 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 123.4591 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 123.5069 1.360477 55 60 0 0.5 0 0 0 1 
i 13 123.5463 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 123.565 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 123.6522 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 123.7062 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 123.7415 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 123.7581 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 123.7664 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 123.7664 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 123.8287 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 123.8567 1.360477 33 60 0 0.5 0 0 0 1 
i 13 123.8723 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 123.8723 0.3950519 38 60 0 0.5 0 0 0 1 
i 15 123.8723 0.3950519 38 60 0 0.5 0 0 0 1 
i 16 123.8723 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 123.8826 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 123.9615 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 123.9615 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 123.9782 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 123.9782 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 123.9782 0.3950519 41 60 0 0.5 0 0 0 1 
i 17 123.9782 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 123.9885 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 124.0176 0.3950519 33 60 0 0.5 0 0 0 1 
i 13 124.0488 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 124.0488 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 124.0488 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 124.1027 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 124.1027 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 124.19 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 124.19 0.3950519 47 60 0 0.5 0 0 0 1 
i 18 124.19 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 124.193 1.521381 79 60 0 0.5 0 0 0 1 
i 13 124.2086 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 124.2086 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 124.2958 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 124.2958 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 124.2958 0.3950519 50 60 0 0.5 0 0 0 1 
i 16 124.2958 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 124.3342 1.521381 83 60 0 0.5 0 0 0 1 
i 13 124.3395 0.3950519 33 60 0 0.5 0 0 0 1 
i 13 124.3498 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 124.3498 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 124.3539 1.360477 79 60 0 0.5 0 0 0 1 
i 13 124.3851 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 124.3851 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 124.4017 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 124.4017 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 124.4017 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 124.4017 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 124.4401 1.521381 86 60 0 0.5 0 0 0 1 
i 1 124.4723 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 124.4723 0.3950519 55 60 0 0.5 0 0 0 1 
i 14 124.4723 0.3950519 55 60 0 0.5 0 0 0 1 
i 11 124.4951 1.360477 83 60 0 0.5 0 0 0 1 
i 13 124.5263 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 124.5263 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 124.601 1.360477 86 60 0 0.5 0 0 0 1 
i 13 124.6052 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 124.6166 1.521381 91 60 0 0.5 0 0 0 1 
i 13 124.6321 0.3950519 96 60 0 0.5 0 0 0 1 
i 14 124.6321 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 124.6613 0.3950519 33 60 0 0.5 0 0 0 1 
i 10 124.6685 1.360477 56 60 0 0.5 0 0 0 1 
i 13 124.6758 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 124.7577 1.521381 95 60 0 0.5 0 0 0 1 
i 11 124.7775 1.360477 91 60 0 0.5 0 0 0 1 
i 13 124.8169 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 124.8294 1.038668 56 60 0 0.5 0 0 0 1 
i 10 124.8636 1.521381 98 60 0 0.5 0 0 0 1 
i 11 124.9186 1.360477 95 60 0 0.5 0 0 0 1 
i 13 124.9228 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 125.0184 1.360477 34 60 0 0.5 0 0 0 1 
i 11 125.0184 1.360477 34 60 0 0.5 0 0 0 1 
i 14 125.0184 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 125.0245 1.360477 98 60 0 0.5 0 0 0 1 
i 13 125.0287 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 125.0993 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 125.1512 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 125.2405 0.3950519 95 60 0 0.5 0 0 0 1 
i 1 125.2488 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 125.2488 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 125.2488 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 125.3194 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 125.3194 0.3950519 79 60 0 0.5 0 0 0 1 
i 15 125.3194 0.3950519 79 60 0 0.5 0 0 0 1 
i 16 125.3194 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 125.3463 0.3950519 98 60 0 0.5 0 0 0 1 
i 10 125.3744 1.360477 76 60 0 0.5 0 0 0 1 
i 13 125.4605 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 125.4605 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 125.4605 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 125.5353 1.038668 76 60 0 0.5 0 0 0 1 
i 13 125.5664 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 125.5664 0.3950519 86 60 0 0.5 0 0 0 1 
i 16 125.5664 0.3950519 86 60 0 0.5 0 0 0 1 
i 18 125.5664 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 125.662 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 125.6723 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 125.6723 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 125.6723 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 125.7242 1.360477 54 60 0 0.5 0 0 0 1 
i 11 125.7242 0.7168602 54 60 0 0.5 0 0 0 1 
i 13 125.7429 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 125.7429 0.3950519 91 60 0 0.5 0 0 0 1 
i 17 125.7429 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 125.8571 0.3950519 76 60 0 0.5 0 0 0 1 
i 10 125.8654 1.360477 58 60 0 0.5 0 0 0 1 
i 13 125.8654 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 125.8654 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 125.8841 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 125.8841 0.3950519 95 60 0 0.5 0 0 0 1 
i 16 125.8841 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 125.99 0.3950519 98 60 0 0.5 0 0 0 1 
i 14 125.99 0.3950519 98 60 0 0.5 0 0 0 1 
i 15 125.99 0.3950519 98 60 0 0.5 0 0 0 1 
i 10 126.18 2.64771 35 60 0 0.5 0 0 0 1 
i 11 126.1872 1.038668 58 60 0 0.5 0 0 0 1 
i 10 126.2214 1.360477 100 60 0 0.5 0 0 0 1 
i 11 126.2412 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 126.3409 2.325902 35 60 0 0.5 0 0 0 1 
i 13 126.3409 0.3950519 35 60 0 0.5 0 0 0 1 
i 15 126.3409 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 126.3679 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 126.3824 0.3950519 100 60 0 0.5 0 0 0 1 
i 13 126.509 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 126.536 2.64771 77 60 0 0.5 0 0 0 1 
i 11 126.536 2.64771 77 60 0 0.5 0 0 0 1 
i 13 126.536 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 126.536 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 126.563 0.8777643 96 60 0 0.5 0 0 0 1 
i 13 126.563 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 126.6897 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 126.7042 0.3950519 100 60 0 0.5 0 0 0 1 
i 11 126.8848 0.3950519 96 60 0 0.5 0 0 0 1 
i 10 126.9212 1.521381 56 60 0 0.5 0 0 0 1 
i 13 126.9845 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 127.026 0.3950519 100 60 0 0.5 0 0 0 1 
i 11 127.0821 1.360477 56 60 0 0.5 0 0 0 1 
i 13 127.0821 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 127.0821 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 127.0821 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 127.1796 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 127.2419 2.64771 97 60 0 0.5 0 0 0 1 
i 11 127.2419 2.64771 97 60 0 0.5 0 0 0 1 
i 14 127.2419 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 127.4319 2.486806 34 60 0 0.5 0 0 0 1 
i 11 127.5928 2.325902 34 60 0 0.5 0 0 0 1 
i 13 127.5928 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 127.5928 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 127.6281 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 127.6281 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 127.7257 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 127.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 127.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 127.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 127.8855 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 127.9302 1.038668 39 60 0 0.5 0 0 0 1 
i 11 128.0911 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 128.1378 2.486806 54 60 0 0.5 0 0 0 1 
i 13 128.2364 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 128.2717 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 128.279 2.486806 58 60 0 0.5 0 0 0 1 
i 11 128.2987 2.004093 54 60 0 0.5 0 0 0 1 
i 13 128.2987 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 128.2987 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 128.4129 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 128.4399 2.325902 58 60 0 0.5 0 0 0 1 
i 14 128.4399 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 128.4669 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 128.5291 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 128.5291 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 128.6641 1.360477 37 60 0 0.5 0 0 0 1 
i 11 128.6641 1.360477 37 60 0 0.5 0 0 0 1 
i 10 128.879 1.360477 75 60 0 0.5 0 0 0 1 
i 13 128.8801 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 128.8801 0.3950519 34 60 0 0.5 0 0 0 1 
i 16 128.8801 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 128.9423 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 128.9849 2.486806 78 60 0 0.5 0 0 0 1 
i 16 128.9859 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 129.0399 1.038668 75 60 0 0.5 0 0 0 1 
i 14 129.0399 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 129.0835 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 129.1458 2.004093 78 60 0 0.5 0 0 0 1 
i 13 129.1458 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 129.1458 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 129.1727 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 129.5237 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 129.5859 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 129.5859 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 129.614 2.64771 32 60 0 0.5 0 0 0 1 
i 13 129.6296 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 129.6835 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 129.726 1.360477 99 60 0 0.5 0 0 0 1 
i 13 129.7271 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 129.7271 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 129.7271 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 129.7749 2.325902 32 60 0 0.5 0 0 0 1 
i 13 129.7894 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 129.8611 3.774039 39 60 0 0.5 0 0 0 1 
i 11 129.8869 1.038668 99 60 0 0.5 0 0 0 1 
i 13 129.8869 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 129.8869 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 130.022 2.325902 39 60 0 0.5 0 0 0 1 
i 10 130.0759 3.774039 77 60 0 0.5 0 0 0 1 
i 11 130.0759 3.613135 77 60 0 0.5 0 0 0 1 
i 13 130.0967 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 130.0967 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 130.2296 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 130.3438 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 130.3438 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 130.3552 2.64771 53 60 0 0.5 0 0 0 1 
i 10 130.3635 3.130422 35 60 0 0.5 0 0 0 1 
i 13 130.3707 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 130.3977 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 130.3977 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 130.3977 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 130.3977 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 130.433 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 130.4611 2.64771 56 60 0 0.5 0 0 0 1 
i 11 130.5161 2.325902 53 60 0 0.5 0 0 0 1 
i 11 130.5244 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 130.5306 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 130.622 2.325902 56 60 0 0.5 0 0 0 1 
i 13 130.7403 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 130.7818 1.360477 97 60 0 0.5 0 0 0 1 
i 11 130.7818 1.360477 97 60 0 0.5 0 0 0 1 
i 14 130.8379 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 130.8462 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 130.923 1.360477 101 60 0 0.5 0 0 0 1 
i 11 130.923 1.360477 101 60 0 0.5 0 0 0 1 
i 13 130.9438 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 130.9438 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 130.9874 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 131.0413 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 131.0766 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 131.1036 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 131.1036 0.3950519 97 60 0 0.5 0 0 0 1 
i 16 131.1036 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 131.1316 3.774039 75 60 0 0.5 0 0 0 1 
i 11 131.168 2.325902 35 60 0 0.5 0 0 0 1 
i 16 131.2448 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 131.2925 3.613135 75 60 0 0.5 0 0 0 1 
i 13 131.3839 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 131.3839 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 131.4815 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 131.4898 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 131.5874 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 131.6144 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 131.6144 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 131.631 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 131.631 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 131.6849 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 131.7472 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 131.8884 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 131.9787 3.774039 99 60 0 0.5 0 0 0 1 
i 10 132.0981 2.325902 34 60 0 0.5 0 0 0 1 
i 11 132.0981 2.325902 34 60 0 0.5 0 0 0 1 
i 13 132.0981 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 132.1251 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 132.1251 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 132.1334 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 132.1396 3.613135 99 60 0 0.5 0 0 0 1 
i 13 132.231 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 132.231 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 132.231 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 132.258 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 132.2746 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 132.3286 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 132.3369 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 132.4614 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 132.4614 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 132.5964 1.038668 39 60 0 0.5 0 0 0 1 
i 10 132.6587 0.555956 59 60 0 0.5 0 0 0 1 
i 11 132.6587 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 132.7418 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 132.7418 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 132.7771 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 132.7771 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 132.804 1.360477 54 60 0 0.5 0 0 0 1 
i 11 132.804 1.360477 54 60 0 0.5 0 0 0 1 
i 13 132.804 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 132.9016 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 132.9016 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 132.9016 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 132.9182 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 132.9452 4.900368 58 60 0 0.5 0 0 0 1 
i 11 132.9452 2.64771 58 60 0 0.5 0 0 0 1 
i 13 132.9452 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 132.9722 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 132.9722 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 133.0781 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 133.105 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 133.1539 1.521381 32 60 0 0.5 0 0 0 1 
i 10 133.239 0.7168602 80 60 0 0.5 0 0 0 1 
i 11 133.3148 1.360477 32 60 0 0.5 0 0 0 1 
i 13 133.3148 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 133.3304 1.521381 37 60 0 0.5 0 0 0 1 
i 13 133.3854 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 133.4476 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 133.4476 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 133.4913 1.360477 37 60 0 0.5 0 0 0 1 
i 13 133.4913 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 133.5452 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 133.5888 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 133.5888 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 133.6511 1.360477 78 60 0 0.5 0 0 0 1 
i 11 133.6511 1.360477 78 60 0 0.5 0 0 0 1 
i 13 133.6511 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 133.7486 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 133.7486 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 133.7486 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 133.8951 1.521381 53 60 0 0.5 0 0 0 1 
i 13 133.9584 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 133.9584 0.3950519 32 60 0 0.5 0 0 0 1 
i 17 133.9584 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 134.0009 1.199573 56 60 0 0.5 0 0 0 1 
i 13 134.029 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 134.029 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 134.056 1.360477 53 60 0 0.5 0 0 0 1 
i 13 134.056 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 134.1349 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 134.1349 0.3950519 37 60 0 0.5 0 0 0 1 
i 17 134.1349 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 134.1619 1.038668 56 60 0 0.5 0 0 0 1 
i 13 134.1619 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 134.1888 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 134.1888 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 134.2324 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 134.2511 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 134.2947 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 134.2947 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 134.3923 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 134.412 1.199573 95 60 0 0.5 0 0 0 1 
i 10 134.5117 1.360477 34 60 0 0.5 0 0 0 1 
i 10 134.6009 1.360477 73 60 0 0.5 0 0 0 1 
i 11 134.6726 1.038668 34 60 0 0.5 0 0 0 1 
i 13 134.6726 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 134.6882 1.360477 39 60 0 0.5 0 0 0 1 
i 13 134.6996 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 134.6996 0.3950519 53 60 0 0.5 0 0 0 1 
i 17 134.6996 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 134.7421 1.199573 77 60 0 0.5 0 0 0 1 
i 11 134.7619 1.360477 73 60 0 0.5 0 0 0 1 
i 13 134.7619 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 134.8055 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 134.8055 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 134.8055 0.3950519 56 60 0 0.5 0 0 0 1 
i 16 134.8055 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 134.848 1.521381 80 60 0 0.5 0 0 0 1 
i 11 134.8491 1.038668 39 60 0 0.5 0 0 0 1 
i 13 134.8491 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 134.8761 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 134.8761 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 134.8947 0.7168602 95 60 0 0.5 0 0 0 1 
i 14 134.8947 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 134.903 1.038668 77 60 0 0.5 0 0 0 1 
i 13 134.903 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 135.0089 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 135.0359 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 135.0359 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 135.2176 1.360477 54 60 0 0.5 0 0 0 1 
i 13 135.3162 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 135.3162 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 135.3307 1.038668 80 60 0 0.5 0 0 0 1 
i 10 135.3421 1.521381 94 60 0 0.5 0 0 0 1 
i 11 135.3785 1.038668 54 60 0 0.5 0 0 0 1 
i 13 135.3785 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 135.4055 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 135.448 1.199573 97 60 0 0.5 0 0 0 1 
i 13 135.4927 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 135.4927 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 135.503 1.360477 94 60 0 0.5 0 0 0 1 
i 13 135.503 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 135.5197 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 135.5466 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 135.5466 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 135.5466 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 135.5466 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 135.5675 2.486806 32 60 0 0.5 0 0 0 1 
i 11 135.5675 1.682285 32 60 0 0.5 0 0 0 1 
i 10 135.5892 1.521381 101 60 0 0.5 0 0 0 1 
i 11 135.6089 1.038668 97 60 0 0.5 0 0 0 1 
i 13 135.6089 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 135.6525 0.3950519 80 60 0 0.5 0 0 0 1 
i 17 135.6525 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 135.7439 1.360477 37 60 0 0.5 0 0 0 1 
i 11 135.7439 1.360477 37 60 0 0.5 0 0 0 1 
i 11 135.7501 1.360477 101 60 0 0.5 0 0 0 1 
i 13 135.7501 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 135.8415 2.004093 58 60 0 0.5 0 0 0 1 
i 13 135.8893 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 135.9588 1.360477 75 60 0 0.5 0 0 0 1 
i 13 136.0221 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 136.0221 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 136.0647 1.360477 78 60 0 0.5 0 0 0 1 
i 13 136.0657 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 136.1197 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 136.1466 0.3950519 94 60 0 0.5 0 0 0 1 
i 17 136.1466 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 136.1633 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 136.2256 1.038668 78 60 0 0.5 0 0 0 1 
i 13 136.2256 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 136.2525 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 136.2525 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 136.2525 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 136.3086 1.360477 53 60 0 0.5 0 0 0 1 
i 11 136.3086 1.360477 53 60 0 0.5 0 0 0 1 
i 13 136.3937 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 136.3937 0.3950519 101 60 0 0.5 0 0 0 1 
i 17 136.3937 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 136.4415 0.7168602 75 60 0 0.5 0 0 0 1 
i 13 136.5329 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 136.5329 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 136.5329 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 136.6232 2.64771 30 60 0 0.5 0 0 0 1 
i 13 136.6304 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 136.6647 1.360477 95 60 0 0.5 0 0 0 1 
i 13 136.7093 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 136.7093 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 136.7093 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 136.7633 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 136.7841 2.325902 30 60 0 0.5 0 0 0 1 
i 10 136.8058 1.360477 99 60 0 0.5 0 0 0 1 
i 13 136.8069 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 136.8256 1.038668 95 60 0 0.5 0 0 0 1 
i 13 136.8256 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 136.8692 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 136.9408 1.360477 39 60 0 0.5 0 0 0 1 
i 11 136.9667 1.038668 99 60 0 0.5 0 0 0 1 
i 13 136.9667 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 137.0103 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 137.0145 1.360477 73 60 0 0.5 0 0 0 1 
i 11 137.0145 1.360477 73 60 0 0.5 0 0 0 1 
i 11 137.1017 1.038668 39 60 0 0.5 0 0 0 1 
i 13 137.1059 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 137.1713 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 137.1765 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 137.2616 2.486806 80 60 0 0.5 0 0 0 1 
i 11 137.2616 1.682285 80 60 0 0.5 0 0 0 1 
i 13 137.2741 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 137.2741 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 137.2741 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 137.3363 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 137.3644 2.64771 51 60 0 0.5 0 0 0 1 
i 13 137.4236 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 137.4505 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 137.4505 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 137.4692 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 137.4692 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 137.4703 2.64771 54 60 0 0.5 0 0 0 1 
i 11 137.4983 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 137.5253 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 137.5408 1.360477 56 60 0 0.5 0 0 0 1 
i 13 137.5834 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 137.6103 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 137.6103 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 137.6312 2.325902 54 60 0 0.5 0 0 0 1 
i 10 137.6467 1.360477 59 60 0 0.5 0 0 0 1 
i 13 137.7495 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 137.7495 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 137.7557 1.360477 94 60 0 0.5 0 0 0 1 
i 11 137.7557 1.360477 94 60 0 0.5 0 0 0 1 
i 11 137.8076 1.038668 59 60 0 0.5 0 0 0 1 
i 13 137.8471 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 137.8771 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 137.8907 1.521381 34 60 0 0.5 0 0 0 1 
i 11 137.8907 1.360477 34 60 0 0.5 0 0 0 1 
i 14 137.8907 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 137.953 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 137.9799 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 137.9799 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 137.9966 2.64771 37 60 0 0.5 0 0 0 1 
i 11 137.9966 2.64771 37 60 0 0.5 0 0 0 1 
i 13 137.9966 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 137.9966 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 138.0027 1.360477 101 60 0 0.5 0 0 0 1 
i 11 138.0027 1.360477 101 60 0 0.5 0 0 0 1 
i 13 138.0236 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 138.0775 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 138.1211 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 138.1294 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 138.1689 1.682285 51 60 0 0.5 0 0 0 1 
i 10 138.2114 2.64771 75 60 0 0.5 0 0 0 1 
i 13 138.227 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 138.227 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 138.227 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 138.3173 2.64771 78 60 0 0.5 0 0 0 1 
i 13 138.3246 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 138.3454 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 138.3723 1.682285 75 60 0 0.5 0 0 0 1 
i 13 138.3931 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 138.4782 2.325902 78 60 0 0.5 0 0 0 1 
i 14 138.4907 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 138.5052 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 138.5343 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 138.5966 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 138.5966 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 138.6402 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 138.6661 0.555956 97 60 0 0.5 0 0 0 1 
i 13 138.6941 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 138.7211 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 138.7211 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 138.7211 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 138.7378 6.187601 58 60 0 0.5 0 0 0 1 
i 11 138.7378 1.682285 58 60 0 0.5 0 0 0 1 
i 13 138.7378 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 138.7378 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 138.8 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 138.8706 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 138.9173 1.360477 95 60 0 0.5 0 0 0 1 
i 13 138.9682 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 138.9682 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 138.9682 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 139.0585 2.64771 99 60 0 0.5 0 0 0 1 
i 11 139.0782 1.038668 95 60 0 0.5 0 0 0 1 
i 10 139.1073 1.360477 32 60 0 0.5 0 0 0 1 
i 11 139.1073 1.360477 32 60 0 0.5 0 0 0 1 
i 13 139.1073 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 139.1073 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 139.1073 0.3950519 32 60 0 0.5 0 0 0 1 
i 16 139.1073 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 139.1343 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 139.1644 2.64771 102 60 0 0.5 0 0 0 1 
i 11 139.1924 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 139.2194 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 139.2402 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 139.2672 2.64771 73 60 0 0.5 0 0 0 1 
i 11 139.2672 2.64771 73 60 0 0.5 0 0 0 1 
i 13 139.2672 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 139.2672 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 139.2838 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 139.2838 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 139.2838 0.3950519 37 60 0 0.5 0 0 0 1 
i 16 139.2838 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 139.3233 0.3950519 29 60 0 0.5 0 0 0 1 
i 11 139.3253 2.325902 102 60 0 0.5 0 0 0 1 
i 13 139.3378 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 139.3814 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 139.4 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 139.4436 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 139.4436 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 139.5412 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 139.5848 1.521381 82 60 0 0.5 0 0 0 1 
i 11 139.5848 1.360477 82 60 0 0.5 0 0 0 1 
i 14 139.5848 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 139.6451 0.7168602 29 60 0 0.5 0 0 0 1 
i 13 139.6451 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 139.6471 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 139.7468 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 139.751 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 139.8485 1.360477 53 60 0 0.5 0 0 0 1 
i 11 139.8485 1.360477 53 60 0 0.5 0 0 0 1 
i 13 139.8485 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 139.8485 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 139.8485 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 139.8485 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 139.863 1.682285 99 60 0 0.5 0 0 0 1 
i 13 139.9108 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 139.9274 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 139.9544 1.360477 56 60 0 0.5 0 0 0 1 
i 11 139.9544 1.360477 56 60 0 0.5 0 0 0 1 
i 16 139.9544 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 139.9669 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 139.9814 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 140.0083 6.187601 94 60 0 0.5 0 0 0 1 
i 11 140.0083 2.004093 94 60 0 0.5 0 0 0 1 
i 13 140.0083 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 140.0083 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 140.025 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 140.025 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 140.025 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 140.0686 0.7168602 41 60 0 0.5 0 0 0 1 
i 13 140.0686 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 140.0873 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 140.1142 2.64771 97 60 0 0.5 0 0 0 1 
i 11 140.1142 2.64771 97 60 0 0.5 0 0 0 1 
i 14 140.1142 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 140.1631 4.900368 30 60 0 0.5 0 0 0 1 
i 14 140.1848 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 140.2284 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 140.2907 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 140.2907 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 140.3032 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 140.3043 3.774039 34 60 0 0.5 0 0 0 1 
i 11 140.324 4.57856 30 60 0 0.5 0 0 0 1 
i 14 140.324 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 140.3904 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 140.4527 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 140.4652 3.613135 34 60 0 0.5 0 0 0 1 
i 13 140.4652 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 140.4652 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 140.4807 2.64771 39 60 0 0.5 0 0 0 1 
i 13 140.4921 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 140.5544 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 140.5544 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 140.5544 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 140.598 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 140.6136 0.7168602 61 60 0 0.5 0 0 0 1 
i 11 140.6416 2.325902 39 60 0 0.5 0 0 0 1 
i 13 140.6416 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 140.6416 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 140.652 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 140.6614 2.325902 35 60 0 0.5 0 0 0 1 
i 11 140.6686 4.256752 58 60 0 0.5 0 0 0 1 
i 13 140.6686 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 140.6956 1.360477 77 60 0 0.5 0 0 0 1 
i 11 140.6956 1.360477 77 60 0 0.5 0 0 0 1 
i 13 140.6956 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 140.6956 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 140.6956 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 140.7578 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 140.8015 1.360477 80 60 0 0.5 0 0 0 1 
i 11 140.8015 1.360477 80 60 0 0.5 0 0 0 1 
i 13 140.8015 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 140.8015 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 140.8015 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 140.8015 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 140.8223 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 140.8284 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 140.9043 2.64771 51 60 0 0.5 0 0 0 1 
i 13 140.9343 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 140.9676 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 141.0101 4.417656 54 60 0 0.5 0 0 0 1 
i 11 141.0652 2.325902 51 60 0 0.5 0 0 0 1 
i 13 141.0652 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 141.0652 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 141.0963 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 141.1088 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 141.1441 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 141.171 4.256752 54 60 0 0.5 0 0 0 1 
i 14 141.171 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 141.1866 2.64771 59 60 0 0.5 0 0 0 1 
i 13 141.198 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 141.2853 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 141.2956 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 141.2956 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 141.2956 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 141.3122 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 141.3122 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 141.3278 2.64771 63 60 0 0.5 0 0 0 1 
i 13 141.3392 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 141.3475 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 141.3475 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 141.4015 0.3950519 97 60 0 0.5 0 0 0 1 
i 16 141.4015 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 141.4451 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 141.4659 1.360477 35 60 0 0.5 0 0 0 1 
i 14 141.4887 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 141.5426 1.360477 101 60 0 0.5 0 0 0 1 
i 11 141.5426 1.360477 101 60 0 0.5 0 0 0 1 
i 13 141.5426 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 141.5426 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 141.5426 0.3950519 101 60 0 0.5 0 0 0 1 
i 16 141.5426 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 141.6112 0.3950519 30 60 0 0.5 0 0 0 1 
i 15 141.6112 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 141.7088 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 141.7513 2.64771 75 60 0 0.5 0 0 0 1 
i 13 141.7524 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 141.7524 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 141.7524 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 141.7877 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 141.8105 1.682285 63 60 0 0.5 0 0 0 1 
i 13 141.8147 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 141.8572 4.417656 78 60 0 0.5 0 0 0 1 
i 13 141.8686 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 141.9122 2.325902 75 60 0 0.5 0 0 0 1 
i 13 141.9122 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 141.9122 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 141.9289 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 141.9289 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 141.9289 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 141.9392 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 141.9558 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 141.9911 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 141.9984 3.774039 82 60 0 0.5 0 0 0 1 
i 11 142.0181 4.256752 78 60 0 0.5 0 0 0 1 
i 14 142.0181 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 142.0295 0.555956 92 60 0 0.5 0 0 0 1 
i 13 142.0451 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 142.1323 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 142.1593 3.613135 82 60 0 0.5 0 0 0 1 
i 13 142.1593 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 142.1593 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 142.1863 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 142.2548 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 142.261 3.934943 94 60 0 0.5 0 0 0 1 
i 11 142.3129 1.360477 59 60 0 0.5 0 0 0 1 
i 13 142.3524 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 142.3524 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 142.3524 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 142.396 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 142.4313 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 142.4583 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 142.4583 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 142.5558 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 142.5725 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 142.5828 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 142.5984 2.64771 99 60 0 0.5 0 0 0 1 
i 13 142.5995 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 142.5995 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 142.5995 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 142.6348 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 142.6348 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 142.6617 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 142.7043 4.900368 102 60 0 0.5 0 0 0 1 
i 11 142.7593 2.325902 99 60 0 0.5 0 0 0 1 
i 13 142.7593 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 142.7593 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 142.7759 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 142.8029 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 142.8237 1.360477 37 60 0 0.5 0 0 0 1 
i 11 142.8237 1.360477 37 60 0 0.5 0 0 0 1 
i 11 142.8652 4.57856 102 60 0 0.5 0 0 0 1 
i 14 142.8652 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 142.8985 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 142.8985 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 142.9649 1.360477 41 60 0 0.5 0 0 0 1 
i 11 142.9649 1.360477 41 60 0 0.5 0 0 0 1 
i 13 142.996 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 143.0396 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 143.0396 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 143.1019 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 143.1455 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 143.1455 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 143.1995 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 143.1995 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 143.1995 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 143.2264 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 143.2431 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 143.2784 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 143.2867 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 143.2867 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 143.3053 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 143.3053 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 143.3884 1.360477 53 60 0 0.5 0 0 0 1 
i 11 143.3884 1.360477 53 60 0 0.5 0 0 0 1 
i 13 143.4029 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 143.4195 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 143.4465 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 143.4465 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 143.4465 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 143.5068 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 143.5088 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 143.5421 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 143.6708 1.360477 61 60 0 0.5 0 0 0 1 
i 11 143.6708 1.360477 61 60 0 0.5 0 0 0 1 
i 13 143.6832 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 143.7102 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 143.7102 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 143.7455 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 143.7455 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 143.7736 0.8777643 32 60 0 0.5 0 0 0 1 
i 13 143.7891 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 143.8431 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 143.87 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 143.87 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 143.8794 0.8777643 35 60 0 0.5 0 0 0 1 
i 13 143.8867 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 143.8867 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 143.9303 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 143.9345 0.7168602 32 60 0 0.5 0 0 0 1 
i 13 143.949 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 143.9926 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 144.0206 1.360477 39 60 0 0.5 0 0 0 1 
i 11 144.0403 0.7168602 35 60 0 0.5 0 0 0 1 
i 13 144.0465 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 144.0465 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 144.0465 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 144.0518 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 144.0901 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 144.0943 1.360477 73 60 0 0.5 0 0 0 1 
i 11 144.0943 1.360477 73 60 0 0.5 0 0 0 1 
i 13 144.1524 0.3950519 102 60 0 0.5 0 0 0 1 
i 15 144.1524 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 144.1815 1.038668 39 60 0 0.5 0 0 0 1 
i 13 144.1857 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 144.1857 0.3950519 30 60 0 0.5 0 0 0 1 
i 18 144.1857 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 144.2127 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 144.2355 1.360477 77 60 0 0.5 0 0 0 1 
i 11 144.2355 1.360477 77 60 0 0.5 0 0 0 1 
i 13 144.2563 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 144.2563 0.3950519 32 60 0 0.5 0 0 0 1 
i 16 144.2563 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 144.3538 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 144.3622 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 144.3622 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 144.3891 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 144.4161 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 144.4161 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 144.4442 1.360477 51 60 0 0.5 0 0 0 1 
i 13 144.5033 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 144.5033 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 144.5033 0.3950519 39 60 0 0.5 0 0 0 1 
i 16 144.5033 0.3950519 39 60 0 0.5 0 0 0 1 
i 18 144.5033 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 144.5137 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 144.5303 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 144.549 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 144.5573 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 144.5573 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 144.5926 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 144.5926 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 144.6051 1.038668 51 60 0 0.5 0 0 0 1 
i 10 144.6206 0.8777643 56 60 0 0.5 0 0 0 1 
i 13 144.6362 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 144.6901 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 144.7099 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 144.7265 0.8777643 59 60 0 0.5 0 0 0 1 
i 13 144.7337 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 144.7337 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 144.7815 0.7168602 56 60 0 0.5 0 0 0 1 
i 10 144.794 1.521381 29 60 0 0.5 0 0 0 1 
i 11 144.794 1.360477 29 60 0 0.5 0 0 0 1 
i 13 144.794 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 144.796 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 144.8677 1.360477 63 60 0 0.5 0 0 0 1 
i 11 144.8874 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 144.9269 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 144.9269 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 144.9269 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 144.9414 1.360477 97 60 0 0.5 0 0 0 1 
i 11 144.9414 1.360477 97 60 0 0.5 0 0 0 1 
i 11 145.0286 1.038668 63 60 0 0.5 0 0 0 1 
i 13 145.0327 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 145.0327 0.3950519 54 60 0 0.5 0 0 0 1 
i 16 145.0327 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 145.0597 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 145.0825 1.360477 101 60 0 0.5 0 0 0 1 
i 11 145.0825 1.360477 101 60 0 0.5 0 0 0 1 
i 13 145.1033 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 145.1033 0.3950519 56 60 0 0.5 0 0 0 1 
i 17 145.1033 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 145.15 1.360477 71 60 0 0.5 0 0 0 1 
i 13 145.1573 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 145.1573 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 145.2009 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 145.2092 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 145.2092 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 145.2092 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 145.2175 1.521381 41 60 0 0.5 0 0 0 1 
i 11 145.2175 1.360477 41 60 0 0.5 0 0 0 1 
i 13 145.2175 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 145.2362 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 145.2632 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 145.2632 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 145.2912 0.8777643 75 60 0 0.5 0 0 0 1 
i 11 145.3109 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 145.3504 0.3950519 63 60 0 0.5 0 0 0 1 
i 18 145.3504 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 145.3774 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 145.4043 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 145.4043 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 145.4376 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 145.4376 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 145.4396 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 145.4396 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 145.4521 0.7168602 75 60 0 0.5 0 0 0 1 
i 10 145.4677 0.8777643 80 60 0 0.5 0 0 0 1 
i 10 145.4999 1.521381 49 60 0 0.5 0 0 0 1 
i 13 145.4999 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 145.5736 1.360477 83 60 0 0.5 0 0 0 1 
i 11 145.6286 0.7168602 80 60 0 0.5 0 0 0 1 
i 18 145.6327 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 145.7345 1.038668 83 60 0 0.5 0 0 0 1 
i 13 145.7739 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 145.7739 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 145.7739 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 145.8009 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 145.8217 1.038668 49 60 0 0.5 0 0 0 1 
i 13 145.8612 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 145.8612 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 145.8798 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 145.8798 0.3950519 78 60 0 0.5 0 0 0 1 
i 16 145.8798 0.3950519 78 60 0 0.5 0 0 0 1 
i 17 145.8798 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 145.8912 2.64771 92 60 0 0.5 0 0 0 1 
i 13 145.9068 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 145.9234 1.521381 61 60 0 0.5 0 0 0 1 
i 11 145.9234 1.360477 61 60 0 0.5 0 0 0 1 
i 13 145.9234 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 145.9504 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 145.9504 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 145.9504 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 145.9546 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 145.9971 0.8777643 95 60 0 0.5 0 0 0 1 
i 13 146.048 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 146.0521 2.325902 92 60 0 0.5 0 0 0 1 
i 13 146.0832 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 146.1165 3.774039 30 60 0 0.5 0 0 0 1 
i 11 146.1165 3.613135 30 60 0 0.5 0 0 0 1 
i 13 146.1165 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 146.1238 1.038668 53 60 0 0.5 0 0 0 1 
i 10 146.1383 0.8777643 99 60 0 0.5 0 0 0 1 
i 14 146.1435 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 146.158 0.7168602 95 60 0 0.5 0 0 0 1 
i 10 146.2411 1.521381 70 60 0 0.5 0 0 0 1 
i 11 146.2411 1.360477 70 60 0 0.5 0 0 0 1 
i 13 146.2411 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 146.2847 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 146.2992 0.7168602 99 60 0 0.5 0 0 0 1 
i 13 146.3739 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 146.3739 0.3950519 92 60 0 0.5 0 0 0 1 
i 18 146.3739 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 146.4342 2.486806 39 60 0 0.5 0 0 0 1 
i 11 146.4342 2.325902 39 60 0 0.5 0 0 0 1 
i 13 146.4342 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 146.4798 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 146.4798 0.3950519 95 60 0 0.5 0 0 0 1 
i 16 146.4798 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 146.5079 1.360477 73 60 0 0.5 0 0 0 1 
i 13 146.567 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 146.567 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 146.6065 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 146.621 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 146.621 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 146.621 0.3950519 99 60 0 0.5 0 0 0 1 
i 16 146.621 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 146.6646 5.061272 82 60 0 0.5 0 0 0 1 
i 13 146.6646 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 146.6688 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 146.7269 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 146.7269 0.3950519 102 60 0 0.5 0 0 0 1 
i 18 146.7269 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 146.7602 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 146.7602 0.3950519 30 60 0 0.5 0 0 0 1 
i 15 146.7602 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 146.8577 2.486806 51 60 0 0.5 0 0 0 1 
i 11 146.8577 2.325902 51 60 0 0.5 0 0 0 1 
i 13 146.8577 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 146.8847 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 146.9864 4.57856 82 60 0 0.5 0 0 0 1 
i 14 146.9906 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 147.0175 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 147.0778 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 147.0778 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 147.0778 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 147.2376 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 147.2812 2.486806 63 60 0 0.5 0 0 0 1 
i 11 147.2812 2.325902 63 60 0 0.5 0 0 0 1 
i 13 147.2812 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 147.2979 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 147.3082 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 147.3124 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 147.4038 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 147.4411 1.521381 104 60 0 0.5 0 0 0 1 
i 11 147.4411 1.360477 104 60 0 0.5 0 0 0 1 
i 13 147.4411 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 147.4588 1.038668 27 60 0 0.5 0 0 0 1 
i 13 147.5013 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 147.5013 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 147.5055 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 147.5594 0.555956 80 60 0 0.5 0 0 0 1 
i 11 147.5594 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 147.5636 2.486806 71 60 0 0.5 0 0 0 1 
i 13 147.5636 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 147.6612 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 147.6612 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 147.7048 2.486806 75 60 0 0.5 0 0 0 1 
i 11 147.7048 1.360477 75 60 0 0.5 0 0 0 1 
i 13 147.7048 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 147.7214 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 147.8273 1.199573 42 60 0 0.5 0 0 0 1 
i 13 147.8273 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 147.8854 2.004093 71 60 0 0.5 0 0 0 1 
i 13 147.9249 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 147.9249 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 147.9249 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 147.9415 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 147.9415 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 147.9518 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 148.0474 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 148.0474 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 148.0847 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 148.0847 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 148.1397 0.7168602 101 60 0 0.5 0 0 0 1 
i 13 148.1449 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 148.1491 0.7168602 42 60 0 0.5 0 0 0 1 
i 14 148.2072 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 148.2072 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 148.3006 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 148.3339 2.64771 29 60 0 0.5 0 0 0 1 
i 11 148.3339 2.64771 29 60 0 0.5 0 0 0 1 
i 13 148.3484 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 148.365 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 148.365 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 148.3754 3.774039 94 60 0 0.5 0 0 0 1 
i 11 148.3754 3.613135 94 60 0 0.5 0 0 0 1 
i 13 148.3754 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 148.4709 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 148.5685 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 148.5954 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 148.5954 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 148.6557 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 148.6577 3.774039 102 60 0 0.5 0 0 0 1 
i 11 148.6577 3.613135 102 60 0 0.5 0 0 0 1 
i 13 148.6577 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 148.691 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 148.7574 2.64771 41 60 0 0.5 0 0 0 1 
i 11 148.7574 2.64771 41 60 0 0.5 0 0 0 1 
i 13 148.7886 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 148.7886 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 148.7916 1.682285 83 60 0 0.5 0 0 0 1 
i 13 148.8508 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 148.9764 2.325902 70 60 0 0.5 0 0 0 1 
i 13 148.992 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 149.019 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 149.019 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 149.019 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 149.0398 2.64771 49 60 0 0.5 0 0 0 1 
i 11 149.0398 2.64771 49 60 0 0.5 0 0 0 1 
i 13 149.0792 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 149.1373 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 149.181 2.64771 53 60 0 0.5 0 0 0 1 
i 11 149.181 2.64771 53 60 0 0.5 0 0 0 1 
i 13 149.2121 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 149.2121 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 149.2391 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 149.2744 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 149.2993 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 149.2993 0.3950519 29 60 0 0.5 0 0 0 1 
i 16 149.2993 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 149.3013 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 149.3013 0.3950519 102 60 0 0.5 0 0 0 1 
i 15 149.3013 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 149.3138 0.7168602 75 60 0 0.5 0 0 0 1 
i 13 149.3346 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 149.3346 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 149.3616 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 149.4208 1.843189 37 60 0 0.5 0 0 0 1 
i 14 149.4592 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 149.4633 2.64771 61 60 0 0.5 0 0 0 1 
i 11 149.4633 1.682285 61 60 0 0.5 0 0 0 1 
i 13 149.4944 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 149.5028 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 149.5214 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 149.5962 0.7168602 83 60 0 0.5 0 0 0 1 
i 10 149.6034 2.969518 106 60 0 0.5 0 0 0 1 
i 14 149.6356 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 149.6626 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 149.6823 2.325902 90 60 0 0.5 0 0 0 1 
i 13 149.7229 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 149.7229 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 149.7229 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 149.7229 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 149.727 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 149.7643 0.3950519 106 60 0 0.5 0 0 0 1 
i 11 149.781 1.360477 70 60 0 0.5 0 0 0 1 
i 13 149.7851 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 149.8827 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 149.8827 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 149.8868 2.64771 73 60 0 0.5 0 0 0 1 
i 11 149.8868 2.64771 73 60 0 0.5 0 0 0 1 
i 10 149.8879 1.199573 32 60 0 0.5 0 0 0 1 
i 11 149.9035 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 149.9429 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 149.9449 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 150.0052 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 150.0052 0.3950519 49 60 0 0.5 0 0 0 1 
i 16 150.0052 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 150.0488 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 150.0861 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 150.1028 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 150.1464 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 150.1464 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 150.1464 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 150.165 1.682285 90 60 0 0.5 0 0 0 1 
i 14 150.165 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 150.2087 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 150.2253 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 150.3062 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 150.3062 0.3950519 94 60 0 0.5 0 0 0 1 
i 16 150.3229 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 150.3665 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 150.3706 0.7168602 32 60 0 0.5 0 0 0 1 
i 11 150.4079 2.004093 106 60 0 0.5 0 0 0 1 
i 13 150.4287 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 150.4287 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 150.4287 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 150.4838 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 150.5263 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 150.5471 0.7168602 37 60 0 0.5 0 0 0 1 
i 13 150.5866 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 150.5866 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 150.5886 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 150.5886 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 150.6488 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 150.6769 1.360477 27 60 0 0.5 0 0 0 1 
i 10 150.68 2.486806 59 60 0 0.5 0 0 0 1 
i 14 150.6924 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 150.7297 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 150.7464 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 150.7464 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 150.7464 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 150.7828 1.360477 30 60 0 0.5 0 0 0 1 
i 13 150.79 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 150.8087 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 150.8378 1.038668 27 60 0 0.5 0 0 0 1 
i 13 150.8523 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 150.8523 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 150.8689 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 150.9437 1.038668 30 60 0 0.5 0 0 0 1 
i 13 150.9498 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 151.0018 1.360477 59 60 0 0.5 0 0 0 1 
i 13 151.0018 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 151.0101 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 151.0101 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 151.0724 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 151.1004 1.360477 39 60 0 0.5 0 0 0 1 
i 11 151.1035 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 151.1596 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 151.1699 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 151.1699 0.3950519 82 60 0 0.5 0 0 0 1 
i 16 151.1699 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 151.2063 1.360477 42 60 0 0.5 0 0 0 1 
i 13 151.2322 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 151.2613 1.038668 39 60 0 0.5 0 0 0 1 
i 10 151.2644 2.325902 71 60 0 0.5 0 0 0 1 
i 13 151.2655 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 151.2924 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 151.2924 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 151.3672 1.038668 42 60 0 0.5 0 0 0 1 
i 13 151.3734 0.3950519 106 60 0 0.5 0 0 0 1 
i 11 151.3942 0.7168602 61 60 0 0.5 0 0 0 1 
i 10 151.4211 3.613135 80 60 0 0.5 0 0 0 1 
i 11 151.4211 3.613135 80 60 0 0.5 0 0 0 1 
i 13 151.4253 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 151.4336 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 151.4336 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 151.4523 0.3950519 90 60 0 0.5 0 0 0 1 
i 16 151.4523 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 151.4959 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 151.5239 1.360477 51 60 0 0.5 0 0 0 1 
i 10 151.527 2.486806 83 60 0 0.5 0 0 0 1 
i 11 151.527 2.325902 83 60 0 0.5 0 0 0 1 
i 13 151.5831 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 151.5934 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 151.5934 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 151.5934 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 151.6454 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 151.6848 1.038668 51 60 0 0.5 0 0 0 1 
i 13 151.689 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 151.716 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 151.7429 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 151.7471 1.682285 71 60 0 0.5 0 0 0 1 
i 10 151.8447 3.613135 92 60 0 0.5 0 0 0 1 
i 11 151.8447 3.613135 92 60 0 0.5 0 0 0 1 
i 13 151.8488 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 151.8738 1.360477 29 60 0 0.5 0 0 0 1 
i 11 151.8738 1.360477 29 60 0 0.5 0 0 0 1 
i 13 151.8738 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 151.8738 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 151.8738 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 151.8758 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 151.8758 0.3950519 102 60 0 0.5 0 0 0 1 
i 15 151.8758 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 151.9475 1.360477 63 60 0 0.5 0 0 0 1 
i 11 151.9505 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 151.9797 1.360477 32 60 0 0.5 0 0 0 1 
i 11 151.9797 1.360477 32 60 0 0.5 0 0 0 1 
i 13 151.9797 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 151.9797 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 152.0014 1.521381 101 60 0 0.5 0 0 0 1 
i 13 152.0066 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 152.017 0.3950519 106 60 0 0.5 0 0 0 1 
i 16 152.017 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 152.0689 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 152.1084 1.038668 63 60 0 0.5 0 0 0 1 
i 10 152.1115 2.325902 95 60 0 0.5 0 0 0 1 
i 13 152.1395 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 152.1395 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 152.1561 1.360477 37 60 0 0.5 0 0 0 1 
i 11 152.1561 1.360477 37 60 0 0.5 0 0 0 1 
i 13 152.1561 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 152.1561 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 152.1623 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 152.1665 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 152.2682 3.613135 104 60 0 0.5 0 0 0 1 
i 11 152.2682 3.613135 104 60 0 0.5 0 0 0 1 
i 13 152.2724 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 152.289 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 152.2973 1.360477 41 60 0 0.5 0 0 0 1 
i 11 152.2973 1.360477 41 60 0 0.5 0 0 0 1 
i 13 152.2973 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 152.2973 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 152.2973 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 152.371 1.360477 75 60 0 0.5 0 0 0 1 
i 13 152.3866 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 152.3866 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 152.4302 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 152.4841 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 152.4924 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 152.4924 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 152.5174 0.3950519 29 60 0 0.5 0 0 0 1 
i 11 152.5319 1.038668 75 60 0 0.5 0 0 0 1 
i 10 152.5797 1.360477 49 60 0 0.5 0 0 0 1 
i 11 152.5797 1.360477 49 60 0 0.5 0 0 0 1 
i 13 152.5797 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 152.5797 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 152.5797 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 152.59 0.3950519 104 60 0 0.5 0 0 0 1 
i 11 152.5942 1.682285 95 60 0 0.5 0 0 0 1 
i 11 152.6108 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 152.6233 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 152.7125 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 152.7209 1.360477 53 60 0 0.5 0 0 0 1 
i 11 152.7209 1.360477 53 60 0 0.5 0 0 0 1 
i 13 152.7209 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 152.7209 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 152.7209 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 152.7676 1.843189 68 60 0 0.5 0 0 0 1 
i 13 152.7998 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 152.8059 0.7168602 101 60 0 0.5 0 0 0 1 
i 14 152.8101 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 152.8101 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 152.8537 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 152.8973 1.360477 58 60 0 0.5 0 0 0 1 
i 11 152.8973 1.360477 58 60 0 0.5 0 0 0 1 
i 14 152.8973 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 152.8973 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 152.9004 1.360477 90 60 0 0.5 0 0 0 1 
i 14 152.916 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 152.9285 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 152.9295 1.521381 27 60 0 0.5 0 0 0 1 
i 13 152.9409 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 153.0032 1.360477 61 60 0 0.5 0 0 0 1 
i 11 153.0032 1.360477 61 60 0 0.5 0 0 0 1 
i 13 153.0032 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 153.0032 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 153.0302 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 153.0354 1.521381 30 60 0 0.5 0 0 0 1 
i 11 153.0613 1.038668 90 60 0 0.5 0 0 0 1 
i 11 153.0904 1.360477 27 60 0 0.5 0 0 0 1 
i 13 153.0904 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 153.0904 0.3950519 27 60 0 0.5 0 0 0 1 
i 10 153.1163 1.038668 87 60 0 0.5 0 0 0 1 
i 14 153.1277 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 153.1361 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 153.1444 1.360477 65 60 0 0.5 0 0 0 1 
i 15 153.1444 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 153.1766 1.521381 34 60 0 0.5 0 0 0 1 
i 11 153.1963 1.360477 30 60 0 0.5 0 0 0 1 
i 13 153.1963 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 153.1963 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 153.2233 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 153.2336 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 153.2336 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 153.2503 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 153.2772 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 153.3209 2.969518 70 60 0 0.5 0 0 0 1 
i 11 153.3209 2.969518 70 60 0 0.5 0 0 0 1 
i 13 153.3209 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 153.3209 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 153.3239 1.360477 102 60 0 0.5 0 0 0 1 
i 10 153.3531 1.521381 39 60 0 0.5 0 0 0 1 
i 13 153.3645 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 153.3831 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 153.4267 1.360477 73 60 0 0.5 0 0 0 1 
i 11 153.4267 1.360477 73 60 0 0.5 0 0 0 1 
i 13 153.4267 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 153.4267 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 153.4267 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 153.4537 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 153.4589 1.521381 42 60 0 0.5 0 0 0 1 
i 11 153.4662 1.038668 65 60 0 0.5 0 0 0 1 
i 11 153.4848 1.038668 102 60 0 0.5 0 0 0 1 
i 11 153.514 1.360477 39 60 0 0.5 0 0 0 1 
i 13 153.514 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 153.514 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 153.5409 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 153.5596 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 153.5721 1.038668 68 60 0 0.5 0 0 0 1 
i 11 153.599 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 153.6198 1.360477 42 60 0 0.5 0 0 0 1 
i 13 153.6198 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 153.6198 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 153.6468 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 153.6593 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 153.6738 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 153.6738 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 153.6738 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 153.7341 0.3950519 27 60 0 0.5 0 0 0 1 
i 10 153.7444 2.969518 82 60 0 0.5 0 0 0 1 
i 11 153.7444 2.969518 82 60 0 0.5 0 0 0 1 
i 13 153.7444 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 153.7444 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 153.7444 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 153.7766 1.521381 51 60 0 0.5 0 0 0 1 
i 13 153.788 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 153.8066 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 153.8399 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 153.8503 1.360477 85 60 0 0.5 0 0 0 1 
i 11 153.8503 0.7168602 85 60 0 0.5 0 0 0 1 
i 13 153.8772 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 153.8825 1.360477 54 60 0 0.5 0 0 0 1 
i 13 153.8939 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 153.9375 1.360477 51 60 0 0.5 0 0 0 1 
i 13 153.9375 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 153.9375 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 153.9645 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 153.9811 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 153.9914 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 154.0434 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 154.0589 1.521381 59 60 0 0.5 0 0 0 1 
i 13 154.0704 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 154.0973 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 154.0973 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 154.0973 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 154.1523 1.038668 89 60 0 0.5 0 0 0 1 
i 13 154.1576 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 154.1679 3.774039 94 60 0 0.5 0 0 0 1 
i 11 154.1679 3.613135 94 60 0 0.5 0 0 0 1 
i 13 154.1679 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 154.1679 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 154.1846 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 154.2001 1.521381 63 60 0 0.5 0 0 0 1 
i 11 154.2198 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 154.2198 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 154.2635 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 154.2874 1.360477 29 60 0 0.5 0 0 0 1 
i 11 154.3029 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 154.3132 1.038668 89 60 0 0.5 0 0 0 1 
i 13 154.3174 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 154.3455 2.325902 58 60 0 0.5 0 0 0 1 
i 11 154.361 1.360477 63 60 0 0.5 0 0 0 1 
i 13 154.361 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 154.361 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 154.3652 1.038668 54 60 0 0.5 0 0 0 1 
i 13 154.388 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 154.3932 2.486806 32 60 0 0.5 0 0 0 1 
i 10 154.415 1.360477 101 60 0 0.5 0 0 0 1 
i 11 154.415 1.360477 101 60 0 0.5 0 0 0 1 
i 13 154.415 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 154.415 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 154.4483 0.7168602 29 60 0 0.5 0 0 0 1 
i 13 154.4483 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 154.4483 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 154.4483 0.3950519 29 60 0 0.5 0 0 0 1 
i 16 154.4483 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 154.4825 1.521381 71 60 0 0.5 0 0 0 1 
i 13 154.4939 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 154.5209 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 154.5209 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 154.5209 0.3950519 104 60 0 0.5 0 0 0 1 
i 11 154.5541 2.325902 32 60 0 0.5 0 0 0 1 
i 13 154.5541 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 154.5541 0.3950519 32 60 0 0.5 0 0 0 1 
i 17 154.5541 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 154.5697 1.360477 37 60 0 0.5 0 0 0 1 
i 13 154.5811 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 154.6081 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 154.6081 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 154.6237 1.521381 75 60 0 0.5 0 0 0 1 
i 11 154.6434 0.7168602 71 60 0 0.5 0 0 0 1 
i 13 154.6434 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 154.7109 1.360477 41 60 0 0.5 0 0 0 1 
i 11 154.7306 1.038668 37 60 0 0.5 0 0 0 1 
i 13 154.7306 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 154.7306 0.3950519 37 60 0 0.5 0 0 0 1 
i 17 154.7306 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 154.7409 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 154.7846 1.360477 75 60 0 0.5 0 0 0 1 
i 13 154.7846 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 154.7846 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 154.8115 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 154.8157 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 154.8282 1.360477 58 60 0 0.5 0 0 0 1 
i 13 154.8282 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 154.8635 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 154.8718 0.7168602 41 60 0 0.5 0 0 0 1 
i 13 154.8718 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 154.8718 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 154.8718 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 154.8718 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 154.906 1.521381 83 60 0 0.5 0 0 0 1 
i 13 154.9507 0.3950519 25 60 0 0.5 0 0 0 1 
i 10 154.9932 1.360477 49 60 0 0.5 0 0 0 1 
i 13 155.0046 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 155.0316 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 155.0316 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 155.0472 1.521381 87 60 0 0.5 0 0 0 1 
i 13 155.0586 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 155.0669 1.360477 83 60 0 0.5 0 0 0 1 
i 14 155.0669 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 155.0919 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 155.1116 0.3950519 25 60 0 0.5 0 0 0 1 
i 10 155.1344 1.360477 53 60 0 0.5 0 0 0 1 
i 10 155.1531 1.521381 90 60 0 0.5 0 0 0 1 
i 11 155.1541 1.038668 49 60 0 0.5 0 0 0 1 
i 13 155.1541 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 155.1541 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 155.1541 0.3950519 49 60 0 0.5 0 0 0 1 
i 17 155.1541 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 155.1645 0.3950519 104 60 0 0.5 0 0 0 1 
i 11 155.1853 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 155.1978 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 155.2081 1.360477 87 60 0 0.5 0 0 0 1 
i 14 155.2081 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 155.2122 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 155.2517 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 155.287 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 155.2953 1.038668 53 60 0 0.5 0 0 0 1 
i 13 155.2953 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 155.2953 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 155.2953 0.3950519 53 60 0 0.5 0 0 0 1 
i 17 155.2953 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 155.314 1.360477 90 60 0 0.5 0 0 0 1 
i 13 155.314 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 155.314 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 155.3295 1.521381 95 60 0 0.5 0 0 0 1 
i 10 155.3431 1.360477 27 60 0 0.5 0 0 0 1 
i 11 155.3431 1.360477 27 60 0 0.5 0 0 0 1 
i 10 155.3731 0.7168602 78 60 0 0.5 0 0 0 1 
i 13 155.3742 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 155.4168 0.555956 61 60 0 0.5 0 0 0 1 
i 13 155.4282 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 155.4551 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 155.4551 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 155.4718 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 155.4718 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 155.4718 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 155.5154 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 155.5579 1.360477 65 60 0 0.5 0 0 0 1 
i 10 155.5766 1.521381 102 60 0 0.5 0 0 0 1 
i 11 155.5777 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 155.5777 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 155.5777 0.3950519 61 60 0 0.5 0 0 0 1 
i 16 155.5777 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 155.6088 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 155.6213 0.3950519 44 60 0 0.5 0 0 0 1 
i 10 155.6638 2.486806 68 60 0 0.5 0 0 0 1 
i 14 155.6649 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 155.6752 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 155.6919 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 155.7105 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 155.7178 1.521381 106 60 0 0.5 0 0 0 1 
i 11 155.7188 1.038668 65 60 0 0.5 0 0 0 1 
i 14 155.7188 0.3950519 65 60 0 0.5 0 0 0 1 
i 17 155.7188 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 155.7375 1.360477 102 60 0 0.5 0 0 0 1 
i 13 155.7375 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 155.7375 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 155.7666 1.360477 39 60 0 0.5 0 0 0 1 
i 11 155.7666 1.360477 39 60 0 0.5 0 0 0 1 
i 10 155.7822 0.3950519 44 60 0 0.5 0 0 0 1 
i 10 155.7925 1.199573 99 60 0 0.5 0 0 0 1 
i 11 155.8122 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 155.8247 2.325902 68 60 0 0.5 0 0 0 1 
i 14 155.8247 0.3950519 68 60 0 0.5 0 0 0 1 
i 17 155.8247 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 155.8403 1.360477 73 60 0 0.5 0 0 0 1 
i 13 155.8414 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 155.8414 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 155.8517 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 155.8559 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 155.8725 2.64771 42 60 0 0.5 0 0 0 1 
i 11 155.8725 2.64771 42 60 0 0.5 0 0 0 1 
i 11 155.8787 1.360477 106 60 0 0.5 0 0 0 1 
i 13 155.8787 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 155.8787 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 155.8953 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 155.8953 0.3950519 70 60 0 0.5 0 0 0 1 
i 16 155.8953 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 155.9389 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 155.9534 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 155.9576 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 156.0012 0.7168602 73 60 0 0.5 0 0 0 1 
i 13 156.0012 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 156.0012 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 156.0012 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 156.049 1.360477 47 60 0 0.5 0 0 0 1 
i 11 156.049 1.038668 47 60 0 0.5 0 0 0 1 
i 10 156.0874 1.360477 80 60 0 0.5 0 0 0 1 
i 13 156.0884 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 156.0884 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 156.0926 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 156.0988 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 156.1154 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 156.1341 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 156.1902 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 156.1943 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 156.2483 1.038668 80 60 0 0.5 0 0 0 1 
i 13 156.2483 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 156.2483 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 156.2483 0.3950519 80 60 0 0.5 0 0 0 1 
i 17 156.2483 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 156.2638 1.360477 85 60 0 0.5 0 0 0 1 
i 13 156.2752 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 156.296 1.360477 54 60 0 0.5 0 0 0 1 
i 11 156.296 1.360477 54 60 0 0.5 0 0 0 1 
i 13 156.3085 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 156.3188 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 156.3188 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 156.3188 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 156.3511 1.199573 51 60 0 0.5 0 0 0 1 
i 13 156.3625 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 156.3811 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 156.3988 1.521381 25 60 0 0.5 0 0 0 1 
i 10 156.405 1.360477 89 60 0 0.5 0 0 0 1 
i 10 156.4144 1.682285 30 60 0 0.5 0 0 0 1 
i 13 156.4144 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 156.4247 1.038668 85 60 0 0.5 0 0 0 1 
i 13 156.4247 0.3950519 85 60 0 0.5 0 0 0 1 
i 17 156.4247 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 156.4559 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 156.4683 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 156.4725 1.360477 59 60 0 0.5 0 0 0 1 
i 11 156.4725 1.360477 59 60 0 0.5 0 0 0 1 
i 13 156.485 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 156.5109 0.555956 92 60 0 0.5 0 0 0 1 
i 13 156.512 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 156.512 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 156.5223 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 156.54 1.521381 29 60 0 0.5 0 0 0 1 
i 11 156.5597 1.360477 25 60 0 0.5 0 0 0 1 
i 11 156.5659 0.7168602 89 60 0 0.5 0 0 0 1 
i 13 156.5659 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 156.5659 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 156.597 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 156.6137 1.360477 63 60 0 0.5 0 0 0 1 
i 11 156.6137 1.360477 63 60 0 0.5 0 0 0 1 
i 13 156.6178 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 156.6178 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 156.6448 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 156.6718 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 156.6718 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 156.6718 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 156.6718 0.3950519 92 60 0 0.5 0 0 0 1 
i 16 156.6718 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 156.7009 1.360477 29 60 0 0.5 0 0 0 1 
i 10 156.7165 1.521381 34 60 0 0.5 0 0 0 1 
i 13 156.732 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 156.7362 1.360477 30 60 0 0.5 0 0 0 1 
i 13 156.7424 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 156.7424 0.3950519 94 60 0 0.5 0 0 0 1 
i 17 156.7424 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 156.7943 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 156.8224 1.521381 37 60 0 0.5 0 0 0 1 
i 10 156.8285 1.360477 101 60 0 0.5 0 0 0 1 
i 11 156.8338 0.7168602 51 60 0 0.5 0 0 0 1 
i 13 156.8379 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 156.8774 1.038668 34 60 0 0.5 0 0 0 1 
i 13 156.8815 0.3950519 25 60 0 0.5 0 0 0 1 
i 15 156.8815 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 156.8919 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 156.9344 2.486806 104 60 0 0.5 0 0 0 1 
i 13 156.9355 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 156.9355 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 156.9833 1.360477 37 60 0 0.5 0 0 0 1 
i 11 156.9894 1.038668 101 60 0 0.5 0 0 0 1 
i 13 156.9894 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 156.9894 0.3950519 101 60 0 0.5 0 0 0 1 
i 17 156.9894 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 157.0144 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 157.0227 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 157.0227 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 157.0372 1.360477 75 60 0 0.5 0 0 0 1 
i 11 157.0372 1.360477 75 60 0 0.5 0 0 0 1 
i 15 157.058 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 157.0683 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 157.0953 0.7168602 104 60 0 0.5 0 0 0 1 
i 13 157.0953 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 157.0953 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 157.0953 0.3950519 104 60 0 0.5 0 0 0 1 
i 16 157.0953 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 157.112 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 157.112 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 157.14 1.521381 46 60 0 0.5 0 0 0 1 
i 10 157.1431 2.64771 78 60 0 0.5 0 0 0 1 
i 11 157.1431 1.038668 78 60 0 0.5 0 0 0 1 
i 13 157.1556 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 157.1992 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 157.1992 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 157.2095 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 157.2459 1.521381 49 60 0 0.5 0 0 0 1 
i 13 157.2615 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 157.3009 1.360477 46 60 0 0.5 0 0 0 1 
i 13 157.3051 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 157.3051 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 157.3051 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 157.359 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 157.386 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 157.3871 8.601164 53 60 0 0.5 0 0 0 1 
i 11 157.4068 1.038668 49 60 0 0.5 0 0 0 1 
i 13 157.4379 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 157.4607 1.360477 87 60 0 0.5 0 0 0 1 
i 11 157.4607 1.360477 87 60 0 0.5 0 0 0 1 
i 13 157.4649 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 157.4815 0.3950519 42 60 0 0.5 0 0 0 1 
i 15 157.4815 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 157.4877 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 157.5252 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 157.5355 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 157.548 1.038668 53 60 0 0.5 0 0 0 1 
i 10 157.5635 1.521381 58 60 0 0.5 0 0 0 1 
i 10 157.5666 2.64771 90 60 0 0.5 0 0 0 1 
i 11 157.5666 2.64771 90 60 0 0.5 0 0 0 1 
i 13 157.5791 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 157.6227 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 157.6331 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 157.6663 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 157.6964 0.7168602 80 60 0 0.5 0 0 0 1 
i 13 157.7016 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 157.7244 1.360477 58 60 0 0.5 0 0 0 1 
i 13 157.7286 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 157.7286 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 157.7389 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 157.7431 1.360477 95 60 0 0.5 0 0 0 1 
i 11 157.7431 1.360477 95 60 0 0.5 0 0 0 1 
i 10 157.7442 1.199573 54 60 0 0.5 0 0 0 1 
i 13 157.7556 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 157.7567 1.360477 27 60 0 0.5 0 0 0 1 
i 13 157.7826 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 157.7826 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 157.8095 0.555956 106 60 0 0.5 0 0 0 1 
i 13 157.8095 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 157.8106 1.521381 65 60 0 0.5 0 0 0 1 
i 13 157.8428 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 157.8698 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 157.8698 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 157.8843 1.360477 99 60 0 0.5 0 0 0 1 
i 11 157.8843 1.360477 99 60 0 0.5 0 0 0 1 
i 14 157.8884 0.3950519 90 60 0 0.5 0 0 0 1 
i 15 157.9051 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 157.9176 1.038668 27 60 0 0.5 0 0 0 1 
i 10 157.9331 1.360477 32 60 0 0.5 0 0 0 1 
i 13 157.9487 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 157.9715 1.360477 65 60 0 0.5 0 0 0 1 
i 10 157.9871 1.521381 70 60 0 0.5 0 0 0 1 
i 13 158.0026 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 158.0463 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 158.0463 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 158.0607 1.360477 104 60 0 0.5 0 0 0 1 
i 13 158.0649 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 158.0649 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 158.093 1.521381 73 60 0 0.5 0 0 0 1 
i 11 158.094 1.038668 32 60 0 0.5 0 0 0 1 
i 13 158.1085 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 158.1252 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 158.148 1.360477 70 60 0 0.5 0 0 0 1 
i 10 158.1666 1.360477 107 60 0 0.5 0 0 0 1 
i 11 158.1666 1.360477 107 60 0 0.5 0 0 0 1 
i 11 158.1791 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 158.1791 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 158.1802 1.360477 39 60 0 0.5 0 0 0 1 
i 13 158.2061 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 158.2061 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 158.2269 0.7168602 54 60 0 0.5 0 0 0 1 
i 13 158.2394 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 158.2394 0.3950519 27 60 0 0.5 0 0 0 1 
i 10 158.2508 7.31393 41 60 0 0.5 0 0 0 1 
i 11 158.2539 1.360477 73 60 0 0.5 0 0 0 1 
i 13 158.2663 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 158.2933 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 158.2933 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 158.2933 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 158.3411 1.038668 39 60 0 0.5 0 0 0 1 
i 10 158.3567 1.360477 44 60 0 0.5 0 0 0 1 
i 13 158.3722 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 158.3826 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 158.4106 1.521381 82 60 0 0.5 0 0 0 1 
i 11 158.4117 1.038668 41 60 0 0.5 0 0 0 1 
i 13 158.4158 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 158.4158 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 158.4262 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 158.4303 1.360477 78 60 0 0.5 0 0 0 1 
i 10 158.4625 1.360477 47 60 0 0.5 0 0 0 1 
i 13 158.4698 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 158.4698 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 158.4698 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 158.4729 0.8777643 102 60 0 0.5 0 0 0 1 
i 14 158.4884 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 158.5134 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 158.5165 1.521381 85 60 0 0.5 0 0 0 1 
i 11 158.5176 1.038668 44 60 0 0.5 0 0 0 1 
i 13 158.532 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 158.5715 1.038668 82 60 0 0.5 0 0 0 1 
i 13 158.5757 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 158.5757 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 158.6037 1.360477 51 60 0 0.5 0 0 0 1 
i 11 158.6234 1.038668 47 60 0 0.5 0 0 0 1 
i 11 158.6338 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 158.6577 8.601164 89 60 0 0.5 0 0 0 1 
i 13 158.6629 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 158.6629 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 158.6774 1.360477 85 60 0 0.5 0 0 0 1 
i 13 158.6899 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 158.7085 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 158.7168 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 158.7335 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 158.7335 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 158.7521 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 158.7521 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 158.7646 1.038668 51 60 0 0.5 0 0 0 1 
i 10 158.7802 1.360477 56 60 0 0.5 0 0 0 1 
i 10 158.8124 2.64771 25 60 0 0.5 0 0 0 1 
i 11 158.8124 2.64771 25 60 0 0.5 0 0 0 1 
i 13 158.8124 0.3950519 25 60 0 0.5 0 0 0 1 
i 11 158.8186 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 158.8341 1.521381 94 60 0 0.5 0 0 0 1 
i 11 158.8352 7.153026 53 60 0 0.5 0 0 0 1 
i 13 158.8394 0.3950519 44 60 0 0.5 0 0 0 1 
i 14 158.8394 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 158.8497 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 158.8777 7.957547 77 60 0 0.5 0 0 0 1 
i 10 158.8861 1.360477 59 60 0 0.5 0 0 0 1 
i 13 158.8933 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 158.9369 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 158.9411 1.038668 56 60 0 0.5 0 0 0 1 
i 13 158.9453 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 158.9453 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 158.9536 6.187601 29 60 0 0.5 0 0 0 1 
i 11 158.9536 6.187601 29 60 0 0.5 0 0 0 1 
i 13 158.9536 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 158.9556 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 158.9889 2.64771 30 60 0 0.5 0 0 0 1 
i 11 158.9889 1.360477 30 60 0 0.5 0 0 0 1 
i 13 158.9889 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 158.995 1.360477 94 60 0 0.5 0 0 0 1 
i 13 158.9992 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 158.9992 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 158.9992 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 159.0262 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 159.0272 1.360477 63 60 0 0.5 0 0 0 1 
i 11 159.047 1.038668 59 60 0 0.5 0 0 0 1 
i 10 159.0812 8.44026 101 60 0 0.5 0 0 0 1 
i 14 159.0864 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 159.1009 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 159.1134 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 159.13 2.64771 34 60 0 0.5 0 0 0 1 
i 11 159.13 2.64771 34 60 0 0.5 0 0 0 1 
i 13 159.13 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 159.132 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 159.1404 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 159.1404 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 159.157 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 159.157 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 159.1757 0.3950519 90 60 0 0.5 0 0 0 1 
i 15 159.1757 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 159.1882 1.038668 63 60 0 0.5 0 0 0 1 
i 10 159.2037 1.360477 68 60 0 0.5 0 0 0 1 
i 13 159.2193 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 159.2359 2.64771 37 60 0 0.5 0 0 0 1 
i 11 159.2359 2.64771 37 60 0 0.5 0 0 0 1 
i 13 159.2359 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 159.2421 8.118451 101 60 0 0.5 0 0 0 1 
i 10 159.2577 1.521381 106 60 0 0.5 0 0 0 1 
i 10 159.2618 1.199573 97 60 0 0.5 0 0 0 1 
i 10 159.3096 1.360477 71 60 0 0.5 0 0 0 1 
i 13 159.3168 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 159.3168 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 159.3168 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 159.3605 0.7168602 77 60 0 0.5 0 0 0 1 
i 13 159.3605 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 159.3646 1.038668 68 60 0 0.5 0 0 0 1 
i 13 159.3688 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 159.3688 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 159.3771 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 159.3958 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 159.4124 1.038668 42 60 0 0.5 0 0 0 1 
i 11 159.4124 1.038668 42 60 0 0.5 0 0 0 1 
i 13 159.4124 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 159.4186 1.360477 106 60 0 0.5 0 0 0 1 
i 10 159.4508 1.360477 75 60 0 0.5 0 0 0 1 
i 13 159.456 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 159.456 0.3950519 25 60 0 0.5 0 0 0 1 
i 16 159.456 0.3950519 25 60 0 0.5 0 0 0 1 
i 11 159.4622 4.256752 89 60 0 0.5 0 0 0 1 
i 11 159.4705 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 159.51 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 159.51 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 159.5369 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 159.5536 0.3950519 46 60 0 0.5 0 0 0 1 
i 10 159.5536 2.64771 46 60 0 0.5 0 0 0 1 
i 11 159.5536 2.64771 46 60 0 0.5 0 0 0 1 
i 13 159.5639 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 159.5639 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 159.5639 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 159.5972 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 159.5972 0.3950519 29 60 0 0.5 0 0 0 1 
i 16 159.5972 0.3950519 29 60 0 0.5 0 0 0 1 
i 11 159.6117 1.038668 75 60 0 0.5 0 0 0 1 
i 10 159.6272 1.360477 80 60 0 0.5 0 0 0 1 
i 13 159.6325 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 159.6325 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 159.6428 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 159.6595 2.64771 49 60 0 0.5 0 0 0 1 
i 11 159.6595 2.64771 49 60 0 0.5 0 0 0 1 
i 13 159.6595 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 159.6864 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 159.6864 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 159.6989 5.865793 41 60 0 0.5 0 0 0 1 
i 13 159.7404 0.3950519 106 60 0 0.5 0 0 0 1 
i 15 159.7404 0.3950519 106 60 0 0.5 0 0 0 1 
i 11 159.7445 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 159.7737 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 159.7737 0.3950519 34 60 0 0.5 0 0 0 1 
i 16 159.7737 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 159.784 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 159.7882 1.038668 80 60 0 0.5 0 0 0 1 
i 14 159.7923 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 159.8006 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 159.8193 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 159.8359 2.64771 54 60 0 0.5 0 0 0 1 
i 11 159.8359 1.360477 54 60 0 0.5 0 0 0 1 
i 13 159.8359 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 159.8743 1.360477 87 60 0 0.5 0 0 0 1 
i 13 159.8795 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 159.8795 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 159.8795 0.3950519 37 60 0 0.5 0 0 0 1 
i 16 159.8795 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 159.9335 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 159.9335 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 159.9605 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 159.9771 2.64771 58 60 0 0.5 0 0 0 1 
i 11 159.9771 2.64771 58 60 0 0.5 0 0 0 1 
i 13 159.9771 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 160.0041 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 160.0207 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 160.0352 1.038668 87 60 0 0.5 0 0 0 1 
i 10 160.0549 1.038668 83 60 0 0.5 0 0 0 1 
i 13 160.056 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 160.056 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 160.0633 6.348506 65 60 0 0.5 0 0 0 1 
i 13 160.0663 0.3950519 97 60 0 0.5 0 0 0 1 
i 11 160.083 1.360477 61 60 0 0.5 0 0 0 1 
i 13 160.083 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 160.0996 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 160.11 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 160.11 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 160.1141 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 160.1567 1.360477 95 60 0 0.5 0 0 0 1 
i 16 160.1972 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 160.1972 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 160.1972 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 160.2075 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 160.2117 1.199573 92 60 0 0.5 0 0 0 1 
i 11 160.2117 1.038668 92 60 0 0.5 0 0 0 1 
i 14 160.2158 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 160.2242 2.64771 65 60 0 0.5 0 0 0 1 
i 13 160.2242 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 160.2408 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 160.2439 2.486806 61 60 0 0.5 0 0 0 1 
i 13 160.2761 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 160.2978 1.360477 99 60 0 0.5 0 0 0 1 
i 13 160.3031 0.3950519 49 60 0 0.5 0 0 0 1 
i 16 160.3031 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 160.3031 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 160.3176 1.038668 95 60 0 0.5 0 0 0 1 
i 11 160.3259 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 160.357 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 160.357 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 160.384 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 160.4006 2.64771 70 60 0 0.5 0 0 0 1 
i 11 160.4006 1.360477 70 60 0 0.5 0 0 0 1 
i 13 160.4006 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 160.4173 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 160.4204 2.325902 66 60 0 0.5 0 0 0 1 
i 13 160.4276 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 160.4276 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 160.4443 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 160.4443 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 160.4443 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 160.4587 1.038668 99 60 0 0.5 0 0 0 1 
i 10 160.4743 1.360477 104 60 0 0.5 0 0 0 1 
i 13 160.4795 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 160.4795 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 160.5065 2.64771 73 60 0 0.5 0 0 0 1 
i 11 160.5065 2.64771 73 60 0 0.5 0 0 0 1 
i 13 160.5065 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 160.5232 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 160.5376 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 160.5802 1.360477 107 60 0 0.5 0 0 0 1 
i 11 160.5813 0.3950519 66 60 0 0.5 0 0 0 1 
i 11 160.5979 1.038668 30 60 0 0.5 0 0 0 1 
i 13 160.6207 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 160.6207 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 160.6207 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 160.6352 1.038668 104 60 0 0.5 0 0 0 1 
i 14 160.6394 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 160.6394 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 160.6477 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 160.6643 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 160.683 2.64771 78 60 0 0.5 0 0 0 1 
i 11 160.683 1.360477 78 60 0 0.5 0 0 0 1 
i 13 160.683 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 160.7266 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 160.7411 1.038668 107 60 0 0.5 0 0 0 1 
i 13 160.7432 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 160.7432 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 160.7805 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 160.8242 2.64771 82 60 0 0.5 0 0 0 1 
i 11 160.8242 2.64771 82 60 0 0.5 0 0 0 1 
i 13 160.8242 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 160.8408 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 160.8511 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 160.8511 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 160.8678 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 160.8678 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 160.8678 0.3950519 65 60 0 0.5 0 0 0 1 
i 16 160.8678 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 160.8844 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 160.8844 0.3950519 29 60 0 0.5 0 0 0 1 
i 16 160.9031 0.3950519 66 60 0 0.5 0 0 0 1 
i 14 160.9197 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 160.93 2.64771 85 60 0 0.5 0 0 0 1 
i 11 160.93 1.360477 85 60 0 0.5 0 0 0 1 
i 13 160.93 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 160.9467 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 160.957 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 160.957 0.3950519 104 60 0 0.5 0 0 0 1 
i 11 160.9695 5.865793 77 60 0 0.5 0 0 0 1 
i 11 161.0214 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 161.0443 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 161.0443 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 161.0443 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 161.0609 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 161.0609 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 161.0629 0.3950519 107 60 0 0.5 0 0 0 1 
i 14 161.0629 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 161.0712 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 161.0879 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 161.1065 2.64771 90 60 0 0.5 0 0 0 1 
i 11 161.1065 2.64771 90 60 0 0.5 0 0 0 1 
i 13 161.1065 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 161.1232 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 161.1501 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 161.1501 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 161.1501 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 161.1668 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 161.1668 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 161.1823 0.7168602 42 60 0 0.5 0 0 0 1 
i 11 161.2249 1.682285 66 60 0 0.5 0 0 0 1 
i 10 161.2477 2.64771 94 60 0 0.5 0 0 0 1 
i 11 161.2477 1.360477 94 60 0 0.5 0 0 0 1 
i 13 161.2477 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 161.2643 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 161.2913 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 161.2913 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 161.2965 1.360477 27 60 0 0.5 0 0 0 1 
i 13 161.308 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 161.308 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 161.3266 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 161.3266 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 161.3266 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 161.3536 2.64771 97 60 0 0.5 0 0 0 1 
i 11 161.3536 2.64771 97 60 0 0.5 0 0 0 1 
i 13 161.3536 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 161.3702 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 161.445 1.038668 54 60 0 0.5 0 0 0 1 
i 11 161.4575 1.038668 27 60 0 0.5 0 0 0 1 
i 13 161.4575 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 161.4678 0.3950519 82 60 0 0.5 0 0 0 1 
i 16 161.4678 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 161.473 1.360477 32 60 0 0.5 0 0 0 1 
i 13 161.4844 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 161.4844 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 161.4948 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 161.5114 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 161.528 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 161.5467 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 161.5737 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 161.5737 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 161.5737 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 161.5789 1.360477 35 60 0 0.5 0 0 0 1 
i 13 161.5903 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 161.5903 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 161.6339 1.038668 32 60 0 0.5 0 0 0 1 
i 13 161.6339 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 161.6651 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 161.6712 2.64771 106 60 0 0.5 0 0 0 1 
i 11 161.6712 2.64771 106 60 0 0.5 0 0 0 1 
i 13 161.6712 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 161.6879 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 161.692 1.038668 61 60 0 0.5 0 0 0 1 
i 13 161.7148 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 161.7148 0.3950519 89 60 0 0.5 0 0 0 1 
i 16 161.7148 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 161.7201 1.360477 39 60 0 0.5 0 0 0 1 
i 13 161.7315 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 161.7315 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 161.7398 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 161.7501 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 161.7501 0.3950519 90 60 0 0.5 0 0 0 1 
i 16 161.7501 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 161.7668 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 161.7937 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 161.881 1.038668 39 60 0 0.5 0 0 0 1 
i 13 161.881 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 161.8913 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 161.8913 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 161.8913 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 161.8965 1.360477 44 60 0 0.5 0 0 0 1 
i 13 161.908 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 161.908 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 161.9349 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 161.9516 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 161.9702 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 161.9972 0.3950519 97 60 0 0.5 0 0 0 1 
i 16 161.9972 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 162.0024 1.360477 47 60 0 0.5 0 0 0 1 
i 11 162.0097 1.038668 70 60 0 0.5 0 0 0 1 
i 14 162.0138 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 162.0575 1.038668 44 60 0 0.5 0 0 0 1 
i 13 162.0575 0.3950519 44 60 0 0.5 0 0 0 1 
i 11 162.0616 0.7168602 35 60 0 0.5 0 0 0 1 
i 13 162.1011 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 162.1011 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 162.1011 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 162.1114 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 162.1384 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 162.1384 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 162.1384 0.3950519 101 60 0 0.5 0 0 0 1 
i 16 162.1384 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 162.1436 1.360477 51 60 0 0.5 0 0 0 1 
i 13 162.155 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 162.155 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 162.1633 1.038668 47 60 0 0.5 0 0 0 1 
i 13 162.1633 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 162.1717 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 162.1717 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 162.1903 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 162.2173 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 162.2775 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 162.2775 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 162.2775 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 162.292 1.038668 78 60 0 0.5 0 0 0 1 
i 11 162.3045 1.038668 51 60 0 0.5 0 0 0 1 
i 13 162.3045 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 162.3148 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 162.3148 0.3950519 106 60 0 0.5 0 0 0 1 
i 16 162.3148 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 162.3201 1.360477 56 60 0 0.5 0 0 0 1 
i 14 162.3315 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 162.3346 1.843189 102 60 0 0.5 0 0 0 1 
i 10 162.3523 2.64771 25 60 0 0.5 0 0 0 1 
i 11 162.3523 2.64771 25 60 0 0.5 0 0 0 1 
i 13 162.3585 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 162.3751 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 162.3834 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 162.3937 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 162.426 1.360477 59 60 0 0.5 0 0 0 1 
i 13 162.4374 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 162.4374 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 162.481 1.038668 56 60 0 0.5 0 0 0 1 
i 13 162.481 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 162.4955 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 162.5246 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 162.5246 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 162.5246 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 162.5288 2.64771 30 60 0 0.5 0 0 0 1 
i 11 162.5288 2.64771 30 60 0 0.5 0 0 0 1 
i 13 162.5349 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 162.5391 1.038668 85 60 0 0.5 0 0 0 1 
i 10 162.5671 1.360477 63 60 0 0.5 0 0 0 1 
i 13 162.5785 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 162.5785 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 162.5869 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 162.5952 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 162.5952 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 162.5952 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 162.6138 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 162.6408 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 162.6699 2.64771 34 60 0 0.5 0 0 0 1 
i 11 162.6699 2.64771 34 60 0 0.5 0 0 0 1 
i 13 162.6741 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 162.7011 0.3950519 44 60 0 0.5 0 0 0 1 
i 14 162.7011 0.3950519 44 60 0 0.5 0 0 0 1 
i 15 162.7011 0.3950519 44 60 0 0.5 0 0 0 1 
i 11 162.728 1.038668 63 60 0 0.5 0 0 0 1 
i 13 162.728 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 162.7436 1.360477 68 60 0 0.5 0 0 0 1 
i 13 162.755 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 162.755 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 162.7758 2.64771 37 60 0 0.5 0 0 0 1 
i 11 162.7758 2.64771 37 60 0 0.5 0 0 0 1 
i 13 162.782 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 162.7986 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 162.807 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 162.807 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 162.8153 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 162.8173 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 162.8495 1.360477 71 60 0 0.5 0 0 0 1 
i 13 162.8506 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 162.8567 1.038668 94 60 0 0.5 0 0 0 1 
i 14 162.8609 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 162.9045 1.038668 68 60 0 0.5 0 0 0 1 
i 13 162.9045 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 162.9087 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 162.9481 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 162.9481 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 162.9481 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 162.9523 2.64771 42 60 0 0.5 0 0 0 1 
i 11 162.9523 2.64771 42 60 0 0.5 0 0 0 1 
i 13 162.9585 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 162.9907 1.360477 75 60 0 0.5 0 0 0 1 
i 13 162.9917 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 163.0021 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 163.0021 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 163.0104 1.038668 71 60 0 0.5 0 0 0 1 
i 13 163.0104 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 163.0187 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 163.0187 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 163.0374 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 163.0374 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 163.0935 2.64771 46 60 0 0.5 0 0 0 1 
i 11 163.0935 2.64771 46 60 0 0.5 0 0 0 1 
i 13 163.0976 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 163.1204 3.291327 65 60 0 0.5 0 0 0 1 
i 13 163.1246 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 163.1246 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 163.1246 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 163.1391 1.038668 102 60 0 0.5 0 0 0 1 
i 11 163.1516 1.038668 75 60 0 0.5 0 0 0 1 
i 13 163.1516 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 163.1671 1.360477 80 60 0 0.5 0 0 0 1 
i 14 163.1785 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 163.1993 2.64771 49 60 0 0.5 0 0 0 1 
i 11 163.1993 2.64771 49 60 0 0.5 0 0 0 1 
i 13 163.2222 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 163.2305 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 163.2305 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 163.2388 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 163.273 1.360477 83 60 0 0.5 0 0 0 1 
i 13 163.2741 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 163.2844 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 163.2844 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 163.3177 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 163.3177 0.3950519 25 60 0 0.5 0 0 0 1 
i 11 163.328 1.038668 80 60 0 0.5 0 0 0 1 
i 13 163.328 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 163.3717 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 163.3717 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 163.3758 2.64771 54 60 0 0.5 0 0 0 1 
i 11 163.3758 2.64771 54 60 0 0.5 0 0 0 1 
i 10 163.4142 1.360477 87 60 0 0.5 0 0 0 1 
i 13 163.4153 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 163.4256 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 163.4256 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 163.4339 1.038668 83 60 0 0.5 0 0 0 1 
i 13 163.4339 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 163.4422 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 163.4422 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 163.4589 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 163.4589 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 163.4609 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 163.4942 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 163.4942 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 163.517 2.64771 58 60 0 0.5 0 0 0 1 
i 11 163.517 2.64771 58 60 0 0.5 0 0 0 1 
i 13 163.5212 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 163.5481 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 163.5481 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 163.5481 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 163.5751 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 163.5751 1.038668 87 60 0 0.5 0 0 0 1 
i 10 163.5907 1.360477 92 60 0 0.5 0 0 0 1 
i 13 163.6021 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 163.6021 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 163.6229 2.64771 61 60 0 0.5 0 0 0 1 
i 11 163.6229 2.64771 61 60 0 0.5 0 0 0 1 
i 13 163.6354 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 163.6354 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 163.6457 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 163.654 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 163.654 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 163.6623 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 163.6965 1.360477 95 60 0 0.5 0 0 0 1 
i 13 163.6976 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 163.7412 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 163.7412 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 163.7516 1.038668 92 60 0 0.5 0 0 0 1 
i 13 163.7516 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 163.7952 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 163.7952 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 163.7952 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 163.7993 2.64771 66 60 0 0.5 0 0 0 1 
i 11 163.7993 2.64771 66 60 0 0.5 0 0 0 1 
i 10 163.8377 1.360477 99 60 0 0.5 0 0 0 1 
i 13 163.8388 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 163.8575 1.038668 95 60 0 0.5 0 0 0 1 
i 13 163.8575 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 163.8658 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 163.8658 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 163.8824 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 163.8824 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 163.9177 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 163.9177 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 163.9405 2.64771 70 60 0 0.5 0 0 0 1 
i 11 163.9405 2.64771 70 60 0 0.5 0 0 0 1 
i 13 163.9447 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 163.9613 0.3950519 25 60 0 0.5 0 0 0 1 
i 11 163.9675 3.291327 89 60 0 0.5 0 0 0 1 
i 13 163.9717 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 163.9717 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 163.9717 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 163.9986 1.038668 99 60 0 0.5 0 0 0 1 
i 13 163.9986 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 164.0142 1.360477 104 60 0 0.5 0 0 0 1 
i 11 164.0464 2.64771 73 60 0 0.5 0 0 0 1 
i 10 164.0464 2.64771 73 60 0 0.5 0 0 0 1 
i 13 164.0589 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 164.0589 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 164.0692 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 164.0775 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 164.0775 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 164.0775 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 164.0859 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 164.1025 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 164.1201 1.360477 107 60 0 0.5 0 0 0 1 
i 13 164.1212 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 164.1378 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 164.1648 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 164.1648 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 164.1751 1.038668 104 60 0 0.5 0 0 0 1 
i 13 164.1751 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 164.2187 0.3950519 87 60 0 0.5 0 0 0 1 
i 15 164.2187 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 164.2187 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 164.2229 2.64771 78 60 0 0.5 0 0 0 1 
i 11 164.2229 2.64771 78 60 0 0.5 0 0 0 1 
i 13 164.2623 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 164.279 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 164.281 1.038668 107 60 0 0.5 0 0 0 1 
i 13 164.281 0.3950519 107 60 0 0.5 0 0 0 1 
i 15 164.2893 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 164.306 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 164.306 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 164.3412 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 164.3412 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 164.3641 2.64771 82 60 0 0.5 0 0 0 1 
i 11 164.3641 2.64771 82 60 0 0.5 0 0 0 1 
i 13 164.3682 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 164.3849 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 164.3952 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 164.3952 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 164.3952 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 164.4699 2.64771 85 60 0 0.5 0 0 0 1 
i 11 164.4699 2.64771 85 60 0 0.5 0 0 0 1 
i 13 164.4824 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 164.4824 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 164.5011 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 164.5011 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 164.5094 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 164.526 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 164.5447 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 164.5613 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 164.5883 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 164.5883 0.3950519 61 60 0 0.5 0 0 0 1 
i 2 164.6049 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 164.6049 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 164.6049 0.3950519 25 60 0 0.5 0 0 0 1 
i 15 164.6049 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 164.6422 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 164.6422 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 164.6422 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 164.6464 2.64771 90 60 0 0.5 0 0 0 1 
i 11 164.6464 2.64771 90 60 0 0.5 0 0 0 1 
i 13 164.6859 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 164.7025 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 164.7128 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 164.7128 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 164.7295 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 164.7295 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 164.7461 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 164.7461 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 164.7461 0.3950519 29 60 0 0.5 0 0 0 1 
i 17 164.7461 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 164.7648 0.3950519 66 60 0 0.5 0 0 0 1 
i 14 164.7648 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 164.7814 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 164.7814 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 164.7876 2.64771 94 60 0 0.5 0 0 0 1 
i 11 164.7876 2.64771 94 60 0 0.5 0 0 0 1 
i 13 164.7917 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 164.8084 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 164.8187 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 164.8187 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 164.8187 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 164.8935 2.64771 97 60 0 0.5 0 0 0 1 
i 11 164.8935 2.64771 97 60 0 0.5 0 0 0 1 
i 13 164.906 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 164.906 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 164.9226 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 164.9226 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 164.9226 0.3950519 34 60 0 0.5 0 0 0 1 
i 16 164.9226 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 164.9246 0.3950519 107 60 0 0.5 0 0 0 1 
i 14 164.9246 0.3950519 107 60 0 0.5 0 0 0 1 
i 15 164.9246 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 164.9329 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 164.9496 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 164.9682 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 164.9849 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 165.0118 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 165.0118 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 165.0285 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 165.0285 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 165.0285 0.3950519 37 60 0 0.5 0 0 0 1 
i 16 165.0285 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 165.0699 2.64771 102 60 0 0.5 0 0 0 1 
i 11 165.0699 2.64771 102 60 0 0.5 0 0 0 1 
i 13 165.1094 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 165.126 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 165.153 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 165.153 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 165.1697 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 165.1697 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 165.1697 0.3950519 41 60 0 0.5 0 0 0 1 
i 17 165.1697 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 165.1883 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 165.1883 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 165.2049 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 165.2049 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 165.2111 2.64771 106 60 0 0.5 0 0 0 1 
i 11 165.2111 2.64771 106 60 0 0.5 0 0 0 1 
i 13 165.2153 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 165.2319 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 165.317 0.3950519 109 60 0 0.5 0 0 0 1 
i 13 165.3295 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 165.3295 0.3950519 82 60 0 0.5 0 0 0 1 
i 1 165.3461 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 165.3461 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 165.3461 0.3950519 46 60 0 0.5 0 0 0 1 
i 15 165.3461 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 165.3565 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 165.3731 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 165.3917 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 165.4084 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 165.4354 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 165.4354 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 165.452 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 165.452 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 165.452 0.3950519 49 60 0 0.5 0 0 0 1 
i 16 165.452 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 165.5329 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 165.5496 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 165.5765 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 165.5765 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 165.5932 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 165.5932 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 165.5932 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 165.5932 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 165.6118 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 165.6118 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 165.6285 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 165.6285 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 165.6388 2.164998 109 60 0 0.5 0 0 0 1 
i 13 165.6388 0.3950519 109 60 0 0.5 0 0 0 1 
i 13 165.6554 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 165.753 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 165.753 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 165.7697 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 165.7697 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 165.7697 0.3950519 58 60 0 0.5 0 0 0 1 
i 18 165.7697 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 165.7966 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 165.8319 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 165.8589 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 165.8589 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 165.8755 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 165.8755 0.3950519 61 60 0 0.5 0 0 0 1 
i 17 165.8755 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 165.9606 1.682285 109 60 0 0.5 0 0 0 1 
i 13 165.9731 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 166.0001 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 166.0001 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 166.0167 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 166.0167 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 166.0167 0.3950519 65 60 0 0.5 0 0 0 1 
i 16 166.0167 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 166.0354 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 166.0354 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 166.052 0.3950519 66 60 0 0.5 0 0 0 1 
i 14 166.052 0.3950519 66 60 0 0.5 0 0 0 1 
i 15 166.052 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 166.079 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 166.1765 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 166.1765 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 166.1932 0.3950519 70 60 0 0.5 0 0 0 1 
i 16 166.1932 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 166.1932 0.3950519 70 60 0 0.5 0 0 0 1 
i 17 166.1932 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 166.2202 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 166.2554 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 166.2824 0.3950519 109 60 0 0.5 0 0 0 1 
i 13 166.2991 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 166.2991 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 166.2991 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 166.3966 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 166.4402 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 166.4402 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 166.4402 0.3950519 77 60 0 0.5 0 0 0 1 
i 18 166.4402 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 166.4755 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 166.4755 0.3950519 78 60 0 0.5 0 0 0 1 
i 16 166.4755 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 166.5025 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 166.6167 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 166.6167 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 166.6167 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 166.6437 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 166.679 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 166.7226 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 166.7226 0.3950519 85 60 0 0.5 0 0 0 1 
i 16 166.7226 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 166.8202 0.3950519 106 60 0 0.5 0 0 0 1 
i 1 166.8638 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 166.8638 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 166.8638 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 166.8638 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 166.8991 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 166.8991 0.3950519 90 60 0 0.5 0 0 0 1 
i 15 166.8991 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 166.926 0.3950519 109 60 0 0.5 0 0 0 1 
i 13 167.0402 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 167.0402 0.3950519 94 60 0 0.5 0 0 0 1 
i 16 167.0402 0.3950519 94 60 0 0.5 0 0 0 1 
i 17 167.0402 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 167.1461 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 167.1461 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 167.1461 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 167.1814 0.3950519 98 60 0 0.5 0 0 0 1 
i 11 167.1814 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 167.1814 0.3950519 98 60 0 0.5 0 0 0 1 
i 14 167.1814 0.3950519 98 60 0 0.5 0 0 0 1 
i 10 167.2167 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 167.2167 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 167.2167 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 167.2167 0.3950519 99 60 0 0.5 0 0 0 1 
i 16 167.2167 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 167.3226 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 167.3226 0.3950519 102 60 0 0.5 0 0 0 1 
i 17 167.3226 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 167.4638 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 167.4638 0.3950519 106 60 0 0.5 0 0 0 1 
i 15 167.4638 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 167.6049 0.3950519 110 60 0 0.5 0 0 0 1 
i 11 167.6049 0.3950519 110 60 0 0.5 0 0 0 1 
i 13 167.6049 0.3950519 110 60 0 0.5 0 0 0 1
f 0 181.102902
e
</CsScore>
        </CsoundSynthesizer>
