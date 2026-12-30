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
i 10 1.465116 1.521381 67 60 0 0.5 0 0 0 1 
i 11 1.62602 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 1.947829 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 2.269637 0.7168602 67 60 0 0.5 0 0 0 1 
i 14 2.591445 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 2.682582 8.44026 65 60 0 0.5 0 0 0 1 
i 11 2.843486 8.118451 65 60 0 0.5 0 0 0 1 
i 13 3.165295 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 3.395966 4.256752 67 60 0 0.5 0 0 0 1 
i 11 3.55687 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 3.808911 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 3.808911 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 3.878679 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 4.200487 1.682285 67 60 0 0.5 0 0 0 1 
i 13 4.452528 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 4.522295 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 5.096144 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 5.096144 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 5.165912 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 5.739761 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 5.809528 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 6.131337 1.360477 67 60 0 0.5 0 0 0 1 
i 13 6.383378 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 6.383378 0.3950519 65 60 0 0.5 0 0 0 1 
i 16 6.383378 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 6.453145 0.3950519 67 60 0 0.5 0 0 0 1 
i 16 6.453145 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 7.026994 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 7.096762 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 7.488337 4.900368 69 60 0 0.5 0 0 0 1 
i 11 7.488337 3.613135 69 60 0 0.5 0 0 0 1 
i 13 7.670611 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 7.670611 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 7.810146 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 7.810146 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 8.314227 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 8.453762 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 8.957844 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 8.957844 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 8.957844 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 9.097379 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 9.097379 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 9.097379 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 9.601461 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 9.740996 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 10.24508 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 10.24508 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 10.38461 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 10.38461 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 10.85381 1.360477 64 60 0 0.5 0 0 0 1 
i 11 10.85381 1.360477 64 60 0 0.5 0 0 0 1 
i 13 10.85381 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 10.95846 1.038668 67 60 0 0.5 0 0 0 1 
i 11 10.95846 1.038668 67 60 0 0.5 0 0 0 1 
i 13 10.95846 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 11.35004 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 11.49743 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 11.49743 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 11.49743 0.3950519 64 60 0 0.5 0 0 0 1 
i 17 11.49743 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 11.60208 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 11.60208 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 11.60208 0.3950519 67 60 0 0.5 0 0 0 1 
i 17 11.67185 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 11.91037 1.360477 62 60 0 0.5 0 0 0 1 
i 11 11.99365 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 12.01502 1.521381 65 60 0 0.5 0 0 0 1 
i 11 12.07128 1.360477 62 60 0 0.5 0 0 0 1 
i 13 12.07128 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 12.22433 1.360477 71 60 0 0.5 0 0 0 1 
i 11 12.38523 1.360477 71 60 0 0.5 0 0 0 1 
i 13 12.38523 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 12.4066 1.199573 67 60 0 0.5 0 0 0 1 
i 11 12.49774 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 12.5675 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 12.71489 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 12.81954 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 12.88931 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 13.02885 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 13.14135 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 13.21112 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 13.26737 1.360477 64 60 0 0.5 0 0 0 1 
i 11 13.42828 1.038668 64 60 0 0.5 0 0 0 1 
i 13 13.42828 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 13.44179 1.360477 69 60 0 0.5 0 0 0 1 
i 11 13.6027 1.038668 69 60 0 0.5 0 0 0 1 
i 13 13.6027 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 14.07189 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 14.07189 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 14.07189 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 14.24631 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 14.24631 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 14.24631 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 14.32393 3.774039 62 60 0 0.5 0 0 0 1 
i 11 14.32393 2.969518 62 60 0 0.5 0 0 0 1 
i 11 14.42859 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 14.49835 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 14.58949 3.613135 65 60 0 0.5 0 0 0 1 
i 10 14.63789 2.486806 71 60 0 0.5 0 0 0 1 
i 11 14.63789 2.325902 71 60 0 0.5 0 0 0 1 
i 13 14.64574 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 14.65926 2.325902 67 60 0 0.5 0 0 0 1 
i 13 14.75039 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 14.82016 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 14.9597 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 15.0722 2.969518 65 60 0 0.5 0 0 0 1 
i 11 15.14197 1.682285 67 60 0 0.5 0 0 0 1 
i 13 15.28936 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 15.28936 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 15.39401 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 15.46378 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 15.60331 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 15.60331 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 15.93298 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 16.03763 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 16.10739 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 16.24693 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 16.57659 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 16.57659 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 16.57659 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 16.68124 0.3950519 65 60 0 0.5 0 0 0 1 
i 16 16.68124 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 16.82078 1.521381 69 60 0 0.5 0 0 0 1 
i 11 16.82078 1.360477 69 60 0 0.5 0 0 0 1 
i 13 16.82078 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 16.82078 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 16.82078 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 16.82078 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 17.22021 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 17.32486 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 17.46439 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 17.54202 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 17.93359 2.486806 64 60 0 0.5 0 0 0 1 
i 11 17.93359 2.325902 64 60 0 0.5 0 0 0 1 
i 13 17.93359 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 17.93359 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 18.03824 2.486806 67 60 0 0.5 0 0 0 1 
i 11 18.03824 2.325902 67 60 0 0.5 0 0 0 1 
i 13 18.03824 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 18.03824 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 18.17778 2.486806 71 60 0 0.5 0 0 0 1 
i 11 18.17778 2.325902 71 60 0 0.5 0 0 0 1 
i 14 18.17778 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 18.57721 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 18.68186 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 18.8214 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 19.08129 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 19.22083 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 19.22083 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 19.22083 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 19.2422 3.452231 60 60 0 0.5 0 0 0 1 
i 13 19.32548 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 19.32548 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 19.32548 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 19.46501 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 19.46501 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 19.72491 1.360477 60 60 0 0.5 0 0 0 1 
i 13 19.72491 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 19.86444 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 19.96909 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 20.10863 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 20.11648 1.521381 62 60 0 0.5 0 0 0 1 
i 11 20.11648 1.360477 62 60 0 0.5 0 0 0 1 
i 10 20.22113 1.521381 65 60 0 0.5 0 0 0 1 
i 11 20.22113 1.360477 65 60 0 0.5 0 0 0 1 
i 10 20.36067 2.64771 69 60 0 0.5 0 0 0 1 
i 11 20.36067 2.64771 69 60 0 0.5 0 0 0 1 
i 13 20.36852 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 20.43829 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 20.43829 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 20.54294 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 20.54294 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 20.68248 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 20.68248 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 21.01214 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 21.08191 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 21.18656 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 21.32609 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 21.33395 1.360477 60 60 0 0.5 0 0 0 1 
i 10 21.47348 0.7168602 64 60 0 0.5 0 0 0 1 
i 11 21.47348 0.7168602 64 60 0 0.5 0 0 0 1 
i 10 21.57814 0.7168602 67 60 0 0.5 0 0 0 1 
i 11 21.57814 0.7168602 67 60 0 0.5 0 0 0 1 
i 14 21.65576 0.3950519 60 60 0 0.5 0 0 0 1 
i 18 21.65576 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 21.79529 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 21.79529 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 21.79529 0.3950519 64 60 0 0.5 0 0 0 1 
i 16 21.79529 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 21.89994 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 21.89994 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 21.89994 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 21.96971 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 21.96971 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 21.96971 0.3950519 69 60 0 0.5 0 0 0 1 
i 18 21.96971 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 22.29937 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 22.53005 2.64771 62 60 0 0.5 0 0 0 1 
i 13 22.61333 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 22.69095 2.325902 62 60 0 0.5 0 0 0 1 
i 10 22.844 2.64771 71 60 0 0.5 0 0 0 1 
i 10 22.94865 2.64771 74 60 0 0.5 0 0 0 1 
i 11 23.0049 1.038668 71 60 0 0.5 0 0 0 1 
i 13 23.01276 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 23.01276 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 23.10955 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 23.32671 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 23.43136 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 23.65637 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 23.75317 1.682285 74 60 0 0.5 0 0 0 1 
i 13 23.97033 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 24.07498 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 24.29214 1.038668 71 60 0 0.5 0 0 0 1 
i 13 24.29999 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 24.29999 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 24.29999 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 24.61394 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 24.61394 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 24.7186 0.3950519 74 60 0 0.5 0 0 0 1 
i 10 24.87384 2.325902 60 60 0 0.5 0 0 0 1 
i 11 24.87384 2.64771 60 60 0 0.5 0 0 0 1 
i 13 24.87384 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 25.01338 3.774039 64 60 0 0.5 0 0 0 1 
i 10 25.18779 3.774039 69 60 0 0.5 0 0 0 1 
i 11 25.18779 2.64771 69 60 0 0.5 0 0 0 1 
i 13 25.18779 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 25.29245 3.774039 72 60 0 0.5 0 0 0 1 
i 13 25.29245 0.3950519 72 60 0 0.5 0 0 0 1 
i 11 25.33518 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 25.51746 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 25.51746 0.3950519 60 60 0 0.5 0 0 0 1 
i 11 25.61425 3.291327 72 60 0 0.5 0 0 0 1 
i 14 25.65699 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 25.83141 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 25.83141 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 25.93606 0.3950519 72 60 0 0.5 0 0 0 1 
i 11 25.9788 1.682285 64 60 0 0.5 0 0 0 1 
i 13 26.16107 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 26.30061 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 26.47503 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 26.57968 0.3950519 72 60 0 0.5 0 0 0 1 
i 16 26.70004 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 26.80469 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 26.80469 0.3950519 60 60 0 0.5 0 0 0 1 
i 15 26.80469 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 26.86094 1.682285 57 60 0 0.5 0 0 0 1 
i 13 26.94423 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 27.11864 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 27.11864 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 27.11864 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 27.2233 0.3950519 72 60 0 0.5 0 0 0 1 
i 16 27.2233 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 27.2874 1.360477 60 60 0 0.5 0 0 0 1 
i 11 27.34366 1.038668 57 60 0 0.5 0 0 0 1 
i 13 27.34366 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 27.58784 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 27.76226 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 27.77012 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 27.86691 0.3950519 72 60 0 0.5 0 0 0 1 
i 11 27.90965 0.7168602 64 60 0 0.5 0 0 0 1 
i 13 27.98727 0.3950519 57 60 0 0.5 0 0 0 1 
i 11 28.08407 0.7168602 69 60 0 0.5 0 0 0 1 
i 14 28.09192 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 28.23146 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 28.37885 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 28.40588 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 28.4835 1.360477 62 60 0 0.5 0 0 0 1 
i 11 28.4835 1.360477 62 60 0 0.5 0 0 0 1 
i 13 28.51053 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 28.51053 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 28.53975 1.199573 59 60 0 0.5 0 0 0 1 
i 13 28.70066 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 28.79745 1.360477 71 60 0 0.5 0 0 0 1 
i 11 28.79745 1.360477 71 60 0 0.5 0 0 0 1 
i 13 28.80531 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 28.9021 1.360477 74 60 0 0.5 0 0 0 1 
i 11 28.9021 1.360477 74 60 0 0.5 0 0 0 1 
i 11 29.02246 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 29.11926 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 29.22391 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 29.34427 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 29.34427 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 29.43541 1.360477 57 60 0 0.5 0 0 0 1 
i 13 29.44892 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 29.44892 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 29.54006 2.486806 60 60 0 0.5 0 0 0 1 
i 11 29.59631 1.038668 57 60 0 0.5 0 0 0 1 
i 10 29.6796 2.486806 64 60 0 0.5 0 0 0 1 
i 11 29.70097 2.325902 60 60 0 0.5 0 0 0 1 
i 13 29.76288 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 29.76288 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 29.8405 2.325902 64 60 0 0.5 0 0 0 1 
i 10 29.85401 1.360477 69 60 0 0.5 0 0 0 1 
i 13 29.86753 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 29.86753 0.3950519 74 60 0 0.5 0 0 0 1 
i 15 29.86753 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 29.91812 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 29.95867 2.486806 72 60 0 0.5 0 0 0 1 
i 11 30.01492 1.038668 69 60 0 0.5 0 0 0 1 
i 13 30.02277 0.3950519 60 60 0 0.5 0 0 0 1 
i 11 30.11957 2.325902 72 60 0 0.5 0 0 0 1 
i 13 30.16231 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 30.33673 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 30.44138 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 30.63151 1.682285 59 60 0 0.5 0 0 0 1 
i 11 30.63151 1.682285 59 60 0 0.5 0 0 0 1 
i 13 30.63151 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 30.63151 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 30.66639 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 30.66639 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 30.80593 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 30.80593 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 30.90272 0.3950519 76 60 0 0.5 0 0 0 1 
i 10 31.05011 1.682285 71 60 0 0.5 0 0 0 1 
i 11 31.05011 1.682285 71 60 0 0.5 0 0 0 1 
i 13 31.05011 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 31.05011 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 31.08499 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 31.08499 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 31.22453 1.360477 76 60 0 0.5 0 0 0 1 
i 14 31.22453 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 31.27512 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 31.31001 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 31.44954 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 31.54634 1.038668 76 60 0 0.5 0 0 0 1 
i 10 31.68807 2.64771 57 60 0 0.5 0 0 0 1 
i 13 31.69373 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 31.72861 0.3950519 72 60 0 0.5 0 0 0 1 
i 11 31.84897 0.7168602 57 60 0 0.5 0 0 0 1 
i 13 31.84897 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 31.86249 1.521381 62 60 0 0.5 0 0 0 1 
i 13 31.86815 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 31.91874 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 31.91874 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 32.02339 1.360477 62 60 0 0.5 0 0 0 1 
i 13 32.02339 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 32.02339 0.3950519 62 60 0 0.5 0 0 0 1 
i 16 32.02339 0.3950519 62 60 0 0.5 0 0 0 1 
i 17 32.02339 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 32.10667 2.64771 69 60 0 0.5 0 0 0 1 
i 11 32.26758 2.325902 69 60 0 0.5 0 0 0 1 
i 13 32.26758 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 32.26758 0.3950519 69 60 0 0.5 0 0 0 1 
i 17 32.26758 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 32.28109 1.521381 74 60 0 0.5 0 0 0 1 
i 14 32.33734 0.3950519 71 60 0 0.5 0 0 0 1 
i 16 32.33734 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 32.442 0.7168602 74 60 0 0.5 0 0 0 1 
i 13 32.442 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 32.442 0.3950519 74 60 0 0.5 0 0 0 1 
i 15 32.442 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 32.49259 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 32.61075 0.7168602 65 60 0 0.5 0 0 0 1 
i 13 32.66701 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 32.8144 1.360477 57 60 0 0.5 0 0 0 1 
i 13 32.91119 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 33.08561 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 33.09347 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 33.13621 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 33.21949 7.31393 64 60 0 0.5 0 0 0 1 
i 11 33.38039 2.004093 64 60 0 0.5 0 0 0 1 
i 13 33.38039 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 33.38039 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 33.40742 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 33.55481 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 33.55481 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 33.63809 1.360477 76 60 0 0.5 0 0 0 1 
i 13 33.77982 0.3950519 57 60 0 0.5 0 0 0 1 
i 11 33.799 1.038668 76 60 0 0.5 0 0 0 1 
i 14 33.799 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 34.02401 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 34.14217 0.7168602 72 60 0 0.5 0 0 0 1 
i 10 34.1714 2.64771 59 60 0 0.5 0 0 0 1 
i 11 34.1714 2.64771 59 60 0 0.5 0 0 0 1 
i 13 34.19843 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 34.27605 2.64771 62 60 0 0.5 0 0 0 1 
i 11 34.27605 2.64771 62 60 0 0.5 0 0 0 1 
i 13 34.44261 0.3950519 76 60 0 0.5 0 0 0 1 
i 10 34.45047 2.64771 67 60 0 0.5 0 0 0 1 
i 11 34.45047 1.038668 67 60 0 0.5 0 0 0 1 
i 13 34.49321 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 34.49321 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 34.59 2.64771 71 60 0 0.5 0 0 0 1 
i 11 34.59 2.64771 71 60 0 0.5 0 0 0 1 
i 14 34.59786 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 34.59786 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 34.66762 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 34.69465 2.64771 74 60 0 0.5 0 0 0 1 
i 11 34.69465 2.64771 74 60 0 0.5 0 0 0 1 
i 13 34.77228 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 34.91181 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 34.91181 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 35.01646 0.3950519 74 60 0 0.5 0 0 0 1 
i 15 35.01646 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 35.13682 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 35.24147 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 35.31124 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 35.41589 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 35.55543 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 35.63305 4.900368 64 60 0 0.5 0 0 0 1 
i 13 35.66008 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 35.7377 1.360477 67 60 0 0.5 0 0 0 1 
i 13 35.78044 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 35.78044 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 35.88509 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 35.88509 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 35.95486 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 36.05951 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 36.19904 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 36.19904 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 36.3037 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 36.3037 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 36.42406 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 36.51519 1.360477 57 60 0 0.5 0 0 0 1 
i 13 36.52871 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 36.59847 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 36.6761 1.038668 57 60 0 0.5 0 0 0 1 
i 13 36.70313 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 36.79426 1.360477 65 60 0 0.5 0 0 0 1 
i 13 36.84266 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 36.9338 1.360477 69 60 0 0.5 0 0 0 1 
i 13 36.94731 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 36.95517 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 36.99791 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 36.99791 0.3950519 57 60 0 0.5 0 0 0 1 
i 16 36.99791 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 37.03845 3.774039 72 60 0 0.5 0 0 0 1 
i 11 37.0947 1.038668 69 60 0 0.5 0 0 0 1 
i 10 37.17798 3.774039 76 60 0 0.5 0 0 0 1 
i 11 37.19935 3.613135 72 60 0 0.5 0 0 0 1 
i 13 37.24209 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 37.24209 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 37.24209 0.3950519 64 60 0 0.5 0 0 0 1 
i 16 37.27697 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 37.33889 3.613135 76 60 0 0.5 0 0 0 1 
i 13 37.41651 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 37.41651 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 37.41651 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 37.41651 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 37.42436 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 37.52116 0.3950519 72 60 0 0.5 0 0 0 1 
i 16 37.52116 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 37.58527 2.808614 60 60 0 0.5 0 0 0 1 
i 11 37.59878 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 37.6607 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 37.6607 0.3950519 76 60 0 0.5 0 0 0 1 
i 16 37.6607 0.3950519 76 60 0 0.5 0 0 0 1 
i 10 37.71129 3.774039 59 60 0 0.5 0 0 0 1 
i 11 37.71129 3.613135 59 60 0 0.5 0 0 0 1 
i 13 37.71129 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 37.88571 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 37.99036 3.774039 67 60 0 0.5 0 0 0 1 
i 11 37.99036 3.613135 67 60 0 0.5 0 0 0 1 
i 13 37.99036 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 38.06798 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 38.12989 3.774039 71 60 0 0.5 0 0 0 1 
i 13 38.12989 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 38.16478 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 38.30431 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 38.35491 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 38.35491 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 38.37628 2.969518 55 60 0 0.5 0 0 0 1 
i 14 38.38979 0.3950519 60 60 0 0.5 0 0 0 1 
i 11 38.4517 3.291327 71 60 0 0.5 0 0 0 1 
i 13 38.52932 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 38.52932 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 38.63398 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 38.63398 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 38.7116 1.682285 60 60 0 0.5 0 0 0 1 
i 14 38.77351 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 38.80839 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 38.80839 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 38.85899 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 38.94793 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 38.94793 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 38.99852 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 39.03341 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 39.17294 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 39.1808 1.038668 55 60 0 0.5 0 0 0 1 
i 13 39.27759 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 39.41713 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 39.45201 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 39.59155 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 39.64214 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 39.64214 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 39.64214 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 39.67702 0.3950519 60 60 0 0.5 0 0 0 1 
i 15 39.67702 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 39.81656 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 39.81656 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 39.81656 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 39.92121 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 39.92121 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 39.92121 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 40.06074 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 40.06074 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 40.09563 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 40.09563 0.3950519 72 60 0 0.5 0 0 0 1 
i 15 40.09563 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 40.14622 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 40.2295 1.360477 62 60 0 0.5 0 0 0 1 
i 13 40.23516 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 40.23516 0.3950519 76 60 0 0.5 0 0 0 1 
i 15 40.23516 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 40.28576 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 40.33415 2.486806 65 60 0 0.5 0 0 0 1 
i 11 40.39041 1.038668 62 60 0 0.5 0 0 0 1 
i 13 40.39041 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 40.46803 0.7168602 55 60 0 0.5 0 0 0 1 
i 11 40.49506 2.325902 65 60 0 0.5 0 0 0 1 
i 13 40.49506 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 40.56483 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 40.64811 1.360477 74 60 0 0.5 0 0 0 1 
i 13 40.70436 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 40.75276 1.360477 77 60 0 0.5 0 0 0 1 
i 14 40.78984 0.3950519 55 60 0 0.5 0 0 0 1 
i 11 40.80901 1.038668 74 60 0 0.5 0 0 0 1 
i 13 40.80901 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 40.91366 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 40.92937 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 40.92937 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 41.03402 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 41.03402 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 41.13867 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 41.13867 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 41.18141 1.360477 57 60 0 0.5 0 0 0 1 
i 11 41.18141 1.360477 57 60 0 0.5 0 0 0 1 
i 13 41.20844 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 41.20844 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 41.23547 0.7168602 77 60 0 0.5 0 0 0 1 
i 10 41.28606 1.360477 60 60 0 0.5 0 0 0 1 
i 11 41.28606 1.360477 60 60 0 0.5 0 0 0 1 
i 13 41.34798 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 41.34798 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 41.4256 1.360477 64 60 0 0.5 0 0 0 1 
i 11 41.4256 1.360477 64 60 0 0.5 0 0 0 1 
i 13 41.45263 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 41.45263 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 41.50322 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 41.55728 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 41.60002 1.360477 69 60 0 0.5 0 0 0 1 
i 11 41.60002 1.360477 69 60 0 0.5 0 0 0 1 
i 13 41.60787 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 41.70467 1.360477 72 60 0 0.5 0 0 0 1 
i 11 41.70467 1.360477 72 60 0 0.5 0 0 0 1 
i 13 41.74741 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 41.78229 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 41.8442 2.64771 76 60 0 0.5 0 0 0 1 
i 11 41.8442 2.64771 76 60 0 0.5 0 0 0 1 
i 13 41.92183 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 42.02648 0.3950519 72 60 0 0.5 0 0 0 1 
i 1 42.14684 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 42.14684 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 42.14684 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 42.14684 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 42.16601 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 42.25149 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 42.25149 0.3950519 60 60 0 0.5 0 0 0 1 
i 17 42.25149 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 42.27286 1.521381 56 60 0 0.5 0 0 0 1 
i 13 42.39102 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 42.39102 0.3950519 64 60 0 0.5 0 0 0 1 
i 16 42.39102 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 42.42591 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 42.42591 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 42.42591 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 42.43376 1.360477 56 60 0 0.5 0 0 0 1 
i 13 42.56544 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 42.56544 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 42.56544 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 42.56544 0.3950519 69 60 0 0.5 0 0 0 1 
i 17 42.56544 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 42.67009 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 42.67009 0.3950519 72 60 0 0.5 0 0 0 1 
i 15 42.67009 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 42.75557 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 42.80963 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 42.80963 0.3950519 76 60 0 0.5 0 0 0 1 
i 15 42.80963 0.3950519 76 60 0 0.5 0 0 0 1 
i 1 42.84451 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 43.39919 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 43.39919 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 43.45325 0.3950519 76 60 0 0.5 0 0 0 1 
i 10 43.49032 2.486806 54 60 0 0.5 0 0 0 1 
i 10 43.62986 2.486806 58 60 0 0.5 0 0 0 1 
i 11 43.65123 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 43.79076 1.682285 58 60 0 0.5 0 0 0 1 
i 13 43.97304 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 44.09686 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 44.09686 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 44.11257 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 44.29265 3.613135 77 60 0 0.5 0 0 0 1 
i 11 44.29484 1.682285 54 60 0 0.5 0 0 0 1 
i 11 44.45355 3.291327 77 60 0 0.5 0 0 0 1 
i 15 44.61665 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 44.75619 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 44.75619 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 44.77536 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 45.26027 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 45.3998 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 45.41898 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 45.41898 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 45.41898 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 45.72161 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 45.81275 1.360477 56 60 0 0.5 0 0 0 1 
i 11 45.97365 1.038668 56 60 0 0.5 0 0 0 1 
i 13 45.97365 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 45.97365 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 46.0626 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 46.35172 0.7168602 53 60 0 0.5 0 0 0 1 
i 13 46.51262 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 46.61727 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 46.70621 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 46.70621 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 46.86931 1.521381 54 60 0 0.5 0 0 0 1 
i 11 46.86931 1.038668 54 60 0 0.5 0 0 0 1 
i 10 47.00885 1.521381 58 60 0 0.5 0 0 0 1 
i 11 47.00885 1.360477 58 60 0 0.5 0 0 0 1 
i 13 47.19112 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 47.19112 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 47.33065 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 47.33065 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 47.33065 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 47.34983 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 47.60187 1.521381 75 60 0 0.5 0 0 0 1 
i 11 47.60187 1.360477 75 60 0 0.5 0 0 0 1 
i 10 47.70652 1.521381 78 60 0 0.5 0 0 0 1 
i 11 47.70652 1.038668 78 60 0 0.5 0 0 0 1 
i 13 47.83474 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 47.92368 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 47.92368 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 47.97427 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 48.02833 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 48.02833 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 48.02833 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 48.12166 2.486806 53 60 0 0.5 0 0 0 1 
i 11 48.12166 2.325902 53 60 0 0.5 0 0 0 1 
i 10 48.22631 3.774039 56 60 0 0.5 0 0 0 1 
i 11 48.22631 2.325902 56 60 0 0.5 0 0 0 1 
i 14 48.44347 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 48.54812 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 48.54812 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 48.56729 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 48.67195 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 48.95887 2.486806 77 60 0 0.5 0 0 0 1 
i 11 48.95887 2.325902 77 60 0 0.5 0 0 0 1 
i 13 49.08709 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 49.19174 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 49.28068 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 49.28068 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 49.7307 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 49.7307 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 49.83535 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 49.83535 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 49.83535 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 49.90512 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 49.9243 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 50.22693 0.555956 58 60 0 0.5 0 0 0 1 
i 11 50.22693 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 50.4092 2.325902 54 60 0 0.5 0 0 0 1 
i 11 50.4092 2.325902 54 60 0 0.5 0 0 0 1 
i 13 50.4092 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 50.47897 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 50.56791 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 50.56791 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 50.56791 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 50.58362 1.521381 59 60 0 0.5 0 0 0 1 
i 11 50.58362 0.7168602 59 60 0 0.5 0 0 0 1 
i 15 50.67256 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 50.75019 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 50.80078 1.038668 56 60 0 0.5 0 0 0 1 
i 10 50.83347 0.7168602 80 60 0 0.5 0 0 0 1 
i 10 50.91109 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 51.05282 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 51.05282 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 51.12259 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 51.14176 1.521381 75 60 0 0.5 0 0 0 1 
i 11 51.14176 1.360477 75 60 0 0.5 0 0 0 1 
i 13 51.14176 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 51.22724 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 51.22724 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 51.24641 6.187601 78 60 0 0.5 0 0 0 1 
i 11 51.24641 3.934943 78 60 0 0.5 0 0 0 1 
i 13 51.24641 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 51.54905 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 51.66155 2.486806 53 60 0 0.5 0 0 0 1 
i 13 51.66155 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 51.69644 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 51.78538 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 51.78538 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 51.83597 2.486806 58 60 0 0.5 0 0 0 1 
i 11 51.83597 1.360477 58 60 0 0.5 0 0 0 1 
i 13 51.83597 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 51.89003 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 51.89003 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 51.98336 2.004093 53 60 0 0.5 0 0 0 1 
i 17 52.30517 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 52.34005 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 52.34005 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 52.35923 2.486806 73 60 0 0.5 0 0 0 1 
i 11 52.35923 1.360477 73 60 0 0.5 0 0 0 1 
i 13 52.35923 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 52.47959 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 52.47959 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 52.47959 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 52.47959 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 52.49876 1.038668 77 60 0 0.5 0 0 0 1 
i 11 52.49876 1.038668 77 60 0 0.5 0 0 0 1 
i 13 52.49876 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 52.53365 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 52.94879 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 53.00284 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 53.1232 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 53.14238 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 53.14238 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 53.14238 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 53.14238 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 53.17726 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 53.17726 0.3950519 78 60 0 0.5 0 0 0 1 
i 17 53.17726 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 53.44501 0.7168602 58 60 0 0.5 0 0 0 1 
i 13 53.5924 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 53.5924 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 53.64646 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 53.76682 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 53.82088 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 53.94909 2.64771 54 60 0 0.5 0 0 0 1 
i 11 53.94909 2.64771 54 60 0 0.5 0 0 0 1 
i 11 53.96827 0.7168602 73 60 0 0.5 0 0 0 1 
i 10 54.00535 2.486806 51 60 0 0.5 0 0 0 1 
i 10 54.12351 2.64771 59 60 0 0.5 0 0 0 1 
i 11 54.12351 2.64771 59 60 0 0.5 0 0 0 1 
i 13 54.16625 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 54.2709 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 54.29008 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 54.44532 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 54.4645 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 54.48806 1.038668 51 60 0 0.5 0 0 0 1 
i 14 54.60403 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 54.68165 2.64771 75 60 0 0.5 0 0 0 1 
i 11 54.68165 2.64771 75 60 0 0.5 0 0 0 1 
i 10 54.76493 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 54.85607 5.061272 80 60 0 0.5 0 0 0 1 
i 13 54.91452 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 54.91452 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 54.91452 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 55.00346 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 55.08894 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 55.08894 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 55.10811 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 55.14519 3.934943 56 60 0 0.5 0 0 0 1 
i 11 55.17788 1.360477 80 60 0 0.5 0 0 0 1 
i 13 55.17788 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 55.42992 2.004093 78 60 0 0.5 0 0 0 1 
i 13 55.45348 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 55.55814 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 55.6279 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 55.64708 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 55.64708 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 55.73255 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 55.75173 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 55.75173 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 55.77529 0.7168602 51 60 0 0.5 0 0 0 1 
i 13 55.8215 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 55.94971 1.038668 56 60 0 0.5 0 0 0 1 
i 14 56.0971 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 56.20175 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 56.20175 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 56.29069 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 56.32777 1.360477 53 60 0 0.5 0 0 0 1 
i 13 56.37617 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 56.37617 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 56.39534 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 56.46511 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 56.48868 1.038668 53 60 0 0.5 0 0 0 1 
i 10 56.50219 1.360477 58 60 0 0.5 0 0 0 1 
i 11 56.6631 1.038668 58 60 0 0.5 0 0 0 1 
i 11 56.78692 2.969518 80 60 0 0.5 0 0 0 1 
i 13 56.81049 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 56.91514 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 56.93431 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 56.93431 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 56.9849 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 57.02545 1.360477 73 60 0 0.5 0 0 0 1 
i 13 57.03896 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 57.03896 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 57.10873 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 57.16498 1.360477 77 60 0 0.5 0 0 0 1 
i 11 57.18635 1.038668 73 60 0 0.5 0 0 0 1 
i 11 57.23694 1.682285 56 60 0 0.5 0 0 0 1 
i 11 57.32589 1.038668 77 60 0 0.5 0 0 0 1 
i 10 57.38433 4.900368 51 60 0 0.5 0 0 0 1 
i 11 57.38433 4.900368 51 60 0 0.5 0 0 0 1 
i 13 57.38433 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 57.38433 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 57.48899 2.64771 54 60 0 0.5 0 0 0 1 
i 11 57.48899 0.7168602 54 60 0 0.5 0 0 0 1 
i 13 57.48899 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 57.48899 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 57.48899 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 57.50816 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 57.55875 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 57.64769 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 57.6634 1.521381 59 60 0 0.5 0 0 0 1 
i 11 57.6634 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 57.6634 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 57.6634 0.3950519 59 60 0 0.5 0 0 0 1 
i 16 57.6634 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 57.75235 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 58.02795 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 58.12475 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 58.1326 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 58.20237 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 58.22154 4.900368 75 60 0 0.5 0 0 0 1 
i 11 58.22154 4.900368 75 60 0 0.5 0 0 0 1 
i 13 58.22154 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 58.22154 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 58.22154 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 58.28565 1.038668 63 60 0 0.5 0 0 0 1 
i 11 58.30702 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 58.30702 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 58.32619 2.64771 78 60 0 0.5 0 0 0 1 
i 11 58.32619 0.7168602 78 60 0 0.5 0 0 0 1 
i 13 58.32619 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 58.32619 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 58.32619 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 58.39596 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 58.39596 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 58.45441 1.682285 54 60 0 0.5 0 0 0 1 
i 13 58.67157 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 58.67157 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 58.76836 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 58.77622 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 58.86516 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 58.91575 1.360477 58 60 0 0.5 0 0 0 1 
i 11 58.91575 1.360477 58 60 0 0.5 0 0 0 1 
i 13 58.91575 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 58.91575 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 58.96981 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 59.0204 1.360477 61 60 0 0.5 0 0 0 1 
i 14 59.0204 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 59.03958 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 59.29162 1.682285 78 60 0 0.5 0 0 0 1 
i 13 59.31518 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 59.34221 1.038668 61 60 0 0.5 0 0 0 1 
i 13 59.41984 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 59.43901 1.360477 73 60 0 0.5 0 0 0 1 
i 11 59.43901 1.360477 73 60 0 0.5 0 0 0 1 
i 13 59.43901 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 59.43901 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 59.50878 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 59.50878 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 59.55937 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 59.61343 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 59.66402 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 59.75296 1.360477 82 60 0 0.5 0 0 0 1 
i 11 59.75296 1.360477 82 60 0 0.5 0 0 0 1 
i 13 59.75296 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 59.75296 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 59.86766 1.360477 53 60 0 0.5 0 0 0 1 
i 13 59.9588 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 59.9588 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 59.9588 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 59.97232 1.360477 56 60 0 0.5 0 0 0 1 
i 11 60.02857 1.038668 53 60 0 0.5 0 0 0 1 
i 13 60.02857 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 60.02857 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 60.07697 1.360477 59 60 0 0.5 0 0 0 1 
i 13 60.08263 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 60.13322 1.038668 56 60 0 0.5 0 0 0 1 
i 13 60.13322 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 60.13322 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 60.13322 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 60.15239 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 60.2165 1.360477 63 60 0 0.5 0 0 0 1 
i 11 60.23787 1.038668 59 60 0 0.5 0 0 0 1 
i 14 60.23787 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 60.23787 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 60.25704 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 60.37741 0.7168602 63 60 0 0.5 0 0 0 1 
i 13 60.37741 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 60.39658 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 60.60242 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 60.67218 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 60.70487 1.360477 77 60 0 0.5 0 0 0 1 
i 13 60.77684 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 60.79601 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 60.79601 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 60.79601 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 60.80952 1.360477 80 60 0 0.5 0 0 0 1 
i 11 60.86578 1.038668 77 60 0 0.5 0 0 0 1 
i 13 60.86578 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 60.86578 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 60.88149 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 60.97043 1.038668 80 60 0 0.5 0 0 0 1 
i 13 60.97043 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 60.97043 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 60.97043 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 61.02102 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 61.02888 1.360477 54 60 0 0.5 0 0 0 1 
i 11 61.02888 1.360477 54 60 0 0.5 0 0 0 1 
i 10 61.16841 1.360477 58 60 0 0.5 0 0 0 1 
i 11 61.16841 1.360477 58 60 0 0.5 0 0 0 1 
i 13 61.24603 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 61.24603 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 61.27306 2.64771 61 60 0 0.5 0 0 0 1 
i 11 61.27306 2.64771 61 60 0 0.5 0 0 0 1 
i 13 61.35069 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 61.35069 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 61.43963 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 61.49022 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 61.49022 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 61.50939 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 61.59487 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 61.61405 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 61.65898 1.843189 49 60 0 0.5 0 0 0 1 
i 10 61.69167 2.004093 73 60 0 0.5 0 0 0 1 
i 11 61.69167 2.004093 73 60 0 0.5 0 0 0 1 
i 13 61.81988 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 61.86609 1.360477 78 60 0 0.5 0 0 0 1 
i 11 61.86609 1.360477 78 60 0 0.5 0 0 0 1 
i 13 61.88965 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 61.9943 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 62.00562 1.360477 82 60 0 0.5 0 0 0 1 
i 11 62.00562 1.360477 82 60 0 0.5 0 0 0 1 
i 13 62.01348 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 62.01348 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 62.08324 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 62.08324 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 62.12032 0.8777643 53 60 0 0.5 0 0 0 1 
i 13 62.13384 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 62.14169 1.038668 49 60 0 0.5 0 0 0 1 
i 13 62.18789 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 62.18789 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 62.22497 0.8777643 56 60 0 0.5 0 0 0 1 
i 13 62.23849 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 62.28123 0.7168602 53 60 0 0.5 0 0 0 1 
i 13 62.32743 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 62.32743 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 62.32962 0.8777643 59 60 0 0.5 0 0 0 1 
i 11 62.38588 0.7168602 56 60 0 0.5 0 0 0 1 
i 11 62.49053 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 62.60303 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 62.60303 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 62.60303 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 62.60303 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 62.65709 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 62.70769 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 62.70769 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 62.70769 0.3950519 56 60 0 0.5 0 0 0 1 
i 17 62.70769 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 62.72686 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 62.74823 4.900368 71 60 0 0.5 0 0 0 1 
i 13 62.81234 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 62.81234 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 62.81234 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 62.83151 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 62.8821 0.3950519 61 60 0 0.5 0 0 0 1 
i 18 62.8821 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 62.90913 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 62.95753 0.8777643 77 60 0 0.5 0 0 0 1 
i 13 62.97105 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 63.06218 0.8777643 80 60 0 0.5 0 0 0 1 
i 13 63.10712 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 63.11844 0.7168602 77 60 0 0.5 0 0 0 1 
i 10 63.16683 1.521381 83 60 0 0.5 0 0 0 1 
i 11 63.22309 0.7168602 80 60 0 0.5 0 0 0 1 
i 18 63.23094 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 63.30071 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 63.30071 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 63.30071 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 63.32774 1.038668 83 60 0 0.5 0 0 0 1 
i 10 63.33779 1.360477 51 60 0 0.5 0 0 0 1 
i 13 63.44024 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 63.44024 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 63.44024 0.3950519 77 60 0 0.5 0 0 0 1 
i 17 63.44024 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 63.49869 1.038668 51 60 0 0.5 0 0 0 1 
i 13 63.52572 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 63.5449 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 63.5449 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 63.5449 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 63.5449 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 63.55275 1.682285 71 60 0 0.5 0 0 0 1 
i 10 63.75639 1.360477 63 60 0 0.5 0 0 0 1 
i 14 63.8205 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 63.87456 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 63.9173 1.038668 63 60 0 0.5 0 0 0 1 
i 10 64.175 1.360477 75 60 0 0.5 0 0 0 1 
i 13 64.23911 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 64.23911 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 64.29316 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 64.3359 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 64.39435 1.360477 49 60 0 0.5 0 0 0 1 
i 11 64.39435 1.360477 49 60 0 0.5 0 0 0 1 
i 13 64.39435 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 64.41918 1.360477 82 60 0 0.5 0 0 0 1 
i 13 64.51817 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 64.53388 1.360477 53 60 0 0.5 0 0 0 1 
i 11 64.53388 0.7168602 53 60 0 0.5 0 0 0 1 
i 11 64.58009 1.038668 82 60 0 0.5 0 0 0 1 
i 14 64.65771 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 64.81295 1.360477 61 60 0 0.5 0 0 0 1 
i 11 64.81295 1.360477 61 60 0 0.5 0 0 0 1 
i 13 64.81295 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 64.9019 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 64.97952 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 65.03797 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 65.03797 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 65.16179 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 65.1775 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 65.1775 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 65.23156 1.199573 73 60 0 0.5 0 0 0 1 
i 11 65.23156 1.360477 73 60 0 0.5 0 0 0 1 
i 13 65.23156 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 65.45657 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 65.45657 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 65.45657 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 65.47574 1.360477 80 60 0 0.5 0 0 0 1 
i 11 65.47574 0.7168602 80 60 0 0.5 0 0 0 1 
i 11 65.4836 2.325902 71 60 0 0.5 0 0 0 1 
i 11 65.49931 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 65.5804 2.486806 83 60 0 0.5 0 0 0 1 
i 11 65.5804 1.360477 83 60 0 0.5 0 0 0 1 
i 13 65.5804 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 65.59045 1.521381 51 60 0 0.5 0 0 0 1 
i 11 65.75135 1.360477 51 60 0 0.5 0 0 0 1 
i 13 65.75135 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 65.80541 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 65.80541 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 65.87518 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 66.00905 1.521381 63 60 0 0.5 0 0 0 1 
i 13 66.11936 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 66.11936 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 66.16995 1.360477 63 60 0 0.5 0 0 0 1 
i 13 66.16995 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 66.22401 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 66.22401 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 66.39497 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 66.39497 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 66.42766 1.521381 75 60 0 0.5 0 0 0 1 
i 11 66.44117 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 66.44902 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 66.57505 2.325902 70 60 0 0.5 0 0 0 1 
i 13 66.58856 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 66.67184 2.64771 82 60 0 0.5 0 0 0 1 
i 11 66.73595 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 66.80791 1.360477 49 60 0 0.5 0 0 0 1 
i 13 66.81357 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 66.81357 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 66.83275 2.325902 82 60 0 0.5 0 0 0 1 
i 13 66.83275 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 66.86763 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 66.91037 1.038668 75 60 0 0.5 0 0 0 1 
i 10 66.94745 1.360477 53 60 0 0.5 0 0 0 1 
i 11 66.96882 1.038668 49 60 0 0.5 0 0 0 1 
i 13 66.96882 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 67.05776 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 67.09264 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 67.10835 1.038668 53 60 0 0.5 0 0 0 1 
i 13 67.10835 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 67.18944 1.038668 83 60 0 0.5 0 0 0 1 
i 10 67.22652 1.360477 61 60 0 0.5 0 0 0 1 
i 14 67.23218 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 67.37957 1.360477 70 60 0 0.5 0 0 0 1 
i 11 67.38742 1.038668 61 60 0 0.5 0 0 0 1 
i 13 67.38742 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 67.47636 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 67.47636 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 67.61243 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 67.61243 0.3950519 49 60 0 0.5 0 0 0 1 
i 16 67.61243 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 67.64512 1.360477 73 60 0 0.5 0 0 0 1 
i 13 67.70137 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 67.75197 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 67.75197 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 67.75197 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 67.80603 1.038668 73 60 0 0.5 0 0 0 1 
i 13 67.80603 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 67.92639 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 68.00401 2.64771 51 60 0 0.5 0 0 0 1 
i 11 68.00401 2.64771 51 60 0 0.5 0 0 0 1 
i 13 68.03104 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 68.03104 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 68.03104 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 68.08729 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 68.11998 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 68.28308 2.64771 59 60 0 0.5 0 0 0 1 
i 13 68.32582 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 68.34499 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 68.34499 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 68.34499 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 68.42261 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 68.44964 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 68.44964 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 68.58352 2.486806 63 60 0 0.5 0 0 0 1 
i 11 68.60489 1.360477 59 60 0 0.5 0 0 0 1 
i 13 68.60489 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 68.70168 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 68.74442 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 68.7636 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 68.7636 0.3950519 82 60 0 0.5 0 0 0 1 
i 16 68.7636 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 68.84122 2.64771 75 60 0 0.5 0 0 0 1 
i 11 68.84122 2.64771 75 60 0 0.5 0 0 0 1 
i 10 68.86259 1.199573 71 60 0 0.5 0 0 0 1 
i 13 68.96943 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 68.96943 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 69.01564 1.360477 80 60 0 0.5 0 0 0 1 
i 11 69.01564 1.360477 80 60 0 0.5 0 0 0 1 
i 13 69.02349 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 69.06623 2.004093 63 60 0 0.5 0 0 0 1 
i 10 69.12029 2.64771 83 60 0 0.5 0 0 0 1 
i 11 69.12029 2.64771 83 60 0 0.5 0 0 0 1 
i 13 69.16303 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 69.2485 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 69.33744 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 69.3453 0.7168602 71 60 0 0.5 0 0 0 1 
i 14 69.38804 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 69.4421 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 69.61305 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 69.66711 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 69.79313 2.64771 70 60 0 0.5 0 0 0 1 
i 13 69.80664 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 69.80664 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 69.89212 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 69.95403 2.325902 70 60 0 0.5 0 0 0 1 
i 13 69.98106 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 69.98106 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 70.03165 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 70.08571 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 70.08571 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 70.21173 2.64771 82 60 0 0.5 0 0 0 1 
i 11 70.21393 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 70.25667 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 70.25667 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 70.25667 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 70.27584 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 70.3478 1.360477 49 60 0 0.5 0 0 0 1 
i 11 70.37264 2.325902 82 60 0 0.5 0 0 0 1 
i 13 70.45026 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 70.47163 0.8777643 71 60 0 0.5 0 0 0 1 
i 10 70.48734 2.325902 53 60 0 0.5 0 0 0 1 
i 11 70.50871 1.038668 49 60 0 0.5 0 0 0 1 
i 14 70.53574 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 70.53574 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 70.63253 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 70.64824 1.038668 53 60 0 0.5 0 0 0 1 
i 10 70.66176 1.360477 58 60 0 0.5 0 0 0 1 
i 13 70.67527 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 70.67527 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 70.69445 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 70.70796 1.199573 87 60 0 0.5 0 0 0 1 
i 13 70.72933 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 70.76641 1.360477 61 60 0 0.5 0 0 0 1 
i 11 70.82266 1.038668 58 60 0 0.5 0 0 0 1 
i 13 70.83052 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 70.86886 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 70.90594 1.360477 65 60 0 0.5 0 0 0 1 
i 13 70.91946 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 70.91946 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 70.92731 1.038668 61 60 0 0.5 0 0 0 1 
i 15 70.95434 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 70.97005 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 71.06685 1.038668 65 60 0 0.5 0 0 0 1 
i 13 71.09388 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 71.09388 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 71.09388 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 71.14447 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 71.18501 1.360477 73 60 0 0.5 0 0 0 1 
i 11 71.19067 0.7168602 87 60 0 0.5 0 0 0 1 
i 13 71.24912 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 71.33806 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 71.33806 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 71.33806 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 71.34592 1.038668 73 60 0 0.5 0 0 0 1 
i 13 71.37295 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 71.37295 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 71.38866 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 71.5439 2.486806 51 60 0 0.5 0 0 0 1 
i 11 71.5439 2.64771 51 60 0 0.5 0 0 0 1 
i 13 71.5439 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 71.5439 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 71.56307 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 71.60362 1.360477 85 60 0 0.5 0 0 0 1 
i 14 71.61367 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 71.66772 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 71.76452 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 71.82297 1.682285 59 60 0 0.5 0 0 0 1 
i 11 71.82297 1.682285 59 60 0 0.5 0 0 0 1 
i 13 71.82297 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 71.82297 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 71.93548 1.038668 53 60 0 0.5 0 0 0 1 
i 10 71.9625 2.64771 63 60 0 0.5 0 0 0 1 
i 11 71.9625 2.64771 63 60 0 0.5 0 0 0 1 
i 13 71.9625 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 71.9625 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 71.98168 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 72.08633 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 72.13692 1.360477 68 60 0 0.5 0 0 0 1 
i 11 72.13692 0.7168602 68 60 0 0.5 0 0 0 1 
i 13 72.13692 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 72.18752 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 72.24157 1.682285 71 60 0 0.5 0 0 0 1 
i 11 72.24157 1.682285 71 60 0 0.5 0 0 0 1 
i 13 72.24157 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 72.24157 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 72.38111 2.64771 75 60 0 0.5 0 0 0 1 
i 11 72.38111 2.004093 75 60 0 0.5 0 0 0 1 
i 13 72.38111 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 72.38111 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 72.40814 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 72.46659 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 72.55553 1.360477 80 60 0 0.5 0 0 0 1 
i 11 72.55553 1.360477 80 60 0 0.5 0 0 0 1 
i 13 72.55553 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 72.55553 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 72.60612 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 72.66018 1.682285 83 60 0 0.5 0 0 0 1 
i 11 72.66018 1.682285 83 60 0 0.5 0 0 0 1 
i 13 72.66018 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 72.66018 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 72.77488 1.521381 54 60 0 0.5 0 0 0 1 
i 13 72.78054 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 72.79971 2.64771 87 60 0 0.5 0 0 0 1 
i 11 72.79971 2.64771 87 60 0 0.5 0 0 0 1 
i 14 72.79971 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 72.83113 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 72.83113 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 72.83113 0.3950519 51 60 0 0.5 0 0 0 1 
i 17 72.83113 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 72.88519 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 72.91441 1.521381 58 60 0 0.5 0 0 0 1 
i 13 72.93578 0.3950519 54 60 0 0.5 0 0 0 1 
i 17 72.93578 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 73.02473 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 73.07532 0.7168602 58 60 0 0.5 0 0 0 1 
i 13 73.07532 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 73.10235 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 73.1102 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 73.1102 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 73.19914 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 73.24974 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 73.24974 0.3950519 63 60 0 0.5 0 0 0 1 
i 16 73.24974 0.3950519 63 60 0 0.5 0 0 0 1 
i 17 73.24974 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 73.25759 1.038668 54 60 0 0.5 0 0 0 1 
i 13 73.3038 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 73.33302 1.521381 70 60 0 0.5 0 0 0 1 
i 13 73.33521 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 73.44333 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 73.49392 1.360477 70 60 0 0.5 0 0 0 1 
i 13 73.49392 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 73.49392 0.3950519 70 60 0 0.5 0 0 0 1 
i 17 73.49392 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 73.52881 0.3950519 71 60 0 0.5 0 0 0 1 
i 16 73.52881 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 73.5794 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 73.61209 1.521381 78 60 0 0.5 0 0 0 1 
i 10 73.65702 2.64771 47 60 0 0.5 0 0 0 1 
i 11 73.65702 1.038668 47 60 0 0.5 0 0 0 1 
i 13 73.66834 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 73.66834 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 73.66834 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 73.71894 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 73.75162 0.555956 82 60 0 0.5 0 0 0 1 
i 17 73.77299 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 73.88769 1.360477 49 60 0 0.5 0 0 0 1 
i 13 73.89335 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 73.91253 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 73.91253 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 73.91253 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 73.91253 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 73.94741 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 73.94741 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 74.02723 1.360477 53 60 0 0.5 0 0 0 1 
i 11 74.04074 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 74.0486 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 74.0486 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 74.08695 0.3950519 87 60 0 0.5 0 0 0 1 
i 17 74.08695 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 74.0948 1.038668 78 60 0 0.5 0 0 0 1 
i 13 74.13754 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 74.18813 1.038668 53 60 0 0.5 0 0 0 1 
i 13 74.18813 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 74.18813 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 74.23653 2.486806 59 60 0 0.5 0 0 0 1 
i 13 74.31196 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 74.37041 0.7168602 49 60 0 0.5 0 0 0 1 
i 11 74.39744 2.325902 59 60 0 0.5 0 0 0 1 
i 14 74.39744 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 74.41661 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 74.44583 1.360477 65 60 0 0.5 0 0 0 1 
i 10 74.55049 2.486806 68 60 0 0.5 0 0 0 1 
i 11 74.60674 1.038668 65 60 0 0.5 0 0 0 1 
i 13 74.60674 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 74.60674 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 74.62245 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 74.63377 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 74.69222 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 74.71139 2.325902 68 60 0 0.5 0 0 0 1 
i 13 74.71139 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 74.71139 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 74.7249 1.360477 73 60 0 0.5 0 0 0 1 
i 13 74.73056 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 74.83175 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 74.88581 1.038668 73 60 0 0.5 0 0 0 1 
i 14 74.88581 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 74.94426 1.360477 47 60 0 0.5 0 0 0 1 
i 10 74.96909 2.486806 80 60 0 0.5 0 0 0 1 
i 13 75.04105 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 75.08379 1.360477 51 60 0 0.5 0 0 0 1 
i 11 75.08379 1.038668 51 60 0 0.5 0 0 0 1 
i 11 75.12999 2.004093 80 60 0 0.5 0 0 0 1 
i 13 75.12999 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 75.12999 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 75.14351 1.360477 85 60 0 0.5 0 0 0 1 
i 10 75.18844 2.486806 54 60 0 0.5 0 0 0 1 
i 11 75.18844 1.682285 54 60 0 0.5 0 0 0 1 
i 13 75.25035 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 75.26606 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 75.30441 1.038668 85 60 0 0.5 0 0 0 1 
i 13 75.30441 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 75.30441 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 75.35501 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 75.4056 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 75.4056 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 75.5024 1.360477 63 60 0 0.5 0 0 0 1 
i 11 75.5024 1.360477 63 60 0 0.5 0 0 0 1 
i 13 75.51025 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 75.51025 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 75.51025 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 75.52942 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 75.68467 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 75.68467 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 75.74092 0.7168602 56 60 0 0.5 0 0 0 1 
i 13 75.77361 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 75.8242 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 75.8242 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 75.8242 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 75.90968 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 75.921 1.360477 75 60 0 0.5 0 0 0 1 
i 11 75.921 1.360477 75 60 0 0.5 0 0 0 1 
i 13 75.94803 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 75.99862 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 75.99862 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 75.99862 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 76.02565 2.486806 78 60 0 0.5 0 0 0 1 
i 11 76.02565 2.325902 78 60 0 0.5 0 0 0 1 
i 10 76.0357 1.360477 46 60 0 0.5 0 0 0 1 
i 13 76.04922 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 76.14035 6.187601 49 60 0 0.5 0 0 0 1 
i 13 76.15387 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 76.19661 1.038668 46 60 0 0.5 0 0 0 1 
i 13 76.22363 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 76.24281 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 76.24281 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 76.27989 2.64771 53 60 0 0.5 0 0 0 1 
i 11 76.30126 5.865793 49 60 0 0.5 0 0 0 1 
i 13 76.32829 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 76.33961 1.360477 87 60 0 0.5 0 0 0 1 
i 11 76.33961 1.360477 87 60 0 0.5 0 0 0 1 
i 14 76.34746 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 76.34746 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 76.41723 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 76.44079 2.325902 53 60 0 0.5 0 0 0 1 
i 10 76.45431 1.360477 58 60 0 0.5 0 0 0 1 
i 13 76.46782 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 76.51841 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 76.51841 0.3950519 46 60 0 0.5 0 0 0 1 
i 11 76.61521 1.038668 58 60 0 0.5 0 0 0 1 
i 14 76.62307 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 76.64224 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 76.66141 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 76.66141 0.3950519 87 60 0 0.5 0 0 0 1 
i 15 76.66141 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 76.69849 2.64771 65 60 0 0.5 0 0 0 1 
i 14 76.7626 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 76.79748 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 76.79748 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 76.8594 2.325902 65 60 0 0.5 0 0 0 1 
i 10 76.87291 1.360477 70 60 0 0.5 0 0 0 1 
i 13 76.88643 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 76.93702 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 76.93702 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 76.97756 6.187601 73 60 0 0.5 0 0 0 1 
i 13 76.99108 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 77.03382 1.038668 70 60 0 0.5 0 0 0 1 
i 14 77.04167 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 77.06084 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 77.1171 2.64771 77 60 0 0.5 0 0 0 1 
i 11 77.11929 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 77.13847 5.865793 73 60 0 0.5 0 0 0 1 
i 13 77.1812 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 77.1812 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 77.19691 1.521381 47 60 0 0.5 0 0 0 1 
i 11 77.19691 1.360477 47 60 0 0.5 0 0 0 1 
i 13 77.19691 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 77.20257 5.543985 61 60 0 0.5 0 0 0 1 
i 13 77.26668 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 77.278 2.325902 77 60 0 0.5 0 0 0 1 
i 10 77.29152 1.360477 82 60 0 0.5 0 0 0 1 
i 13 77.30503 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 77.35562 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 77.35562 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 77.39617 6.187601 85 60 0 0.5 0 0 0 1 
i 13 77.40622 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 77.45242 1.038668 82 60 0 0.5 0 0 0 1 
i 13 77.46027 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 77.46027 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 77.51087 1.521381 56 60 0 0.5 0 0 0 1 
i 13 77.51087 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 77.55707 2.325902 85 60 0 0.5 0 0 0 1 
i 13 77.59981 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 77.61552 1.521381 59 60 0 0.5 0 0 0 1 
i 11 77.61552 1.038668 59 60 0 0.5 0 0 0 1 
i 13 77.61552 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 77.63469 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 77.63469 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 77.68529 1.360477 61 60 0 0.5 0 0 0 1 
i 13 77.68529 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 77.77423 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 77.82482 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 77.83268 1.038668 56 60 0 0.5 0 0 0 1 
i 13 77.84053 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 77.84053 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 77.87888 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 77.87888 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 77.9103 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 77.9103 0.3950519 49 60 0 0.5 0 0 0 1 
i 16 77.9103 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 77.92947 1.521381 68 60 0 0.5 0 0 0 1 
i 11 77.92947 1.360477 68 60 0 0.5 0 0 0 1 
i 13 77.92947 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 78.03412 1.521381 71 60 0 0.5 0 0 0 1 
i 11 78.03412 1.360477 71 60 0 0.5 0 0 0 1 
i 13 78.03412 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 78.04983 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 78.04983 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 78.04983 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 78.04983 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 78.10389 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 78.15448 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 78.24343 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 78.25914 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 78.25914 0.3950519 59 60 0 0.5 0 0 0 1 
i 16 78.25914 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 78.3289 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 78.34808 1.521381 80 60 0 0.5 0 0 0 1 
i 11 78.34808 1.360477 80 60 0 0.5 0 0 0 1 
i 13 78.34808 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 78.44926 3.774039 46 60 0 0.5 0 0 0 1 
i 13 78.44926 0.3950519 46 60 0 0.5 0 0 0 1 
i 10 78.45273 1.521381 83 60 0 0.5 0 0 0 1 
i 11 78.45273 0.7168602 83 60 0 0.5 0 0 0 1 
i 13 78.46844 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 78.46844 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 78.46844 0.3950519 65 60 0 0.5 0 0 0 1 
i 16 78.46844 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 78.5225 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 78.55392 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 78.57309 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 78.57309 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 78.57309 0.3950519 68 60 0 0.5 0 0 0 1 
i 16 78.57309 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 78.62368 1.360477 51 60 0 0.5 0 0 0 1 
i 11 78.62368 1.360477 51 60 0 0.5 0 0 0 1 
i 13 78.62368 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 78.67774 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 78.72833 1.360477 54 60 0 0.5 0 0 0 1 
i 13 78.72833 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 78.74751 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 78.74751 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 78.74751 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 78.77107 3.291327 46 60 0 0.5 0 0 0 1 
i 10 78.86787 3.774039 58 60 0 0.5 0 0 0 1 
i 11 78.86787 1.360477 58 60 0 0.5 0 0 0 1 
i 13 78.86787 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 78.88704 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 78.88704 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 78.88704 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 78.97252 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 78.99169 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 78.99169 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 78.99169 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 78.99169 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 79.05014 1.038668 54 60 0 0.5 0 0 0 1 
i 14 79.09288 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 79.09634 0.3950519 83 60 0 0.5 0 0 0 1 
i 16 79.09634 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 79.14694 1.199573 66 60 0 0.5 0 0 0 1 
i 11 79.14694 1.360477 66 60 0 0.5 0 0 0 1 
i 13 79.14694 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 79.16611 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 79.16611 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 79.16611 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 79.19753 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 79.19753 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 79.2673 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 79.2673 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 79.28647 3.774039 70 60 0 0.5 0 0 0 1 
i 13 79.28647 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 79.29433 3.291327 61 60 0 0.5 0 0 0 1 
i 11 79.3641 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 79.37195 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 79.39112 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 79.41815 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 79.46089 1.360477 75 60 0 0.5 0 0 0 1 
i 11 79.46089 1.360477 75 60 0 0.5 0 0 0 1 
i 13 79.46089 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 79.51149 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 79.51149 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 79.56554 1.360477 78 60 0 0.5 0 0 0 1 
i 13 79.56554 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 79.60828 3.291327 70 60 0 0.5 0 0 0 1 
i 14 79.61614 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 79.6859 0.7168602 63 60 0 0.5 0 0 0 1 
i 14 79.6859 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 79.70508 3.774039 82 60 0 0.5 0 0 0 1 
i 11 79.70508 3.613135 82 60 0 0.5 0 0 0 1 
i 13 79.70508 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 79.7365 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 79.79055 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 79.80973 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 79.81978 2.64771 53 60 0 0.5 0 0 0 1 
i 13 79.84115 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 79.88735 1.038668 78 60 0 0.5 0 0 0 1 
i 10 79.92443 3.774039 56 60 0 0.5 0 0 0 1 
i 14 79.93009 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 79.98068 2.325902 53 60 0 0.5 0 0 0 1 
i 13 79.98068 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 80.00771 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 80.03474 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 80.03474 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 80.08533 3.613135 56 60 0 0.5 0 0 0 1 
i 13 80.08533 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 80.10451 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 80.10451 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 80.13154 3.291327 85 60 0 0.5 0 0 0 1 
i 13 80.1551 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 80.20916 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 80.23838 2.64771 65 60 0 0.5 0 0 0 1 
i 13 80.25975 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 80.34303 3.774039 68 60 0 0.5 0 0 0 1 
i 13 80.34869 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 80.34869 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 80.38011 0.3950519 46 60 0 0.5 0 0 0 1 
i 15 80.38011 0.3950519 46 60 0 0.5 0 0 0 1 
i 11 80.39929 2.325902 65 60 0 0.5 0 0 0 1 
i 13 80.39929 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 80.45335 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 80.47691 2.004093 58 60 0 0.5 0 0 0 1 
i 13 80.48476 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 80.48476 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 80.48476 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 80.50394 3.613135 68 60 0 0.5 0 0 0 1 
i 13 80.50394 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 80.57371 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 80.6243 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 80.6243 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 80.6243 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 80.65699 2.64771 77 60 0 0.5 0 0 0 1 
i 13 80.67836 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 80.72895 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 80.72895 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 80.72895 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 80.76164 3.774039 80 60 0 0.5 0 0 0 1 
i 14 80.79872 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 80.79872 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 80.81789 2.325902 77 60 0 0.5 0 0 0 1 
i 13 80.81789 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 80.90337 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 80.90337 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 80.92254 3.613135 80 60 0 0.5 0 0 0 1 
i 13 80.92254 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 80.99231 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 81.02373 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 81.0429 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 81.0429 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 81.0429 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 81.09696 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 81.12838 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 81.14756 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 81.14756 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 81.14756 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 81.21732 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 81.21732 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 81.26792 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 81.27577 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 81.32197 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 81.32197 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 81.32197 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 81.37257 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 81.43668 1.843189 44 60 0 0.5 0 0 0 1 
i 13 81.44233 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 81.46151 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 81.46151 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 81.46151 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 81.54699 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 81.56616 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 81.56616 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 81.56616 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 81.63593 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 81.63593 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 81.63593 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 81.66735 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 81.66735 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 81.68652 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 81.74058 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 81.74058 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 81.772 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 81.772 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 81.79117 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 81.86094 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 81.91153 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 81.91153 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 81.91939 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 81.96559 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 82.01618 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 82.01618 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 82.02404 1.360477 47 60 0 0.5 0 0 0 1 
i 11 82.02404 1.360477 47 60 0 0.5 0 0 0 1 
i 13 82.08595 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 82.08595 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 82.10513 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 82.16357 1.360477 51 60 0 0.5 0 0 0 1 
i 11 82.16357 1.360477 51 60 0 0.5 0 0 0 1 
i 13 82.1906 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 82.1906 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 82.20978 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 82.2412 0.3950519 44 60 0 0.5 0 0 0 1 
i 10 82.26822 1.360477 54 60 0 0.5 0 0 0 1 
i 11 82.26822 1.360477 54 60 0 0.5 0 0 0 1 
i 13 82.27954 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 82.33014 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 82.33014 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 82.34585 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 82.36283 1.360477 89 60 0 0.5 0 0 0 1 
i 13 82.3842 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 82.43479 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 82.43479 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 82.44264 1.360477 59 60 0 0.5 0 0 0 1 
i 11 82.44264 1.360477 59 60 0 0.5 0 0 0 1 
i 13 82.48538 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 82.50456 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 82.50456 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 82.52373 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 82.563 0.7168602 44 60 0 0.5 0 0 0 1 
i 10 82.58218 1.360477 63 60 0 0.5 0 0 0 1 
i 11 82.58218 1.360477 63 60 0 0.5 0 0 0 1 
i 13 82.59003 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 82.60921 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 82.60921 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 82.6598 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 82.68683 1.360477 66 60 0 0.5 0 0 0 1 
i 11 82.68683 1.360477 66 60 0 0.5 0 0 0 1 
i 13 82.74874 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 82.74874 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 82.76445 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 82.84554 0.7168602 89 60 0 0.5 0 0 0 1 
i 13 82.85339 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 82.85339 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 82.86125 1.360477 71 60 0 0.5 0 0 0 1 
i 11 82.86125 1.360477 71 60 0 0.5 0 0 0 1 
i 2 82.88481 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 82.90399 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 82.92316 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 82.92316 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 82.98946 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 82.98946 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 83.00078 1.360477 75 60 0 0.5 0 0 0 1 
i 11 83.00078 1.360477 75 60 0 0.5 0 0 0 1 
i 13 83.00864 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 83.02781 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 83.02781 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 83.07841 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 83.10543 1.360477 78 60 0 0.5 0 0 0 1 
i 11 83.10543 1.360477 78 60 0 0.5 0 0 0 1 
i 10 83.11548 1.360477 46 60 0 0.5 0 0 0 1 
i 13 83.129 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 83.129 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 83.129 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 83.129 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 83.18306 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 83.23365 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 83.23365 0.3950519 54 60 0 0.5 0 0 0 1 
i 16 83.23365 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 83.27639 1.038668 46 60 0 0.5 0 0 0 1 
i 10 83.27985 1.360477 83 60 0 0.5 0 0 0 1 
i 11 83.27985 1.360477 83 60 0 0.5 0 0 0 1 
i 13 83.30342 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 83.30342 0.3950519 56 60 0 0.5 0 0 0 1 
i 18 83.30342 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 83.32259 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 83.40807 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 83.40807 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 83.40807 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 83.41939 2.486806 87 60 0 0.5 0 0 0 1 
i 11 83.41939 2.325902 87 60 0 0.5 0 0 0 1 
i 13 83.42724 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 83.49701 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 83.5476 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 83.5476 0.3950519 63 60 0 0.5 0 0 0 1 
i 16 83.5476 0.3950519 63 60 0 0.5 0 0 0 1 
i 17 83.5476 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 83.5982 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 83.60166 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 83.65225 0.3950519 66 60 0 0.5 0 0 0 1 
i 14 83.65225 0.3950519 66 60 0 0.5 0 0 0 1 
i 15 83.65225 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 83.72202 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 83.72202 0.3950519 68 60 0 0.5 0 0 0 1 
i 16 83.72202 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 83.7412 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 83.82667 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 83.82667 0.3950519 71 60 0 0.5 0 0 0 1 
i 17 83.82667 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 83.96621 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 83.96621 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 83.96621 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 84.07086 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 84.07086 0.3950519 78 60 0 0.5 0 0 0 1 
i 16 84.07086 0.3950519 78 60 0 0.5 0 0 0 1 
i 18 84.07086 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 84.14063 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 84.14063 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 84.14063 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 84.24528 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 84.24528 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 84.24528 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 84.2767 2.64771 47 60 0 0.5 0 0 0 1 
i 11 84.2767 2.64771 47 60 0 0.5 0 0 0 1 
i 13 84.2767 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 84.2767 0.3950519 47 60 0 0.5 0 0 0 1 
i 2 84.38481 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 84.38481 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 84.38481 0.3950519 87 60 0 0.5 0 0 0 1 
i 16 84.38481 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 84.92031 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 85.02843 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 85.10259 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 85.26349 1.521381 43 60 0 0.5 0 0 0 1 
i 13 85.56393 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 85.56393 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 85.56393 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 85.70693 1.521381 88 60 0 0.5 0 0 0 1 
i 11 85.70693 1.360477 88 60 0 0.5 0 0 0 1 
i 13 85.70693 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 85.70693 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 85.7462 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 86.06801 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 86.20755 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 86.35055 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 86.38982 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 86.62049 2.64771 45 60 0 0.5 0 0 0 1 
i 11 86.7814 2.325902 45 60 0 0.5 0 0 0 1 
i 13 86.7814 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 86.7814 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 86.9244 1.360477 86 60 0 0.5 0 0 0 1 
i 11 86.9244 1.360477 86 60 0 0.5 0 0 0 1 
i 13 86.9244 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 86.9244 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 86.9244 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 87.02905 1.360477 89 60 0 0.5 0 0 0 1 
i 11 87.02905 0.7168602 89 60 0 0.5 0 0 0 1 
i 13 87.42501 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 87.56801 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 87.67266 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 87.99447 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 88.06863 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 88.06863 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 88.06863 0.3950519 45 60 0 0.5 0 0 0 1 
i 16 88.06863 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 88.12049 3.774039 88 60 0 0.5 0 0 0 1 
i 11 88.2814 3.613135 88 60 0 0.5 0 0 0 1 
i 13 88.2814 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 88.2814 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 88.71225 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 88.92501 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 88.96429 1.360477 43 60 0 0.5 0 0 0 1 
i 11 88.96429 1.360477 43 60 0 0.5 0 0 0 1 
i 10 89.10382 1.360477 47 60 0 0.5 0 0 0 1 
i 11 89.10382 1.360477 47 60 0 0.5 0 0 0 1 
i 13 89.2861 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 89.2861 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 89.42563 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 89.56863 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 89.56863 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 89.56863 0.3950519 88 60 0 0.5 0 0 0 1 
i 16 89.56863 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 89.92971 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 90.06925 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 90.16038 1.360477 45 60 0 0.5 0 0 0 1 
i 13 90.21225 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 90.24713 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 90.32129 1.038668 45 60 0 0.5 0 0 0 1 
i 10 90.46429 2.486806 86 60 0 0.5 0 0 0 1 
i 11 90.46429 2.325902 86 60 0 0.5 0 0 0 1 
i 13 90.6431 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 90.6431 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 90.6431 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 90.7861 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 90.85586 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 90.85586 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 91.21694 1.360477 43 60 0 0.5 0 0 0 1 
i 11 91.21694 1.360477 43 60 0 0.5 0 0 0 1 
i 13 91.21694 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 91.35648 1.360477 47 60 0 0.5 0 0 0 1 
i 11 91.35648 1.360477 47 60 0 0.5 0 0 0 1 
i 13 91.35648 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 91.42971 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 91.49948 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 91.52085 4.900368 84 60 0 0.5 0 0 0 1 
i 11 91.68175 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 91.69527 1.360477 89 60 0 0.5 0 0 0 1 
i 11 91.85617 1.038668 89 60 0 0.5 0 0 0 1 
i 13 91.86056 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 91.86056 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 92.0001 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 92.0001 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 92.00356 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 92.00356 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 92.07333 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 92.07333 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 92.17798 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 92.17798 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 92.17798 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 92.32537 3.934943 84 60 0 0.5 0 0 0 1 
i 10 92.41304 1.199573 45 60 0 0.5 0 0 0 1 
i 11 92.57395 1.038668 45 60 0 0.5 0 0 0 1 
i 13 92.57395 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 92.64718 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 92.75622 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 92.78671 1.360477 88 60 0 0.5 0 0 0 1 
i 11 92.78671 1.360477 88 60 0 0.5 0 0 0 1 
i 13 92.78671 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 92.8395 2.325902 48 60 0 0.5 0 0 0 1 
i 10 92.91712 0.7168602 41 60 0 0.5 0 0 0 1 
i 13 93.21756 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 93.21756 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 93.21756 0.3950519 45 60 0 0.5 0 0 0 1 
i 16 93.21756 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 93.29079 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 93.29079 0.3950519 84 60 0 0.5 0 0 0 1 
i 17 93.32221 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 93.39984 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 93.43033 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 93.43033 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 93.63051 1.360477 43 60 0 0.5 0 0 0 1 
i 11 93.64402 1.038668 48 60 0 0.5 0 0 0 1 
i 13 93.79141 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 93.84327 1.199573 86 60 0 0.5 0 0 0 1 
i 13 93.93095 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 93.93441 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 93.94793 1.360477 89 60 0 0.5 0 0 0 1 
i 11 94.00418 1.038668 86 60 0 0.5 0 0 0 1 
i 13 94.00418 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 94.10883 1.360477 89 60 0 0.5 0 0 0 1 
i 13 94.10883 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 94.11322 0.7168602 43 60 0 0.5 0 0 0 1 
i 10 94.25275 2.004093 47 60 0 0.5 0 0 0 1 
i 11 94.25275 1.038668 47 60 0 0.5 0 0 0 1 
i 14 94.43503 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 94.57803 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 94.57803 0.3950519 84 60 0 0.5 0 0 0 1 
i 17 94.57803 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 94.60945 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 94.60945 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 94.64779 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 94.64779 0.3950519 86 60 0 0.5 0 0 0 1 
i 16 94.64779 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 94.68707 1.360477 41 60 0 0.5 0 0 0 1 
i 11 94.68707 1.360477 41 60 0 0.5 0 0 0 1 
i 13 94.75245 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 94.75245 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 94.75245 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 94.8266 2.64771 45 60 0 0.5 0 0 0 1 
i 11 94.8266 2.64771 45 60 0 0.5 0 0 0 1 
i 10 95.00102 1.360477 50 60 0 0.5 0 0 0 1 
i 11 95.00102 1.360477 50 60 0 0.5 0 0 0 1 
i 13 95.00888 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 95.14841 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 95.21818 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 95.22164 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 95.30493 1.360477 91 60 0 0.5 0 0 0 1 
i 13 95.32283 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 95.46583 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 95.52208 1.038668 88 60 0 0.5 0 0 0 1 
i 11 95.53999 0.7168602 47 60 0 0.5 0 0 0 1 
i 13 95.65249 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 95.65249 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 95.78764 0.7168602 91 60 0 0.5 0 0 0 1 
i 13 95.79203 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 95.79203 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 95.8618 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 95.86526 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 95.86526 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 95.88317 6.187601 43 60 0 0.5 0 0 0 1 
i 13 95.96645 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 95.96645 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 96.0048 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 96.04407 5.865793 43 60 0 0.5 0 0 0 1 
i 10 96.05758 1.521381 48 60 0 0.5 0 0 0 1 
i 14 96.10945 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 96.21849 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 96.25684 1.360477 86 60 0 0.5 0 0 0 1 
i 11 96.25684 1.360477 86 60 0 0.5 0 0 0 1 
i 10 96.36149 1.360477 89 60 0 0.5 0 0 0 1 
i 11 96.36149 1.360477 89 60 0 0.5 0 0 0 1 
i 13 96.36588 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 96.43565 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 96.5403 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 96.57864 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 96.58303 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 96.6833 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 96.74394 0.555956 40 60 0 0.5 0 0 0 1 
i 11 96.8621 0.7168602 48 60 0 0.5 0 0 0 1 
i 13 97.00949 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 97.00949 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 97.07926 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 97.07926 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 97.10063 1.360477 41 60 0 0.5 0 0 0 1 
i 14 97.18391 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 97.22226 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 97.22226 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 97.22226 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 97.26154 1.038668 41 60 0 0.5 0 0 0 1 
i 10 97.30993 1.360477 47 60 0 0.5 0 0 0 1 
i 10 97.3134 1.521381 84 60 0 0.5 0 0 0 1 
i 13 97.32691 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 97.32691 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 97.41458 1.360477 50 60 0 0.5 0 0 0 1 
i 10 97.45293 1.521381 88 60 0 0.5 0 0 0 1 
i 11 97.47084 1.038668 47 60 0 0.5 0 0 0 1 
i 11 97.4743 1.360477 84 60 0 0.5 0 0 0 1 
i 10 97.55758 6.187601 91 60 0 0.5 0 0 0 1 
i 11 97.57549 1.038668 50 60 0 0.5 0 0 0 1 
i 13 97.58334 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 97.61384 1.360477 88 60 0 0.5 0 0 0 1 
i 13 97.65311 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 97.71849 1.682285 91 60 0 0.5 0 0 0 1 
i 13 97.79265 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 97.79611 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 97.8973 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 97.93565 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 98.0403 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 98.17417 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 98.19208 6.187601 40 60 0 0.5 0 0 0 1 
i 11 98.19208 3.291327 40 60 0 0.5 0 0 0 1 
i 16 98.19208 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 98.29673 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 98.29673 0.3950519 43 60 0 0.5 0 0 0 1 
i 16 98.29673 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 98.33508 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 98.3665 2.64771 45 60 0 0.5 0 0 0 1 
i 11 98.3665 0.7168602 45 60 0 0.5 0 0 0 1 
i 13 98.3665 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 98.3665 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 98.43973 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 98.43973 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 98.47115 2.64771 48 60 0 0.5 0 0 0 1 
i 11 98.47115 2.64771 48 60 0 0.5 0 0 0 1 
i 13 98.47115 0.3950519 48 60 0 0.5 0 0 0 1 
i 15 98.47115 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 98.47115 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 98.56575 1.360477 83 60 0 0.5 0 0 0 1 
i 13 98.57926 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 98.57926 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 98.6704 1.360477 86 60 0 0.5 0 0 0 1 
i 13 98.68391 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 98.68391 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 98.72665 1.038668 83 60 0 0.5 0 0 0 1 
i 10 98.77505 1.360477 89 60 0 0.5 0 0 0 1 
i 11 98.8313 1.038668 86 60 0 0.5 0 0 0 1 
i 13 98.83569 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 98.93595 1.038668 89 60 0 0.5 0 0 0 1 
i 13 98.94034 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 99.01011 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 99.11476 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 99.15311 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 99.25776 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 99.32753 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 99.33192 1.682285 45 60 0 0.5 0 0 0 1 
i 13 99.47931 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 99.47931 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 99.58396 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 99.58396 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 99.62231 2.64771 81 60 0 0.5 0 0 0 1 
i 13 99.62231 0.3950519 81 60 0 0.5 0 0 0 1 
i 16 99.62231 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 99.64934 3.934943 91 60 0 0.5 0 0 0 1 
i 14 99.65373 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 99.72696 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 99.72696 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 99.72696 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 99.72696 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 99.72696 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 99.75838 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 99.75838 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 99.8665 5.543985 88 60 0 0.5 0 0 0 1 
i 11 99.8665 5.543985 88 60 0 0.5 0 0 0 1 
i 13 99.8665 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 99.8665 0.3950519 88 60 0 0.5 0 0 0 1 
i 16 99.8665 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 99.94412 2.325902 81 60 0 0.5 0 0 0 1 
i 13 99.97115 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 99.97115 0.3950519 91 60 0 0.5 0 0 0 1 
i 16 99.97115 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 100.1229 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 100.2276 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 100.2659 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 100.2973 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 100.402 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 100.5101 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 100.6148 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 100.7665 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 100.7665 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 100.8498 1.360477 47 60 0 0.5 0 0 0 1 
i 10 100.8533 1.521381 84 60 0 0.5 0 0 0 1 
i 13 100.8712 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 100.8712 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 100.8712 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 100.9095 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 100.9095 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 100.9545 1.360477 50 60 0 0.5 0 0 0 1 
i 11 101.0107 1.038668 47 60 0 0.5 0 0 0 1 
i 13 101.0107 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 101.0107 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 101.0142 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 101.1154 1.038668 50 60 0 0.5 0 0 0 1 
i 13 101.1154 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 101.1154 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 101.1154 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 101.1537 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 101.1537 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 101.2584 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 101.2584 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 101.336 1.038668 84 60 0 0.5 0 0 0 1 
i 13 101.4102 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 101.5148 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 101.5532 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 101.6543 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 101.6578 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 101.732 2.64771 40 60 0 0.5 0 0 0 1 
i 13 101.759 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 101.7669 2.004093 41 60 0 0.5 0 0 0 1 
i 11 101.7669 2.004093 41 60 0 0.5 0 0 0 1 
i 13 101.7973 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 101.902 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 101.9064 2.004093 45 60 0 0.5 0 0 0 1 
i 11 101.9064 2.004093 45 60 0 0.5 0 0 0 1 
i 10 102.011 2.004093 48 60 0 0.5 0 0 0 1 
i 11 102.011 2.004093 48 60 0 0.5 0 0 0 1 
i 14 102.0538 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 102.0887 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 102.0887 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 102.1056 1.360477 83 60 0 0.5 0 0 0 1 
i 11 102.1506 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 102.2103 1.360477 86 60 0 0.5 0 0 0 1 
i 13 102.2282 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 102.2282 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 102.2665 1.038668 83 60 0 0.5 0 0 0 1 
i 13 102.2665 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 102.2665 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 102.2665 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 102.3115 2.486806 52 60 0 0.5 0 0 0 1 
i 14 102.3328 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 102.3712 1.038668 86 60 0 0.5 0 0 0 1 
i 13 102.3712 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 102.3712 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 102.441 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 102.441 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 102.441 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 102.4724 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 102.4724 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 102.5456 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 102.5456 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 102.5456 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 102.6974 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 102.7323 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 102.7942 1.682285 52 60 0 0.5 0 0 0 1 
i 13 102.8718 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 102.9102 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 102.9765 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 103.0148 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 103.0846 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 103.116 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 103.1622 2.64771 81 60 0 0.5 0 0 0 1 
i 11 103.1622 2.325902 81 60 0 0.5 0 0 0 1 
i 13 103.1892 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 103.2669 2.004093 84 60 0 0.5 0 0 0 1 
i 11 103.2669 2.004093 84 60 0 0.5 0 0 0 1 
i 13 103.341 0.3950519 40 60 0 0.5 0 0 0 1 
i 18 103.341 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 103.3759 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 103.3759 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 103.3759 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 103.4413 2.004093 89 60 0 0.5 0 0 0 1 
i 11 103.4413 2.004093 89 60 0 0.5 0 0 0 1 
i 13 103.484 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 103.484 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 103.5154 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 103.5154 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 103.5154 0.3950519 45 60 0 0.5 0 0 0 1 
i 17 103.5154 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 103.5808 2.64771 93 60 0 0.5 0 0 0 1 
i 11 103.5808 2.64771 93 60 0 0.5 0 0 0 1 
i 13 103.5887 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 103.5887 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 103.6201 0.3950519 48 60 0 0.5 0 0 0 1 
i 15 103.6201 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 103.6201 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 103.7282 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 103.7282 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 103.7596 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 103.7596 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 103.7631 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 103.7631 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 103.9026 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 103.9846 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 104.1276 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 104.1804 2.325902 41 60 0 0.5 0 0 0 1 
i 13 104.2323 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 104.3413 2.325902 41 60 0 0.5 0 0 0 1 
i 13 104.3718 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 104.3976 4.57856 38 60 0 0.5 0 0 0 1 
i 13 104.4032 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 104.4067 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 104.4944 4.900368 50 60 0 0.5 0 0 0 1 
i 13 104.5462 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 104.6553 4.57856 50 60 0 0.5 0 0 0 1 
i 13 104.6631 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 104.6631 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 104.7712 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 104.7712 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 104.7712 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 104.8759 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 104.8759 0.3950519 84 60 0 0.5 0 0 0 1 
i 16 104.8759 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 104.8803 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 104.9771 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 105.0154 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 105.0154 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 105.0154 0.3950519 88 60 0 0.5 0 0 0 1 
i 17 105.0154 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 105.0503 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 105.0503 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 105.1898 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 105.1898 0.3950519 93 60 0 0.5 0 0 0 1 
i 18 105.1898 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 105.2021 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 105.3067 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 105.4149 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 105.5239 3.291327 38 60 0 0.5 0 0 0 1 
i 13 105.6207 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 105.6455 1.360477 83 60 0 0.5 0 0 0 1 
i 11 105.8064 1.038668 83 60 0 0.5 0 0 0 1 
i 13 105.8335 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 105.8457 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 105.9246 1.360477 91 60 0 0.5 0 0 0 1 
i 13 105.9504 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 105.9504 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 106.0855 1.038668 91 60 0 0.5 0 0 0 1 
i 14 106.1282 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 106.225 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 106.2643 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 106.2643 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 106.3859 1.038668 95 60 0 0.5 0 0 0 1 
i 10 106.3982 1.360477 40 60 0 0.5 0 0 0 1 
i 13 106.4073 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 106.4073 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 106.4893 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 106.5591 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 106.7021 1.360477 81 60 0 0.5 0 0 0 1 
i 11 106.7021 1.360477 81 60 0 0.5 0 0 0 1 
i 13 106.7021 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 106.8687 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 106.8809 0.7168602 40 60 0 0.5 0 0 0 1 
i 13 106.9079 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 107.1207 1.360477 93 60 0 0.5 0 0 0 1 
i 11 107.1207 1.360477 93 60 0 0.5 0 0 0 1 
i 13 107.1207 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 107.1329 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 107.1329 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 107.2027 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 107.3457 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 107.3457 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 107.5515 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 107.5515 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 107.5594 1.521381 41 60 0 0.5 0 0 0 1 
i 11 107.5594 1.360477 41 60 0 0.5 0 0 0 1 
i 13 107.7643 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 107.7643 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 107.7643 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 107.7766 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 107.8812 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 107.8982 2.64771 83 60 0 0.5 0 0 0 1 
i 11 108.0591 1.360477 83 60 0 0.5 0 0 0 1 
i 13 108.0591 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 108.1773 1.360477 91 60 0 0.5 0 0 0 1 
i 13 108.1952 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 108.3168 1.360477 95 60 0 0.5 0 0 0 1 
i 13 108.3382 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 108.4202 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 108.4202 0.3950519 38 60 0 0.5 0 0 0 1 
i 11 108.4777 1.038668 95 60 0 0.5 0 0 0 1 
i 13 108.4777 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 108.5248 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 108.5248 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 108.5248 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 108.66 0.7168602 91 60 0 0.5 0 0 0 1 
i 13 108.7027 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 108.7027 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 108.7825 0.7168602 53 60 0 0.5 0 0 0 1 
i 10 108.8118 2.486806 40 60 0 0.5 0 0 0 1 
i 11 108.8118 2.325902 40 60 0 0.5 0 0 0 1 
i 13 108.8388 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 108.8388 0.3950519 50 60 0 0.5 0 0 0 1 
i 16 108.8388 0.3950519 50 60 0 0.5 0 0 0 1 
i 16 108.9434 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 108.9547 2.64771 81 60 0 0.5 0 0 0 1 
i 11 108.9547 2.64771 81 60 0 0.5 0 0 0 1 
i 14 108.9818 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 109.0908 1.360477 48 60 0 0.5 0 0 0 1 
i 11 109.0908 1.360477 48 60 0 0.5 0 0 0 1 
i 13 109.1213 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 109.1213 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 109.1336 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 109.2304 2.486806 52 60 0 0.5 0 0 0 1 
i 11 109.2304 2.325902 52 60 0 0.5 0 0 0 1 
i 13 109.2766 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 109.3463 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 109.3734 2.64771 93 60 0 0.5 0 0 0 1 
i 11 109.3734 1.682285 93 60 0 0.5 0 0 0 1 
i 13 109.4126 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 109.5522 0.3950519 52 60 0 0.5 0 0 0 1 
i 11 109.6681 0.7168602 83 60 0 0.5 0 0 0 1 
i 13 109.6952 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 109.7772 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 109.7772 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 109.8683 2.64771 38 60 0 0.5 0 0 0 1 
i 13 109.9202 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 109.9202 0.3950519 81 60 0 0.5 0 0 0 1 
i 16 109.9202 0.3950519 81 60 0 0.5 0 0 0 1 
i 16 109.9899 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 110.0292 2.325902 38 60 0 0.5 0 0 0 1 
i 13 110.0562 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 110.0562 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 110.1722 2.486806 79 60 0 0.5 0 0 0 1 
i 11 110.1722 1.038668 79 60 0 0.5 0 0 0 1 
i 13 110.1958 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 110.1958 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 110.2869 2.64771 50 60 0 0.5 0 0 0 1 
i 13 110.3388 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 110.3388 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 110.3388 0.3950519 93 60 0 0.5 0 0 0 1 
i 16 110.3388 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 110.351 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 110.4208 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 110.4478 2.325902 50 60 0 0.5 0 0 0 1 
i 13 110.5254 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 110.5638 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 110.5908 2.486806 91 60 0 0.5 0 0 0 1 
i 11 110.5908 2.325902 91 60 0 0.5 0 0 0 1 
i 10 110.6863 0.7168602 43 60 0 0.5 0 0 0 1 
i 13 110.7696 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 110.8394 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 110.9126 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 110.9824 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 110.9946 0.3950519 38 60 0 0.5 0 0 0 1 
i 15 110.9946 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 111.0993 1.521381 41 60 0 0.5 0 0 0 1 
i 11 111.0993 1.360477 41 60 0 0.5 0 0 0 1 
i 13 111.0993 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 111.0993 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 111.0993 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 111.1376 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 111.1376 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 111.2074 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 111.2074 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 111.3042 0.7168602 93 60 0 0.5 0 0 0 1 
i 10 111.3435 2.64771 48 60 0 0.5 0 0 0 1 
i 11 111.3435 0.7168602 48 60 0 0.5 0 0 0 1 
i 13 111.3435 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 111.3435 0.3950519 48 60 0 0.5 0 0 0 1 
i 15 111.4132 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 111.4381 1.360477 83 60 0 0.5 0 0 0 1 
i 11 111.4594 1.038668 79 60 0 0.5 0 0 0 1 
i 10 111.5179 1.521381 53 60 0 0.5 0 0 0 1 
i 11 111.5179 0.7168602 53 60 0 0.5 0 0 0 1 
i 13 111.5179 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 111.5179 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 111.5562 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 111.5562 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 111.599 1.038668 83 60 0 0.5 0 0 0 1 
i 14 111.626 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 111.6383 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 111.7429 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 111.7813 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 111.8567 1.360477 95 60 0 0.5 0 0 0 1 
i 10 111.8645 1.038668 86 60 0 0.5 0 0 0 1 
i 13 111.9208 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 111.9871 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 112.0176 1.038668 95 60 0 0.5 0 0 0 1 
i 13 112.0254 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 112.0569 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 112.1615 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 112.1999 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 112.3089 1.682285 48 60 0 0.5 0 0 0 1 
i 13 112.3394 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 112.3473 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 112.3516 1.360477 40 60 0 0.5 0 0 0 1 
i 11 112.3516 1.360477 40 60 0 0.5 0 0 0 1 
i 13 112.3516 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 112.3516 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 112.373 1.199573 36 60 0 0.5 0 0 0 1 
i 10 112.4563 1.360477 43 60 0 0.5 0 0 0 1 
i 11 112.4563 1.360477 43 60 0 0.5 0 0 0 1 
i 13 112.4563 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 112.4563 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 112.4833 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 112.4946 1.521381 81 60 0 0.5 0 0 0 1 
i 11 112.4946 1.360477 81 60 0 0.5 0 0 0 1 
i 13 112.4946 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 112.4946 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 112.4946 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 112.5339 0.3950519 36 60 0 0.5 0 0 0 1 
i 10 112.5993 2.64771 84 60 0 0.5 0 0 0 1 
i 11 112.5993 0.7168602 84 60 0 0.5 0 0 0 1 
i 14 112.6307 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 112.7702 1.360477 52 60 0 0.5 0 0 0 1 
i 11 112.7702 1.360477 52 60 0 0.5 0 0 0 1 
i 13 112.7702 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 112.7702 0.3950519 52 60 0 0.5 0 0 0 1 
i 15 112.7737 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 112.8557 0.3950519 36 60 0 0.5 0 0 0 1 
i 10 112.9132 1.521381 93 60 0 0.5 0 0 0 1 
i 11 112.9132 1.360477 93 60 0 0.5 0 0 0 1 
i 13 112.9132 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 112.9132 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 112.9132 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 112.9346 1.360477 89 60 0 0.5 0 0 0 1 
i 13 112.9953 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 113.0955 1.038668 89 60 0 0.5 0 0 0 1 
i 13 113.0999 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 113.1383 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 113.1775 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 113.2429 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 113.2743 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 113.4082 3.774039 38 60 0 0.5 0 0 0 1 
i 13 113.4139 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 113.5129 3.774039 41 60 0 0.5 0 0 0 1 
i 13 113.5569 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 113.5647 1.682285 84 60 0 0.5 0 0 0 1 
i 11 113.5691 3.613135 38 60 0 0.5 0 0 0 1 
i 13 113.5691 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 113.5691 0.3950519 38 60 0 0.5 0 0 0 1 
i 17 113.5691 0.3950519 38 60 0 0.5 0 0 0 1 
i 11 113.6738 0.7168602 41 60 0 0.5 0 0 0 1 
i 13 113.6738 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 113.6738 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 113.6738 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 113.6738 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 113.7121 3.774039 79 60 0 0.5 0 0 0 1 
i 11 113.7121 3.613135 79 60 0 0.5 0 0 0 1 
i 14 113.7121 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 113.8268 2.64771 50 60 0 0.5 0 0 0 1 
i 10 113.8516 1.682285 83 60 0 0.5 0 0 0 1 
i 11 113.8516 1.682285 83 60 0 0.5 0 0 0 1 
i 13 113.8516 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 113.8516 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 113.8865 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 113.9315 3.774039 53 60 0 0.5 0 0 0 1 
i 11 113.9877 1.360477 50 60 0 0.5 0 0 0 1 
i 13 113.9877 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 113.9877 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 113.9877 0.3950519 50 60 0 0.5 0 0 0 1 
i 17 113.9877 0.3950519 50 60 0 0.5 0 0 0 1 
i 11 114.0924 3.613135 53 60 0 0.5 0 0 0 1 
i 13 114.0924 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 114.0924 0.3950519 53 60 0 0.5 0 0 0 1 
i 17 114.0924 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 114.1307 1.682285 91 60 0 0.5 0 0 0 1 
i 11 114.1307 1.682285 91 60 0 0.5 0 0 0 1 
i 13 114.1307 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 114.1307 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 114.2127 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 114.2702 3.774039 95 60 0 0.5 0 0 0 1 
i 11 114.2702 3.613135 95 60 0 0.5 0 0 0 1 
i 13 114.2702 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 114.2702 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 114.3174 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 114.3557 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 114.3871 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 114.4953 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 114.5267 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 114.5301 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 114.548 1.682285 43 60 0 0.5 0 0 0 1 
i 11 114.6392 2.64771 41 60 0 0.5 0 0 0 1 
i 13 114.736 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 114.7743 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 114.8485 1.521381 47 60 0 0.5 0 0 0 1 
i 11 114.8485 1.038668 47 60 0 0.5 0 0 0 1 
i 13 114.8563 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 114.8563 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 114.9139 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 114.961 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 114.9993 0.3950519 79 60 0 0.5 0 0 0 1 
i 15 114.9993 0.3950519 79 60 0 0.5 0 0 0 1 
i 17 114.9993 0.3950519 79 60 0 0.5 0 0 0 1 
i 11 115.0308 1.038668 43 60 0 0.5 0 0 0 1 
i 14 115.0308 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 115.0826 2.64771 86 60 0 0.5 0 0 0 1 
i 13 115.1389 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 115.1389 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 115.1389 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 115.1873 3.774039 89 60 0 0.5 0 0 0 1 
i 11 115.2435 2.325902 86 60 0 0.5 0 0 0 1 
i 13 115.2435 0.3950519 86 60 0 0.5 0 0 0 1 
i 17 115.2435 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 115.2749 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 115.2749 0.3950519 50 60 0 0.5 0 0 0 1 
i 11 115.3482 0.7168602 89 60 0 0.5 0 0 0 1 
i 13 115.3482 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 115.3482 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 115.3796 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 115.3796 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 115.4179 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 115.4179 0.3950519 91 60 0 0.5 0 0 0 1 
i 16 115.4179 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 115.5 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 115.5575 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 115.5575 0.3950519 95 60 0 0.5 0 0 0 1 
i 17 115.5575 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 115.5968 0.7168602 50 60 0 0.5 0 0 0 1 
i 13 115.6046 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 115.643 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 115.6744 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 115.752 2.486806 36 60 0 0.5 0 0 0 1 
i 11 115.752 1.038668 36 60 0 0.5 0 0 0 1 
i 13 115.8139 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 115.8871 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 115.9186 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 115.9918 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 116.0232 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 116.066 1.360477 45 60 0 0.5 0 0 0 1 
i 11 116.066 1.360477 45 60 0 0.5 0 0 0 1 
i 13 116.0738 0.3950519 36 60 0 0.5 0 0 0 1 
i 14 116.0738 0.3950519 36 60 0 0.5 0 0 0 1 
i 15 116.1436 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 116.1706 2.486806 48 60 0 0.5 0 0 0 1 
i 11 116.1706 1.038668 48 60 0 0.5 0 0 0 1 
i 13 116.2011 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 116.2482 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 116.2482 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 116.2866 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 116.2866 0.3950519 79 60 0 0.5 0 0 0 1 
i 11 116.3136 2.64771 89 60 0 0.5 0 0 0 1 
i 13 116.3878 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 116.3878 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 116.4924 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 116.4924 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 116.5308 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 116.5308 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 116.6354 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 116.6668 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 116.6668 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 116.6668 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 116.7174 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 116.7872 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 116.8447 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 116.8447 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 116.8918 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 116.9302 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 117.0179 1.360477 40 60 0 0.5 0 0 0 1 
i 13 117.0314 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 117.0392 1.038668 36 60 0 0.5 0 0 0 1 
i 10 117.1225 1.360477 43 60 0 0.5 0 0 0 1 
i 13 117.136 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 117.1744 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 117.1788 1.038668 40 60 0 0.5 0 0 0 1 
i 10 117.262 2.164998 47 60 0 0.5 0 0 0 1 
i 13 117.279 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 117.2834 1.038668 43 60 0 0.5 0 0 0 1 
i 13 117.3104 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 117.3218 1.360477 81 60 0 0.5 0 0 0 1 
i 11 117.3218 1.360477 81 60 0 0.5 0 0 0 1 
i 14 117.361 0.3950519 36 60 0 0.5 0 0 0 1 
i 11 117.423 2.004093 47 60 0 0.5 0 0 0 1 
i 10 117.4264 2.486806 84 60 0 0.5 0 0 0 1 
i 11 117.4264 2.325902 84 60 0 0.5 0 0 0 1 
i 10 117.4365 1.360477 52 60 0 0.5 0 0 0 1 
i 11 117.4578 1.038668 48 60 0 0.5 0 0 0 1 
i 13 117.4883 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 117.5006 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 117.5006 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 117.5411 1.360477 55 60 0 0.5 0 0 0 1 
i 11 117.5974 1.038668 52 60 0 0.5 0 0 0 1 
i 13 117.6052 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 117.6052 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 117.6436 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 117.6436 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 117.6436 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 117.702 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 117.7404 1.360477 93 60 0 0.5 0 0 0 1 
i 11 117.7404 1.360477 93 60 0 0.5 0 0 0 1 
i 13 117.7448 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 117.7448 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 117.7482 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 117.7482 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 117.7482 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 117.7796 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 117.8258 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 117.845 0.3950519 96 60 0 0.5 0 0 0 1 
i 14 117.9192 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 117.9226 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 117.9226 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 117.9868 0.555956 77 60 0 0.5 0 0 0 1 
i 10 118.0059 2.325902 96 60 0 0.5 0 0 0 1 
i 13 118.0238 0.3950519 55 60 0 0.5 0 0 0 1 
i 14 118.0238 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 118.0622 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 118.0622 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 118.0622 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 118.0744 1.521381 38 60 0 0.5 0 0 0 1 
i 11 118.0744 1.360477 38 60 0 0.5 0 0 0 1 
i 13 118.0744 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 118.1791 1.521381 41 60 0 0.5 0 0 0 1 
i 11 118.1791 1.360477 41 60 0 0.5 0 0 0 1 
i 13 118.1791 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 118.2872 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 118.3186 2.64771 45 60 0 0.5 0 0 0 1 
i 11 118.3186 1.360477 45 60 0 0.5 0 0 0 1 
i 13 118.3186 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 118.3456 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 118.3783 1.360477 79 60 0 0.5 0 0 0 1 
i 13 118.3884 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 118.3918 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 118.4886 0.3950519 96 60 0 0.5 0 0 0 1 
i 10 118.493 1.521381 50 60 0 0.5 0 0 0 1 
i 11 118.493 1.360477 50 60 0 0.5 0 0 0 1 
i 13 118.493 0.3950519 50 60 0 0.5 0 0 0 1 
i 11 118.5392 1.038668 79 60 0 0.5 0 0 0 1 
i 13 118.5663 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 118.5977 1.521381 53 60 0 0.5 0 0 0 1 
i 11 118.5977 1.360477 53 60 0 0.5 0 0 0 1 
i 13 118.5977 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 118.6923 1.360477 88 60 0 0.5 0 0 0 1 
i 13 118.7058 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 118.718 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 118.718 0.3950519 38 60 0 0.5 0 0 0 1 
i 15 118.718 0.3950519 38 60 0 0.5 0 0 0 1 
i 16 118.718 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 118.7969 1.360477 91 60 0 0.5 0 0 0 1 
i 13 118.8104 0.3950519 96 60 0 0.5 0 0 0 1 
i 13 118.8227 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 118.8227 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 118.8227 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 118.8397 2.325902 83 60 0 0.5 0 0 0 1 
i 11 118.8532 1.038668 88 60 0 0.5 0 0 0 1 
i 13 118.861 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 118.861 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 118.9365 2.164998 95 60 0 0.5 0 0 0 1 
i 11 118.9578 1.038668 91 60 0 0.5 0 0 0 1 
i 13 118.9622 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 118.9622 0.3950519 45 60 0 0.5 0 0 0 1 
i 16 118.9622 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 119.0006 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 119.032 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 119.032 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 119.0355 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 119.0355 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 119.0974 2.004093 95 60 0 0.5 0 0 0 1 
i 11 119.1323 1.038668 96 60 0 0.5 0 0 0 1 
i 13 119.1366 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 119.1366 0.3950519 50 60 0 0.5 0 0 0 1 
i 16 119.1366 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 119.175 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 119.175 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 119.2413 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 119.2413 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 119.2413 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 119.2413 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 119.2796 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 119.2796 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 119.2919 1.360477 36 60 0 0.5 0 0 0 1 
i 11 119.2919 1.360477 36 60 0 0.5 0 0 0 1 
i 13 119.2919 0.3950519 36 60 0 0.5 0 0 0 1 
i 11 119.3224 1.038668 83 60 0 0.5 0 0 0 1 
i 13 119.4192 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 119.4192 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 119.4314 1.360477 40 60 0 0.5 0 0 0 1 
i 11 119.4314 1.360477 40 60 0 0.5 0 0 0 1 
i 13 119.4314 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 119.4349 1.521381 77 60 0 0.5 0 0 0 1 
i 11 119.4349 1.360477 77 60 0 0.5 0 0 0 1 
i 13 119.4349 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 119.4541 0.3950519 96 60 0 0.5 0 0 0 1 
i 10 119.5361 4.900368 43 60 0 0.5 0 0 0 1 
i 11 119.5361 4.900368 43 60 0 0.5 0 0 0 1 
i 13 119.5361 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 119.5744 2.64771 81 60 0 0.5 0 0 0 1 
i 11 119.5744 2.64771 81 60 0 0.5 0 0 0 1 
i 13 119.5744 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 119.6058 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 119.7105 1.360477 48 60 0 0.5 0 0 0 1 
i 11 119.7105 1.360477 48 60 0 0.5 0 0 0 1 
i 13 119.7105 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 119.7488 1.521381 86 60 0 0.5 0 0 0 1 
i 11 119.7488 1.360477 86 60 0 0.5 0 0 0 1 
i 13 119.7488 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 119.85 1.360477 52 60 0 0.5 0 0 0 1 
i 11 119.85 1.360477 52 60 0 0.5 0 0 0 1 
i 13 119.85 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 119.8535 1.521381 89 60 0 0.5 0 0 0 1 
i 11 119.8535 1.360477 89 60 0 0.5 0 0 0 1 
i 13 119.8535 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 119.9277 1.038668 45 60 0 0.5 0 0 0 1 
i 13 119.9355 0.3950519 36 60 0 0.5 0 0 0 1 
i 14 119.9355 0.3950519 36 60 0 0.5 0 0 0 1 
i 10 119.9547 4.900368 55 60 0 0.5 0 0 0 1 
i 13 119.9547 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 119.9918 0.3950519 33 60 0 0.5 0 0 0 1 
i 10 119.993 2.64771 93 60 0 0.5 0 0 0 1 
i 11 119.993 1.360477 93 60 0 0.5 0 0 0 1 
i 13 119.993 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 120.0628 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 120.075 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 120.075 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 120.0785 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 120.1527 0.3950519 33 60 0 0.5 0 0 0 1 
i 10 120.1674 1.521381 98 60 0 0.5 0 0 0 1 
i 11 120.1674 1.360477 98 60 0 0.5 0 0 0 1 
i 13 120.1674 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 120.1797 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 120.1797 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 120.218 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 120.218 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 120.218 0.3950519 81 60 0 0.5 0 0 0 1 
i 16 120.218 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 120.2495 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 120.2765 1.682285 55 60 0 0.5 0 0 0 1 
i 13 120.2878 0.3950519 83 60 0 0.5 0 0 0 1 
i 16 120.2878 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 120.3541 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 120.3541 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 120.3833 2.486806 35 60 0 0.5 0 0 0 1 
i 13 120.3925 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 120.3925 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 120.3925 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 120.488 2.486806 38 60 0 0.5 0 0 0 1 
i 13 120.4936 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 120.4936 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 120.4971 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 120.4971 0.3950519 89 60 0 0.5 0 0 0 1 
i 16 120.4971 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 120.5442 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 120.5926 2.486806 41 60 0 0.5 0 0 0 1 
i 14 120.5983 0.3950519 55 60 0 0.5 0 0 0 1 
i 11 120.6096 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 120.6366 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 120.6366 0.3950519 93 60 0 0.5 0 0 0 1 
i 16 120.6366 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 120.6489 2.325902 38 60 0 0.5 0 0 0 1 
i 13 120.6489 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 120.7064 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 120.7064 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 120.7535 2.325902 41 60 0 0.5 0 0 0 1 
i 13 120.7535 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 120.7919 4.900368 79 60 0 0.5 0 0 0 1 
i 11 120.7919 4.900368 79 60 0 0.5 0 0 0 1 
i 13 120.7919 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 120.8019 2.486806 47 60 0 0.5 0 0 0 1 
i 13 120.8111 0.3950519 98 60 0 0.5 0 0 0 1 
i 16 120.8111 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 120.8233 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 120.8617 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 120.866 2.004093 35 60 0 0.5 0 0 0 1 
i 10 120.9066 2.486806 50 60 0 0.5 0 0 0 1 
i 11 120.9628 2.325902 47 60 0 0.5 0 0 0 1 
i 13 120.9628 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 121.0112 2.486806 53 60 0 0.5 0 0 0 1 
i 11 121.0675 2.325902 50 60 0 0.5 0 0 0 1 
i 13 121.0675 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 121.1058 1.360477 88 60 0 0.5 0 0 0 1 
i 11 121.1058 1.360477 88 60 0 0.5 0 0 0 1 
i 13 121.1058 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 121.1721 2.325902 53 60 0 0.5 0 0 0 1 
i 13 121.1721 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 121.1879 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 121.2105 4.900368 91 60 0 0.5 0 0 0 1 
i 11 121.2105 2.64771 91 60 0 0.5 0 0 0 1 
i 13 121.2105 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 121.2803 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 121.2925 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 121.2925 0.3950519 38 60 0 0.5 0 0 0 1 
i 15 121.2925 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 121.3849 1.360477 96 60 0 0.5 0 0 0 1 
i 11 121.3849 1.360477 96 60 0 0.5 0 0 0 1 
i 13 121.3849 0.3950519 96 60 0 0.5 0 0 0 1 
i 13 121.3972 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 121.3972 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 121.3972 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 121.4355 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 121.4355 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 121.449 0.8777643 84 60 0 0.5 0 0 0 1 
i 13 121.4669 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 121.4669 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 121.4669 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 121.5053 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 121.5053 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 121.6021 1.038668 93 60 0 0.5 0 0 0 1 
i 13 121.6065 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 121.6065 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 121.6099 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 121.6527 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 121.7111 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 121.7111 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 121.7111 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 121.7495 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 121.7495 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 121.8158 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 121.8158 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 121.8158 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 121.8315 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 121.8485 2.486806 77 60 0 0.5 0 0 0 1 
i 13 121.8541 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 121.8541 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 121.8855 0.3950519 55 60 0 0.5 0 0 0 1 
i 15 121.8855 0.3950519 55 60 0 0.5 0 0 0 1 
i 14 121.9239 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 121.9317 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 121.9361 0.3950519 38 60 0 0.5 0 0 0 1 
i 11 122.0094 2.325902 77 60 0 0.5 0 0 0 1 
i 13 122.0094 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 122.0285 0.3950519 96 60 0 0.5 0 0 0 1 
i 14 122.0285 0.3950519 96 60 0 0.5 0 0 0 1 
i 13 122.0408 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 122.0578 2.486806 83 60 0 0.5 0 0 0 1 
i 13 122.0791 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 122.1105 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 122.1624 2.486806 86 60 0 0.5 0 0 0 1 
i 11 122.2073 2.64771 55 60 0 0.5 0 0 0 1 
i 11 122.2187 2.325902 83 60 0 0.5 0 0 0 1 
i 13 122.2187 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 122.2501 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 122.2671 2.486806 89 60 0 0.5 0 0 0 1 
i 11 122.3233 2.325902 86 60 0 0.5 0 0 0 1 
i 13 122.3233 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 122.3547 0.3950519 50 60 0 0.5 0 0 0 1 
i 11 122.428 2.325902 89 60 0 0.5 0 0 0 1 
i 13 122.428 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 122.4594 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 122.4751 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 122.4751 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 122.4764 2.486806 95 60 0 0.5 0 0 0 1 
i 13 122.4977 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 122.5291 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 122.5662 2.64771 33 60 0 0.5 0 0 0 1 
i 13 122.5797 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 122.5797 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 122.581 2.486806 98 60 0 0.5 0 0 0 1 
i 11 122.6373 2.325902 95 60 0 0.5 0 0 0 1 
i 13 122.6373 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 122.653 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 122.653 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 122.6709 1.521381 36 60 0 0.5 0 0 0 1 
i 13 122.6844 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 122.6844 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 122.7227 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 122.7227 0.3950519 79 60 0 0.5 0 0 0 1 
i 15 122.7227 0.3950519 79 60 0 0.5 0 0 0 1 
i 11 122.7271 1.682285 33 60 0 0.5 0 0 0 1 
i 11 122.7419 2.325902 98 60 0 0.5 0 0 0 1 
i 13 122.7419 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 122.7542 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 122.7542 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 122.8104 1.521381 40 60 0 0.5 0 0 0 1 
i 11 122.8318 1.360477 36 60 0 0.5 0 0 0 1 
i 13 122.8623 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 122.8623 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 122.8623 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 122.8937 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 122.8937 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 122.9669 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 122.9669 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 122.9713 1.360477 40 60 0 0.5 0 0 0 1 
i 10 122.9848 1.521381 45 60 0 0.5 0 0 0 1 
i 13 122.9983 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 122.9983 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 123.0489 0.3950519 33 60 0 0.5 0 0 0 1 
i 13 123.0716 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 123.0716 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 123.0716 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 123.0895 1.521381 48 60 0 0.5 0 0 0 1 
i 13 123.103 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 123.103 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 123.1413 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 123.1413 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 123.1457 1.360477 45 60 0 0.5 0 0 0 1 
i 13 123.1536 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 123.1728 0.3950519 55 60 0 0.5 0 0 0 1 
i 14 123.1728 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 123.229 1.521381 52 60 0 0.5 0 0 0 1 
i 11 123.2504 1.360477 48 60 0 0.5 0 0 0 1 
i 13 123.2809 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 123.2809 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 123.2931 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 123.2966 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 123.3664 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 123.3855 0.3950519 98 60 0 0.5 0 0 0 1 
i 14 123.3855 0.3950519 98 60 0 0.5 0 0 0 1 
i 15 123.3855 0.3950519 98 60 0 0.5 0 0 0 1 
i 11 123.3899 1.360477 52 60 0 0.5 0 0 0 1 
i 13 123.3978 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 123.4675 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 123.5059 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 123.5722 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 123.6105 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 123.6926 0.3950519 33 60 0 0.5 0 0 0 1 
i 14 123.6926 0.3950519 33 60 0 0.5 0 0 0 1 
i 13 123.7117 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 123.7152 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 123.785 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 123.7972 0.3950519 36 60 0 0.5 0 0 0 1 
i 15 123.7972 0.3950519 36 60 0 0.5 0 0 0 1 
i 16 123.7972 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 123.8164 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 123.9245 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 123.9367 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 123.9367 0.3950519 40 60 0 0.5 0 0 0 1 
i 15 123.9367 0.3950519 40 60 0 0.5 0 0 0 1 
i 17 123.9367 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 123.9402 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 123.9402 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 124.01 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 124.01 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 124.0291 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 124.0414 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 124.0414 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 124.0414 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 124.0662 2.64771 76 60 0 0.5 0 0 0 1 
i 11 124.1068 2.004093 91 60 0 0.5 0 0 0 1 
i 13 124.1112 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 124.1112 0.3950519 45 60 0 0.5 0 0 0 1 
i 18 124.1112 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 124.1495 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 124.1495 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 124.2158 0.3950519 48 60 0 0.5 0 0 0 1 
i 15 124.2158 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 124.2158 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 124.2271 0.3950519 76 60 0 0.5 0 0 0 1 
i 10 124.2406 1.521381 81 60 0 0.5 0 0 0 1 
i 13 124.2542 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 124.2542 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 124.3362 0.3950519 33 60 0 0.5 0 0 0 1 
i 10 124.3453 1.521381 84 60 0 0.5 0 0 0 1 
i 13 124.3553 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 124.3553 0.3950519 52 60 0 0.5 0 0 0 1 
i 15 124.3553 0.3950519 52 60 0 0.5 0 0 0 1 
i 16 124.3553 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 124.3588 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 124.3588 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 124.4015 1.360477 81 60 0 0.5 0 0 0 1 
i 14 124.4286 0.3950519 91 60 0 0.5 0 0 0 1 
i 1 124.46 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 124.46 0.3950519 55 60 0 0.5 0 0 0 1 
i 14 124.46 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 124.4848 1.521381 88 60 0 0.5 0 0 0 1 
i 11 124.5062 1.360477 84 60 0 0.5 0 0 0 1 
i 13 124.5489 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 124.5681 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 124.5681 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 124.6457 1.360477 88 60 0 0.5 0 0 0 1 
i 13 124.6536 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 124.6558 1.360477 56 60 0 0.5 0 0 0 1 
i 11 124.658 0.3950519 33 60 0 0.5 0 0 0 1 
i 10 124.6592 1.521381 93 60 0 0.5 0 0 0 1 
i 13 124.6728 0.3950519 98 60 0 0.5 0 0 0 1 
i 14 124.6728 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 124.7234 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 124.7639 1.521381 96 60 0 0.5 0 0 0 1 
i 11 124.8167 1.038668 56 60 0 0.5 0 0 0 1 
i 11 124.8202 1.360477 93 60 0 0.5 0 0 0 1 
i 13 124.828 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 124.8707 1.682285 76 60 0 0.5 0 0 0 1 
i 11 124.9248 1.682285 96 60 0 0.5 0 0 0 1 
i 13 124.9675 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 125.0147 1.360477 34 60 0 0.5 0 0 0 1 
i 11 125.0147 1.360477 34 60 0 0.5 0 0 0 1 
i 14 125.0147 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 125.0722 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 125.1385 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 125.142 0.3950519 93 60 0 0.5 0 0 0 1 
i 1 125.1926 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 125.1926 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 125.2466 0.3950519 96 60 0 0.5 0 0 0 1 
i 13 125.2972 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 125.2972 0.3950519 79 60 0 0.5 0 0 0 1 
i 15 125.2972 0.3950519 79 60 0 0.5 0 0 0 1 
i 16 125.2972 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 125.367 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 125.367 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 125.367 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 125.4716 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 125.4716 0.3950519 84 60 0 0.5 0 0 0 1 
i 16 125.4716 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 125.6112 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 125.6112 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 125.6112 0.3950519 88 60 0 0.5 0 0 0 1 
i 18 125.6112 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 125.6583 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 125.7123 1.360477 54 60 0 0.5 0 0 0 1 
i 11 125.7123 0.7168602 54 60 0 0.5 0 0 0 1 
i 13 125.7158 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 125.7158 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 125.7158 0.3950519 91 60 0 0.5 0 0 0 1 
i 17 125.7158 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 125.7856 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 125.7856 0.3950519 93 60 0 0.5 0 0 0 1 
i 16 125.7856 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 125.8362 0.3950519 76 60 0 0.5 0 0 0 1 
i 10 125.8519 1.360477 58 60 0 0.5 0 0 0 1 
i 13 125.8519 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 125.8519 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 125.8689 1.682285 100 60 0 0.5 0 0 0 1 
i 13 125.8902 0.3950519 96 60 0 0.5 0 0 0 1 
i 14 125.8902 0.3950519 96 60 0 0.5 0 0 0 1 
i 15 125.8902 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 126.1737 1.038668 58 60 0 0.5 0 0 0 1 
i 10 126.1759 1.521381 35 60 0 0.5 0 0 0 1 
i 11 126.3368 1.360477 35 60 0 0.5 0 0 0 1 
i 13 126.3368 0.3950519 35 60 0 0.5 0 0 0 1 
i 15 126.3368 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 126.3516 0.3950519 100 60 0 0.5 0 0 0 1 
i 13 126.356 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 126.4955 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 126.5147 7.31393 77 60 0 0.5 0 0 0 1 
i 11 126.5147 4.57856 77 60 0 0.5 0 0 0 1 
i 13 126.5147 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 126.5147 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 126.5338 0.8777643 96 60 0 0.5 0 0 0 1 
i 13 126.5338 0.3950519 96 60 0 0.5 0 0 0 1 
i 13 126.6734 0.3950519 100 60 0 0.5 0 0 0 1 
i 11 126.6778 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 126.8557 0.3950519 96 60 0 0.5 0 0 0 1 
i 10 126.9084 1.521381 56 60 0 0.5 0 0 0 1 
i 13 126.9804 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 126.9952 0.3950519 100 60 0 0.5 0 0 0 1 
i 11 127.0693 1.360477 56 60 0 0.5 0 0 0 1 
i 13 127.0693 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 127.0693 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 127.0693 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 127.1583 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 127.2123 1.360477 97 60 0 0.5 0 0 0 1 
i 11 127.2123 1.360477 97 60 0 0.5 0 0 0 1 
i 14 127.2123 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 127.4282 1.360477 34 60 0 0.5 0 0 0 1 
i 10 127.5712 1.521381 75 60 0 0.5 0 0 0 1 
i 11 127.5891 1.038668 34 60 0 0.5 0 0 0 1 
i 13 127.5891 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 127.5891 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 127.713 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 127.7321 0.7168602 75 60 0 0.5 0 0 0 1 
i 13 127.7321 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 127.8019 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 127.8019 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 127.8547 1.038668 37 60 0 0.5 0 0 0 1 
i 13 127.856 0.3950519 97 60 0 0.5 0 0 0 1 
i 11 128.0156 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 128.1259 1.360477 54 60 0 0.5 0 0 0 1 
i 13 128.2328 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 128.2654 1.360477 58 60 0 0.5 0 0 0 1 
i 11 128.2868 1.038668 54 60 0 0.5 0 0 0 1 
i 13 128.2868 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 128.2868 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 128.3374 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 128.3758 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 128.4084 1.521381 99 60 0 0.5 0 0 0 1 
i 11 128.4263 1.038668 58 60 0 0.5 0 0 0 1 
i 14 128.4263 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 128.4455 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 128.4848 1.360477 32 60 0 0.5 0 0 0 1 
i 11 128.4848 1.360477 32 60 0 0.5 0 0 0 1 
i 11 128.5693 1.360477 99 60 0 0.5 0 0 0 1 
i 13 128.5693 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 128.5693 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 128.5894 0.7168602 35 60 0 0.5 0 0 0 1 
i 11 128.5894 0.7168602 35 60 0 0.5 0 0 0 1 
i 11 128.6976 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 128.729 1.360477 39 60 0 0.5 0 0 0 1 
i 11 128.729 1.360477 39 60 0 0.5 0 0 0 1 
i 16 128.8066 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 128.9113 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 128.9113 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 128.9304 0.3950519 54 60 0 0.5 0 0 0 1 
i 16 129.0508 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 129.07 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 129.0891 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 129.0891 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 129.124 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 129.213 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 129.2174 1.360477 53 60 0 0.5 0 0 0 1 
i 11 129.2174 1.038668 53 60 0 0.5 0 0 0 1 
i 10 129.2849 1.038668 78 60 0 0.5 0 0 0 1 
i 10 129.322 1.360477 56 60 0 0.5 0 0 0 1 
i 11 129.322 1.360477 56 60 0 0.5 0 0 0 1 
i 13 129.4502 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 129.6259 1.360477 97 60 0 0.5 0 0 0 1 
i 13 129.6438 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 129.6438 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 129.6438 0.3950519 56 60 0 0.5 0 0 0 1 
i 16 129.6438 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 129.6809 1.521381 34 60 0 0.5 0 0 0 1 
i 13 129.6944 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 129.7328 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 129.7654 1.360477 101 60 0 0.5 0 0 0 1 
i 11 129.7676 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 129.7676 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 129.7855 2.64771 37 60 0 0.5 0 0 0 1 
i 11 129.7868 1.038668 97 60 0 0.5 0 0 0 1 
i 13 129.7868 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 129.7868 0.3950519 97 60 0 0.5 0 0 0 1 
i 11 129.8418 1.360477 34 60 0 0.5 0 0 0 1 
i 11 129.9464 2.325902 37 60 0 0.5 0 0 0 1 
i 10 129.9848 1.360477 75 60 0 0.5 0 0 0 1 
i 11 129.9848 1.360477 75 60 0 0.5 0 0 0 1 
i 13 130.1636 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 130.1636 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 130.1828 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 130.2482 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 130.2683 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 130.2683 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 130.2874 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 130.3066 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 130.3066 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 130.3764 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 130.3764 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 130.3764 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 130.3786 1.521381 54 60 0 0.5 0 0 0 1 
i 13 130.4304 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 130.5181 1.521381 58 60 0 0.5 0 0 0 1 
i 11 130.5395 1.360477 54 60 0 0.5 0 0 0 1 
i 13 130.57 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 130.679 1.360477 58 60 0 0.5 0 0 0 1 
i 13 130.8072 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 130.822 1.360477 99 60 0 0.5 0 0 0 1 
i 11 130.822 1.360477 99 60 0 0.5 0 0 0 1 
i 14 130.8613 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 130.8984 6.026697 32 60 0 0.5 0 0 0 1 
i 13 130.9119 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 130.9502 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 131.0008 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 131.0008 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 131.003 2.486806 35 60 0 0.5 0 0 0 1 
i 13 131.02 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 131.0593 1.038668 32 60 0 0.5 0 0 0 1 
i 13 131.1438 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 131.1438 0.3950519 99 60 0 0.5 0 0 0 1 
i 16 131.1438 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 131.1639 2.325902 35 60 0 0.5 0 0 0 1 
i 10 131.2158 1.521381 78 60 0 0.5 0 0 0 1 
i 11 131.3418 2.325902 77 60 0 0.5 0 0 0 1 
i 11 131.3767 1.360477 78 60 0 0.5 0 0 0 1 
i 13 131.3811 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 131.3811 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 131.4857 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 131.5049 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 131.5555 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 131.5555 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 131.6309 1.360477 53 60 0 0.5 0 0 0 1 
i 13 131.6444 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 131.6636 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 131.6636 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 131.6985 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 131.7356 3.452231 56 60 0 0.5 0 0 0 1 
i 13 131.7874 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 131.7918 1.038668 53 60 0 0.5 0 0 0 1 
i 10 131.8786 2.64771 97 60 0 0.5 0 0 0 1 
i 11 131.8965 1.038668 56 60 0 0.5 0 0 0 1 
i 10 132.0181 2.64771 101 60 0 0.5 0 0 0 1 
i 13 132.0247 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 132.0395 2.325902 97 60 0 0.5 0 0 0 1 
i 13 132.1136 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 132.1136 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 132.1293 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 132.179 2.325902 101 60 0 0.5 0 0 0 1 
i 13 132.2183 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 132.2183 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 132.2183 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 132.2689 1.360477 39 60 0 0.5 0 0 0 1 
i 13 132.2689 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 132.3072 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 132.3229 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 132.3421 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 132.3465 4.57856 32 60 0 0.5 0 0 0 1 
i 13 132.3613 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 132.3613 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 132.5008 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 132.5008 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 132.5907 1.038668 39 60 0 0.5 0 0 0 1 
i 10 132.6447 1.682285 59 60 0 0.5 0 0 0 1 
i 11 132.6447 1.038668 59 60 0 0.5 0 0 0 1 
i 14 132.6683 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 132.773 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 132.773 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 132.7921 1.360477 54 60 0 0.5 0 0 0 1 
i 11 132.7921 1.360477 54 60 0 0.5 0 0 0 1 
i 13 132.7921 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 132.8619 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 132.9125 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 132.9508 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 132.9508 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 132.9508 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 133.0049 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 133.0555 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 133.1331 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 133.1444 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 133.1837 2.004093 56 60 0 0.5 0 0 0 1 
i 10 133.2164 0.7168602 80 60 0 0.5 0 0 0 1 
i 10 133.2208 1.199573 34 60 0 0.5 0 0 0 1 
i 10 133.294 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 133.3119 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 133.3254 2.64771 37 60 0 0.5 0 0 0 1 
i 11 133.3817 1.038668 34 60 0 0.5 0 0 0 1 
i 13 133.3817 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 133.4357 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 133.4357 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 133.4863 2.325902 37 60 0 0.5 0 0 0 1 
i 13 133.4863 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 133.5055 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 133.5247 1.360477 75 60 0 0.5 0 0 0 1 
i 11 133.5247 1.360477 75 60 0 0.5 0 0 0 1 
i 13 133.5247 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 133.6102 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 133.6102 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 133.6293 1.360477 78 60 0 0.5 0 0 0 1 
i 11 133.6293 1.360477 78 60 0 0.5 0 0 0 1 
i 13 133.6293 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 133.6485 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 133.6485 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 133.6485 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 133.788 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 133.788 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 133.8836 2.64771 53 60 0 0.5 0 0 0 1 
i 11 133.932 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 133.9555 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 133.9555 0.3950519 32 60 0 0.5 0 0 0 1 
i 17 133.9555 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 134.0253 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 134.0253 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 134.0445 2.325902 53 60 0 0.5 0 0 0 1 
i 13 134.0445 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 134.058 2.64771 58 60 0 0.5 0 0 0 1 
i 13 134.13 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 134.13 0.3950519 37 60 0 0.5 0 0 0 1 
i 17 134.13 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 134.1491 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 134.1683 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 134.1683 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 134.2189 1.360477 58 60 0 0.5 0 0 0 1 
i 13 134.2189 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 134.2224 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 134.273 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 134.273 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 134.3619 1.360477 99 60 0 0.5 0 0 0 1 
i 11 134.3619 1.360477 99 60 0 0.5 0 0 0 1 
i 13 134.3619 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 134.3833 1.199573 95 60 0 0.5 0 0 0 1 
i 10 134.5812 2.64771 73 60 0 0.5 0 0 0 1 
i 13 134.5992 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 134.6881 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 134.6881 0.3950519 53 60 0 0.5 0 0 0 1 
i 17 134.6881 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 134.7208 1.199573 77 60 0 0.5 0 0 0 1 
i 11 134.7422 1.360477 73 60 0 0.5 0 0 0 1 
i 13 134.7422 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 134.7736 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 134.7927 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 134.7927 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 134.7927 0.3950519 56 60 0 0.5 0 0 0 1 
i 16 134.7927 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 134.8254 3.774039 80 60 0 0.5 0 0 0 1 
i 13 134.8625 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 134.8625 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 134.866 0.7168602 95 60 0 0.5 0 0 0 1 
i 14 134.866 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 134.8817 1.038668 77 60 0 0.5 0 0 0 1 
i 13 134.8817 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 134.9863 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 135.0055 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 135.0055 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 135.2428 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 135.2428 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 135.3081 2.004093 80 60 0 0.5 0 0 0 1 
i 10 135.3138 2.64771 94 60 0 0.5 0 0 0 1 
i 13 135.3317 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 135.3858 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 135.4172 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 135.4172 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 135.4185 1.199573 97 60 0 0.5 0 0 0 1 
i 11 135.4747 2.325902 94 60 0 0.5 0 0 0 1 
i 13 135.4747 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 135.4948 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 135.5061 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 135.5253 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 135.5253 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 135.5253 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 135.5253 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 135.558 2.64771 101 60 0 0.5 0 0 0 1 
i 11 135.5794 1.038668 97 60 0 0.5 0 0 0 1 
i 13 135.5794 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 135.63 0.3950519 80 60 0 0.5 0 0 0 1 
i 17 135.63 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 135.7189 2.325902 101 60 0 0.5 0 0 0 1 
i 13 135.7189 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 135.8088 1.360477 39 60 0 0.5 0 0 0 1 
i 11 135.8088 1.360477 39 60 0 0.5 0 0 0 1 
i 10 135.8166 2.164998 30 60 0 0.5 0 0 0 1 
i 13 135.8166 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 135.8279 0.7168602 58 60 0 0.5 0 0 0 1 
i 13 135.8864 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 135.9753 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 135.9753 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 136.0294 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 136.1183 0.3950519 94 60 0 0.5 0 0 0 1 
i 17 136.1183 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 136.1306 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 136.1384 1.682285 30 60 0 0.5 0 0 0 1 
i 14 136.1497 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 136.223 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 136.223 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 136.223 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 136.2736 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 136.332 2.486806 54 60 0 0.5 0 0 0 1 
i 11 136.332 2.325902 54 60 0 0.5 0 0 0 1 
i 11 136.3512 0.7168602 73 60 0 0.5 0 0 0 1 
i 13 136.3625 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 136.3625 0.3950519 101 60 0 0.5 0 0 0 1 
i 17 136.3625 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 136.3883 4.739464 51 60 0 0.5 0 0 0 1 
i 15 136.4602 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 136.5064 1.360477 59 60 0 0.5 0 0 0 1 
i 11 136.5064 1.360477 59 60 0 0.5 0 0 0 1 
i 13 136.53 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 136.53 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 136.5492 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 136.6538 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 136.673 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 136.7607 1.360477 34 60 0 0.5 0 0 0 1 
i 13 136.7619 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 136.7742 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 136.7742 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 136.7742 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 136.8282 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 136.8653 1.360477 37 60 0 0.5 0 0 0 1 
i 11 136.871 1.038668 51 60 0 0.5 0 0 0 1 
i 13 136.9172 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 136.9172 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 136.9216 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 137.0061 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 137.0262 1.038668 37 60 0 0.5 0 0 0 1 
i 10 137.0646 4.900368 75 60 0 0.5 0 0 0 1 
i 11 137.0646 1.360477 75 60 0 0.5 0 0 0 1 
i 13 137.1039 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 137.1692 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 137.2434 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 137.2974 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 137.2974 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 137.2974 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 137.3301 2.325902 78 60 0 0.5 0 0 0 1 
i 13 137.348 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 137.3864 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 137.4056 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 137.4056 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 137.4719 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 137.4719 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 137.491 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 137.5608 1.038668 80 60 0 0.5 0 0 0 1 
i 13 137.5608 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 137.5652 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 137.5979 1.360477 58 60 0 0.5 0 0 0 1 
i 13 137.6497 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 137.6497 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 137.7588 1.038668 58 60 0 0.5 0 0 0 1 
i 10 137.7623 1.360477 95 60 0 0.5 0 0 0 1 
i 11 137.7623 1.360477 95 60 0 0.5 0 0 0 1 
i 11 137.8128 1.682285 78 60 0 0.5 0 0 0 1 
i 10 137.8172 1.521381 32 60 0 0.5 0 0 0 1 
i 11 137.8172 1.360477 32 60 0 0.5 0 0 0 1 
i 13 137.8172 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 137.8172 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 137.8364 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 137.9018 4.900368 99 60 0 0.5 0 0 0 1 
i 11 137.9018 1.682285 99 60 0 0.5 0 0 0 1 
i 13 137.9411 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 138.0064 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 138.03 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 138.03 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 138.0614 2.64771 39 60 0 0.5 0 0 0 1 
i 11 138.0614 2.64771 39 60 0 0.5 0 0 0 1 
i 13 138.0614 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 138.0614 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 138.0806 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 138.0841 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 138.1211 1.360477 73 60 0 0.5 0 0 0 1 
i 14 138.1347 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 138.1347 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 138.1582 2.969518 51 60 0 0.5 0 0 0 1 
i 10 138.1673 2.325902 102 60 0 0.5 0 0 0 1 
i 13 138.2044 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 138.2236 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 138.282 1.038668 73 60 0 0.5 0 0 0 1 
i 13 138.3282 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 138.4351 1.360477 82 60 0 0.5 0 0 0 1 
i 13 138.4609 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 138.48 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 138.5498 1.521381 53 60 0 0.5 0 0 0 1 
i 11 138.5498 1.360477 53 60 0 0.5 0 0 0 1 
i 13 138.5498 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 138.5498 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 138.596 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 138.6039 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 138.6501 1.682285 102 60 0 0.5 0 0 0 1 
i 10 138.6544 1.521381 56 60 0 0.5 0 0 0 1 
i 11 138.6544 0.7168602 56 60 0 0.5 0 0 0 1 
i 11 138.6736 3.291327 75 60 0 0.5 0 0 0 1 
i 13 138.6736 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 138.705 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 138.7277 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 138.7277 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 138.7277 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 138.7591 6.831218 59 60 0 0.5 0 0 0 1 
i 11 138.7591 1.682285 59 60 0 0.5 0 0 0 1 
i 13 138.7591 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 138.7591 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 138.7783 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 138.8537 1.360477 94 60 0 0.5 0 0 0 1 
i 13 138.8672 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 138.8672 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 138.9178 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 138.9583 1.360477 97 60 0 0.5 0 0 0 1 
i 15 138.9719 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 139.0146 1.038668 94 60 0 0.5 0 0 0 1 
i 10 139.0347 1.360477 30 60 0 0.5 0 0 0 1 
i 11 139.0347 0.7168602 30 60 0 0.5 0 0 0 1 
i 13 139.0347 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 139.0347 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 139.1193 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 139.1236 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 139.1742 1.360477 34 60 0 0.5 0 0 0 1 
i 11 139.1742 1.360477 34 60 0 0.5 0 0 0 1 
i 13 139.1742 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 139.1742 0.3950519 34 60 0 0.5 0 0 0 1 
i 16 139.1742 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 139.1934 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 139.2396 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 139.2981 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 139.3172 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 139.3172 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 139.3364 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 139.3487 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 139.3487 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 139.3487 0.3950519 39 60 0 0.5 0 0 0 1 
i 16 139.3487 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 139.387 1.521381 77 60 0 0.5 0 0 0 1 
i 14 139.387 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 139.4027 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 139.4411 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 139.4917 1.521381 80 60 0 0.5 0 0 0 1 
i 11 139.4917 1.360477 80 60 0 0.5 0 0 0 1 
i 13 139.4917 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 139.4917 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 139.5108 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 139.6155 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 139.6199 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 139.6783 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 139.7088 1.038668 77 60 0 0.5 0 0 0 1 
i 11 139.7629 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 139.7673 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 139.7673 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 139.8179 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 139.8326 2.969518 99 60 0 0.5 0 0 0 1 
i 10 139.8719 1.360477 54 60 0 0.5 0 0 0 1 
i 11 139.8719 0.7168602 54 60 0 0.5 0 0 0 1 
i 13 139.8719 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 139.8719 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 139.8719 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 139.9609 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 139.9923 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 140.0001 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 140.0114 1.360477 58 60 0 0.5 0 0 0 1 
i 11 140.0114 1.360477 58 60 0 0.5 0 0 0 1 
i 13 140.0114 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 140.0114 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 140.0114 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 140.0149 1.682285 95 60 0 0.5 0 0 0 1 
i 11 140.0149 1.682285 95 60 0 0.5 0 0 0 1 
i 13 140.0149 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 140.0149 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 140.0306 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 140.0463 0.3950519 59 60 0 0.5 0 0 0 1 
i 16 140.0463 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 140.1261 1.360477 29 60 0 0.5 0 0 0 1 
i 13 140.1353 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 140.1544 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 140.2242 1.521381 101 60 0 0.5 0 0 0 1 
i 11 140.2242 1.360477 101 60 0 0.5 0 0 0 1 
i 13 140.2242 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 140.2242 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 140.2308 1.360477 32 60 0 0.5 0 0 0 1 
i 11 140.2871 1.038668 29 60 0 0.5 0 0 0 1 
i 14 140.2871 0.3950519 29 60 0 0.5 0 0 0 1 
i 11 140.3917 1.038668 32 60 0 0.5 0 0 0 1 
i 13 140.3917 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 140.3917 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 140.4052 1.360477 37 60 0 0.5 0 0 0 1 
i 13 140.4109 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 140.5077 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 140.5155 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 140.5448 1.360477 41 60 0 0.5 0 0 0 1 
i 11 140.5661 1.038668 37 60 0 0.5 0 0 0 1 
i 13 140.5661 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 140.5661 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 140.6045 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 140.6045 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 140.6045 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 140.6551 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 140.6573 4.095847 35 60 0 0.5 0 0 0 1 
i 13 140.6585 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 140.6686 0.7168602 63 60 0 0.5 0 0 0 1 
i 11 140.6899 1.360477 59 60 0 0.5 0 0 0 1 
i 13 140.6899 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 140.7057 1.038668 41 60 0 0.5 0 0 0 1 
i 14 140.7057 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 140.7091 1.360477 78 60 0 0.5 0 0 0 1 
i 11 140.7091 0.7168602 78 60 0 0.5 0 0 0 1 
i 13 140.7091 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 140.7091 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 140.7091 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 140.7981 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 140.8182 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 140.8373 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 140.8487 1.360477 82 60 0 0.5 0 0 0 1 
i 11 140.8487 1.360477 82 60 0 0.5 0 0 0 1 
i 13 140.8487 0.3950519 82 60 0 0.5 0 0 0 1 
i 16 140.8487 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 140.8678 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 140.9307 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 140.9634 1.360477 53 60 0 0.5 0 0 0 1 
i 13 141.0353 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 141.068 1.360477 56 60 0 0.5 0 0 0 1 
i 11 141.1243 1.038668 53 60 0 0.5 0 0 0 1 
i 13 141.1243 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 141.1243 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 141.14 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 141.1513 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 141.2097 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 141.2289 1.038668 56 60 0 0.5 0 0 0 1 
i 13 141.2289 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 141.2289 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 141.2424 1.360477 61 60 0 0.5 0 0 0 1 
i 13 141.2481 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 141.2673 1.360477 94 60 0 0.5 0 0 0 1 
i 11 141.2673 0.7168602 94 60 0 0.5 0 0 0 1 
i 13 141.2673 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 141.2673 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 141.2874 2.64771 30 60 0 0.5 0 0 0 1 
i 11 141.2874 2.64771 30 60 0 0.5 0 0 0 1 
i 13 141.3021 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 141.3021 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 141.3336 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 141.3493 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 141.3527 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 141.4033 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 141.4269 2.64771 34 60 0 0.5 0 0 0 1 
i 11 141.4269 2.64771 34 60 0 0.5 0 0 0 1 
i 13 141.4417 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 141.4417 0.3950519 99 60 0 0.5 0 0 0 1 
i 16 141.4417 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 141.4618 3.291327 35 60 0 0.5 0 0 0 1 
i 13 141.4923 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 141.5463 1.360477 102 60 0 0.5 0 0 0 1 
i 11 141.5463 0.7168602 102 60 0 0.5 0 0 0 1 
i 13 141.5463 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 141.5463 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 141.6013 2.64771 39 60 0 0.5 0 0 0 1 
i 11 141.6013 2.64771 39 60 0 0.5 0 0 0 1 
i 13 141.6092 0.3950519 30 60 0 0.5 0 0 0 1 
i 15 141.6092 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 141.661 1.360477 73 60 0 0.5 0 0 0 1 
i 11 141.6745 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 141.7251 0.7168602 61 60 0 0.5 0 0 0 1 
i 13 141.7487 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 141.7487 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 141.7487 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 141.7679 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 141.7836 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 141.8006 1.360477 77 60 0 0.5 0 0 0 1 
i 11 141.8219 1.038668 73 60 0 0.5 0 0 0 1 
i 13 141.8219 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 141.8219 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 141.8725 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 141.9052 1.360477 80 60 0 0.5 0 0 0 1 
i 13 141.9109 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 141.9231 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 141.9231 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 141.9231 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 141.9615 1.038668 77 60 0 0.5 0 0 0 1 
i 13 141.9615 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 141.9615 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 141.9772 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 142.0199 2.64771 51 60 0 0.5 0 0 0 1 
i 11 142.0199 2.64771 51 60 0 0.5 0 0 0 1 
i 13 142.0469 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 142.0661 1.038668 80 60 0 0.5 0 0 0 1 
i 13 142.0661 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 142.0661 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 142.0853 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 142.1246 2.64771 54 60 0 0.5 0 0 0 1 
i 11 142.1246 2.64771 54 60 0 0.5 0 0 0 1 
i 13 142.1899 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 142.2327 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 142.2528 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 142.2641 2.64771 58 60 0 0.5 0 0 0 1 
i 11 142.2641 2.64771 58 60 0 0.5 0 0 0 1 
i 11 142.299 2.325902 59 60 0 0.5 0 0 0 1 
i 10 142.3238 1.360477 92 60 0 0.5 0 0 0 1 
i 13 142.3417 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 142.3417 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 142.3417 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 142.3923 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 142.4272 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 142.4285 1.360477 95 60 0 0.5 0 0 0 1 
i 10 142.4385 2.64771 63 60 0 0.5 0 0 0 1 
i 11 142.4385 1.038668 63 60 0 0.5 0 0 0 1 
i 13 142.4464 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 142.4464 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 142.4656 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 142.4847 1.038668 92 60 0 0.5 0 0 0 1 
i 14 142.4847 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 142.4982 1.360477 97 60 0 0.5 0 0 0 1 
i 11 142.5118 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 142.5667 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 142.5859 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 142.5859 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 142.5859 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 142.5894 1.038668 95 60 0 0.5 0 0 0 1 
i 14 142.5894 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 142.6051 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 142.6208 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 142.6208 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 142.6378 1.360477 101 60 0 0.5 0 0 0 1 
i 11 142.6591 1.038668 97 60 0 0.5 0 0 0 1 
i 13 142.6591 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 142.6591 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 142.7097 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 142.7603 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 142.7987 1.038668 101 60 0 0.5 0 0 0 1 
i 13 142.7987 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 142.7987 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 142.8571 2.64771 75 60 0 0.5 0 0 0 1 
i 11 142.8571 2.64771 75 60 0 0.5 0 0 0 1 
i 13 142.8964 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 142.8964 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 142.9618 2.64771 78 60 0 0.5 0 0 0 1 
i 11 142.9618 2.64771 78 60 0 0.5 0 0 0 1 
i 13 142.9853 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 143.0359 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 143.0359 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 143.0708 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 143.0708 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 143.09 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 143.1013 2.64771 82 60 0 0.5 0 0 0 1 
i 11 143.1013 2.64771 82 60 0 0.5 0 0 0 1 
i 13 143.1283 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 143.1789 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 143.1789 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 143.1789 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 143.2104 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 143.2104 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 143.2295 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 143.233 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 143.2644 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 143.2836 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 143.2836 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 143.3028 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 143.4039 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 143.4231 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 143.4231 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 143.4231 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 143.4423 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 143.5199 2.64771 94 60 0 0.5 0 0 0 1 
i 11 143.5199 2.64771 94 60 0 0.5 0 0 0 1 
i 13 143.54 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 143.629 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 143.629 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 143.666 1.360477 29 60 0 0.5 0 0 0 1 
i 13 143.6796 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 143.6943 2.64771 99 60 0 0.5 0 0 0 1 
i 11 143.6943 2.64771 99 60 0 0.5 0 0 0 1 
i 13 143.7144 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 143.7258 1.360477 63 60 0 0.5 0 0 0 1 
i 13 143.7336 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 143.7336 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 143.7707 0.8777643 32 60 0 0.5 0 0 0 1 
i 10 143.799 2.64771 102 60 0 0.5 0 0 0 1 
i 11 143.799 2.64771 102 60 0 0.5 0 0 0 1 
i 13 143.8226 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 143.8269 1.038668 29 60 0 0.5 0 0 0 1 
i 13 143.8417 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 143.8417 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 143.854 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 143.8731 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 143.8731 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 143.908 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 143.9272 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 143.9316 0.7168602 32 60 0 0.5 0 0 0 1 
i 10 143.9451 0.8777643 37 60 0 0.5 0 0 0 1 
i 13 144.0161 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 144.0161 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 144.0161 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 144.0476 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 144.0667 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 144.0846 1.360477 41 60 0 0.5 0 0 0 1 
i 11 144.106 0.7168602 37 60 0 0.5 0 0 0 1 
i 13 144.1208 0.3950519 102 60 0 0.5 0 0 0 1 
i 15 144.1208 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 144.1488 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 144.1488 0.3950519 29 60 0 0.5 0 0 0 1 
i 18 144.1488 0.3950519 29 60 0 0.5 0 0 0 1 
i 11 144.2455 1.038668 41 60 0 0.5 0 0 0 1 
i 13 144.2534 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 144.2534 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 144.2534 0.3950519 32 60 0 0.5 0 0 0 1 
i 16 144.2534 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 144.2726 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 144.3581 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 144.3581 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 144.3637 1.360477 49 60 0 0.5 0 0 0 1 
i 13 144.3772 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 144.4278 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 144.4278 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 144.4278 0.3950519 37 60 0 0.5 0 0 0 1 
i 16 144.4278 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 144.4662 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 144.4662 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 144.4853 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 144.5032 0.8777643 53 60 0 0.5 0 0 0 1 
i 13 144.5168 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 144.5202 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 144.5246 1.038668 49 60 0 0.5 0 0 0 1 
i 13 144.5516 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 144.5674 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 144.5674 0.3950519 41 60 0 0.5 0 0 0 1 
i 18 144.5674 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 144.5708 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 144.5708 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 144.6079 0.8777643 56 60 0 0.5 0 0 0 1 
i 13 144.6598 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 144.6642 0.7168602 53 60 0 0.5 0 0 0 1 
i 10 144.6811 2.164998 95 60 0 0.5 0 0 0 1 
i 13 144.6912 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 144.7104 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 144.7104 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 144.7644 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 144.7688 0.7168602 56 60 0 0.5 0 0 0 1 
i 10 144.7823 1.360477 61 60 0 0.5 0 0 0 1 
i 10 144.8273 1.521381 30 60 0 0.5 0 0 0 1 
i 11 144.8273 1.360477 30 60 0 0.5 0 0 0 1 
i 13 144.8273 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 144.842 2.004093 95 60 0 0.5 0 0 0 1 
i 11 144.8735 0.7168602 59 60 0 0.5 0 0 0 1 
i 11 144.9432 1.038668 61 60 0 0.5 0 0 0 1 
i 13 144.986 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 144.986 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 144.986 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 144.986 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 145.0906 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 145.0906 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 145.0906 0.3950519 56 60 0 0.5 0 0 0 1 
i 17 145.0906 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 145.1098 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 145.129 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 145.129 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 145.1312 2.64771 71 60 0 0.5 0 0 0 1 
i 10 145.1412 1.521381 39 60 0 0.5 0 0 0 1 
i 11 145.1412 1.360477 39 60 0 0.5 0 0 0 1 
i 13 145.1412 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 145.1638 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 145.1953 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 145.1953 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 145.1953 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 145.2009 0.8777643 73 60 0 0.5 0 0 0 1 
i 13 145.2144 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 145.265 0.3950519 61 60 0 0.5 0 0 0 1 
i 18 145.265 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 145.2921 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 145.3034 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 145.3034 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 145.3405 0.8777643 77 60 0 0.5 0 0 0 1 
i 13 145.354 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 145.3618 0.7168602 73 60 0 0.5 0 0 0 1 
i 13 145.408 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 145.408 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 145.4451 0.8777643 80 60 0 0.5 0 0 0 1 
i 13 145.4709 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 145.4709 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 145.5014 0.7168602 77 60 0 0.5 0 0 0 1 
i 10 145.5498 2.64771 83 60 0 0.5 0 0 0 1 
i 10 145.5598 1.521381 51 60 0 0.5 0 0 0 1 
i 13 145.5598 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 145.606 0.7168602 80 60 0 0.5 0 0 0 1 
i 18 145.6139 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 145.6836 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 145.6836 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 145.6836 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 145.7107 1.038668 83 60 0 0.5 0 0 0 1 
i 13 145.7726 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 145.7848 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 145.7848 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 145.8075 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 145.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 145.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 145.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 17 145.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 145.8637 6.187601 92 60 0 0.5 0 0 0 1 
i 11 145.8816 1.038668 51 60 0 0.5 0 0 0 1 
i 13 145.9278 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 145.9278 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 145.9278 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 145.9278 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 145.9357 1.682285 71 60 0 0.5 0 0 0 1 
i 13 145.947 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 145.9784 1.521381 63 60 0 0.5 0 0 0 1 
i 11 145.9784 1.360477 63 60 0 0.5 0 0 0 1 
i 13 145.9784 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 146.0246 5.865793 92 60 0 0.5 0 0 0 1 
i 10 146.0381 0.8777643 97 60 0 0.5 0 0 0 1 
i 13 146.0516 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 146.0796 3.774039 29 60 0 0.5 0 0 0 1 
i 11 146.0796 3.613135 29 60 0 0.5 0 0 0 1 
i 13 146.0796 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 146.1777 0.8777643 101 60 0 0.5 0 0 0 1 
i 11 146.199 0.7168602 97 60 0 0.5 0 0 0 1 
i 14 146.2034 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 146.2575 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 146.2823 1.360477 104 60 0 0.5 0 0 0 1 
i 11 146.3386 0.7168602 101 60 0 0.5 0 0 0 1 
i 13 146.3464 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 146.3464 0.3950519 92 60 0 0.5 0 0 0 1 
i 18 146.3464 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 146.4432 1.038668 104 60 0 0.5 0 0 0 1 
i 13 146.4511 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 146.4511 0.3950519 95 60 0 0.5 0 0 0 1 
i 16 146.4511 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 146.4982 3.774039 41 60 0 0.5 0 0 0 1 
i 11 146.4982 3.613135 41 60 0 0.5 0 0 0 1 
i 13 146.4982 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 146.5208 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 146.5208 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 146.5208 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 146.5579 1.360477 75 60 0 0.5 0 0 0 1 
i 13 146.622 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 146.622 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 146.6604 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 146.6604 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 146.6604 0.3950519 101 60 0 0.5 0 0 0 1 
i 16 146.6604 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 146.6761 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 146.7188 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 146.7232 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 146.7232 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 146.7232 0.3950519 29 60 0 0.5 0 0 0 1 
i 18 146.765 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 146.7773 3.774039 49 60 0 0.5 0 0 0 1 
i 11 146.7773 3.613135 49 60 0 0.5 0 0 0 1 
i 13 146.7773 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 146.9011 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 146.9168 3.774039 53 60 0 0.5 0 0 0 1 
i 11 146.9168 0.7168602 53 60 0 0.5 0 0 0 1 
i 13 146.99 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 146.9979 1.038668 83 60 0 0.5 0 0 0 1 
i 14 147.0406 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 147.1418 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 147.1418 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 147.1418 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 147.1959 3.774039 61 60 0 0.5 0 0 0 1 
i 11 147.1959 3.613135 61 60 0 0.5 0 0 0 1 
i 13 147.1959 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 147.2151 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 147.3197 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 147.3389 1.521381 102 60 0 0.5 0 0 0 1 
i 11 147.3389 1.360477 102 60 0 0.5 0 0 0 1 
i 13 147.3389 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 147.3624 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 147.3668 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 147.4209 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 147.4209 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 147.5098 3.774039 70 60 0 0.5 0 0 0 1 
i 13 147.5098 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 147.5369 7.474835 80 60 0 0.5 0 0 0 1 
i 11 147.5369 1.038668 80 60 0 0.5 0 0 0 1 
i 13 147.5604 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 147.5604 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 147.6145 3.774039 73 60 0 0.5 0 0 0 1 
i 11 147.6145 1.360477 73 60 0 0.5 0 0 0 1 
i 13 147.6145 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 147.6337 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 147.6337 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 147.7854 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 147.8316 3.291327 70 60 0 0.5 0 0 0 1 
i 13 147.8395 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 147.8395 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 147.8395 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 147.8822 2.64771 53 60 0 0.5 0 0 0 1 
i 10 147.9284 3.774039 82 60 0 0.5 0 0 0 1 
i 11 147.9284 3.613135 82 60 0 0.5 0 0 0 1 
i 13 147.9284 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 147.9825 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 147.9825 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 148.0105 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 148.0105 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 148.0645 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 148.1535 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 148.1535 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 148.204 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 148.2581 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 148.2773 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 148.4291 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 148.4291 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 148.4831 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 148.5023 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 148.5023 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 148.5721 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 148.5721 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 148.5912 3.774039 101 60 0 0.5 0 0 0 1 
i 13 148.5912 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 148.6541 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 148.6959 7.153026 104 60 0 0.5 0 0 0 1 
i 11 148.6959 1.360477 104 60 0 0.5 0 0 0 1 
i 13 148.6959 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 148.7081 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 148.7081 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 148.7971 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 148.8241 6.187601 80 60 0 0.5 0 0 0 1 
i 13 148.8477 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 148.8477 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 148.9017 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 148.913 3.291327 101 60 0 0.5 0 0 0 1 
i 13 148.9209 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 148.9209 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 148.9209 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 149.0727 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 149.1267 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 149.1267 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 149.1459 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 149.2157 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 149.2235 2.004093 73 60 0 0.5 0 0 0 1 
i 15 149.2348 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 149.2414 0.7168602 32 60 0 0.5 0 0 0 1 
i 13 149.2977 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 149.2977 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 149.2977 0.3950519 29 60 0 0.5 0 0 0 1 
i 16 149.2977 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 149.3395 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 149.3395 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 149.3517 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 149.4158 0.7168602 37 60 0 0.5 0 0 0 1 
i 13 149.4407 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 149.4407 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 149.4913 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 149.5453 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 149.5497 1.360477 27 60 0 0.5 0 0 0 1 
i 11 149.5497 1.360477 27 60 0 0.5 0 0 0 1 
i 13 149.5645 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 149.6544 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 149.7163 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 149.7163 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 149.7163 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 149.7163 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 149.7703 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 149.7895 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 149.7895 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 149.8153 1.199573 30 60 0 0.5 0 0 0 1 
i 13 149.8593 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 149.8593 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 149.8715 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 149.8785 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 149.9683 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 149.9762 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 149.9831 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 149.9954 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 149.9954 0.3950519 49 60 0 0.5 0 0 0 1 
i 16 149.9954 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 150.073 1.360477 42 60 0 0.5 0 0 0 1 
i 11 150.073 1.360477 42 60 0 0.5 0 0 0 1 
i 13 150.0843 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 150.1292 1.199573 39 60 0 0.5 0 0 0 1 
i 13 150.1349 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 150.1349 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 150.1349 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 150.189 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 150.2081 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 150.2081 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 150.2901 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 150.298 0.7168602 30 60 0 0.5 0 0 0 1 
i 11 150.3049 5.543985 104 60 0 0.5 0 0 0 1 
i 16 150.3093 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 150.3869 1.360477 51 60 0 0.5 0 0 0 1 
i 11 150.3869 1.360477 51 60 0 0.5 0 0 0 1 
i 13 150.3948 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 150.414 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 150.414 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 150.414 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 150.4331 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 150.4702 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 150.5029 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 150.5152 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 150.5152 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 150.5221 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 150.5221 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 150.6119 0.7168602 39 60 0 0.5 0 0 0 1 
i 14 150.6198 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 150.6267 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 150.666 1.360477 59 60 0 0.5 0 0 0 1 
i 13 150.7087 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 150.7279 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 150.7279 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 150.7279 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 150.7458 1.360477 29 60 0 0.5 0 0 0 1 
i 11 150.8055 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 150.8326 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 150.8326 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 150.8505 1.360477 32 60 0 0.5 0 0 0 1 
i 13 150.8517 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 150.9067 1.038668 29 60 0 0.5 0 0 0 1 
i 14 150.9338 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 150.9664 1.199573 63 60 0 0.5 0 0 0 1 
i 11 150.9878 1.038668 59 60 0 0.5 0 0 0 1 
i 13 150.9878 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 151.0114 1.038668 32 60 0 0.5 0 0 0 1 
i 10 151.0249 1.360477 37 60 0 0.5 0 0 0 1 
i 13 151.0384 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 151.0384 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 151.0768 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 151.0768 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 151.0768 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 151.0846 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 151.1273 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 151.1465 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 151.1465 0.3950519 82 60 0 0.5 0 0 0 1 
i 16 151.1465 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 151.1644 1.360477 41 60 0 0.5 0 0 0 1 
i 13 151.1657 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 151.1858 1.038668 37 60 0 0.5 0 0 0 1 
i 10 151.2241 1.360477 75 60 0 0.5 0 0 0 1 
i 11 151.2241 1.360477 75 60 0 0.5 0 0 0 1 
i 13 151.2285 0.3950519 29 60 0 0.5 0 0 0 1 
i 11 151.2433 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 151.2455 1.199573 71 60 0 0.5 0 0 0 1 
i 13 151.2703 0.3950519 104 60 0 0.5 0 0 0 1 
i 11 151.3253 1.038668 41 60 0 0.5 0 0 0 1 
i 13 151.3332 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 151.3524 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 151.3524 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 151.4042 0.7168602 94 60 0 0.5 0 0 0 1 
i 13 151.4064 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 151.4435 1.360477 49 60 0 0.5 0 0 0 1 
i 11 151.4492 0.7168602 63 60 0 0.5 0 0 0 1 
i 13 151.4954 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 151.4954 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 151.4954 0.3950519 92 60 0 0.5 0 0 0 1 
i 16 151.4954 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 151.5032 1.360477 83 60 0 0.5 0 0 0 1 
i 11 151.5032 1.360477 83 60 0 0.5 0 0 0 1 
i 13 151.5076 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 151.546 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 151.583 1.360477 53 60 0 0.5 0 0 0 1 
i 11 151.6044 1.038668 49 60 0 0.5 0 0 0 1 
i 13 151.6314 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 151.6471 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 151.7204 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 151.7282 0.7168602 71 60 0 0.5 0 0 0 1 
i 11 151.7439 1.038668 53 60 0 0.5 0 0 0 1 
i 10 151.7474 1.360477 90 60 0 0.5 0 0 0 1 
i 11 151.7474 1.360477 90 60 0 0.5 0 0 0 1 
i 10 151.7574 1.360477 58 60 0 0.5 0 0 0 1 
i 14 151.771 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 151.8024 1.360477 27 60 0 0.5 0 0 0 1 
i 11 151.8024 1.360477 27 60 0 0.5 0 0 0 1 
i 13 151.8024 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 151.8024 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 151.8024 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 151.8093 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 151.8093 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 151.825 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 151.8621 1.360477 61 60 0 0.5 0 0 0 1 
i 10 151.907 2.969518 30 60 0 0.5 0 0 0 1 
i 11 151.907 2.969518 30 60 0 0.5 0 0 0 1 
i 13 151.907 0.3950519 30 60 0 0.5 0 0 0 1 
i 15 151.907 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 151.914 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 151.914 0.3950519 104 60 0 0.5 0 0 0 1 
i 16 151.914 0.3950519 104 60 0 0.5 0 0 0 1 
i 11 151.9184 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 151.9218 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 151.9262 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 152.023 1.038668 61 60 0 0.5 0 0 0 1 
i 14 152.05 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 152.0657 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 152.0692 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 152.0827 1.199573 95 60 0 0.5 0 0 0 1 
i 13 152.139 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 152.1625 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 152.166 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 152.1761 1.360477 70 60 0 0.5 0 0 0 1 
i 13 152.1896 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 152.1896 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 152.221 1.360477 39 60 0 0.5 0 0 0 1 
i 11 152.221 1.360477 39 60 0 0.5 0 0 0 1 
i 13 152.221 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 152.221 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 152.2402 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 152.2436 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 152.2807 1.360477 73 60 0 0.5 0 0 0 1 
i 10 152.2999 3.130422 92 60 0 0.5 0 0 0 1 
i 10 152.3234 1.038668 65 60 0 0.5 0 0 0 1 
i 10 152.3256 3.774039 42 60 0 0.5 0 0 0 1 
i 11 152.3256 3.291327 42 60 0 0.5 0 0 0 1 
i 13 152.3256 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 152.3256 0.3950519 42 60 0 0.5 0 0 0 1 
i 15 152.3256 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 152.3269 1.199573 102 60 0 0.5 0 0 0 1 
i 11 152.337 1.038668 70 60 0 0.5 0 0 0 1 
i 13 152.3448 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 152.364 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 152.364 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 152.4416 1.038668 73 60 0 0.5 0 0 0 1 
i 13 152.446 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 152.4686 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 152.4686 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 152.4878 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 152.5507 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 152.5576 0.3950519 104 60 0 0.5 0 0 0 1 
i 11 152.562 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 152.5654 0.7168602 95 60 0 0.5 0 0 0 1 
i 10 152.5947 1.360477 82 60 0 0.5 0 0 0 1 
i 10 152.6396 1.360477 51 60 0 0.5 0 0 0 1 
i 11 152.6396 1.360477 51 60 0 0.5 0 0 0 1 
i 13 152.6396 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 152.6396 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 152.6396 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 152.6588 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 152.7128 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 152.7128 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 152.7499 1.843189 68 60 0 0.5 0 0 0 1 
i 11 152.7556 1.038668 82 60 0 0.5 0 0 0 1 
i 13 152.7634 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 152.7826 2.64771 92 60 0 0.5 0 0 0 1 
i 14 152.7826 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 152.8062 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 152.8096 0.7168602 102 60 0 0.5 0 0 0 1 
i 13 152.8646 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 152.8872 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 152.9108 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 152.9187 1.360477 59 60 0 0.5 0 0 0 1 
i 11 152.9187 1.360477 59 60 0 0.5 0 0 0 1 
i 14 152.9187 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 152.9187 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 152.9693 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 152.9985 2.64771 29 60 0 0.5 0 0 0 1 
i 13 153.0076 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 153.0133 1.360477 94 60 0 0.5 0 0 0 1 
i 10 153.0211 1.038668 85 60 0 0.5 0 0 0 1 
i 10 153.0582 1.360477 63 60 0 0.5 0 0 0 1 
i 11 153.0582 1.360477 63 60 0 0.5 0 0 0 1 
i 13 153.0582 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 153.0582 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 153.0774 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 153.1314 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 153.1594 2.004093 29 60 0 0.5 0 0 0 1 
i 13 153.1594 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 153.1594 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 153.1729 2.64771 34 60 0 0.5 0 0 0 1 
i 11 153.1742 1.038668 94 60 0 0.5 0 0 0 1 
i 13 153.182 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 153.1943 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 153.1943 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 153.2012 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 153.2012 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 153.2326 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 153.2574 1.360477 101 60 0 0.5 0 0 0 1 
i 10 153.2775 2.64771 37 60 0 0.5 0 0 0 1 
i 13 153.2832 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 153.3373 1.360477 71 60 0 0.5 0 0 0 1 
i 11 153.3373 1.360477 71 60 0 0.5 0 0 0 1 
i 13 153.3373 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 153.3373 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 153.4171 1.843189 41 60 0 0.5 0 0 0 1 
i 11 153.4184 1.038668 101 60 0 0.5 0 0 0 1 
i 13 153.4262 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 153.4385 2.325902 37 60 0 0.5 0 0 0 1 
i 13 153.4385 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 153.4385 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 153.4768 1.360477 75 60 0 0.5 0 0 0 1 
i 11 153.4768 1.360477 75 60 0 0.5 0 0 0 1 
i 13 153.4768 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 153.4768 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 153.4768 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 153.4825 0.7168602 89 60 0 0.5 0 0 0 1 
i 13 153.496 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 153.5038 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 153.5544 1.038668 68 60 0 0.5 0 0 0 1 
i 13 153.5623 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 153.578 1.682285 41 60 0 0.5 0 0 0 1 
i 13 153.578 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 153.578 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 153.6129 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 153.6129 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 153.6512 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 153.6512 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 153.6512 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 153.6556 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 153.6962 2.64771 49 60 0 0.5 0 0 0 1 
i 13 153.7018 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 153.7402 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 153.7559 1.360477 83 60 0 0.5 0 0 0 1 
i 11 153.7559 1.360477 83 60 0 0.5 0 0 0 1 
i 13 153.7559 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 153.7559 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 153.7559 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 153.803 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 153.8357 5.061272 53 60 0 0.5 0 0 0 1 
i 13 153.8379 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 153.8448 0.3950519 104 60 0 0.5 0 0 0 1 
i 11 153.8571 2.325902 49 60 0 0.5 0 0 0 1 
i 13 153.8571 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 153.8571 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 153.8762 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 153.8954 1.360477 87 60 0 0.5 0 0 0 1 
i 11 153.8954 0.7168602 87 60 0 0.5 0 0 0 1 
i 13 153.9774 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 153.9809 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 153.9966 4.900368 53 60 0 0.5 0 0 0 1 
i 13 153.9966 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 153.9966 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 154.0001 3.774039 90 60 0 0.5 0 0 0 1 
i 11 154.0001 3.291327 90 60 0 0.5 0 0 0 1 
i 13 154.0001 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 154.0001 0.3950519 90 60 0 0.5 0 0 0 1 
i 15 154.0001 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 154.0101 2.64771 58 60 0 0.5 0 0 0 1 
i 13 154.0698 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 154.0698 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 154.0821 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 154.1148 1.843189 61 60 0 0.5 0 0 0 1 
i 13 154.1204 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 154.171 2.004093 58 60 0 0.5 0 0 0 1 
i 13 154.171 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 154.171 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 154.1745 1.360477 95 60 0 0.5 0 0 0 1 
i 11 154.1745 1.360477 95 60 0 0.5 0 0 0 1 
i 13 154.1745 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 154.1745 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 154.2216 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 154.2543 2.64771 65 60 0 0.5 0 0 0 1 
i 13 154.2565 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 154.2757 1.682285 61 60 0 0.5 0 0 0 1 
i 13 154.2757 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 154.2757 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 154.2948 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 154.2992 1.360477 34 60 0 0.5 0 0 0 1 
i 13 154.3995 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 154.4152 0.7168602 65 60 0 0.5 0 0 0 1 
i 13 154.4152 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 154.4187 2.969518 102 60 0 0.5 0 0 0 1 
i 11 154.4187 2.969518 102 60 0 0.5 0 0 0 1 
i 13 154.4187 0.3950519 102 60 0 0.5 0 0 0 1 
i 15 154.4187 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 154.4287 2.64771 70 60 0 0.5 0 0 0 1 
i 13 154.4466 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 154.4466 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 154.4466 0.3950519 29 60 0 0.5 0 0 0 1 
i 16 154.4466 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 154.4815 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 154.4815 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 154.4884 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 154.4884 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 154.4884 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 154.5007 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 154.5334 2.64771 73 60 0 0.5 0 0 0 1 
i 13 154.539 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 154.5896 2.325902 70 60 0 0.5 0 0 0 1 
i 13 154.5896 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 154.5896 0.3950519 70 60 0 0.5 0 0 0 1 
i 17 154.621 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 154.6402 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 154.6437 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 154.6943 2.004093 73 60 0 0.5 0 0 0 1 
i 13 154.6943 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 154.6943 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 154.7134 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 154.7257 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 154.7257 0.3950519 37 60 0 0.5 0 0 0 1 
i 17 154.7257 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 154.8146 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 154.8181 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 154.8473 1.843189 82 60 0 0.5 0 0 0 1 
i 11 154.8608 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 154.8652 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 154.8652 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 154.8652 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 154.8652 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 154.9001 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 154.9001 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 154.9193 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 154.9507 0.3950519 25 60 0 0.5 0 0 0 1 
i 10 154.952 2.64771 85 60 0 0.5 0 0 0 1 
i 11 155.0082 1.682285 82 60 0 0.5 0 0 0 1 
i 13 155.0082 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 155.0082 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 155.0588 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 155.0623 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 155.0902 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 155.1116 0.3950519 25 60 0 0.5 0 0 0 1 
i 11 155.1129 2.325902 85 60 0 0.5 0 0 0 1 
i 14 155.1129 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 155.132 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 155.1443 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 155.1443 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 155.1443 0.3950519 49 60 0 0.5 0 0 0 1 
i 17 155.1443 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 155.1905 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 155.2332 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 155.2647 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 155.2659 2.64771 94 60 0 0.5 0 0 0 1 
i 13 155.2838 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 155.2838 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 155.2838 0.3950519 53 60 0 0.5 0 0 0 1 
i 17 155.2838 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 155.2873 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 155.2873 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 155.3379 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 155.3423 4.900368 27 60 0 0.5 0 0 0 1 
i 11 155.3423 4.900368 27 60 0 0.5 0 0 0 1 
i 10 155.3514 2.004093 78 60 0 0.5 0 0 0 1 
i 13 155.3693 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 155.3806 1.360477 65 60 0 0.5 0 0 0 1 
i 11 155.4268 2.325902 94 60 0 0.5 0 0 0 1 
i 13 155.4268 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 155.4268 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 155.4582 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 155.4582 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 155.4582 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 155.5101 2.64771 101 60 0 0.5 0 0 0 1 
i 10 155.5167 2.64771 32 60 0 0.5 0 0 0 1 
i 11 155.5167 2.64771 32 60 0 0.5 0 0 0 1 
i 13 155.5437 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 155.5629 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 155.5629 0.3950519 61 60 0 0.5 0 0 0 1 
i 16 155.5629 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 155.6518 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 155.6641 0.3950519 27 60 0 0.5 0 0 0 1 
i 11 155.671 2.325902 101 60 0 0.5 0 0 0 1 
i 13 155.671 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 155.671 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 155.6833 0.3950519 46 60 0 0.5 0 0 0 1 
i 10 155.6845 2.64771 106 60 0 0.5 0 0 0 1 
i 14 155.7024 0.3950519 65 60 0 0.5 0 0 0 1 
i 17 155.7024 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 155.7059 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 155.7059 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 155.7565 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 155.7609 2.64771 39 60 0 0.5 0 0 0 1 
i 11 155.7609 2.64771 39 60 0 0.5 0 0 0 1 
i 10 155.8306 2.64771 41 60 0 0.5 0 0 0 1 
i 11 155.8306 2.64771 41 60 0 0.5 0 0 0 1 
i 11 155.8341 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 155.8385 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 155.8385 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 155.8454 2.004093 106 60 0 0.5 0 0 0 1 
i 13 155.8454 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 155.8454 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 155.8768 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 155.8768 0.3950519 70 60 0 0.5 0 0 0 1 
i 16 155.8768 0.3950519 70 60 0 0.5 0 0 0 1 
i 17 155.8768 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 155.9274 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 155.9309 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 155.9353 2.64771 44 60 0 0.5 0 0 0 1 
i 13 155.9815 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 155.9815 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 155.9815 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 156.0399 2.64771 47 60 0 0.5 0 0 0 1 
i 11 156.0399 1.038668 47 60 0 0.5 0 0 0 1 
i 13 156.0704 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 156.0827 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 156.0827 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 156.1019 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 156.1525 0.3950519 41 60 0 0.5 0 0 0 1 
i 17 156.1559 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 156.1795 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 156.2571 2.325902 44 60 0 0.5 0 0 0 1 
i 14 156.2571 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 156.2955 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 156.2955 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 156.2955 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 156.3077 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 156.3146 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 156.3404 4.739464 51 60 0 0.5 0 0 0 1 
i 13 156.346 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 156.3495 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 156.4001 0.3950519 85 60 0 0.5 0 0 0 1 
i 17 156.4001 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 156.4586 2.64771 59 60 0 0.5 0 0 0 1 
i 11 156.4586 2.64771 59 60 0 0.5 0 0 0 1 
i 11 156.4777 0.7168602 78 60 0 0.5 0 0 0 1 
i 13 156.4821 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 156.489 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 156.5013 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 156.5013 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 156.5205 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 156.5711 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 156.5711 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 156.5745 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 156.5745 0.3950519 90 60 0 0.5 0 0 0 1 
i 15 156.5745 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 156.5981 4.57856 63 60 0 0.5 0 0 0 1 
i 11 156.5981 4.57856 63 60 0 0.5 0 0 0 1 
i 13 156.6251 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 156.7141 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 156.7141 0.3950519 94 60 0 0.5 0 0 0 1 
i 16 156.7141 0.3950519 94 60 0 0.5 0 0 0 1 
i 17 156.7141 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 156.7263 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 156.7725 2.64771 68 60 0 0.5 0 0 0 1 
i 11 156.7725 2.64771 68 60 0 0.5 0 0 0 1 
i 14 156.7804 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 156.7961 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 156.7995 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 156.8231 1.682285 51 60 0 0.5 0 0 0 1 
i 13 156.9007 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 156.9199 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 156.9199 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 156.9513 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 156.9513 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 156.9582 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 156.9582 0.3950519 101 60 0 0.5 0 0 0 1 
i 17 156.9582 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 156.9931 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 156.9931 0.3950519 102 60 0 0.5 0 0 0 1 
i 16 156.9931 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 157.0054 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 157.0167 4.900368 75 60 0 0.5 0 0 0 1 
i 11 157.0167 3.613135 75 60 0 0.5 0 0 0 1 
i 13 157.0437 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 157.0943 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 157.0943 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 157.1257 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 157.1257 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 157.1257 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 157.1327 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 157.1327 0.3950519 106 60 0 0.5 0 0 0 1 
i 15 157.1327 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 157.1449 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 157.1911 2.64771 80 60 0 0.5 0 0 0 1 
i 11 157.1911 2.64771 80 60 0 0.5 0 0 0 1 
i 13 157.2147 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 157.2181 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 157.3272 1.360477 47 60 0 0.5 0 0 0 1 
i 14 157.3385 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 157.3442 2.808614 89 60 0 0.5 0 0 0 1 
i 13 157.3577 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 157.3699 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 157.3699 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 157.3699 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 157.424 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 157.4353 2.64771 87 60 0 0.5 0 0 0 1 
i 11 157.4353 2.64771 87 60 0 0.5 0 0 0 1 
i 13 157.4397 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 157.4397 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 157.5051 2.64771 89 60 0 0.5 0 0 0 1 
i 13 157.5129 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 157.5129 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 157.5443 0.3950519 44 60 0 0.5 0 0 0 1 
i 15 157.5443 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 157.5635 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 157.5949 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 157.6019 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 157.649 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 157.6861 4.900368 25 60 0 0.5 0 0 0 1 
i 10 157.7144 2.64771 95 60 0 0.5 0 0 0 1 
i 11 157.7144 2.64771 95 60 0 0.5 0 0 0 1 
i 13 157.7379 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 157.7571 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 157.7571 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 157.7694 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 157.7763 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 157.7885 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 157.7885 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 157.8269 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 157.847 4.57856 25 60 0 0.5 0 0 0 1 
i 10 157.8539 4.900368 99 60 0 0.5 0 0 0 1 
i 11 157.8539 2.325902 99 60 0 0.5 0 0 0 1 
i 13 157.8583 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 157.8583 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 157.8583 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 157.8605 2.325902 30 60 0 0.5 0 0 0 1 
i 13 157.9821 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 158 2.486806 34 60 0 0.5 0 0 0 1 
i 13 158.0135 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 158.0214 2.325902 30 60 0 0.5 0 0 0 1 
i 10 158.0283 2.64771 104 60 0 0.5 0 0 0 1 
i 11 158.0283 2.64771 104 60 0 0.5 0 0 0 1 
i 13 158.0362 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 158.0362 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 158.0676 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 158.0676 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 158.0833 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 158.1047 4.900368 37 60 0 0.5 0 0 0 1 
i 10 158.1238 0.7168602 56 60 0 0.5 0 0 0 1 
i 10 158.133 2.64771 107 60 0 0.5 0 0 0 1 
i 11 158.133 2.64771 107 60 0 0.5 0 0 0 1 
i 13 158.1565 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 158.1609 2.325902 34 60 0 0.5 0 0 0 1 
i 13 158.1688 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 158.1688 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 158.1757 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 158.1757 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 158.188 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 158.2071 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 158.2071 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 158.2071 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 158.2385 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 158.2385 0.3950519 27 60 0 0.5 0 0 0 1 
i 11 158.2656 4.57856 37 60 0 0.5 0 0 0 1 
i 10 158.2791 2.486806 42 60 0 0.5 0 0 0 1 
i 13 158.2926 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 158.3432 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 158.3432 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 158.3501 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 158.3815 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 158.3815 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 158.3815 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 158.4007 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 158.4064 2.164998 101 60 0 0.5 0 0 0 1 
i 10 158.4186 4.900368 46 60 0 0.5 0 0 0 1 
i 13 158.4321 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 158.44 2.325902 42 60 0 0.5 0 0 0 1 
i 14 158.4548 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 158.4705 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 158.4827 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 158.5019 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 158.5233 4.900368 49 60 0 0.5 0 0 0 1 
i 11 158.5673 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 158.5795 2.325902 46 60 0 0.5 0 0 0 1 
i 13 158.5874 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 158.5874 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 158.6066 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 158.6257 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 158.6257 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 158.6798 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 158.6842 4.57856 49 60 0 0.5 0 0 0 1 
i 10 158.6977 2.325902 54 60 0 0.5 0 0 0 1 
i 13 158.7112 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 158.754 2.325902 51 60 0 0.5 0 0 0 1 
i 13 158.7618 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 158.7618 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 158.8002 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 158.8002 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 158.8002 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 158.8124 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 158.8193 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 158.8372 4.900368 58 60 0 0.5 0 0 0 1 
i 13 158.8507 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 158.8586 2.325902 54 60 0 0.5 0 0 0 1 
i 13 158.8822 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 158.8891 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 158.9013 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 158.9013 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 158.9868 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 158.9937 0.3950519 104 60 0 0.5 0 0 0 1 
i 11 158.9981 3.613135 58 60 0 0.5 0 0 0 1 
i 14 159.006 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 159.0173 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 159.0252 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 159.0443 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 159.0443 0.3950519 87 60 0 0.5 0 0 0 1 
i 15 159.0443 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 159.0758 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 159.0984 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 159.1141 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 159.1141 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 159.1264 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 159.1782 0.555956 77 60 0 0.5 0 0 0 1 
i 13 159.1804 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 159.1804 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 159.2109 1.360477 101 60 0 0.5 0 0 0 1 
i 13 159.231 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 159.2558 4.900368 70 60 0 0.5 0 0 0 1 
i 13 159.2694 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 159.3199 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 159.3199 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 159.3234 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 159.3234 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 159.3234 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 159.3605 4.900368 73 60 0 0.5 0 0 0 1 
i 13 159.4054 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 159.4167 2.325902 70 60 0 0.5 0 0 0 1 
i 14 159.4246 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 159.4438 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 159.456 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 159.456 0.3950519 25 60 0 0.5 0 0 0 1 
i 16 159.456 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 159.4629 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 159.4629 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 159.4944 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 159.4944 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 159.5214 4.57856 73 60 0 0.5 0 0 0 1 
i 13 159.5258 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 159.5258 0.3950519 27 60 0 0.5 0 0 0 1 
i 16 159.5258 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 159.5327 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 159.5349 2.325902 78 60 0 0.5 0 0 0 1 
i 13 159.545 0.3950519 46 60 0 0.5 0 0 0 1 
i 10 159.5855 4.256752 61 60 0 0.5 0 0 0 1 
i 13 159.6304 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 159.6304 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 159.6374 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 159.6374 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 159.6496 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 159.6744 4.900368 82 60 0 0.5 0 0 0 1 
i 13 159.688 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 159.6958 2.325902 78 60 0 0.5 0 0 0 1 
i 13 159.7194 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 159.7385 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 159.7385 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 159.742 0.3950519 107 60 0 0.5 0 0 0 1 
i 15 159.742 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 159.7577 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 159.77 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 159.77 0.3950519 34 60 0 0.5 0 0 0 1 
i 16 159.77 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 159.7791 4.900368 85 60 0 0.5 0 0 0 1 
i 13 159.824 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 159.8353 4.57856 82 60 0 0.5 0 0 0 1 
i 13 159.8432 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 159.8432 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 159.8624 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 159.8746 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 159.8746 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 159.8746 0.3950519 37 60 0 0.5 0 0 0 1 
i 16 159.8746 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 159.913 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 159.94 2.325902 85 60 0 0.5 0 0 0 1 
i 10 159.9535 2.486806 90 60 0 0.5 0 0 0 1 
i 13 159.9636 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 159.967 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 160.0176 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 160.0176 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 160.049 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 160.049 0.3950519 42 60 0 0.5 0 0 0 1 
i 16 160.049 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 160.0682 1.360477 61 60 0 0.5 0 0 0 1 
i 13 160.0682 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 160.0783 3.774039 29 60 0 0.5 0 0 0 1 
i 10 160.0817 1.521381 66 60 0 0.5 0 0 0 1 
i 10 160.093 4.900368 94 60 0 0.5 0 0 0 1 
i 13 160.0996 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 160.1066 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 160.1144 2.325902 90 60 0 0.5 0 0 0 1 
i 13 160.138 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 160.1572 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 160.1763 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 160.1829 3.774039 32 60 0 0.5 0 0 0 1 
i 16 160.1886 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 160.1886 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 160.1886 0.3950519 46 60 0 0.5 0 0 0 1 
i 10 160.1977 4.900368 97 60 0 0.5 0 0 0 1 
i 11 160.2392 3.613135 29 60 0 0.5 0 0 0 1 
i 13 160.2392 0.3950519 29 60 0 0.5 0 0 0 1 
i 11 160.254 2.325902 94 60 0 0.5 0 0 0 1 
i 13 160.2618 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 160.2618 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 160.2662 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 160.281 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 160.2932 0.3950519 49 60 0 0.5 0 0 0 1 
i 16 160.2932 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 160.2932 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 160.3438 3.613135 32 60 0 0.5 0 0 0 1 
i 13 160.3438 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 160.3586 4.57856 97 60 0 0.5 0 0 0 1 
i 13 160.363 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 160.363 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 160.3721 2.325902 102 60 0 0.5 0 0 0 1 
i 13 160.3822 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 160.3856 0.3950519 107 60 0 0.5 0 0 0 1 
i 11 160.4284 2.325902 99 60 0 0.5 0 0 0 1 
i 13 160.4362 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 160.4362 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 160.4676 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 160.4676 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 160.4676 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 160.4868 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 160.4969 3.774039 41 60 0 0.5 0 0 0 1 
i 10 160.5117 4.900368 106 60 0 0.5 0 0 0 1 
i 13 160.5182 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 160.533 2.325902 102 60 0 0.5 0 0 0 1 
i 13 160.5566 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 160.5644 0.3950519 66 60 0 0.5 0 0 0 1 
i 14 160.5758 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 160.5758 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 160.6015 3.774039 44 60 0 0.5 0 0 0 1 
i 13 160.6072 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 160.6072 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 160.6072 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 160.6578 3.613135 41 60 0 0.5 0 0 0 1 
i 13 160.6578 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 160.6612 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 160.6726 4.57856 106 60 0 0.5 0 0 0 1 
i 14 160.6804 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 160.7118 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 160.7432 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 160.7432 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 160.7502 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 160.7624 3.613135 44 60 0 0.5 0 0 0 1 
i 13 160.7624 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 160.7816 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 160.7816 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 160.7816 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 160.8008 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 160.8322 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 160.8548 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 160.8548 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 160.8784 1.038668 75 60 0 0.5 0 0 0 1 
i 13 160.8828 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 160.8828 0.3950519 29 60 0 0.5 0 0 0 1 
i 16 160.8862 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 160.9054 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 160.9155 3.774039 53 60 0 0.5 0 0 0 1 
i 13 160.9368 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 160.9874 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 160.9874 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 160.9944 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 160.9944 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 161.0201 3.774039 56 60 0 0.5 0 0 0 1 
i 13 161.0258 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 161.0258 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 161.0258 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 161.0764 3.613135 53 60 0 0.5 0 0 0 1 
i 13 161.0764 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 161.0798 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 161.1304 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 161.1304 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 161.1304 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 161.1361 1.199573 87 60 0 0.5 0 0 0 1 
i 11 161.154 2.004093 46 60 0 0.5 0 0 0 1 
i 13 161.1619 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 161.1619 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 161.181 3.613135 56 60 0 0.5 0 0 0 1 
i 13 161.181 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 161.2002 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 161.2002 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 161.2081 0.3950519 66 60 0 0.5 0 0 0 1 
i 10 161.2181 1.682285 34 60 0 0.5 0 0 0 1 
i 13 161.2194 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 161.2508 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 161.3014 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 161.3014 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 161.3049 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 161.3049 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 161.3049 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 161.324 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 161.3341 3.774039 65 60 0 0.5 0 0 0 1 
i 13 161.3554 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 161.379 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 161.3869 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 161.3938 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 161.406 0.3950519 44 60 0 0.5 0 0 0 1 
i 14 161.406 0.3950519 44 60 0 0.5 0 0 0 1 
i 10 161.4387 3.774039 68 60 0 0.5 0 0 0 1 
i 13 161.4444 0.3950519 82 60 0 0.5 0 0 0 1 
i 16 161.4444 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 161.4758 0.3950519 46 60 0 0.5 0 0 0 1 
i 11 161.495 3.613135 65 60 0 0.5 0 0 0 1 
i 13 161.495 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 161.4984 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 161.5264 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 161.549 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 161.549 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 161.549 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 161.5805 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 161.5805 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 161.5996 3.613135 68 60 0 0.5 0 0 0 1 
i 13 161.5996 0.3950519 68 60 0 0.5 0 0 0 1 
i 16 161.6188 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 161.6311 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 161.638 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 161.6694 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 161.6773 2.004093 61 60 0 0.5 0 0 0 1 
i 13 161.7008 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 161.72 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 161.72 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 161.7235 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 161.7235 0.3950519 90 60 0 0.5 0 0 0 1 
i 16 161.7235 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 161.7527 3.774039 77 60 0 0.5 0 0 0 1 
i 13 161.7741 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 161.8055 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 161.8246 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 161.8246 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 161.8573 3.774039 80 60 0 0.5 0 0 0 1 
i 13 161.863 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 161.863 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 161.863 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 161.8944 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 161.9136 3.613135 77 60 0 0.5 0 0 0 1 
i 13 161.9136 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 161.9406 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 161.945 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 161.9676 0.3950519 97 60 0 0.5 0 0 0 1 
i 16 161.9676 0.3950519 97 60 0 0.5 0 0 0 1 
i 11 161.9912 2.004093 70 60 0 0.5 0 0 0 1 
i 14 161.9991 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 162.0182 3.613135 80 60 0 0.5 0 0 0 1 
i 13 162.0182 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 162.0226 0.7168602 34 60 0 0.5 0 0 0 1 
i 13 162.0305 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 162.0305 0.3950519 25 60 0 0.5 0 0 0 1 
i 15 162.0305 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 162.0374 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 162.0374 0.3950519 99 60 0 0.5 0 0 0 1 
i 16 162.0374 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 162.0497 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 162.088 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 162.1194 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 162.1386 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 162.1386 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 162.1421 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 162.1421 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 162.17 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 162.17 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 162.17 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 162.1713 3.774039 89 60 0 0.5 0 0 0 1 
i 13 162.1927 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 162.2241 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 162.2432 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 162.2432 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 162.2747 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 162.2747 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 162.2747 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 162.2759 3.774039 92 60 0 0.5 0 0 0 1 
i 13 162.2816 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 162.2816 0.3950519 106 60 0 0.5 0 0 0 1 
i 16 162.2816 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 162.313 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 162.3322 3.613135 89 60 0 0.5 0 0 0 1 
i 13 162.3322 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 162.3444 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 162.3636 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 162.4177 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 162.4177 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 162.4221 2.64771 27 60 0 0.5 0 0 0 1 
i 11 162.4221 2.64771 27 60 0 0.5 0 0 0 1 
i 11 162.4368 3.613135 92 60 0 0.5 0 0 0 1 
i 13 162.4368 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 162.4491 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 162.4491 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 162.4491 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 162.4683 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 162.5066 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 162.5145 2.004093 85 60 0 0.5 0 0 0 1 
i 13 162.538 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 162.5572 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 162.5572 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 162.5886 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 162.5886 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 162.5886 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 162.5899 3.774039 101 60 0 0.5 0 0 0 1 
i 13 162.6113 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 162.6427 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 162.6619 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 162.6619 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 162.6933 0.3950519 44 60 0 0.5 0 0 0 1 
i 14 162.6933 0.3950519 44 60 0 0.5 0 0 0 1 
i 15 162.6933 0.3950519 44 60 0 0.5 0 0 0 1 
i 10 162.6945 3.774039 104 60 0 0.5 0 0 0 1 
i 10 162.7011 2.64771 35 60 0 0.5 0 0 0 1 
i 11 162.7011 2.64771 35 60 0 0.5 0 0 0 1 
i 13 162.7316 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 162.7316 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 162.7439 0.3950519 27 60 0 0.5 0 0 0 1 
i 11 162.7508 3.613135 101 60 0 0.5 0 0 0 1 
i 13 162.7508 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 162.763 0.3950519 46 60 0 0.5 0 0 0 1 
i 15 162.763 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 162.7822 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 162.8136 0.3950519 29 60 0 0.5 0 0 0 1 
i 11 162.8284 2.004093 94 60 0 0.5 0 0 0 1 
i 14 162.8363 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 162.8407 2.64771 39 60 0 0.5 0 0 0 1 
i 11 162.8407 2.64771 39 60 0 0.5 0 0 0 1 
i 11 162.8554 3.613135 104 60 0 0.5 0 0 0 1 
i 13 162.8554 0.3950519 104 60 0 0.5 0 0 0 1 
i 11 162.8598 0.7168602 58 60 0 0.5 0 0 0 1 
i 13 162.8677 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 162.8677 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 162.8677 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 162.8869 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 162.9183 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 162.9252 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 162.9566 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 162.9758 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 162.9758 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 163.0072 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 163.0072 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 163.0072 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 163.0229 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 163.0613 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 163.0805 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 163.0805 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 163.1119 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 163.1119 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 163.1119 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 163.1197 2.64771 47 60 0 0.5 0 0 0 1 
i 11 163.1197 2.64771 47 60 0 0.5 0 0 0 1 
i 14 163.1502 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 163.1625 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 163.1816 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 163.1816 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 163.2008 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 163.2322 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 163.2549 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 163.2549 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 163.2593 2.64771 51 60 0 0.5 0 0 0 1 
i 11 163.2593 2.64771 51 60 0 0.5 0 0 0 1 
i 13 163.2863 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 163.2863 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 163.3055 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 163.3369 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 163.3752 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 163.3875 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 163.3875 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 163.3944 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 163.3944 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 163.4258 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 163.4258 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 163.4258 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 163.4415 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 163.4572 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 163.4572 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 163.4799 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 163.4991 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 163.4991 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 163.5305 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 163.5305 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 163.5305 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 163.5383 2.64771 59 60 0 0.5 0 0 0 1 
i 11 163.5383 1.682285 59 60 0 0.5 0 0 0 1 
i 13 163.5619 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 163.5619 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 163.5688 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 163.5688 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 163.5811 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 163.6002 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 163.6002 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 163.6194 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 163.6508 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 163.653 1.521381 30 60 0 0.5 0 0 0 1 
i 13 163.6666 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 163.6666 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 163.6779 2.64771 63 60 0 0.5 0 0 0 1 
i 11 163.6779 2.64771 63 60 0 0.5 0 0 0 1 
i 13 163.7049 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 163.7049 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 163.7049 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 163.7241 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 163.7555 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 163.7926 1.521381 34 60 0 0.5 0 0 0 1 
i 13 163.7938 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 163.8061 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 163.8061 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 163.8139 1.360477 30 60 0 0.5 0 0 0 1 
i 13 163.8444 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 163.8444 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 163.8444 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 163.8601 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 163.8759 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 163.8759 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 163.8985 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 163.9491 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 163.9491 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 163.9491 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 163.9535 1.360477 34 60 0 0.5 0 0 0 1 
i 10 163.9569 2.64771 71 60 0 0.5 0 0 0 1 
i 11 163.9569 1.682285 71 60 0 0.5 0 0 0 1 
i 13 163.9805 0.3950519 44 60 0 0.5 0 0 0 1 
i 14 163.9805 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 163.9997 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 164.0189 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 164.0189 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 164.0189 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 164.0311 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 164.038 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 164.0694 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 164.0716 1.521381 42 60 0 0.5 0 0 0 1 
i 13 164.0852 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 164.0852 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 164.0965 2.64771 75 60 0 0.5 0 0 0 1 
i 11 164.0965 2.64771 75 60 0 0.5 0 0 0 1 
i 13 164.1235 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 164.1235 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 164.1358 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 164.1427 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 164.1741 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 164.2112 1.521381 46 60 0 0.5 0 0 0 1 
i 13 164.2124 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 164.2247 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 164.2247 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 164.2325 1.360477 42 60 0 0.5 0 0 0 1 
i 13 164.263 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 164.263 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 164.263 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 164.2753 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 164.2787 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 164.2945 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 164.2945 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 164.3102 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 164.3677 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 164.3677 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 164.3677 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 164.3721 1.360477 46 60 0 0.5 0 0 0 1 
i 10 164.3755 2.64771 83 60 0 0.5 0 0 0 1 
i 11 164.3755 2.64771 83 60 0 0.5 0 0 0 1 
i 13 164.3991 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 164.3991 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 164.4183 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 164.4375 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 164.4375 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 164.4497 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 164.4881 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 164.4902 1.521381 54 60 0 0.5 0 0 0 1 
i 13 164.5038 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 164.5038 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 164.5151 2.64771 87 60 0 0.5 0 0 0 1 
i 11 164.5151 2.64771 87 60 0 0.5 0 0 0 1 
i 13 164.5421 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 164.5421 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 164.5421 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 164.5544 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 164.5927 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 164.6298 1.521381 58 60 0 0.5 0 0 0 1 
i 13 164.6433 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 164.6433 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 164.6512 1.360477 54 60 0 0.5 0 0 0 1 
i 2 164.6747 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 164.6747 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 164.6747 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 164.6747 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 164.6816 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 164.6816 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 164.6816 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 164.6939 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 164.6974 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 164.7131 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 164.7131 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 164.7288 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 164.7794 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 164.7794 0.3950519 30 60 0 0.5 0 0 0 1 
i 17 164.7794 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 164.7863 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 164.7863 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 164.7863 0.3950519 104 60 0 0.5 0 0 0 1 
i 11 164.7907 1.360477 58 60 0 0.5 0 0 0 1 
i 10 164.7942 2.64771 95 60 0 0.5 0 0 0 1 
i 11 164.7942 2.64771 95 60 0 0.5 0 0 0 1 
i 13 164.8177 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 164.8177 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 164.8369 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 164.8561 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 164.8561 0.3950519 106 60 0 0.5 0 0 0 1 
i 15 164.8561 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 164.8683 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 164.9067 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 164.9089 1.521381 66 60 0 0.5 0 0 0 1 
i 13 164.9189 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 164.9189 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 164.9189 0.3950519 34 60 0 0.5 0 0 0 1 
i 16 164.9189 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 164.9224 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 164.9224 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 164.9337 2.64771 99 60 0 0.5 0 0 0 1 
i 11 164.9337 2.64771 99 60 0 0.5 0 0 0 1 
i 13 164.9538 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 164.9538 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 164.973 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 165.0113 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 165.0484 1.521381 70 60 0 0.5 0 0 0 1 
i 13 165.0619 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 165.0619 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 165.0698 1.360477 66 60 0 0.5 0 0 0 1 
i 13 165.0933 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 165.0933 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 165.0933 0.3950519 39 60 0 0.5 0 0 0 1 
i 16 165.0933 0.3950519 39 60 0 0.5 0 0 0 1 
i 17 165.0933 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 165.1125 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 165.116 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 165.1317 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 165.1317 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 165.1474 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 165.198 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 165.198 0.3950519 42 60 0 0.5 0 0 0 1 
i 15 165.198 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 165.2093 1.360477 70 60 0 0.5 0 0 0 1 
i 10 165.2128 2.486806 107 60 0 0.5 0 0 0 1 
i 11 165.2128 2.325902 107 60 0 0.5 0 0 0 1 
i 13 165.2363 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 165.2363 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 165.2555 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 165.2869 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 165.3253 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 165.3275 1.521381 78 60 0 0.5 0 0 0 1 
i 1 165.3375 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 165.3375 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 165.3375 0.3950519 46 60 0 0.5 0 0 0 1 
i 15 165.3375 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 165.341 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 165.341 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 165.3523 0.3950519 111 60 0 0.5 0 0 0 1 
i 13 165.3724 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 165.3724 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 165.3916 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 165.4299 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 165.467 1.521381 82 60 0 0.5 0 0 0 1 
i 11 165.4692 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 165.4805 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 165.4805 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 165.4884 1.360477 78 60 0 0.5 0 0 0 1 
i 13 165.5119 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 165.5119 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 165.5119 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 165.5119 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 165.5311 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 165.5346 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 165.5503 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 165.5503 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 165.566 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 165.6166 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 165.6166 0.3950519 54 60 0 0.5 0 0 0 1 
i 16 165.6166 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 165.6279 1.360477 82 60 0 0.5 0 0 0 1 
i 13 165.6549 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 165.6549 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 165.6741 2.164998 111 60 0 0.5 0 0 0 1 
i 13 165.6741 0.3950519 111 60 0 0.5 0 0 0 1 
i 13 165.7055 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 165.7461 1.521381 90 60 0 0.5 0 0 0 1 
i 13 165.7561 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 165.7561 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 165.7561 0.3950519 58 60 0 0.5 0 0 0 1 
i 18 165.7561 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 165.7596 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 165.7596 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 165.791 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 165.791 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 165.8102 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 165.8856 1.521381 94 60 0 0.5 0 0 0 1 
i 11 165.8878 0.7168602 71 60 0 0.5 0 0 0 1 
i 13 165.8991 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 165.8991 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 165.907 1.360477 90 60 0 0.5 0 0 0 1 
i 13 165.9305 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 165.9305 0.3950519 63 60 0 0.5 0 0 0 1 
i 16 165.9305 0.3950519 63 60 0 0.5 0 0 0 1 
i 17 165.9305 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 165.9497 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 165.9689 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 165.9689 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 165.9846 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 165.9959 1.682285 111 60 0 0.5 0 0 0 1 
i 13 166.0352 0.3950519 66 60 0 0.5 0 0 0 1 
i 14 166.0352 0.3950519 66 60 0 0.5 0 0 0 1 
i 15 166.0352 0.3950519 66 60 0 0.5 0 0 0 1 
i 11 166.0465 1.360477 94 60 0 0.5 0 0 0 1 
i 13 166.0735 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 166.0735 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 166.1241 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 166.1647 1.521381 102 60 0 0.5 0 0 0 1 
i 13 166.1747 0.3950519 70 60 0 0.5 0 0 0 1 
i 16 166.1747 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 166.1747 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 166.1782 0.3950519 107 60 0 0.5 0 0 0 1 
i 14 166.1782 0.3950519 107 60 0 0.5 0 0 0 1 
i 14 166.2096 0.3950519 71 60 0 0.5 0 0 0 1 
i 17 166.2096 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 166.2288 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 166.3042 1.521381 106 60 0 0.5 0 0 0 1 
i 14 166.3177 0.3950519 111 60 0 0.5 0 0 0 1 
i 11 166.3256 1.360477 102 60 0 0.5 0 0 0 1 
i 13 166.3491 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 166.3491 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 166.3491 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 166.3683 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 166.4032 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 166.4538 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 166.4538 0.3950519 78 60 0 0.5 0 0 0 1 
i 16 166.4538 0.3950519 78 60 0 0.5 0 0 0 1 
i 18 166.4538 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 166.4651 1.360477 106 60 0 0.5 0 0 0 1 
i 13 166.5427 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 166.5933 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 166.5933 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 166.5933 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 166.6282 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 166.6282 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 166.6474 0.3950519 102 60 0 0.5 0 0 0 1 
i 1 166.7677 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 166.7677 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 166.7677 0.3950519 87 60 0 0.5 0 0 0 1 
i 15 166.7677 0.3950519 87 60 0 0.5 0 0 0 1 
i 16 166.7677 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 166.7869 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 166.8218 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 166.8724 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 166.8724 0.3950519 90 60 0 0.5 0 0 0 1 
i 15 166.8724 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 166.9613 0.3950519 111 60 0 0.5 0 0 0 1 
i 13 167.0119 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 167.0119 0.3950519 94 60 0 0.5 0 0 0 1 
i 17 167.0119 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 167.0468 0.3950519 95 60 0 0.5 0 0 0 1 
i 16 167.0468 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 167.1515 0.3950519 98 60 0 0.5 0 0 0 1 
i 11 167.1515 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 167.1515 0.3950519 98 60 0 0.5 0 0 0 1 
i 14 167.1515 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 167.1863 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 167.1863 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 167.1863 0.3950519 99 60 0 0.5 0 0 0 1 
i 16 167.1863 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 167.291 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 167.291 0.3950519 102 60 0 0.5 0 0 0 1 
i 17 167.291 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 167.4305 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 167.4305 0.3950519 106 60 0 0.5 0 0 0 1 
i 15 167.4305 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 167.5701 0.3950519 110 60 0 0.5 0 0 0 1 
i 11 167.5701 0.3950519 110 60 0 0.5 0 0 0 1 
i 13 167.5701 0.3950519 110 60 0 0.5 0 0 0 1
f 0 181.068102
e
</CsScore>
        </CsoundSynthesizer>
