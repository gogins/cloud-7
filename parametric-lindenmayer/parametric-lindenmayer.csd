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
i 10 1.482353 1.521381 67 60 0 0.5 0 0 0 1 
i 11 1.643257 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 1.965065 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 2.286874 0.7168602 67 60 0 0.5 0 0 0 1 
i 14 2.608682 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 2.698998 1.360477 65 60 0 0.5 0 0 0 1 
i 11 2.859902 1.038668 65 60 0 0.5 0 0 0 1 
i 13 3.18171 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 3.483791 0.7168602 69 60 0 0.5 0 0 0 1 
i 11 3.644695 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 3.790033 1.360477 64 60 0 0.5 0 0 0 1 
i 15 3.790033 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 3.895915 1.360477 67 60 0 0.5 0 0 0 1 
i 11 3.895915 1.360477 67 60 0 0.5 0 0 0 1 
i 13 3.895915 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 3.895915 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 4.111841 1.038668 64 60 0 0.5 0 0 0 1 
i 13 4.433649 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 4.539532 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 4.951656 1.521381 65 60 0 0.5 0 0 0 1 
i 10 5.092833 1.521381 69 60 0 0.5 0 0 0 1 
i 11 5.11256 1.360477 65 60 0 0.5 0 0 0 1 
i 13 5.11256 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 5.11256 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 5.253737 0.7168602 69 60 0 0.5 0 0 0 1 
i 13 5.253737 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 5.756177 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 5.897353 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 6.203595 6.026697 64 60 0 0.5 0 0 0 1 
i 11 6.219162 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 6.309478 4.900368 67 60 0 0.5 0 0 0 1 
i 11 6.364499 5.865793 64 60 0 0.5 0 0 0 1 
i 14 6.364499 0.3950519 64 60 0 0.5 0 0 0 1 
i 16 6.364499 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 6.470382 4.57856 67 60 0 0.5 0 0 0 1 
i 13 6.470382 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 6.470382 0.3950519 67 60 0 0.5 0 0 0 1 
i 16 6.470382 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 7.008116 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 7.113998 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 7.651733 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 7.651733 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 7.757615 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 7.757615 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 8.295349 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 8.401232 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 8.938966 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 8.938966 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 8.938966 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 9.044848 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 9.044848 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 9.044848 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 9.582582 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 9.688465 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 10.2262 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 10.2262 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 10.33208 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 10.33208 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 10.86982 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 10.90511 1.038668 65 60 0 0.5 0 0 0 1 
i 11 10.90511 1.038668 65 60 0 0.5 0 0 0 1 
i 13 10.90511 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 11.04629 1.360477 69 60 0 0.5 0 0 0 1 
i 11 11.04629 1.360477 69 60 0 0.5 0 0 0 1 
i 13 11.04629 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 11.51343 0.3950519 64 60 0 0.5 0 0 0 1 
i 17 11.51343 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 11.54873 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 11.54873 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 11.54873 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 11.6899 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 11.6899 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 11.6899 0.3950519 69 60 0 0.5 0 0 0 1 
i 17 11.6899 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 11.92556 2.64771 62 60 0 0.5 0 0 0 1 
i 10 12.03144 2.64771 65 60 0 0.5 0 0 0 1 
i 11 12.08646 1.360477 62 60 0 0.5 0 0 0 1 
i 13 12.08646 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 12.2432 1.360477 71 60 0 0.5 0 0 0 1 
i 11 12.40411 1.360477 71 60 0 0.5 0 0 0 1 
i 13 12.40411 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 12.42384 1.199573 67 60 0 0.5 0 0 0 1 
i 11 12.51415 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 12.58474 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 12.73008 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 12.83596 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 12.90655 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 13.04772 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 13.15777 1.360477 65 60 0 0.5 0 0 0 1 
i 11 13.22836 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 13.37369 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 13.45985 2.486806 69 60 0 0.5 0 0 0 1 
i 13 13.47958 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 13.62075 2.325902 69 60 0 0.5 0 0 0 1 
i 13 13.62075 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 13.6955 0.7168602 62 60 0 0.5 0 0 0 1 
i 14 14.01731 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 14.01731 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 14.12319 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 14.26437 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 14.26437 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 14.26437 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 14.40971 7.796643 64 60 0 0.5 0 0 0 1 
i 11 14.40971 7.796643 64 60 0 0.5 0 0 0 1 
i 11 14.51559 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 14.67649 5.865793 67 60 0 0.5 0 0 0 1 
i 13 14.73152 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 14.8374 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 14.90799 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 15.15921 5.222176 67 60 0 0.5 0 0 0 1 
i 13 15.37513 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 15.37513 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 15.46545 4.900368 62 60 0 0.5 0 0 0 1 
i 14 15.48101 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 15.5516 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 15.5516 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 15.62635 1.682285 62 60 0 0.5 0 0 0 1 
i 10 15.78309 4.900368 71 60 0 0.5 0 0 0 1 
i 11 15.944 1.682285 71 60 0 0.5 0 0 0 1 
i 13 15.94816 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 16.01875 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 16.12463 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 16.26581 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 16.59178 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 16.59178 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 16.59178 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 16.66237 0.3950519 64 60 0 0.5 0 0 0 1 
i 16 16.66237 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 16.76825 0.3950519 67 60 0 0.5 0 0 0 1 
i 16 16.76825 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 16.90942 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 16.90942 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 16.90942 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 17.23539 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 17.30598 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 17.41186 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 17.55304 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 17.5572 2.64771 62 60 0 0.5 0 0 0 1 
i 11 17.87485 2.64771 71 60 0 0.5 0 0 0 1 
i 14 17.87901 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 17.9496 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 17.9496 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 18.05548 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 18.05548 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 18.19666 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 18.52263 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 18.59321 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 18.6991 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 18.84027 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 19.16624 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 19.16624 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 19.23683 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 19.23683 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 19.23683 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 19.34271 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 19.34271 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 19.34271 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 19.48389 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 19.48389 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 19.80986 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 19.88045 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 19.98633 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 20.06108 3.774039 60 60 0 0.5 0 0 0 1 
i 11 20.06108 1.038668 60 60 0 0.5 0 0 0 1 
i 13 20.12751 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 20.23755 1.521381 65 60 0 0.5 0 0 0 1 
i 11 20.23755 1.360477 65 60 0 0.5 0 0 0 1 
i 10 20.37873 1.521381 69 60 0 0.5 0 0 0 1 
i 11 20.37873 1.360477 69 60 0 0.5 0 0 0 1 
i 13 20.38289 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 20.52406 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 20.52406 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 20.55936 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 20.55936 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 20.70054 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 20.70054 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 21.0265 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 21.16768 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 21.20298 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 21.34415 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 21.34831 2.325902 60 60 0 0.5 0 0 0 1 
i 10 21.59537 0.7168602 67 60 0 0.5 0 0 0 1 
i 11 21.59537 0.7168602 67 60 0 0.5 0 0 0 1 
i 14 21.67012 0.3950519 60 60 0 0.5 0 0 0 1 
i 18 21.67012 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 21.73655 3.774039 71 60 0 0.5 0 0 0 1 
i 11 21.73655 2.325902 71 60 0 0.5 0 0 0 1 
i 13 21.8113 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 21.8113 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 21.8113 0.3950519 64 60 0 0.5 0 0 0 1 
i 16 21.8113 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 21.91718 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 21.91718 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 21.91718 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 22.05836 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 22.05836 0.3950519 71 60 0 0.5 0 0 0 1 
i 16 22.05836 0.3950519 71 60 0 0.5 0 0 0 1 
i 18 22.05836 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 22.31374 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 22.70197 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 22.89817 1.360477 72 60 0 0.5 0 0 0 1 
i 13 22.95735 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 22.95735 0.3950519 60 60 0 0.5 0 0 0 1 
i 11 23.05908 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 23.34559 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 23.38088 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 23.67156 1.521381 62 60 0 0.5 0 0 0 1 
i 11 23.67156 1.360477 62 60 0 0.5 0 0 0 1 
i 13 23.67156 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 23.70269 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 23.98921 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 24.09509 1.521381 74 60 0 0.5 0 0 0 1 
i 11 24.09509 1.360477 74 60 0 0.5 0 0 0 1 
i 13 24.09509 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 24.31101 1.038668 71 60 0 0.5 0 0 0 1 
i 13 24.31518 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 24.31518 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 24.31518 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 24.63282 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 24.63282 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 24.73871 0.3950519 74 60 0 0.5 0 0 0 1 
i 10 24.8882 2.325902 60 60 0 0.5 0 0 0 1 
i 11 24.8882 2.325902 60 60 0 0.5 0 0 0 1 
i 13 24.8882 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 25.02938 2.486806 64 60 0 0.5 0 0 0 1 
i 10 25.20585 2.486806 69 60 0 0.5 0 0 0 1 
i 11 25.20585 2.325902 69 60 0 0.5 0 0 0 1 
i 13 25.20585 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 25.31173 2.486806 72 60 0 0.5 0 0 0 1 
i 13 25.31173 0.3950519 72 60 0 0.5 0 0 0 1 
i 11 25.35119 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 25.53182 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 25.53182 0.3950519 60 60 0 0.5 0 0 0 1 
i 11 25.63354 2.004093 72 60 0 0.5 0 0 0 1 
i 14 25.673 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 25.84947 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 25.84947 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 25.95535 0.3950519 72 60 0 0.5 0 0 0 1 
i 11 25.99481 1.360477 64 60 0 0.5 0 0 0 1 
i 13 26.17544 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 26.31661 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 26.49308 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 26.59897 0.3950519 72 60 0 0.5 0 0 0 1 
i 16 26.71317 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 26.81905 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 26.81905 0.3950519 60 60 0 0.5 0 0 0 1 
i 15 26.81905 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 26.87408 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 26.96023 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 27.10557 2.64771 59 60 0 0.5 0 0 0 1 
i 13 27.1367 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 27.1367 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 27.1367 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 27.21145 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 27.24258 0.3950519 72 60 0 0.5 0 0 0 1 
i 16 27.24258 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 27.37236 2.486806 62 60 0 0.5 0 0 0 1 
i 11 27.42738 1.360477 59 60 0 0.5 0 0 0 1 
i 13 27.42738 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 27.5291 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 27.53326 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 27.63498 2.64771 74 60 0 0.5 0 0 0 1 
i 11 27.63498 2.64771 74 60 0 0.5 0 0 0 1 
i 10 27.69 1.360477 71 60 0 0.5 0 0 0 1 
i 13 27.85091 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 27.85507 2.004093 62 60 0 0.5 0 0 0 1 
i 13 27.95679 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 28.07099 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 28.17271 0.7168602 71 60 0 0.5 0 0 0 1 
i 14 28.17688 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 28.49452 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 28.60041 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 28.60041 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 28.71461 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 28.74574 4.900368 69 60 0 0.5 0 0 0 1 
i 11 28.74574 4.900368 69 60 0 0.5 0 0 0 1 
i 13 28.82049 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 29.03642 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 29.06755 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 29.24402 0.3950519 74 60 0 0.5 0 0 0 1 
i 10 29.29904 0.8777643 71 60 0 0.5 0 0 0 1 
i 14 29.35823 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 29.35823 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 29.44854 3.774039 57 60 0 0.5 0 0 0 1 
i 11 29.45995 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 29.46411 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 29.46411 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 29.55442 2.808614 60 60 0 0.5 0 0 0 1 
i 11 29.60945 2.969518 57 60 0 0.5 0 0 0 1 
i 10 29.6956 6.026697 64 60 0 0.5 0 0 0 1 
i 13 29.71117 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 29.71117 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 29.71533 2.64771 60 60 0 0.5 0 0 0 1 
i 15 29.78176 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 29.85651 3.613135 64 60 0 0.5 0 0 0 1 
i 13 29.88764 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 29.88764 0.3950519 74 60 0 0.5 0 0 0 1 
i 15 29.88764 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 29.93126 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 29.97795 2.808614 72 60 0 0.5 0 0 0 1 
i 13 30.03714 0.3950519 60 60 0 0.5 0 0 0 1 
i 11 30.13886 2.64771 72 60 0 0.5 0 0 0 1 
i 13 30.17831 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 30.35478 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 30.46067 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 30.57487 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 30.57487 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 30.68075 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 30.68075 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 30.82193 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 30.82193 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 30.92365 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 30.9984 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 30.9984 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 31.10428 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 31.10428 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 31.21849 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 31.24546 2.64771 76 60 0 0.5 0 0 0 1 
i 14 31.24546 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 31.32437 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 31.46555 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 31.56727 1.682285 76 60 0 0.5 0 0 0 1 
i 13 31.64202 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 31.7479 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 31.8621 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 31.8621 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 31.8621 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 31.88908 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 31.96799 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 31.96799 0.3950519 60 60 0 0.5 0 0 0 1 
i 16 31.96799 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 32.10916 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 32.10916 0.3950519 64 60 0 0.5 0 0 0 1 
i 17 32.10916 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 32.28563 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 32.28563 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 32.28563 0.3950519 69 60 0 0.5 0 0 0 1 
i 17 32.28563 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 32.39152 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 32.39152 0.3950519 72 60 0 0.5 0 0 0 1 
i 15 32.39152 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 32.50572 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 32.53269 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 32.75278 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 32.82753 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 32.92925 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 33.05902 3.774039 59 60 0 0.5 0 0 0 1 
i 10 33.1649 3.774039 62 60 0 0.5 0 0 0 1 
i 13 33.17631 0.3950519 76 60 0 0.5 0 0 0 1 
i 11 33.21993 3.291327 59 60 0 0.5 0 0 0 1 
i 14 33.21993 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 33.32581 0.7168602 62 60 0 0.5 0 0 0 1 
i 13 33.32581 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 33.34138 2.486806 67 60 0 0.5 0 0 0 1 
i 14 33.3964 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 33.48255 2.486806 71 60 0 0.5 0 0 0 1 
i 11 33.49812 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 33.50228 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 33.58843 3.774039 74 60 0 0.5 0 0 0 1 
i 11 33.64346 0.7168602 71 60 0 0.5 0 0 0 1 
i 13 33.64346 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 33.71821 1.682285 64 60 0 0.5 0 0 0 1 
i 11 33.74934 3.613135 74 60 0 0.5 0 0 0 1 
i 14 33.74934 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 33.82409 1.682285 67 60 0 0.5 0 0 0 1 
i 13 33.86354 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 33.96943 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 34.04001 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 34.1459 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 34.28707 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 34.29123 2.64771 62 60 0 0.5 0 0 0 1 
i 13 34.39295 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 34.50716 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 34.50716 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 34.60888 1.360477 71 60 0 0.5 0 0 0 1 
i 14 34.61304 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 34.61304 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 34.68363 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 34.78951 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 34.93069 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 34.93069 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 35.03657 0.3950519 74 60 0 0.5 0 0 0 1 
i 15 35.03657 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 35.15078 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 35.24109 2.64771 57 60 0 0.5 0 0 0 1 
i 13 35.25666 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 35.32725 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 35.402 2.325902 57 60 0 0.5 0 0 0 1 
i 13 35.43313 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 35.52345 3.774039 65 60 0 0.5 0 0 0 1 
i 13 35.57431 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 35.66462 2.64771 69 60 0 0.5 0 0 0 1 
i 13 35.68019 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 35.68435 1.682285 65 60 0 0.5 0 0 0 1 
i 13 35.7238 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 35.7238 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 35.79439 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 35.82553 2.325902 69 60 0 0.5 0 0 0 1 
i 13 35.90028 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 35.90028 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 36.00616 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 36.14733 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 36.14733 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 36.3238 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 36.3238 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 36.36742 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 36.43801 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 36.54389 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 36.64977 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 36.77538 1.360477 64 60 0 0.5 0 0 0 1 
i 13 36.79095 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 36.93629 1.038668 64 60 0 0.5 0 0 0 1 
i 13 36.96742 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 37.01104 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 37.01104 0.3950519 57 60 0 0.5 0 0 0 1 
i 16 37.01104 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 37.05774 1.360477 72 60 0 0.5 0 0 0 1 
i 10 37.19891 1.360477 76 60 0 0.5 0 0 0 1 
i 11 37.21864 1.038668 72 60 0 0.5 0 0 0 1 
i 13 37.2581 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 37.2581 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 37.2581 0.3950519 64 60 0 0.5 0 0 0 1 
i 16 37.29339 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 37.35982 1.038668 76 60 0 0.5 0 0 0 1 
i 13 37.43457 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 37.43457 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 37.43457 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 37.43457 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 37.43873 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 37.54045 0.3950519 72 60 0 0.5 0 0 0 1 
i 16 37.54045 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 37.59963 0.3950519 60 60 0 0.5 0 0 0 1 
i 11 37.6152 1.682285 65 60 0 0.5 0 0 0 1 
i 13 37.68163 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 37.68163 0.3950519 76 60 0 0.5 0 0 0 1 
i 16 37.68163 0.3950519 76 60 0 0.5 0 0 0 1 
i 10 37.72524 1.360477 59 60 0 0.5 0 0 0 1 
i 11 37.72524 1.360477 59 60 0 0.5 0 0 0 1 
i 13 37.72524 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 37.83112 1.360477 62 60 0 0.5 0 0 0 1 
i 13 37.83112 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 37.93701 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 38.0076 3.774039 67 60 0 0.5 0 0 0 1 
i 11 38.0076 3.613135 67 60 0 0.5 0 0 0 1 
i 13 38.0076 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 38.14877 1.360477 71 60 0 0.5 0 0 0 1 
i 13 38.14877 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 38.15293 1.038668 62 60 0 0.5 0 0 0 1 
i 10 38.25465 1.360477 74 60 0 0.5 0 0 0 1 
i 11 38.25465 1.360477 74 60 0 0.5 0 0 0 1 
i 13 38.25465 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 38.36886 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 38.36886 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 38.38859 2.969518 55 60 0 0.5 0 0 0 1 
i 11 38.47058 1.038668 71 60 0 0.5 0 0 0 1 
i 14 38.47474 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 38.58062 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 38.58062 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 38.65121 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 38.65121 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 38.78098 3.774039 57 60 0 0.5 0 0 0 1 
i 14 38.79239 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 38.8713 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 38.88687 2.64771 60 60 0 0.5 0 0 0 1 
i 13 38.89827 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 38.89827 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 38.94189 3.613135 57 60 0 0.5 0 0 0 1 
i 13 38.94189 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 39.00415 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 39.02804 2.64771 64 60 0 0.5 0 0 0 1 
i 11 39.04777 2.325902 60 60 0 0.5 0 0 0 1 
i 13 39.04777 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 39.16506 0.555956 77 60 0 0.5 0 0 0 1 
i 11 39.18895 2.325902 64 60 0 0.5 0 0 0 1 
i 13 39.18895 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 39.19311 1.038668 55 60 0 0.5 0 0 0 1 
i 10 39.20451 3.774039 69 60 0 0.5 0 0 0 1 
i 13 39.29483 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 39.3104 2.64771 72 60 0 0.5 0 0 0 1 
i 11 39.36542 3.613135 69 60 0 0.5 0 0 0 1 
i 13 39.36542 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 39.45157 2.64771 76 60 0 0.5 0 0 0 1 
i 11 39.4713 2.325902 72 60 0 0.5 0 0 0 1 
i 13 39.4713 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 39.5855 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 39.5855 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 39.5855 0.3950519 57 60 0 0.5 0 0 0 1 
i 11 39.61248 2.325902 76 60 0 0.5 0 0 0 1 
i 13 39.61248 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 39.69139 0.3950519 60 60 0 0.5 0 0 0 1 
i 15 39.69139 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 39.83256 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 39.83256 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 39.83256 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 39.93845 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 39.93845 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 39.93845 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 40.00903 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 40.00903 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 40.11492 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 40.11492 0.3950519 72 60 0 0.5 0 0 0 1 
i 15 40.11492 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 40.15853 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 40.22912 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 40.25609 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 40.25609 0.3950519 76 60 0 0.5 0 0 0 1 
i 15 40.25609 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 40.335 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 40.47618 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 40.48034 0.7168602 55 60 0 0.5 0 0 0 1 
i 13 40.58206 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 40.65265 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 40.75853 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 40.80215 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 40.87274 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 40.87274 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 40.89971 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 40.97862 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 40.97862 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 41.1198 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 41.1198 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 41.22568 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 41.22568 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 41.26513 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 41.29627 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 41.29627 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 41.37102 1.360477 62 60 0 0.5 0 0 0 1 
i 11 41.37102 1.360477 62 60 0 0.5 0 0 0 1 
i 13 41.40215 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 41.40215 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 41.42604 1.199573 59 60 0 0.5 0 0 0 1 
i 10 41.4769 1.360477 65 60 0 0.5 0 0 0 1 
i 11 41.4769 1.360477 65 60 0 0.5 0 0 0 1 
i 13 41.51635 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 41.54333 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 41.54333 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 41.58694 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 41.68866 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 41.69282 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 41.79455 1.360477 74 60 0 0.5 0 0 0 1 
i 11 41.79455 1.360477 74 60 0 0.5 0 0 0 1 
i 13 41.79871 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 41.84957 1.199573 71 60 0 0.5 0 0 0 1 
i 10 41.90043 1.360477 77 60 0 0.5 0 0 0 1 
i 11 41.90043 1.360477 77 60 0 0.5 0 0 0 1 
i 11 41.90875 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 41.93988 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 42.01047 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 42.11635 0.3950519 74 60 0 0.5 0 0 0 1 
i 1 42.15997 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 42.15997 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 42.15997 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 42.15997 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 42.22224 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 42.23056 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 42.23056 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 42.28558 1.521381 56 60 0 0.5 0 0 0 1 
i 11 42.33228 0.7168602 71 60 0 0.5 0 0 0 1 
i 13 42.33644 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 42.33644 0.3950519 62 60 0 0.5 0 0 0 1 
i 16 42.33644 0.3950519 62 60 0 0.5 0 0 0 1 
i 17 42.33644 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 42.44232 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 42.44232 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 42.44232 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 42.44648 1.360477 56 60 0 0.5 0 0 0 1 
i 13 42.5835 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 42.5835 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 42.5835 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 42.5835 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 42.65409 0.3950519 71 60 0 0.5 0 0 0 1 
i 17 42.65409 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 42.75997 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 42.75997 0.3950519 74 60 0 0.5 0 0 0 1 
i 15 42.75997 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 42.76829 0.3950519 56 60 0 0.5 0 0 0 1 
i 1 42.86585 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 42.86585 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 42.99146 1.521381 76 60 0 0.5 0 0 0 1 
i 11 43.15237 1.360477 76 60 0 0.5 0 0 0 1 
i 13 43.41191 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 43.41191 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 43.47418 0.3950519 76 60 0 0.5 0 0 0 1 
i 10 43.50223 1.360477 54 60 0 0.5 0 0 0 1 
i 10 43.6434 1.360477 58 60 0 0.5 0 0 0 1 
i 11 43.66313 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 43.80431 1.038668 58 60 0 0.5 0 0 0 1 
i 13 43.98494 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 44.11779 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 44.11779 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 44.12611 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 44.30675 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 44.31399 2.486806 77 60 0 0.5 0 0 0 1 
i 11 44.47489 2.325902 77 60 0 0.5 0 0 0 1 
i 10 44.69914 1.360477 56 60 0 0.5 0 0 0 1 
i 11 44.69914 1.360477 56 60 0 0.5 0 0 0 1 
i 13 44.69914 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 44.69914 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 44.69914 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 44.7967 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 45.34276 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 45.44032 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 45.44032 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 45.44032 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 45.75488 1.360477 54 60 0 0.5 0 0 0 1 
i 10 45.89606 1.360477 58 60 0 0.5 0 0 0 1 
i 11 45.91579 1.038668 54 60 0 0.5 0 0 0 1 
i 13 45.91579 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 45.91579 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 46.05696 1.038668 58 60 0 0.5 0 0 0 1 
i 14 46.05696 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 46.08394 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 46.49606 1.360477 75 60 0 0.5 0 0 0 1 
i 13 46.5594 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 46.60194 1.360477 78 60 0 0.5 0 0 0 1 
i 11 46.65696 1.038668 75 60 0 0.5 0 0 0 1 
i 14 46.65696 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 46.70058 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 46.76285 1.038668 78 60 0 0.5 0 0 0 1 
i 13 46.76285 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 46.76285 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 46.84592 1.521381 53 60 0 0.5 0 0 0 1 
i 11 46.84592 1.038668 53 60 0 0.5 0 0 0 1 
i 10 46.9518 1.521381 56 60 0 0.5 0 0 0 1 
i 11 46.9518 1.360477 56 60 0 0.5 0 0 0 1 
i 13 47.27361 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 47.27361 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 47.27361 0.3950519 56 60 0 0.5 0 0 0 1 
i 16 47.27361 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 47.30058 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 47.40646 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 47.69298 1.521381 77 60 0 0.5 0 0 0 1 
i 11 47.69298 1.360477 77 60 0 0.5 0 0 0 1 
i 13 47.81134 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 47.91723 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 48.01479 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 48.01479 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 48.01479 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 48.01479 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 48.16845 1.360477 54 60 0 0.5 0 0 0 1 
i 11 48.16845 1.360477 54 60 0 0.5 0 0 0 1 
i 10 48.30962 1.360477 58 60 0 0.5 0 0 0 1 
i 11 48.30962 1.360477 58 60 0 0.5 0 0 0 1 
i 14 48.49025 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 48.63143 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 48.63143 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 48.6584 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 48.90962 4.57856 75 60 0 0.5 0 0 0 1 
i 11 48.90962 4.57856 75 60 0 0.5 0 0 0 1 
i 10 49.0155 1.360477 78 60 0 0.5 0 0 0 1 
i 11 49.0155 1.360477 78 60 0 0.5 0 0 0 1 
i 13 49.13387 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 49.23143 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 49.23143 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 49.25948 2.64771 53 60 0 0.5 0 0 0 1 
i 13 49.27505 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 49.33731 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 49.36536 2.64771 56 60 0 0.5 0 0 0 1 
i 11 49.42039 2.325902 53 60 0 0.5 0 0 0 1 
i 11 49.52627 2.325902 56 60 0 0.5 0 0 0 1 
i 13 49.74219 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 49.74219 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 49.84808 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 49.84808 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 49.84808 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 49.87505 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 49.95396 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 49.98093 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 50.10654 2.64771 77 60 0 0.5 0 0 0 1 
i 11 50.26744 2.325902 77 60 0 0.5 0 0 0 1 
i 10 50.27577 1.843189 59 60 0 0.5 0 0 0 1 
i 11 50.27577 1.038668 59 60 0 0.5 0 0 0 1 
i 13 50.38581 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 50.49169 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 50.51866 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 50.51866 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 50.51866 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 50.58925 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 50.58925 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 50.69513 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 50.85604 2.004093 80 60 0 0.5 0 0 0 1 
i 13 51.02943 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 51.02943 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 51.13531 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 51.13531 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 51.16228 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 51.23287 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 51.24119 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 51.24119 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 51.33875 1.360477 80 60 0 0.5 0 0 0 1 
i 13 51.33875 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 51.563 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 51.70834 2.486806 54 60 0 0.5 0 0 0 1 
i 11 51.70834 2.325902 54 60 0 0.5 0 0 0 1 
i 13 51.70834 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 51.8059 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 51.8059 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 51.84951 2.486806 58 60 0 0.5 0 0 0 1 
i 11 51.84951 1.360477 58 60 0 0.5 0 0 0 1 
i 13 51.84951 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 51.87649 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 51.87649 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 51.98237 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 52.35195 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 52.35195 0.3950519 54 60 0 0.5 0 0 0 1 
i 17 52.35195 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 52.37893 2.486806 73 60 0 0.5 0 0 0 1 
i 11 52.37893 1.360477 73 60 0 0.5 0 0 0 1 
i 13 52.37893 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 52.44951 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 52.49313 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 52.49313 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 52.49313 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 52.49313 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 52.5554 2.486806 78 60 0 0.5 0 0 0 1 
i 11 52.5554 2.325902 78 60 0 0.5 0 0 0 1 
i 13 52.5554 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 52.99557 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 53.02254 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 53.09313 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 53.09313 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 53.09313 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 53.13675 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 53.19901 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 53.19901 0.3950519 78 60 0 0.5 0 0 0 1 
i 16 53.19901 0.3950519 78 60 0 0.5 0 0 0 1 
i 17 53.19901 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 53.45856 0.7168602 58 60 0 0.5 0 0 0 1 
i 13 53.63919 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 53.63919 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 53.66616 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 53.78036 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 53.84263 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 53.9257 1.521381 53 60 0 0.5 0 0 0 1 
i 11 53.9257 1.360477 53 60 0 0.5 0 0 0 1 
i 11 53.98797 0.7168602 73 60 0 0.5 0 0 0 1 
i 10 54.01602 3.613135 51 60 0 0.5 0 0 0 1 
i 10 54.13747 1.521381 59 60 0 0.5 0 0 0 1 
i 11 54.13747 1.360477 59 60 0 0.5 0 0 0 1 
i 13 54.17692 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 54.24751 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 54.30978 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 54.45927 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 54.48625 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 54.49873 1.038668 51 60 0 0.5 0 0 0 1 
i 14 54.62742 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 54.70217 3.774039 75 60 0 0.5 0 0 0 1 
i 11 54.70217 1.360477 75 60 0 0.5 0 0 0 1 
i 10 54.78833 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 54.87864 1.521381 80 60 0 0.5 0 0 0 1 
i 11 54.87864 1.360477 80 60 0 0.5 0 0 0 1 
i 13 54.89113 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 54.89113 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 54.89113 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 55.02398 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 55.10289 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 55.10289 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 55.15791 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 55.20045 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 55.24823 1.360477 54 60 0 0.5 0 0 0 1 
i 11 55.24823 1.360477 54 60 0 0.5 0 0 0 1 
i 10 55.38941 1.360477 58 60 0 0.5 0 0 0 1 
i 11 55.38941 1.360477 58 60 0 0.5 0 0 0 1 
i 13 55.46415 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 55.57004 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 55.6676 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 55.6676 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 55.71121 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 55.78596 1.682285 51 60 0 0.5 0 0 0 1 
i 13 55.84407 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 55.84407 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 55.84407 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 55.91882 1.360477 73 60 0 0.5 0 0 0 1 
i 11 55.91882 1.360477 73 60 0 0.5 0 0 0 1 
i 10 56.09529 1.360477 78 60 0 0.5 0 0 0 1 
i 11 56.09529 1.360477 78 60 0 0.5 0 0 0 1 
i 14 56.10777 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 56.21365 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 56.21365 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 56.23646 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 56.24063 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 56.31121 2.004093 75 60 0 0.5 0 0 0 1 
i 13 56.31121 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 56.33926 6.026697 53 60 0 0.5 0 0 0 1 
i 13 56.35483 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 56.35483 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 56.39737 1.199573 82 60 0 0.5 0 0 0 1 
i 13 56.4171 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 56.44515 1.360477 56 60 0 0.5 0 0 0 1 
i 11 56.50017 5.865793 53 60 0 0.5 0 0 0 1 
i 10 56.55103 1.360477 59 60 0 0.5 0 0 0 1 
i 13 56.55827 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 56.60605 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 56.71193 1.038668 59 60 0 0.5 0 0 0 1 
i 13 56.75139 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 56.82198 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 56.88008 0.7168602 82 60 0 0.5 0 0 0 1 
i 13 56.88424 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 56.88424 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 56.92786 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 56.95483 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 57.03374 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 57.06071 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 57.06071 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 57.18632 6.026697 77 60 0 0.5 0 0 0 1 
i 14 57.20189 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 57.24967 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 57.2922 1.360477 80 60 0 0.5 0 0 0 1 
i 11 57.34723 5.865793 77 60 0 0.5 0 0 0 1 
i 11 57.45311 1.038668 80 60 0 0.5 0 0 0 1 
i 13 57.46559 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 57.46559 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 57.46559 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 57.50089 3.774039 54 60 0 0.5 0 0 0 1 
i 11 57.50089 0.7168602 54 60 0 0.5 0 0 0 1 
i 13 57.50089 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 57.50089 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 57.59845 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 57.64206 3.774039 58 60 0 0.5 0 0 0 1 
i 11 57.64206 3.613135 58 60 0 0.5 0 0 0 1 
i 13 57.64206 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 57.64206 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 57.64206 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 57.66904 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 57.77492 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 58.06975 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 58.10921 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 58.1445 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 58.17148 5.543985 73 60 0 0.5 0 0 0 1 
i 11 58.17148 5.543985 73 60 0 0.5 0 0 0 1 
i 13 58.17148 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 58.17148 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 58.17148 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 58.23066 5.704889 61 60 0 0.5 0 0 0 1 
i 13 58.28568 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 58.31265 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 58.31265 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 58.34795 3.774039 78 60 0 0.5 0 0 0 1 
i 11 58.34795 0.7168602 78 60 0 0.5 0 0 0 1 
i 13 58.34795 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 58.34795 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 58.34795 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 58.46631 2.64771 54 60 0 0.5 0 0 0 1 
i 10 58.48912 3.774039 82 60 0 0.5 0 0 0 1 
i 11 58.48912 3.613135 82 60 0 0.5 0 0 0 1 
i 13 58.48912 0.3950519 82 60 0 0.5 0 0 0 1 
i 16 58.48912 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 58.71337 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 58.75283 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 58.75283 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 58.78812 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 58.81509 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 58.9293 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 58.9293 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 58.95627 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 58.99156 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 59.03518 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 59.13274 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 59.31337 2.64771 78 60 0 0.5 0 0 0 1 
i 11 59.35699 1.682285 61 60 0 0.5 0 0 0 1 
i 13 59.39644 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 59.43174 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 59.45871 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 59.45871 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 59.57291 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 59.59988 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 59.59988 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 59.63518 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 59.6788 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 59.77636 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 59.77636 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 60.04006 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 60.04006 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 60.04006 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 60.07535 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 60.07535 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 60.10233 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 60.21653 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 60.21653 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 60.21653 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 60.2435 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 60.2788 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 60.32241 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 60.41997 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 60.68368 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 60.71897 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 60.74594 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 60.74594 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 60.74594 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 60.86015 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 60.88712 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 60.88712 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 60.88712 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 60.92241 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 60.92241 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 60.96603 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 61.06359 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 61.06359 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 61.06359 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 61.11137 1.360477 56 60 0 0.5 0 0 0 1 
i 11 61.11137 1.360477 56 60 0 0.5 0 0 0 1 
i 10 61.21725 1.360477 59 60 0 0.5 0 0 0 1 
i 11 61.21725 1.360477 59 60 0 0.5 0 0 0 1 
i 11 61.28784 2.64771 61 60 0 0.5 0 0 0 1 
i 13 61.32729 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 61.32729 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 61.38956 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 61.43317 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 61.43317 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 61.53073 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 61.53906 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 61.53906 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 61.56603 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 61.60965 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 61.66883 1.843189 49 60 0 0.5 0 0 0 1 
i 13 61.70721 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 61.82973 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 61.95843 1.360477 80 60 0 0.5 0 0 0 1 
i 11 61.95843 1.360477 80 60 0 0.5 0 0 0 1 
i 13 61.97091 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 62.03317 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 62.03317 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 62.06123 0.8777643 51 60 0 0.5 0 0 0 1 
i 13 62.07679 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 62.15154 1.038668 49 60 0 0.5 0 0 0 1 
i 10 62.16711 0.8777643 54 60 0 0.5 0 0 0 1 
i 13 62.17435 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 62.17435 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 62.18267 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 62.22213 0.7168602 51 60 0 0.5 0 0 0 1 
i 13 62.25326 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 62.28023 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 62.28023 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 62.30828 0.8777643 58 60 0 0.5 0 0 0 1 
i 11 62.32801 0.7168602 54 60 0 0.5 0 0 0 1 
i 11 62.46919 0.7168602 58 60 0 0.5 0 0 0 1 
i 13 62.54394 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 62.54394 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 62.54394 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 62.54702 0.7168602 83 60 0 0.5 0 0 0 1 
i 13 62.64982 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 62.64982 0.3950519 54 60 0 0.5 0 0 0 1 
i 16 62.64982 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 62.67679 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 62.73181 1.521381 70 60 0 0.5 0 0 0 1 
i 13 62.791 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 62.791 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 62.791 0.3950519 58 60 0 0.5 0 0 0 1 
i 17 62.791 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 62.81797 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 62.89272 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 62.89688 0.3950519 61 60 0 0.5 0 0 0 1 
i 18 62.89688 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 62.90828 0.8777643 75 60 0 0.5 0 0 0 1 
i 13 62.92385 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 63.01417 0.8777643 78 60 0 0.5 0 0 0 1 
i 13 63.02973 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 63.06919 0.7168602 75 60 0 0.5 0 0 0 1 
i 13 63.11697 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 63.15534 1.521381 82 60 0 0.5 0 0 0 1 
i 11 63.17507 0.7168602 78 60 0 0.5 0 0 0 1 
i 18 63.21453 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 63.31625 1.038668 82 60 0 0.5 0 0 0 1 
i 13 63.32041 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 63.32041 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 63.32041 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 63.34846 4.900368 51 60 0 0.5 0 0 0 1 
i 13 63.391 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 63.391 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 63.391 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 63.49688 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 63.49688 0.3950519 78 60 0 0.5 0 0 0 1 
i 16 63.49688 0.3950519 78 60 0 0.5 0 0 0 1 
i 17 63.49688 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 63.50936 4.57856 51 60 0 0.5 0 0 0 1 
i 11 63.53633 0.7168602 70 60 0 0.5 0 0 0 1 
i 13 63.5405 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 63.63806 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 63.63806 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 63.63806 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 63.77199 4.900368 63 60 0 0.5 0 0 0 1 
i 14 63.83117 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 63.85814 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 63.93289 4.57856 63 60 0 0.5 0 0 0 1 
i 10 64.05434 4.739464 71 60 0 0.5 0 0 0 1 
i 10 64.19552 4.900368 75 60 0 0.5 0 0 0 1 
i 11 64.21524 1.038668 71 60 0 0.5 0 0 0 1 
i 13 64.2547 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 64.2547 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 64.28167 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 64.35642 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 64.47479 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 64.47787 1.360477 83 60 0 0.5 0 0 0 1 
i 13 64.53705 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 64.63877 1.038668 83 60 0 0.5 0 0 0 1 
i 14 64.67823 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 64.8547 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 64.89832 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 64.96058 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 65.00004 1.682285 75 60 0 0.5 0 0 0 1 
i 13 65.1184 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 65.1184 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 65.17651 0.555956 80 60 0 0.5 0 0 0 1 
i 11 65.17651 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 65.18067 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 65.32185 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 65.50248 2.325902 71 60 0 0.5 0 0 0 1 
i 13 65.54193 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 65.54193 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 65.54193 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 65.5689 4.900368 82 60 0 0.5 0 0 0 1 
i 11 65.5689 4.900368 82 60 0 0.5 0 0 0 1 
i 13 65.5689 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 65.76202 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 65.82429 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 65.82429 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 65.96546 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 66.18555 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 66.21252 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 66.21252 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 66.40564 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 66.40564 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 66.40872 2.969518 83 60 0 0.5 0 0 0 1 
i 13 66.4679 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 66.59351 3.452231 70 60 0 0.5 0 0 0 1 
i 13 66.60908 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 66.75442 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 66.82917 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 66.82917 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 66.85614 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 66.89143 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 66.93089 2.004093 75 60 0 0.5 0 0 0 1 
i 13 67.04925 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 67.07623 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 67.11152 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 67.21324 1.038668 83 60 0 0.5 0 0 0 1 
i 14 67.2527 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 67.39803 1.682285 70 60 0 0.5 0 0 0 1 
i 13 67.47278 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 67.49975 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 67.49975 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 67.69287 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 67.69287 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 67.69287 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 67.71984 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 67.75514 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 67.89631 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 67.94409 6.026697 49 60 0 0.5 0 0 0 1 
i 11 67.94409 6.187601 49 60 0 0.5 0 0 0 1 
i 16 67.97522 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 68.07694 0.7168602 71 60 0 0.5 0 0 0 1 
i 10 68.08527 2.64771 53 60 0 0.5 0 0 0 1 
i 11 68.08527 2.64771 53 60 0 0.5 0 0 0 1 
i 13 68.1164 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 68.1164 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 68.1164 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 68.13613 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 68.14337 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 68.17867 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 68.26174 1.360477 58 60 0 0.5 0 0 0 1 
i 13 68.2659 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 68.36346 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 68.36762 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 68.39875 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 68.39875 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 68.40708 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 68.50047 0.7168602 83 60 0 0.5 0 0 0 1 
i 10 68.52852 5.061272 61 60 0 0.5 0 0 0 1 
i 13 68.53993 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 68.53993 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 68.58355 1.038668 58 60 0 0.5 0 0 0 1 
i 13 68.58355 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 68.68943 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 68.78699 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 68.78699 0.3950519 82 60 0 0.5 0 0 0 1 
i 16 68.78699 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 68.79115 6.187601 73 60 0 0.5 0 0 0 1 
i 11 68.79115 5.543985 73 60 0 0.5 0 0 0 1 
i 16 68.82228 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 68.90952 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 68.90952 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 69.00708 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 69.01124 4.57856 61 60 0 0.5 0 0 0 1 
i 13 69.05069 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 69.05069 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 69.11296 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 69.22716 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 69.32888 0.7168602 70 60 0 0.5 0 0 0 1 
i 14 69.33304 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 69.42336 1.521381 59 60 0 0.5 0 0 0 1 
i 13 69.4306 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 69.55313 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 69.58426 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 69.65069 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 69.69431 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 69.75657 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 69.75657 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 69.79603 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 69.84689 1.521381 71 60 0 0.5 0 0 0 1 
i 13 69.90607 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 69.95693 1.199573 65 60 0 0.5 0 0 0 1 
i 13 69.97666 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 70.00779 1.360477 71 60 0 0.5 0 0 0 1 
i 13 70.07422 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 70.07422 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 70.16454 1.521381 80 60 0 0.5 0 0 0 1 
i 13 70.19675 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 70.19675 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 70.19675 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 70.22788 0.7168602 59 60 0 0.5 0 0 0 1 
i 10 70.27042 1.521381 83 60 0 0.5 0 0 0 1 
i 11 70.32544 1.360477 80 60 0 0.5 0 0 0 1 
i 13 70.3296 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 70.33793 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 70.33793 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 70.33793 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 70.38462 0.8777643 68 60 0 0.5 0 0 0 1 
i 13 70.40019 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 70.42824 2.486806 51 60 0 0.5 0 0 0 1 
i 11 70.43132 1.360477 83 60 0 0.5 0 0 0 1 
i 11 70.43965 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 70.54553 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 70.54969 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 70.54969 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 70.58915 2.325902 51 60 0 0.5 0 0 0 1 
i 13 70.62028 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 70.62028 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 70.64725 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 70.66282 4.739464 85 60 0 0.5 0 0 0 1 
i 10 70.6753 2.486806 58 60 0 0.5 0 0 0 1 
i 13 70.75313 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 70.76145 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 70.82372 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 70.8362 2.325902 58 60 0 0.5 0 0 0 1 
i 13 70.84037 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 70.85177 2.486806 63 60 0 0.5 0 0 0 1 
i 15 70.86734 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 70.91095 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 70.97322 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 70.97322 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 71.01267 1.682285 63 60 0 0.5 0 0 0 1 
i 13 71.04381 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 71.04381 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 71.04381 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 71.09883 2.486806 70 60 0 0.5 0 0 0 1 
i 11 71.14553 1.038668 85 60 0 0.5 0 0 0 1 
i 13 71.15801 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 71.25973 2.325902 70 60 0 0.5 0 0 0 1 
i 13 71.26389 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 71.29087 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 71.29087 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 71.29087 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 71.33448 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 71.39675 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 71.39675 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 71.39675 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 71.48398 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 71.48398 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 71.49955 1.360477 54 60 0 0.5 0 0 0 1 
i 10 71.52236 2.486806 82 60 0 0.5 0 0 0 1 
i 13 71.55457 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 71.55457 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 71.58154 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 71.66045 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 71.68326 2.325902 82 60 0 0.5 0 0 0 1 
i 13 71.68742 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 71.80163 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 71.80163 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 71.90751 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 71.90751 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 71.9781 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 71.98226 1.038668 54 60 0 0.5 0 0 0 1 
i 13 72.00507 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 72.11095 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 72.1276 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 72.19819 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 72.22516 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 72.22516 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 72.33104 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 72.33104 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 72.43276 2.969518 85 60 0 0.5 0 0 0 1 
i 13 72.44525 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 72.55113 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 72.62172 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 72.64869 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 72.64869 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 72.75149 1.521381 53 60 0 0.5 0 0 0 1 
i 14 72.75457 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 72.77122 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 72.77122 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 72.77122 0.3950519 49 60 0 0.5 0 0 0 1 
i 17 72.77122 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 72.82932 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 72.86877 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 72.91239 1.360477 53 60 0 0.5 0 0 0 1 
i 13 72.91239 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 72.91239 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 72.91239 0.3950519 53 60 0 0.5 0 0 0 1 
i 17 72.91239 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 72.94352 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 72.96325 1.521381 59 60 0 0.5 0 0 0 1 
i 13 72.97466 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 72.99022 0.7168602 78 60 0 0.5 0 0 0 1 
i 11 73.12416 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 73.12416 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 73.12416 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 73.12416 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 73.17502 1.521381 65 60 0 0.5 0 0 0 1 
i 13 73.19474 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 73.19474 0.3950519 61 60 0 0.5 0 0 0 1 
i 16 73.19474 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 73.2809 1.521381 68 60 0 0.5 0 0 0 1 
i 13 73.2923 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 73.33592 1.360477 65 60 0 0.5 0 0 0 1 
i 14 73.33592 0.3950519 65 60 0 0.5 0 0 0 1 
i 17 73.33592 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 73.34424 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 73.38678 0.555956 71 60 0 0.5 0 0 0 1 
i 13 73.39819 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 73.4418 1.360477 68 60 0 0.5 0 0 0 1 
i 14 73.4418 0.3950519 68 60 0 0.5 0 0 0 1 
i 17 73.4418 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 73.47294 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 73.54769 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 73.54769 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 73.54769 0.3950519 71 60 0 0.5 0 0 0 1 
i 16 73.54769 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 73.55601 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 73.61827 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 73.61827 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 73.61827 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 73.66605 1.521381 47 60 0 0.5 0 0 0 1 
i 11 73.66605 1.038668 47 60 0 0.5 0 0 0 1 
i 10 73.70443 1.521381 80 60 0 0.5 0 0 0 1 
i 13 73.76777 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 73.81031 0.555956 83 60 0 0.5 0 0 0 1 
i 11 73.86533 1.360477 80 60 0 0.5 0 0 0 1 
i 13 73.86533 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 73.86533 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 73.86533 0.3950519 80 60 0 0.5 0 0 0 1 
i 17 73.86533 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 73.96813 1.360477 51 60 0 0.5 0 0 0 1 
i 11 73.97122 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 73.97122 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 73.97122 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 73.97122 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 73.97954 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 74.0418 0.3950519 85 60 0 0.5 0 0 0 1 
i 17 74.0418 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 74.07401 6.026697 54 60 0 0.5 0 0 0 1 
i 13 74.08542 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 74.08958 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 74.12904 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 74.12904 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 74.21519 3.613135 58 60 0 0.5 0 0 0 1 
i 11 74.23492 1.038668 54 60 0 0.5 0 0 0 1 
i 13 74.23492 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 74.23492 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 74.26189 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 74.3761 3.291327 58 60 0 0.5 0 0 0 1 
i 14 74.3761 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 74.39166 1.360477 63 60 0 0.5 0 0 0 1 
i 11 74.45084 0.7168602 51 60 0 0.5 0 0 0 1 
i 13 74.50895 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 74.55257 1.038668 63 60 0 0.5 0 0 0 1 
i 13 74.55257 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 74.55257 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 74.5837 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 74.63148 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 74.63872 3.613135 70 60 0 0.5 0 0 0 1 
i 13 74.68542 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 74.7332 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 74.77265 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 74.79962 3.291327 70 60 0 0.5 0 0 0 1 
i 13 74.79962 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 74.79962 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 74.81519 1.360477 75 60 0 0.5 0 0 0 1 
i 13 74.87854 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 74.8941 0.7168602 59 60 0 0.5 0 0 0 1 
i 10 74.91799 2.486806 46 60 0 0.5 0 0 0 1 
i 11 74.91799 2.325902 46 60 0 0.5 0 0 0 1 
i 10 74.92107 6.026697 78 60 0 0.5 0 0 0 1 
i 11 74.9761 1.038668 75 60 0 0.5 0 0 0 1 
i 14 74.9761 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 75.01971 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 75.02387 2.486806 49 60 0 0.5 0 0 0 1 
i 11 75.02387 1.038668 49 60 0 0.5 0 0 0 1 
i 11 75.08198 0.7168602 78 60 0 0.5 0 0 0 1 
i 13 75.08198 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 75.16505 2.486806 53 60 0 0.5 0 0 0 1 
i 11 75.16505 1.038668 53 60 0 0.5 0 0 0 1 
i 13 75.19618 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 75.22315 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 75.23872 1.360477 87 60 0 0.5 0 0 0 1 
i 15 75.2398 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 75.34568 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 75.34568 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 75.38406 3.291327 82 60 0 0.5 0 0 0 1 
i 11 75.39962 1.038668 87 60 0 0.5 0 0 0 1 
i 13 75.39962 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 75.39962 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 75.44324 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 75.48686 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 75.48686 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 75.52215 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 75.58858 2.486806 65 60 0 0.5 0 0 0 1 
i 11 75.58858 2.325902 65 60 0 0.5 0 0 0 1 
i 13 75.61971 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 75.66333 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 75.66333 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 75.72559 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 75.84396 1.038668 54 60 0 0.5 0 0 0 1 
i 11 75.86677 1.360477 82 60 0 0.5 0 0 0 1 
i 13 75.86677 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 75.87093 2.486806 73 60 0 0.5 0 0 0 1 
i 11 75.87093 2.325902 73 60 0 0.5 0 0 0 1 
i 13 75.88342 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 75.91039 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 75.91039 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 75.91039 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 75.9893 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 76.04324 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 76.0474 3.613135 78 60 0 0.5 0 0 0 1 
i 13 76.08686 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 76.08686 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 76.08686 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 76.13047 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 76.19274 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 76.19274 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 76.29446 2.486806 85 60 0 0.5 0 0 0 1 
i 11 76.29446 2.325902 85 60 0 0.5 0 0 0 1 
i 13 76.30695 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 76.31111 1.038668 49 60 0 0.5 0 0 0 1 
i 15 76.33392 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 76.36921 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 76.36921 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 76.45228 1.038668 53 60 0 0.5 0 0 0 1 
i 10 76.49482 2.004093 77 60 0 0.5 0 0 0 1 
i 13 76.51039 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 76.52703 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 76.52703 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 76.554 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 76.61627 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 76.61627 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 76.61627 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 76.63291 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 76.73047 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 76.77409 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 76.80939 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 76.80939 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 76.83636 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 76.95056 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 76.95056 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 76.97753 1.360477 77 60 0 0.5 0 0 0 1 
i 13 76.97753 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 77.01283 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 77.05644 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 77.13119 1.682285 54 60 0 0.5 0 0 0 1 
i 13 77.154 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 77.19762 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 77.19762 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 77.20594 1.521381 47 60 0 0.5 0 0 0 1 
i 11 77.20594 1.360477 47 60 0 0.5 0 0 0 1 
i 13 77.20594 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 77.21735 0.7168602 61 60 0 0.5 0 0 0 1 
i 13 77.25989 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 77.34712 1.521381 51 60 0 0.5 0 0 0 1 
i 11 77.34712 1.360477 51 60 0 0.5 0 0 0 1 
i 13 77.34712 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 77.37409 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 77.37409 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 77.453 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 77.47581 1.038668 82 60 0 0.5 0 0 0 1 
i 13 77.47997 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 77.47997 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 77.52359 1.521381 56 60 0 0.5 0 0 0 1 
i 13 77.52359 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 77.62115 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 77.62947 1.521381 59 60 0 0.5 0 0 0 1 
i 11 77.62947 1.038668 59 60 0 0.5 0 0 0 1 
i 13 77.62947 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 77.65644 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 77.65644 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 77.77065 1.521381 63 60 0 0.5 0 0 0 1 
i 11 77.77065 1.360477 63 60 0 0.5 0 0 0 1 
i 13 77.77065 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 77.79762 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 77.8454 1.038668 56 60 0 0.5 0 0 0 1 
i 13 77.84956 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 77.84956 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 77.9035 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 77.9035 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 77.94712 1.038668 68 60 0 0.5 0 0 0 1 
i 11 77.94712 1.038668 68 60 0 0.5 0 0 0 1 
i 13 77.94712 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 77.99074 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 77.99074 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 77.99074 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 78.03744 2.325902 66 60 0 0.5 0 0 0 1 
i 10 78.053 1.521381 71 60 0 0.5 0 0 0 1 
i 11 78.053 1.360477 71 60 0 0.5 0 0 0 1 
i 13 78.053 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 78.09662 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 78.09662 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 78.09662 0.3950519 54 60 0 0.5 0 0 0 1 
i 16 78.16721 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 78.19418 1.521381 75 60 0 0.5 0 0 0 1 
i 11 78.19418 1.360477 75 60 0 0.5 0 0 0 1 
i 13 78.19418 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 78.19834 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 78.27309 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 78.27309 0.3950519 59 60 0 0.5 0 0 0 1 
i 16 78.27309 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 78.30006 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 78.37065 1.521381 80 60 0 0.5 0 0 0 1 
i 11 78.37065 1.360477 80 60 0 0.5 0 0 0 1 
i 13 78.37065 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 78.41427 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 78.41427 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 78.41427 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 78.45788 1.360477 46 60 0 0.5 0 0 0 1 
i 13 78.45788 0.3950519 46 60 0 0.5 0 0 0 1 
i 10 78.47653 1.521381 83 60 0 0.5 0 0 0 1 
i 11 78.47653 0.7168602 83 60 0 0.5 0 0 0 1 
i 16 78.52015 0.3950519 66 60 0 0.5 0 0 0 1 
i 10 78.56376 2.486806 49 60 0 0.5 0 0 0 1 
i 11 78.56376 2.325902 49 60 0 0.5 0 0 0 1 
i 13 78.56376 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 78.59074 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 78.59074 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 78.59074 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 78.61771 1.521381 87 60 0 0.5 0 0 0 1 
i 11 78.61771 1.360477 87 60 0 0.5 0 0 0 1 
i 13 78.61771 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 78.69662 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 78.70494 2.486806 53 60 0 0.5 0 0 0 1 
i 11 78.70494 2.325902 53 60 0 0.5 0 0 0 1 
i 13 78.70494 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 78.74024 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 78.77969 1.038668 46 60 0 0.5 0 0 0 1 
i 13 78.83779 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 78.83779 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 78.83779 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 78.84196 1.682285 66 60 0 0.5 0 0 0 1 
i 10 78.88141 1.360477 58 60 0 0.5 0 0 0 1 
i 11 78.88141 1.360477 58 60 0 0.5 0 0 0 1 
i 13 78.88141 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 78.94368 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 78.94368 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 78.94368 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 78.98729 2.486806 61 60 0 0.5 0 0 0 1 
i 13 78.98729 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 79.01427 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 79.01427 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 79.06204 1.038668 54 60 0 0.5 0 0 0 1 
i 14 79.1015 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 79.12015 0.3950519 83 60 0 0.5 0 0 0 1 
i 16 79.12015 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 79.12847 2.486806 65 60 0 0.5 0 0 0 1 
i 11 79.12847 2.325902 65 60 0 0.5 0 0 0 1 
i 13 79.12847 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 79.16376 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 79.20738 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 79.20738 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 79.26132 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 79.26132 0.3950519 87 60 0 0.5 0 0 0 1 
i 15 79.26132 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 79.30494 1.360477 70 60 0 0.5 0 0 0 1 
i 13 79.30494 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 79.3091 2.004093 61 60 0 0.5 0 0 0 1 
i 13 79.34856 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 79.34856 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 79.38385 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 79.41082 2.486806 73 60 0 0.5 0 0 0 1 
i 11 79.41082 2.325902 73 60 0 0.5 0 0 0 1 
i 13 79.41082 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 79.44196 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 79.52503 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 79.52503 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 79.552 2.486806 77 60 0 0.5 0 0 0 1 
i 11 79.552 2.325902 77 60 0 0.5 0 0 0 1 
i 13 79.552 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 79.58729 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 79.61951 2.64771 47 60 0 0.5 0 0 0 1 
i 11 79.62675 1.038668 70 60 0 0.5 0 0 0 1 
i 14 79.63091 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 79.72847 1.360477 82 60 0 0.5 0 0 0 1 
i 11 79.72847 1.360477 82 60 0 0.5 0 0 0 1 
i 13 79.72847 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 79.77209 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 79.77209 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 79.78041 2.325902 47 60 0 0.5 0 0 0 1 
i 13 79.78041 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 79.80738 0.3950519 66 60 0 0.5 0 0 0 1 
i 10 79.83435 2.486806 85 60 0 0.5 0 0 0 1 
i 13 79.83435 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 79.851 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 79.9091 1.038668 78 60 0 0.5 0 0 0 1 
i 10 79.93715 2.64771 56 60 0 0.5 0 0 0 1 
i 14 79.94856 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 79.99217 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 80.04303 2.64771 59 60 0 0.5 0 0 0 1 
i 13 80.05444 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 80.05444 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 80.09806 1.360477 56 60 0 0.5 0 0 0 1 
i 13 80.09806 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 80.15616 2.004093 85 60 0 0.5 0 0 0 1 
i 13 80.19562 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 80.19562 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 80.20394 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 80.23091 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 80.27453 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 80.36068 2.64771 68 60 0 0.5 0 0 0 1 
i 13 80.37209 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 80.37209 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 80.4157 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 80.42403 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 80.42403 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 80.46656 2.64771 71 60 0 0.5 0 0 0 1 
i 14 80.47797 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 80.49461 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 80.49461 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 80.49461 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 80.52159 2.325902 68 60 0 0.5 0 0 0 1 
i 13 80.52159 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 80.52575 2.004093 59 60 0 0.5 0 0 0 1 
i 11 80.62747 2.325902 71 60 0 0.5 0 0 0 1 
i 13 80.62747 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 80.63579 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 80.63579 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 80.63579 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 80.69806 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 80.74167 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 80.74167 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 80.74167 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 80.78421 2.64771 80 60 0 0.5 0 0 0 1 
i 13 80.83923 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 80.84756 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 80.84756 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 80.88701 2.64771 51 60 0 0.5 0 0 0 1 
i 11 80.88701 2.64771 51 60 0 0.5 0 0 0 1 
i 10 80.89009 2.64771 83 60 0 0.5 0 0 0 1 
i 13 80.91814 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 80.91814 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 80.94512 2.325902 80 60 0 0.5 0 0 0 1 
i 13 80.94512 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 80.99289 2.64771 54 60 0 0.5 0 0 0 1 
i 11 80.99289 2.64771 54 60 0 0.5 0 0 0 1 
i 11 81.051 2.325902 83 60 0 0.5 0 0 0 1 
i 13 81.051 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 81.05932 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 81.05932 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 81.05932 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 81.06764 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 81.12159 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 81.1652 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 81.1652 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 81.1652 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 81.20882 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 81.27108 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 81.27108 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 81.28357 0.3950519 44 60 0 0.5 0 0 0 1 
i 10 81.31054 2.64771 63 60 0 0.5 0 0 0 1 
i 11 81.31054 2.64771 63 60 0 0.5 0 0 0 1 
i 13 81.3147 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 81.34167 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 81.34167 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 81.34167 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 81.38529 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 81.41642 2.64771 66 60 0 0.5 0 0 0 1 
i 11 81.41642 2.64771 66 60 0 0.5 0 0 0 1 
i 10 81.44447 0.7168602 44 60 0 0.5 0 0 0 1 
i 13 81.48285 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 81.48285 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 81.48285 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 81.49117 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 81.58873 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 81.58873 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 81.58873 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 81.63235 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 81.69461 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 81.69461 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 81.69461 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 81.7071 0.7168602 56 60 0 0.5 0 0 0 1 
i 13 81.71126 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 81.71126 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 81.73407 2.64771 75 60 0 0.5 0 0 0 1 
i 11 81.73407 2.64771 75 60 0 0.5 0 0 0 1 
i 13 81.73823 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 81.7652 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 81.7652 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 81.80882 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 81.83995 2.64771 78 60 0 0.5 0 0 0 1 
i 11 81.83995 2.64771 78 60 0 0.5 0 0 0 1 
i 13 81.85244 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 81.85244 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 81.9147 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 81.95832 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 81.95832 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 81.99777 2.486806 46 60 0 0.5 0 0 0 1 
i 11 81.99777 2.325902 46 60 0 0.5 0 0 0 1 
i 14 82.02891 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 82.05588 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 82.10366 1.360477 49 60 0 0.5 0 0 0 1 
i 11 82.10366 1.360477 49 60 0 0.5 0 0 0 1 
i 13 82.13479 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 82.13479 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 82.1576 3.774039 87 60 0 0.5 0 0 0 1 
i 11 82.1576 1.682285 87 60 0 0.5 0 0 0 1 
i 13 82.16176 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 82.23235 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 82.27597 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 82.27597 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 82.31958 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 82.33823 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 82.38185 0.3950519 66 60 0 0.5 0 0 0 1 
i 14 82.38185 0.3950519 66 60 0 0.5 0 0 0 1 
i 10 82.4213 1.360477 58 60 0 0.5 0 0 0 1 
i 11 82.4213 1.360477 58 60 0 0.5 0 0 0 1 
i 13 82.42546 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 82.45244 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 82.45244 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 82.47941 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 82.49605 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 82.52719 1.360477 61 60 0 0.5 0 0 0 1 
i 11 82.52719 1.360477 61 60 0 0.5 0 0 0 1 
i 13 82.55832 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 82.55832 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 82.60193 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 82.69949 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 82.69949 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 82.74311 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 82.80538 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 82.80538 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 82.84483 1.360477 70 60 0 0.5 0 0 0 1 
i 11 82.84483 1.360477 70 60 0 0.5 0 0 0 1 
i 13 82.84899 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 82.87597 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 82.87597 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 82.91958 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 82.95071 1.360477 73 60 0 0.5 0 0 0 1 
i 11 82.95071 1.360477 73 60 0 0.5 0 0 0 1 
i 2 82.9632 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 82.9632 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 82.9632 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 82.98185 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 82.98185 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 83.02546 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 83.06908 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 83.06908 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 83.06908 0.3950519 49 60 0 0.5 0 0 0 1 
i 16 83.06908 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 83.12302 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 83.12302 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 83.13967 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 83.13967 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 83.13967 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 83.16664 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 83.24555 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 83.24555 0.3950519 54 60 0 0.5 0 0 0 1 
i 16 83.24555 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 83.26836 1.360477 82 60 0 0.5 0 0 0 1 
i 11 83.26836 1.360477 82 60 0 0.5 0 0 0 1 
i 13 83.27252 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 83.34311 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 83.37424 1.360477 85 60 0 0.5 0 0 0 1 
i 11 83.37424 1.360477 85 60 0 0.5 0 0 0 1 
i 13 83.38673 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 83.38673 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 83.38673 0.3950519 58 60 0 0.5 0 0 0 1 
i 18 83.38673 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 83.44899 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 83.49261 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 83.49261 0.3950519 61 60 0 0.5 0 0 0 1 
i 17 83.49261 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 83.5632 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 83.5632 0.3950519 63 60 0 0.5 0 0 0 1 
i 16 83.5632 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 83.59017 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 83.60682 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 83.66908 0.3950519 66 60 0 0.5 0 0 0 1 
i 14 83.66908 0.3950519 66 60 0 0.5 0 0 0 1 
i 15 83.66908 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 83.69605 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 83.76664 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 83.81026 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 83.81026 0.3950519 70 60 0 0.5 0 0 0 1 
i 16 83.81026 0.3950519 70 60 0 0.5 0 0 0 1 
i 17 83.81026 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 83.91614 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 83.91614 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 83.91614 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 83.98673 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 83.98673 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 83.98673 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 84.08845 1.682285 87 60 0 0.5 0 0 0 1 
i 13 84.09261 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 84.09261 0.3950519 78 60 0 0.5 0 0 0 1 
i 16 84.09261 0.3950519 78 60 0 0.5 0 0 0 1 
i 18 84.09261 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 84.23379 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 84.23379 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 84.23379 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 84.28573 3.774039 47 60 0 0.5 0 0 0 1 
i 11 84.28573 3.613135 47 60 0 0.5 0 0 0 1 
i 13 84.28573 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 84.28573 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 84.33967 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 84.33967 0.3950519 85 60 0 0.5 0 0 0 1 
i 16 84.33967 0.3950519 85 60 0 0.5 0 0 0 1 
i 2 84.41026 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 84.92934 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 85.05387 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 85.10997 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 85.27088 2.64771 43 60 0 0.5 0 0 0 1 
i 13 85.57296 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 85.57296 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 85.57296 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 85.73278 3.774039 88 60 0 0.5 0 0 0 1 
i 11 85.73278 3.613135 88 60 0 0.5 0 0 0 1 
i 13 85.73278 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 85.73278 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 85.75359 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 86.0754 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 86.21658 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 86.3764 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 86.39721 1.360477 43 60 0 0.5 0 0 0 1 
i 14 86.71902 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 86.86019 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 86.86019 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 87.02002 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 87.02002 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 87.02002 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 87.36263 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 87.50381 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 87.66363 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 87.75503 1.521381 45 60 0 0.5 0 0 0 1 
i 11 87.75503 1.360477 45 60 0 0.5 0 0 0 1 
i 13 88.07684 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 88.07684 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 88.07684 0.3950519 45 60 0 0.5 0 0 0 1 
i 16 88.07684 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 88.30725 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 88.30725 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 88.72045 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 88.95087 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 88.95195 2.64771 47 60 0 0.5 0 0 0 1 
i 10 88.97167 2.486806 43 60 0 0.5 0 0 0 1 
i 11 88.97167 2.325902 43 60 0 0.5 0 0 0 1 
i 11 89.11285 2.325902 47 60 0 0.5 0 0 0 1 
i 10 89.20209 1.521381 86 60 0 0.5 0 0 0 1 
i 11 89.20209 1.038668 86 60 0 0.5 0 0 0 1 
i 13 89.29348 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 89.29348 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 89.30797 1.521381 89 60 0 0.5 0 0 0 1 
i 11 89.30797 1.360477 89 60 0 0.5 0 0 0 1 
i 14 89.43466 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 89.5239 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 89.5239 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 89.5239 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 89.62978 0.3950519 89 60 0 0.5 0 0 0 1 
i 16 89.62978 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 89.9371 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 90.07828 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 90.16751 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 90.2734 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 90.55991 1.360477 88 60 0 0.5 0 0 0 1 
i 11 90.55991 1.360477 88 60 0 0.5 0 0 0 1 
i 10 90.57964 1.199573 84 60 0 0.5 0 0 0 1 
i 13 90.58072 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 90.58072 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 90.58072 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 90.72189 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 90.72189 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 90.74054 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 90.88172 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 90.88172 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 91.06235 0.7168602 84 60 0 0.5 0 0 0 1 
i 10 91.29492 1.360477 45 60 0 0.5 0 0 0 1 
i 11 91.29492 1.360477 45 60 0 0.5 0 0 0 1 
i 13 91.29492 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 91.52533 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 91.61565 1.360477 86 60 0 0.5 0 0 0 1 
i 10 91.72153 2.486806 89 60 0 0.5 0 0 0 1 
i 11 91.77655 1.038668 86 60 0 0.5 0 0 0 1 
i 11 91.88244 2.325902 89 60 0 0.5 0 0 0 1 
i 13 91.93854 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 91.93854 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 92.09836 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 92.09836 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 92.20424 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 92.20424 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 92.20424 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 92.35066 1.360477 43 60 0 0.5 0 0 0 1 
i 10 92.49184 1.199573 47 60 0 0.5 0 0 0 1 
i 11 92.51157 1.360477 43 60 0 0.5 0 0 0 1 
i 13 92.51157 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 92.65274 1.038668 47 60 0 0.5 0 0 0 1 
i 13 92.65274 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 92.67139 1.360477 84 60 0 0.5 0 0 0 1 
i 11 92.67139 1.360477 84 60 0 0.5 0 0 0 1 
i 13 92.67139 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 92.81257 2.325902 88 60 0 0.5 0 0 0 1 
i 11 92.81257 2.325902 88 60 0 0.5 0 0 0 1 
i 13 92.81257 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 92.84786 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 92.91953 1.199573 50 60 0 0.5 0 0 0 1 
i 13 93.15518 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 93.15518 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 93.15518 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 93.29636 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 93.29636 0.3950519 47 60 0 0.5 0 0 0 1 
i 16 93.29636 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 93.31501 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 93.31501 0.3950519 84 60 0 0.5 0 0 0 1 
i 17 93.40224 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 93.45618 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 93.45618 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 93.49148 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 93.49148 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 93.56731 1.360477 41 60 0 0.5 0 0 0 1 
i 11 93.72405 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 93.72821 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 93.81436 2.486806 48 60 0 0.5 0 0 0 1 
i 10 93.86831 1.521381 86 60 0 0.5 0 0 0 1 
i 13 93.86939 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 93.97527 0.7168602 48 60 0 0.5 0 0 0 1 
i 11 94.02921 1.360477 86 60 0 0.5 0 0 0 1 
i 13 94.02921 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 94.03029 2.164998 45 60 0 0.5 0 0 0 1 
i 11 94.05002 0.7168602 41 60 0 0.5 0 0 0 1 
i 13 94.0998 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 94.1912 1.038668 45 60 0 0.5 0 0 0 1 
i 13 94.20568 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 94.37183 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 94.513 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 94.52749 0.8777643 91 60 0 0.5 0 0 0 1 
i 11 94.52749 1.038668 91 60 0 0.5 0 0 0 1 
i 13 94.61889 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 94.61889 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 94.67283 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 94.67283 0.3950519 86 60 0 0.5 0 0 0 1 
i 16 94.67283 0.3950519 86 60 0 0.5 0 0 0 1 
i 17 94.67283 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 94.74342 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 94.74342 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 94.74342 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 94.76422 2.64771 43 60 0 0.5 0 0 0 1 
i 11 94.76422 2.64771 43 60 0 0.5 0 0 0 1 
i 11 94.94069 1.360477 48 60 0 0.5 0 0 0 1 
i 10 95.08495 2.486806 84 60 0 0.5 0 0 0 1 
i 13 95.08603 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 95.15662 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 95.24586 2.325902 84 60 0 0.5 0 0 0 1 
i 13 95.24586 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 95.26142 1.360477 89 60 0 0.5 0 0 0 1 
i 13 95.2625 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 95.42233 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 95.47843 0.7168602 45 60 0 0.5 0 0 0 1 
i 13 95.72965 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 95.72965 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 95.74414 0.7168602 89 60 0 0.5 0 0 0 1 
i 15 95.80024 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 95.81996 2.64771 41 60 0 0.5 0 0 0 1 
i 13 95.88947 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 95.88947 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 95.90612 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 95.90612 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 95.98087 2.325902 41 60 0 0.5 0 0 0 1 
i 10 96.03173 1.521381 47 60 0 0.5 0 0 0 1 
i 14 96.06594 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 96.13761 1.521381 50 60 0 0.5 0 0 0 1 
i 11 96.19263 1.360477 47 60 0 0.5 0 0 0 1 
i 11 96.29852 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 96.30268 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 96.35246 1.360477 88 60 0 0.5 0 0 0 1 
i 11 96.35246 1.038668 88 60 0 0.5 0 0 0 1 
i 13 96.37326 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 96.45834 1.360477 91 60 0 0.5 0 0 0 1 
i 11 96.45834 1.360477 91 60 0 0.5 0 0 0 1 
i 13 96.51444 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 96.53309 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 96.62032 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 96.78015 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 96.94213 0.7168602 50 60 0 0.5 0 0 0 1 
i 13 96.94629 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 96.94629 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 97.01688 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 97.01688 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 97.15806 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 97.15806 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 97.17671 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 97.17671 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 97.17671 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 97.24837 3.774039 45 60 0 0.5 0 0 0 1 
i 14 97.26394 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 97.31788 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 97.31788 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 97.35426 2.486806 48 60 0 0.5 0 0 0 1 
i 10 97.4082 1.521381 86 60 0 0.5 0 0 0 1 
i 11 97.40928 1.682285 45 60 0 0.5 0 0 0 1 
i 13 97.42377 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 97.42377 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 97.51408 2.64771 89 60 0 0.5 0 0 0 1 
i 11 97.51516 2.325902 48 60 0 0.5 0 0 0 1 
i 11 97.5691 1.360477 86 60 0 0.5 0 0 0 1 
i 13 97.58991 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 97.67499 2.325902 89 60 0 0.5 0 0 0 1 
i 13 97.73109 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 97.83697 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 97.89091 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 97.99679 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 98.06738 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 98.19823 1.360477 40 60 0 0.5 0 0 0 1 
i 11 98.19823 1.360477 40 60 0 0.5 0 0 0 1 
i 16 98.19823 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 98.26774 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 98.30411 1.360477 43 60 0 0.5 0 0 0 1 
i 11 98.30411 1.360477 43 60 0 0.5 0 0 0 1 
i 13 98.30411 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 98.30411 0.3950519 43 60 0 0.5 0 0 0 1 
i 16 98.30411 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 98.3747 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 98.3747 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 98.38919 0.7168602 91 60 0 0.5 0 0 0 1 
i 11 98.38919 0.7168602 91 60 0 0.5 0 0 0 1 
i 14 98.42865 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 98.48059 0.3950519 48 60 0 0.5 0 0 0 1 
i 15 98.48059 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 98.48059 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 98.51896 2.486806 81 60 0 0.5 0 0 0 1 
i 13 98.53453 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 98.53453 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 98.62484 1.521381 84 60 0 0.5 0 0 0 1 
i 13 98.64041 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 98.64041 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 98.67987 1.038668 81 60 0 0.5 0 0 0 1 
i 11 98.78575 1.360477 84 60 0 0.5 0 0 0 1 
i 13 98.84185 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 98.94249 1.360477 93 60 0 0.5 0 0 0 1 
i 13 98.94773 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 99.01724 1.038668 86 60 0 0.5 0 0 0 1 
i 13 99.01832 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 99.1034 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 99.10756 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 99.1242 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 99.17815 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 99.28403 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 99.34013 1.682285 45 60 0 0.5 0 0 0 1 
i 10 99.35986 1.521381 41 60 0 0.5 0 0 0 1 
i 13 99.4252 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 99.49995 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 99.52076 1.360477 41 60 0 0.5 0 0 0 1 
i 13 99.52076 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 99.52076 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 99.57162 2.64771 47 60 0 0.5 0 0 0 1 
i 13 99.64529 0.3950519 81 60 0 0.5 0 0 0 1 
i 16 99.64529 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 99.66194 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 99.66194 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 99.6775 1.521381 50 60 0 0.5 0 0 0 1 
i 14 99.73252 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 99.74701 0.3950519 93 60 0 0.5 0 0 0 1 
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
i 11 100.0543 2.004093 47 60 0 0.5 0 0 0 1 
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
i 10 100.8422 2.64771 83 60 0 0.5 0 0 0 1 
i 11 100.8786 1.038668 43 60 0 0.5 0 0 0 1 
i 13 100.8786 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 100.8786 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 100.8786 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 100.8941 3.130422 48 60 0 0.5 0 0 0 1 
i 10 100.9481 1.521381 86 60 0 0.5 0 0 0 1 
i 11 101.0031 2.325902 83 60 0 0.5 0 0 0 1 
i 13 101.0031 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 101.0031 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 101.0198 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 101.0198 0.3950519 47 60 0 0.5 0 0 0 1 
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
i 13 101.6467 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 101.6634 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 101.6987 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 101.7526 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 101.7734 2.64771 41 60 0 0.5 0 0 0 1 
i 11 101.7734 2.64771 41 60 0 0.5 0 0 0 1 
i 13 101.8585 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 101.9146 2.004093 45 60 0 0.5 0 0 0 1 
i 11 101.9146 2.004093 45 60 0 0.5 0 0 0 1 
i 13 101.9997 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 102.0205 2.004093 48 60 0 0.5 0 0 0 1 
i 11 102.0911 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 102.0952 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 102.0952 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 102.1647 3.130422 84 60 0 0.5 0 0 0 1 
i 13 102.2364 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 102.2364 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 102.252 2.486806 50 60 0 0.5 0 0 0 1 
i 13 102.2903 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 102.2903 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 102.2903 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 102.3059 1.360477 88 60 0 0.5 0 0 0 1 
i 11 102.3256 2.969518 84 60 0 0.5 0 0 0 1 
i 13 102.3256 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 102.3256 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 102.3423 0.3950519 48 60 0 0.5 0 0 0 1 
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
i 11 102.7347 1.682285 50 60 0 0.5 0 0 0 1 
i 13 102.7388 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 102.88 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 102.934 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 102.9693 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 102.9859 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 103.0565 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 103.1104 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 103.1852 2.64771 81 60 0 0.5 0 0 0 1 
i 11 103.1852 2.325902 81 60 0 0.5 0 0 0 1 
i 13 103.2163 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 103.3617 2.004093 86 60 0 0.5 0 0 0 1 
i 11 103.3617 2.004093 86 60 0 0.5 0 0 0 1 
i 13 103.3825 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 103.3825 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 103.3825 0.3950519 41 60 0 0.5 0 0 0 1 
i 18 103.3825 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 103.4675 2.004093 89 60 0 0.5 0 0 0 1 
i 11 103.4675 2.004093 89 60 0 0.5 0 0 0 1 
i 13 103.507 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 103.507 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 103.5236 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 103.5236 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 103.5236 0.3950519 45 60 0 0.5 0 0 0 1 
i 17 103.5236 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 103.6087 2.64771 93 60 0 0.5 0 0 0 1 
i 11 103.6087 2.64771 93 60 0 0.5 0 0 0 1 
i 13 103.6129 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 103.6129 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 103.6295 0.3950519 48 60 0 0.5 0 0 0 1 
i 15 103.6295 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 103.6295 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 103.6835 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 103.6835 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 103.7001 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 103.7001 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 103.7893 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 103.7893 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 103.9305 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 104.0261 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 104.1506 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 104.1517 1.360477 40 60 0 0.5 0 0 0 1 
i 13 104.2565 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 104.3126 1.038668 40 60 0 0.5 0 0 0 1 
i 13 104.3271 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 104.3437 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 104.433 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 104.5741 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 104.5752 1.360477 52 60 0 0.5 0 0 0 1 
i 13 104.6344 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 104.6344 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 104.7361 1.038668 52 60 0 0.5 0 0 0 1 
i 13 104.7942 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 104.7942 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 104.7942 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 104.9001 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 104.9001 0.3950519 84 60 0 0.5 0 0 0 1 
i 16 104.9001 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 104.9707 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 104.9707 0.3950519 86 60 0 0.5 0 0 0 1 
i 17 104.9707 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 105.0579 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 105.0766 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 105.0766 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 105.0766 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 105.2074 1.360477 38 60 0 0.5 0 0 0 1 
i 13 105.2074 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 105.2178 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 105.2178 0.3950519 93 60 0 0.5 0 0 0 1 
i 18 105.2178 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 105.3133 1.199573 41 60 0 0.5 0 0 0 1 
i 11 105.3133 1.360477 41 60 0 0.5 0 0 0 1 
i 13 105.3133 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 105.4378 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 105.5292 1.038668 38 60 0 0.5 0 0 0 1 
i 10 105.631 1.360477 50 60 0 0.5 0 0 0 1 
i 11 105.631 1.360477 50 60 0 0.5 0 0 0 1 
i 13 105.631 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 105.6693 1.360477 83 60 0 0.5 0 0 0 1 
i 11 105.8302 1.038668 83 60 0 0.5 0 0 0 1 
i 15 105.851 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 105.8614 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 105.9517 1.360477 91 60 0 0.5 0 0 0 1 
i 13 105.9569 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 105.9569 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 106.1126 1.038668 91 60 0 0.5 0 0 0 1 
i 14 106.152 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 106.2538 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 106.2746 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 106.2746 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 106.4043 1.360477 40 60 0 0.5 0 0 0 1 
i 10 106.4147 1.038668 95 60 0 0.5 0 0 0 1 
i 13 106.4344 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 106.4344 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 106.5652 1.038668 40 60 0 0.5 0 0 0 1 
i 13 106.5652 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 106.6867 1.360477 48 60 0 0.5 0 0 0 1 
i 10 106.7251 2.486806 81 60 0 0.5 0 0 0 1 
i 11 106.7251 2.325902 81 60 0 0.5 0 0 0 1 
i 13 106.7251 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 106.8279 1.360477 52 60 0 0.5 0 0 0 1 
i 13 106.8476 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 106.8974 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 106.9888 1.038668 52 60 0 0.5 0 0 0 1 
i 13 106.9888 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 107.1486 2.486806 93 60 0 0.5 0 0 0 1 
i 11 107.1486 2.325902 93 60 0 0.5 0 0 0 1 
i 13 107.1486 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 107.1694 0.7168602 48 60 0 0.5 0 0 0 1 
i 13 107.2089 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 107.2089 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 107.3687 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 107.3687 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 107.4601 5.061272 38 60 0 0.5 0 0 0 1 
i 11 107.4601 1.682285 38 60 0 0.5 0 0 0 1 
i 10 107.566 3.774039 41 60 0 0.5 0 0 0 1 
i 11 107.566 3.613135 41 60 0 0.5 0 0 0 1 
i 10 107.6002 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 107.6324 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 107.6324 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 107.7819 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 107.7922 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 107.7922 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 107.7922 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 107.8836 5.061272 50 60 0 0.5 0 0 0 1 
i 11 107.8836 1.360477 50 60 0 0.5 0 0 0 1 
i 13 107.8878 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 108.0123 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 108.2043 2.64771 91 60 0 0.5 0 0 0 1 
i 13 108.2054 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 108.3652 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 108.4255 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 108.4255 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 108.4358 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 108.5314 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 108.5314 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 108.5314 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 108.6559 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 108.6559 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 108.6871 2.004093 91 60 0 0.5 0 0 0 1 
i 10 108.794 2.969518 53 60 0 0.5 0 0 0 1 
i 13 108.849 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 108.849 0.3950519 50 60 0 0.5 0 0 0 1 
i 16 108.849 0.3950519 50 60 0 0.5 0 0 0 1 
i 16 108.9549 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 109.0089 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 109.0483 1.521381 83 60 0 0.5 0 0 0 1 
i 11 109.0483 1.360477 83 60 0 0.5 0 0 0 1 
i 13 109.0691 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 109.0795 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 109.0795 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 109.1003 2.486806 48 60 0 0.5 0 0 0 1 
i 11 109.1003 2.325902 48 60 0 0.5 0 0 0 1 
i 13 109.175 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 109.2767 1.038668 53 60 0 0.5 0 0 0 1 
i 13 109.3701 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 109.3909 2.969518 38 60 0 0.5 0 0 0 1 
i 13 109.4221 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 109.4718 1.521381 95 60 0 0.5 0 0 0 1 
i 11 109.4718 1.360477 95 60 0 0.5 0 0 0 1 
i 13 109.4927 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 109.6525 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 109.7127 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 109.7937 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 109.8145 1.038668 50 60 0 0.5 0 0 0 1 
i 13 109.8186 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 109.8186 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 109.8726 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 110.0137 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 110.0137 0.3950519 83 60 0 0.5 0 0 0 1 
i 16 110.0137 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 110.0657 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 110.0657 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 110.2422 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 110.2422 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 110.265 2.486806 81 60 0 0.5 0 0 0 1 
i 11 110.265 2.325902 81 60 0 0.5 0 0 0 1 
i 13 110.2961 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 110.2961 0.3950519 91 60 0 0.5 0 0 0 1 
i 16 110.2961 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 110.3564 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 110.4373 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 110.4373 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 110.4622 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 110.564 1.038668 53 60 0 0.5 0 0 0 1 
i 13 110.5868 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 110.6885 2.486806 93 60 0 0.5 0 0 0 1 
i 11 110.6885 2.325902 93 60 0 0.5 0 0 0 1 
i 13 110.7093 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 110.7799 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 110.8858 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 111 0.3950519 38 60 0 0.5 0 0 0 1 
i 15 111 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 111.0103 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 111.0706 2.969518 40 60 0 0.5 0 0 0 1 
i 11 111.0706 0.7168602 40 60 0 0.5 0 0 0 1 
i 13 111.0706 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 111.0706 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 111.1017 1.682285 50 60 0 0.5 0 0 0 1 
i 11 111.1764 1.360477 43 60 0 0.5 0 0 0 1 
i 15 111.1764 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 111.2304 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 111.2304 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 111.3374 1.360477 43 60 0 0.5 0 0 0 1 
i 13 111.4235 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 111.4235 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 111.4235 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 111.4941 9.727493 52 60 0 0.5 0 0 0 1 
i 11 111.4941 0.7168602 52 60 0 0.5 0 0 0 1 
i 13 111.4941 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 111.4941 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 111.6436 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 111.6539 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 111.6539 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 111.7142 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 111.819 1.038668 84 60 0 0.5 0 0 0 1 
i 13 111.8201 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 111.874 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 111.9799 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 112.036 2.004093 40 60 0 0.5 0 0 0 1 
i 13 112.0671 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 112.1377 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 112.2975 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 112.3017 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 112.3173 0.7168602 89 60 0 0.5 0 0 0 1 
i 13 112.3578 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 112.3578 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 112.3775 1.199573 36 60 0 0.5 0 0 0 1 
i 10 112.3931 1.360477 41 60 0 0.5 0 0 0 1 
i 11 112.3931 1.360477 41 60 0 0.5 0 0 0 1 
i 13 112.3931 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 112.3931 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 112.447 1.521381 79 60 0 0.5 0 0 0 1 
i 11 112.447 0.7168602 79 60 0 0.5 0 0 0 1 
i 13 112.447 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 112.447 0.3950519 79 60 0 0.5 0 0 0 1 
i 11 112.4595 4.900368 52 60 0 0.5 0 0 0 1 
i 11 112.5384 0.3950519 36 60 0 0.5 0 0 0 1 
i 10 112.5882 1.521381 83 60 0 0.5 0 0 0 1 
i 11 112.5882 1.360477 83 60 0 0.5 0 0 0 1 
i 13 112.5882 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 112.5882 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 112.5882 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 112.6402 1.360477 48 60 0 0.5 0 0 0 1 
i 11 112.6402 1.360477 48 60 0 0.5 0 0 0 1 
i 14 112.6402 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 112.6941 1.521381 86 60 0 0.5 0 0 0 1 
i 11 112.6941 0.7168602 86 60 0 0.5 0 0 0 1 
i 13 112.7813 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 112.7813 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 112.8166 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 112.8602 0.3950519 36 60 0 0.5 0 0 0 1 
i 10 112.8706 1.521381 91 60 0 0.5 0 0 0 1 
i 11 112.8706 1.360477 91 60 0 0.5 0 0 0 1 
i 13 112.8706 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 112.8706 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 112.8706 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 112.9775 1.038668 53 60 0 0.5 0 0 0 1 
i 13 113.0014 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 113.0117 1.521381 95 60 0 0.5 0 0 0 1 
i 11 113.0117 1.360477 95 60 0 0.5 0 0 0 1 
i 13 113.0117 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 113.0117 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 113.0367 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 113.0907 0.3950519 79 60 0 0.5 0 0 0 1 
i 11 113.1384 1.038668 53 60 0 0.5 0 0 0 1 
i 11 113.182 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 113.2318 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 113.2838 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 113.3377 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 113.4125 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 113.4135 2.64771 38 60 0 0.5 0 0 0 1 
i 13 113.4249 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 113.5142 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 113.5744 2.325902 38 60 0 0.5 0 0 0 1 
i 13 113.5744 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 113.5744 0.3950519 38 60 0 0.5 0 0 0 1 
i 17 113.5744 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 113.59 2.64771 43 60 0 0.5 0 0 0 1 
i 13 113.645 0.3950519 40 60 0 0.5 0 0 0 1 
i 15 113.645 0.3950519 40 60 0 0.5 0 0 0 1 
i 16 113.645 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 113.6554 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 113.6595 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 113.7509 0.7168602 43 60 0 0.5 0 0 0 1 
i 13 113.7509 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 113.7509 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 113.8049 1.360477 81 60 0 0.5 0 0 0 1 
i 11 113.8049 1.360477 81 60 0 0.5 0 0 0 1 
i 13 113.8049 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 113.8049 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 113.8371 2.64771 50 60 0 0.5 0 0 0 1 
i 10 113.9107 1.360477 84 60 0 0.5 0 0 0 1 
i 11 113.9107 1.360477 84 60 0 0.5 0 0 0 1 
i 14 113.9107 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 113.998 1.360477 50 60 0 0.5 0 0 0 1 
i 13 113.998 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 113.998 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 113.998 0.3950519 50 60 0 0.5 0 0 0 1 
i 17 113.998 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 114.0686 0.3950519 52 60 0 0.5 0 0 0 1 
i 15 114.0686 0.3950519 52 60 0 0.5 0 0 0 1 
i 17 114.0686 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 114.0872 1.360477 89 60 0 0.5 0 0 0 1 
i 13 114.0872 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 114.0872 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 114.2181 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 114.2284 1.360477 93 60 0 0.5 0 0 0 1 
i 11 114.2284 1.360477 93 60 0 0.5 0 0 0 1 
i 13 114.2284 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 114.2284 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 114.3945 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 114.409 1.038668 89 60 0 0.5 0 0 0 1 
i 13 114.4485 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 114.5357 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 114.5544 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 114.7122 0.3950519 52 60 0 0.5 0 0 0 1 
i 11 114.7163 1.360477 43 60 0 0.5 0 0 0 1 
i 13 114.7308 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 114.8575 1.521381 47 60 0 0.5 0 0 0 1 
i 11 114.8575 1.038668 47 60 0 0.5 0 0 0 1 
i 10 114.8606 2.64771 79 60 0 0.5 0 0 0 1 
i 13 114.8617 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 114.8617 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 114.872 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 115.0018 0.555956 83 60 0 0.5 0 0 0 1 
i 11 115.0215 2.325902 79 60 0 0.5 0 0 0 1 
i 13 115.0215 0.3950519 79 60 0 0.5 0 0 0 1 
i 15 115.0215 0.3950519 79 60 0 0.5 0 0 0 1 
i 17 115.0215 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 115.0381 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 115.1077 2.64771 86 60 0 0.5 0 0 0 1 
i 11 115.1627 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 115.1627 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 115.1627 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 115.1627 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 115.2686 2.325902 86 60 0 0.5 0 0 0 1 
i 13 115.2686 0.3950519 86 60 0 0.5 0 0 0 1 
i 17 115.2686 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 115.2841 2.64771 91 60 0 0.5 0 0 0 1 
i 13 115.2852 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 115.2852 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 115.3558 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 115.3558 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 115.4253 2.64771 95 60 0 0.5 0 0 0 1 
i 11 115.445 0.7168602 91 60 0 0.5 0 0 0 1 
i 13 115.445 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 115.445 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 115.445 0.3950519 91 60 0 0.5 0 0 0 1 
i 16 115.445 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 115.5053 0.3950519 38 60 0 0.5 0 0 0 1 
i 11 115.5862 2.325902 95 60 0 0.5 0 0 0 1 
i 13 115.5862 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 115.5862 0.3950519 95 60 0 0.5 0 0 0 1 
i 17 115.5862 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 115.607 0.7168602 50 60 0 0.5 0 0 0 1 
i 13 115.6651 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 115.6818 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 115.7565 4.900368 36 60 0 0.5 0 0 0 1 
i 11 115.7565 1.038668 36 60 0 0.5 0 0 0 1 
i 13 115.8229 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 115.8977 4.900368 40 60 0 0.5 0 0 0 1 
i 11 115.8977 4.900368 40 60 0 0.5 0 0 0 1 
i 13 115.9122 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 115.9288 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 115.933 3.774039 41 60 0 0.5 0 0 0 1 
i 11 115.933 3.613135 41 60 0 0.5 0 0 0 1 
i 13 115.9994 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 116.0742 3.774039 45 60 0 0.5 0 0 0 1 
i 11 116.0742 3.613135 45 60 0 0.5 0 0 0 1 
i 13 116.0783 0.3950519 36 60 0 0.5 0 0 0 1 
i 14 116.0783 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 116.0886 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 116.1437 1.682285 88 60 0 0.5 0 0 0 1 
i 10 116.18 4.900368 48 60 0 0.5 0 0 0 1 
i 11 116.18 1.038668 48 60 0 0.5 0 0 0 1 
i 15 116.2195 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 116.2298 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 116.2548 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 116.2548 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 116.3087 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 116.3087 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 116.3565 3.774039 53 60 0 0.5 0 0 0 1 
i 11 116.3565 3.613135 53 60 0 0.5 0 0 0 1 
i 13 116.396 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 116.396 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 116.4105 1.360477 91 60 0 0.5 0 0 0 1 
i 13 116.5019 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 116.5019 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 116.5558 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 116.5558 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 116.6264 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 116.6783 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 116.6783 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 116.6783 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 116.7219 0.3950519 36 60 0 0.5 0 0 0 1 
i 14 116.7323 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 116.8631 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 116.8734 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 116.8734 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 116.8984 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 116.9482 0.7168602 88 60 0 0.5 0 0 0 1 
i 13 116.9524 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 117.0396 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 117.0437 3.613135 36 60 0 0.5 0 0 0 1 
i 13 117.1455 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 117.1994 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 117.2866 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 117.3219 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 117.3447 3.774039 81 60 0 0.5 0 0 0 1 
i 11 117.3447 3.613135 81 60 0 0.5 0 0 0 1 
i 14 117.3656 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 117.3759 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 117.4506 3.291327 84 60 0 0.5 0 0 0 1 
i 11 117.4506 3.291327 84 60 0 0.5 0 0 0 1 
i 11 117.4673 3.613135 48 60 0 0.5 0 0 0 1 
i 13 117.5067 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 117.5067 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 117.5171 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 117.542 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 117.542 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 117.6085 3.613135 52 60 0 0.5 0 0 0 1 
i 10 117.6271 3.291327 89 60 0 0.5 0 0 0 1 
i 11 117.6271 3.291327 89 60 0 0.5 0 0 0 1 
i 13 117.6666 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 117.6666 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 117.6666 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 117.6832 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 117.6832 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 117.7683 3.774039 93 60 0 0.5 0 0 0 1 
i 11 117.7683 3.613135 93 60 0 0.5 0 0 0 1 
i 13 117.7724 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 117.7724 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 117.7724 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 117.7891 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 117.8472 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 117.8742 0.3950519 96 60 0 0.5 0 0 0 1 
i 14 117.9303 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 117.9489 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 117.9489 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 117.9656 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 117.9656 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 118.0081 2.969518 77 60 0 0.5 0 0 0 1 
i 13 118.0092 0.3950519 36 60 0 0.5 0 0 0 1 
i 10 118.0351 4.739464 96 60 0 0.5 0 0 0 1 
i 13 118.0901 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 118.0901 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 118.0901 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 118.1503 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 118.1856 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 118.3102 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 118.3268 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 118.4161 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 118.4327 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 118.4908 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 118.5178 0.3950519 96 60 0 0.5 0 0 0 1 
i 13 118.5739 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 118.5925 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 118.6092 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 118.6528 0.3950519 36 60 0 0.5 0 0 0 1 
i 15 118.6528 0.3950519 36 60 0 0.5 0 0 0 1 
i 16 118.6528 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 118.7337 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 118.794 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 118.794 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 118.8126 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 118.8293 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 118.8293 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 118.8293 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 118.8396 0.3950519 96 60 0 0.5 0 0 0 1 
i 13 118.9538 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 118.9538 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 118.9704 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 118.9704 0.3950519 45 60 0 0.5 0 0 0 1 
i 16 118.9704 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 119.0597 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 119.0597 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 119.0763 0.3950519 48 60 0 0.5 0 0 0 1 
i 15 119.0763 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 119.0763 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 119.1344 1.682285 77 60 0 0.5 0 0 0 1 
i 11 119.1614 3.613135 96 60 0 0.5 0 0 0 1 
i 13 119.2175 0.3950519 52 60 0 0.5 0 0 0 1 
i 16 119.2175 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 119.2361 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 119.2361 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 119.2528 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 119.2528 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 119.2528 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 119.2964 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 119.3773 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 119.3773 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 119.4376 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 119.4562 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 119.4832 0.3950519 96 60 0 0.5 0 0 0 1 
i 10 119.5435 1.360477 43 60 0 0.5 0 0 0 1 
i 11 119.5435 1.360477 43 60 0 0.5 0 0 0 1 
i 13 119.5435 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 119.5974 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 119.6836 2.808614 88 60 0 0.5 0 0 0 1 
i 10 119.6846 3.613135 47 60 0 0.5 0 0 0 1 
i 13 119.6846 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 119.7033 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 119.7199 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 119.8445 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 119.8611 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 119.8798 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 119.94 0.3950519 36 60 0 0.5 0 0 0 1 
i 14 119.94 0.3950519 36 60 0 0.5 0 0 0 1 
i 10 119.967 1.360477 55 60 0 0.5 0 0 0 1 
i 13 119.967 0.3950519 55 60 0 0.5 0 0 0 1 
i 11 120.0064 1.682285 47 60 0 0.5 0 0 0 1 
i 13 120.0209 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 120.0656 2.808614 35 60 0 0.5 0 0 0 1 
i 13 120.0812 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 120.0812 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 120.0998 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 120.1268 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 120.1663 2.325902 88 60 0 0.5 0 0 0 1 
i 13 120.1871 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 120.1871 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 120.2265 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 120.241 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 120.241 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 120.241 0.3950519 81 60 0 0.5 0 0 0 1 
i 16 120.241 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 120.2888 1.038668 55 60 0 0.5 0 0 0 1 
i 14 120.3283 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 120.3469 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 120.3469 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 120.3469 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 120.3636 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 120.3636 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 120.4881 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 120.4933 2.486806 38 60 0 0.5 0 0 0 1 
i 13 120.5047 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 120.5047 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 120.5234 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 120.5234 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 120.5483 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 120.5992 3.774039 41 60 0 0.5 0 0 0 1 
i 14 120.6106 0.3950519 55 60 0 0.5 0 0 0 1 
i 11 120.6542 2.325902 38 60 0 0.5 0 0 0 1 
i 13 120.6542 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 120.6646 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 120.6646 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 120.6646 0.3950519 93 60 0 0.5 0 0 0 1 
i 16 120.6646 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 120.7404 3.774039 45 60 0 0.5 0 0 0 1 
i 11 120.7601 3.613135 41 60 0 0.5 0 0 0 1 
i 13 120.7601 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 120.7704 0.3950519 96 60 0 0.5 0 0 0 1 
i 16 120.7704 0.3950519 96 60 0 0.5 0 0 0 1 
i 10 120.8141 1.360477 79 60 0 0.5 0 0 0 1 
i 11 120.8141 1.360477 79 60 0 0.5 0 0 0 1 
i 13 120.8141 0.3950519 79 60 0 0.5 0 0 0 1 
i 11 120.8702 2.004093 35 60 0 0.5 0 0 0 1 
i 11 120.9013 3.613135 45 60 0 0.5 0 0 0 1 
i 13 120.9013 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 120.9169 2.486806 50 60 0 0.5 0 0 0 1 
i 10 120.9552 3.613135 83 60 0 0.5 0 0 0 1 
i 11 120.9552 2.325902 83 60 0 0.5 0 0 0 1 
i 13 120.9552 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 121.0227 3.774039 53 60 0 0.5 0 0 0 1 
i 11 121.0778 2.325902 50 60 0 0.5 0 0 0 1 
i 13 121.0778 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 121.1317 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 121.1639 3.774039 57 60 0 0.5 0 0 0 1 
i 11 121.1836 3.613135 53 60 0 0.5 0 0 0 1 
i 13 121.1836 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 121.192 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 121.2376 1.360477 91 60 0 0.5 0 0 0 1 
i 11 121.2376 1.360477 91 60 0 0.5 0 0 0 1 
i 13 121.2376 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 121.2978 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 121.2978 0.3950519 38 60 0 0.5 0 0 0 1 
i 15 121.2978 0.3950519 38 60 0 0.5 0 0 0 1 
i 11 121.3248 0.7168602 57 60 0 0.5 0 0 0 1 
i 10 121.3788 1.360477 95 60 0 0.5 0 0 0 1 
i 13 121.3788 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 121.4037 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 121.4037 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 121.4037 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 121.4141 0.3950519 96 60 0 0.5 0 0 0 1 
i 13 121.4577 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 121.4577 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 121.4732 0.8777643 84 60 0 0.5 0 0 0 1 
i 13 121.5449 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 121.5449 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 121.5449 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 121.5988 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 121.5988 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 121.6155 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 121.6155 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 121.6341 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 121.6736 0.3950519 76 60 0 0.5 0 0 0 1 
i 11 121.7006 1.038668 95 60 0 0.5 0 0 0 1 
i 13 121.7214 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 121.7214 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 121.7214 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 121.7753 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 121.7753 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 121.8273 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 121.8273 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 121.8273 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 121.8356 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 121.8698 3.774039 77 60 0 0.5 0 0 0 1 
i 13 121.8812 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 121.8812 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 121.9373 1.360477 47 60 0 0.5 0 0 0 1 
i 13 121.9415 0.3950519 38 60 0 0.5 0 0 0 1 
i 11 121.9559 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 121.9684 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 121.9684 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 122.011 3.774039 81 60 0 0.5 0 0 0 1 
i 14 122.0224 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 122.0307 3.613135 77 60 0 0.5 0 0 0 1 
i 13 122.0307 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 122.0473 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 122.0577 0.3950519 96 60 0 0.5 0 0 0 1 
i 14 122.0577 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 122.1719 3.613135 81 60 0 0.5 0 0 0 1 
i 13 122.1719 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 122.1874 2.486806 86 60 0 0.5 0 0 0 1 
i 13 122.1885 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 122.2425 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 122.2591 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 122.2902 2.64771 57 60 0 0.5 0 0 0 1 
i 10 122.2933 3.774039 89 60 0 0.5 0 0 0 1 
i 11 122.3483 2.325902 86 60 0 0.5 0 0 0 1 
i 13 122.3483 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 122.365 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 122.4345 3.774039 93 60 0 0.5 0 0 0 1 
i 11 122.4542 3.613135 89 60 0 0.5 0 0 0 1 
i 13 122.4542 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 122.4709 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 122.4792 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 122.4792 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 122.5695 2.64771 33 60 0 0.5 0 0 0 1 
i 13 122.5851 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 122.5851 0.3950519 38 60 0 0.5 0 0 0 1 
i 11 122.5954 3.613135 93 60 0 0.5 0 0 0 1 
i 13 122.5954 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 122.611 2.486806 98 60 0 0.5 0 0 0 1 
i 13 122.612 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 122.6743 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 122.6743 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 122.6754 1.521381 36 60 0 0.5 0 0 0 1 
i 13 122.691 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 122.691 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 122.7304 1.682285 33 60 0 0.5 0 0 0 1 
i 11 122.7719 2.325902 98 60 0 0.5 0 0 0 1 
i 13 122.7719 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 122.8155 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 122.8155 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 122.8155 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 122.8166 1.521381 40 60 0 0.5 0 0 0 1 
i 13 122.8321 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 122.8321 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 122.8363 1.360477 36 60 0 0.5 0 0 0 1 
i 13 122.8861 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 122.8861 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 122.9027 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 122.9027 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 122.9775 1.360477 40 60 0 0.5 0 0 0 1 
i 13 122.992 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 122.992 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 123.0086 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 123.0086 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 123.0522 0.3950519 33 60 0 0.5 0 0 0 1 
i 13 123.0978 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 123.0978 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 123.0978 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 123.0989 1.521381 48 60 0 0.5 0 0 0 1 
i 13 123.1145 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 123.1145 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 123.1581 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 123.239 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 123.239 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 123.239 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 123.2401 1.521381 52 60 0 0.5 0 0 0 1 
i 13 123.2557 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 123.2557 0.3950519 57 60 0 0.5 0 0 0 1 
i 11 123.2598 1.360477 48 60 0 0.5 0 0 0 1 
i 13 123.2993 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 123.3179 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 123.3346 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 123.401 1.360477 52 60 0 0.5 0 0 0 1 
i 13 123.4155 0.3950519 98 60 0 0.5 0 0 0 1 
i 14 123.4155 0.3950519 98 60 0 0.5 0 0 0 1 
i 15 123.4155 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 123.4591 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 123.4758 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 123.5297 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 123.5816 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 123.6356 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 123.6958 0.3950519 33 60 0 0.5 0 0 0 1 
i 14 123.6958 0.3950519 33 60 0 0.5 0 0 0 1 
i 13 123.7228 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 123.7415 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 123.7581 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 123.8017 0.3950519 36 60 0 0.5 0 0 0 1 
i 15 123.8017 0.3950519 36 60 0 0.5 0 0 0 1 
i 16 123.8017 0.3950519 36 60 0 0.5 0 0 0 1 
i 11 123.8515 0.7168602 83 60 0 0.5 0 0 0 1 
i 13 123.8826 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 123.8993 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 123.9429 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 123.9429 0.3950519 40 60 0 0.5 0 0 0 1 
i 17 123.9429 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 123.9532 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 123.9615 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 123.9615 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 123.9782 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 123.9782 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 123.9782 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 124.0591 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 124.1027 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 124.1027 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 124.1141 0.8777643 95 60 0 0.5 0 0 0 1 
i 13 124.1194 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 124.1194 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 124.1194 0.3950519 45 60 0 0.5 0 0 0 1 
i 18 124.1194 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 124.1733 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 124.2252 0.3950519 48 60 0 0.5 0 0 0 1 
i 15 124.2252 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 124.2252 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 124.275 0.7168602 95 60 0 0.5 0 0 0 1 
i 13 124.2792 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 124.2792 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 124.3395 0.3950519 33 60 0 0.5 0 0 0 1 
i 13 124.3664 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 124.3664 0.3950519 52 60 0 0.5 0 0 0 1 
i 15 124.3664 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 124.3695 1.521381 84 60 0 0.5 0 0 0 1 
i 13 124.3851 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 124.3851 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 124.4017 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 124.4017 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 124.4017 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 124.5107 1.521381 88 60 0 0.5 0 0 0 1 
i 13 124.5263 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 124.5263 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 124.5304 1.360477 84 60 0 0.5 0 0 0 1 
i 1 124.5429 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 124.5429 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 124.5429 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 124.5968 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 124.6052 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 124.6613 0.3950519 33 60 0 0.5 0 0 0 1 
i 10 124.6685 1.360477 56 60 0 0.5 0 0 0 1 
i 11 124.6716 1.360477 88 60 0 0.5 0 0 0 1 
i 13 124.7027 0.3950519 98 60 0 0.5 0 0 0 1 
i 14 124.7027 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 124.7463 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 124.793 1.521381 96 60 0 0.5 0 0 0 1 
i 11 124.8294 1.038668 56 60 0 0.5 0 0 0 1 
i 13 124.8522 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 124.9539 1.682285 96 60 0 0.5 0 0 0 1 
i 13 124.9934 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 125.0184 2.64771 34 60 0 0.5 0 0 0 1 
i 11 125.0184 2.64771 34 60 0 0.5 0 0 0 1 
i 14 125.0184 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 125.0287 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 125.1512 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 125.1699 0.3950519 93 60 0 0.5 0 0 0 1 
i 1 125.2488 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 125.2488 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 125.2488 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 125.2758 0.3950519 96 60 0 0.5 0 0 0 1 
i 10 125.3744 1.360477 76 60 0 0.5 0 0 0 1 
i 13 125.39 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 125.39 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 125.39 0.3950519 81 60 0 0.5 0 0 0 1 
i 16 125.39 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 125.4958 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 125.4958 0.3950519 84 60 0 0.5 0 0 0 1 
i 16 125.4958 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 125.5353 1.038668 76 60 0 0.5 0 0 0 1 
i 13 125.637 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 125.637 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 125.637 0.3950519 88 60 0 0.5 0 0 0 1 
i 18 125.637 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 125.662 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 125.6723 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 125.6723 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 125.7242 2.64771 54 60 0 0.5 0 0 0 1 
i 11 125.7242 0.7168602 54 60 0 0.5 0 0 0 1 
i 13 125.8135 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 125.8135 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 125.8135 0.3950519 93 60 0 0.5 0 0 0 1 
i 16 125.8135 0.3950519 93 60 0 0.5 0 0 0 1 
i 17 125.8135 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 125.8571 0.3950519 76 60 0 0.5 0 0 0 1 
i 10 125.8654 2.64771 58 60 0 0.5 0 0 0 1 
i 13 125.8654 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 125.8654 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 125.8996 1.682285 100 60 0 0.5 0 0 0 1 
i 13 125.9194 0.3950519 96 60 0 0.5 0 0 0 1 
i 14 125.9194 0.3950519 96 60 0 0.5 0 0 0 1 
i 15 125.9194 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 126.1872 1.682285 58 60 0 0.5 0 0 0 1 
i 13 126.3056 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 126.3056 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 126.3679 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 126.3824 0.3950519 100 60 0 0.5 0 0 0 1 
i 13 126.509 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 126.536 3.774039 77 60 0 0.5 0 0 0 1 
i 11 126.536 3.613135 77 60 0 0.5 0 0 0 1 
i 13 126.536 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 126.536 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 126.563 0.8777643 96 60 0 0.5 0 0 0 1 
i 13 126.563 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 126.6897 1.682285 54 60 0 0.5 0 0 0 1 
i 13 126.7042 0.3950519 100 60 0 0.5 0 0 0 1 
i 11 126.8848 0.3950519 96 60 0 0.5 0 0 0 1 
i 13 126.9492 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 127.0115 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 127.026 0.3950519 100 60 0 0.5 0 0 0 1 
i 13 127.1527 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 127.1527 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 127.1796 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 127.2419 2.64771 97 60 0 0.5 0 0 0 1 
i 11 127.2419 2.64771 97 60 0 0.5 0 0 0 1 
i 14 127.2419 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 127.4672 1.843189 35 60 0 0.5 0 0 0 1 
i 11 127.6281 1.682285 35 60 0 0.5 0 0 0 1 
i 13 127.6281 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 127.6281 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 127.6551 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 127.6831 1.038668 32 60 0 0.5 0 0 0 1 
i 13 127.7963 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 127.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 127.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 127.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 127.8441 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 127.8855 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 127.9302 2.164998 39 60 0 0.5 0 0 0 1 
i 11 128.0911 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 128.1181 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 128.1659 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 128.2084 1.360477 56 60 0 0.5 0 0 0 1 
i 13 128.2717 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 128.3693 1.038668 56 60 0 0.5 0 0 0 1 
i 13 128.3693 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 128.3693 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 128.4129 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 128.4669 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 128.5291 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 128.5291 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 128.5583 1.360477 34 60 0 0.5 0 0 0 1 
i 11 128.5583 1.360477 34 60 0 0.5 0 0 0 1 
i 11 128.7347 1.360477 39 60 0 0.5 0 0 0 1 
i 10 128.7461 0.7168602 53 60 0 0.5 0 0 0 1 
i 10 128.879 2.486806 75 60 0 0.5 0 0 0 1 
i 13 128.8801 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 128.8801 0.3950519 34 60 0 0.5 0 0 0 1 
i 16 128.8801 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 128.907 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 128.9154 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 128.9154 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 129.0129 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 129.0399 2.325902 75 60 0 0.5 0 0 0 1 
i 14 129.0399 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 129.0565 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 129.1105 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 129.1105 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 129.1727 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 129.2641 1.360477 54 60 0 0.5 0 0 0 1 
i 11 129.2641 1.038668 54 60 0 0.5 0 0 0 1 
i 10 129.4053 1.360477 58 60 0 0.5 0 0 0 1 
i 11 129.4053 1.360477 58 60 0 0.5 0 0 0 1 
i 13 129.5237 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 129.5859 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 129.5859 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 129.614 5.061272 32 60 0 0.5 0 0 0 1 
i 13 129.6835 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 129.7002 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 129.726 2.486806 99 60 0 0.5 0 0 0 1 
i 13 129.7271 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 129.7271 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 129.7271 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 129.7541 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 129.7749 2.325902 32 60 0 0.5 0 0 0 1 
i 10 129.7905 1.521381 37 60 0 0.5 0 0 0 1 
i 11 129.8869 2.325902 99 60 0 0.5 0 0 0 1 
i 13 129.8869 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 129.8869 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 129.9514 1.360477 37 60 0 0.5 0 0 0 1 
i 13 130.0967 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 130.0967 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 130.1112 1.360477 78 60 0 0.5 0 0 0 1 
i 11 130.1112 1.038668 78 60 0 0.5 0 0 0 1 
i 13 130.2296 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 130.2732 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 130.2732 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 130.3271 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 130.3271 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 130.3282 0.8777643 34 60 0 0.5 0 0 0 1 
i 10 130.3552 5.061272 53 60 0 0.5 0 0 0 1 
i 13 130.3707 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 130.433 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 130.433 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 130.433 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 130.4611 4.739464 56 60 0 0.5 0 0 0 1 
i 11 130.4891 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 130.5161 4.900368 53 60 0 0.5 0 0 0 1 
i 13 130.5306 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 130.622 4.57856 56 60 0 0.5 0 0 0 1 
i 13 130.7403 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 130.8109 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 130.8379 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 130.9168 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 130.9438 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 130.9438 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 130.9707 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 131.0071 3.452231 35 60 0 0.5 0 0 0 1 
i 13 131.0766 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 131.1483 4.900368 39 60 0 0.5 0 0 0 1 
i 11 131.168 3.291327 35 60 0 0.5 0 0 0 1 
i 13 131.1742 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 131.1742 0.3950519 99 60 0 0.5 0 0 0 1 
i 16 131.1742 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 131.2022 4.739464 77 60 0 0.5 0 0 0 1 
i 11 131.3092 1.038668 39 60 0 0.5 0 0 0 1 
i 11 131.3631 4.57856 77 60 0 0.5 0 0 0 1 
i 13 131.3839 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 131.3839 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 131.4815 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 131.4898 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 131.5874 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 131.631 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 131.631 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 131.6849 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 131.6849 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 131.8178 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 131.9081 1.521381 97 60 0 0.5 0 0 0 1 
i 13 132.0276 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 132.0493 1.521381 101 60 0 0.5 0 0 0 1 
i 11 132.069 1.360477 97 60 0 0.5 0 0 0 1 
i 13 132.1251 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 132.1251 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 132.1334 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 132.2102 1.360477 101 60 0 0.5 0 0 0 1 
i 13 132.231 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 132.231 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 132.231 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 132.2746 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 132.3286 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 132.3369 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 132.3494 2.325902 32 60 0 0.5 0 0 0 1 
i 13 132.3908 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 132.3908 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 132.4189 4.900368 75 60 0 0.5 0 0 0 1 
i 13 132.532 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 132.532 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 132.5798 3.613135 75 60 0 0.5 0 0 0 1 
i 11 132.5964 3.291327 39 60 0 0.5 0 0 0 1 
i 10 132.6587 2.808614 59 60 0 0.5 0 0 0 1 
i 11 132.6587 1.038668 59 60 0 0.5 0 0 0 1 
i 14 132.6712 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 132.7687 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 132.7771 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 132.7771 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 132.8746 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 132.9016 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 132.9016 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 132.9016 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 132.9182 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 132.9722 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 132.9722 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 133.0344 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 133.0781 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 133.1756 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 133.239 3.130422 80 60 0 0.5 0 0 0 1 
i 10 133.2659 4.900368 99 60 0 0.5 0 0 0 1 
i 13 133.3148 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 133.4124 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 133.4124 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 133.4207 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 133.4268 4.57856 99 60 0 0.5 0 0 0 1 
i 13 133.5182 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 133.5182 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 133.5452 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 133.5619 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 133.6158 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 133.6241 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 133.6241 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 133.7217 1.360477 80 60 0 0.5 0 0 0 1 
i 13 133.7217 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 133.7486 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 133.7486 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 133.7486 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 133.9459 1.682285 59 60 0 0.5 0 0 0 1 
i 13 133.9584 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 133.9584 0.3950519 32 60 0 0.5 0 0 0 1 
i 17 133.9584 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 134.056 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 134.0643 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 134.0643 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 134.1619 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 134.1888 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 134.1888 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 134.2055 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 134.2055 0.3950519 39 60 0 0.5 0 0 0 1 
i 17 134.2055 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 134.2511 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 134.2594 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 134.2594 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 134.2677 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 134.3653 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 134.3923 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 134.412 3.613135 95 60 0 0.5 0 0 0 1 
i 10 134.5117 1.360477 34 60 0 0.5 0 0 0 1 
i 11 134.6726 1.038668 34 60 0 0.5 0 0 0 1 
i 13 134.6726 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 134.6996 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 134.6996 0.3950519 53 60 0 0.5 0 0 0 1 
i 17 134.6996 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 134.8055 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 134.8055 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 134.8055 0.3950519 56 60 0 0.5 0 0 0 1 
i 16 134.8055 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 134.8324 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 134.8491 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 134.8947 2.969518 95 60 0 0.5 0 0 0 1 
i 14 134.8947 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 134.903 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 134.9114 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 134.9114 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 135.0089 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 135.0359 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 135.0359 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 135.2176 1.360477 54 60 0 0.5 0 0 0 1 
i 13 135.3162 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 135.3162 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 135.3307 1.038668 80 60 0 0.5 0 0 0 1 
i 10 135.3588 2.486806 58 60 0 0.5 0 0 0 1 
i 11 135.3785 1.038668 54 60 0 0.5 0 0 0 1 
i 13 135.3785 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 135.4761 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 135.4761 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 135.4761 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 135.4927 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 135.4927 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 135.5197 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 135.5383 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 135.5466 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 135.5466 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 135.5466 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 135.5675 6.026697 32 60 0 0.5 0 0 0 1 
i 11 135.5675 1.682285 32 60 0 0.5 0 0 0 1 
i 14 135.6525 0.3950519 80 60 0 0.5 0 0 0 1 
i 17 135.6525 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 135.6795 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 135.7439 1.360477 37 60 0 0.5 0 0 0 1 
i 11 135.7439 1.360477 37 60 0 0.5 0 0 0 1 
i 11 135.8415 2.004093 58 60 0 0.5 0 0 0 1 
i 13 135.8893 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 136.0221 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 136.0221 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 136.0647 1.360477 78 60 0 0.5 0 0 0 1 
i 13 136.0657 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 136.1197 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 136.1633 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 136.1819 0.3950519 95 60 0 0.5 0 0 0 1 
i 17 136.1819 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 136.2256 1.038668 78 60 0 0.5 0 0 0 1 
i 13 136.2256 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 136.3086 1.360477 53 60 0 0.5 0 0 0 1 
i 11 136.3086 1.360477 53 60 0 0.5 0 0 0 1 
i 13 136.3231 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 136.3231 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 136.3231 0.3950519 99 60 0 0.5 0 0 0 1 
i 17 136.3231 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 136.4415 0.7168602 75 60 0 0.5 0 0 0 1 
i 13 136.5329 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 136.5329 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 136.5329 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 136.6232 1.360477 30 60 0 0.5 0 0 0 1 
i 13 136.6304 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 136.7093 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 136.7093 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 136.7093 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 136.7633 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 136.7841 1.038668 30 60 0 0.5 0 0 0 1 
i 13 136.8069 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 136.8256 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 136.8692 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 136.9408 1.360477 39 60 0 0.5 0 0 0 1 
i 13 136.9667 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 137.0103 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 137.0145 1.360477 73 60 0 0.5 0 0 0 1 
i 11 137.0145 1.360477 73 60 0 0.5 0 0 0 1 
i 11 137.1017 1.038668 39 60 0 0.5 0 0 0 1 
i 13 137.1059 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 137.1713 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 137.1765 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 137.2616 6.026697 80 60 0 0.5 0 0 0 1 
i 11 137.2616 1.682285 80 60 0 0.5 0 0 0 1 
i 13 137.2741 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 137.2741 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 137.2741 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 137.3363 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 137.3644 1.360477 51 60 0 0.5 0 0 0 1 
i 13 137.4236 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 137.4505 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 137.4505 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 137.4692 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 137.4692 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 137.4703 1.360477 54 60 0 0.5 0 0 0 1 
i 11 137.4983 3.934943 32 60 0 0.5 0 0 0 1 
i 11 137.5253 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 137.5408 4.900368 56 60 0 0.5 0 0 0 1 
i 13 137.5834 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 137.6103 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 137.6103 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 137.6312 1.038668 54 60 0 0.5 0 0 0 1 
i 10 137.6467 1.360477 59 60 0 0.5 0 0 0 1 
i 10 137.7557 1.360477 94 60 0 0.5 0 0 0 1 
i 11 137.7557 1.360477 94 60 0 0.5 0 0 0 1 
i 11 137.8076 1.038668 59 60 0 0.5 0 0 0 1 
i 13 137.8201 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 137.8201 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 137.8471 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 137.8771 0.3950519 102 60 0 0.5 0 0 0 1 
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
i 11 138.1689 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 138.2114 1.360477 75 60 0 0.5 0 0 0 1 
i 13 138.227 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 138.227 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 138.227 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 138.3173 1.360477 78 60 0 0.5 0 0 0 1 
i 13 138.3246 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 138.3454 1.038668 56 60 0 0.5 0 0 0 1 
i 11 138.3723 1.038668 75 60 0 0.5 0 0 0 1 
i 13 138.4637 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 138.4782 1.038668 78 60 0 0.5 0 0 0 1 
i 11 138.5052 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 138.5613 2.64771 53 60 0 0.5 0 0 0 1 
i 11 138.5613 2.64771 53 60 0 0.5 0 0 0 1 
i 13 138.5613 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 138.5613 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 138.6402 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 138.6661 0.555956 97 60 0 0.5 0 0 0 1 
i 13 138.6941 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 138.7211 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 138.7211 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 138.7211 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 138.7378 2.64771 58 60 0 0.5 0 0 0 1 
i 11 138.7378 1.682285 58 60 0 0.5 0 0 0 1 
i 13 138.7378 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 138.7378 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 138.8 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 138.8706 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 138.9173 1.360477 95 60 0 0.5 0 0 0 1 
i 13 138.9682 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 138.9682 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 138.9682 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 139.0585 1.360477 99 60 0 0.5 0 0 0 1 
i 11 139.0782 1.038668 95 60 0 0.5 0 0 0 1 
i 13 139.1073 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 139.1073 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 139.1073 0.3950519 32 60 0 0.5 0 0 0 1 
i 16 139.1073 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 139.1644 1.360477 102 60 0 0.5 0 0 0 1 
i 11 139.1924 3.934943 80 60 0 0.5 0 0 0 1 
i 13 139.2049 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 139.2194 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 139.2672 2.64771 73 60 0 0.5 0 0 0 1 
i 11 139.2672 2.64771 73 60 0 0.5 0 0 0 1 
i 13 139.2672 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 139.2672 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 139.2838 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 139.2838 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 139.2838 0.3950519 37 60 0 0.5 0 0 0 1 
i 16 139.2838 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 139.3108 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 139.3233 0.3950519 29 60 0 0.5 0 0 0 1 
i 11 139.3253 1.038668 102 60 0 0.5 0 0 0 1 
i 13 139.3814 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 139.4 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 139.4083 2.64771 77 60 0 0.5 0 0 0 1 
i 11 139.4083 2.64771 77 60 0 0.5 0 0 0 1 
i 13 139.4083 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 139.4083 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 139.5142 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 139.5142 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 139.5412 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 139.6326 2.64771 56 60 0 0.5 0 0 0 1 
i 10 139.6451 0.7168602 29 60 0 0.5 0 0 0 1 
i 13 139.6451 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 139.6471 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 139.7468 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 139.751 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 139.8485 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 139.8485 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 139.8485 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 139.8485 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 139.863 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 139.9108 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 139.9274 0.3950519 37 60 0 0.5 0 0 0 1 
i 16 139.9544 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 139.9669 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 140.0083 2.64771 94 60 0 0.5 0 0 0 1 
i 11 140.0083 2.004093 94 60 0 0.5 0 0 0 1 
i 13 140.0083 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 140.0083 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 140.025 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 140.025 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 140.025 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 140.052 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 140.0686 0.7168602 41 60 0 0.5 0 0 0 1 
i 13 140.0686 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 140.1142 2.64771 97 60 0 0.5 0 0 0 1 
i 11 140.1142 2.64771 97 60 0 0.5 0 0 0 1 
i 14 140.1142 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 140.1578 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 140.1631 2.64771 30 60 0 0.5 0 0 0 1 
i 10 140.2554 2.64771 101 60 0 0.5 0 0 0 1 
i 11 140.2554 2.64771 101 60 0 0.5 0 0 0 1 
i 13 140.2554 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 140.2554 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 140.324 2.325902 30 60 0 0.5 0 0 0 1 
i 14 140.324 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 140.3904 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 140.3946 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 140.3946 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 140.4527 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 140.4807 1.360477 39 60 0 0.5 0 0 0 1 
i 13 140.4921 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 140.5544 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 140.5544 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 140.5544 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 140.598 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 140.6136 0.7168602 61 60 0 0.5 0 0 0 1 
i 11 140.6416 1.038668 39 60 0 0.5 0 0 0 1 
i 13 140.6416 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 140.6416 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 140.652 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 140.6614 1.038668 35 60 0 0.5 0 0 0 1 
i 11 140.6686 0.7168602 58 60 0 0.5 0 0 0 1 
i 13 140.6686 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 140.6956 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 140.6956 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 140.6956 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 140.7578 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 140.8015 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 140.8015 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 140.8015 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 140.8015 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 140.8223 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 140.899 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 140.9043 1.360477 51 60 0 0.5 0 0 0 1 
i 13 140.9676 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 141.0101 2.64771 54 60 0 0.5 0 0 0 1 
i 13 141.0382 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 141.0652 1.038668 51 60 0 0.5 0 0 0 1 
i 13 141.0652 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 141.0652 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 141.0963 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 141.1441 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 141.171 2.325902 54 60 0 0.5 0 0 0 1 
i 14 141.171 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 141.1866 1.360477 59 60 0 0.5 0 0 0 1 
i 13 141.198 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 141.2416 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 141.2416 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 141.2853 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 141.2956 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 141.2956 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 141.2956 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 141.3278 1.360477 63 60 0 0.5 0 0 0 1 
i 13 141.3392 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 141.3475 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 141.3475 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 141.4015 0.3950519 97 60 0 0.5 0 0 0 1 
i 16 141.4015 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 141.4306 1.521381 34 60 0 0.5 0 0 0 1 
i 11 141.4306 1.360477 34 60 0 0.5 0 0 0 1 
i 13 141.4451 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 141.4887 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 141.5365 3.291327 37 60 0 0.5 0 0 0 1 
i 11 141.5365 3.291327 37 60 0 0.5 0 0 0 1 
i 13 141.5426 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 141.5426 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 141.5426 0.3950519 101 60 0 0.5 0 0 0 1 
i 16 141.5426 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 141.6112 0.3950519 30 60 0 0.5 0 0 0 1 
i 15 141.6112 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 141.6776 3.774039 41 60 0 0.5 0 0 0 1 
i 11 141.6776 3.613135 41 60 0 0.5 0 0 0 1 
i 13 141.7088 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 141.7513 1.360477 75 60 0 0.5 0 0 0 1 
i 13 141.7524 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 141.7524 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 141.7524 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 141.8105 0.7168602 63 60 0 0.5 0 0 0 1 
i 13 141.8147 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 141.8572 2.64771 78 60 0 0.5 0 0 0 1 
i 13 141.8583 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 141.8583 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 141.8583 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 141.8686 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 141.8853 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 141.9122 1.038668 75 60 0 0.5 0 0 0 1 
i 13 141.9122 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 141.9122 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 141.9392 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 141.9911 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 141.9995 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 141.9995 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 142.0181 2.325902 78 60 0 0.5 0 0 0 1 
i 14 142.0181 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 142.0295 1.682285 92 60 0 0.5 0 0 0 1 
i 13 142.0451 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 142.0887 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 142.0887 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 142.1012 3.291327 53 60 0 0.5 0 0 0 1 
i 11 142.1012 3.291327 53 60 0 0.5 0 0 0 1 
i 13 142.1323 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 142.1863 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 142.2548 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 142.261 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 142.2776 1.521381 58 60 0 0.5 0 0 0 1 
i 11 142.2776 1.360477 58 60 0 0.5 0 0 0 1 
i 10 142.3835 3.774039 61 60 0 0.5 0 0 0 1 
i 11 142.3835 1.038668 61 60 0 0.5 0 0 0 1 
i 13 142.396 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 142.423 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 142.423 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 142.423 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 142.4572 1.360477 95 60 0 0.5 0 0 0 1 
i 13 142.4583 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 142.4583 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 142.5019 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 142.5122 1.038668 92 60 0 0.5 0 0 0 1 
i 14 142.5122 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 142.5414 2.486806 29 60 0 0.5 0 0 0 1 
i 11 142.5414 2.325902 29 60 0 0.5 0 0 0 1 
i 13 142.5558 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 142.5984 1.360477 99 60 0 0.5 0 0 0 1 
i 13 142.5995 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 142.5995 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 142.5995 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 142.6181 1.038668 95 60 0 0.5 0 0 0 1 
i 14 142.6181 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 142.6431 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 142.6472 2.004093 32 60 0 0.5 0 0 0 1 
i 11 142.6472 2.004093 32 60 0 0.5 0 0 0 1 
i 13 142.6617 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 142.7043 2.64771 102 60 0 0.5 0 0 0 1 
i 13 142.7053 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 142.7323 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 142.7531 2.004093 35 60 0 0.5 0 0 0 1 
i 11 142.7531 2.004093 35 60 0 0.5 0 0 0 1 
i 11 142.7593 1.038668 99 60 0 0.5 0 0 0 1 
i 13 142.7593 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 142.7593 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 142.8071 3.291327 73 60 0 0.5 0 0 0 1 
i 11 142.8071 3.291327 73 60 0 0.5 0 0 0 1 
i 13 142.8632 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 142.8632 0.3950519 29 60 0 0.5 0 0 0 1 
i 11 142.8652 2.325902 102 60 0 0.5 0 0 0 1 
i 14 142.8652 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 142.9482 3.291327 77 60 0 0.5 0 0 0 1 
i 11 142.9482 3.291327 77 60 0 0.5 0 0 0 1 
i 13 142.969 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 142.969 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 143.0666 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 143.0749 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 143.0749 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 143.1019 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 143.1247 1.521381 82 60 0 0.5 0 0 0 1 
i 11 143.1247 1.360477 82 60 0 0.5 0 0 0 1 
i 13 143.1289 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 143.1289 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 143.1289 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 143.1455 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 143.1455 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 143.1558 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 143.2431 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 143.2617 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 143.27 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 143.27 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 143.27 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 143.2867 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 143.2867 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 143.3053 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 143.3053 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 143.349 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 143.4029 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 143.4465 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 143.4465 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 143.4465 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 143.4943 2.004093 56 60 0 0.5 0 0 0 1 
i 11 143.4943 2.004093 56 60 0 0.5 0 0 0 1 
i 13 143.5068 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 143.5088 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 143.5482 1.521381 94 60 0 0.5 0 0 0 1 
i 11 143.5482 1.360477 94 60 0 0.5 0 0 0 1 
i 10 143.6002 2.004093 59 60 0 0.5 0 0 0 1 
i 11 143.6002 2.004093 59 60 0 0.5 0 0 0 1 
i 13 143.6127 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 143.6541 3.291327 97 60 0 0.5 0 0 0 1 
i 11 143.6541 3.291327 97 60 0 0.5 0 0 0 1 
i 11 143.6708 2.325902 61 60 0 0.5 0 0 0 1 
i 13 143.7102 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 143.7102 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 143.7185 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 143.7725 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 143.7891 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 143.7953 3.291327 101 60 0 0.5 0 0 0 1 
i 11 143.7953 3.291327 101 60 0 0.5 0 0 0 1 
i 13 143.8161 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 143.8161 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 143.87 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 143.87 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 143.9137 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 143.922 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 143.922 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 143.9303 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 143.949 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 143.9759 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 143.9759 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 143.9759 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 143.9926 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 144.0518 1.682285 49 60 0 0.5 0 0 0 1 
i 13 144.0901 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 144.1171 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 144.1171 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 144.1171 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 144.1504 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 144.1504 0.3950519 29 60 0 0.5 0 0 0 1 
i 18 144.1504 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 144.1524 0.3950519 102 60 0 0.5 0 0 0 1 
i 15 144.1524 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 144.2127 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 144.2563 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 144.2563 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 144.2563 0.3950519 32 60 0 0.5 0 0 0 1 
i 16 144.2563 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 144.3414 2.004093 80 60 0 0.5 0 0 0 1 
i 11 144.3414 2.004093 80 60 0 0.5 0 0 0 1 
i 13 144.3538 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 144.3622 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 144.3622 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 144.4161 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 144.4161 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 144.4327 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 144.4327 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 144.4327 0.3950519 37 60 0 0.5 0 0 0 1 
i 16 144.4327 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 144.4597 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 144.5137 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 144.5345 1.038668 49 60 0 0.5 0 0 0 1 
i 13 144.5573 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 144.5573 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 144.5656 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 144.5739 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 144.5739 0.3950519 41 60 0 0.5 0 0 0 1 
i 18 144.5739 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 144.6195 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 144.6362 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 144.6632 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 144.6632 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 144.7607 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 144.7649 4.900368 92 60 0 0.5 0 0 0 1 
i 11 144.7649 4.900368 92 60 0 0.5 0 0 0 1 
i 13 144.796 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 144.8293 3.774039 30 60 0 0.5 0 0 0 1 
i 11 144.8293 3.613135 30 60 0 0.5 0 0 0 1 
i 13 144.8293 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 144.8708 2.004093 95 60 0 0.5 0 0 0 1 
i 11 144.8708 2.004093 95 60 0 0.5 0 0 0 1 
i 10 144.9299 4.417656 83 60 0 0.5 0 0 0 1 
i 13 144.9975 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 144.9975 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 144.9975 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 144.9975 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 145.0597 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 145.0867 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 145.0867 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 145.1033 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 145.1033 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 145.1033 0.3950519 56 60 0 0.5 0 0 0 1 
i 17 145.1033 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 145.147 2.64771 39 60 0 0.5 0 0 0 1 
i 11 145.147 2.64771 39 60 0 0.5 0 0 0 1 
i 13 145.147 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 145.15 3.774039 71 60 0 0.5 0 0 0 1 
i 13 145.1926 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 145.1926 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 145.2009 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 145.2092 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 145.2092 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 145.2092 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 145.2632 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 145.2632 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 145.2798 0.3950519 61 60 0 0.5 0 0 0 1 
i 18 145.2798 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 145.3068 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 145.3109 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 145.4043 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 145.4043 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 145.4127 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 145.4729 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 145.4729 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 145.5705 2.64771 51 60 0 0.5 0 0 0 1 
i 13 145.5705 0.3950519 51 60 0 0.5 0 0 0 1 
i 18 145.6327 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 145.6711 2.004093 104 60 0 0.5 0 0 0 1 
i 13 145.7033 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 145.7033 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 145.7033 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 145.7303 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 145.7345 1.038668 83 60 0 0.5 0 0 0 1 
i 13 145.7906 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 145.7906 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 145.832 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 145.8362 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 145.8445 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 145.8445 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 145.8445 0.3950519 77 60 0 0.5 0 0 0 1 
i 17 145.8445 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 145.8923 2.325902 51 60 0 0.5 0 0 0 1 
i 13 145.9068 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 145.9504 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 145.9504 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 145.9504 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 145.9504 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 145.9546 1.682285 71 60 0 0.5 0 0 0 1 
i 10 145.994 2.64771 63 60 0 0.5 0 0 0 1 
i 11 145.994 2.64771 63 60 0 0.5 0 0 0 1 
i 13 145.994 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 146.048 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 146.1165 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 146.1538 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 146.2141 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 146.2764 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 146.3739 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 146.3739 0.3950519 92 60 0 0.5 0 0 0 1 
i 18 146.3739 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 146.4342 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 146.4756 1.038668 104 60 0 0.5 0 0 0 1 
i 13 146.4798 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 146.4798 0.3950519 95 60 0 0.5 0 0 0 1 
i 16 146.4798 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 146.5504 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 146.5504 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 146.5504 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 146.5784 2.325902 75 60 0 0.5 0 0 0 1 
i 13 146.6376 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 146.6376 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 146.6916 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 146.6916 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 146.6916 0.3950519 101 60 0 0.5 0 0 0 1 
i 16 146.6916 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 146.6999 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 146.7393 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 146.7602 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 146.7602 0.3950519 30 60 0 0.5 0 0 0 1 
i 15 146.7602 0.3950519 30 60 0 0.5 0 0 0 1 
i 18 146.7975 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 146.8577 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 146.92 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 147.0175 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 147.0217 2.325902 83 60 0 0.5 0 0 0 1 
i 14 147.0612 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 147.0778 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 147.0778 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 147.0778 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 147.2076 4.900368 29 60 0 0.5 0 0 0 1 
i 14 147.2376 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 147.2812 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 147.3435 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 147.3685 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 147.3705 3.774039 102 60 0 0.5 0 0 0 1 
i 11 147.3705 3.613135 102 60 0 0.5 0 0 0 1 
i 13 147.3705 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 147.383 1.682285 75 60 0 0.5 0 0 0 1 
i 13 147.4038 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 147.5013 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 147.5013 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 147.5055 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 147.5594 1.682285 80 60 0 0.5 0 0 0 1 
i 11 147.5594 1.038668 80 60 0 0.5 0 0 0 1 
i 13 147.5636 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 147.6311 4.900368 41 60 0 0.5 0 0 0 1 
i 13 147.6612 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 147.6612 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 147.6903 4.256752 29 60 0 0.5 0 0 0 1 
i 13 147.7048 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 147.792 4.57856 41 60 0 0.5 0 0 0 1 
i 13 147.792 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 147.8854 1.038668 71 60 0 0.5 0 0 0 1 
i 10 147.9135 1.360477 49 60 0 0.5 0 0 0 1 
i 13 147.9249 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 147.9249 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 147.9249 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 147.9871 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 148.0121 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 148.0141 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 148.0141 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 148.0474 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 148.0474 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 148.0546 1.360477 53 60 0 0.5 0 0 0 1 
i 11 148.0744 1.038668 49 60 0 0.5 0 0 0 1 
i 13 148.0744 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 148.2072 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 148.2072 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 148.2155 1.038668 53 60 0 0.5 0 0 0 1 
i 13 148.2155 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 148.2633 1.521381 27 60 0 0.5 0 0 0 1 
i 11 148.2633 1.360477 27 60 0 0.5 0 0 0 1 
i 13 148.3048 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 148.337 1.360477 61 60 0 0.5 0 0 0 1 
i 13 148.3484 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 148.4356 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 148.4356 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 148.4979 1.038668 61 60 0 0.5 0 0 0 1 
i 13 148.4979 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 148.5249 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 148.5249 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 148.5851 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 148.6307 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 148.6307 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 148.6546 1.360477 70 60 0 0.5 0 0 0 1 
i 13 148.6557 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 148.6577 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 148.6868 1.521381 39 60 0 0.5 0 0 0 1 
i 11 148.6868 1.360477 39 60 0 0.5 0 0 0 1 
i 13 148.718 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 148.718 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 148.7605 1.360477 73 60 0 0.5 0 0 0 1 
i 11 148.8155 1.038668 70 60 0 0.5 0 0 0 1 
i 13 148.8155 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 148.8467 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 148.8592 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 148.8592 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 148.9214 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 148.9484 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 148.9484 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 148.9484 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 149.0087 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 149.0782 1.360477 82 60 0 0.5 0 0 0 1 
i 13 149.0792 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 149.1104 1.521381 51 60 0 0.5 0 0 0 1 
i 11 149.1104 1.360477 51 60 0 0.5 0 0 0 1 
i 13 149.1415 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 149.1415 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 149.2287 0.3950519 27 60 0 0.5 0 0 0 1 
i 16 149.2287 0.3950519 27 60 0 0.5 0 0 0 1 
i 11 149.2391 1.038668 82 60 0 0.5 0 0 0 1 
i 13 149.2391 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 149.2432 0.7168602 73 60 0 0.5 0 0 0 1 
i 10 149.2443 0.7168602 32 60 0 0.5 0 0 0 1 
i 13 149.2993 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 149.2993 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 149.2993 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 149.3013 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 149.3013 0.3950519 102 60 0 0.5 0 0 0 1 
i 15 149.3013 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 149.4322 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 149.4592 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 149.4592 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 149.5017 1.360477 94 60 0 0.5 0 0 0 1 
i 13 149.5214 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 149.5328 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 149.5339 1.521381 63 60 0 0.5 0 0 0 1 
i 11 149.5339 1.360477 63 60 0 0.5 0 0 0 1 
i 14 149.565 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 149.6523 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 149.6523 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 149.6523 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 149.6564 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 149.6626 1.038668 94 60 0 0.5 0 0 0 1 
i 13 149.6626 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 149.6823 1.038668 90 60 0 0.5 0 0 0 1 
i 11 149.6937 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 149.7229 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 149.7229 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 149.8163 1.521381 71 60 0 0.5 0 0 0 1 
i 11 149.8163 1.360477 71 60 0 0.5 0 0 0 1 
i 10 149.8173 1.199573 30 60 0 0.5 0 0 0 1 
i 13 149.8557 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 149.8827 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 149.8827 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 149.9035 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 149.9252 1.360477 106 60 0 0.5 0 0 0 1 
i 13 149.9429 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 149.9449 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 149.9574 1.521381 75 60 0 0.5 0 0 0 1 
i 11 149.9574 1.360477 75 60 0 0.5 0 0 0 1 
i 13 149.9782 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 150.0644 1.199573 37 60 0 0.5 0 0 0 1 
i 13 150.0758 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 150.0758 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 150.0758 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 150.0861 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 150.1339 1.521381 80 60 0 0.5 0 0 0 1 
i 11 150.1339 1.360477 80 60 0 0.5 0 0 0 1 
i 13 150.1381 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 150.165 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 150.165 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 150.2253 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 150.2398 1.521381 83 60 0 0.5 0 0 0 1 
i 11 150.2398 1.360477 83 60 0 0.5 0 0 0 1 
i 13 150.2792 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 150.3 0.7168602 30 60 0 0.5 0 0 0 1 
i 13 150.3062 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 150.3062 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 150.327 1.360477 49 60 0 0.5 0 0 0 1 
i 11 150.327 1.360477 49 60 0 0.5 0 0 0 1 
i 16 150.3581 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 150.3665 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 150.4079 0.7168602 106 60 0 0.5 0 0 0 1 
i 13 150.4557 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 150.4682 1.360477 53 60 0 0.5 0 0 0 1 
i 11 150.4682 1.360477 53 60 0 0.5 0 0 0 1 
i 13 150.4993 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 150.4993 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 150.4993 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 150.5191 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 150.5471 0.7168602 37 60 0 0.5 0 0 0 1 
i 10 150.5574 1.521381 92 60 0 0.5 0 0 0 1 
i 11 150.5574 1.360477 92 60 0 0.5 0 0 0 1 
i 13 150.5616 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 150.5866 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 150.5866 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 150.5886 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 150.5886 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 150.6219 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 150.6447 1.360477 58 60 0 0.5 0 0 0 1 
i 13 150.6488 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 150.6769 2.486806 27 60 0 0.5 0 0 0 1 
i 14 150.7297 0.3950519 106 60 0 0.5 0 0 0 1 
i 11 150.7505 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 150.7817 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 150.7817 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 150.7817 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 150.79 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 150.8378 2.325902 27 60 0 0.5 0 0 0 1 
i 10 150.8533 1.360477 32 60 0 0.5 0 0 0 1 
i 14 150.8689 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 150.8751 3.774039 101 60 0 0.5 0 0 0 1 
i 11 150.8751 1.682285 101 60 0 0.5 0 0 0 1 
i 13 150.8792 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 150.9115 1.199573 61 60 0 0.5 0 0 0 1 
i 13 150.9229 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 150.9229 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 150.9665 1.038668 58 60 0 0.5 0 0 0 1 
i 13 150.9665 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 150.981 1.521381 104 60 0 0.5 0 0 0 1 
i 11 150.981 1.360477 104 60 0 0.5 0 0 0 1 
i 13 151.0101 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 151.0101 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 151.0142 1.038668 32 60 0 0.5 0 0 0 1 
i 11 151.0682 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 151.0724 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 151.0993 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 151.0993 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 151.0993 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 151.1004 2.486806 39 60 0 0.5 0 0 0 1 
i 13 151.1596 0.3950519 27 60 0 0.5 0 0 0 1 
i 10 151.1741 1.360477 73 60 0 0.5 0 0 0 1 
i 11 151.1741 1.360477 73 60 0 0.5 0 0 0 1 
i 13 151.1969 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 151.2052 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 151.2052 0.3950519 83 60 0 0.5 0 0 0 1 
i 16 151.2052 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 151.2291 1.199573 70 60 0 0.5 0 0 0 1 
i 13 151.2302 0.3950519 29 60 0 0.5 0 0 0 1 
i 11 151.2613 2.325902 39 60 0 0.5 0 0 0 1 
i 13 151.2924 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 151.2924 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 151.3028 0.3950519 104 60 0 0.5 0 0 0 1 
i 11 151.3069 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 151.3361 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 151.39 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 151.3942 0.7168602 61 60 0 0.5 0 0 0 1 
i 13 151.4336 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 151.4336 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 151.4678 0.7168602 95 60 0 0.5 0 0 0 1 
i 10 151.4917 1.360477 82 60 0 0.5 0 0 0 1 
i 11 151.4917 1.360477 82 60 0 0.5 0 0 0 1 
i 13 151.4959 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 151.5229 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 151.5229 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 151.5229 0.3950519 92 60 0 0.5 0 0 0 1 
i 16 151.5229 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 151.5239 2.486806 51 60 0 0.5 0 0 0 1 
i 13 151.5831 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 151.6101 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 151.6537 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 151.6848 2.325902 51 60 0 0.5 0 0 0 1 
i 11 151.7118 0.7168602 70 60 0 0.5 0 0 0 1 
i 14 151.716 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 151.7741 1.360477 90 60 0 0.5 0 0 0 1 
i 11 151.7741 1.360477 90 60 0 0.5 0 0 0 1 
i 13 151.8032 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 151.8032 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 151.8032 0.3950519 27 60 0 0.5 0 0 0 1 
i 10 151.8063 2.486806 59 60 0 0.5 0 0 0 1 
i 13 151.8135 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 151.8405 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 151.8405 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 151.9091 2.64771 30 60 0 0.5 0 0 0 1 
i 11 151.9091 2.64771 30 60 0 0.5 0 0 0 1 
i 13 151.9091 0.3950519 30 60 0 0.5 0 0 0 1 
i 15 151.9091 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 151.9153 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 151.9464 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 151.9464 0.3950519 104 60 0 0.5 0 0 0 1 
i 16 151.9464 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 151.9475 2.486806 63 60 0 0.5 0 0 0 1 
i 11 151.9672 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 152.0066 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 152.0336 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 152.0762 1.199573 94 60 0 0.5 0 0 0 1 
i 13 152.0959 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 152.1084 2.325902 63 60 0 0.5 0 0 0 1 
i 13 152.1395 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 152.1395 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 152.1976 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 152.2267 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 152.2267 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 152.2298 2.486806 71 60 0 0.5 0 0 0 1 
i 13 152.2371 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 152.289 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 152.3326 2.64771 42 60 0 0.5 0 0 0 1 
i 11 152.3326 2.64771 42 60 0 0.5 0 0 0 1 
i 13 152.3326 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 152.3326 0.3950519 42 60 0 0.5 0 0 0 1 
i 15 152.3326 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 152.3388 1.360477 106 60 0 0.5 0 0 0 1 
i 11 152.3388 1.360477 106 60 0 0.5 0 0 0 1 
i 10 152.3585 1.199573 102 60 0 0.5 0 0 0 1 
i 10 152.371 2.486806 75 60 0 0.5 0 0 0 1 
i 11 152.3907 1.038668 71 60 0 0.5 0 0 0 1 
i 13 152.4302 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 152.4468 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 152.4571 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 152.4571 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 152.4841 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 152.5194 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 152.5319 2.325902 75 60 0 0.5 0 0 0 1 
i 10 152.5475 1.360477 80 60 0 0.5 0 0 0 1 
i 13 152.5527 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 152.5589 0.7168602 94 60 0 0.5 0 0 0 1 
i 11 152.6108 1.682285 59 60 0 0.5 0 0 0 1 
i 13 152.6503 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 152.6503 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 152.6503 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 152.6533 2.486806 83 60 0 0.5 0 0 0 1 
i 13 152.6606 0.3950519 106 60 0 0.5 0 0 0 1 
i 11 152.7084 1.038668 80 60 0 0.5 0 0 0 1 
i 13 152.7125 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 152.7395 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 152.7395 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 152.7676 0.7168602 68 60 0 0.5 0 0 0 1 
i 11 152.8059 1.682285 101 60 0 0.5 0 0 0 1 
i 11 152.8142 1.360477 83 60 0 0.5 0 0 0 1 
i 11 152.8412 0.7168602 102 60 0 0.5 0 0 0 1 
i 13 152.8537 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 152.8704 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 152.8807 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 152.9285 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 152.9326 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 152.9326 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 152.971 1.360477 92 60 0 0.5 0 0 0 1 
i 13 152.9762 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 153.0001 2.64771 29 60 0 0.5 0 0 0 1 
i 13 153.0302 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 153.0738 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 153.0738 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 153.0769 1.360477 95 60 0 0.5 0 0 0 1 
i 10 153.1163 2.164998 87 60 0 0.5 0 0 0 1 
i 14 153.1277 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 153.1319 1.038668 92 60 0 0.5 0 0 0 1 
i 13 153.1361 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 153.161 2.004093 29 60 0 0.5 0 0 0 1 
i 13 153.161 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 153.161 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 153.163 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 153.1766 1.521381 34 60 0 0.5 0 0 0 1 
i 13 153.1963 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 153.1963 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 153.2378 1.038668 95 60 0 0.5 0 0 0 1 
i 13 153.2772 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 153.2825 2.64771 37 60 0 0.5 0 0 0 1 
i 13 153.2939 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 153.3042 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 153.3042 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 153.3209 2.64771 70 60 0 0.5 0 0 0 1 
i 11 153.3209 2.64771 70 60 0 0.5 0 0 0 1 
i 13 153.3209 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 153.3209 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 153.3561 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 153.3945 1.360477 104 60 0 0.5 0 0 0 1 
i 10 153.4237 2.64771 41 60 0 0.5 0 0 0 1 
i 11 153.4434 2.325902 37 60 0 0.5 0 0 0 1 
i 13 153.4434 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 153.4434 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 153.4537 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 153.4973 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 153.4973 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 153.4973 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 153.5087 0.7168602 89 60 0 0.5 0 0 0 1 
i 11 153.5554 1.038668 104 60 0 0.5 0 0 0 1 
i 13 153.5596 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 153.5762 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 153.5846 2.004093 41 60 0 0.5 0 0 0 1 
i 13 153.5846 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 153.5846 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 153.599 1.038668 87 60 0 0.5 0 0 0 1 
i 13 153.6198 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 153.6198 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 153.6593 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 153.678 1.038668 71 60 0 0.5 0 0 0 1 
i 10 153.706 2.64771 49 60 0 0.5 0 0 0 1 
i 13 153.7174 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 153.7444 2.64771 82 60 0 0.5 0 0 0 1 
i 11 153.7444 2.64771 82 60 0 0.5 0 0 0 1 
i 13 153.7444 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 153.7444 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 153.7444 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 153.7714 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 153.7797 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 153.7797 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 153.8046 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 153.8399 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 153.8472 2.64771 53 60 0 0.5 0 0 0 1 
i 11 153.8669 2.325902 49 60 0 0.5 0 0 0 1 
i 13 153.8669 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 153.8669 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 153.8772 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 153.9645 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 153.9811 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 153.9998 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 154.0081 2.325902 53 60 0 0.5 0 0 0 1 
i 13 154.0081 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 154.0081 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 154.0237 1.521381 58 60 0 0.5 0 0 0 1 
i 10 154.0267 2.64771 90 60 0 0.5 0 0 0 1 
i 11 154.0267 2.64771 90 60 0 0.5 0 0 0 1 
i 13 154.0267 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 154.0267 0.3950519 90 60 0 0.5 0 0 0 1 
i 15 154.0267 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 154.087 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 154.1295 1.843189 61 60 0 0.5 0 0 0 1 
i 13 154.1409 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 154.1679 2.64771 94 60 0 0.5 0 0 0 1 
i 11 154.1679 2.64771 94 60 0 0.5 0 0 0 1 
i 13 154.1679 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 154.1679 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 154.1846 1.360477 58 60 0 0.5 0 0 0 1 
i 13 154.1846 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 154.1846 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 154.2282 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 154.2635 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 154.2707 2.64771 65 60 0 0.5 0 0 0 1 
i 11 154.2904 1.682285 61 60 0 0.5 0 0 0 1 
i 13 154.2904 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 154.2904 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 154.3029 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 154.388 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 154.3932 4.900368 32 60 0 0.5 0 0 0 1 
i 13 154.4233 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 154.4316 0.7168602 65 60 0 0.5 0 0 0 1 
i 13 154.4316 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 154.4483 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 154.4483 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 154.4483 0.3950519 29 60 0 0.5 0 0 0 1 
i 16 154.4483 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 154.4503 2.64771 102 60 0 0.5 0 0 0 1 
i 11 154.4503 2.64771 102 60 0 0.5 0 0 0 1 
i 13 154.4503 0.3950519 102 60 0 0.5 0 0 0 1 
i 15 154.4503 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 154.5105 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 154.5531 2.64771 73 60 0 0.5 0 0 0 1 
i 11 154.5541 4.57856 32 60 0 0.5 0 0 0 1 
i 13 154.5541 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 154.5541 0.3950519 32 60 0 0.5 0 0 0 1 
i 17 154.5541 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 154.5645 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 154.5914 2.64771 106 60 0 0.5 0 0 0 1 
i 11 154.5914 2.64771 106 60 0 0.5 0 0 0 1 
i 13 154.5914 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 154.5914 0.3950519 106 60 0 0.5 0 0 0 1 
i 15 154.5914 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 154.6081 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 154.6081 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 154.6517 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 154.6704 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 154.714 2.004093 73 60 0 0.5 0 0 0 1 
i 13 154.714 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 154.714 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 154.7306 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 154.7306 0.3950519 37 60 0 0.5 0 0 0 1 
i 17 154.7306 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 154.7451 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 154.8115 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 154.8282 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 154.8718 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 154.8718 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 154.8718 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 154.8718 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 154.8863 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 154.9341 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 154.9507 0.3950519 25 60 0 0.5 0 0 0 1 
i 10 154.9766 2.64771 85 60 0 0.5 0 0 0 1 
i 13 155.0316 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 155.0316 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 155.0752 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 155.0919 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 155.0939 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 155.1116 0.3950519 25 60 0 0.5 0 0 0 1 
i 11 155.1375 2.325902 85 60 0 0.5 0 0 0 1 
i 14 155.1375 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 155.1541 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 155.1541 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 155.1541 0.3950519 49 60 0 0.5 0 0 0 1 
i 17 155.1541 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 155.1686 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 155.1978 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 155.2122 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 155.2351 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 155.2517 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 155.2953 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 155.2953 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 155.2953 0.3950519 53 60 0 0.5 0 0 0 1 
i 17 155.2953 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 155.314 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 155.314 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 155.3431 1.360477 27 60 0 0.5 0 0 0 1 
i 11 155.3431 1.360477 27 60 0 0.5 0 0 0 1 
i 10 155.3462 2.486806 59 60 0 0.5 0 0 0 1 
i 13 155.3576 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 155.3731 0.7168602 78 60 0 0.5 0 0 0 1 
i 13 155.3742 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 155.397 1.360477 65 60 0 0.5 0 0 0 1 
i 13 155.4551 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 155.4551 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 155.5071 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 155.5071 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 155.5071 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 155.5071 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 155.5154 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 155.5413 2.64771 101 60 0 0.5 0 0 0 1 
i 13 155.5777 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 155.5777 0.3950519 61 60 0 0.5 0 0 0 1 
i 16 155.5777 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 155.6213 0.3950519 44 60 0 0.5 0 0 0 1 
i 10 155.6638 4.900368 68 60 0 0.5 0 0 0 1 
i 14 155.6649 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 155.6752 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 155.7022 2.325902 101 60 0 0.5 0 0 0 1 
i 13 155.7022 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 155.7022 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 155.7188 0.3950519 65 60 0 0.5 0 0 0 1 
i 17 155.7188 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 155.7272 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 155.7375 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 155.7375 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 155.7666 1.360477 39 60 0 0.5 0 0 0 1 
i 11 155.7666 1.360477 39 60 0 0.5 0 0 0 1 
i 10 155.7697 0.555956 71 60 0 0.5 0 0 0 1 
i 13 155.7811 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 155.7822 0.3950519 44 60 0 0.5 0 0 0 1 
i 11 155.8247 4.57856 68 60 0 0.5 0 0 0 1 
i 14 155.8247 0.3950519 68 60 0 0.5 0 0 0 1 
i 17 155.8247 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 155.8414 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 155.8414 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 155.8559 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 155.8725 1.360477 42 60 0 0.5 0 0 0 1 
i 11 155.8725 1.360477 42 60 0 0.5 0 0 0 1 
i 13 155.8787 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 155.8787 0.3950519 106 60 0 0.5 0 0 0 1 
i 11 155.9306 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 155.9306 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 155.9306 0.3950519 71 60 0 0.5 0 0 0 1 
i 16 155.9306 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 155.9389 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 155.9576 0.3950519 90 60 0 0.5 0 0 0 1 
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
i 13 156.1507 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 156.1902 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 156.1932 0.555956 83 60 0 0.5 0 0 0 1 
i 14 156.1943 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 156.2483 1.038668 80 60 0 0.5 0 0 0 1 
i 13 156.2483 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 156.2483 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 156.2483 0.3950519 80 60 0 0.5 0 0 0 1 
i 17 156.2483 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 156.296 1.360477 54 60 0 0.5 0 0 0 1 
i 11 156.296 1.360477 54 60 0 0.5 0 0 0 1 
i 13 156.3085 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 156.3458 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 156.3511 1.199573 51 60 0 0.5 0 0 0 1 
i 11 156.3541 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 156.3541 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 156.3541 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 156.3541 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 156.3625 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 156.3811 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 156.3988 1.521381 25 60 0 0.5 0 0 0 1 
i 10 156.405 1.360477 89 60 0 0.5 0 0 0 1 
i 10 156.4144 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 156.4144 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 156.4247 0.3950519 85 60 0 0.5 0 0 0 1 
i 17 156.4247 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 156.4683 0.3950519 68 60 0 0.5 0 0 0 1 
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
i 10 156.6137 1.360477 63 60 0 0.5 0 0 0 1 
i 11 156.6137 1.360477 63 60 0 0.5 0 0 0 1 
i 10 156.6168 2.486806 95 60 0 0.5 0 0 0 1 
i 13 156.6178 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 156.6178 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 156.6448 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 156.6718 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 156.6718 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 156.6718 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 156.6718 0.3950519 92 60 0 0.5 0 0 0 1 
i 16 156.6718 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 156.7009 1.360477 29 60 0 0.5 0 0 0 1 
i 13 156.732 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 156.7777 2.325902 95 60 0 0.5 0 0 0 1 
i 13 156.7777 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 156.7777 0.3950519 95 60 0 0.5 0 0 0 1 
i 17 156.7777 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 156.7943 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 156.8224 1.521381 37 60 0 0.5 0 0 0 1 
i 11 156.8338 0.7168602 51 60 0 0.5 0 0 0 1 
i 13 156.8379 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 156.8815 0.3950519 25 60 0 0.5 0 0 0 1 
i 15 156.8815 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 156.8919 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 156.9344 4.900368 104 60 0 0.5 0 0 0 1 
i 13 156.9355 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 156.9355 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 156.9635 2.64771 41 60 0 0.5 0 0 0 1 
i 11 156.9833 1.360477 37 60 0 0.5 0 0 0 1 
i 13 156.9894 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 156.9894 0.3950519 101 60 0 0.5 0 0 0 1 
i 17 156.9894 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 157.0144 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 157.0227 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 157.0227 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 157.0372 1.360477 75 60 0 0.5 0 0 0 1 
i 11 157.0372 1.360477 75 60 0 0.5 0 0 0 1 
i 13 157.0683 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 157.0694 2.64771 44 60 0 0.5 0 0 0 1 
i 11 157.0953 0.7168602 104 60 0 0.5 0 0 0 1 
i 13 157.0953 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 157.0953 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 157.0953 0.3950519 104 60 0 0.5 0 0 0 1 
i 16 157.0953 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 157.112 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 157.112 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 157.1244 2.325902 41 60 0 0.5 0 0 0 1 
i 13 157.1286 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 157.1286 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 157.1286 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 157.14 1.521381 46 60 0 0.5 0 0 0 1 
i 10 157.1431 1.360477 78 60 0 0.5 0 0 0 1 
i 11 157.1431 1.038668 78 60 0 0.5 0 0 0 1 
i 13 157.1556 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 157.2095 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 157.2303 2.325902 44 60 0 0.5 0 0 0 1 
i 10 157.2459 1.521381 49 60 0 0.5 0 0 0 1 
i 13 157.2615 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 157.3009 1.360477 46 60 0 0.5 0 0 0 1 
i 13 157.3051 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 157.3051 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 157.3051 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 157.359 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 157.3871 2.64771 53 60 0 0.5 0 0 0 1 
i 11 157.4068 1.038668 49 60 0 0.5 0 0 0 1 
i 13 157.4213 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 157.4379 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 157.4463 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 157.4463 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 157.4607 1.360477 87 60 0 0.5 0 0 0 1 
i 11 157.4607 1.360477 87 60 0 0.5 0 0 0 1 
i 13 157.4649 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 157.523 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 157.5252 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 157.5355 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 157.548 2.325902 53 60 0 0.5 0 0 0 1 
i 13 157.5521 0.3950519 44 60 0 0.5 0 0 0 1 
i 15 157.5521 0.3950519 44 60 0 0.5 0 0 0 1 
i 10 157.5635 1.521381 58 60 0 0.5 0 0 0 1 
i 10 157.5666 1.360477 90 60 0 0.5 0 0 0 1 
i 11 157.5666 1.360477 90 60 0 0.5 0 0 0 1 
i 13 157.5791 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 157.6227 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 157.6331 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 157.6663 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 157.6964 3.291327 80 60 0 0.5 0 0 0 1 
i 11 157.7244 1.360477 58 60 0 0.5 0 0 0 1 
i 13 157.7286 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 157.7286 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 157.7389 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 157.7556 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 157.7567 3.774039 27 60 0 0.5 0 0 0 1 
i 13 157.7722 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 157.7826 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 157.7826 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 157.8106 1.521381 65 60 0 0.5 0 0 0 1 
i 10 157.8448 1.682285 107 60 0 0.5 0 0 0 1 
i 13 157.8448 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 157.8698 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 157.8698 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 157.8698 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 157.8843 1.360477 99 60 0 0.5 0 0 0 1 
i 11 157.8843 1.360477 99 60 0 0.5 0 0 0 1 
i 14 157.8884 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 157.9176 3.613135 27 60 0 0.5 0 0 0 1 
i 13 157.9487 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 157.9715 1.360477 65 60 0 0.5 0 0 0 1 
i 13 158.0026 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 158.0463 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 158.0463 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 158.0607 3.613135 104 60 0 0.5 0 0 0 1 
i 13 158.0649 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 158.0649 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 158.0899 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 158.093 1.521381 73 60 0 0.5 0 0 0 1 
i 13 158.1085 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 158.1366 2.004093 56 60 0 0.5 0 0 0 1 
i 11 158.1666 1.360477 107 60 0 0.5 0 0 0 1 
i 11 158.1791 2.64771 80 60 0 0.5 0 0 0 1 
i 13 158.1791 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 158.1802 1.360477 39 60 0 0.5 0 0 0 1 
i 13 158.1958 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 158.2061 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 158.2061 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 158.2394 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 158.2394 0.3950519 27 60 0 0.5 0 0 0 1 
i 11 158.2539 1.360477 73 60 0 0.5 0 0 0 1 
i 13 158.2663 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 158.2933 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 158.2933 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 158.2933 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 158.3411 1.038668 39 60 0 0.5 0 0 0 1 
i 13 158.3722 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 158.3826 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 158.3992 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 158.3992 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 158.3992 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 158.4158 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 158.4158 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 158.4262 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 158.4625 1.360477 47 60 0 0.5 0 0 0 1 
i 10 158.4729 0.8777643 102 60 0 0.5 0 0 0 1 
i 14 158.4884 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 158.5134 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 158.5165 1.521381 85 60 0 0.5 0 0 0 1 
i 13 158.532 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 158.5757 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 158.5757 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 158.6037 3.774039 51 60 0 0.5 0 0 0 1 
i 13 158.6193 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 158.6234 1.038668 47 60 0 0.5 0 0 0 1 
i 11 158.6338 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 158.6577 2.64771 89 60 0 0.5 0 0 0 1 
i 13 158.6629 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 158.6629 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 158.6774 1.360477 85 60 0 0.5 0 0 0 1 
i 13 158.6899 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 158.7085 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 158.7168 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 158.7335 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 158.7335 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 158.7646 3.613135 51 60 0 0.5 0 0 0 1 
i 10 158.8124 6.187601 25 60 0 0.5 0 0 0 1 
i 11 158.8124 6.187601 25 60 0 0.5 0 0 0 1 
i 13 158.8124 0.3950519 25 60 0 0.5 0 0 0 1 
i 11 158.8186 2.325902 89 60 0 0.5 0 0 0 1 
i 13 158.8227 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 158.8227 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 158.8227 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 158.8341 1.521381 94 60 0 0.5 0 0 0 1 
i 13 158.8394 0.3950519 44 60 0 0.5 0 0 0 1 
i 14 158.8394 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 158.8497 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 158.8777 2.004093 77 60 0 0.5 0 0 0 1 
i 13 158.883 0.3950519 27 60 0 0.5 0 0 0 1 
i 10 158.8861 1.360477 59 60 0 0.5 0 0 0 1 
i 13 158.9369 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 158.9411 1.038668 56 60 0 0.5 0 0 0 1 
i 13 158.9453 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 158.9453 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 158.9556 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 158.9889 2.64771 30 60 0 0.5 0 0 0 1 
i 11 158.9889 1.360477 30 60 0 0.5 0 0 0 1 
i 13 158.9889 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 158.995 1.360477 94 60 0 0.5 0 0 0 1 
i 13 158.9992 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 158.9992 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 158.9992 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 159.0262 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 159.0272 2.164998 63 60 0 0.5 0 0 0 1 
i 11 159.0387 1.038668 77 60 0 0.5 0 0 0 1 
i 13 159.0428 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 159.047 1.038668 59 60 0 0.5 0 0 0 1 
i 10 159.0812 2.64771 101 60 0 0.5 0 0 0 1 
i 14 159.0864 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 159.1009 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 159.13 6.187601 34 60 0 0.5 0 0 0 1 
i 11 159.13 2.64771 34 60 0 0.5 0 0 0 1 
i 13 159.13 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 159.132 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 159.1404 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 159.1404 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 159.157 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 159.157 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 159.1882 2.004093 63 60 0 0.5 0 0 0 1 
i 13 159.2193 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 159.2359 6.187601 37 60 0 0.5 0 0 0 1 
i 11 159.2359 6.187601 37 60 0 0.5 0 0 0 1 
i 13 159.2359 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 159.2421 2.325902 101 60 0 0.5 0 0 0 1 
i 10 159.2577 1.521381 106 60 0 0.5 0 0 0 1 
i 10 159.2618 1.199573 97 60 0 0.5 0 0 0 1 
i 10 159.3096 1.360477 71 60 0 0.5 0 0 0 1 
i 13 159.3168 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 159.3168 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 159.3168 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 159.3605 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 159.3688 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 159.3688 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 159.4124 2.64771 42 60 0 0.5 0 0 0 1 
i 11 159.4124 2.64771 42 60 0 0.5 0 0 0 1 
i 13 159.4124 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 159.4186 1.360477 106 60 0 0.5 0 0 0 1 
i 10 159.4508 3.774039 75 60 0 0.5 0 0 0 1 
i 13 159.456 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 159.456 0.3950519 25 60 0 0.5 0 0 0 1 
i 16 159.456 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 159.4663 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 159.4705 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 159.51 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 159.51 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 159.5266 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 159.5266 0.3950519 27 60 0 0.5 0 0 0 1 
i 16 159.5266 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 159.5536 0.3950519 46 60 0 0.5 0 0 0 1 
i 10 159.5536 6.187601 46 60 0 0.5 0 0 0 1 
i 11 159.5536 6.187601 46 60 0 0.5 0 0 0 1 
i 13 159.5639 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 159.5639 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 159.5639 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 159.6117 1.038668 75 60 0 0.5 0 0 0 1 
i 13 159.6325 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 159.6325 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 159.6428 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 159.6595 6.187601 49 60 0 0.5 0 0 0 1 
i 11 159.6595 6.187601 49 60 0 0.5 0 0 0 1 
i 13 159.6595 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 159.6698 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 159.6698 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 159.6864 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 159.6864 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 159.73 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 159.7404 0.3950519 106 60 0 0.5 0 0 0 1 
i 15 159.7404 0.3950519 106 60 0 0.5 0 0 0 1 
i 11 159.7445 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 159.7737 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 159.7737 0.3950519 34 60 0 0.5 0 0 0 1 
i 16 159.7737 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 159.784 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 159.7923 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 159.8359 2.64771 54 60 0 0.5 0 0 0 1 
i 11 159.8359 1.360477 54 60 0 0.5 0 0 0 1 
i 13 159.8359 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 159.8743 3.774039 87 60 0 0.5 0 0 0 1 
i 13 159.8795 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 159.8795 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 159.8795 0.3950519 37 60 0 0.5 0 0 0 1 
i 16 159.8795 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 159.8899 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 159.9335 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 159.9335 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 159.9605 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 159.9771 6.187601 58 60 0 0.5 0 0 0 1 
i 11 159.9771 2.64771 58 60 0 0.5 0 0 0 1 
i 13 159.9771 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 160.0041 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 160.0352 1.038668 87 60 0 0.5 0 0 0 1 
i 10 160.0549 1.038668 83 60 0 0.5 0 0 0 1 
i 13 160.056 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 160.056 0.3950519 42 60 0 0.5 0 0 0 1 
i 16 160.056 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 160.0633 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 160.0663 0.3950519 97 60 0 0.5 0 0 0 1 
i 11 160.083 1.360477 61 60 0 0.5 0 0 0 1 
i 13 160.083 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 160.0996 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 160.11 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 160.11 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 160.1141 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 160.1536 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 160.1567 1.360477 95 60 0 0.5 0 0 0 1 
i 13 160.1702 0.3950519 27 60 0 0.5 0 0 0 1 
i 16 160.1972 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 160.1972 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 160.1972 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 160.2075 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 160.2117 1.199573 92 60 0 0.5 0 0 0 1 
i 11 160.2117 1.038668 92 60 0 0.5 0 0 0 1 
i 14 160.2158 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 160.2439 6.026697 61 60 0 0.5 0 0 0 1 
i 11 160.2719 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 160.2761 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 160.2978 3.774039 99 60 0 0.5 0 0 0 1 
i 13 160.3031 0.3950519 49 60 0 0.5 0 0 0 1 
i 16 160.3031 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 160.3031 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 160.3134 0.3950519 104 60 0 0.5 0 0 0 1 
i 11 160.3176 1.038668 95 60 0 0.5 0 0 0 1 
i 11 160.3259 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 160.357 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 160.357 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 160.3737 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 160.3737 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 160.384 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 160.4006 6.187601 70 60 0 0.5 0 0 0 1 
i 11 160.4006 1.360477 70 60 0 0.5 0 0 0 1 
i 13 160.4006 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 160.4173 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 160.4204 2.325902 66 60 0 0.5 0 0 0 1 
i 13 160.4276 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 160.4276 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 160.4587 3.613135 99 60 0 0.5 0 0 0 1 
i 13 160.4795 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 160.4795 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 160.4795 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 160.5065 6.187601 73 60 0 0.5 0 0 0 1 
i 11 160.5065 6.187601 73 60 0 0.5 0 0 0 1 
i 13 160.5065 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 160.5232 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 160.5376 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 160.5771 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 160.5802 1.360477 107 60 0 0.5 0 0 0 1 
i 11 160.5813 0.3950519 66 60 0 0.5 0 0 0 1 
i 10 160.5937 1.360477 39 60 0 0.5 0 0 0 1 
i 13 160.5937 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 160.5979 1.038668 30 60 0 0.5 0 0 0 1 
i 13 160.6207 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 160.6207 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 160.6207 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 160.6394 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 160.6394 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 160.683 2.64771 78 60 0 0.5 0 0 0 1 
i 11 160.683 1.360477 78 60 0 0.5 0 0 0 1 
i 13 160.683 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 160.6996 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 160.7266 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 160.7411 1.038668 107 60 0 0.5 0 0 0 1 
i 13 160.7432 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 160.7432 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 160.7805 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 160.7972 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 160.7972 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 160.7972 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 160.8138 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 160.8138 0.3950519 27 60 0 0.5 0 0 0 1 
i 10 160.8242 6.187601 82 60 0 0.5 0 0 0 1 
i 11 160.8242 6.187601 82 60 0 0.5 0 0 0 1 
i 13 160.8242 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 160.8408 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 160.8511 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 160.8511 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 160.8989 2.325902 75 60 0 0.5 0 0 0 1 
i 16 160.9031 0.3950519 66 60 0 0.5 0 0 0 1 
i 11 160.9156 1.038668 39 60 0 0.5 0 0 0 1 
i 14 160.9197 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 160.93 6.187601 85 60 0 0.5 0 0 0 1 
i 11 160.93 1.360477 85 60 0 0.5 0 0 0 1 
i 13 160.93 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 160.9467 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 160.957 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 160.957 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 161.0173 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 161.0443 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 161.0443 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 161.0443 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 161.0609 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 161.0609 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 161.0629 0.3950519 107 60 0 0.5 0 0 0 1 
i 14 161.0629 0.3950519 107 60 0 0.5 0 0 0 1 
i 10 161.1065 2.64771 90 60 0 0.5 0 0 0 1 
i 11 161.1065 2.64771 90 60 0 0.5 0 0 0 1 
i 13 161.1065 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 161.1232 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 161.1501 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 161.1501 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 161.1501 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 161.1668 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 161.1668 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 161.2207 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 161.2207 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 161.2249 1.682285 66 60 0 0.5 0 0 0 1 
i 14 161.2374 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 161.2477 6.187601 94 60 0 0.5 0 0 0 1 
i 11 161.2477 1.360477 94 60 0 0.5 0 0 0 1 
i 13 161.2477 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 161.2643 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 161.3266 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 161.3266 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 161.3266 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 161.3432 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 161.3432 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 161.3536 6.187601 97 60 0 0.5 0 0 0 1 
i 11 161.3536 6.187601 97 60 0 0.5 0 0 0 1 
i 13 161.3536 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 161.3671 3.774039 29 60 0 0.5 0 0 0 1 
i 13 161.3702 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 161.3869 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 161.4242 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 161.445 1.038668 54 60 0 0.5 0 0 0 1 
i 13 161.4678 0.3950519 82 60 0 0.5 0 0 0 1 
i 16 161.4678 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 161.473 3.774039 32 60 0 0.5 0 0 0 1 
i 13 161.4844 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 161.4844 0.3950519 46 60 0 0.5 0 0 0 1 
i 11 161.528 3.613135 29 60 0 0.5 0 0 0 1 
i 13 161.528 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 161.53 2.64771 102 60 0 0.5 0 0 0 1 
i 11 161.53 1.360477 102 60 0 0.5 0 0 0 1 
i 13 161.53 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 161.5467 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 161.5737 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 161.5737 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 161.5737 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 161.5903 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 161.5903 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 161.6339 3.613135 32 60 0 0.5 0 0 0 1 
i 13 161.6339 0.3950519 32 60 0 0.5 0 0 0 1 
i 16 161.6443 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 161.6609 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 161.6609 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 161.6712 6.187601 106 60 0 0.5 0 0 0 1 
i 11 161.6712 6.187601 106 60 0 0.5 0 0 0 1 
i 13 161.6712 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 161.6879 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 161.692 4.57856 61 60 0 0.5 0 0 0 1 
i 13 161.7045 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 161.7501 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 161.7501 0.3950519 90 60 0 0.5 0 0 0 1 
i 16 161.7501 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 161.7626 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 161.7668 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 161.7907 3.774039 41 60 0 0.5 0 0 0 1 
i 13 161.7937 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 161.8104 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 161.8643 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 161.8913 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 161.8913 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 161.8913 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 161.8965 3.774039 44 60 0 0.5 0 0 0 1 
i 13 161.908 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 161.908 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 161.9516 3.613135 41 60 0 0.5 0 0 0 1 
i 13 161.9516 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 161.9661 1.038668 87 60 0 0.5 0 0 0 1 
i 13 161.9702 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 161.9972 0.3950519 97 60 0 0.5 0 0 0 1 
i 16 161.9972 0.3950519 97 60 0 0.5 0 0 0 1 
i 11 162.0097 4.57856 70 60 0 0.5 0 0 0 1 
i 14 162.0138 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 162.0263 3.291327 34 60 0 0.5 0 0 0 1 
i 13 162.0305 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 162.0305 0.3950519 25 60 0 0.5 0 0 0 1 
i 15 162.0305 0.3950519 25 60 0 0.5 0 0 0 1 
i 11 162.0575 3.613135 44 60 0 0.5 0 0 0 1 
i 13 162.0575 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 162.0678 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 162.0678 0.3950519 99 60 0 0.5 0 0 0 1 
i 16 162.0678 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 162.0844 0.7168602 63 60 0 0.5 0 0 0 1 
i 14 162.0844 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 162.1114 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 162.128 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 162.1717 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 162.1717 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 162.1717 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 162.1737 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 162.1737 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 162.1903 0.3950519 66 60 0 0.5 0 0 0 1 
i 10 162.2142 3.774039 53 60 0 0.5 0 0 0 1 
i 13 162.2173 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 162.2339 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 162.2775 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 162.2775 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 162.2775 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 162.292 1.038668 78 60 0 0.5 0 0 0 1 
i 13 162.3148 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 162.3148 0.3950519 106 60 0 0.5 0 0 0 1 
i 16 162.3148 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 162.3201 3.774039 56 60 0 0.5 0 0 0 1 
i 14 162.3315 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 162.3481 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 162.3751 3.613135 53 60 0 0.5 0 0 0 1 
i 13 162.3751 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 162.3937 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 162.4062 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 162.4374 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 162.4374 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 162.454 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 162.454 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 162.454 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 162.481 3.613135 56 60 0 0.5 0 0 0 1 
i 13 162.481 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 162.508 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 162.508 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 162.5349 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 162.5391 4.57856 85 60 0 0.5 0 0 0 1 
i 13 162.5516 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 162.5952 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 162.5952 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 162.5952 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 162.6138 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 162.6377 3.774039 65 60 0 0.5 0 0 0 1 
i 13 162.6408 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 162.6575 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 162.6741 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 162.7011 0.3950519 44 60 0 0.5 0 0 0 1 
i 14 162.7011 0.3950519 44 60 0 0.5 0 0 0 1 
i 15 162.7011 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 162.7114 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 162.7436 3.774039 68 60 0 0.5 0 0 0 1 
i 13 162.755 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 162.755 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 162.7717 0.3950519 46 60 0 0.5 0 0 0 1 
i 15 162.7717 0.3950519 46 60 0 0.5 0 0 0 1 
i 11 162.7986 3.613135 65 60 0 0.5 0 0 0 1 
i 13 162.7986 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 162.8153 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 162.8173 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 162.8567 4.57856 94 60 0 0.5 0 0 0 1 
i 14 162.8609 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 162.8734 3.291327 58 60 0 0.5 0 0 0 1 
i 13 162.8775 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 162.8775 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 162.8775 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 162.9045 3.613135 68 60 0 0.5 0 0 0 1 
i 13 162.9045 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 162.9212 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 162.9315 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 162.9315 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 162.9585 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 162.9751 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 162.9917 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 163.0187 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 163.0187 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 163.0187 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 163.0374 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 163.0374 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 163.0613 3.774039 77 60 0 0.5 0 0 0 1 
i 13 163.081 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 163.0976 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 163.1246 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 163.1246 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 163.1246 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 163.1391 1.038668 102 60 0 0.5 0 0 0 1 
i 10 163.1671 3.774039 80 60 0 0.5 0 0 0 1 
i 14 163.1785 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 163.1952 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 163.1952 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 163.2222 3.613135 77 60 0 0.5 0 0 0 1 
i 13 163.2222 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 163.2388 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 163.2533 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 163.2844 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 163.2844 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 163.3011 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 163.3011 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 163.3177 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 163.3177 0.3950519 25 60 0 0.5 0 0 0 1 
i 11 163.328 3.613135 80 60 0 0.5 0 0 0 1 
i 13 163.328 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 163.3447 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 163.355 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 163.355 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 163.3986 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 163.4153 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 163.4422 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 163.4422 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 163.4422 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 163.4589 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 163.4589 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 163.4609 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 163.4848 3.774039 89 60 0 0.5 0 0 0 1 
i 13 163.5045 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 163.5212 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 163.5481 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 163.5481 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 163.5481 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 163.5648 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 163.5648 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 163.5907 3.774039 92 60 0 0.5 0 0 0 1 
i 13 163.6021 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 163.6021 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 163.6187 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 163.6187 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 163.6354 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 163.6354 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 163.6457 3.613135 89 60 0 0.5 0 0 0 1 
i 13 163.6457 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 163.6623 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 163.7246 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 163.7246 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 163.7246 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 163.7412 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 163.7412 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 163.7516 3.613135 92 60 0 0.5 0 0 0 1 
i 13 163.7516 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 163.7682 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 163.8222 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 163.8388 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 163.8658 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 163.8658 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 163.8658 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 163.8824 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 163.8824 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 163.9083 3.613135 101 60 0 0.5 0 0 0 1 
i 13 163.928 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 163.9447 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 163.9613 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 163.9717 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 163.9717 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 163.9717 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 163.9883 0.3950519 44 60 0 0.5 0 0 0 1 
i 14 163.9883 0.3950519 44 60 0 0.5 0 0 0 1 
i 10 164.0142 3.613135 104 60 0 0.5 0 0 0 1 
i 13 164.0422 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 164.0422 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 164.0422 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 164.0589 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 164.0589 0.3950519 46 60 0 0.5 0 0 0 1 
i 11 164.0692 3.291327 101 60 0 0.5 0 0 0 1 
i 13 164.0692 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 164.0859 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 164.1025 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 164.1481 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 164.1481 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 164.1648 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 164.1648 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 164.1751 3.291327 104 60 0 0.5 0 0 0 1 
i 13 164.1751 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 164.1917 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 164.2084 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 164.2457 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 164.2623 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 164.279 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 164.2893 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 164.2893 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 164.2893 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 164.306 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 164.306 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 164.3682 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 164.3849 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 164.3952 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 164.3952 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 164.3952 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 164.4118 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 164.4118 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 164.4658 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 164.4658 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 164.4824 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 164.4824 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 164.5094 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 164.526 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 164.5717 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 164.5717 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 164.5717 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 164.5883 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 164.5883 0.3950519 61 60 0 0.5 0 0 0 1 
i 2 164.6049 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 164.6049 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 164.6049 0.3950519 25 60 0 0.5 0 0 0 1 
i 15 164.6049 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 164.6153 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 164.6319 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 164.6859 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 164.7025 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 164.7128 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 164.7128 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 164.7128 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 164.7295 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 164.7295 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 164.7461 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 164.7461 0.3950519 29 60 0 0.5 0 0 0 1 
i 15 164.7461 0.3950519 29 60 0 0.5 0 0 0 1 
i 17 164.7461 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 164.7917 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 164.8084 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 164.8187 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 164.8187 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 164.8187 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 164.8354 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 164.8354 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 164.852 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 164.852 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 164.852 0.3950519 32 60 0 0.5 0 0 0 1 
i 16 164.852 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 164.8893 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 164.8893 0.3950519 106 60 0 0.5 0 0 0 1 
i 15 164.8893 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 164.906 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 164.906 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 164.9226 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 164.9226 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 164.9329 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 164.9496 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 165.0118 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 165.0118 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 165.0285 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 165.0285 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 165.0285 0.3950519 37 60 0 0.5 0 0 0 1 
i 16 165.0285 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 165.0388 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 165.0554 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 165.1094 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 165.126 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 165.153 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 165.153 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 165.1697 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 165.1697 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 165.1697 0.3950519 41 60 0 0.5 0 0 0 1 
i 17 165.1697 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 165.2153 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 165.2319 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 165.2589 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 165.2589 0.3950519 80 60 0 0.5 0 0 0 1 
i 1 165.2755 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 165.2755 0.3950519 44 60 0 0.5 0 0 0 1 
i 14 165.2755 0.3950519 44 60 0 0.5 0 0 0 1 
i 15 165.2755 0.3950519 44 60 0 0.5 0 0 0 1 
i 11 165.317 0.3950519 109 60 0 0.5 0 0 0 1 
i 13 165.3295 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 165.3295 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 165.3461 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 165.3461 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 165.3565 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 165.3731 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 165.4354 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 165.4354 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 165.452 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 165.452 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 165.452 0.3950519 49 60 0 0.5 0 0 0 1 
i 16 165.452 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 165.4623 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 165.479 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 165.5329 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 165.5496 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 165.5765 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 165.5765 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 165.5932 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 165.5932 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 165.5932 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 165.5932 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 165.6388 2.164998 109 60 0 0.5 0 0 0 1 
i 13 165.6388 0.3950519 109 60 0 0.5 0 0 0 1 
i 13 165.6554 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 165.6824 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 165.6824 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 165.6991 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 165.6991 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 165.6991 0.3950519 56 60 0 0.5 0 0 0 1 
i 18 165.6991 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 165.753 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 165.753 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 165.7697 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 165.7697 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 165.7697 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 165.7966 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 165.8589 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 165.8589 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 165.8755 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 165.8755 0.3950519 61 60 0 0.5 0 0 0 1 
i 17 165.8755 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 165.9025 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 165.9606 1.682285 109 60 0 0.5 0 0 0 1 
i 13 165.9731 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 166.0001 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 166.0001 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 166.0167 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 166.0167 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 166.0167 0.3950519 65 60 0 0.5 0 0 0 1 
i 16 166.0167 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 166.079 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 166.106 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 166.106 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 166.1226 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 166.1226 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 166.1226 0.3950519 68 60 0 0.5 0 0 0 1 
i 16 166.1226 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 166.1765 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 166.1765 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 166.1932 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 166.1932 0.3950519 70 60 0 0.5 0 0 0 1 
i 17 166.1932 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 166.2202 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 166.2824 0.3950519 109 60 0 0.5 0 0 0 1 
i 13 166.2991 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 166.2991 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 166.2991 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 166.326 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 166.3966 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 166.4402 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 166.4402 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 166.4402 0.3950519 77 60 0 0.5 0 0 0 1 
i 18 166.4402 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 166.5025 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 166.5461 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 166.5461 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 166.5461 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 166.5461 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 166.6167 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 166.6167 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 166.6167 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 166.6437 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 166.7226 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 166.7226 0.3950519 85 60 0 0.5 0 0 0 1 
i 16 166.7226 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 166.7496 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 166.8202 0.3950519 106 60 0 0.5 0 0 0 1 
i 1 166.8638 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 166.8638 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 166.8638 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 166.8638 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 166.926 0.3950519 109 60 0 0.5 0 0 0 1 
i 13 166.9697 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 166.9697 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 166.9697 0.3950519 92 60 0 0.5 0 0 0 1 
i 17 166.9697 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 167.0402 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 167.0402 0.3950519 94 60 0 0.5 0 0 0 1 
i 16 167.0402 0.3950519 94 60 0 0.5 0 0 0 1 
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
i 10 167.3226 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 167.3226 0.3950519 102 60 0 0.5 0 0 0 1 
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
