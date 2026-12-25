<CsoundSynthesizer>
<CsMeta shader>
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
<CsMeta before>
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
<CsMeta controls>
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
<CsMeta score>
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
<CsMeta prompt>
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
i 10 2.682582 1.360477 65 60 0 0.5 0 0 0 1 
i 11 2.843486 1.038668 65 60 0 0.5 0 0 0 1 
i 13 3.165295 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 3.465734 0.7168602 69 60 0 0.5 0 0 0 1 
i 11 3.626638 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 3.774027 2.64771 64 60 0 0.5 0 0 0 1 
i 15 3.774027 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 3.878679 2.64771 67 60 0 0.5 0 0 0 1 
i 11 3.878679 2.64771 67 60 0 0.5 0 0 0 1 
i 13 3.878679 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 3.878679 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 4.095836 1.682285 64 60 0 0.5 0 0 0 1 
i 13 4.417644 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 4.522295 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 5.061261 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 5.165912 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 5.165912 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 5.704877 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 5.809528 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 6.026686 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 6.222473 1.360477 65 60 0 0.5 0 0 0 1 
i 10 6.362008 1.360477 69 60 0 0.5 0 0 0 1 
i 11 6.383378 1.038668 65 60 0 0.5 0 0 0 1 
i 13 6.383378 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 6.383378 0.3950519 65 60 0 0.5 0 0 0 1 
i 16 6.383378 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 6.522912 1.038668 69 60 0 0.5 0 0 0 1 
i 14 6.522912 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 6.522912 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 7.026994 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 7.166529 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 7.313919 1.360477 64 60 0 0.5 0 0 0 1 
i 11 7.313919 1.360477 64 60 0 0.5 0 0 0 1 
i 10 7.41857 2.64771 67 60 0 0.5 0 0 0 1 
i 11 7.41857 2.64771 67 60 0 0.5 0 0 0 1 
i 13 7.635727 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 7.635727 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 7.740378 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 7.740378 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 8.279344 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 8.383995 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 8.475132 3.452231 65 60 0 0.5 0 0 0 1 
i 11 8.636036 3.291327 65 60 0 0.5 0 0 0 1 
i 13 8.957844 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 8.957844 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 8.957844 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 9.027611 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 9.027611 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 9.027611 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 9.601461 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 9.671228 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 9.727481 1.360477 64 60 0 0.5 0 0 0 1 
i 11 9.888385 1.038668 64 60 0 0.5 0 0 0 1 
i 10 9.9019 1.360477 69 60 0 0.5 0 0 0 1 
i 11 10.0628 1.038668 69 60 0 0.5 0 0 0 1 
i 14 10.21019 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 10.24508 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 10.24508 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 10.38461 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 10.38461 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 10.88869 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 10.95846 1.038668 67 60 0 0.5 0 0 0 1 
i 11 10.95846 1.038668 67 60 0 0.5 0 0 0 1 
i 13 10.95846 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 11.10585 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 11.2589 1.199573 71 60 0 0.5 0 0 0 1 
i 11 11.4198 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 11.42766 0.7168602 62 60 0 0.5 0 0 0 1 
i 17 11.42766 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 11.53231 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 11.53231 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 11.53231 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 11.60208 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 11.60208 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 11.60208 0.3950519 67 60 0 0.5 0 0 0 1 
i 17 11.74161 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 11.74947 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 11.98014 1.521381 64 60 0 0.5 0 0 0 1 
i 11 12.06342 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 12.14104 1.360477 64 60 0 0.5 0 0 0 1 
i 13 12.14104 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 12.15456 1.521381 69 60 0 0.5 0 0 0 1 
i 11 12.31546 1.360477 69 60 0 0.5 0 0 0 1 
i 13 12.31546 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 12.78466 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 12.78466 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 12.95908 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 12.95908 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 13.1976 1.360477 62 60 0 0.5 0 0 0 1 
i 10 13.30226 1.360477 65 60 0 0.5 0 0 0 1 
i 13 13.35851 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 13.37202 1.360477 67 60 0 0.5 0 0 0 1 
i 11 13.46316 1.038668 65 60 0 0.5 0 0 0 1 
i 13 13.46316 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 13.51156 1.360477 71 60 0 0.5 0 0 0 1 
i 11 13.53293 1.038668 67 60 0 0.5 0 0 0 1 
i 13 13.53293 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 13.67246 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 13.68032 0.7168602 62 60 0 0.5 0 0 0 1 
i 11 13.99427 0.7168602 71 60 0 0.5 0 0 0 1 
i 14 14.00213 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 14.00213 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 14.10678 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 14.17654 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 14.31608 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 14.31608 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 14.3937 7.31393 64 60 0 0.5 0 0 0 1 
i 11 14.3937 2.969518 64 60 0 0.5 0 0 0 1 
i 10 14.56812 3.774039 69 60 0 0.5 0 0 0 1 
i 11 14.56812 3.613135 69 60 0 0.5 0 0 0 1 
i 13 14.71551 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 14.88993 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 15.35913 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 15.35913 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 15.53354 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 15.53354 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 15.87672 2.325902 65 60 0 0.5 0 0 0 1 
i 13 16.00274 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 16.17716 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 16.35944 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 16.64636 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 16.64636 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 16.64636 0.3950519 64 60 0 0.5 0 0 0 1 
i 16 16.68124 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 16.82078 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 16.82078 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 16.82078 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 16.82078 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 17.00305 1.038668 65 60 0 0.5 0 0 0 1 
i 13 17.28998 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 17.32486 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 17.46439 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 17.61178 3.934943 64 60 0 0.5 0 0 0 1 
i 13 17.93359 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 17.93359 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 18.03824 3.774039 67 60 0 0.5 0 0 0 1 
i 11 18.03824 3.613135 67 60 0 0.5 0 0 0 1 
i 13 18.03824 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 18.03824 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 18.17778 4.900368 71 60 0 0.5 0 0 0 1 
i 11 18.17778 4.900368 71 60 0 0.5 0 0 0 1 
i 14 18.17778 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 18.57721 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 18.68186 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 18.8214 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 19.08129 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 19.22083 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 19.22083 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 19.22083 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 19.2422 2.325902 60 60 0 0.5 0 0 0 1 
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
i 13 20.36852 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 20.50806 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 20.50806 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 20.61271 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 20.61271 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 20.75225 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 20.75225 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 21.01214 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 21.15168 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 21.25633 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 21.39586 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 21.40372 1.360477 62 60 0 0.5 0 0 0 1 
i 11 21.40372 1.360477 62 60 0 0.5 0 0 0 1 
i 10 21.50837 0.7168602 65 60 0 0.5 0 0 0 1 
i 11 21.50837 0.7168602 65 60 0 0.5 0 0 0 1 
i 10 21.6479 0.7168602 69 60 0 0.5 0 0 0 1 
i 11 21.6479 0.7168602 69 60 0 0.5 0 0 0 1 
i 13 21.72553 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 21.72553 0.3950519 62 60 0 0.5 0 0 0 1 
i 16 21.72553 0.3950519 62 60 0 0.5 0 0 0 1 
i 18 21.72553 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 21.83018 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 21.83018 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 21.83018 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 21.96971 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 21.96971 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 21.96971 0.3950519 69 60 0 0.5 0 0 0 1 
i 16 21.96971 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 22.03948 0.3950519 71 60 0 0.5 0 0 0 1 
i 18 22.03948 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 22.36914 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 22.46028 1.360477 60 60 0 0.5 0 0 0 1 
i 11 22.62118 1.038668 60 60 0 0.5 0 0 0 1 
i 13 22.6831 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 22.77423 1.360477 69 60 0 0.5 0 0 0 1 
i 10 22.87888 1.360477 72 60 0 0.5 0 0 0 1 
i 11 22.93514 1.038668 69 60 0 0.5 0 0 0 1 
i 13 22.94299 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 22.94299 0.3950519 60 60 0 0.5 0 0 0 1 
i 11 23.03979 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 23.25694 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 23.3616 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 23.65637 5.061272 62 60 0 0.5 0 0 0 1 
i 11 23.65637 3.934943 62 60 0 0.5 0 0 0 1 
i 13 23.65637 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 23.6834 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 23.97033 3.613135 71 60 0 0.5 0 0 0 1 
i 13 23.97033 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 24.07498 5.061272 74 60 0 0.5 0 0 0 1 
i 11 24.07498 1.360477 74 60 0 0.5 0 0 0 1 
i 13 24.07498 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 24.29214 2.325902 71 60 0 0.5 0 0 0 1 
i 13 24.29999 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 24.29999 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 24.29999 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 24.61394 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 24.61394 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 24.7186 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 24.94361 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 25.25756 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 25.36221 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 25.58722 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 25.58722 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 25.68402 3.291327 74 60 0 0.5 0 0 0 1 
i 13 25.90118 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 25.90118 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 26.00583 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 26.23084 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 26.31412 6.026697 69 60 0 0.5 0 0 0 1 
i 11 26.47503 1.360477 69 60 0 0.5 0 0 0 1 
i 13 26.47503 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 26.54479 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 26.64945 0.3950519 74 60 0 0.5 0 0 0 1 
i 16 26.76981 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 26.8666 0.7168602 71 60 0 0.5 0 0 0 1 
i 13 26.87446 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 26.87446 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 26.87446 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 26.93071 1.682285 59 60 0 0.5 0 0 0 1 
i 13 27.11864 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 27.18841 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 27.18841 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 27.29306 0.3950519 74 60 0 0.5 0 0 0 1 
i 16 27.29306 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 27.41342 1.038668 59 60 0 0.5 0 0 0 1 
i 13 27.41342 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 27.51807 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 27.76226 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 27.83988 0.7168602 62 60 0 0.5 0 0 0 1 
i 13 27.93668 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 28.05704 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 28.08407 4.256752 69 60 0 0.5 0 0 0 1 
i 14 28.16169 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 28.30908 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 28.40588 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 28.41373 3.613135 60 60 0 0.5 0 0 0 1 
i 11 28.41373 3.613135 60 60 0 0.5 0 0 0 1 
i 10 28.46999 3.452231 57 60 0 0.5 0 0 0 1 
i 10 28.55327 3.613135 64 60 0 0.5 0 0 0 1 
i 11 28.55327 3.613135 64 60 0 0.5 0 0 0 1 
i 13 28.5803 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 28.5803 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 28.63089 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 28.73554 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 28.83234 3.613135 72 60 0 0.5 0 0 0 1 
i 11 28.83234 3.613135 72 60 0 0.5 0 0 0 1 
i 13 28.87508 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 28.9527 2.969518 57 60 0 0.5 0 0 0 1 
i 13 29.04949 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 29.15414 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 29.27451 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 29.27451 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 29.37916 0.3950519 60 60 0 0.5 0 0 0 1 
i 15 29.37916 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 29.51869 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 29.51869 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 29.69311 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 29.69311 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 29.79776 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 29.79776 0.3950519 72 60 0 0.5 0 0 0 1 
i 15 29.79776 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 29.91812 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 30.02277 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 30.16231 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 30.33673 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 30.44138 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 30.56174 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 30.56174 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 30.66639 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 30.66639 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 30.80593 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 30.80593 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 30.90272 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 30.98034 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 30.98034 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 31.08499 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 31.08499 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 31.20536 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 31.22453 1.360477 76 60 0 0.5 0 0 0 1 
i 14 31.22453 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 31.31001 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 31.44954 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 31.54634 1.038668 76 60 0 0.5 0 0 0 1 
i 13 31.62396 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 31.72861 0.3950519 72 60 0 0.5 0 0 0 1 
i 10 31.75784 1.521381 59 60 0 0.5 0 0 0 1 
i 10 31.86249 2.64771 62 60 0 0.5 0 0 0 1 
i 13 31.86815 0.3950519 76 60 0 0.5 0 0 0 1 
i 11 31.91874 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 31.91874 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 31.91874 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 31.91874 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 32.02339 2.004093 62 60 0 0.5 0 0 0 1 
i 13 32.02339 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 32.02339 0.3950519 62 60 0 0.5 0 0 0 1 
i 16 32.02339 0.3950519 62 60 0 0.5 0 0 0 1 
i 17 32.02339 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 32.17644 1.521381 71 60 0 0.5 0 0 0 1 
i 10 32.28109 2.64771 74 60 0 0.5 0 0 0 1 
i 11 32.33734 1.360477 71 60 0 0.5 0 0 0 1 
i 13 32.33734 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 32.33734 0.3950519 71 60 0 0.5 0 0 0 1 
i 16 32.33734 0.3950519 71 60 0 0.5 0 0 0 1 
i 17 32.33734 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 32.442 0.7168602 74 60 0 0.5 0 0 0 1 
i 13 32.442 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 32.442 0.3950519 74 60 0 0.5 0 0 0 1 
i 15 32.442 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 32.56236 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 32.57587 0.7168602 64 60 0 0.5 0 0 0 1 
i 13 32.66701 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 32.88416 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 32.9753 2.486806 57 60 0 0.5 0 0 0 1 
i 13 32.98096 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 33.00233 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 33.05858 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 33.08561 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 33.13621 2.325902 57 60 0 0.5 0 0 0 1 
i 14 33.13621 0.3950519 57 60 0 0.5 0 0 0 1 
i 11 33.16323 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 33.25437 1.360477 65 60 0 0.5 0 0 0 1 
i 13 33.31062 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 33.39391 2.486806 69 60 0 0.5 0 0 0 1 
i 11 33.40742 1.360477 74 60 0 0.5 0 0 0 1 
i 14 33.41528 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 33.52778 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 33.55481 2.325902 69 60 0 0.5 0 0 0 1 
i 13 33.55481 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 33.55481 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 33.68869 0.7168602 59 60 0 0.5 0 0 0 1 
i 14 33.72923 0.3950519 74 60 0 0.5 0 0 0 1 
i 11 33.73708 0.7168602 65 60 0 0.5 0 0 0 1 
i 13 33.77982 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 33.95424 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 34.05889 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 34.19843 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 34.34582 1.360477 64 60 0 0.5 0 0 0 1 
i 11 34.34582 1.360477 64 60 0 0.5 0 0 0 1 
i 13 34.37285 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 34.42344 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 34.42344 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 34.45047 3.774039 67 60 0 0.5 0 0 0 1 
i 11 34.45047 1.038668 67 60 0 0.5 0 0 0 1 
i 11 34.62489 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 34.66762 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 34.66762 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 34.66762 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 34.76442 1.360477 76 60 0 0.5 0 0 0 1 
i 11 34.76442 1.360477 76 60 0 0.5 0 0 0 1 
i 13 34.77228 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 34.78579 1.199573 72 60 0 0.5 0 0 0 1 
i 14 34.84204 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 34.84204 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 34.94669 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 35.06706 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 35.08623 0.3950519 76 60 0 0.5 0 0 0 1 
i 15 35.08623 0.3950519 76 60 0 0.5 0 0 0 1 
i 11 35.2685 0.7168602 72 60 0 0.5 0 0 0 1 
i 10 35.29773 2.64771 59 60 0 0.5 0 0 0 1 
i 13 35.31124 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 35.40238 5.061272 62 60 0 0.5 0 0 0 1 
i 13 35.41589 0.3950519 67 60 0 0.5 0 0 0 1 
i 11 35.45863 2.325902 59 60 0 0.5 0 0 0 1 
i 13 35.48566 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 35.50703 5.061272 65 60 0 0.5 0 0 0 1 
i 11 35.56328 2.325902 62 60 0 0.5 0 0 0 1 
i 13 35.59031 0.3950519 72 60 0 0.5 0 0 0 1 
i 11 35.66793 4.900368 65 60 0 0.5 0 0 0 1 
i 10 35.71633 2.64771 71 60 0 0.5 0 0 0 1 
i 13 35.72985 0.3950519 76 60 0 0.5 0 0 0 1 
i 11 35.7377 2.325902 67 60 0 0.5 0 0 0 1 
i 13 35.78044 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 35.78044 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 35.82098 5.061272 74 60 0 0.5 0 0 0 1 
i 11 35.87724 2.325902 71 60 0 0.5 0 0 0 1 
i 13 35.88509 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 35.88509 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 35.98189 3.613135 74 60 0 0.5 0 0 0 1 
i 14 35.98974 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 36.05951 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 36.19904 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 36.19904 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 36.3037 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 36.3037 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 36.42406 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 36.52871 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 36.63336 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 36.70313 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 36.84266 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 36.94731 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 37.06767 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 37.06767 0.3950519 59 60 0 0.5 0 0 0 1 
i 16 37.06767 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 37.17232 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 37.17232 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 37.17232 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 37.27697 0.3950519 65 60 0 0.5 0 0 0 1 
i 16 37.27697 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 37.34674 0.3950519 67 60 0 0.5 0 0 0 1 
i 16 37.34674 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 37.48628 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 37.48628 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 37.48628 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 37.59093 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 37.59093 0.3950519 74 60 0 0.5 0 0 0 1 
i 16 37.59093 0.3950519 74 60 0 0.5 0 0 0 1 
i 10 37.64152 3.774039 57 60 0 0.5 0 0 0 1 
i 11 37.64152 3.613135 57 60 0 0.5 0 0 0 1 
i 13 37.64152 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 37.74617 3.774039 60 60 0 0.5 0 0 0 1 
i 13 37.81594 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 37.92059 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 38.06013 3.774039 69 60 0 0.5 0 0 0 1 
i 11 38.06013 3.613135 69 60 0 0.5 0 0 0 1 
i 13 38.06013 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 38.06798 0.3950519 60 60 0 0.5 0 0 0 1 
i 11 38.13775 2.325902 62 60 0 0.5 0 0 0 1 
i 10 38.16478 3.774039 72 60 0 0.5 0 0 0 1 
i 11 38.16478 3.613135 72 60 0 0.5 0 0 0 1 
i 13 38.16478 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 38.23454 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 38.28514 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 38.28514 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 38.38979 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 38.45956 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 38.56421 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 38.56421 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 38.70374 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 38.70374 0.3950519 69 60 0 0.5 0 0 0 1 
i 11 38.7116 2.64771 60 60 0 0.5 0 0 0 1 
i 13 38.80839 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 38.80839 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 38.87816 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 38.92875 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 38.98281 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 39.03341 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 39.10317 0.3950519 62 60 0 0.5 0 0 0 1 
i 10 39.14372 1.682285 77 60 0 0.5 0 0 0 1 
i 13 39.20782 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 39.34736 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 39.45201 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 39.52178 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 39.57237 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 39.57237 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 39.57237 0.3950519 57 60 0 0.5 0 0 0 1 
i 11 39.62643 1.360477 77 60 0 0.5 0 0 0 1 
i 13 39.62643 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 39.67702 0.3950519 60 60 0 0.5 0 0 0 1 
i 15 39.67702 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 39.74679 0.3950519 62 60 0 0.5 0 0 0 1 
i 15 39.74679 0.3950519 62 60 0 0.5 0 0 0 1 
i 11 39.84359 1.038668 74 60 0 0.5 0 0 0 1 
i 13 39.85144 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 39.85144 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 39.85144 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 39.98532 2.486806 55 60 0 0.5 0 0 0 1 
i 13 39.99098 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 39.99098 0.3950519 69 60 0 0.5 0 0 0 1 
i 15 39.99098 0.3950519 69 60 0 0.5 0 0 0 1 
i 13 40.09563 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 40.09563 0.3950519 72 60 0 0.5 0 0 0 1 
i 15 40.09563 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 40.14622 0.3950519 55 60 0 0.5 0 0 0 1 
i 14 40.16539 0.3950519 74 60 0 0.5 0 0 0 1 
i 15 40.16539 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 40.21599 0.3950519 57 60 0 0.5 0 0 0 1 
i 13 40.27005 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 40.29927 2.486806 64 60 0 0.5 0 0 0 1 
i 13 40.32064 0.3950519 60 60 0 0.5 0 0 0 1 
i 10 40.40392 2.486806 67 60 0 0.5 0 0 0 1 
i 11 40.46017 2.325902 64 60 0 0.5 0 0 0 1 
i 13 40.46017 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 40.46803 2.004093 55 60 0 0.5 0 0 0 1 
i 11 40.56483 2.325902 67 60 0 0.5 0 0 0 1 
i 13 40.56483 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 40.63459 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 40.71787 3.774039 76 60 0 0.5 0 0 0 1 
i 13 40.73924 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 40.78984 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 40.8596 0.3950519 57 60 0 0.5 0 0 0 1 
i 14 40.8596 0.3950519 57 60 0 0.5 0 0 0 1 
i 11 40.87878 3.613135 76 60 0 0.5 0 0 0 1 
i 13 40.87878 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 40.96426 0.3950519 60 60 0 0.5 0 0 0 1 
i 14 40.96426 0.3950519 60 60 0 0.5 0 0 0 1 
i 13 41.10379 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 41.10379 0.3950519 64 60 0 0.5 0 0 0 1 
i 13 41.20844 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 41.20844 0.3950519 67 60 0 0.5 0 0 0 1 
i 10 41.25118 1.360477 59 60 0 0.5 0 0 0 1 
i 11 41.25118 1.360477 59 60 0 0.5 0 0 0 1 
i 13 41.27821 0.3950519 69 60 0 0.5 0 0 0 1 
i 14 41.27821 0.3950519 69 60 0 0.5 0 0 0 1 
i 10 41.35583 1.360477 62 60 0 0.5 0 0 0 1 
i 11 41.35583 1.360477 62 60 0 0.5 0 0 0 1 
i 13 41.38286 0.3950519 72 60 0 0.5 0 0 0 1 
i 14 41.38286 0.3950519 72 60 0 0.5 0 0 0 1 
i 13 41.43345 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 41.5224 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 41.5224 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 41.57299 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 41.66979 1.360477 71 60 0 0.5 0 0 0 1 
i 11 41.66979 1.360477 71 60 0 0.5 0 0 0 1 
i 13 41.67764 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 41.74741 0.3950519 64 60 0 0.5 0 0 0 1 
i 10 41.77444 1.360477 74 60 0 0.5 0 0 0 1 
i 11 41.77444 1.360477 74 60 0 0.5 0 0 0 1 
i 13 41.85206 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 41.99159 0.3950519 71 60 0 0.5 0 0 0 1 
i 1 42.07707 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 42.07707 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 42.09624 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 42.16601 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 42.21661 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 42.21661 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 42.21661 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 42.27286 1.521381 56 60 0 0.5 0 0 0 1 
i 13 42.32126 0.3950519 62 60 0 0.5 0 0 0 1 
i 14 42.32126 0.3950519 62 60 0 0.5 0 0 0 1 
i 16 42.32126 0.3950519 62 60 0 0.5 0 0 0 1 
i 17 42.32126 0.3950519 62 60 0 0.5 0 0 0 1 
i 13 42.39102 0.3950519 64 60 0 0.5 0 0 0 1 
i 14 42.39102 0.3950519 64 60 0 0.5 0 0 0 1 
i 15 42.39102 0.3950519 64 60 0 0.5 0 0 0 1 
i 11 42.43376 1.360477 56 60 0 0.5 0 0 0 1 
i 13 42.49568 0.3950519 67 60 0 0.5 0 0 0 1 
i 14 42.49568 0.3950519 67 60 0 0.5 0 0 0 1 
i 15 42.49568 0.3950519 67 60 0 0.5 0 0 0 1 
i 13 42.63521 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 42.63521 0.3950519 71 60 0 0.5 0 0 0 1 
i 16 42.63521 0.3950519 71 60 0 0.5 0 0 0 1 
i 17 42.63521 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 42.73986 0.3950519 74 60 0 0.5 0 0 0 1 
i 14 42.73986 0.3950519 74 60 0 0.5 0 0 0 1 
i 15 42.73986 0.3950519 74 60 0 0.5 0 0 0 1 
i 13 42.75557 0.3950519 56 60 0 0.5 0 0 0 1 
i 1 42.80963 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 42.80963 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 43.39919 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 43.39919 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 43.45325 0.3950519 76 60 0 0.5 0 0 0 1 
i 10 43.49032 6.026697 54 60 0 0.5 0 0 0 1 
i 10 43.62986 1.360477 58 60 0 0.5 0 0 0 1 
i 11 43.65123 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 43.79076 1.038668 58 60 0 0.5 0 0 0 1 
i 13 43.97304 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 44.09686 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 44.09686 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 44.11257 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 44.29265 1.360477 77 60 0 0.5 0 0 0 1 
i 11 44.29484 3.613135 54 60 0 0.5 0 0 0 1 
i 11 44.45355 1.038668 77 60 0 0.5 0 0 0 1 
i 15 44.61665 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 44.68642 1.360477 56 60 0 0.5 0 0 0 1 
i 11 44.68642 0.7168602 56 60 0 0.5 0 0 0 1 
i 13 44.68642 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 44.68642 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 44.77536 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 45.26027 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 45.33004 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 45.34921 4.900368 75 60 0 0.5 0 0 0 1 
i 11 45.34921 0.7168602 75 60 0 0.5 0 0 0 1 
i 13 45.34921 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 45.45386 4.900368 78 60 0 0.5 0 0 0 1 
i 11 45.45386 3.291327 78 60 0 0.5 0 0 0 1 
i 14 45.45386 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 45.45386 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 45.65185 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 45.88252 3.774039 58 60 0 0.5 0 0 0 1 
i 13 45.90389 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 45.90389 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 45.99283 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 46.04342 3.613135 58 60 0 0.5 0 0 0 1 
i 14 46.04342 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 46.09748 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 46.31464 3.934943 75 60 0 0.5 0 0 0 1 
i 13 46.5475 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 46.63644 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 46.68704 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 46.7411 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 46.7411 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 47.19112 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 47.19112 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 47.28006 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 47.33065 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 47.33065 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 47.33065 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 47.38471 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 47.83474 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 47.92368 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 47.92368 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 47.97427 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 48.02833 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 48.02833 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 48.02833 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 48.15654 1.360477 54 60 0 0.5 0 0 0 1 
i 14 48.47835 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 48.56729 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 48.61789 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 48.61789 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 48.67195 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 48.99375 1.360477 78 60 0 0.5 0 0 0 1 
i 13 49.12197 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 49.21091 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 49.21091 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 49.24799 2.64771 53 60 0 0.5 0 0 0 1 
i 13 49.2615 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 49.31556 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 49.35264 3.452231 56 60 0 0.5 0 0 0 1 
i 11 49.40889 2.325902 53 60 0 0.5 0 0 0 1 
i 11 49.51355 3.291327 56 60 0 0.5 0 0 0 1 
i 13 49.7307 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 49.7307 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 49.83535 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 49.83535 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 49.83535 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 49.85453 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 49.90512 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 49.95918 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 50.0852 2.64771 77 60 0 0.5 0 0 0 1 
i 10 50.22693 1.843189 58 60 0 0.5 0 0 0 1 
i 11 50.22693 1.038668 58 60 0 0.5 0 0 0 1 
i 11 50.2461 2.325902 77 60 0 0.5 0 0 0 1 
i 13 50.37432 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 50.47897 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 50.56791 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 50.56791 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 50.56791 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 50.67256 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 50.75019 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 50.83347 2.004093 80 60 0 0.5 0 0 0 1 
i 10 50.91109 1.682285 73 60 0 0.5 0 0 0 1 
i 13 51.01794 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 51.01794 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 51.12259 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 51.12259 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 51.19235 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 51.19235 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 51.21153 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 51.31618 1.360477 80 60 0 0.5 0 0 0 1 
i 13 51.31618 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 51.3938 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 51.51416 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 51.69644 1.360477 54 60 0 0.5 0 0 0 1 
i 11 51.69644 1.360477 54 60 0 0.5 0 0 0 1 
i 13 51.69644 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 51.71561 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 51.7662 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 51.85514 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 51.85514 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 51.87085 1.199573 59 60 0 0.5 0 0 0 1 
i 11 51.87085 1.360477 59 60 0 0.5 0 0 0 1 
i 13 51.87085 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 51.9598 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 52.03742 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 52.34005 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 52.34005 0.3950519 54 60 0 0.5 0 0 0 1 
i 17 52.34005 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 52.40982 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 52.40982 0.3950519 56 60 0 0.5 0 0 0 1 
i 16 52.40982 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 52.42899 1.199573 75 60 0 0.5 0 0 0 1 
i 11 52.42899 1.360477 75 60 0 0.5 0 0 0 1 
i 13 52.42899 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 52.51447 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 52.51447 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 52.53365 1.360477 78 60 0 0.5 0 0 0 1 
i 11 52.53365 1.360477 78 60 0 0.5 0 0 0 1 
i 13 52.53365 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 52.78788 6.187601 53 60 0 0.5 0 0 0 1 
i 11 52.94879 2.64771 53 60 0 0.5 0 0 0 1 
i 13 52.94879 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 52.9623 1.360477 58 60 0 0.5 0 0 0 1 
i 13 53.07261 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 53.07261 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 53.07261 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 53.1232 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 53.17726 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 53.17726 0.3950519 78 60 0 0.5 0 0 0 1 
i 16 53.17726 0.3950519 78 60 0 0.5 0 0 0 1 
i 17 53.17726 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 53.44501 0.7168602 58 60 0 0.5 0 0 0 1 
i 10 53.48556 1.360477 73 60 0 0.5 0 0 0 1 
i 13 53.5924 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 53.5924 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 53.64646 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 53.72974 2.64771 80 60 0 0.5 0 0 0 1 
i 14 53.76682 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 53.89065 2.325902 80 60 0 0.5 0 0 0 1 
i 13 53.89065 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 53.96827 0.7168602 73 60 0 0.5 0 0 0 1 
i 10 54.00535 1.360477 51 60 0 0.5 0 0 0 1 
i 10 54.12351 1.521381 59 60 0 0.5 0 0 0 1 
i 11 54.12351 1.360477 59 60 0 0.5 0 0 0 1 
i 13 54.16625 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 54.23602 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 54.29008 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 54.44532 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 54.48806 0.7168602 51 60 0 0.5 0 0 0 1 
i 13 54.53426 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 54.53426 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 54.68165 1.521381 75 60 0 0.5 0 0 0 1 
i 11 54.68165 1.360477 75 60 0 0.5 0 0 0 1 
i 13 54.87964 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 54.87964 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 54.87964 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 55.00346 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 55.08894 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 55.08894 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 55.14519 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 55.17788 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 55.23633 1.360477 54 60 0 0.5 0 0 0 1 
i 11 55.23633 1.038668 54 60 0 0.5 0 0 0 1 
i 10 55.37586 1.360477 58 60 0 0.5 0 0 0 1 
i 11 55.37586 1.360477 58 60 0 0.5 0 0 0 1 
i 13 55.52325 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 55.64708 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 55.64708 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 55.69767 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 55.8215 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 55.8215 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 55.8215 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 55.84506 2.325902 53 60 0 0.5 0 0 0 1 
i 10 55.89912 1.360477 73 60 0 0.5 0 0 0 1 
i 11 55.89912 1.360477 73 60 0 0.5 0 0 0 1 
i 10 56.03865 3.774039 77 60 0 0.5 0 0 0 1 
i 10 56.07354 1.360477 78 60 0 0.5 0 0 0 1 
i 11 56.07354 1.360477 78 60 0 0.5 0 0 0 1 
i 14 56.16687 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 56.20175 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 56.20175 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 56.21307 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 56.22093 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 56.25801 3.774039 51 60 0 0.5 0 0 0 1 
i 13 56.34129 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 56.34129 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 56.36046 2.64771 77 60 0 0.5 0 0 0 1 
i 13 56.36046 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 56.37398 1.199573 82 60 0 0.5 0 0 0 1 
i 13 56.39534 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 56.41891 3.613135 51 60 0 0.5 0 0 0 1 
i 10 56.43242 2.64771 56 60 0 0.5 0 0 0 1 
i 13 56.53488 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 56.53708 3.774039 59 60 0 0.5 0 0 0 1 
i 11 56.59333 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 56.69798 1.360477 59 60 0 0.5 0 0 0 1 
i 13 56.74072 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 56.81049 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 56.85669 0.7168602 82 60 0 0.5 0 0 0 1 
i 13 56.86454 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 56.86454 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 56.91514 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 57.00408 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 57.01979 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 57.03896 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 57.03896 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 57.09521 3.774039 75 60 0 0.5 0 0 0 1 
i 14 57.1785 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 57.23694 1.682285 56 60 0 0.5 0 0 0 1 
i 11 57.25612 3.613135 75 60 0 0.5 0 0 0 1 
i 10 57.26963 2.64771 80 60 0 0.5 0 0 0 1 
i 13 57.38433 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 57.38433 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 57.43054 2.325902 80 60 0 0.5 0 0 0 1 
i 13 57.4541 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 57.4541 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 57.4541 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 57.55875 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 57.57793 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 57.64769 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 57.6634 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 57.6634 0.3950519 59 60 0 0.5 0 0 0 1 
i 16 57.6634 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 57.75235 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 58.02795 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 58.09772 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 58.12475 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 58.20237 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 58.22154 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 58.22154 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 58.22154 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 58.28565 2.164998 63 60 0 0.5 0 0 0 1 
i 13 58.29131 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 58.30702 1.360477 59 60 0 0.5 0 0 0 1 
i 13 58.30702 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 58.39596 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 58.39596 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 58.39596 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 58.39596 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 58.41953 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 58.67157 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 58.67157 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 58.76836 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 58.77622 3.613135 54 60 0 0.5 0 0 0 1 
i 11 58.77622 3.613135 54 60 0 0.5 0 0 0 1 
i 14 58.77622 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 58.86516 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 58.91575 3.613135 58 60 0 0.5 0 0 0 1 
i 11 58.91575 3.613135 58 60 0 0.5 0 0 0 1 
i 13 58.91575 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 58.91575 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 58.93493 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 58.95064 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 59.03958 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 59.09017 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 59.25674 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 59.31518 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 59.41198 1.038668 63 60 0 0.5 0 0 0 1 
i 13 59.41984 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 59.50878 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 59.50878 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 59.55937 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 59.59425 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 59.61343 3.613135 78 60 0 0.5 0 0 0 1 
i 11 59.61343 3.613135 78 60 0 0.5 0 0 0 1 
i 14 59.61343 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 59.73379 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 59.75296 3.613135 82 60 0 0.5 0 0 0 1 
i 11 59.75296 3.613135 82 60 0 0.5 0 0 0 1 
i 13 59.75296 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 59.75296 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 59.86766 3.130422 53 60 0 0.5 0 0 0 1 
i 11 59.91606 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 60.02857 2.969518 53 60 0 0.5 0 0 0 1 
i 13 60.02857 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 60.02857 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 60.02857 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 60.06345 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 60.06345 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 60.14673 4.900368 61 60 0 0.5 0 0 0 1 
i 13 60.15239 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 60.20299 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 60.20299 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 60.20299 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 60.25704 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 60.30764 0.7168602 61 60 0 0.5 0 0 0 1 
i 13 60.30764 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 60.39658 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 60.56534 3.130422 73 60 0 0.5 0 0 0 1 
i 13 60.67218 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 60.70487 3.130422 77 60 0 0.5 0 0 0 1 
i 13 60.70707 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 60.72624 2.969518 73 60 0 0.5 0 0 0 1 
i 13 60.72624 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 60.72624 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 60.72624 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 60.8466 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 60.86578 2.969518 77 60 0 0.5 0 0 0 1 
i 13 60.86578 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 60.86578 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 60.86578 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 60.90066 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 60.90066 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 60.95125 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 61.0402 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 61.0402 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 61.0402 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 61.27306 3.613135 61 60 0 0.5 0 0 0 1 
i 13 61.3158 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 61.3158 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 61.35069 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 61.35069 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 61.36986 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 61.49022 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 61.49022 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 61.50939 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 61.54428 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 61.59487 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 61.65898 2.969518 49 60 0 0.5 0 0 0 1 
i 13 61.68381 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 61.81988 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 61.95942 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 61.9943 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 62.01348 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 62.01348 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 62.13384 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 62.14169 1.038668 49 60 0 0.5 0 0 0 1 
i 13 62.15301 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 62.15301 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 62.18789 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 62.18789 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 62.22497 0.8777643 56 60 0 0.5 0 0 0 1 
i 13 62.23849 0.3950519 61 60 0 0.5 0 0 0 1 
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
i 10 62.74823 6.026697 71 60 0 0.5 0 0 0 1 
i 13 62.79663 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 62.81234 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 62.81234 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 62.81234 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 62.83151 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 62.8821 0.3950519 61 60 0 0.5 0 0 0 1 
i 18 62.8821 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 62.90913 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 62.97105 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 63.06218 0.8777643 80 60 0 0.5 0 0 0 1 
i 13 63.10712 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 63.16683 2.64771 83 60 0 0.5 0 0 0 1 
i 11 63.22309 0.7168602 80 60 0 0.5 0 0 0 1 
i 18 63.23094 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 63.30071 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 63.30071 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 63.30071 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 63.32774 1.038668 83 60 0 0.5 0 0 0 1 
i 11 63.42892 1.038668 49 60 0 0.5 0 0 0 1 
i 13 63.44024 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 63.44024 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 63.44024 0.3950519 77 60 0 0.5 0 0 0 1 
i 17 63.44024 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 63.52572 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 63.5449 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 63.5449 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 63.5449 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 63.5449 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 63.55275 1.682285 71 60 0 0.5 0 0 0 1 
i 10 63.72936 1.038668 53 60 0 0.5 0 0 0 1 
i 14 63.75073 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 63.87456 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 63.89027 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 64.10523 1.360477 73 60 0 0.5 0 0 0 1 
i 13 64.16934 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 64.16934 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 64.21208 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 64.26613 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 64.29316 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 64.46412 4.900368 51 60 0 0.5 0 0 0 1 
i 11 64.46412 4.900368 51 60 0 0.5 0 0 0 1 
i 13 64.46412 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 64.51817 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 64.58794 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 64.61497 1.038668 83 60 0 0.5 0 0 0 1 
i 14 64.83213 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 64.88272 4.900368 63 60 0 0.5 0 0 0 1 
i 11 64.88272 3.934943 63 60 0 0.5 0 0 0 1 
i 13 64.88272 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 64.90975 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 64.93678 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 65.10773 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 65.10773 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 65.15394 0.555956 80 60 0 0.5 0 0 0 1 
i 11 65.15394 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 65.16179 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 65.30133 4.900368 75 60 0 0.5 0 0 0 1 
i 11 65.30133 1.360477 75 60 0 0.5 0 0 0 1 
i 13 65.30133 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 65.4836 2.325902 71 60 0 0.5 0 0 0 1 
i 13 65.52634 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 65.52634 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 65.52634 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 65.54551 6.187601 82 60 0 0.5 0 0 0 1 
i 11 65.54551 6.187601 82 60 0 0.5 0 0 0 1 
i 13 65.54551 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 65.75135 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 65.80541 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 65.80541 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 65.94494 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 66.16995 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 66.18913 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 66.18913 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 66.38492 4.095847 83 60 0 0.5 0 0 0 1 
i 13 66.39497 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 66.39497 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 66.44902 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 66.57505 4.739464 70 60 0 0.5 0 0 0 1 
i 13 66.58856 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 66.73595 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 66.81357 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 66.81357 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 66.83275 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 66.86763 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 66.91037 3.291327 75 60 0 0.5 0 0 0 1 
i 13 67.03858 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 67.05776 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 67.09264 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 67.18944 1.038668 83 60 0 0.5 0 0 0 1 
i 14 67.23218 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 67.37957 1.682285 70 60 0 0.5 0 0 0 1 
i 13 67.45719 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 67.47636 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 67.47636 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 67.6822 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 67.6822 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 67.6822 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 67.70137 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 67.73626 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 67.87579 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 67.96127 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 68.05807 0.7168602 71 60 0 0.5 0 0 0 1 
i 13 68.1008 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 68.1008 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 68.1008 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 68.11998 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 68.12217 1.521381 59 60 0 0.5 0 0 0 1 
i 13 68.15486 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 68.32582 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 68.34499 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 68.37987 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 68.37987 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 68.47667 2.004093 83 60 0 0.5 0 0 0 1 
i 13 68.51941 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 68.51941 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 68.60489 1.038668 59 60 0 0.5 0 0 0 1 
i 13 68.60489 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 68.74442 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 68.7636 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 68.7636 0.3950519 82 60 0 0.5 0 0 0 1 
i 16 68.7636 0.3950519 82 60 0 0.5 0 0 0 1 
i 16 68.79848 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 68.96943 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 68.96943 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 68.98861 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 69.06057 1.521381 49 60 0 0.5 0 0 0 1 
i 11 69.06623 0.7168602 63 60 0 0.5 0 0 0 1 
i 13 69.16303 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 69.2001 1.521381 53 60 0 0.5 0 0 0 1 
i 11 69.22147 1.360477 49 60 0 0.5 0 0 0 1 
i 13 69.2485 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 69.31042 2.004093 70 60 0 0.5 0 0 0 1 
i 11 69.36101 1.360477 53 60 0 0.5 0 0 0 1 
i 10 69.37452 1.521381 58 60 0 0.5 0 0 0 1 
i 14 69.38804 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 69.40721 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 69.4421 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 69.47917 1.521381 61 60 0 0.5 0 0 0 1 
i 11 69.53543 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 69.54328 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 69.63222 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 69.64008 1.360477 61 60 0 0.5 0 0 0 1 
i 13 69.68282 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 69.77961 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 69.80664 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 69.80664 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 69.85724 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 69.89778 1.521381 73 60 0 0.5 0 0 0 1 
i 10 69.94052 1.199573 65 60 0 0.5 0 0 0 1 
i 13 69.96189 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 70.05083 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 70.05083 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 70.05868 1.360477 73 60 0 0.5 0 0 0 1 
i 13 70.08571 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 70.08571 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 70.17904 0.7168602 58 60 0 0.5 0 0 0 1 
i 13 70.1869 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 70.1869 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 70.1869 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 70.27584 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 70.32643 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 70.32643 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 70.32643 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 70.38049 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 70.41757 2.486806 51 60 0 0.5 0 0 0 1 
i 11 70.42323 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 70.50085 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 70.50085 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 70.57847 2.325902 51 60 0 0.5 0 0 0 1 
i 13 70.6055 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 70.6055 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 70.63819 1.199573 85 60 0 0.5 0 0 0 1 
i 13 70.69445 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 70.69664 2.486806 59 60 0 0.5 0 0 0 1 
i 15 70.74504 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 70.7991 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 70.83618 2.486806 63 60 0 0.5 0 0 0 1 
i 11 70.85754 2.325902 59 60 0 0.5 0 0 0 1 
i 13 70.90028 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 70.91946 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 70.91946 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 70.99708 2.325902 63 60 0 0.5 0 0 0 1 
i 10 71.01059 2.486806 68 60 0 0.5 0 0 0 1 
i 13 71.02411 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 71.02411 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 71.02411 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 71.11525 2.486806 71 60 0 0.5 0 0 0 1 
i 11 71.1209 0.7168602 85 60 0 0.5 0 0 0 1 
i 11 71.1715 1.682285 68 60 0 0.5 0 0 0 1 
i 13 71.17935 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 71.25478 2.486806 75 60 0 0.5 0 0 0 1 
i 11 71.27615 2.325902 71 60 0 0.5 0 0 0 1 
i 13 71.31889 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 71.33806 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 71.33806 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 71.33806 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 71.41568 2.325902 75 60 0 0.5 0 0 0 1 
i 10 71.4292 2.486806 80 60 0 0.5 0 0 0 1 
i 10 71.48765 1.360477 54 60 0 0.5 0 0 0 1 
i 13 71.49331 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 71.53385 2.486806 83 60 0 0.5 0 0 0 1 
i 13 71.5439 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 71.5439 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 71.5901 2.325902 80 60 0 0.5 0 0 0 1 
i 13 71.59796 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 71.64855 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 71.67338 2.486806 87 60 0 0.5 0 0 0 1 
i 11 71.69475 2.325902 83 60 0 0.5 0 0 0 1 
i 13 71.73749 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 71.82297 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 71.82297 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 71.83429 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 71.91191 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 71.9625 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 71.9625 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 71.97036 1.038668 54 60 0 0.5 0 0 0 1 
i 13 72.01656 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 72.13692 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 72.1561 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 72.18752 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 72.24157 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 72.24157 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 72.38111 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 72.38111 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 72.46659 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 72.47791 1.682285 87 60 0 0.5 0 0 0 1 
i 13 72.55553 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 72.55553 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 72.60046 1.360477 49 60 0 0.5 0 0 0 1 
i 13 72.60612 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 72.66018 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 72.66018 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 72.74 1.521381 53 60 0 0.5 0 0 0 1 
i 11 72.76137 1.360477 49 60 0 0.5 0 0 0 1 
i 13 72.76137 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 72.76137 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 72.76137 0.3950519 49 60 0 0.5 0 0 0 1 
i 17 72.76137 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 72.78054 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 72.79971 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 72.80757 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 72.88519 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 72.9009 1.360477 53 60 0 0.5 0 0 0 1 
i 13 72.9009 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 72.9009 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 72.9009 0.3950519 53 60 0 0.5 0 0 0 1 
i 17 72.9009 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 72.91441 1.521381 58 60 0 0.5 0 0 0 1 
i 10 72.96847 4.417656 78 60 0 0.5 0 0 0 1 
i 10 73.01907 0.555956 61 60 0 0.5 0 0 0 1 
i 13 73.02473 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 73.07532 0.7168602 58 60 0 0.5 0 0 0 1 
i 13 73.07532 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 73.07532 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 73.07532 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 73.10235 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 73.1586 1.521381 65 60 0 0.5 0 0 0 1 
i 11 73.17997 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 73.17997 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 73.17997 0.3950519 61 60 0 0.5 0 0 0 1 
i 16 73.17997 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 73.19914 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 73.30033 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 73.3038 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 73.31951 1.360477 65 60 0 0.5 0 0 0 1 
i 14 73.31951 0.3950519 65 60 0 0.5 0 0 0 1 
i 17 73.31951 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 73.33302 1.521381 70 60 0 0.5 0 0 0 1 
i 10 73.43767 1.521381 73 60 0 0.5 0 0 0 1 
i 13 73.44333 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 73.45119 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 73.49392 1.360477 70 60 0 0.5 0 0 0 1 
i 13 73.49392 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 73.49392 0.3950519 70 60 0 0.5 0 0 0 1 
i 16 73.49392 0.3950519 70 60 0 0.5 0 0 0 1 
i 17 73.49392 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 73.54452 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 73.59857 0.7168602 73 60 0 0.5 0 0 0 1 
i 13 73.59857 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 73.59857 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 73.59857 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 73.62214 0.3950519 46 60 0 0.5 0 0 0 1 
i 11 73.62214 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 73.71894 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 73.75162 0.555956 82 60 0 0.5 0 0 0 1 
i 17 73.77299 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 73.81793 1.360477 47 60 0 0.5 0 0 0 1 
i 10 73.85628 1.521381 85 60 0 0.5 0 0 0 1 
i 11 73.91253 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 73.91253 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 73.91253 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 73.91253 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 73.95746 1.360477 51 60 0 0.5 0 0 0 1 
i 13 73.96312 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 73.97883 0.7168602 47 60 0 0.5 0 0 0 1 
i 11 74.01718 1.360477 85 60 0 0.5 0 0 0 1 
i 13 74.01718 0.3950519 85 60 0 0.5 0 0 0 1 
i 17 74.01718 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 74.04074 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 74.06211 2.486806 54 60 0 0.5 0 0 0 1 
i 11 74.0948 1.682285 78 60 0 0.5 0 0 0 1 
i 13 74.11837 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 74.11837 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 74.13754 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 74.22302 1.038668 54 60 0 0.5 0 0 0 1 
i 13 74.22302 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 74.22302 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 74.23653 1.360477 59 60 0 0.5 0 0 0 1 
i 13 74.24219 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 74.37607 1.360477 63 60 0 0.5 0 0 0 1 
i 11 74.39744 1.038668 59 60 0 0.5 0 0 0 1 
i 14 74.39744 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 74.41661 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 74.44017 0.7168602 51 60 0 0.5 0 0 0 1 
i 11 74.53697 1.038668 63 60 0 0.5 0 0 0 1 
i 13 74.53697 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 74.53697 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 74.55049 1.360477 68 60 0 0.5 0 0 0 1 
i 11 74.564 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 74.62245 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 74.6608 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 74.71139 1.038668 68 60 0 0.5 0 0 0 1 
i 13 74.71139 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 74.71139 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 74.76198 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 74.79467 1.360477 75 60 0 0.5 0 0 0 1 
i 13 74.86663 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 74.90937 1.360477 46 60 0 0.5 0 0 0 1 
i 11 74.90937 1.360477 46 60 0 0.5 0 0 0 1 
i 11 74.95558 1.038668 75 60 0 0.5 0 0 0 1 
i 14 74.95558 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 75.01402 2.486806 49 60 0 0.5 0 0 0 1 
i 11 75.01402 1.038668 49 60 0 0.5 0 0 0 1 
i 13 75.04105 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 75.06023 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 75.12999 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 75.15356 2.486806 53 60 0 0.5 0 0 0 1 
i 11 75.15356 1.038668 53 60 0 0.5 0 0 0 1 
i 13 75.18059 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 75.21328 1.360477 87 60 0 0.5 0 0 0 1 
i 15 75.23118 0.3950519 46 60 0 0.5 0 0 0 1 
i 10 75.2909 1.038668 80 60 0 0.5 0 0 0 1 
i 10 75.32798 1.360477 58 60 0 0.5 0 0 0 1 
i 11 75.32798 1.360477 58 60 0 0.5 0 0 0 1 
i 13 75.33583 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 75.33583 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 75.35501 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 75.37418 1.038668 87 60 0 0.5 0 0 0 1 
i 13 75.37418 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 75.37418 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 75.47537 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 75.47537 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 75.51025 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 75.57216 2.486806 65 60 0 0.5 0 0 0 1 
i 11 75.57216 2.325902 65 60 0 0.5 0 0 0 1 
i 13 75.59919 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 75.64979 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 75.64979 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 75.70384 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 75.74658 1.360477 70 60 0 0.5 0 0 0 1 
i 11 75.74658 1.360477 70 60 0 0.5 0 0 0 1 
i 11 75.77361 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 75.77361 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 75.83206 0.7168602 54 60 0 0.5 0 0 0 1 
i 10 75.85123 2.486806 73 60 0 0.5 0 0 0 1 
i 11 75.85123 2.325902 73 60 0 0.5 0 0 0 1 
i 13 75.8748 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 75.89397 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 75.89397 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 75.89397 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 75.97945 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 76.0178 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 76.02565 1.360477 78 60 0 0.5 0 0 0 1 
i 13 76.06839 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 76.06839 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 76.06839 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 76.07059 2.64771 47 60 0 0.5 0 0 0 1 
i 13 76.11898 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 76.16519 1.360477 82 60 0 0.5 0 0 0 1 
i 11 76.16519 1.038668 82 60 0 0.5 0 0 0 1 
i 13 76.17304 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 76.17304 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 76.23149 2.325902 47 60 0 0.5 0 0 0 1 
i 10 76.26984 2.486806 85 60 0 0.5 0 0 0 1 
i 11 76.26984 2.325902 85 60 0 0.5 0 0 0 1 
i 13 76.2934 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 76.30126 1.038668 49 60 0 0.5 0 0 0 1 
i 15 76.31258 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 76.34746 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 76.34746 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 76.38454 4.900368 56 60 0 0.5 0 0 0 1 
i 11 76.44079 1.038668 53 60 0 0.5 0 0 0 1 
i 10 76.47348 2.004093 77 60 0 0.5 0 0 0 1 
i 13 76.48699 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 76.48919 2.64771 59 60 0 0.5 0 0 0 1 
i 13 76.53759 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 76.54544 1.038668 56 60 0 0.5 0 0 0 1 
i 13 76.5533 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 76.5533 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 76.59165 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 76.59165 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 76.59165 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 76.62307 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 76.65009 2.004093 59 60 0 0.5 0 0 0 1 
i 13 76.71201 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 76.7626 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 76.7626 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 76.80314 2.164998 68 60 0 0.5 0 0 0 1 
i 13 76.81666 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 76.90779 2.64771 71 60 0 0.5 0 0 0 1 
i 11 76.95619 1.360477 77 60 0 0.5 0 0 0 1 
i 13 76.95619 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 76.96405 2.004093 68 60 0 0.5 0 0 0 1 
i 13 76.9719 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 76.9719 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 76.99108 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 77.04167 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 77.0687 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 77.13061 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 77.1812 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 77.1812 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 77.19691 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 77.20257 0.7168602 61 60 0 0.5 0 0 0 1 
i 10 77.22175 4.900368 80 60 0 0.5 0 0 0 1 
i 13 77.23526 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 77.28586 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 77.28586 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 77.33645 1.521381 51 60 0 0.5 0 0 0 1 
i 11 77.33645 1.360477 51 60 0 0.5 0 0 0 1 
i 13 77.33645 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 77.38265 4.57856 80 60 0 0.5 0 0 0 1 
i 14 77.39051 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 77.4411 1.521381 54 60 0 0.5 0 0 0 1 
i 11 77.4411 1.360477 54 60 0 0.5 0 0 0 1 
i 13 77.4411 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 77.46027 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 77.46027 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 77.51087 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 77.59981 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 77.59981 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 77.61552 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 77.64821 2.325902 83 60 0 0.5 0 0 0 1 
i 13 77.70446 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 77.70446 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 77.71232 1.682285 71 60 0 0.5 0 0 0 1 
i 10 77.75505 1.521381 63 60 0 0.5 0 0 0 1 
i 11 77.75505 1.360477 63 60 0 0.5 0 0 0 1 
i 13 77.75505 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 77.80911 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 77.83268 3.291327 56 60 0 0.5 0 0 0 1 
i 13 77.84053 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 77.84053 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 77.87888 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 77.87888 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 77.92947 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 77.98007 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 77.98007 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 77.98007 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 78.02061 1.360477 66 60 0 0.5 0 0 0 1 
i 13 78.03412 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 78.08472 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 78.08472 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 78.08472 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 78.13092 1.038668 83 60 0 0.5 0 0 0 1 
i 16 78.15448 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 78.17366 1.521381 75 60 0 0.5 0 0 0 1 
i 11 78.17366 1.360477 75 60 0 0.5 0 0 0 1 
i 13 78.17366 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 78.18151 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 78.25914 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 78.25914 0.3950519 59 60 0 0.5 0 0 0 1 
i 16 78.25914 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 78.27831 1.521381 78 60 0 0.5 0 0 0 1 
i 11 78.27831 1.360477 78 60 0 0.5 0 0 0 1 
i 13 78.27831 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 78.34808 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 78.39867 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 78.39867 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 78.39867 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 78.44926 1.360477 46 60 0 0.5 0 0 0 1 
i 13 78.44926 0.3950519 46 60 0 0.5 0 0 0 1 
i 16 78.50332 0.3950519 66 60 0 0.5 0 0 0 1 
i 10 78.55392 1.360477 49 60 0 0.5 0 0 0 1 
i 11 78.55392 1.360477 49 60 0 0.5 0 0 0 1 
i 13 78.55392 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 78.57309 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 78.57309 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 78.57309 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 78.59226 1.521381 87 60 0 0.5 0 0 0 1 
i 11 78.59226 1.360477 87 60 0 0.5 0 0 0 1 
i 13 78.59226 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 78.67774 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 78.69345 1.360477 53 60 0 0.5 0 0 0 1 
i 11 78.69345 1.360477 53 60 0 0.5 0 0 0 1 
i 13 78.69345 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 78.77107 1.038668 46 60 0 0.5 0 0 0 1 
i 13 78.7981 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 78.81728 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 78.81728 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 78.81728 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 78.82513 0.3950519 66 60 0 0.5 0 0 0 1 
i 11 78.86787 1.360477 58 60 0 0.5 0 0 0 1 
i 13 78.86787 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 78.92193 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 78.92193 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 78.92193 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 78.97252 1.360477 61 60 0 0.5 0 0 0 1 
i 13 78.97252 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 78.99169 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 78.99169 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 79.02877 1.038668 58 60 0 0.5 0 0 0 1 
i 14 79.09288 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 79.09634 0.3950519 83 60 0 0.5 0 0 0 1 
i 16 79.09634 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 79.11205 1.360477 65 60 0 0.5 0 0 0 1 
i 11 79.11205 1.360477 65 60 0 0.5 0 0 0 1 
i 13 79.11205 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 79.19753 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 79.19753 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 79.21671 2.486806 68 60 0 0.5 0 0 0 1 
i 11 79.21671 2.325902 68 60 0 0.5 0 0 0 1 
i 13 79.21671 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 79.23588 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 79.23588 0.3950519 87 60 0 0.5 0 0 0 1 
i 15 79.23588 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 79.28647 1.360477 70 60 0 0.5 0 0 0 1 
i 13 79.28647 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 79.29433 1.038668 61 60 0 0.5 0 0 0 1 
i 13 79.33707 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 79.33707 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 79.39112 1.360477 73 60 0 0.5 0 0 0 1 
i 11 79.39112 1.360477 73 60 0 0.5 0 0 0 1 
i 13 79.39112 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 79.41815 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 79.44172 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 79.44172 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 79.51149 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 79.53066 1.360477 77 60 0 0.5 0 0 0 1 
i 11 79.53066 1.360477 77 60 0 0.5 0 0 0 1 
i 13 79.53066 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 79.60828 1.038668 70 60 0 0.5 0 0 0 1 
i 10 79.61048 1.360477 47 60 0 0.5 0 0 0 1 
i 14 79.61614 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 79.63531 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 79.70508 1.360477 82 60 0 0.5 0 0 0 1 
i 11 79.70508 1.360477 82 60 0 0.5 0 0 0 1 
i 13 79.70508 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 79.75001 1.360477 51 60 0 0.5 0 0 0 1 
i 13 79.75567 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 79.75567 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 79.77138 1.038668 47 60 0 0.5 0 0 0 1 
i 13 79.77138 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 79.80973 1.360477 85 60 0 0.5 0 0 0 1 
i 13 79.80973 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 79.85466 3.774039 54 60 0 0.5 0 0 0 1 
i 13 79.86032 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 79.86032 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 79.91092 1.038668 51 60 0 0.5 0 0 0 1 
i 13 79.91092 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 79.93009 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 80.01557 3.613135 54 60 0 0.5 0 0 0 1 
i 13 80.01557 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 80.02908 1.360477 59 60 0 0.5 0 0 0 1 
i 13 80.03474 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 80.03474 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 80.08533 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 80.13154 1.038668 85 60 0 0.5 0 0 0 1 
i 10 80.16862 1.360477 63 60 0 0.5 0 0 0 1 
i 13 80.17428 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 80.17428 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 80.18999 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 80.27327 3.774039 66 60 0 0.5 0 0 0 1 
i 13 80.27893 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 80.27893 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 80.32952 1.038668 63 60 0 0.5 0 0 0 1 
i 13 80.32952 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 80.34869 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 80.34869 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 80.415 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 80.415 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 80.43417 0.3950519 66 60 0 0.5 0 0 0 1 
i 10 80.44769 1.360477 71 60 0 0.5 0 0 0 1 
i 14 80.45335 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 80.50394 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 80.51179 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 80.55453 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 80.55453 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 80.55453 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 80.58722 1.360477 75 60 0 0.5 0 0 0 1 
i 11 80.60859 1.038668 71 60 0 0.5 0 0 0 1 
i 13 80.60859 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 80.65918 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 80.65918 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 80.69187 3.774039 78 60 0 0.5 0 0 0 1 
i 10 80.70192 3.774039 46 60 0 0.5 0 0 0 1 
i 11 80.70192 3.613135 46 60 0 0.5 0 0 0 1 
i 13 80.72895 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 80.72895 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 80.74812 1.038668 75 60 0 0.5 0 0 0 1 
i 13 80.74812 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 80.75598 3.291327 66 60 0 0.5 0 0 0 1 
i 10 80.80657 2.64771 49 60 0 0.5 0 0 0 1 
i 11 80.80657 2.64771 49 60 0 0.5 0 0 0 1 
i 14 80.8336 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 80.8336 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 80.85278 3.613135 78 60 0 0.5 0 0 0 1 
i 13 80.85278 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 80.86629 1.360477 83 60 0 0.5 0 0 0 1 
i 13 80.92254 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 80.94611 2.64771 53 60 0 0.5 0 0 0 1 
i 11 80.94611 2.64771 53 60 0 0.5 0 0 0 1 
i 13 80.97314 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 80.97314 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 81.00583 1.360477 87 60 0 0.5 0 0 0 1 
i 13 81.02373 0.3950519 46 60 0 0.5 0 0 0 1 
i 11 81.02719 1.038668 83 60 0 0.5 0 0 0 1 
i 13 81.02719 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 81.07779 0.3950519 66 60 0 0.5 0 0 0 1 
i 15 81.07779 0.3950519 66 60 0 0.5 0 0 0 1 
i 10 81.12053 2.64771 58 60 0 0.5 0 0 0 1 
i 11 81.12053 2.64771 58 60 0 0.5 0 0 0 1 
i 13 81.12838 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 81.14756 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 81.14756 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 81.16673 1.038668 87 60 0 0.5 0 0 0 1 
i 13 81.16673 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 81.22518 2.64771 61 60 0 0.5 0 0 0 1 
i 11 81.22518 2.64771 61 60 0 0.5 0 0 0 1 
i 13 81.25221 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 81.25221 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 81.26792 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 81.3028 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 81.36471 2.64771 65 60 0 0.5 0 0 0 1 
i 11 81.36471 2.64771 65 60 0 0.5 0 0 0 1 
i 13 81.39174 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 81.39174 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 81.39174 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 81.44233 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 81.49639 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 81.49639 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 81.53913 2.64771 70 60 0 0.5 0 0 0 1 
i 11 81.53913 2.64771 70 60 0 0.5 0 0 0 1 
i 13 81.54699 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 81.56616 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 81.56616 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 81.56616 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 81.64378 2.64771 73 60 0 0.5 0 0 0 1 
i 11 81.64378 2.64771 73 60 0 0.5 0 0 0 1 
i 13 81.66735 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 81.66735 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 81.67081 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 81.67081 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 81.67081 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 81.68652 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 81.7214 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 81.772 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 81.772 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 81.78332 2.64771 77 60 0 0.5 0 0 0 1 
i 11 81.78332 2.64771 77 60 0 0.5 0 0 0 1 
i 13 81.81035 0.3950519 87 60 0 0.5 0 0 0 1 
i 15 81.81035 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 81.86094 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 81.91153 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 81.91153 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 81.94642 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 81.94642 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 81.95774 2.64771 82 60 0 0.5 0 0 0 1 
i 11 81.95774 2.64771 82 60 0 0.5 0 0 0 1 
i 13 81.96559 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 82.06239 2.64771 85 60 0 0.5 0 0 0 1 
i 11 82.06239 2.64771 85 60 0 0.5 0 0 0 1 
i 13 82.08595 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 82.08595 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 82.10513 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 82.14001 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 82.1906 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 82.1906 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 82.27954 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 82.31096 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 82.33014 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 82.33014 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 82.36283 2.486806 89 60 0 0.5 0 0 0 1 
i 13 82.36502 0.3950519 66 60 0 0.5 0 0 0 1 
i 14 82.36502 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 82.3842 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 82.41561 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 82.50456 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 82.50456 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 82.52373 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 82.55515 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 82.59003 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 82.60921 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 82.60921 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 82.72957 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 82.74874 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 82.74874 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 82.78363 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 82.78363 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 82.83422 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 82.84554 1.038668 89 60 0 0.5 0 0 0 1 
i 13 82.92316 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 82.92316 0.3950519 82 60 0 0.5 0 0 0 1 
i 2 82.95458 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 82.95458 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 82.95458 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 82.97375 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 83.00864 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 83.02781 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 83.02781 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 83.05923 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 83.05923 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 83.05923 0.3950519 49 60 0 0.5 0 0 0 1 
i 16 83.05923 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 83.14817 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 83.19877 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 83.19877 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 83.19877 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 83.19877 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 83.23365 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 83.23365 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 83.25282 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 83.37318 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 83.37318 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 83.37318 0.3950519 58 60 0 0.5 0 0 0 1 
i 18 83.37318 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 83.39236 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 83.42724 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 83.47784 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 83.47784 0.3950519 61 60 0 0.5 0 0 0 1 
i 17 83.47784 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 83.56678 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 83.5982 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 83.61737 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 83.61737 0.3950519 65 60 0 0.5 0 0 0 1 
i 15 83.61737 0.3950519 65 60 0 0.5 0 0 0 1 
i 16 83.61737 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 83.65225 0.3950519 66 60 0 0.5 0 0 0 1 
i 14 83.65225 0.3950519 66 60 0 0.5 0 0 0 1 
i 15 83.65225 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 83.67143 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 83.79179 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 83.79179 0.3950519 70 60 0 0.5 0 0 0 1 
i 16 83.79179 0.3950519 70 60 0 0.5 0 0 0 1 
i 17 83.79179 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 83.81096 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 83.89644 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 83.89644 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 83.89644 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 84.03598 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 84.03598 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 84.03598 0.3950519 77 60 0 0.5 0 0 0 1 
i 18 84.03598 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 84.07086 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 84.07086 0.3950519 78 60 0 0.5 0 0 0 1 
i 16 84.07086 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 84.13277 0.7168602 89 60 0 0.5 0 0 0 1 
i 13 84.21039 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 84.21039 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 84.21039 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 84.2767 1.521381 47 60 0 0.5 0 0 0 1 
i 11 84.2767 1.360477 47 60 0 0.5 0 0 0 1 
i 13 84.2767 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 84.2767 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 84.31505 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 84.31505 0.3950519 85 60 0 0.5 0 0 0 1 
i 16 84.31505 0.3950519 85 60 0 0.5 0 0 0 1 
i 2 84.45458 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 84.54572 1.360477 87 60 0 0.5 0 0 0 1 
i 11 84.70662 1.038668 87 60 0 0.5 0 0 0 1 
i 13 84.92031 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 85.02843 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 85.10259 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 85.26349 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 85.49416 1.360477 45 60 0 0.5 0 0 0 1 
i 11 85.49416 1.360477 45 60 0 0.5 0 0 0 1 
i 13 85.49416 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 85.49416 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 85.49416 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 85.70693 1.521381 88 60 0 0.5 0 0 0 1 
i 11 85.70693 1.360477 88 60 0 0.5 0 0 0 1 
i 13 85.70693 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 85.70693 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 86.13778 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 86.35055 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 86.55072 7.153026 43 60 0 0.5 0 0 0 1 
i 10 86.69026 2.64771 47 60 0 0.5 0 0 0 1 
i 11 86.71163 7.153026 43 60 0 0.5 0 0 0 1 
i 14 86.71163 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 86.85116 2.004093 47 60 0 0.5 0 0 0 1 
i 13 86.85116 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 86.85116 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 86.9244 1.360477 86 60 0 0.5 0 0 0 1 
i 11 86.9244 1.360477 86 60 0 0.5 0 0 0 1 
i 13 86.9244 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 86.9244 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 86.9244 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 87.02905 1.360477 89 60 0 0.5 0 0 0 1 
i 11 87.02905 0.7168602 89 60 0 0.5 0 0 0 1 
i 13 87.35525 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 87.49478 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 87.56801 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 87.67266 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 87.99447 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 87.99886 0.3950519 43 60 0 0.5 0 0 0 1 
i 16 87.99886 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 88.12049 1.360477 88 60 0 0.5 0 0 0 1 
i 13 88.1384 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 88.1384 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 88.1384 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 88.2814 1.038668 88 60 0 0.5 0 0 0 1 
i 13 88.2814 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 88.2814 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 88.64248 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 88.78201 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 88.92501 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 89.03405 3.613135 45 60 0 0.5 0 0 0 1 
i 11 89.03405 3.613135 45 60 0 0.5 0 0 0 1 
i 10 89.17705 1.521381 86 60 0 0.5 0 0 0 1 
i 11 89.17705 1.038668 86 60 0 0.5 0 0 0 1 
i 10 89.2817 1.521381 89 60 0 0.5 0 0 0 1 
i 11 89.2817 1.360477 89 60 0 0.5 0 0 0 1 
i 13 89.2861 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 89.2861 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 89.35586 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 89.49886 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 89.49886 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 89.49886 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 89.60351 0.3950519 89 60 0 0.5 0 0 0 1 
i 16 89.60351 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 89.92971 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 89.99948 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 90.14248 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 90.24713 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 90.53405 4.57856 88 60 0 0.5 0 0 0 1 
i 11 90.53405 4.57856 88 60 0 0.5 0 0 0 1 
i 10 90.55542 3.452231 84 60 0 0.5 0 0 0 1 
i 13 90.57333 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 90.57333 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 90.57333 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 90.6431 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 90.6431 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 90.71633 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 90.85586 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 90.85586 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 91.03814 1.038668 84 60 0 0.5 0 0 0 1 
i 13 91.21694 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 91.28671 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 91.49948 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 91.86056 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 91.86056 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 91.93033 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 91.93033 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 92.00356 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 92.00356 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 92.1431 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 92.1431 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 92.1431 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 92.32537 1.682285 84 60 0 0.5 0 0 0 1 
i 10 92.48281 1.199573 47 60 0 0.5 0 0 0 1 
i 13 92.50418 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 92.64371 1.038668 47 60 0 0.5 0 0 0 1 
i 13 92.64371 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 92.64718 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 92.78671 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 92.90927 1.199573 50 60 0 0.5 0 0 0 1 
i 13 93.14779 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 93.14779 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 93.14779 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 93.28733 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 93.28733 0.3950519 47 60 0 0.5 0 0 0 1 
i 16 93.28733 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 93.29079 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 93.29079 0.3950519 84 60 0 0.5 0 0 0 1 
i 17 93.39198 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 93.43033 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 93.43033 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 93.56074 2.486806 41 60 0 0.5 0 0 0 1 
i 11 93.71379 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 93.72164 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 93.80493 1.360477 48 60 0 0.5 0 0 0 1 
i 10 93.84327 1.521381 86 60 0 0.5 0 0 0 1 
i 13 93.86118 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 93.96583 0.7168602 48 60 0 0.5 0 0 0 1 
i 11 94.00418 1.360477 86 60 0 0.5 0 0 0 1 
i 13 94.00418 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 94.02208 1.038668 45 60 0 0.5 0 0 0 1 
i 11 94.04345 2.004093 41 60 0 0.5 0 0 0 1 
i 13 94.07395 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 94.1786 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 94.18299 0.7168602 45 60 0 0.5 0 0 0 1 
i 14 94.36526 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 94.50041 0.8777643 91 60 0 0.5 0 0 0 1 
i 11 94.50041 1.038668 91 60 0 0.5 0 0 0 1 
i 14 94.5048 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 94.60945 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 94.60945 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 94.64779 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 94.64779 0.3950519 86 60 0 0.5 0 0 0 1 
i 16 94.64779 0.3950519 86 60 0 0.5 0 0 0 1 
i 17 94.64779 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 94.71756 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 94.71756 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 94.71756 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 94.75684 3.774039 43 60 0 0.5 0 0 0 1 
i 11 94.75684 3.613135 43 60 0 0.5 0 0 0 1 
i 11 94.89637 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 95.00102 1.360477 50 60 0 0.5 0 0 0 1 
i 11 95.00102 1.360477 50 60 0 0.5 0 0 0 1 
i 13 95.00888 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 95.05728 1.199573 47 60 0 0.5 0 0 0 1 
i 10 95.06074 1.360477 84 60 0 0.5 0 0 0 1 
i 13 95.07864 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 95.21818 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 95.22164 1.038668 84 60 0 0.5 0 0 0 1 
i 13 95.22164 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 95.23516 2.486806 89 60 0 0.5 0 0 0 1 
i 13 95.32283 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 95.39606 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 95.53999 0.7168602 47 60 0 0.5 0 0 0 1 
i 13 95.65249 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 95.65249 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 95.71787 2.004093 89 60 0 0.5 0 0 0 1 
i 13 95.72226 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 95.72226 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 95.8618 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 95.86526 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 95.86526 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 95.95293 5.061272 45 60 0 0.5 0 0 0 1 
i 13 95.96645 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 95.96645 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 96.03968 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 96.05758 2.64771 48 60 0 0.5 0 0 0 1 
i 11 96.11384 4.900368 45 60 0 0.5 0 0 0 1 
i 11 96.21849 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 96.25684 1.360477 86 60 0 0.5 0 0 0 1 
i 11 96.25684 1.360477 86 60 0 0.5 0 0 0 1 
i 13 96.36588 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 96.43565 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 96.5403 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 96.57864 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 96.58303 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 96.6833 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 96.74394 1.682285 40 60 0 0.5 0 0 0 1 
i 11 96.8621 1.682285 48 60 0 0.5 0 0 0 1 
i 13 97.00949 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 97.00949 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 97.07926 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 97.07926 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 97.18391 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 97.22226 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 97.22226 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 97.22226 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 97.22665 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 97.3134 2.64771 84 60 0 0.5 0 0 0 1 
i 13 97.32691 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 97.32691 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 97.45293 2.64771 88 60 0 0.5 0 0 0 1 
i 11 97.4743 2.325902 84 60 0 0.5 0 0 0 1 
i 13 97.54846 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 97.55758 2.64771 91 60 0 0.5 0 0 0 1 
i 11 97.61384 2.325902 88 60 0 0.5 0 0 0 1 
i 13 97.65311 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 97.71849 2.325902 91 60 0 0.5 0 0 0 1 
i 13 97.72288 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 97.79611 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 97.82753 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 97.87027 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 97.93565 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 98.0403 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 98.17417 1.682285 81 60 0 0.5 0 0 0 1 
i 10 98.22696 1.360477 41 60 0 0.5 0 0 0 1 
i 11 98.22696 1.360477 41 60 0 0.5 0 0 0 1 
i 13 98.22696 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 98.22696 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 98.22696 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 98.33508 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 98.3665 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 98.3665 0.3950519 45 60 0 0.5 0 0 0 1 
i 16 98.3665 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 98.43626 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 98.43626 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 98.43626 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 98.43626 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 98.43973 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 98.43973 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 98.54091 1.360477 50 60 0 0.5 0 0 0 1 
i 11 98.54091 1.360477 50 60 0 0.5 0 0 0 1 
i 13 98.54091 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 98.54091 0.3950519 50 60 0 0.5 0 0 0 1 
i 16 98.54091 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 98.57926 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 98.57926 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 98.65688 1.038668 81 60 0 0.5 0 0 0 1 
i 13 98.68391 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 98.68391 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 98.87058 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 99.01011 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 99.08334 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 99.18453 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 99.22288 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 99.24078 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 99.31841 2.64771 40 60 0 0.5 0 0 0 1 
i 13 99.32753 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 99.42306 2.64771 43 60 0 0.5 0 0 0 1 
i 11 99.47931 2.004093 40 60 0 0.5 0 0 0 1 
i 13 99.47931 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 99.47931 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 99.58396 2.325902 43 60 0 0.5 0 0 0 1 
i 13 99.58396 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 99.58396 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 99.59748 1.521381 48 60 0 0.5 0 0 0 1 
i 14 99.65373 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 99.69208 1.360477 83 60 0 0.5 0 0 0 1 
i 13 99.69208 0.3950519 83 60 0 0.5 0 0 0 1 
i 16 99.69208 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 99.75838 1.360477 48 60 0 0.5 0 0 0 1 
i 13 99.75838 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 99.75838 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 99.79673 1.360477 86 60 0 0.5 0 0 0 1 
i 11 99.79673 0.7168602 86 60 0 0.5 0 0 0 1 
i 13 99.79673 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 99.79673 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 99.79673 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 99.90138 1.360477 89 60 0 0.5 0 0 0 1 
i 11 99.90138 1.360477 89 60 0 0.5 0 0 0 1 
i 13 99.90138 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 99.90138 0.3950519 89 60 0 0.5 0 0 0 1 
i 16 99.90138 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 100.0139 1.038668 83 60 0 0.5 0 0 0 1 
i 10 100.0409 1.360477 93 60 0 0.5 0 0 0 1 
i 11 100.0409 1.360477 93 60 0 0.5 0 0 0 1 
i 16 100.0409 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 100.1229 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 100.2276 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 100.2973 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 100.3357 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 100.402 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 100.4403 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 100.545 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 100.6845 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 100.7486 1.521381 81 60 0 0.5 0 0 0 1 
i 11 100.7622 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 100.7665 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 100.7665 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 100.8498 2.486806 47 60 0 0.5 0 0 0 1 
i 10 100.8533 1.521381 84 60 0 0.5 0 0 0 1 
i 13 100.8712 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 100.8712 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 100.8712 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 100.9095 1.360477 81 60 0 0.5 0 0 0 1 
i 13 100.9095 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 100.9095 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 100.9545 2.486806 50 60 0 0.5 0 0 0 1 
i 10 100.9928 2.64771 88 60 0 0.5 0 0 0 1 
i 11 101.0107 2.325902 47 60 0 0.5 0 0 0 1 
i 13 101.0107 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 101.0107 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 101.0142 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 101.0975 2.64771 91 60 0 0.5 0 0 0 1 
i 11 101.1154 2.325902 50 60 0 0.5 0 0 0 1 
i 13 101.1154 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 101.1154 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 101.1154 0.3950519 50 60 0 0.5 0 0 0 1 
i 11 101.1537 2.325902 88 60 0 0.5 0 0 0 1 
i 13 101.1537 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 101.1537 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 101.2584 2.325902 91 60 0 0.5 0 0 0 1 
i 13 101.2584 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 101.2584 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 101.336 1.038668 84 60 0 0.5 0 0 0 1 
i 13 101.4102 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 101.5148 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 101.5532 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 101.6543 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 101.6578 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 101.759 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 101.7669 2.004093 41 60 0 0.5 0 0 0 1 
i 11 101.7669 2.004093 41 60 0 0.5 0 0 0 1 
i 13 101.7973 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 101.902 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 101.9064 2.004093 45 60 0 0.5 0 0 0 1 
i 11 101.9064 2.004093 45 60 0 0.5 0 0 0 1 
i 13 102.0887 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 102.0887 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 102.1056 2.486806 83 60 0 0.5 0 0 0 1 
i 10 102.2103 2.486806 86 60 0 0.5 0 0 0 1 
i 13 102.2282 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 102.2282 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 102.2665 2.325902 83 60 0 0.5 0 0 0 1 
i 13 102.2665 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 102.2665 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 102.2665 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 102.298 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 102.298 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 102.3712 2.325902 86 60 0 0.5 0 0 0 1 
i 13 102.3712 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 102.3712 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 102.4026 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 102.4026 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 102.441 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 102.441 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 102.441 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 102.5456 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 102.5456 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 102.5456 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 102.7323 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 102.8583 2.64771 40 60 0 0.5 0 0 0 1 
i 13 102.8718 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 102.9102 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 102.9416 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 103.0148 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 103.0192 2.325902 40 60 0 0.5 0 0 0 1 
i 13 103.0462 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 103.0846 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 103.1374 0.8777643 48 60 0 0.5 0 0 0 1 
i 11 103.1622 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 103.1892 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 103.2769 1.521381 52 60 0 0.5 0 0 0 1 
i 11 103.2983 0.7168602 48 60 0 0.5 0 0 0 1 
i 10 103.3231 2.486806 81 60 0 0.5 0 0 0 1 
i 13 103.341 0.3950519 40 60 0 0.5 0 0 0 1 
i 18 103.341 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 103.3759 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 103.3759 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 103.3759 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 103.4378 1.038668 52 60 0 0.5 0 0 0 1 
i 10 103.4413 2.004093 89 60 0 0.5 0 0 0 1 
i 11 103.4413 2.004093 89 60 0 0.5 0 0 0 1 
i 13 103.484 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 103.484 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 103.5154 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 103.5154 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 103.5154 0.3950519 45 60 0 0.5 0 0 0 1 
i 17 103.5154 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 103.5538 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 103.5808 2.64771 93 60 0 0.5 0 0 0 1 
i 11 103.5808 2.64771 93 60 0 0.5 0 0 0 1 
i 13 103.6201 0.3950519 48 60 0 0.5 0 0 0 1 
i 15 103.6201 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 103.6201 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 103.6584 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 103.6584 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 103.7596 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 103.7596 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 103.7631 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 103.7631 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 103.8058 1.682285 81 60 0 0.5 0 0 0 1 
i 14 103.9026 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 103.9846 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 104.1276 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 104.1974 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 104.302 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 104.3932 0.8777643 84 60 0 0.5 0 0 0 1 
i 10 104.3976 5.704889 38 60 0 0.5 0 0 0 1 
i 13 104.4032 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 104.4067 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 104.4944 6.026697 50 60 0 0.5 0 0 0 1 
i 10 104.5327 0.8777643 88 60 0 0.5 0 0 0 1 
i 13 104.5462 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 104.5541 0.7168602 84 60 0 0.5 0 0 0 1 
i 13 104.6282 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 104.6282 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 104.6553 5.865793 50 60 0 0.5 0 0 0 1 
i 11 104.6936 0.7168602 88 60 0 0.5 0 0 0 1 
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
i 10 105.3067 1.199573 41 60 0 0.5 0 0 0 1 
i 11 105.3067 1.360477 41 60 0 0.5 0 0 0 1 
i 13 105.3067 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 105.4149 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 105.5239 3.613135 38 60 0 0.5 0 0 0 1 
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
i 10 106.3982 2.64771 40 60 0 0.5 0 0 0 1 
i 13 106.4073 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 106.4073 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 106.4893 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 106.5591 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 106.7021 1.360477 81 60 0 0.5 0 0 0 1 
i 11 106.7021 1.360477 81 60 0 0.5 0 0 0 1 
i 13 106.7021 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 106.8687 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 106.8809 2.004093 40 60 0 0.5 0 0 0 1 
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
i 13 107.7643 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 107.7643 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 107.7643 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 107.7766 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 107.8463 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 107.8982 6.187601 83 60 0 0.5 0 0 0 1 
i 11 108.0591 4.900368 83 60 0 0.5 0 0 0 1 
i 13 108.0591 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 108.1773 2.64771 91 60 0 0.5 0 0 0 1 
i 13 108.1952 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 108.3168 2.64771 95 60 0 0.5 0 0 0 1 
i 13 108.3382 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 108.4202 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 108.4202 0.3950519 38 60 0 0.5 0 0 0 1 
i 11 108.4777 2.325902 95 60 0 0.5 0 0 0 1 
i 13 108.4777 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 108.4899 0.3950519 40 60 0 0.5 0 0 0 1 
i 15 108.4899 0.3950519 40 60 0 0.5 0 0 0 1 
i 16 108.4899 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 108.66 2.004093 91 60 0 0.5 0 0 0 1 
i 13 108.7027 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 108.7027 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 108.7476 0.7168602 52 60 0 0.5 0 0 0 1 
i 13 108.8388 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 108.8388 0.3950519 50 60 0 0.5 0 0 0 1 
i 16 108.8388 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 108.8466 1.360477 41 60 0 0.5 0 0 0 1 
i 11 108.8466 1.360477 41 60 0 0.5 0 0 0 1 
i 16 108.9085 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 108.9818 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 109.0638 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 109.1213 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 109.1213 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 109.1684 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 109.2652 1.360477 53 60 0 0.5 0 0 0 1 
i 11 109.2652 1.038668 53 60 0 0.5 0 0 0 1 
i 13 109.3463 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 109.3856 0.7168602 38 60 0 0.5 0 0 0 1 
i 13 109.4824 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 109.6254 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 109.7074 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 109.7649 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 109.8121 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 109.8121 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 109.8504 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 109.9381 1.360477 40 60 0 0.5 0 0 0 1 
i 13 109.9899 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 109.9899 0.3950519 83 60 0 0.5 0 0 0 1 
i 16 109.9899 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 110.099 1.038668 40 60 0 0.5 0 0 0 1 
i 13 110.126 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 110.126 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 110.2171 1.360477 48 60 0 0.5 0 0 0 1 
i 13 110.2307 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 110.2307 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 110.242 1.360477 81 60 0 0.5 0 0 0 1 
i 11 110.242 1.360477 81 60 0 0.5 0 0 0 1 
i 13 110.269 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 110.269 0.3950519 91 60 0 0.5 0 0 0 1 
i 16 110.269 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 110.3567 1.360477 52 60 0 0.5 0 0 0 1 
i 11 110.3781 1.038668 48 60 0 0.5 0 0 0 1 
i 13 110.4085 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 110.4085 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 110.4208 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 110.5176 1.038668 52 60 0 0.5 0 0 0 1 
i 13 110.5254 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 110.5638 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 110.6336 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 110.6606 1.360477 93 60 0 0.5 0 0 0 1 
i 11 110.6606 1.360477 93 60 0 0.5 0 0 0 1 
i 10 110.6863 0.7168602 43 60 0 0.5 0 0 0 1 
i 13 110.6999 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 110.8394 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 110.9824 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 110.9946 1.521381 38 60 0 0.5 0 0 0 1 
i 11 110.9946 1.360477 38 60 0 0.5 0 0 0 1 
i 13 110.9946 0.3950519 38 60 0 0.5 0 0 0 1 
i 15 110.9946 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 111.0993 1.521381 41 60 0 0.5 0 0 0 1 
i 11 111.0993 1.360477 41 60 0 0.5 0 0 0 1 
i 13 111.0993 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 111.0993 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 111.0993 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 111.2074 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 111.2074 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 111.2772 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 111.2772 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 111.2985 1.360477 79 60 0 0.5 0 0 0 1 
i 10 111.4132 1.521381 50 60 0 0.5 0 0 0 1 
i 11 111.4132 1.360477 50 60 0 0.5 0 0 0 1 
i 13 111.4132 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 111.4132 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 111.4132 0.3950519 50 60 0 0.5 0 0 0 1 
i 11 111.4594 1.038668 79 60 0 0.5 0 0 0 1 
i 10 111.5179 1.521381 53 60 0 0.5 0 0 0 1 
i 11 111.5179 0.7168602 53 60 0 0.5 0 0 0 1 
i 13 111.5179 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 111.5179 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 111.626 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 111.626 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 111.6383 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 111.7171 1.360477 91 60 0 0.5 0 0 0 1 
i 13 111.7429 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 111.7813 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 111.7948 1.038668 84 60 0 0.5 0 0 0 1 
i 10 111.8567 1.360477 95 60 0 0.5 0 0 0 1 
i 11 111.8781 1.038668 91 60 0 0.5 0 0 0 1 
i 13 111.9208 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 111.9557 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 112.0176 1.038668 95 60 0 0.5 0 0 0 1 
i 13 112.0569 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 112.1615 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 112.1999 0.3950519 91 60 0 0.5 0 0 0 1 
i 11 112.2775 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 112.3394 0.3950519 95 60 0 0.5 0 0 0 1 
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
i 10 112.4946 2.64771 81 60 0 0.5 0 0 0 1 
i 11 112.4946 2.64771 81 60 0 0.5 0 0 0 1 
i 13 112.4946 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 112.4946 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 112.4946 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 112.5339 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 112.5644 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 112.5644 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 112.6307 1.360477 48 60 0 0.5 0 0 0 1 
i 11 112.6307 1.360477 48 60 0 0.5 0 0 0 1 
i 14 112.6307 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 112.6691 1.521381 86 60 0 0.5 0 0 0 1 
i 11 112.6691 0.7168602 86 60 0 0.5 0 0 0 1 
i 10 112.7702 1.360477 52 60 0 0.5 0 0 0 1 
i 11 112.7702 1.360477 52 60 0 0.5 0 0 0 1 
i 13 112.7702 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 112.7702 0.3950519 52 60 0 0.5 0 0 0 1 
i 15 112.7737 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 112.8557 0.3950519 36 60 0 0.5 0 0 0 1 
i 10 112.9132 2.64771 93 60 0 0.5 0 0 0 1 
i 11 112.9132 2.64771 93 60 0 0.5 0 0 0 1 
i 13 112.9132 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 112.9132 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 112.9132 0.3950519 93 60 0 0.5 0 0 0 1 
i 10 112.9346 1.360477 89 60 0 0.5 0 0 0 1 
i 13 112.9953 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 113.0955 1.038668 89 60 0 0.5 0 0 0 1 
i 13 113.0999 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 113.1383 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 113.1775 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 113.208 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 113.2743 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 113.3127 0.3950519 86 60 0 0.5 0 0 0 1 
i 10 113.4082 1.360477 38 60 0 0.5 0 0 0 1 
i 13 113.4139 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 113.5129 2.64771 41 60 0 0.5 0 0 0 1 
i 11 113.5298 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 113.5569 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 113.5691 1.038668 38 60 0 0.5 0 0 0 1 
i 13 113.5691 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 113.5691 0.3950519 38 60 0 0.5 0 0 0 1 
i 17 113.5691 0.3950519 38 60 0 0.5 0 0 0 1 
i 11 113.6345 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 113.6738 0.7168602 41 60 0 0.5 0 0 0 1 
i 13 113.6738 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 113.6738 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 113.6738 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 113.6738 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 113.7121 2.486806 79 60 0 0.5 0 0 0 1 
i 11 113.7121 2.325902 79 60 0 0.5 0 0 0 1 
i 14 113.7121 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 113.7819 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 113.7819 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 113.8268 1.360477 50 60 0 0.5 0 0 0 1 
i 10 113.8865 1.360477 84 60 0 0.5 0 0 0 1 
i 11 113.8865 1.360477 84 60 0 0.5 0 0 0 1 
i 14 113.8865 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 113.9315 2.64771 53 60 0 0.5 0 0 0 1 
i 11 113.9484 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 113.9877 1.038668 50 60 0 0.5 0 0 0 1 
i 13 113.9877 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 113.9877 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 113.9877 0.3950519 50 60 0 0.5 0 0 0 1 
i 17 113.9877 0.3950519 50 60 0 0.5 0 0 0 1 
i 11 114.0924 2.325902 53 60 0 0.5 0 0 0 1 
i 13 114.0924 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 114.0924 0.3950519 53 60 0 0.5 0 0 0 1 
i 17 114.0924 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 114.1093 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 114.1307 1.682285 91 60 0 0.5 0 0 0 1 
i 11 114.1307 1.682285 91 60 0 0.5 0 0 0 1 
i 13 114.1307 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 114.1307 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 114.2005 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 114.2005 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 114.2127 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 114.3174 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 114.3557 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 114.3871 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 114.4255 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 114.4648 1.521381 36 60 0 0.5 0 0 0 1 
i 11 114.4648 1.360477 36 60 0 0.5 0 0 0 1 
i 13 114.5267 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 114.5301 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 114.548 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 114.6392 1.360477 41 60 0 0.5 0 0 0 1 
i 13 114.736 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 114.7743 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 114.7787 1.521381 45 60 0 0.5 0 0 0 1 
i 11 114.7787 1.360477 45 60 0 0.5 0 0 0 1 
i 13 114.7866 0.3950519 36 60 0 0.5 0 0 0 1 
i 14 114.7866 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 114.8441 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 114.8834 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 114.961 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 114.978 0.555956 83 60 0 0.5 0 0 0 1 
i 13 114.9993 0.3950519 79 60 0 0.5 0 0 0 1 
i 15 114.9993 0.3950519 79 60 0 0.5 0 0 0 1 
i 17 114.9993 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 115.0443 1.360477 48 60 0 0.5 0 0 0 1 
i 10 115.0826 1.360477 86 60 0 0.5 0 0 0 1 
i 10 115.087 1.038668 40 60 0 0.5 0 0 0 1 
i 14 115.1005 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 115.1389 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 115.1389 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 115.1389 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 115.1389 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 115.1873 2.64771 89 60 0 0.5 0 0 0 1 
i 13 115.2052 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 115.2052 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 115.2435 1.038668 86 60 0 0.5 0 0 0 1 
i 13 115.2435 0.3950519 86 60 0 0.5 0 0 0 1 
i 17 115.2435 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 115.2479 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 115.3482 0.7168602 89 60 0 0.5 0 0 0 1 
i 13 115.3482 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 115.3482 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 115.3796 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 115.3796 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 115.3966 1.360477 95 60 0 0.5 0 0 0 1 
i 13 115.4179 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 115.4179 0.3950519 91 60 0 0.5 0 0 0 1 
i 16 115.4179 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 115.4302 0.3950519 36 60 0 0.5 0 0 0 1 
i 11 115.527 0.7168602 48 60 0 0.5 0 0 0 1 
i 11 115.5575 1.038668 95 60 0 0.5 0 0 0 1 
i 13 115.5575 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 115.5575 0.3950519 95 60 0 0.5 0 0 0 1 
i 17 115.5575 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 115.5697 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 115.6046 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 115.643 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 115.7441 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 115.8218 2.486806 38 60 0 0.5 0 0 0 1 
i 11 115.8218 2.325902 38 60 0 0.5 0 0 0 1 
i 10 115.8274 5.383081 52 60 0 0.5 0 0 0 1 
i 13 115.8488 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 115.8871 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 115.9883 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 115.9918 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 115.9962 2.486806 43 60 0 0.5 0 0 0 1 
i 11 115.9962 2.325902 43 60 0 0.5 0 0 0 1 
i 13 116.0232 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 116.0345 1.521381 81 60 0 0.5 0 0 0 1 
i 11 116.0345 1.360477 81 60 0 0.5 0 0 0 1 
i 10 116.1357 2.486806 47 60 0 0.5 0 0 0 1 
i 11 116.1357 2.325902 47 60 0 0.5 0 0 0 1 
i 10 116.1392 1.521381 84 60 0 0.5 0 0 0 1 
i 11 116.1392 1.360477 84 60 0 0.5 0 0 0 1 
i 13 116.1436 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 116.1436 0.3950519 38 60 0 0.5 0 0 0 1 
i 15 116.1436 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 116.2011 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 116.2404 2.486806 50 60 0 0.5 0 0 0 1 
i 11 116.2404 1.038668 50 60 0 0.5 0 0 0 1 
i 11 116.3101 1.038668 52 60 0 0.5 0 0 0 1 
i 11 116.3136 1.360477 89 60 0 0.5 0 0 0 1 
i 13 116.318 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 116.318 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 116.3563 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 116.3563 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 116.4531 1.521381 93 60 0 0.5 0 0 0 1 
i 11 116.4531 1.360477 93 60 0 0.5 0 0 0 1 
i 15 116.4575 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 116.461 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 116.461 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 116.5622 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 116.5622 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 116.5757 2.325902 55 60 0 0.5 0 0 0 1 
i 13 116.6319 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 116.6319 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 116.6354 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 116.7366 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 116.7749 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 116.7749 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 116.7872 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 116.9616 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 117 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 117.0584 1.038668 55 60 0 0.5 0 0 0 1 
i 13 117.1011 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 117.1046 0.3950519 84 60 0 0.5 0 0 0 1 
i 11 117.1788 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 117.2058 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 117.252 2.486806 79 60 0 0.5 0 0 0 1 
i 11 117.252 2.325902 79 60 0 0.5 0 0 0 1 
i 13 117.2756 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 117.279 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 117.3397 3.452231 40 60 0 0.5 0 0 0 1 
i 13 117.4186 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 117.4308 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 117.4308 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 117.4962 2.486806 86 60 0 0.5 0 0 0 1 
i 11 117.4962 2.325902 86 60 0 0.5 0 0 0 1 
i 11 117.5276 1.038668 50 60 0 0.5 0 0 0 1 
i 11 117.566 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 117.5738 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 117.5738 0.3950519 79 60 0 0.5 0 0 0 1 
i 15 117.5738 0.3950519 79 60 0 0.5 0 0 0 1 
i 11 117.5974 3.613135 52 60 0 0.5 0 0 0 1 
i 13 117.6052 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 117.6052 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 117.6706 2.486806 91 60 0 0.5 0 0 0 1 
i 11 117.6706 2.325902 91 60 0 0.5 0 0 0 1 
i 10 117.7269 4.739464 88 60 0 0.5 0 0 0 1 
i 13 117.7448 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 117.7448 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 117.8101 2.486806 95 60 0 0.5 0 0 0 1 
i 11 117.8101 2.325902 95 60 0 0.5 0 0 0 1 
i 13 117.818 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 117.818 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 117.818 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 117.8224 2.969518 40 60 0 0.5 0 0 0 1 
i 14 117.8494 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 117.8878 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 117.8878 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 117.9148 0.3950519 98 60 0 0.5 0 0 0 1 
i 14 117.9192 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 117.9924 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 117.9924 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 118.0047 3.774039 36 60 0 0.5 0 0 0 1 
i 11 118.0047 3.613135 36 60 0 0.5 0 0 0 1 
i 13 118.0047 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 118.0238 0.3950519 55 60 0 0.5 0 0 0 1 
i 14 118.0238 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 118.0757 2.325902 98 60 0 0.5 0 0 0 1 
i 13 118.1319 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 118.1319 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 118.1319 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 118.1442 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 118.1791 1.521381 41 60 0 0.5 0 0 0 1 
i 11 118.1791 1.360477 41 60 0 0.5 0 0 0 1 
i 13 118.1791 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 118.2096 1.682285 88 60 0 0.5 0 0 0 1 
i 13 118.2174 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 118.3186 1.521381 45 60 0 0.5 0 0 0 1 
i 11 118.3186 1.360477 45 60 0 0.5 0 0 0 1 
i 13 118.3186 0.3950519 45 60 0 0.5 0 0 0 1 
i 11 118.3456 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 118.4233 3.774039 48 60 0 0.5 0 0 0 1 
i 11 118.4233 3.613135 48 60 0 0.5 0 0 0 1 
i 13 118.4233 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 118.4616 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 118.5314 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 118.5584 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 118.5628 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 118.5977 1.521381 53 60 0 0.5 0 0 0 1 
i 11 118.5977 1.360477 53 60 0 0.5 0 0 0 1 
i 13 118.5977 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 118.636 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 118.6483 0.3950519 36 60 0 0.5 0 0 0 1 
i 15 118.6483 0.3950519 36 60 0 0.5 0 0 0 1 
i 16 118.6483 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 118.7756 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 118.7878 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 118.7878 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 118.8227 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 118.8227 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 118.8227 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 118.8397 1.038668 83 60 0 0.5 0 0 0 1 
i 13 118.861 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 118.861 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 118.8802 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 118.9622 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 118.9622 0.3950519 45 60 0 0.5 0 0 0 1 
i 16 118.9622 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 119.0006 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 119.0669 0.3950519 48 60 0 0.5 0 0 0 1 
i 15 119.0669 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 119.0669 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 119.1052 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 119.1052 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 119.175 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 119.175 0.3950519 88 60 0 0.5 0 0 0 1 
i 11 119.202 1.038668 98 60 0 0.5 0 0 0 1 
i 13 119.2064 0.3950519 52 60 0 0.5 0 0 0 1 
i 16 119.2064 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 119.2413 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 119.2413 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 119.2413 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 119.2796 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 119.2796 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 119.2919 0.3950519 36 60 0 0.5 0 0 0 1 
i 11 119.3224 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 119.4192 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 119.4192 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 119.4314 0.3950519 40 60 0 0.5 0 0 0 1 
i 10 119.4349 1.521381 77 60 0 0.5 0 0 0 1 
i 11 119.4349 1.360477 77 60 0 0.5 0 0 0 1 
i 13 119.4349 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 119.5238 0.3950519 98 60 0 0.5 0 0 0 1 
i 10 119.5361 1.360477 43 60 0 0.5 0 0 0 1 
i 11 119.5361 1.360477 43 60 0 0.5 0 0 0 1 
i 13 119.5361 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 119.5744 1.521381 81 60 0 0.5 0 0 0 1 
i 11 119.5744 1.360477 81 60 0 0.5 0 0 0 1 
i 13 119.5744 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 119.6756 1.360477 47 60 0 0.5 0 0 0 1 
i 13 119.6756 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 119.6791 1.038668 84 60 0 0.5 0 0 0 1 
i 11 119.6791 1.038668 84 60 0 0.5 0 0 0 1 
i 13 119.6791 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 119.7105 0.3950519 48 60 0 0.5 0 0 0 1 
i 13 119.8186 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 119.85 0.3950519 52 60 0 0.5 0 0 0 1 
i 10 119.8535 1.038668 89 60 0 0.5 0 0 0 1 
i 11 119.8535 1.038668 89 60 0 0.5 0 0 0 1 
i 13 119.8535 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 119.9355 0.3950519 36 60 0 0.5 0 0 0 1 
i 14 119.9355 0.3950519 36 60 0 0.5 0 0 0 1 
i 10 119.9547 1.360477 55 60 0 0.5 0 0 0 1 
i 13 119.9547 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 119.993 1.521381 93 60 0 0.5 0 0 0 1 
i 11 119.993 1.360477 93 60 0 0.5 0 0 0 1 
i 13 119.993 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 119.9974 1.038668 47 60 0 0.5 0 0 0 1 
i 10 120.0615 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 120.075 0.3950519 40 60 0 0.5 0 0 0 1 
i 14 120.075 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 120.0785 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 120.0977 3.774039 96 60 0 0.5 0 0 0 1 
i 11 120.0977 3.613135 96 60 0 0.5 0 0 0 1 
i 13 120.0977 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 120.1404 2.325902 88 60 0 0.5 0 0 0 1 
i 13 120.1797 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 120.1797 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 120.218 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 120.218 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 120.218 0.3950519 81 60 0 0.5 0 0 0 1 
i 16 120.218 0.3950519 81 60 0 0.5 0 0 0 1 
i 11 120.2224 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 120.2765 1.038668 55 60 0 0.5 0 0 0 1 
i 10 120.3136 1.360477 33 60 0 0.5 0 0 0 1 
i 14 120.3192 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 120.3227 0.3950519 84 60 0 0.5 0 0 0 1 
i 14 120.3227 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 120.3227 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 120.3541 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 120.3541 0.3950519 48 60 0 0.5 0 0 0 1 
i 16 120.4622 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 120.4745 0.3950519 33 60 0 0.5 0 0 0 1 
i 10 120.488 3.774039 38 60 0 0.5 0 0 0 1 
i 13 120.4936 0.3950519 52 60 0 0.5 0 0 0 1 
i 14 120.4936 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 120.4971 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 120.4971 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 120.5791 0.3950519 36 60 0 0.5 0 0 0 1 
i 10 120.5926 1.360477 41 60 0 0.5 0 0 0 1 
i 14 120.5983 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 120.6366 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 120.6366 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 120.6366 0.3950519 93 60 0 0.5 0 0 0 1 
i 16 120.6366 0.3950519 93 60 0 0.5 0 0 0 1 
i 11 120.6489 3.613135 38 60 0 0.5 0 0 0 1 
i 13 120.6489 0.3950519 38 60 0 0.5 0 0 0 1 
i 10 120.7322 1.360477 45 60 0 0.5 0 0 0 1 
i 13 120.7413 0.3950519 96 60 0 0.5 0 0 0 1 
i 16 120.7413 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 120.7535 1.038668 41 60 0 0.5 0 0 0 1 
i 13 120.7535 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 120.7919 1.360477 79 60 0 0.5 0 0 0 1 
i 11 120.7919 1.360477 79 60 0 0.5 0 0 0 1 
i 13 120.7919 0.3950519 79 60 0 0.5 0 0 0 1 
i 11 120.7963 0.7168602 33 60 0 0.5 0 0 0 1 
i 11 120.8931 1.038668 45 60 0 0.5 0 0 0 1 
i 13 120.8931 0.3950519 45 60 0 0.5 0 0 0 1 
i 10 120.9066 3.774039 50 60 0 0.5 0 0 0 1 
i 10 120.9314 1.360477 83 60 0 0.5 0 0 0 1 
i 11 120.9314 1.360477 83 60 0 0.5 0 0 0 1 
i 13 120.9314 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 120.9977 0.3950519 48 60 0 0.5 0 0 0 1 
i 10 121.0112 1.360477 53 60 0 0.5 0 0 0 1 
i 13 121.0675 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 121.1058 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 121.1181 0.3950519 33 60 0 0.5 0 0 0 1 
i 10 121.1508 1.360477 57 60 0 0.5 0 0 0 1 
i 11 121.1721 1.038668 53 60 0 0.5 0 0 0 1 
i 13 121.1721 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 121.2105 1.360477 91 60 0 0.5 0 0 0 1 
i 11 121.2105 1.360477 91 60 0 0.5 0 0 0 1 
i 13 121.2105 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 121.2227 0.3950519 36 60 0 0.5 0 0 0 1 
i 14 121.2227 0.3950519 36 60 0 0.5 0 0 0 1 
i 13 121.2925 0.3950519 38 60 0 0.5 0 0 0 1 
i 15 121.2925 0.3950519 38 60 0 0.5 0 0 0 1 
i 11 121.3117 0.7168602 57 60 0 0.5 0 0 0 1 
i 10 121.35 1.360477 95 60 0 0.5 0 0 0 1 
i 13 121.35 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 121.3849 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 121.3893 3.291327 50 60 0 0.5 0 0 0 1 
i 13 121.3972 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 121.3972 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 121.3972 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 121.4355 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 121.4355 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 121.449 2.004093 84 60 0 0.5 0 0 0 1 
i 10 121.5097 2.64771 35 60 0 0.5 0 0 0 1 
i 11 121.5097 2.64771 35 60 0 0.5 0 0 0 1 
i 13 121.5367 0.3950519 45 60 0 0.5 0 0 0 1 
i 14 121.5367 0.3950519 45 60 0 0.5 0 0 0 1 
i 15 121.5367 0.3950519 45 60 0 0.5 0 0 0 1 
i 13 121.575 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 121.575 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 121.6099 0.3950519 84 60 0 0.5 0 0 0 1 
i 13 121.6413 0.3950519 48 60 0 0.5 0 0 0 1 
i 14 121.6413 0.3950519 48 60 0 0.5 0 0 0 1 
i 11 121.6527 0.3950519 76 60 0 0.5 0 0 0 1 
i 11 121.6718 1.038668 95 60 0 0.5 0 0 0 1 
i 11 121.6841 0.3950519 40 60 0 0.5 0 0 0 1 
i 15 121.7111 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 121.7495 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 121.7495 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 121.7887 2.64771 43 60 0 0.5 0 0 0 1 
i 11 121.7887 2.64771 43 60 0 0.5 0 0 0 1 
i 13 121.8158 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 121.8158 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 121.8158 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 121.8315 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 121.845 2.486806 40 60 0 0.5 0 0 0 1 
i 10 121.8485 1.360477 77 60 0 0.5 0 0 0 1 
i 13 121.8541 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 121.8541 0.3950519 91 60 0 0.5 0 0 0 1 
i 10 121.9283 2.64771 47 60 0 0.5 0 0 0 1 
i 11 121.9283 2.64771 47 60 0 0.5 0 0 0 1 
i 11 121.9317 1.360477 84 60 0 0.5 0 0 0 1 
i 13 121.9361 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 121.9553 0.3950519 57 60 0 0.5 0 0 0 1 
i 15 121.9553 0.3950519 57 60 0 0.5 0 0 0 1 
i 10 121.988 1.360477 81 60 0 0.5 0 0 0 1 
i 14 121.9936 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 122.0059 0.3950519 40 60 0 0.5 0 0 0 1 
i 11 122.0094 1.038668 77 60 0 0.5 0 0 0 1 
i 13 122.0094 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 122.0285 0.3950519 96 60 0 0.5 0 0 0 1 
i 14 122.0285 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 122.1027 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 122.1105 0.3950519 43 60 0 0.5 0 0 0 1 
i 11 122.1489 1.038668 81 60 0 0.5 0 0 0 1 
i 13 122.1489 0.3950519 81 60 0 0.5 0 0 0 1 
i 10 122.1624 3.774039 86 60 0 0.5 0 0 0 1 
i 10 122.2073 2.64771 55 60 0 0.5 0 0 0 1 
i 11 122.2073 2.64771 55 60 0 0.5 0 0 0 1 
i 13 122.2501 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 122.2535 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 122.2636 2.486806 52 60 0 0.5 0 0 0 1 
i 10 122.2671 1.360477 89 60 0 0.5 0 0 0 1 
i 11 122.3233 3.613135 86 60 0 0.5 0 0 0 1 
i 13 122.3233 0.3950519 86 60 0 0.5 0 0 0 1 
i 11 122.3277 2.004093 40 60 0 0.5 0 0 0 1 
i 13 122.3547 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 122.4066 1.360477 93 60 0 0.5 0 0 0 1 
i 13 122.4245 0.3950519 52 60 0 0.5 0 0 0 1 
i 11 122.428 1.038668 89 60 0 0.5 0 0 0 1 
i 13 122.428 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 122.4751 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 122.4751 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 122.5291 0.3950519 55 60 0 0.5 0 0 0 1 
i 11 122.5675 1.038668 93 60 0 0.5 0 0 0 1 
i 13 122.5675 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 122.5797 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 122.5797 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 122.6495 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 122.653 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 122.653 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 122.6721 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 122.7463 2.004093 52 60 0 0.5 0 0 0 1 
i 13 122.7542 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 122.7542 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 122.7925 0.3950519 81 60 0 0.5 0 0 0 1 
i 14 122.7925 0.3950519 81 60 0 0.5 0 0 0 1 
i 15 122.7925 0.3950519 81 60 0 0.5 0 0 0 1 
i 13 122.8937 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 122.8937 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 122.8972 0.3950519 84 60 0 0.5 0 0 0 1 
i 15 122.8972 0.3950519 84 60 0 0.5 0 0 0 1 
i 10 122.9399 3.774039 76 60 0 0.5 0 0 0 1 
i 11 122.9399 1.682285 76 60 0 0.5 0 0 0 1 
i 13 122.9669 0.3950519 86 60 0 0.5 0 0 0 1 
i 15 122.9669 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 122.9983 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 122.9983 0.3950519 50 60 0 0.5 0 0 0 1 
i 10 123.0445 2.64771 79 60 0 0.5 0 0 0 1 
i 11 123.0445 2.64771 79 60 0 0.5 0 0 0 1 
i 14 123.0681 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 123.0716 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 123.0716 0.3950519 89 60 0 0.5 0 0 0 1 
i 15 123.0716 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 123.1187 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 123.1728 0.3950519 55 60 0 0.5 0 0 0 1 
i 14 123.1728 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 123.1841 2.64771 83 60 0 0.5 0 0 0 1 
i 11 123.1841 2.64771 83 60 0 0.5 0 0 0 1 
i 13 123.2111 0.3950519 93 60 0 0.5 0 0 0 1 
i 14 123.2111 0.3950519 93 60 0 0.5 0 0 0 1 
i 15 123.2111 0.3950519 93 60 0 0.5 0 0 0 1 
i 13 123.2234 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 123.2617 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 123.2931 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 123.3158 0.3950519 96 60 0 0.5 0 0 0 1 
i 14 123.3158 0.3950519 96 60 0 0.5 0 0 0 1 
i 15 123.3158 0.3950519 96 60 0 0.5 0 0 0 1 
i 10 123.3585 2.64771 88 60 0 0.5 0 0 0 1 
i 11 123.3585 2.64771 88 60 0 0.5 0 0 0 1 
i 13 123.3664 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 123.3978 0.3950519 43 60 0 0.5 0 0 0 1 
i 10 123.4632 2.64771 91 60 0 0.5 0 0 0 1 
i 11 123.4632 2.64771 91 60 0 0.5 0 0 0 1 
i 13 123.5059 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 123.5373 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 123.6027 2.64771 95 60 0 0.5 0 0 0 1 
i 11 123.6027 2.64771 95 60 0 0.5 0 0 0 1 
i 13 123.6105 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 123.642 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 123.6803 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 123.7073 2.64771 98 60 0 0.5 0 0 0 1 
i 11 123.7073 2.64771 98 60 0 0.5 0 0 0 1 
i 13 123.7117 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 123.7623 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 123.7623 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 123.785 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 123.8164 0.3950519 55 60 0 0.5 0 0 0 1 
i 10 123.8535 1.360477 33 60 0 0.5 0 0 0 1 
i 13 123.867 0.3950519 38 60 0 0.5 0 0 0 1 
i 14 123.867 0.3950519 38 60 0 0.5 0 0 0 1 
i 15 123.867 0.3950519 38 60 0 0.5 0 0 0 1 
i 16 123.867 0.3950519 38 60 0 0.5 0 0 0 1 
i 13 123.9053 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 123.9245 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 123.9367 0.3950519 40 60 0 0.5 0 0 0 1 
i 15 123.9367 0.3950519 40 60 0 0.5 0 0 0 1 
i 17 123.9367 0.3950519 40 60 0 0.5 0 0 0 1 
i 13 124.01 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 124.01 0.3950519 79 60 0 0.5 0 0 0 1 
i 11 124.0144 0.3950519 33 60 0 0.5 0 0 0 1 
i 13 124.0291 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 124.0414 0.3950519 43 60 0 0.5 0 0 0 1 
i 14 124.0414 0.3950519 43 60 0 0.5 0 0 0 1 
i 15 124.0414 0.3950519 43 60 0 0.5 0 0 0 1 
i 13 124.1495 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 124.1495 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 124.1809 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 124.1809 0.3950519 47 60 0 0.5 0 0 0 1 
i 18 124.1809 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 124.2542 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 124.2542 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 124.2856 0.3950519 50 60 0 0.5 0 0 0 1 
i 14 124.2856 0.3950519 50 60 0 0.5 0 0 0 1 
i 15 124.2856 0.3950519 50 60 0 0.5 0 0 0 1 
i 16 124.2856 0.3950519 50 60 0 0.5 0 0 0 1 
i 13 124.3239 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 124.3239 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 124.3362 0.3950519 33 60 0 0.5 0 0 0 1 
i 13 124.3553 0.3950519 52 60 0 0.5 0 0 0 1 
i 15 124.3553 0.3950519 52 60 0 0.5 0 0 0 1 
i 16 124.3553 0.3950519 52 60 0 0.5 0 0 0 1 
i 13 124.4286 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 124.4286 0.3950519 91 60 0 0.5 0 0 0 1 
i 1 124.46 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 124.46 0.3950519 55 60 0 0.5 0 0 0 1 
i 14 124.46 0.3950519 55 60 0 0.5 0 0 0 1 
i 13 124.5489 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 124.5681 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 124.5681 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 124.6536 0.3950519 79 60 0 0.5 0 0 0 1 
i 10 124.6558 1.360477 56 60 0 0.5 0 0 0 1 
i 11 124.658 0.3950519 33 60 0 0.5 0 0 0 1 
i 13 124.6728 0.3950519 98 60 0 0.5 0 0 0 1 
i 14 124.6728 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 124.7931 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 124.8167 1.038668 56 60 0 0.5 0 0 0 1 
i 11 124.8707 1.682285 76 60 0 0.5 0 0 0 1 
i 13 124.8978 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 124.9675 0.3950519 88 60 0 0.5 0 0 0 1 
i 10 125.0147 1.360477 34 60 0 0.5 0 0 0 1 
i 11 125.0147 1.360477 34 60 0 0.5 0 0 0 1 
i 14 125.0147 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 125.0722 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 125.1385 0.3950519 56 60 0 0.5 0 0 0 1 
i 1 125.1926 0.3950519 76 60 0 0.5 0 0 0 1 
i 14 125.1926 0.3950519 76 60 0 0.5 0 0 0 1 
i 13 125.2117 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 125.2972 0.3950519 79 60 0 0.5 0 0 0 1 
i 14 125.2972 0.3950519 79 60 0 0.5 0 0 0 1 
i 15 125.2972 0.3950519 79 60 0 0.5 0 0 0 1 
i 16 125.2972 0.3950519 79 60 0 0.5 0 0 0 1 
i 13 125.3164 0.3950519 98 60 0 0.5 0 0 0 1 
i 13 125.4367 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 125.4367 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 125.4367 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 125.5414 0.3950519 86 60 0 0.5 0 0 0 1 
i 14 125.5414 0.3950519 86 60 0 0.5 0 0 0 1 
i 16 125.5414 0.3950519 86 60 0 0.5 0 0 0 1 
i 18 125.5414 0.3950519 86 60 0 0.5 0 0 0 1 
i 13 125.6112 0.3950519 88 60 0 0.5 0 0 0 1 
i 14 125.6112 0.3950519 88 60 0 0.5 0 0 0 1 
i 15 125.6112 0.3950519 88 60 0 0.5 0 0 0 1 
i 13 125.6583 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 125.7123 2.64771 54 60 0 0.5 0 0 0 1 
i 11 125.7123 0.7168602 54 60 0 0.5 0 0 0 1 
i 13 125.7158 0.3950519 91 60 0 0.5 0 0 0 1 
i 14 125.7158 0.3950519 91 60 0 0.5 0 0 0 1 
i 15 125.7158 0.3950519 91 60 0 0.5 0 0 0 1 
i 17 125.7158 0.3950519 91 60 0 0.5 0 0 0 1 
i 13 125.8362 0.3950519 76 60 0 0.5 0 0 0 1 
i 10 125.8519 1.360477 58 60 0 0.5 0 0 0 1 
i 13 125.8519 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 125.8519 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 125.8553 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 125.8553 0.3950519 95 60 0 0.5 0 0 0 1 
i 16 125.8553 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 125.96 0.3950519 98 60 0 0.5 0 0 0 1 
i 14 125.96 0.3950519 98 60 0 0.5 0 0 0 1 
i 15 125.96 0.3950519 98 60 0 0.5 0 0 0 1 
i 11 126.1737 1.038668 58 60 0 0.5 0 0 0 1 
i 10 126.1759 1.521381 35 60 0 0.5 0 0 0 1 
i 10 126.1907 1.360477 100 60 0 0.5 0 0 0 1 
i 11 126.212 0.3950519 96 60 0 0.5 0 0 0 1 
i 11 126.3368 1.360477 35 60 0 0.5 0 0 0 1 
i 13 126.3368 0.3950519 35 60 0 0.5 0 0 0 1 
i 15 126.3368 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 126.3516 0.3950519 100 60 0 0.5 0 0 0 1 
i 13 126.356 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 126.4955 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 126.5147 1.360477 77 60 0 0.5 0 0 0 1 
i 11 126.5147 1.360477 77 60 0 0.5 0 0 0 1 
i 13 126.5147 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 126.5147 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 126.5338 0.8777643 96 60 0 0.5 0 0 0 1 
i 13 126.5338 0.3950519 96 60 0 0.5 0 0 0 1 
i 13 126.6734 0.3950519 100 60 0 0.5 0 0 0 1 
i 11 126.6778 1.682285 54 60 0 0.5 0 0 0 1 
i 11 126.8557 0.3950519 96 60 0 0.5 0 0 0 1 
i 10 126.9084 3.774039 56 60 0 0.5 0 0 0 1 
i 13 126.9804 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 126.9952 0.3950519 100 60 0 0.5 0 0 0 1 
i 15 126.9996 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 127.0693 0.7168602 56 60 0 0.5 0 0 0 1 
i 13 127.0693 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 127.0693 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 127.1583 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 127.2123 1.360477 97 60 0 0.5 0 0 0 1 
i 11 127.2123 1.360477 97 60 0 0.5 0 0 0 1 
i 14 127.2123 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 127.4282 1.360477 34 60 0 0.5 0 0 0 1 
i 10 127.5712 1.521381 75 60 0 0.5 0 0 0 1 
i 11 127.5891 1.038668 34 60 0 0.5 0 0 0 1 
i 13 127.5891 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 127.5891 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 127.6432 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 127.6759 1.521381 78 60 0 0.5 0 0 0 1 
i 10 127.6803 2.164998 32 60 0 0.5 0 0 0 1 
i 13 127.713 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 127.7321 0.7168602 75 60 0 0.5 0 0 0 1 
i 13 127.7321 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 127.8368 1.360477 78 60 0 0.5 0 0 0 1 
i 14 127.8368 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 127.8368 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 127.8412 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 127.8547 1.038668 37 60 0 0.5 0 0 0 1 
i 13 127.856 0.3950519 97 60 0 0.5 0 0 0 1 
i 11 128.0156 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 128.0348 2.64771 56 60 0 0.5 0 0 0 1 
i 13 128.163 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 128.2328 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 128.3374 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 128.3566 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 128.3566 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 128.3758 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 128.4084 1.521381 99 60 0 0.5 0 0 0 1 
i 13 128.4804 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 128.4848 1.360477 32 60 0 0.5 0 0 0 1 
i 11 128.5693 1.360477 99 60 0 0.5 0 0 0 1 
i 13 128.5693 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 128.5693 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 128.5894 0.7168602 35 60 0 0.5 0 0 0 1 
i 11 128.5894 0.7168602 35 60 0 0.5 0 0 0 1 
i 11 128.6976 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 128.729 1.360477 39 60 0 0.5 0 0 0 1 
i 11 128.729 1.360477 39 60 0 0.5 0 0 0 1 
i 10 128.7346 0.7168602 53 60 0 0.5 0 0 0 1 
i 16 128.8066 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 128.8955 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 128.9113 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 128.9113 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 128.9282 1.360477 77 60 0 0.5 0 0 0 1 
i 13 129.0002 0.3950519 56 60 0 0.5 0 0 0 1 
i 16 129.0508 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 129.0891 1.038668 77 60 0 0.5 0 0 0 1 
i 13 129.0891 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 129.0891 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 129.213 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 129.2522 3.774039 54 60 0 0.5 0 0 0 1 
i 11 129.2522 1.038668 54 60 0 0.5 0 0 0 1 
i 13 129.4502 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 129.574 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 129.574 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 129.6259 1.360477 97 60 0 0.5 0 0 0 1 
i 13 129.6438 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 129.6438 0.3950519 56 60 0 0.5 0 0 0 1 
i 16 129.6438 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 129.6809 2.64771 34 60 0 0.5 0 0 0 1 
i 13 129.6944 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 129.7328 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 129.7654 1.360477 101 60 0 0.5 0 0 0 1 
i 10 129.7855 2.64771 37 60 0 0.5 0 0 0 1 
i 11 129.7868 1.038668 97 60 0 0.5 0 0 0 1 
i 13 129.7868 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 129.7868 0.3950519 97 60 0 0.5 0 0 0 1 
i 11 129.8418 2.325902 34 60 0 0.5 0 0 0 1 
i 11 129.9464 2.325902 37 60 0 0.5 0 0 0 1 
i 10 129.9848 1.360477 75 60 0 0.5 0 0 0 1 
i 11 129.9848 1.360477 75 60 0 0.5 0 0 0 1 
i 10 130.0894 3.774039 78 60 0 0.5 0 0 0 1 
i 11 130.0894 1.038668 78 60 0 0.5 0 0 0 1 
i 13 130.1636 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 130.1636 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 130.2177 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 130.2482 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 130.2683 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 130.2683 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 130.2874 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 130.3066 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 130.3066 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 130.4113 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 130.4113 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 130.4113 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 130.4304 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 130.5181 2.64771 58 60 0 0.5 0 0 0 1 
i 11 130.5395 2.325902 54 60 0 0.5 0 0 0 1 
i 13 130.57 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 130.679 2.325902 58 60 0 0.5 0 0 0 1 
i 13 130.8072 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 130.822 1.360477 99 60 0 0.5 0 0 0 1 
i 11 130.822 1.360477 99 60 0 0.5 0 0 0 1 
i 14 130.8613 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 130.9119 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 130.9502 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 131.0008 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 131.0008 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 131.0549 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 131.1438 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 131.1438 0.3950519 99 60 0 0.5 0 0 0 1 
i 16 131.1438 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 131.1809 4.739464 77 60 0 0.5 0 0 0 1 
i 11 131.3418 4.57856 77 60 0 0.5 0 0 0 1 
i 11 131.3767 2.325902 78 60 0 0.5 0 0 0 1 
i 13 131.4508 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 131.4508 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 131.4508 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 131.5049 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 131.5555 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 131.5555 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 131.6444 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 131.6636 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 131.6636 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 131.6985 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 131.7874 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 131.8786 2.64771 97 60 0 0.5 0 0 0 1 
i 10 132.0181 2.64771 101 60 0 0.5 0 0 0 1 
i 10 132.0247 1.360477 32 60 0 0.5 0 0 0 1 
i 13 132.0247 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 132.0395 2.325902 97 60 0 0.5 0 0 0 1 
i 10 132.1293 1.360477 35 60 0 0.5 0 0 0 1 
i 11 132.1293 1.360477 35 60 0 0.5 0 0 0 1 
i 13 132.1293 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 132.1485 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 132.1485 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 132.179 2.325902 101 60 0 0.5 0 0 0 1 
i 10 132.2689 1.360477 39 60 0 0.5 0 0 0 1 
i 13 132.2689 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 132.288 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 132.288 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 132.288 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 132.3072 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 132.3421 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 132.3465 1.038668 32 60 0 0.5 0 0 0 1 
i 13 132.3613 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 132.3613 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 132.5008 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 132.5008 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 132.5907 1.038668 39 60 0 0.5 0 0 0 1 
i 10 132.5963 7.474835 53 60 0 0.5 0 0 0 1 
i 14 132.6683 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 132.7572 1.360477 53 60 0 0.5 0 0 0 1 
i 13 132.7572 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 132.773 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 132.773 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 132.8619 1.360477 56 60 0 0.5 0 0 0 1 
i 11 132.8619 1.360477 56 60 0 0.5 0 0 0 1 
i 13 132.8619 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 132.9125 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 132.9508 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 132.9508 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 132.9508 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 132.9665 1.360477 59 60 0 0.5 0 0 0 1 
i 11 132.9665 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 132.9857 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 132.9857 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 133.0049 0.3950519 97 60 0 0.5 0 0 0 1 
i 11 133.1331 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 133.1444 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 133.2208 2.64771 34 60 0 0.5 0 0 0 1 
i 10 133.294 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 133.3254 6.187601 37 60 0 0.5 0 0 0 1 
i 11 133.3817 2.325902 34 60 0 0.5 0 0 0 1 
i 13 133.3817 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 133.4009 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 133.4009 0.3950519 53 60 0 0.5 0 0 0 1 
i 11 133.4863 5.865793 37 60 0 0.5 0 0 0 1 
i 13 133.4863 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 133.5055 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 133.5055 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 133.5247 1.360477 75 60 0 0.5 0 0 0 1 
i 11 133.5247 1.360477 75 60 0 0.5 0 0 0 1 
i 13 133.5247 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 133.5945 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 133.6102 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 133.6102 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 133.6485 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 133.6485 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 133.6485 0.3950519 97 60 0 0.5 0 0 0 1 
i 11 133.6991 1.360477 80 60 0 0.5 0 0 0 1 
i 13 133.6991 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 133.788 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 133.788 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 133.86 1.038668 80 60 0 0.5 0 0 0 1 
i 10 133.9185 1.199573 54 60 0 0.5 0 0 0 1 
i 11 133.932 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 134.0253 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 134.0253 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 134.0253 0.3950519 34 60 0 0.5 0 0 0 1 
i 17 134.0253 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 134.0445 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 134.058 2.64771 58 60 0 0.5 0 0 0 1 
i 11 134.0794 1.038668 54 60 0 0.5 0 0 0 1 
i 13 134.0794 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 134.13 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 134.13 0.3950519 37 60 0 0.5 0 0 0 1 
i 17 134.13 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 134.1683 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 134.1683 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 134.2189 1.360477 58 60 0 0.5 0 0 0 1 
i 13 134.2189 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 134.2224 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 134.2381 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 134.2381 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 134.3427 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 134.3619 1.360477 99 60 0 0.5 0 0 0 1 
i 11 134.3619 1.360477 99 60 0 0.5 0 0 0 1 
i 13 134.3619 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 134.3663 5.543985 53 60 0 0.5 0 0 0 1 
i 10 134.3833 1.199573 95 60 0 0.5 0 0 0 1 
i 10 134.5812 6.187601 73 60 0 0.5 0 0 0 1 
i 13 134.6689 0.3950519 34 60 0 0.5 0 0 0 1 
i 17 134.6881 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 134.723 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 134.723 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 134.7422 1.360477 73 60 0 0.5 0 0 0 1 
i 13 134.7422 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 134.7557 2.64771 78 60 0 0.5 0 0 0 1 
i 13 134.7736 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 134.8625 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 134.8625 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 134.8625 0.3950519 58 60 0 0.5 0 0 0 1 
i 16 134.8625 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 134.866 0.7168602 95 60 0 0.5 0 0 0 1 
i 14 134.866 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 134.8817 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 134.9166 2.325902 78 60 0 0.5 0 0 0 1 
i 13 134.9166 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 135.0055 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 135.0055 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 135.3125 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 135.3125 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 135.3138 2.64771 94 60 0 0.5 0 0 0 1 
i 13 135.3317 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 135.3858 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 135.4172 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 135.4172 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 135.4185 1.199573 97 60 0 0.5 0 0 0 1 
i 11 135.4747 2.325902 94 60 0 0.5 0 0 0 1 
i 13 135.4747 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 135.5061 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 135.5253 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 135.5253 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 135.5253 0.3950519 77 60 0 0.5 0 0 0 1 
i 16 135.5253 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 135.558 6.187601 101 60 0 0.5 0 0 0 1 
i 13 135.5602 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 135.5602 0.3950519 78 60 0 0.5 0 0 0 1 
i 17 135.5602 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 135.5646 7.31393 32 60 0 0.5 0 0 0 1 
i 11 135.5646 6.831218 32 60 0 0.5 0 0 0 1 
i 11 135.5794 1.038668 97 60 0 0.5 0 0 0 1 
i 13 135.5794 0.3950519 97 60 0 0.5 0 0 0 1 
i 11 135.7189 5.865793 101 60 0 0.5 0 0 0 1 
i 13 135.7189 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 135.8279 0.7168602 58 60 0 0.5 0 0 0 1 
i 13 135.8864 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 135.9753 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 135.9753 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 136.0294 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 136.0608 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 136.1183 0.3950519 94 60 0 0.5 0 0 0 1 
i 17 136.1183 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 136.1497 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 136.2038 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 136.223 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 136.223 0.3950519 97 60 0 0.5 0 0 0 1 
i 15 136.223 0.3950519 97 60 0 0.5 0 0 0 1 
i 11 136.3512 4.256752 73 60 0 0.5 0 0 0 1 
i 13 136.3625 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 136.3625 0.3950519 101 60 0 0.5 0 0 0 1 
i 17 136.3625 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 136.5064 4.900368 59 60 0 0.5 0 0 0 1 
i 11 136.5064 3.934943 59 60 0 0.5 0 0 0 1 
i 13 136.53 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 136.53 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 136.53 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 136.6189 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 136.673 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 136.7044 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 136.7044 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 136.7044 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 136.7619 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 136.8282 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 136.8474 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 136.987 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 137.0061 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 137.1479 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 137.1736 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 137.239 7.31393 80 60 0 0.5 0 0 0 1 
i 11 137.239 7.153026 80 60 0 0.5 0 0 0 1 
i 13 137.2626 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 137.2626 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 137.2626 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 137.3166 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 137.348 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 137.4056 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 137.4056 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 137.4719 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 137.4719 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 137.5281 6.187601 56 60 0 0.5 0 0 0 1 
i 13 137.5608 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 137.6497 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 137.6497 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 137.7623 4.900368 95 60 0 0.5 0 0 0 1 
i 11 137.7623 4.256752 95 60 0 0.5 0 0 0 1 
i 13 137.8172 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 137.8172 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 137.9062 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 137.9602 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 137.9602 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 137.9917 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 137.9917 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 138.0108 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 138.0841 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 138.0998 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 138.1155 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 138.2044 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 138.2044 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 138.2044 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 138.2607 2.64771 77 60 0 0.5 0 0 0 1 
i 13 138.2934 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 138.3326 1.038668 56 60 0 0.5 0 0 0 1 
i 11 138.4216 2.325902 77 60 0 0.5 0 0 0 1 
i 13 138.4609 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 138.4756 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 138.5498 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 138.5498 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 138.6039 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 138.6353 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 138.6365 2.969518 97 60 0 0.5 0 0 0 1 
i 13 138.7277 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 138.7277 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 138.7277 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 138.7434 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 138.7591 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 138.7591 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 138.848 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 138.937 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 138.937 0.3950519 101 60 0 0.5 0 0 0 1 
i 15 138.937 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 139.0347 1.360477 30 60 0 0.5 0 0 0 1 
i 11 139.0347 0.7168602 30 60 0 0.5 0 0 0 1 
i 13 139.0347 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 139.0347 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 139.1045 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 139.1045 0.3950519 32 60 0 0.5 0 0 0 1 
i 16 139.1045 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 139.1193 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 139.1934 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 139.2475 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 139.2475 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 139.2981 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 139.3487 1.360477 39 60 0 0.5 0 0 0 1 
i 11 139.3487 1.360477 39 60 0 0.5 0 0 0 1 
i 13 139.3487 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 139.3487 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 139.3487 0.3950519 39 60 0 0.5 0 0 0 1 
i 16 139.3487 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 139.3713 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 139.387 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 139.387 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 139.4027 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 139.4411 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 139.4917 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 139.4917 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 139.5806 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 139.6199 3.613135 56 60 0 0.5 0 0 0 1 
i 13 139.6783 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 139.7481 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 139.7629 1.682285 97 60 0 0.5 0 0 0 1 
i 10 139.7673 1.360477 51 60 0 0.5 0 0 0 1 
i 11 139.7673 1.360477 51 60 0 0.5 0 0 0 1 
i 13 139.7673 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 139.7673 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 139.8719 1.360477 54 60 0 0.5 0 0 0 1 
i 11 139.8719 0.7168602 54 60 0 0.5 0 0 0 1 
i 13 139.8719 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 139.8719 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 139.8719 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 139.8911 0.3950519 73 60 0 0.5 0 0 0 1 
i 16 139.9417 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 139.9923 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 140.0001 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 140.0149 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 140.0149 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 140.0306 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 140.0463 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 140.0463 0.3950519 59 60 0 0.5 0 0 0 1 
i 16 140.0463 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 140.0847 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 140.1261 1.360477 29 60 0 0.5 0 0 0 1 
i 13 140.1353 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 140.2242 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 140.2242 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 140.2871 1.038668 29 60 0 0.5 0 0 0 1 
i 14 140.2871 0.3950519 29 60 0 0.5 0 0 0 1 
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
i 13 140.5853 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 140.6045 1.360477 75 60 0 0.5 0 0 0 1 
i 11 140.6045 1.360477 75 60 0 0.5 0 0 0 1 
i 13 140.6045 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 140.6045 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 140.6045 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 140.6224 1.038668 34 60 0 0.5 0 0 0 1 
i 13 140.6585 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 140.6686 0.7168602 63 60 0 0.5 0 0 0 1 
i 11 140.6899 0.7168602 59 60 0 0.5 0 0 0 1 
i 13 140.6899 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 140.7057 1.038668 41 60 0 0.5 0 0 0 1 
i 14 140.7057 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 140.7091 1.360477 78 60 0 0.5 0 0 0 1 
i 11 140.7091 0.7168602 78 60 0 0.5 0 0 0 1 
i 13 140.7091 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 140.7091 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 140.7091 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 140.7283 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 140.7789 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 140.7789 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 140.7833 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 140.8373 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 140.8678 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 140.9307 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 140.9634 1.360477 53 60 0 0.5 0 0 0 1 
i 13 141.0353 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 141.1051 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 141.1243 1.038668 53 60 0 0.5 0 0 0 1 
i 13 141.1243 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 141.1243 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 141.1378 1.360477 58 60 0 0.5 0 0 0 1 
i 11 141.1513 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 141.2097 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 141.2289 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 141.2289 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 141.2424 1.360477 61 60 0 0.5 0 0 0 1 
i 13 141.2481 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 141.2874 2.64771 30 60 0 0.5 0 0 0 1 
i 11 141.2874 2.64771 30 60 0 0.5 0 0 0 1 
i 11 141.2987 0.7168602 58 60 0 0.5 0 0 0 1 
i 13 141.2987 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 141.3021 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 141.3021 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 141.3021 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 141.3493 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 141.3527 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 141.4033 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 141.4225 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 141.4417 1.360477 99 60 0 0.5 0 0 0 1 
i 11 141.4417 1.360477 99 60 0 0.5 0 0 0 1 
i 13 141.4417 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 141.4417 0.3950519 99 60 0 0.5 0 0 0 1 
i 16 141.4417 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 141.4618 1.521381 35 60 0 0.5 0 0 0 1 
i 11 141.4618 1.360477 35 60 0 0.5 0 0 0 1 
i 10 141.5463 1.360477 102 60 0 0.5 0 0 0 1 
i 11 141.5463 0.7168602 102 60 0 0.5 0 0 0 1 
i 13 141.5463 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 141.5463 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 141.6013 1.521381 39 60 0 0.5 0 0 0 1 
i 11 141.6013 1.360477 39 60 0 0.5 0 0 0 1 
i 13 141.6092 0.3950519 30 60 0 0.5 0 0 0 1 
i 15 141.6092 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 141.661 1.360477 73 60 0 0.5 0 0 0 1 
i 11 141.6745 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 141.6789 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 141.6789 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 141.7251 0.7168602 61 60 0 0.5 0 0 0 1 
i 13 141.7679 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 141.7836 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 141.8006 1.360477 77 60 0 0.5 0 0 0 1 
i 11 141.8219 1.038668 73 60 0 0.5 0 0 0 1 
i 13 141.8219 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 141.8219 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 141.8411 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 141.8725 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 141.9231 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 141.9231 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 141.9231 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 141.9423 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 141.9458 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 141.9615 1.038668 77 60 0 0.5 0 0 0 1 
i 13 141.9615 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 141.9615 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 142.002 2.969518 92 60 0 0.5 0 0 0 1 
i 10 142.0199 1.521381 51 60 0 0.5 0 0 0 1 
i 11 142.0199 1.360477 51 60 0 0.5 0 0 0 1 
i 13 142.0469 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 142.0661 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 142.0661 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 142.0853 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 142.1246 2.64771 54 60 0 0.5 0 0 0 1 
i 11 142.1246 2.64771 54 60 0 0.5 0 0 0 1 
i 13 142.1899 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 142.2528 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 142.2676 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 142.299 1.521381 59 60 0 0.5 0 0 0 1 
i 11 142.299 1.360477 59 60 0 0.5 0 0 0 1 
i 13 142.3226 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 142.3417 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 142.3417 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 142.3417 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 142.3936 1.360477 94 60 0 0.5 0 0 0 1 
i 13 142.4272 0.3950519 35 60 0 0.5 0 0 0 1 
i 10 142.4385 1.521381 63 60 0 0.5 0 0 0 1 
i 11 142.4385 1.038668 63 60 0 0.5 0 0 0 1 
i 13 142.4464 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 142.4464 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 142.4656 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 142.4847 2.325902 92 60 0 0.5 0 0 0 1 
i 14 142.4847 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 142.4982 1.360477 97 60 0 0.5 0 0 0 1 
i 11 142.5118 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 142.5161 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 142.5161 0.3950519 56 60 0 0.5 0 0 0 1 
i 11 142.5545 1.038668 94 60 0 0.5 0 0 0 1 
i 14 142.5545 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 142.5667 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 142.6051 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 142.6208 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 142.6208 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 142.6378 1.360477 101 60 0 0.5 0 0 0 1 
i 11 142.6591 1.038668 97 60 0 0.5 0 0 0 1 
i 13 142.6591 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 142.6591 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 142.7097 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 142.7141 1.360477 34 60 0 0.5 0 0 0 1 
i 11 142.7141 1.360477 34 60 0 0.5 0 0 0 1 
i 13 142.7603 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 142.7987 1.038668 101 60 0 0.5 0 0 0 1 
i 13 142.7987 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 142.7987 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 142.8188 2.004093 37 60 0 0.5 0 0 0 1 
i 11 142.8188 2.004093 37 60 0 0.5 0 0 0 1 
i 10 142.8571 1.521381 75 60 0 0.5 0 0 0 1 
i 11 142.8571 1.360477 75 60 0 0.5 0 0 0 1 
i 13 142.8964 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 142.8964 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 142.9583 2.486806 41 60 0 0.5 0 0 0 1 
i 11 142.9583 2.325902 41 60 0 0.5 0 0 0 1 
i 10 142.9618 2.64771 78 60 0 0.5 0 0 0 1 
i 11 142.9618 2.64771 78 60 0 0.5 0 0 0 1 
i 13 142.9853 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 143.0359 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 143.0359 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 143.09 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 143.1283 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 143.1406 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 143.1406 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 143.1598 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 143.1789 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 143.1789 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 143.1789 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 143.1981 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 143.2644 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 143.2801 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 143.2801 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 143.2836 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 143.2836 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 143.3028 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 143.3534 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 143.3534 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 143.3534 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 143.3769 2.004093 53 60 0 0.5 0 0 0 1 
i 11 143.3769 2.004093 53 60 0 0.5 0 0 0 1 
i 13 143.4039 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 143.4423 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 143.5051 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 143.54 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 143.5513 1.360477 58 60 0 0.5 0 0 0 1 
i 11 143.5513 1.360477 58 60 0 0.5 0 0 0 1 
i 10 143.5548 1.521381 95 60 0 0.5 0 0 0 1 
i 11 143.5548 1.360477 95 60 0 0.5 0 0 0 1 
i 10 143.656 2.486806 61 60 0 0.5 0 0 0 1 
i 11 143.656 2.325902 61 60 0 0.5 0 0 0 1 
i 10 143.666 1.360477 29 60 0 0.5 0 0 0 1 
i 13 143.6796 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 143.6943 1.521381 99 60 0 0.5 0 0 0 1 
i 11 143.6943 1.360477 99 60 0 0.5 0 0 0 1 
i 13 143.6987 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 143.6987 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 143.7336 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 143.7336 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 143.7707 0.8777643 32 60 0 0.5 0 0 0 1 
i 13 143.772 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 143.772 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 143.7842 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 143.799 2.64771 102 60 0 0.5 0 0 0 1 
i 11 143.799 2.64771 102 60 0 0.5 0 0 0 1 
i 13 143.8226 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 143.8269 1.038668 29 60 0 0.5 0 0 0 1 
i 13 143.8731 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 143.8731 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 143.8753 0.8777643 35 60 0 0.5 0 0 0 1 
i 13 143.8766 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 143.8766 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 143.9237 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 143.9272 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 143.9316 0.7168602 32 60 0 0.5 0 0 0 1 
i 14 143.9778 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 143.997 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 144.0161 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 144.0161 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 144.0161 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 144.0362 0.7168602 35 60 0 0.5 0 0 0 1 
i 10 144.0419 1.682285 49 60 0 0.5 0 0 0 1 
i 10 144.0746 2.004093 73 60 0 0.5 0 0 0 1 
i 11 144.0746 2.004093 73 60 0 0.5 0 0 0 1 
i 13 144.1208 0.3950519 102 60 0 0.5 0 0 0 1 
i 15 144.1208 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 144.1488 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 144.1488 0.3950519 29 60 0 0.5 0 0 0 1 
i 18 144.1488 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 144.2028 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 144.2141 2.004093 77 60 0 0.5 0 0 0 1 
i 11 144.2141 2.004093 77 60 0 0.5 0 0 0 1 
i 13 144.2534 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 144.2534 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 144.2534 0.3950519 32 60 0 0.5 0 0 0 1 
i 16 144.2534 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 144.3423 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 144.3581 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 144.3581 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 144.3772 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 144.3885 1.360477 82 60 0 0.5 0 0 0 1 
i 11 144.3885 1.360477 82 60 0 0.5 0 0 0 1 
i 13 144.3964 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 144.3964 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 144.4156 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 144.4278 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 144.4278 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 144.4278 0.3950519 37 60 0 0.5 0 0 0 1 
i 16 144.4278 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 144.5168 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 144.5202 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 144.5246 1.038668 49 60 0 0.5 0 0 0 1 
i 13 144.5359 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 144.5359 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 144.5674 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 144.5674 0.3950519 41 60 0 0.5 0 0 0 1 
i 18 144.5674 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 144.5708 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 144.5708 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 144.6079 0.8777643 56 60 0 0.5 0 0 0 1 
i 13 144.6214 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 144.6598 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 144.7104 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 144.7104 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 144.7126 0.8777643 59 60 0 0.5 0 0 0 1 
i 13 144.7644 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 144.7688 0.7168602 56 60 0 0.5 0 0 0 1 
i 10 144.8072 1.360477 94 60 0 0.5 0 0 0 1 
i 11 144.8072 1.360477 94 60 0 0.5 0 0 0 1 
i 10 144.8273 1.521381 30 60 0 0.5 0 0 0 1 
i 11 144.8273 1.360477 30 60 0 0.5 0 0 0 1 
i 13 144.8273 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 144.8735 0.7168602 59 60 0 0.5 0 0 0 1 
i 10 144.9118 2.004093 97 60 0 0.5 0 0 0 1 
i 11 144.9118 2.004093 97 60 0 0.5 0 0 0 1 
i 13 144.986 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 144.986 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 144.986 0.3950519 53 60 0 0.5 0 0 0 1 
i 16 144.986 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 145.04 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 145.0513 2.004093 101 60 0 0.5 0 0 0 1 
i 11 145.0513 2.004093 101 60 0 0.5 0 0 0 1 
i 13 145.0906 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 145.0906 0.3950519 56 60 0 0.5 0 0 0 1 
i 15 145.0906 0.3950519 56 60 0 0.5 0 0 0 1 
i 17 145.0906 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 145.129 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 145.129 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 145.1312 2.64771 71 60 0 0.5 0 0 0 1 
i 10 145.1412 1.521381 39 60 0 0.5 0 0 0 1 
i 11 145.1412 1.360477 39 60 0 0.5 0 0 0 1 
i 13 145.1412 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 145.1796 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 145.1953 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 145.1953 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 145.1953 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 145.2144 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 145.2336 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 145.2336 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 145.265 0.3950519 61 60 0 0.5 0 0 0 1 
i 18 145.265 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 145.2921 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 145.354 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 145.3731 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 145.3731 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 145.408 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 145.408 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 145.4451 0.8777643 80 60 0 0.5 0 0 0 1 
i 13 145.4709 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 145.4709 0.3950519 30 60 0 0.5 0 0 0 1 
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
i 13 145.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 145.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 15 145.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 17 145.8232 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 145.8637 3.774039 92 60 0 0.5 0 0 0 1 
i 13 145.8772 0.3950519 97 60 0 0.5 0 0 0 1 
i 11 145.8816 1.038668 51 60 0 0.5 0 0 0 1 
i 13 145.9278 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 145.9278 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 145.9278 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 145.9278 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 145.9357 1.682285 71 60 0 0.5 0 0 0 1 
i 10 145.9684 0.8777643 95 60 0 0.5 0 0 0 1 
i 10 145.9784 1.521381 63 60 0 0.5 0 0 0 1 
i 11 145.9784 1.360477 63 60 0 0.5 0 0 0 1 
i 13 145.9784 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 146.0168 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 146.0246 3.613135 92 60 0 0.5 0 0 0 1 
i 13 146.0516 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 146.0796 1.360477 29 60 0 0.5 0 0 0 1 
i 11 146.0796 1.360477 29 60 0 0.5 0 0 0 1 
i 13 146.0796 0.3950519 29 60 0 0.5 0 0 0 1 
i 11 146.1293 0.7168602 95 60 0 0.5 0 0 0 1 
i 14 146.2034 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 146.2575 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 146.2823 1.360477 104 60 0 0.5 0 0 0 1 
i 13 146.3464 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 146.3464 0.3950519 92 60 0 0.5 0 0 0 1 
i 18 146.3464 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 146.4432 1.038668 104 60 0 0.5 0 0 0 1 
i 13 146.4511 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 146.4511 0.3950519 95 60 0 0.5 0 0 0 1 
i 16 146.4511 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 146.4982 1.360477 41 60 0 0.5 0 0 0 1 
i 11 146.4982 1.360477 41 60 0 0.5 0 0 0 1 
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
i 10 146.7773 1.360477 49 60 0 0.5 0 0 0 1 
i 11 146.7773 1.360477 49 60 0 0.5 0 0 0 1 
i 13 146.7773 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 146.9011 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 146.9168 1.360477 53 60 0 0.5 0 0 0 1 
i 11 146.9168 0.7168602 53 60 0 0.5 0 0 0 1 
i 13 146.99 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 146.9979 1.038668 83 60 0 0.5 0 0 0 1 
i 14 147.0406 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 147.1418 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 147.1418 0.3950519 41 60 0 0.5 0 0 0 1 
i 15 147.1418 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 147.1959 1.360477 61 60 0 0.5 0 0 0 1 
i 11 147.1959 1.360477 61 60 0 0.5 0 0 0 1 
i 13 147.1959 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 147.2151 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 147.2408 3.774039 30 60 0 0.5 0 0 0 1 
i 13 147.2971 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 147.3197 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 147.3389 1.521381 102 60 0 0.5 0 0 0 1 
i 11 147.3389 1.360477 102 60 0 0.5 0 0 0 1 
i 13 147.3389 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 147.3624 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 147.4017 2.64771 30 60 0 0.5 0 0 0 1 
i 13 147.4017 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 147.4209 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 147.4209 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 147.458 2.325902 27 60 0 0.5 0 0 0 1 
i 10 147.5098 1.360477 70 60 0 0.5 0 0 0 1 
i 13 147.5098 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 147.5369 1.682285 80 60 0 0.5 0 0 0 1 
i 11 147.5369 1.038668 80 60 0 0.5 0 0 0 1 
i 10 147.5548 2.64771 39 60 0 0.5 0 0 0 1 
i 13 147.5604 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 147.5604 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 147.6145 1.199573 73 60 0 0.5 0 0 0 1 
i 11 147.6145 1.360477 73 60 0 0.5 0 0 0 1 
i 13 147.6145 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 147.6337 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 147.6337 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 147.7157 2.325902 39 60 0 0.5 0 0 0 1 
i 13 147.7157 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 147.8203 2.486806 42 60 0 0.5 0 0 0 1 
i 13 147.8203 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 147.8316 1.038668 70 60 0 0.5 0 0 0 1 
i 13 147.8395 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 147.8395 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 147.8395 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 147.8822 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 147.9284 4.900368 82 60 0 0.5 0 0 0 1 
i 11 147.9284 4.900368 82 60 0 0.5 0 0 0 1 
i 13 147.9284 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 147.9407 1.682285 27 60 0 0.5 0 0 0 1 
i 14 147.9407 0.3950519 27 60 0 0.5 0 0 0 1 
i 10 147.9734 2.64771 51 60 0 0.5 0 0 0 1 
i 13 147.9825 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 147.9825 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 148.0453 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 148.0453 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 148.1343 2.325902 51 60 0 0.5 0 0 0 1 
i 13 148.1343 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 148.1421 2.004093 42 60 0 0.5 0 0 0 1 
i 14 148.1535 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 148.1535 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 148.2581 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 148.2773 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 148.3593 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 148.3593 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 148.392 2.64771 63 60 0 0.5 0 0 0 1 
i 14 148.4639 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 148.5023 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 148.5023 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 148.5529 2.325902 63 60 0 0.5 0 0 0 1 
i 13 148.5529 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 148.5721 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 148.5721 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 148.5843 0.3950519 27 60 0 0.5 0 0 0 1 
i 10 148.5912 1.360477 101 60 0 0.5 0 0 0 1 
i 13 148.5912 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 148.671 2.486806 71 60 0 0.5 0 0 0 1 
i 13 148.689 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 148.6959 1.199573 104 60 0 0.5 0 0 0 1 
i 11 148.6959 1.360477 104 60 0 0.5 0 0 0 1 
i 13 148.6959 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 148.7779 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 148.7779 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 148.8106 2.64771 75 60 0 0.5 0 0 0 1 
i 11 148.8241 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 148.832 1.360477 71 60 0 0.5 0 0 0 1 
i 13 148.832 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 148.913 1.038668 101 60 0 0.5 0 0 0 1 
i 13 148.9209 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 148.9209 0.3950519 92 60 0 0.5 0 0 0 1 
i 15 148.9209 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 148.958 3.452231 70 60 0 0.5 0 0 0 1 
i 13 148.9715 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 149.0029 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 149.0897 2.64771 83 60 0 0.5 0 0 0 1 
i 13 149.1076 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 149.1189 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 149.1965 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 149.1965 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 149.2157 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 149.2279 0.3950519 27 60 0 0.5 0 0 0 1 
i 16 149.2279 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 149.2348 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 149.2506 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 149.2933 2.004093 75 60 0 0.5 0 0 0 1 
i 13 149.3326 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 149.3326 0.3950519 30 60 0 0.5 0 0 0 1 
i 15 149.3326 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 149.3395 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 149.3395 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 149.4215 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 149.4407 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 149.4734 3.774039 94 60 0 0.5 0 0 0 1 
i 13 149.4756 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 149.4947 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 149.5724 1.038668 83 60 0 0.5 0 0 0 1 
i 14 149.6151 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 149.6195 2.486806 29 60 0 0.5 0 0 0 1 
i 11 149.6195 2.325902 29 60 0 0.5 0 0 0 1 
i 11 149.6343 2.64771 94 60 0 0.5 0 0 0 1 
i 13 149.6343 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 149.6465 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 149.6465 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 149.6465 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 149.6556 3.452231 90 60 0 0.5 0 0 0 1 
i 13 149.7512 0.3950519 42 60 0 0.5 0 0 0 1 
i 16 149.7512 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 149.7524 3.774039 102 60 0 0.5 0 0 0 1 
i 11 149.7625 1.682285 70 60 0 0.5 0 0 0 1 
i 13 149.8401 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 149.8593 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 149.8593 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 149.892 3.774039 106 60 0 0.5 0 0 0 1 
i 11 149.8986 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 149.9133 2.64771 102 60 0 0.5 0 0 0 1 
i 13 149.9133 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 149.9413 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 149.9762 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 150.0381 2.486806 41 60 0 0.5 0 0 0 1 
i 11 150.0381 2.325902 41 60 0 0.5 0 0 0 1 
i 13 150.0529 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 150.0595 4.739464 37 60 0 0.5 0 0 0 1 
i 13 150.0651 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 150.0651 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 150.0651 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 150.0843 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 150.1192 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 150.1384 2.969518 90 60 0 0.5 0 0 0 1 
i 14 150.1384 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 150.2204 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 150.2587 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 150.2779 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 150.2779 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 150.298 0.7168602 30 60 0 0.5 0 0 0 1 
i 10 150.3172 4.900368 49 60 0 0.5 0 0 0 1 
i 11 150.3172 4.900368 49 60 0 0.5 0 0 0 1 
i 16 150.3442 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 150.3599 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 150.3747 3.291327 106 60 0 0.5 0 0 0 1 
i 11 150.441 0.7168602 71 60 0 0.5 0 0 0 1 
i 10 150.4567 2.486806 53 60 0 0.5 0 0 0 1 
i 11 150.4567 2.325902 53 60 0 0.5 0 0 0 1 
i 13 150.4837 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 150.4837 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 150.4837 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 150.5029 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 150.5051 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 150.5378 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 150.5422 4.256752 37 60 0 0.5 0 0 0 1 
i 13 150.557 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 150.557 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 150.5849 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 150.5849 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 150.6198 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 150.6311 1.360477 58 60 0 0.5 0 0 0 1 
i 13 150.639 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 150.6965 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 150.7279 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 150.7358 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 150.7628 0.3950519 71 60 0 0.5 0 0 0 1 
i 15 150.7628 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 150.7785 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 150.782 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 150.8505 1.360477 32 60 0 0.5 0 0 0 1 
i 11 150.8596 0.7168602 83 60 0 0.5 0 0 0 1 
i 14 150.864 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 150.8967 4.739464 61 60 0 0.5 0 0 0 1 
i 13 150.9023 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 150.9023 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 150.9215 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 150.9529 1.038668 58 60 0 0.5 0 0 0 1 
i 13 150.9529 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 151.0035 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 151.0035 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 151.0114 1.038668 32 60 0 0.5 0 0 0 1 
i 13 151.0576 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 151.1465 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 151.1465 0.3950519 82 60 0 0.5 0 0 0 1 
i 16 151.1465 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 151.1544 4.900368 73 60 0 0.5 0 0 0 1 
i 11 151.1544 4.900368 73 60 0 0.5 0 0 0 1 
i 16 151.1814 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 151.2006 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 151.2285 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 151.2826 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 151.2826 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 151.3332 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 151.3401 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 151.3715 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 151.3794 4.256752 61 60 0 0.5 0 0 0 1 
i 13 151.4221 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 151.4221 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 151.4256 0.3950519 90 60 0 0.5 0 0 0 1 
i 16 151.4256 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 151.4762 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 151.5076 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 151.5651 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 151.5651 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 151.5651 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 151.5965 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 151.6471 0.3950519 41 60 0 0.5 0 0 0 1 
i 11 151.6933 0.7168602 70 60 0 0.5 0 0 0 1 
i 14 151.7012 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 151.7901 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 151.7923 1.360477 59 60 0 0.5 0 0 0 1 
i 10 151.8024 1.360477 27 60 0 0.5 0 0 0 1 
i 11 151.8024 1.360477 27 60 0 0.5 0 0 0 1 
i 13 151.8024 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 151.8024 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 151.8024 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 151.8442 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 151.8442 0.3950519 102 60 0 0.5 0 0 0 1 
i 15 151.8442 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 151.907 1.360477 30 60 0 0.5 0 0 0 1 
i 11 151.907 1.360477 30 60 0 0.5 0 0 0 1 
i 13 151.907 0.3950519 30 60 0 0.5 0 0 0 1 
i 15 151.907 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 151.9262 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 151.9532 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 151.9837 0.3950519 106 60 0 0.5 0 0 0 1 
i 16 151.9837 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 152.0152 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 152.0657 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 152.0692 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 152.1198 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 152.1198 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 152.1311 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 152.1512 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 152.1512 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 152.1625 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 152.2087 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 152.2109 1.360477 71 60 0 0.5 0 0 0 1 
i 10 152.221 1.360477 39 60 0 0.5 0 0 0 1 
i 11 152.221 1.360477 39 60 0 0.5 0 0 0 1 
i 13 152.221 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 152.221 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 152.275 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 152.292 2.325902 101 60 0 0.5 0 0 0 1 
i 10 152.3234 1.038668 65 60 0 0.5 0 0 0 1 
i 10 152.3256 1.360477 42 60 0 0.5 0 0 0 1 
i 11 152.3256 1.360477 42 60 0 0.5 0 0 0 1 
i 13 152.3256 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 152.3256 0.3950519 42 60 0 0.5 0 0 0 1 
i 15 152.3256 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 152.3448 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 152.3718 1.038668 71 60 0 0.5 0 0 0 1 
i 13 152.4338 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 152.4338 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 152.446 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 152.4529 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 152.4878 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 152.5249 1.360477 80 60 0 0.5 0 0 0 1 
i 11 152.5306 0.7168602 94 60 0 0.5 0 0 0 1 
i 13 152.5507 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 152.5698 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 152.5698 0.3950519 49 60 0 0.5 0 0 0 1 
i 15 152.5698 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 152.5969 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 152.6273 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 152.6295 1.360477 83 60 0 0.5 0 0 0 1 
i 10 152.6396 1.360477 51 60 0 0.5 0 0 0 1 
i 11 152.6396 1.360477 51 60 0 0.5 0 0 0 1 
i 13 152.6396 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 152.6396 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 152.6396 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 152.6858 1.038668 80 60 0 0.5 0 0 0 1 
i 13 152.6937 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 152.7128 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 152.7128 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 152.7499 0.7168602 68 60 0 0.5 0 0 0 1 
i 13 152.7634 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 152.7747 1.682285 101 60 0 0.5 0 0 0 1 
i 11 152.7904 1.038668 83 60 0 0.5 0 0 0 1 
i 13 152.7948 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 152.8062 0.3950519 65 60 0 0.5 0 0 0 1 
i 11 152.8096 0.7168602 102 60 0 0.5 0 0 0 1 
i 14 152.8524 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 152.8646 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 152.8838 1.360477 58 60 0 0.5 0 0 0 1 
i 11 152.8838 1.360477 58 60 0 0.5 0 0 0 1 
i 14 152.8838 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 152.8838 0.3950519 58 60 0 0.5 0 0 0 1 
i 11 152.9108 0.3950519 68 60 0 0.5 0 0 0 1 
i 10 152.9435 1.360477 92 60 0 0.5 0 0 0 1 
i 13 152.9693 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 152.9884 0.3950519 61 60 0 0.5 0 0 0 1 
i 15 152.9884 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 152.9985 1.521381 29 60 0 0.5 0 0 0 1 
i 13 153.0076 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 153.0211 3.452231 85 60 0 0.5 0 0 0 1 
i 10 153.0481 1.360477 95 60 0 0.5 0 0 0 1 
i 10 153.0582 1.360477 63 60 0 0.5 0 0 0 1 
i 15 153.0582 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 153.0965 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 153.1031 2.64771 32 60 0 0.5 0 0 0 1 
i 11 153.1044 1.038668 92 60 0 0.5 0 0 0 1 
i 13 153.1123 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 153.1314 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 153.1594 1.360477 29 60 0 0.5 0 0 0 1 
i 13 153.1594 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 153.1594 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 153.182 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 153.2091 1.038668 95 60 0 0.5 0 0 0 1 
i 13 153.2134 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 153.264 2.325902 32 60 0 0.5 0 0 0 1 
i 13 153.264 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 153.264 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 153.271 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 153.271 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 153.2832 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 153.3024 1.360477 70 60 0 0.5 0 0 0 1 
i 11 153.3024 1.360477 70 60 0 0.5 0 0 0 1 
i 13 153.3024 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 153.3024 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 153.3621 1.360477 104 60 0 0.5 0 0 0 1 
i 11 153.38 1.038668 63 60 0 0.5 0 0 0 1 
i 13 153.407 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 153.407 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 153.407 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 153.4171 1.521381 41 60 0 0.5 0 0 0 1 
i 13 153.4262 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 153.4385 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 153.4385 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 153.4825 0.7168602 89 60 0 0.5 0 0 0 1 
i 11 153.5038 1.038668 85 60 0 0.5 0 0 0 1 
i 11 153.523 1.038668 104 60 0 0.5 0 0 0 1 
i 13 153.5274 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 153.5309 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 153.578 1.360477 41 60 0 0.5 0 0 0 1 
i 13 153.578 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 153.578 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 153.632 0.3950519 61 60 0 0.5 0 0 0 1 
i 13 153.7018 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 153.721 1.360477 82 60 0 0.5 0 0 0 1 
i 11 153.721 1.360477 82 60 0 0.5 0 0 0 1 
i 13 153.721 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 153.721 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 153.721 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 153.7402 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 153.803 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 153.8357 1.521381 53 60 0 0.5 0 0 0 1 
i 13 153.8448 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 153.8571 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 153.8571 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 153.9077 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 153.946 0.3950519 70 60 0 0.5 0 0 0 1 
i 11 153.9966 1.360477 53 60 0 0.5 0 0 0 1 
i 13 153.9966 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 153.9966 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 154.0001 1.360477 90 60 0 0.5 0 0 0 1 
i 11 154.0001 1.360477 90 60 0 0.5 0 0 0 1 
i 13 154.0001 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 154.0001 0.3950519 90 60 0 0.5 0 0 0 1 
i 15 154.0001 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 154.045 2.64771 59 60 0 0.5 0 0 0 1 
i 13 154.0507 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 154.0821 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 154.1396 1.360477 94 60 0 0.5 0 0 0 1 
i 11 154.1396 1.360477 94 60 0 0.5 0 0 0 1 
i 13 154.1396 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 154.1396 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 154.2059 2.004093 59 60 0 0.5 0 0 0 1 
i 13 154.2059 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 154.2059 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 154.2159 8.44026 27 60 0 0.5 0 0 0 1 
i 13 154.2216 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 154.2543 1.521381 65 60 0 0.5 0 0 0 1 
i 13 154.2757 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 154.2757 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 154.3206 0.555956 30 60 0 0.5 0 0 0 1 
i 10 154.3589 2.64771 68 60 0 0.5 0 0 0 1 
i 13 154.3646 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 154.3768 0.7168602 27 60 0 0.5 0 0 0 1 
i 13 154.3768 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 154.3768 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 154.3768 0.3950519 27 60 0 0.5 0 0 0 1 
i 11 154.4152 0.7168602 65 60 0 0.5 0 0 0 1 
i 13 154.4152 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 154.4187 1.360477 102 60 0 0.5 0 0 0 1 
i 11 154.4187 1.360477 102 60 0 0.5 0 0 0 1 
i 13 154.4187 0.3950519 102 60 0 0.5 0 0 0 1 
i 15 154.4187 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 154.4636 1.843189 71 60 0 0.5 0 0 0 1 
i 13 154.4693 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 154.4815 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 154.4815 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 154.4815 0.3950519 30 60 0 0.5 0 0 0 1 
i 16 154.4815 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 154.5007 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 154.5198 0.7168602 68 60 0 0.5 0 0 0 1 
i 13 154.5198 0.3950519 68 60 0 0.5 0 0 0 1 
i 17 154.5513 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 154.5582 1.360477 106 60 0 0.5 0 0 0 1 
i 11 154.5582 1.360477 106 60 0 0.5 0 0 0 1 
i 13 154.5582 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 154.5582 0.3950519 106 60 0 0.5 0 0 0 1 
i 15 154.5582 0.3950519 106 60 0 0.5 0 0 0 1 
i 11 154.6245 1.682285 71 60 0 0.5 0 0 0 1 
i 13 154.6245 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 154.6245 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 154.6346 1.360477 39 60 0 0.5 0 0 0 1 
i 13 154.6402 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 154.6437 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 154.6943 0.3950519 73 60 0 0.5 0 0 0 1 
i 14 154.6943 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 154.7392 3.774039 42 60 0 0.5 0 0 0 1 
i 10 154.7775 1.843189 80 60 0 0.5 0 0 0 1 
i 13 154.7832 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 154.7911 1.682285 85 60 0 0.5 0 0 0 1 
i 11 154.7955 1.038668 39 60 0 0.5 0 0 0 1 
i 13 154.7955 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 154.7955 0.3950519 39 60 0 0.5 0 0 0 1 
i 16 154.7955 0.3950519 39 60 0 0.5 0 0 0 1 
i 17 154.7955 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 154.8495 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 154.8822 1.843189 83 60 0 0.5 0 0 0 1 
i 11 154.9001 0.7168602 42 60 0 0.5 0 0 0 1 
i 13 154.9001 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 154.9001 0.3950519 42 60 0 0.5 0 0 0 1 
i 15 154.9001 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 154.9193 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 154.9385 1.682285 80 60 0 0.5 0 0 0 1 
i 13 154.9385 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 154.9385 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 155.0205 0.3950519 27 60 0 0.5 0 0 0 1 
i 11 155.0431 1.682285 83 60 0 0.5 0 0 0 1 
i 13 155.0431 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 155.0431 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 155.0532 1.360477 51 60 0 0.5 0 0 0 1 
i 13 155.0588 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 155.0623 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 155.0915 1.521381 89 60 0 0.5 0 0 0 1 
i 14 155.1129 0.3950519 85 60 0 0.5 0 0 0 1 
i 10 155.1578 3.774039 54 60 0 0.5 0 0 0 1 
i 13 155.1635 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 155.1949 0.3950519 32 60 0 0.5 0 0 0 1 
i 10 155.1962 1.843189 92 60 0 0.5 0 0 0 1 
i 13 155.2018 0.3950519 106 60 0 0.5 0 0 0 1 
i 11 155.2141 1.038668 51 60 0 0.5 0 0 0 1 
i 13 155.2141 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 155.2141 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 155.2141 0.3950519 51 60 0 0.5 0 0 0 1 
i 17 155.2141 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 155.2524 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 155.2524 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 155.2681 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 155.2725 2.64771 25 60 0 0.5 0 0 0 1 
i 10 155.3008 2.64771 95 60 0 0.5 0 0 0 1 
i 13 155.3187 0.3950519 54 60 0 0.5 0 0 0 1 
i 17 155.3187 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 155.3379 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 155.3423 7.153026 27 60 0 0.5 0 0 0 1 
i 11 155.3571 1.682285 92 60 0 0.5 0 0 0 1 
i 13 155.3571 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 155.3571 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 155.3806 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 155.4391 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 155.4617 2.325902 95 60 0 0.5 0 0 0 1 
i 13 155.4617 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 155.4617 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 155.4718 8.44026 63 60 0 0.5 0 0 0 1 
i 11 155.4853 1.360477 68 60 0 0.5 0 0 0 1 
i 13 155.4931 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 155.4931 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 155.4931 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 155.5101 1.521381 101 60 0 0.5 0 0 0 1 
i 13 155.5437 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 155.5742 1.038668 89 60 0 0.5 0 0 0 1 
i 13 155.5821 0.3950519 80 60 0 0.5 0 0 0 1 
i 10 155.5865 2.64771 34 60 0 0.5 0 0 0 1 
i 11 155.5865 2.325902 34 60 0 0.5 0 0 0 1 
i 11 155.5943 2.325902 25 60 0 0.5 0 0 0 1 
i 14 155.5943 0.3950519 25 60 0 0.5 0 0 0 1 
i 10 155.6148 2.64771 104 60 0 0.5 0 0 0 1 
i 11 155.6327 5.865793 63 60 0 0.5 0 0 0 1 
i 13 155.6327 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 155.6327 0.3950519 63 60 0 0.5 0 0 0 1 
i 16 155.6327 0.3950519 63 60 0 0.5 0 0 0 1 
i 17 155.6327 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 155.6405 3.291327 54 60 0 0.5 0 0 0 1 
i 14 155.6641 0.3950519 27 60 0 0.5 0 0 0 1 
i 11 155.671 1.360477 101 60 0 0.5 0 0 0 1 
i 13 155.671 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 155.671 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 155.6867 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 155.6911 2.64771 37 60 0 0.5 0 0 0 1 
i 11 155.6911 2.64771 37 60 0 0.5 0 0 0 1 
i 13 155.7181 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 155.7565 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 155.7757 2.004093 104 60 0 0.5 0 0 0 1 
i 13 155.7757 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 155.7757 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 155.8071 0.3950519 68 60 0 0.5 0 0 0 1 
i 17 155.8071 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 155.8655 2.64771 42 60 0 0.5 0 0 0 1 
i 10 155.8904 1.360477 75 60 0 0.5 0 0 0 1 
i 13 155.896 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 155.9083 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 155.9083 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 155.9117 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 155.9117 0.3950519 71 60 0 0.5 0 0 0 1 
i 16 155.9117 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 155.9623 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 155.995 3.774039 78 60 0 0.5 0 0 0 1 
i 13 156.0007 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 156.0051 2.64771 46 60 0 0.5 0 0 0 1 
i 11 156.0051 1.038668 46 60 0 0.5 0 0 0 1 
i 13 156.0129 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 156.0129 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 156.0513 0.7168602 75 60 0 0.5 0 0 0 1 
i 13 156.0513 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 156.0513 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 156.0513 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 156.0905 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 156.1053 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 156.1097 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 156.1367 0.3950519 59 60 0 0.5 0 0 0 1 
i 17 156.1559 0.3950519 78 60 0 0.5 0 0 0 1 
i 14 156.1873 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 156.2257 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 156.2257 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 156.2257 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 156.2379 0.3950519 25 60 0 0.5 0 0 0 1 
i 10 156.2706 2.486806 49 60 0 0.5 0 0 0 1 
i 13 156.2763 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 156.3077 0.3950519 27 60 0 0.5 0 0 0 1 
i 10 156.309 1.360477 87 60 0 0.5 0 0 0 1 
i 13 156.3146 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 156.3303 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 156.3303 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 156.3303 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 156.4124 1.682285 30 60 0 0.5 0 0 0 1 
i 13 156.4124 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 156.4136 3.774039 90 60 0 0.5 0 0 0 1 
i 13 156.4193 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 156.4237 2.64771 58 60 0 0.5 0 0 0 1 
i 11 156.4237 2.64771 58 60 0 0.5 0 0 0 1 
i 13 156.4315 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 156.4315 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 156.4507 0.3950519 68 60 0 0.5 0 0 0 1 
i 11 156.4699 1.038668 87 60 0 0.5 0 0 0 1 
i 13 156.4699 0.3950519 87 60 0 0.5 0 0 0 1 
i 17 156.4699 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 156.4777 1.682285 78 60 0 0.5 0 0 0 1 
i 13 156.5519 0.3950519 34 60 0 0.5 0 0 0 1 
i 11 156.5745 0.7168602 90 60 0 0.5 0 0 0 1 
i 13 156.5745 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 156.5745 0.3950519 90 60 0 0.5 0 0 0 1 
i 15 156.5745 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 156.6059 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 156.6059 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 156.6443 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 156.6443 0.3950519 92 60 0 0.5 0 0 0 1 
i 16 156.6443 0.3950519 92 60 0 0.5 0 0 0 1 
i 13 156.6565 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 156.6949 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 156.7276 8.44026 99 60 0 0.5 0 0 0 1 
i 11 156.7342 1.360477 30 60 0 0.5 0 0 0 1 
i 14 156.7455 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 156.7489 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 156.7489 0.3950519 95 60 0 0.5 0 0 0 1 
i 17 156.7489 0.3950519 95 60 0 0.5 0 0 0 1 
i 11 156.7533 1.682285 49 60 0 0.5 0 0 0 1 
i 13 156.7995 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 156.831 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 156.8322 0.555956 102 60 0 0.5 0 0 0 1 
i 10 156.8423 2.64771 70 60 0 0.5 0 0 0 1 
i 11 156.8423 2.64771 70 60 0 0.5 0 0 0 1 
i 13 156.8815 0.3950519 25 60 0 0.5 0 0 0 1 
i 15 156.8815 0.3950519 25 60 0 0.5 0 0 0 1 
i 11 156.8885 3.291327 99 60 0 0.5 0 0 0 1 
i 17 156.8885 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 156.9199 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 156.9199 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 156.9469 2.64771 73 60 0 0.5 0 0 0 1 
i 11 156.9469 2.64771 73 60 0 0.5 0 0 0 1 
i 13 156.9513 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 156.9513 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 156.9705 0.3950519 46 60 0 0.5 0 0 0 1 
i 10 156.984 6.50941 51 60 0 0.5 0 0 0 1 
i 11 156.9931 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 156.9931 0.3950519 102 60 0 0.5 0 0 0 1 
i 14 156.9931 0.3950519 102 60 0 0.5 0 0 0 1 
i 16 156.9931 0.3950519 102 60 0 0.5 0 0 0 1 
i 15 157.056 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 157.0629 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 157.0629 0.3950519 104 60 0 0.5 0 0 0 1 
i 15 157.0629 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 157.0751 0.3950519 49 60 0 0.5 0 0 0 1 
i 13 157.1135 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 157.1449 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 157.1641 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 157.1641 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 157.1955 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 157.1955 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 157.2181 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 157.2496 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 157.2687 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 157.2923 1.360477 46 60 0 0.5 0 0 0 1 
i 13 157.3002 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 157.3002 0.3950519 37 60 0 0.5 0 0 0 1 
i 15 157.3002 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 157.3655 2.64771 85 60 0 0.5 0 0 0 1 
i 11 157.3655 2.64771 85 60 0 0.5 0 0 0 1 
i 13 157.3891 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 157.3926 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 157.4432 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 157.4667 1.038668 51 60 0 0.5 0 0 0 1 
i 13 157.4746 0.3950519 42 60 0 0.5 0 0 0 1 
i 15 157.4746 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 157.4894 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 157.5252 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 157.5321 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 157.5399 2.64771 90 60 0 0.5 0 0 0 1 
i 13 157.5635 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 157.5827 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 157.5949 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 157.6141 0.3950519 46 60 0 0.5 0 0 0 1 
i 10 157.6795 2.64771 94 60 0 0.5 0 0 0 1 
i 11 157.6795 2.64771 94 60 0 0.5 0 0 0 1 
i 13 157.6873 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 157.6873 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 157.6996 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 157.7065 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 157.7188 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 157.7188 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 157.7436 2.164998 82 60 0 0.5 0 0 0 1 
i 13 157.8077 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 157.8112 0.555956 107 60 0 0.5 0 0 0 1 
i 13 157.8112 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 157.8391 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 157.8618 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 157.8932 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 157.8932 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 157.8932 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 157.9124 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 157.9303 2.486806 32 60 0 0.5 0 0 0 1 
i 13 157.9438 0.3950519 37 60 0 0.5 0 0 0 1 
i 13 158.0013 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 158.0013 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 158.0327 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 158.0327 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 158.0868 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 158.0912 2.325902 32 60 0 0.5 0 0 0 1 
i 10 158.0981 2.64771 106 60 0 0.5 0 0 0 1 
i 11 158.0981 2.64771 106 60 0 0.5 0 0 0 1 
i 13 158.1182 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 158.1744 4.900368 39 60 0 0.5 0 0 0 1 
i 13 158.1757 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 158.1757 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 158.2071 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 158.2071 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 158.2071 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 158.2263 1.360477 82 60 0 0.5 0 0 0 1 
i 13 158.2263 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 158.2385 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 158.2385 0.3950519 27 60 0 0.5 0 0 0 1 
i 10 158.2442 2.486806 41 60 0 0.5 0 0 0 1 
i 13 158.2577 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 158.331 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 158.3353 4.57856 39 60 0 0.5 0 0 0 1 
i 10 158.3489 2.486806 44 60 0 0.5 0 0 0 1 
i 13 158.3624 0.3950519 49 60 0 0.5 0 0 0 1 
i 11 158.4051 2.325902 41 60 0 0.5 0 0 0 1 
i 11 158.4086 1.360477 78 60 0 0.5 0 0 0 1 
i 13 158.413 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 158.413 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 158.4199 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 158.4321 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 158.4413 2.164998 102 60 0 0.5 0 0 0 1 
i 13 158.4513 0.3950519 70 60 0 0.5 0 0 0 1 
i 14 158.4513 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 158.4513 0.3950519 70 60 0 0.5 0 0 0 1 
i 10 158.4535 2.325902 47 60 0 0.5 0 0 0 1 
i 13 158.5054 0.3950519 90 60 0 0.5 0 0 0 1 
i 11 158.5098 2.325902 44 60 0 0.5 0 0 0 1 
i 13 158.5368 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 158.556 0.3950519 73 60 0 0.5 0 0 0 1 
i 15 158.556 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 158.6022 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 158.6144 2.325902 47 60 0 0.5 0 0 0 1 
i 15 158.6257 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 158.6449 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 158.6572 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 158.6572 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 158.6628 2.325902 53 60 0 0.5 0 0 0 1 
i 13 158.6763 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 158.7269 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 158.7269 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 158.7304 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 158.7304 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 158.754 4.57856 51 60 0 0.5 0 0 0 1 
i 10 158.7675 2.486806 56 60 0 0.5 0 0 0 1 
i 10 158.7866 5.543985 75 60 0 0.5 0 0 0 1 
i 13 158.8193 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 158.8237 2.325902 53 60 0 0.5 0 0 0 1 
i 13 158.8316 0.3950519 44 60 0 0.5 0 0 0 1 
i 14 158.8316 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 158.8507 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 158.8699 0.3950519 82 60 0 0.5 0 0 0 1 
i 10 158.8721 7.31393 59 60 0 0.5 0 0 0 1 
i 13 158.8822 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 158.924 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 158.9284 1.038668 56 60 0 0.5 0 0 0 1 
i 13 158.9362 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 158.9362 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 158.9746 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 158.9746 0.3950519 85 60 0 0.5 0 0 0 1 
i 15 158.9746 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 159.033 2.004093 59 60 0 0.5 0 0 0 1 
i 13 159.0566 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 159.0635 0.3950519 106 60 0 0.5 0 0 0 1 
i 11 159.0714 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 159.0758 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 159.0949 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 159.1455 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 159.1455 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 159.149 0.3950519 90 60 0 0.5 0 0 0 1 
i 15 159.149 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 159.1861 2.486806 68 60 0 0.5 0 0 0 1 
i 13 159.1996 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 159.2323 1.199573 97 60 0 0.5 0 0 0 1 
i 11 159.2458 1.360477 102 60 0 0.5 0 0 0 1 
i 11 159.2694 4.900368 75 60 0 0.5 0 0 0 1 
i 13 159.2694 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 159.2885 0.3950519 94 60 0 0.5 0 0 0 1 
i 14 159.2885 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 159.2885 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 159.2907 2.325902 71 60 0 0.5 0 0 0 1 
i 13 159.3008 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 159.347 2.325902 68 60 0 0.5 0 0 0 1 
i 13 159.3548 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 159.3548 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 159.3705 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 159.374 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 159.4516 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 159.4629 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 159.4629 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 159.4752 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 159.4944 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 159.4944 0.3950519 63 60 0 0.5 0 0 0 1 
i 10 159.5 2.325902 77 60 0 0.5 0 0 0 1 
i 13 159.5135 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 159.5258 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 159.5258 0.3950519 27 60 0 0.5 0 0 0 1 
i 16 159.5258 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 159.5676 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 159.5798 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 159.6047 2.486806 80 60 0 0.5 0 0 0 1 
i 13 159.6182 0.3950519 85 60 0 0.5 0 0 0 1 
i 11 159.6609 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 159.6688 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 159.6688 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 159.7002 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 159.7002 0.3950519 32 60 0 0.5 0 0 0 1 
i 15 159.7002 0.3950519 32 60 0 0.5 0 0 0 1 
i 16 159.7002 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 159.7071 0.3950519 106 60 0 0.5 0 0 0 1 
i 15 159.7071 0.3950519 106 60 0 0.5 0 0 0 1 
i 11 159.715 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 159.7194 0.3950519 51 60 0 0.5 0 0 0 1 
i 11 159.7656 2.325902 80 60 0 0.5 0 0 0 1 
i 14 159.7734 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 159.7891 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 159.7926 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 159.8489 4.900368 87 60 0 0.5 0 0 0 1 
i 13 159.8938 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 159.913 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 159.913 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 159.9174 0.3950519 29 60 0 0.5 0 0 0 1 
i 10 159.9186 2.164998 89 60 0 0.5 0 0 0 1 
i 13 159.9321 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 159.9444 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 159.9444 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 159.9444 0.3950519 39 60 0 0.5 0 0 0 1 
i 16 159.9444 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 159.9827 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 159.9984 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 160.0098 4.57856 87 60 0 0.5 0 0 0 1 
i 13 160.0142 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 160.0142 0.3950519 41 60 0 0.5 0 0 0 1 
i 16 160.0142 0.3950519 41 60 0 0.5 0 0 0 1 
i 10 160.0311 6.992122 83 60 0 0.5 0 0 0 1 
i 13 160.0368 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 160.0468 1.521381 65 60 0 0.5 0 0 0 1 
i 11 160.0795 2.004093 89 60 0 0.5 0 0 0 1 
i 13 160.0874 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 160.0874 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 160.0952 1.682285 71 60 0 0.5 0 0 0 1 
i 13 160.1066 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 160.1131 2.64771 30 60 0 0.5 0 0 0 1 
i 13 160.1188 0.3950519 44 60 0 0.5 0 0 0 1 
i 14 160.1188 0.3950519 44 60 0 0.5 0 0 0 1 
i 16 160.1188 0.3950519 44 60 0 0.5 0 0 0 1 
i 10 160.1279 2.325902 95 60 0 0.5 0 0 0 1 
i 13 160.138 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 160.1694 0.3950519 27 60 0 0.5 0 0 0 1 
i 10 160.1842 2.325902 92 60 0 0.5 0 0 0 1 
i 11 160.1842 1.038668 92 60 0 0.5 0 0 0 1 
i 14 160.192 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 160.2112 0.3950519 102 60 0 0.5 0 0 0 1 
i 11 160.2156 1.038668 56 60 0 0.5 0 0 0 1 
i 13 160.2235 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 160.2235 0.3950519 47 60 0 0.5 0 0 0 1 
i 10 160.2527 2.64771 34 60 0 0.5 0 0 0 1 
i 13 160.2741 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 160.2888 2.325902 95 60 0 0.5 0 0 0 1 
i 11 160.3045 1.682285 77 60 0 0.5 0 0 0 1 
i 13 160.3124 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 160.3316 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 160.3316 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 160.3372 2.325902 101 60 0 0.5 0 0 0 1 
i 13 160.3507 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 160.363 0.3950519 51 60 0 0.5 0 0 0 1 
i 16 160.363 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 160.363 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 160.4013 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 160.4013 0.3950519 89 60 0 0.5 0 0 0 1 
i 11 160.4136 2.325902 34 60 0 0.5 0 0 0 1 
i 13 160.4136 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 160.417 0.3950519 71 60 0 0.5 0 0 0 1 
i 11 160.4284 4.57856 99 60 0 0.5 0 0 0 1 
i 13 160.4328 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 160.4328 0.3950519 53 60 0 0.5 0 0 0 1 
i 15 160.4328 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 160.4419 2.486806 104 60 0 0.5 0 0 0 1 
i 11 160.4981 2.325902 101 60 0 0.5 0 0 0 1 
i 11 160.5138 1.038668 83 60 0 0.5 0 0 0 1 
i 11 160.5296 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 160.5318 2.64771 42 60 0 0.5 0 0 0 1 
i 16 160.5374 0.3950519 56 60 0 0.5 0 0 0 1 
i 10 160.5465 7.153026 107 60 0 0.5 0 0 0 1 
i 13 160.5566 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 160.588 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 160.5959 2.004093 30 60 0 0.5 0 0 0 1 
i 11 160.6028 2.325902 104 60 0 0.5 0 0 0 1 
i 14 160.6106 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 160.6106 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 160.6264 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 160.6421 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 160.6421 0.3950519 59 60 0 0.5 0 0 0 1 
i 16 160.6421 0.3950519 59 60 0 0.5 0 0 0 1 
i 10 160.6713 2.64771 46 60 0 0.5 0 0 0 1 
i 11 160.6927 2.325902 42 60 0 0.5 0 0 0 1 
i 13 160.6927 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 160.7074 6.831218 107 60 0 0.5 0 0 0 1 
i 13 160.731 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 160.7502 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 160.7816 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 160.7816 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 160.7816 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 160.813 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 160.813 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 160.8199 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 160.8199 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 160.8322 2.325902 46 60 0 0.5 0 0 0 1 
i 13 160.8322 0.3950519 46 60 0 0.5 0 0 0 1 
i 16 160.8514 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 160.9177 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 160.9246 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 160.9246 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 160.9504 2.64771 54 60 0 0.5 0 0 0 1 
i 13 160.956 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 160.956 0.3950519 68 60 0 0.5 0 0 0 1 
i 15 160.956 0.3950519 68 60 0 0.5 0 0 0 1 
i 16 160.956 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 160.9752 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 161.0066 0.3950519 51 60 0 0.5 0 0 0 1 
i 10 161.028 4.739464 47 60 0 0.5 0 0 0 1 
i 13 161.0292 0.3950519 107 60 0 0.5 0 0 0 1 
i 14 161.0292 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 161.045 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 161.0572 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 161.0572 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 161.0607 0.3950519 71 60 0 0.5 0 0 0 1 
i 10 161.0899 2.64771 58 60 0 0.5 0 0 0 1 
i 13 161.1113 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 161.1496 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 161.1732 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 161.2002 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 161.2002 0.3950519 75 60 0 0.5 0 0 0 1 
i 16 161.2002 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 161.2316 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 161.2316 0.3950519 39 60 0 0.5 0 0 0 1 
i 11 161.2508 2.325902 58 60 0 0.5 0 0 0 1 
i 13 161.2508 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 161.253 4.095847 35 60 0 0.5 0 0 0 1 
i 13 161.2543 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 161.27 0.3950519 77 60 0 0.5 0 0 0 1 
i 11 161.2857 1.360477 59 60 0 0.5 0 0 0 1 
i 13 161.2857 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 161.3363 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 161.3363 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 161.369 2.64771 66 60 0 0.5 0 0 0 1 
i 13 161.3746 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 161.3746 0.3950519 80 60 0 0.5 0 0 0 1 
i 15 161.3746 0.3950519 80 60 0 0.5 0 0 0 1 
i 16 161.3746 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 161.3938 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 161.4139 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 161.4252 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 161.4331 2.004093 54 60 0 0.5 0 0 0 1 
i 13 161.4566 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 161.4636 0.3950519 101 60 0 0.5 0 0 0 1 
i 11 161.4714 1.038668 92 60 0 0.5 0 0 0 1 
i 13 161.4758 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 161.4758 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 161.4793 0.3950519 83 60 0 0.5 0 0 0 1 
i 16 161.4793 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 161.5085 2.64771 70 60 0 0.5 0 0 0 1 
i 14 161.5107 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 161.5299 1.360477 66 60 0 0.5 0 0 0 1 
i 13 161.5299 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 161.5613 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 161.5682 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 161.6188 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 161.6188 0.3950519 87 60 0 0.5 0 0 0 1 
i 15 161.6188 0.3950519 87 60 0 0.5 0 0 0 1 
i 16 161.6188 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 161.6502 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 161.6502 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 161.6694 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 161.6729 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 161.6886 0.3950519 89 60 0 0.5 0 0 0 1 
i 14 161.6886 0.3950519 89 60 0 0.5 0 0 0 1 
i 13 161.7008 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 161.7357 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 161.747 2.004093 63 60 0 0.5 0 0 0 1 
i 14 161.7549 0.3950519 54 60 0 0.5 0 0 0 1 
i 10 161.7876 2.64771 78 60 0 0.5 0 0 0 1 
i 16 161.7932 0.3950519 92 60 0 0.5 0 0 0 1 
i 11 161.8011 5.222176 83 60 0 0.5 0 0 0 1 
i 11 161.8325 1.038668 47 60 0 0.5 0 0 0 1 
i 13 161.8438 0.3950519 75 60 0 0.5 0 0 0 1 
i 13 161.8752 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 161.8944 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 161.8944 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 161.8979 0.3950519 95 60 0 0.5 0 0 0 1 
i 14 161.8979 0.3950519 95 60 0 0.5 0 0 0 1 
i 15 161.8979 0.3950519 95 60 0 0.5 0 0 0 1 
i 10 161.9271 2.64771 82 60 0 0.5 0 0 0 1 
i 13 161.9293 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 161.9485 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 161.9799 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 161.9912 2.004093 70 60 0 0.5 0 0 0 1 
i 13 162.0374 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 162.0374 0.3950519 99 60 0 0.5 0 0 0 1 
i 16 162.0374 0.3950519 99 60 0 0.5 0 0 0 1 
i 11 162.0575 3.291327 35 60 0 0.5 0 0 0 1 
i 14 162.0688 0.3950519 63 60 0 0.5 0 0 0 1 
i 11 162.088 2.325902 82 60 0 0.5 0 0 0 1 
i 13 162.088 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 162.1002 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 162.1002 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 162.1002 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 162.1072 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 162.1072 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 162.1194 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 162.1229 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 162.1735 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 162.2049 0.3950519 30 60 0 0.5 0 0 0 1 
i 15 162.2049 0.3950519 30 60 0 0.5 0 0 0 1 
i 10 162.2062 2.64771 90 60 0 0.5 0 0 0 1 
i 13 162.2118 0.3950519 104 60 0 0.5 0 0 0 1 
i 14 162.2118 0.3950519 104 60 0 0.5 0 0 0 1 
i 16 162.2118 0.3950519 104 60 0 0.5 0 0 0 1 
i 13 162.2624 0.3950519 87 60 0 0.5 0 0 0 1 
i 11 162.2703 2.004093 78 60 0 0.5 0 0 0 1 
i 13 162.2938 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 162.313 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 162.3165 0.3950519 107 60 0 0.5 0 0 0 1 
i 14 162.3165 0.3950519 107 60 0 0.5 0 0 0 1 
i 16 162.3165 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 162.3444 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 162.3444 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 162.3444 0.3950519 34 60 0 0.5 0 0 0 1 
i 10 162.3457 2.64771 94 60 0 0.5 0 0 0 1 
i 10 162.3523 1.360477 25 60 0 0.5 0 0 0 1 
i 11 162.3523 1.360477 25 60 0 0.5 0 0 0 1 
i 11 162.3671 2.325902 90 60 0 0.5 0 0 0 1 
i 13 162.3671 0.3950519 90 60 0 0.5 0 0 0 1 
i 15 162.3793 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 162.3985 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 162.4874 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 162.4874 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 162.4918 1.360477 29 60 0 0.5 0 0 0 1 
i 11 162.4918 1.360477 29 60 0 0.5 0 0 0 1 
i 13 162.5066 0.3950519 94 60 0 0.5 0 0 0 1 
i 13 162.5189 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 162.5189 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 162.5189 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 162.538 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 162.5729 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 162.5921 0.3950519 78 60 0 0.5 0 0 0 1 
i 10 162.5965 1.360477 32 60 0 0.5 0 0 0 1 
i 11 162.5965 1.360477 32 60 0 0.5 0 0 0 1 
i 13 162.6235 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 162.6235 0.3950519 42 60 0 0.5 0 0 0 1 
i 15 162.6235 0.3950519 42 60 0 0.5 0 0 0 1 
i 10 162.6248 2.64771 102 60 0 0.5 0 0 0 1 
i 13 162.6741 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 162.681 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 162.7124 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 162.7316 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 162.7316 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 162.763 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 162.763 0.3950519 46 60 0 0.5 0 0 0 1 
i 15 162.763 0.3950519 46 60 0 0.5 0 0 0 1 
i 10 162.7643 2.64771 106 60 0 0.5 0 0 0 1 
i 13 162.7665 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 162.7665 0.3950519 83 60 0 0.5 0 0 0 1 
i 10 162.7709 1.360477 37 60 0 0.5 0 0 0 1 
i 11 162.7709 1.360477 37 60 0 0.5 0 0 0 1 
i 13 162.7857 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 162.7979 0.3950519 47 60 0 0.5 0 0 0 1 
i 15 162.7979 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 162.8136 0.3950519 29 60 0 0.5 0 0 0 1 
i 13 162.8171 0.3950519 66 60 0 0.5 0 0 0 1 
i 11 162.8284 2.004093 94 60 0 0.5 0 0 0 1 
i 11 162.8947 2.325902 59 60 0 0.5 0 0 0 1 
i 13 162.906 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 162.906 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 162.9104 1.360477 41 60 0 0.5 0 0 0 1 
i 11 162.9104 1.360477 41 60 0 0.5 0 0 0 1 
i 13 162.9183 0.3950519 32 60 0 0.5 0 0 0 1 
i 11 162.9252 2.325902 106 60 0 0.5 0 0 0 1 
i 13 162.9252 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 162.9375 0.3950519 51 60 0 0.5 0 0 0 1 
i 14 162.9375 0.3950519 51 60 0 0.5 0 0 0 1 
i 15 162.9375 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 162.9566 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 162.9601 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 163.0107 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 163.0107 0.3950519 90 60 0 0.5 0 0 0 1 
i 10 163.0151 1.360477 44 60 0 0.5 0 0 0 1 
i 11 163.0151 1.360477 44 60 0 0.5 0 0 0 1 
i 13 163.0229 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 163.0421 0.3950519 54 60 0 0.5 0 0 0 1 
i 15 163.0421 0.3950519 54 60 0 0.5 0 0 0 1 
i 13 163.0927 0.3950519 37 60 0 0.5 0 0 0 1 
i 11 163.1075 2.004093 102 60 0 0.5 0 0 0 1 
i 11 163.1197 2.64771 47 60 0 0.5 0 0 0 1 
i 13 163.1311 0.3950519 75 60 0 0.5 0 0 0 1 
i 11 163.1389 0.7168602 66 60 0 0.5 0 0 0 1 
i 14 163.1502 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 163.1524 3.452231 71 60 0 0.5 0 0 0 1 
i 13 163.1816 0.3950519 58 60 0 0.5 0 0 0 1 
i 14 163.1816 0.3950519 58 60 0 0.5 0 0 0 1 
i 15 163.1816 0.3950519 58 60 0 0.5 0 0 0 1 
i 10 163.1895 1.360477 49 60 0 0.5 0 0 0 1 
i 11 163.1895 1.360477 49 60 0 0.5 0 0 0 1 
i 14 163.2165 0.3950519 59 60 0 0.5 0 0 0 1 
i 15 163.2165 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 163.2322 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 163.2357 0.3950519 78 60 0 0.5 0 0 0 1 
i 11 163.3133 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 163.3177 0.3950519 25 60 0 0.5 0 0 0 1 
i 14 163.3177 0.3950519 25 60 0 0.5 0 0 0 1 
i 13 163.3246 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 163.3246 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 163.329 1.360477 53 60 0 0.5 0 0 0 1 
i 11 163.329 1.360477 53 60 0 0.5 0 0 0 1 
i 13 163.3369 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 163.3561 0.3950519 63 60 0 0.5 0 0 0 1 
i 15 163.3561 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 163.3752 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 163.4101 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 163.4293 0.3950519 102 60 0 0.5 0 0 0 1 
i 10 163.4337 1.360477 56 60 0 0.5 0 0 0 1 
i 11 163.4337 1.360477 56 60 0 0.5 0 0 0 1 
i 13 163.4415 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 163.4572 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 163.4572 0.3950519 29 60 0 0.5 0 0 0 1 
i 14 163.4607 0.3950519 66 60 0 0.5 0 0 0 1 
i 15 163.4607 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 163.5113 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 163.5484 1.521381 27 60 0 0.5 0 0 0 1 
i 13 163.5497 0.3950519 87 60 0 0.5 0 0 0 1 
i 13 163.5619 0.3950519 32 60 0 0.5 0 0 0 1 
i 14 163.5619 0.3950519 32 60 0 0.5 0 0 0 1 
i 13 163.5688 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 163.5688 0.3950519 106 60 0 0.5 0 0 0 1 
i 13 163.6002 0.3950519 70 60 0 0.5 0 0 0 1 
i 15 163.6002 0.3950519 70 60 0 0.5 0 0 0 1 
i 13 163.6037 0.3950519 107 60 0 0.5 0 0 0 1 
i 14 163.6037 0.3950519 107 60 0 0.5 0 0 0 1 
i 10 163.6081 1.360477 61 60 0 0.5 0 0 0 1 
i 11 163.6081 1.360477 61 60 0 0.5 0 0 0 1 
i 15 163.6351 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 163.6508 0.3950519 53 60 0 0.5 0 0 0 1 
i 10 163.653 1.521381 30 60 0 0.5 0 0 0 1 
i 13 163.6543 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 163.6666 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 163.6666 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 163.7093 1.360477 27 60 0 0.5 0 0 0 1 
i 13 163.7363 0.3950519 37 60 0 0.5 0 0 0 1 
i 14 163.7363 0.3950519 37 60 0 0.5 0 0 0 1 
i 10 163.7476 1.360477 65 60 0 0.5 0 0 0 1 
i 11 163.7476 1.360477 65 60 0 0.5 0 0 0 1 
i 13 163.7555 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 163.7747 0.3950519 75 60 0 0.5 0 0 0 1 
i 14 163.7747 0.3950519 75 60 0 0.5 0 0 0 1 
i 15 163.7747 0.3950519 75 60 0 0.5 0 0 0 1 
i 10 163.7926 1.521381 34 60 0 0.5 0 0 0 1 
i 13 163.7938 0.3950519 94 60 0 0.5 0 0 0 1 
i 11 163.8139 1.360477 30 60 0 0.5 0 0 0 1 
i 10 163.8523 1.360477 68 60 0 0.5 0 0 0 1 
i 11 163.8523 1.360477 68 60 0 0.5 0 0 0 1 
i 13 163.8601 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 163.8759 0.3950519 41 60 0 0.5 0 0 0 1 
i 14 163.8759 0.3950519 41 60 0 0.5 0 0 0 1 
i 13 163.8793 0.3950519 78 60 0 0.5 0 0 0 1 
i 15 163.8793 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 163.9299 0.3950519 61 60 0 0.5 0 0 0 1 
i 11 163.9535 1.360477 34 60 0 0.5 0 0 0 1 
i 11 163.9569 1.682285 71 60 0 0.5 0 0 0 1 
i 10 163.967 1.521381 39 60 0 0.5 0 0 0 1 
i 13 163.9683 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 163.9805 0.3950519 44 60 0 0.5 0 0 0 1 
i 14 163.9805 0.3950519 44 60 0 0.5 0 0 0 1 
i 13 164.0189 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 164.0189 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 164.0189 0.3950519 82 60 0 0.5 0 0 0 1 
i 11 164.0267 1.360477 73 60 0 0.5 0 0 0 1 
i 10 164.0267 1.360477 73 60 0 0.5 0 0 0 1 
i 13 164.0311 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 164.0537 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 164.0537 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 164.0694 0.3950519 65 60 0 0.5 0 0 0 1 
i 10 164.0716 1.521381 42 60 0 0.5 0 0 0 1 
i 13 164.0729 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 164.0852 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 164.0852 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 164.1279 1.360477 39 60 0 0.5 0 0 0 1 
i 13 164.1358 0.3950519 30 60 0 0.5 0 0 0 1 
i 13 164.1549 0.3950519 49 60 0 0.5 0 0 0 1 
i 14 164.1549 0.3950519 49 60 0 0.5 0 0 0 1 
i 10 164.1662 1.360477 77 60 0 0.5 0 0 0 1 
i 11 164.1662 1.360477 77 60 0 0.5 0 0 0 1 
i 13 164.1741 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 164.1933 0.3950519 87 60 0 0.5 0 0 0 1 
i 15 164.1933 0.3950519 87 60 0 0.5 0 0 0 1 
i 14 164.1933 0.3950519 87 60 0 0.5 0 0 0 1 
i 10 164.2112 1.521381 46 60 0 0.5 0 0 0 1 
i 13 164.2124 0.3950519 106 60 0 0.5 0 0 0 1 
i 11 164.2325 1.360477 42 60 0 0.5 0 0 0 1 
i 13 164.2473 0.3950519 107 60 0 0.5 0 0 0 1 
i 10 164.2709 1.360477 80 60 0 0.5 0 0 0 1 
i 11 164.2709 1.360477 80 60 0 0.5 0 0 0 1 
i 13 164.2753 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 164.2787 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 164.2945 0.3950519 53 60 0 0.5 0 0 0 1 
i 14 164.2945 0.3950519 53 60 0 0.5 0 0 0 1 
i 13 164.2979 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 164.2979 0.3950519 90 60 0 0.5 0 0 0 1 
i 15 164.2979 0.3950519 90 60 0 0.5 0 0 0 1 
i 13 164.3102 0.3950519 35 60 0 0.5 0 0 0 1 
i 13 164.3485 0.3950519 73 60 0 0.5 0 0 0 1 
i 11 164.3721 1.360477 46 60 0 0.5 0 0 0 1 
i 10 164.3856 1.521381 51 60 0 0.5 0 0 0 1 
i 13 164.3991 0.3950519 56 60 0 0.5 0 0 0 1 
i 14 164.3991 0.3950519 56 60 0 0.5 0 0 0 1 
i 13 164.4375 0.3950519 94 60 0 0.5 0 0 0 1 
i 15 164.4375 0.3950519 94 60 0 0.5 0 0 0 1 
i 10 164.4453 1.360477 85 60 0 0.5 0 0 0 1 
i 11 164.4453 1.360477 85 60 0 0.5 0 0 0 1 
i 13 164.4497 0.3950519 39 60 0 0.5 0 0 0 1 
i 13 164.4881 0.3950519 77 60 0 0.5 0 0 0 1 
i 10 164.4902 1.521381 54 60 0 0.5 0 0 0 1 
i 13 164.5038 0.3950519 59 60 0 0.5 0 0 0 1 
i 14 164.5038 0.3950519 59 60 0 0.5 0 0 0 1 
i 11 164.5465 1.360477 51 60 0 0.5 0 0 0 1 
i 13 164.5544 0.3950519 42 60 0 0.5 0 0 0 1 
i 13 164.5735 0.3950519 61 60 0 0.5 0 0 0 1 
i 14 164.5735 0.3950519 61 60 0 0.5 0 0 0 1 
i 10 164.5848 1.360477 89 60 0 0.5 0 0 0 1 
i 11 164.5848 1.360477 89 60 0 0.5 0 0 0 1 
i 13 164.5927 0.3950519 80 60 0 0.5 0 0 0 1 
i 13 164.6119 0.3950519 99 60 0 0.5 0 0 0 1 
i 14 164.6119 0.3950519 99 60 0 0.5 0 0 0 1 
i 15 164.6119 0.3950519 99 60 0 0.5 0 0 0 1 
i 10 164.6298 1.521381 58 60 0 0.5 0 0 0 1 
i 11 164.6512 1.360477 54 60 0 0.5 0 0 0 1 
i 2 164.6747 0.3950519 27 60 0 0.5 0 0 0 1 
i 13 164.6747 0.3950519 27 60 0 0.5 0 0 0 1 
i 14 164.6747 0.3950519 27 60 0 0.5 0 0 0 1 
i 15 164.6747 0.3950519 27 60 0 0.5 0 0 0 1 
i 10 164.6895 1.360477 92 60 0 0.5 0 0 0 1 
i 11 164.6895 1.360477 92 60 0 0.5 0 0 0 1 
i 13 164.6939 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 164.6974 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 164.7131 0.3950519 65 60 0 0.5 0 0 0 1 
i 14 164.7131 0.3950519 65 60 0 0.5 0 0 0 1 
i 13 164.7165 0.3950519 102 60 0 0.5 0 0 0 1 
i 15 164.7165 0.3950519 102 60 0 0.5 0 0 0 1 
i 13 164.7288 0.3950519 47 60 0 0.5 0 0 0 1 
i 13 164.7671 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 164.7794 0.3950519 30 60 0 0.5 0 0 0 1 
i 14 164.7794 0.3950519 30 60 0 0.5 0 0 0 1 
i 17 164.7794 0.3950519 30 60 0 0.5 0 0 0 1 
i 11 164.7907 1.360477 58 60 0 0.5 0 0 0 1 
i 10 164.7942 2.64771 95 60 0 0.5 0 0 0 1 
i 11 164.7942 2.64771 95 60 0 0.5 0 0 0 1 
i 10 164.8042 1.521381 63 60 0 0.5 0 0 0 1 
i 13 164.8177 0.3950519 68 60 0 0.5 0 0 0 1 
i 14 164.8177 0.3950519 68 60 0 0.5 0 0 0 1 
i 13 164.8561 0.3950519 106 60 0 0.5 0 0 0 1 
i 14 164.8561 0.3950519 106 60 0 0.5 0 0 0 1 
i 15 164.8561 0.3950519 106 60 0 0.5 0 0 0 1 
i 10 164.8639 1.360477 97 60 0 0.5 0 0 0 1 
i 11 164.8639 1.360477 97 60 0 0.5 0 0 0 1 
i 13 164.8683 0.3950519 51 60 0 0.5 0 0 0 1 
i 13 164.8909 0.3950519 107 60 0 0.5 0 0 0 1 
i 14 164.8909 0.3950519 107 60 0 0.5 0 0 0 1 
i 13 164.9067 0.3950519 89 60 0 0.5 0 0 0 1 
i 10 164.9089 1.521381 66 60 0 0.5 0 0 0 1 
i 13 164.9189 0.3950519 34 60 0 0.5 0 0 0 1 
i 14 164.9189 0.3950519 34 60 0 0.5 0 0 0 1 
i 15 164.9189 0.3950519 34 60 0 0.5 0 0 0 1 
i 16 164.9189 0.3950519 34 60 0 0.5 0 0 0 1 
i 13 164.9224 0.3950519 71 60 0 0.5 0 0 0 1 
i 14 164.9224 0.3950519 71 60 0 0.5 0 0 0 1 
i 13 164.9538 0.3950519 35 60 0 0.5 0 0 0 1 
i 14 164.9538 0.3950519 35 60 0 0.5 0 0 0 1 
i 11 164.9651 1.360477 63 60 0 0.5 0 0 0 1 
i 13 164.973 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 164.9921 0.3950519 73 60 0 0.5 0 0 0 1 
i 13 164.9921 0.3950519 73 60 0 0.5 0 0 0 1 
i 10 165.0035 1.360477 101 60 0 0.5 0 0 0 1 
i 11 165.0035 1.360477 101 60 0 0.5 0 0 0 1 
i 13 165.0113 0.3950519 92 60 0 0.5 0 0 0 1 
i 10 165.0484 1.521381 70 60 0 0.5 0 0 0 1 
i 11 165.0698 1.360477 66 60 0 0.5 0 0 0 1 
i 13 165.0933 0.3950519 39 60 0 0.5 0 0 0 1 
i 14 165.0933 0.3950519 39 60 0 0.5 0 0 0 1 
i 15 165.0933 0.3950519 39 60 0 0.5 0 0 0 1 
i 16 165.0933 0.3950519 39 60 0 0.5 0 0 0 1 
i 17 165.0933 0.3950519 39 60 0 0.5 0 0 0 1 
i 10 165.1081 1.360477 104 60 0 0.5 0 0 0 1 
i 11 165.1081 1.360477 104 60 0 0.5 0 0 0 1 
i 13 165.1125 0.3950519 58 60 0 0.5 0 0 0 1 
i 13 165.116 0.3950519 95 60 0 0.5 0 0 0 1 
i 13 165.1317 0.3950519 77 60 0 0.5 0 0 0 1 
i 14 165.1317 0.3950519 77 60 0 0.5 0 0 0 1 
i 13 165.1474 0.3950519 59 60 0 0.5 0 0 0 1 
i 13 165.1857 0.3950519 97 60 0 0.5 0 0 0 1 
i 13 165.198 0.3950519 42 60 0 0.5 0 0 0 1 
i 14 165.198 0.3950519 42 60 0 0.5 0 0 0 1 
i 15 165.198 0.3950519 42 60 0 0.5 0 0 0 1 
i 11 165.2093 1.360477 70 60 0 0.5 0 0 0 1 
i 10 165.2228 1.521381 75 60 0 0.5 0 0 0 1 
i 13 165.2363 0.3950519 80 60 0 0.5 0 0 0 1 
i 14 165.2363 0.3950519 80 60 0 0.5 0 0 0 1 
i 11 165.2825 0.3950519 109 60 0 0.5 0 0 0 1 
i 13 165.2869 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 165.3253 0.3950519 101 60 0 0.5 0 0 0 1 
i 10 165.3275 1.521381 78 60 0 0.5 0 0 0 1 
i 1 165.3375 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 165.3375 0.3950519 46 60 0 0.5 0 0 0 1 
i 14 165.3375 0.3950519 46 60 0 0.5 0 0 0 1 
i 15 165.3375 0.3950519 46 60 0 0.5 0 0 0 1 
i 13 165.341 0.3950519 83 60 0 0.5 0 0 0 1 
i 14 165.341 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 165.3724 0.3950519 47 60 0 0.5 0 0 0 1 
i 14 165.3724 0.3950519 47 60 0 0.5 0 0 0 1 
i 11 165.3837 1.360477 75 60 0 0.5 0 0 0 1 
i 13 165.3916 0.3950519 66 60 0 0.5 0 0 0 1 
i 13 165.4107 0.3950519 85 60 0 0.5 0 0 0 1 
i 14 165.4107 0.3950519 85 60 0 0.5 0 0 0 1 
i 13 165.4299 0.3950519 104 60 0 0.5 0 0 0 1 
i 10 165.467 1.521381 82 60 0 0.5 0 0 0 1 
i 11 165.4692 0.7168602 59 60 0 0.5 0 0 0 1 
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
i 10 165.6043 1.038668 109 60 0 0.5 0 0 0 1 
i 13 165.6043 0.3950519 109 60 0 0.5 0 0 0 1 
i 13 165.6166 0.3950519 54 60 0 0.5 0 0 0 1 
i 14 165.6166 0.3950519 54 60 0 0.5 0 0 0 1 
i 16 165.6166 0.3950519 54 60 0 0.5 0 0 0 1 
i 11 165.6279 1.360477 82 60 0 0.5 0 0 0 1 
i 10 165.6414 1.521381 87 60 0 0.5 0 0 0 1 
i 13 165.6549 0.3950519 92 60 0 0.5 0 0 0 1 
i 14 165.6549 0.3950519 92 60 0 0.5 0 0 0 1 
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
i 11 165.8023 1.360477 87 60 0 0.5 0 0 0 1 
i 13 165.8102 0.3950519 78 60 0 0.5 0 0 0 1 
i 13 165.8293 0.3950519 97 60 0 0.5 0 0 0 1 
i 14 165.8293 0.3950519 97 60 0 0.5 0 0 0 1 
i 10 165.8856 1.521381 94 60 0 0.5 0 0 0 1 
i 11 165.8878 0.7168602 71 60 0 0.5 0 0 0 1 
i 11 165.907 1.360477 90 60 0 0.5 0 0 0 1 
i 11 165.9261 0.7168602 109 60 0 0.5 0 0 0 1 
i 13 165.9305 0.3950519 63 60 0 0.5 0 0 0 1 
i 14 165.9305 0.3950519 63 60 0 0.5 0 0 0 1 
i 16 165.9305 0.3950519 63 60 0 0.5 0 0 0 1 
i 17 165.9305 0.3950519 63 60 0 0.5 0 0 0 1 
i 13 165.9497 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 165.9689 0.3950519 101 60 0 0.5 0 0 0 1 
i 14 165.9689 0.3950519 101 60 0 0.5 0 0 0 1 
i 13 165.9846 0.3950519 83 60 0 0.5 0 0 0 1 
i 13 166.0352 0.3950519 66 60 0 0.5 0 0 0 1 
i 14 166.0352 0.3950519 66 60 0 0.5 0 0 0 1 
i 15 166.0352 0.3950519 66 60 0 0.5 0 0 0 1 
i 11 166.0465 1.360477 94 60 0 0.5 0 0 0 1 
i 10 166.06 1.521381 99 60 0 0.5 0 0 0 1 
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
i 11 166.2209 1.360477 99 60 0 0.5 0 0 0 1 
i 13 166.2288 0.3950519 90 60 0 0.5 0 0 0 1 
i 14 166.2479 0.3950519 109 60 0 0.5 0 0 0 1 
i 10 166.3042 1.521381 106 60 0 0.5 0 0 0 1 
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
i 10 166.4786 1.360477 111 60 0 0.5 0 0 0 1 
i 13 166.5427 0.3950519 99 60 0 0.5 0 0 0 1 
i 13 166.5933 0.3950519 82 60 0 0.5 0 0 0 1 
i 14 166.5933 0.3950519 82 60 0 0.5 0 0 0 1 
i 15 166.5933 0.3950519 82 60 0 0.5 0 0 0 1 
i 13 166.6282 0.3950519 83 60 0 0.5 0 0 0 1 
i 15 166.6282 0.3950519 83 60 0 0.5 0 0 0 1 
i 11 166.6395 1.038668 111 60 0 0.5 0 0 0 1 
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
