<CsoundSynthesizer>
<CsMeta cloud7-shader>
#version 300 es
            #line 1160
            precision highp float;
            /**
             * These are all of the standard ShaderToy inputs. If any of these 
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
            float hash(int x) { return fract(sin(float(x))*7.847); } 
    
            float dSegment(vec2 a, vec2 b, vec2 c)
            {
                vec2 ab = b-a;
                vec2 ac = c-a;
                float h = clamp(dot(ab, ac)/dot(ab, ab), 0., 1.);
                vec2 point = a+ab*h;
                return length(c-point);
            }
    
    vec2 triangle_wave(vec2 a){
        ///return abs(fract((a+vec2(1.,0.5))*1.5)-.5);
        return abs(fract((a*.9+vec2(1.,0.75))*1.75)-.325);
    }
    
    void mainImage( out vec4 fragColor, in vec2 fragCoord )
    {
        fragColor = vec4(0.0);
        vec3 col = vec3(0.);
        float t1 = 8.*7.;
        vec2 uv = (fragCoord)/iResolution.y/t1/2.0;
        ////uv.y += iTime/t1/12.0;
        uv.y += iTime/t1/256.0;
        float scale = 1.5;
        vec2 t2 = vec2(0.);
        vec3 col1 = col;
    
        for(int k = 0; k < 12; k++){
            bool c1 = t2.x < uv.x;
            uv = (uv+t2)/scale;
            t2 = triangle_wave(uv-.5);
            uv = t2-triangle_wave(uv.yx);
            float z1 =
                //Several interesting variants here:
                abs(uv.x-uv.y)-t2.x-t2.y;
                //length(uv-t2);
                ///max(abs(t2.y),abs(uv.y));
                ///max(abs(t2.x),abs(uv.x));
                //abs(uv.y)-t2.y;
                //abs(uv.x)-t2.x;
                ///max(abs(uv.x-t2.x),abs(uv.y-t2.y));
                //uv.x-t2.x;
                //t2.y;
                //abs(uv.x+uv.y)-t2.x-t2.y;
                ///t2.x+uv.x;
                //uv.x+t2.x;
                
                //max(abs(t2.y-uv.y),abs(t2.x-uv.x));
    
                ///max(abs(uv.y),abs(uv.x));
    
            col.x = max((abs(z1))/3.,col.x);
            col =
                abs(col-(1.-col.x));
                //abs(col.yzx-(1.-col.x));
            col1 =
                abs(col1-col-1.).yzx;
                //col1 = abs(abs(col1-1.)-col).yzx;
    
            //if(c1) col =
                //col.yzx;
                //abs(col.yzx-col);
        }
        //~ if (int(fragCoord.y) == 100) {
            //~ fragColor = vec4(0.0, 1.0, 0.0, 1.0);
        //~ } else {
            //~ fragColor = vec4(col1/2.,1.0);
        //~ }
        fragColor = vec4(col1/2.,1.0);
    }
                  
    
</CsMeta>
<CsMeta cloud7-vertex>
#version 300 es
            in vec2 inPos;
            void main() {
                gl_Position = vec4(inPos.xy, 0.0, 1.0);
            }
    
</CsMeta>
<CsMeta cloud7-sample>
row
</CsMeta>
<CsMeta cloud7-controls>
folder Master
gk_overlap 0 20 8.250271
gk_MasterOutput_level -50 50 -10.207256
gi_Composition_density 0 127 102.405023
gi_Composition_tempo 2 480 293.305704
gk_ReverbSC_wet 0 1 0.850097
gk_ReverbSC_feedback 0 1 0.944907
gk_ReverbSC_delay_modulation 0 0.01 0.0075
gk_ReverbSC_frequency_cutoff 0 20000 9000
folder Guitar
gk_Guitar_level -50 50 0
folder Plucked
gk_Plucked_level -50 50 0
folder FMWaterBell
gk_FMWaterBell_level -50 50 0
gi_FMWaterBell_attack 0 0.1 0.002
gi_FMWaterBell_release 0 0.1 0.01
gi_FMWaterBell_exponent -30 30 15
gi_FMWaterBell_sustain 0 20 20
gi_FMWaterBell_sustain_level 0 1 0.1
gk_FMWaterBell_crossfade 0 1 0.5
gk_FMWaterBell_index 0 15 0.5
gk_FMWaterBell_vibrato_depth 0 10 0.05
gk_FMWaterBell_vibrato_rate 0 10 6
folder YiString
gk_YiString_level -50 50 0
folder Harpsichord
gk_Harpsichord_level -50 50 0
folder Zakian Flute
gk_ZakianFlute_level -50 50 0
folder Kung4
gk_Kung4_level -50 50 0
folder Kung2
gk_Kung2_level -50 50 0
folder Bower
gk_Bower_level -50 50 0
gk_Bower_pressure 0 5 0.25
</CsMeta>
<CsMeta cloud7-prompt>
In this piece, remove clicks and aliasing from the Csound instruments, then make the instruments play the same loudness for the same MIDI velocity.
</CsMeta>
    <CsOptions>
    -+msg_color=0 -m162 -d --sample-accurate -f -odac 
    </CsOptions>
    <CsInstruments>
    
    sr = 48000
    ksmps = 128
    nchnls = 2
    0dbfs = 1
    
    ; Loudness convention used by every instrument in this piece:
    ; MIDI velocity 80 gives a mono signal equivalent to a sine wave peaking at -6 dBFS
    ; (amplitude 0.5) before panning, reverb and master trim. Sustained instruments are 
    ; normalized by RMS (a sine of amplitude 0.5 has an RMS of 0.3536); plucked and 
    ; struck instruments are normalized by their initial peak (0.5 at velocity 80).
    ; All instrument level sliders default to 0 dB so that the same velocity gives the 
    ; same loudness for every instrument.
    
    maxalloc 1, 8
    maxalloc 2, 8
    maxalloc 3, 8
    maxalloc 4, 8
    maxalloc 5, 8
    maxalloc 6, 8
    maxalloc 7, 8
    maxalloc 8, 8
    
    ; Tail length for KillInstance(release=1) note-offs. Must match instrument xtratim.
    gi_note_off_release init 0.65
    
    connect "Bower", "outleft", "ReverbSC", "inleft"
    connect "Bower", "outright", "ReverbSC", "inright"
    connect "FMWaterBell", "outleft", "ReverbSC", "inleft"
    connect "FMWaterBell", "outright", "ReverbSC", "inright"
    connect "Guitar", "outleft", "ReverbSC", "inleft"
    connect "Guitar", "outright", "ReverbSC", "inright"
    connect "Harpsichord", "outleft", "ReverbSC", "inleft"
    connect "Harpsichord", "outright", "ReverbSC", "inright"
    connect "Kung2", "outleft", "ReverbSC", "inleft"
    connect "Kung2", "outright", "ReverbSC", "inright"
    connect "Kung4", "outleft", "ReverbSC", "inleft"
    connect "Kung4", "outright", "ReverbSC", "inright"
    connect "Plucked", "outleft", "ReverbSC", "inleft"
    connect "Plucked", "outright", "ReverbSC", "inright"
    connect "YiString", "outleft", "ReverbSC", "inleft"
    connect "YiString", "outright", "ReverbSC", "inright"
    connect "ZakianFlute", "outleft", "ReverbSC", "inleft"
    connect "ZakianFlute", "outright", "ReverbSC", "inright"
    connect "ReverbSC", "outleft", "MasterOutput", "inleft"
    connect "ReverbSC", "outright", "MasterOutput", "inright"
    
    alwayson "ReverbSC"
    alwayson "MasterOutput"
    
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Shared loudness and de-clicking utilities.
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    
    ; Same velocity-to-amplitude curve for every instrument: velocity 80 gives 
    ; 0.5 (-6 dBFS), 0.3 dB per step below 80, and 0.085 dB per step above 80 
    ; (velocity 127 is about -2 dBFS).
    opcode Cloud7_VelocityAmplitude, i, i
    i_velocity xin
    i_velocity limit i_velocity, 1, 127
    if i_velocity <= 80 then
    i_decibels = (i_velocity - 80) * 0.3
    else
    i_decibels = (i_velocity - 80) * 0.085
    endif
    xout 0.5 * ampdb(i_decibels)
    endop
    
    ; Normalizes the initial peak of a plucked or struck sound to 1. The gain is 
    ; computed from a look-ahead peak measurement during the first i_window 
    ; seconds and then frozen, so the natural decay is preserved. The signal is 
    ; delayed by 1.5 control periods so the gain can never overshoot, and the gain 
    ; is interpolated at audio rate so it never steps.
    opcode Cloud7_PeakNormalize, a, ai
    a_in, i_window xin
    i_delay = 1.5 * ksmps / sr
    a_delayed delay a_in, i_delay
    k_peak peak a_in
    k_peak_safe max k_peak, 0.0001
    k_time timeinsts
    k_gain init 0
    if k_time < i_window then
    k_gain = 1 / k_peak_safe
    endif
    a_gain interp k_gain
    xout a_delayed * a_gain
    endop
    
    ; Normalizes the RMS of a sustained sound to i_target. The RMS is measured 
    ; ahead of a 50 ms delay so the gain is already settled when the signal arrives.
    opcode Cloud7_Leveler, a, aii
    a_in, i_target, i_floor xin
    a_delayed delay a_in, 0.05
    k_rms rms a_in, 8
    k_rms_safe max k_rms, i_floor
    k_gain = i_target / k_rms_safe
    a_gain interp k_gain
    xout a_delayed * a_gain
    endop
    
    ; Smooth (continuous first derivative) limiter that is transparent below 0.75.
    opcode Cloud7_SoftLimit, a, a
    a_in xin
    a_clipped limit a_in, -0.75, 0.75
    a_excess = a_in - a_clipped
    xout a_clipped + 0.25 * tanh(a_excess / 0.25)
    endop
    
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Guitar
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    
    gk_Guitar_level chnexport "gk_Guitar_level", 3
    gk_Guitar_level init 0
    gk_Guitar_space_left_to_right chnexport "gk_Guitar_space_left_to_right", 3
    gk_Guitar_space_left_to_right init .5
    
    instr Guitar
    ; Michael Gogins
    ; Simple emulation of a Spanish guitar.
    i_physical_decay = 20
    if p3 == -1 then
    i_duration = i_physical_decay
    else
    i_duration = p3
    endif
    i_midi_key = p4
    i_amplitude Cloud7_VelocityAmplitude p5
    k_space_front_to_back = p6
    if p7 == 0 then
    k_space_left_to_right = gk_Guitar_space_left_to_right
    else
    k_space_left_to_right = p7
    endif
    k_space_bottom_to_top = p8
    i_phase = p9
    i_frequency = cpsmidinn(i_midi_key)
    k_gain = ampdb(gk_Guitar_level)
    a_gain interp k_gain
    a_signal pluck 1.0, i_frequency, i_frequency, 0, 6
    a_top_body reson a_signal, 110, 80
    a_bottom_body reson a_signal, 220, 100
    a_whole_body reson a_signal, 440, 80
    a_signal = (.6 * a_top_body + .8 * a_bottom_body + .6 * a_whole_body + .4 * a_signal)
    ; Level is set by normalizing the initial peak, independent of the resonator gains.
    a_signal Cloud7_PeakNormalize a_signal, 0.06
    ; The physical envelope is a fixed decay ending at zero. The de-clicking 
    ; envelope has a raised-cosine attack and release, both with zero slope at their ends.
    a_physical_envelope transeg 1, i_physical_decay, -7, 0
    i_attack = .001 / i_frequency + .012
    xtratim gi_note_off_release + 0.05
    a_declicking_envelope cossegr 0, i_attack, 1, i_duration, 1, gi_note_off_release, 0
    a_signal = a_signal * a_physical_envelope * a_declicking_envelope * i_amplitude * a_gain
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Plucked
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    
    gk_Plucked_space_left_to_right chnexport "gk_Plucked_space_left_to_right", 3
    gk_Plucked_space_left_to_right init .5
    gk_Plucked_level chnexport "gk_Plucked_level", 3
    gk_Plucked_level init 0
    
    gi_Plucked_sine ftgen 0, 0, 65537, 10, 1
    
    instr Plucked
    ; Author: Michael Gogins
    i_physical_decay = 20
    if p3 == -1 then
    i_duration = i_physical_decay
    else
    i_duration = p3
    endif
    i_midi_key = p4
    i_amplitude Cloud7_VelocityAmplitude p5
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
    k_gain = ampdb(gk_Plucked_level)
    a_gain interp k_gain
    asignal1 wgpluck2 0.1, 1.0, i_frequency1, 0.25, 0.222
    asignal2 wgpluck2 0.1, 1.0, i_frequency2, 0.20, 0.223
    asignal3 wgpluck2 0.1, 1.0, i_frequency3, 0.23, 0.225
    a_signal = (asignal1 + asignal2 + asignal3)
    a_signal Cloud7_PeakNormalize a_signal, 0.06
    a_physical_envelope transeg 1, i_physical_decay, -7, 0
    i_attack = .001 / i_frequency2 + .008
    xtratim gi_note_off_release + 0.05
    a_declicking_envelope cossegr 0, i_attack, 1, i_duration, 1, gi_note_off_release, 0
    a_signal = a_signal * a_physical_envelope * a_declicking_envelope * i_amplitude * a_gain
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; FMWaterBell
    ; Original by Steven Yi.
    ; Adapted by Michael Gogins.
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    gk_FMWaterBell_level chnexport "gk_FMWaterBell_level", 3 ; 0
    gi_FMWaterBell_attack chnexport "gi_FMWaterBell_attack", 3 ; 0.002
    gi_FMWaterBell_release chnexport "gi_FMWaterBell_release", 3 ; 0.01
    gi_FMWaterBell_sustain chnexport "gi_FMWaterBell_sustain", 3 ; 20
    gi_FMWaterBell_sustain_level chnexport "gi_FMWaterBell_sustain_level", 3 ; .1
    gk_FMWaterBell_index chnexport "gk_FMWaterBell_index", 3 ; .5
    gk_FMWaterBell_crossfade chnexport "gk_FMWaterBell_crossfade", 3 ; .5
    gk_FMWaterBell_vibrato_depth chnexport "gk_FMWaterBell_vibrato_depth", 3 ; 0.05
    gk_FMWaterBell_vibrato_rate chnexport "gk_FMWaterBell_vibrato_rate", 3 ; 6
    
    gk_FMWaterBell_level init 0
    gi_FMWaterBell_attack init 0.002
    gi_FMWaterBell_release init 0.5
    gi_FMWaterBell_piece_release init 0.75
    gi_FMWaterBell_sustain init 20
    gi_FMWaterBell_sustain_level init .1
    gk_FMWaterBell_index init .5
    gk_FMWaterBell_crossfade init .5
    gk_FMWaterBell_vibrato_depth init 0.05
    gk_FMWaterBell_vibrato_rate init 6
    
    gk_FMWaterBell_space_left_to_right chnexport "gk_FMWaterBell_space_left_to_right", 3
    gk_FMWaterBell_space_left_to_right init .5
    
    gi_FMWaterBell_cosine ftgen 0, 0, 65537, 11, 1
    
    instr FMWaterBell
    if p3 == -1 then
    i_duration = 1000
    else
    i_duration = p3
    endif
    xtratim gi_FMWaterBell_piece_release + 0.05
    i_midi_key = p4
    i_amplitude Cloud7_VelocityAmplitude p5
    k_space_front_to_back = p6
    if p7 == 0 then
    k_space_left_to_right = gk_FMWaterBell_space_left_to_right
    else
    k_space_left_to_right = p7
    endif
    k_space_bottom_to_top = p8
    i_phase = p9
    i_frequency = cpsmidinn(i_midi_key)
    k_gain = ampdb(gk_FMWaterBell_level)
    a_gain interp k_gain
    i_releasing_attack = 0.04
    if gi_FMWaterBell_attack > i_releasing_attack then
    i_releasing_attack = gi_FMWaterBell_attack
    endif
    i_releasing_release = gi_FMWaterBell_piece_release
    ; The FM index is reduced above 1000 Hz so that the sidebands stay below the 
    ; Nyquist frequency and do not alias.
    i_index_scale = (i_frequency > 1000 ? 1000 / i_frequency : 1)
    k_index = gk_FMWaterBell_index * i_index_scale
    a_signal fmbell 1, i_frequency, k_index, gk_FMWaterBell_crossfade, gk_FMWaterBell_vibrato_depth, gk_FMWaterBell_vibrato_rate, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine
    i_fmbell_lp = i_frequency * 8
    if i_fmbell_lp > 7500 then
    i_fmbell_lp = 7500
    endif
    a_signal butterlp a_signal, i_fmbell_lp
    a_signal Cloud7_PeakNormalize a_signal, 0.1
    a_declicking cossegr 0, i_releasing_attack, 1, i_duration, 1, i_releasing_release, 0
    a_signal = a_signal * a_declicking * i_amplitude * a_gain
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; YiString
    ; Original by Steven Yi.
    ; Adapted by Michael Gogins.
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    gk_YiString_level chnexport "gk_YiString_level", 3 ;  0
    gi_YiString_overlap chnexport "gi_YiString_overlap", 3 ;  .1
    
    gk_YiString_level init 0
    gi_YiString_overlap init .1
    
    gk_YiString_space_left_to_right chnexport "gk_YiString_space_left_to_right", 3
    gk_YiString_space_left_to_right init .5
    
    instr YiString
    i_physical_duration = 20000
    if p3 == -1 then
    i_duration = i_physical_duration
    else
    i_duration = p3
    endif
    i_midi_key = p4
    i_amplitude Cloud7_VelocityAmplitude p5
    k_space_front_to_back = p6
    if p7 == 0 then
    k_space_left_to_right = gk_YiString_space_left_to_right
    else
    k_space_left_to_right = p7
    endif
    k_space_bottom_to_top = p8
    i_phase = p9
    i_frequency = cpsmidinn(i_midi_key)
    k_gain = ampdb(gk_YiString_level)
    a_gain interp k_gain
    i_attack = (gi_YiString_overlap > 0.01 ? gi_YiString_overlap : 0.01)
    xtratim gi_note_off_release + 0.05
    ; The band-limited sawtooth has an RMS of 0.577; 1.2247 brings it to 0.7071 (a unit sine).
    a_signal vco2 1, i_frequency
    a_signal moogladder a_signal, 6000, 0.1
    a_signal = a_signal * 1.2247
    a_envelope cossegr 0, i_attack, 1, i_duration, 1, gi_note_off_release, 0
    a_signal = a_signal * i_amplitude * a_envelope * a_gain
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Harpsichord
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    gk_Harpsichord_level chnexport "gk_Harpsichord_level", 3
    gk_Harpsichord_pick chnexport "gk_Harpsichord_pick", 3
    gk_Harpsichord_reflection chnexport "gk_Harpsichord_reflection", 3
    gk_Harpsichord_pluck chnexport "gk_Harpsichord_pluck", 3
    gk_Harpsichord_space_left_to_right chnexport "gk_Harpsichord_space_left_to_right", 3
    
    gk_Harpsichord_level init 0
    gk_Harpsichord_pick init .075
    gk_Harpsichord_reflection init .5
    gk_Harpsichord_pluck init .75
    gk_Harpsichord_space_left_to_right init .5
    
    gi_Harpsichord_harptable ftgen 0, 0, 65537, 7, -1, 1024, 1, 1024, -1
    
    instr Harpsichord
    i_physical_decay = 40
    if p3 == -1 then
    i_duration = i_physical_decay
    else
    i_duration = p3
    endif
    i_midi_key = p4
    i_amplitude Cloud7_VelocityAmplitude p5
    k_space_front_to_back = p6
    if p7 == 0 then
    k_space_left_to_right = gk_Harpsichord_space_left_to_right
    else
    k_space_left_to_right = p7
    endif
    k_space_bottom_to_top = p8
    i_phase = p9
    i_frequency = cpsmidinn(i_midi_key)
    k_gain = ampdb(gk_Harpsichord_level)
    a_gain interp k_gain
    iHz = cpsmidinn(i_midi_key)
    kHz = k(iHz)
    a_physical_envelope transeg 1.0, i_physical_decay, -25.0, 0.0
    xtratim gi_note_off_release + 0.05
    i_declick_attack init .003
    a_declicking_envelope cossegr 0, i_declick_attack, 1, i_duration, 1, gi_note_off_release, 0
    a_physical_fade = a_physical_envelope * a_declicking_envelope
    apluck pluck 1, kHz, iHz, 0, 1
    ; The table oscillator only supplies the RMS that the pluck is balanced to, 
    ; so it contributes no audible aliasing.
    aharp poscil a_physical_fade, kHz, gi_Harpsichord_harptable
    aharp2 balance apluck, aharp
    a_signal = (apluck + aharp2)
    a_signal Cloud7_PeakNormalize a_signal, 0.06
    a_signal = a_signal * i_amplitude * a_declicking_envelope * a_gain
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; ZakianFlute
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    gk_ZakianFlute_level chnexport "gk_ZakianFlute_level", 3 ;  0
    gk_ZakianFlute_pan chnexport "gk_ZakianFlute_pan", 3 ;  .5
    gi_ZakianFLute_seed chnexport "gi_ZakianFLute_seed", 3 ;  .5
    gi_ZakianFLute_space_left_to_front chnexport "gi_ZakianFLute_space_left_to_front", 3 ;  .5
    
    gk_ZakianFlute_level init 0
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
    if p3 == -1 then
    i_duration = 1000
    else
    i_duration = p3
    endif
    i_midi_key = p4
    i_amplitude Cloud7_VelocityAmplitude p5
    k_space_front_to_back = p6
    if p7 == 0 then
    k_space_left_to_right = gi_ZakianFLute_space_left_to_front
    else
    k_space_left_to_right = p7
    endif
    k_space_bottom_to_top = p8
    i_phase = p9
    k_gain = ampdb(gk_ZakianFlute_level)
    a_gain interp k_gain
    iHz = cpsmidinn(i_midi_key)
    kHz = k(iHz)
    ip3 = 3
    ; The wavetable sum is normalized by inorm so that its sustained RMS is about 0.6; 
    ; the factor 1.18 below brings that to 0.7071 (a unit sine).
    ip4 init 1
    ip5 init iHz
    ip6 init 0.5
    ip7 init .08
    ip8 init .08
    ip9 init 5
    iampscale = ip4
    ifreq = ip5
    ivibdepth = abs(ip6*ifreq/100.0)
    iattack = ip7 * (1.1 - .2*gi_ZakianFLute_seed)
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    idecay = ip8 * (1.1 - .2*gi_ZakianFLute_seed)
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    ifiltcut tablei ip9, gi_ZakianFLute_f2
    iattack = (iattack < 6/kr ? 6/kr : iattack)
    idecay = (idecay < 6/kr ? 6/kr : idecay)
    isustain = i_duration - iattack - idecay
    isustain = (isustain < 5/kr ? 5/kr : isustain)
    iatt = iattack/6
    isus = isustain/4
    idec = idecay/6
    iphase = gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    kvibdepth linseg .1, .8*ip3, 1, isustain, 1, .2*ip3, .7
    kvibdepth = kvibdepth* ivibdepth
    kvibdepthr randi .1*kvibdepth, 5, gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    kvibdepth = kvibdepth + kvibdepthr
    ivibr1 = gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    ivibr2 = gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    if ip6 < 0 goto vibrato1
    kvibrate linseg 2.5+ivibr1, isustain, 4.5+ivibr2
    goto vibrato2
    vibrato1:
    ivibr3 = gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    kvibrate linseg 3.5+ivibr1, .1, 4.5+ivibr2,isustain-.1, 2.5+ivibr3
    vibrato2:
    kvibrater randi .1*kvibrate, 5, gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    kvibrate = kvibrate + kvibrater
    kvib oscili kvibdepth, kvibrate, gi_ZakianFlute_wtsin
    ifdev1 = -.03 * gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    ifdev2 = .003 * gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    ifdev3 = -.0015 * gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    ifdev4 = .012 * gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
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
    goto end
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
    goto end
    range3:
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
    goto end
    end:
    kampr1 randi .02*kamp1, 10, gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    kamp1 = kamp1 + kampr1
    kampr2 randi .02*kamp2, 10, gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    kamp2 = kamp2 + kampr2
    kampr3 randi .02*kamp3, 10, gi_ZakianFLute_seed
    gi_ZakianFLute_seed = frac(gi_ZakianFLute_seed*105.947)
    kamp3 = kamp3 + kampr3
    ; Audio-rate (interpolated) amplitudes and frequency remove control-rate zipper noise.
    aamp1 interp kamp1
    aamp2 interp kamp2
    aamp3 interp kamp3
    afreq interp kfreq
    awt1 poscil aamp1, afreq, iwt1, iphase
    awt2 poscil aamp2, afreq, iwt2, iphase
    awt3 poscil aamp3, afreq, iwt3, iphase
    asig = awt1 + awt2 + awt3
    asig = asig * (iampscale / inorm)
    kcut linseg 20, iattack, ifiltcut, isustain, ifiltcut, idecay, 20
    afilt tone asig, kcut
    a_signal balance afilt, asig
    i_declick_attack = 0.01
    xtratim gi_note_off_release + 0.05
    a_declicking_envelope cossegr 0, i_declick_attack, 1, i_duration, 1, gi_note_off_release, 0
    a_signal = a_signal * 1.18 * i_amplitude * a_declicking_envelope * a_gain
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Kung4
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    gi_Kung4_detune_cents chnexport "gk_Kung4_detune_cents", 3
    gi_Kung4_detune_cents init 8
    gk_Kung4_level chnexport "gk_Kung4_level", 3
    gk_Kung4_level init 0
    gk_Kung4_space_left_to_right chnexport "gk_Kung4_space_left_to_right", 3
    gk_Kung4_space_left_to_right init .5
    gi_Kung4_modulation_ratio_start chnexport "gi_Kung4_modulation_ratio_start", 3
    gi_Kung4_modulation_ratio_start init 1.7
    gi_Kung4_modulation_ratio_end chnexport "gi_Kung4_modulation_ratio_end", 3
    gi_Kung4_modulation_ratio_end init .5
    
    gi_Kung4_sine ftgen 0, 0, 65537, 10, 1
    gi_Kung4_cosine ftgen 0, 0, 65537, 11, 1
    gi_Kung4_ln ftgen 0, 0, 65537, -12, 20.0  ;unscaled ln(I(x)) from 0 to 20.0
    gi_Kung4_release init 0.75
    /**
     * Exponential FM. The amplitude factor a4 has an RMS of exactly 1, so the 
     * output has an RMS of 0.7071 times the envelope, independent of the 
     * modulation index.
     */
    instr Kung4
    i_instrument_duration = 999999
    if p3 == -1 then
    i_duration = i_instrument_duration
    else
    i_duration = p3
    endif
    i_midi_key = p4
    i_amplitude Cloud7_VelocityAmplitude p5
    k_space_front_to_back = p6
    k_space_bottom_to_top = p8
    i_phase = p9
    k_gain = ampdb(gk_Kung4_level)
    a_gain interp k_gain
    ishift = gi_Kung4_detune_cents/12000
    ipch = cpsmidinn(i_midi_key)
    ioct = octmidinn(i_midi_key)
    ; The modulation index is reduced for high pitches so that the FM sidebands 
    ; stay below the Nyquist frequency and do not alias.
    i_bandwidth_scale = (ipch > 909 ? 20000 / (22 * ipch) : 1)
    if (i_duration > 10) then
    i_instrument_attack = 10 / 3
    elseif (i_duration < 1) then
    i_instrument_attack = 1 / 3
    else
    i_instrument_attack = i_duration / 3
    endif
    aadsr cossegr 0, i_instrument_attack, 1.0, i_duration, 1.0, gi_Kung4_release, 0
    amodi cossegr 0, i_instrument_attack, 5 * i_bandwidth_scale, i_duration, 3 * i_bandwidth_scale, gi_Kung4_release, 0
    iamodr_end = gi_Kung4_modulation_ratio_end
    i_modr_ramp = i_duration
    if i_duration < 2 then
    iamodr_end = gi_Kung4_modulation_ratio_start
    i_modr_ramp = 0.001
    endif
    if i_modr_ramp > 3.99 then
    i_modr_ramp = 3.99
    endif
    if i_modr_ramp < 0.001 then
    i_modr_ramp = 0.001
    endif
    amodr linseg gi_Kung4_modulation_ratio_start, i_modr_ramp, iamodr_end
    amodr_eps = amodr + 0.05
    a1 = amodi*(amodr_eps-1/amodr_eps)/2
    a1ndx = abs(a1*2/20)
    a2 = amodi*(amodr_eps+1/amodr_eps)/2
    a3 tablei a1ndx, gi_Kung4_ln, 1
    ao1 poscil a1, ipch, gi_Kung4_cosine
    a4 = exp(-0.5*a3+ao1)
    ao2 poscil a2*ipch, ipch, gi_Kung4_cosine
    a_out_left poscil a4, ao2+cpsoct(ioct+ishift), gi_Kung4_sine
    a_out_right poscil a4, ao2+cpsoct(ioct-ishift), gi_Kung4_sine
    xtratim gi_Kung4_release + 0.05
    a_out_left = a_out_left * i_amplitude * aadsr * a_gain
    a_out_right = a_out_right * i_amplitude * aadsr * a_gain
    a_out_left butterlp a_out_left, 8500
    a_out_right butterlp a_out_right, 8500
    outleta "outleft", a_out_left 
    outleta "outright", a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Kung2
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    gi_Kung2_detune_cents chnexport "gk_Kung2_detune_cents", 3
    gi_Kung2_detune_cents init 8
    gk_Kung2_level chnexport "gk_Kung2_level", 3
    gk_Kung2_level init 0
    gk_Kung2_space_left_to_right chnexport "gk_Kung2_space_left_to_right", 3
    gk_Kung2_space_left_to_right init .5
    gi_Kung2_sine ftgen 0, 0, 65537, 10, 1
    gi_Kung2_release init 0.75
    
    instr Kung2
    i_instrument_duration = 999999
    if p3 == -1 then
    i_duration = i_instrument_duration
    else
    i_duration = p3
    endif
    i_midi_key = p4
    i_amplitude Cloud7_VelocityAmplitude p5
    k_space_front_to_back = p6
    k_space_bottom_to_top = p8
    i_phase = p9
    i_frequency = cpsmidinn(i_midi_key)
    k_gain = ampdb(gk_Kung2_level)
    a_gain interp k_gain
    ishift = gi_Kung2_detune_cents/12000
    ioct = octmidinn(i_midi_key)
    icpsleft = cpsoct(ioct + ishift)
    icpsright = cpsoct(ioct - ishift)
    ; The pluck buffer is sized for the actual pitch (the original used a 1000 Hz 
    ; buffer, which aliased and was badly interpolated for other pitches).
    a_out_left pluck 1, icpsleft, icpsleft, gi_Kung2_sine, 1
    a_out_right pluck 1, icpsright, icpsright, gi_Kung2_sine, 1
    a_out_left butterlp a_out_left, 9000
    a_out_right butterlp a_out_right, 9000
    a_out_left Cloud7_PeakNormalize a_out_left, 0.06
    a_out_right Cloud7_PeakNormalize a_out_right, 0.06
    i_attack = .001 / i_frequency + .01
    xtratim gi_Kung2_release + 0.05
    a_declicking_envelope cossegr 0, i_attack, 1, i_duration, 1, gi_Kung2_release, 0
    a_out_left = a_out_left * i_amplitude * a_declicking_envelope * a_gain
    a_out_right = a_out_right * i_amplitude * a_declicking_envelope * a_gain
    outleta "outleft", a_out_left 
    outleta "outright", a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Bower
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    gk_Bower_attack chnexport "gk_Bower_attack", 3
    gk_Bower_release chnexport "gk_Bower_release", 3
    gk_Bower_level chnexport "gk_Bower_level", 3
    gk_Bower_pressure chnexport "gk_Bower_pressure", 3
    gk_Bower_space_left_to_right chnexport "gk_Bower_space_left_to_right", 3
    
    gk_Bower_attack init .125
    gk_Bower_release init 0.35
    gk_Bower_level init 0
    gk_Bower_pressure init 0.25
    gk_Bower_space_left_to_right init 0.75
    
    gi_Bower_sine ftgen 0,0,65537,10,1
    
    instr Bower
    if p3 == -1 then
    i_duration = 1000
    else
    i_duration = p3
    endif
    i_midi_key = p4
    i_amplitude Cloud7_VelocityAmplitude p5
    k_space_front_to_back = p6
    if p7 == 0 then
    k_space_left_to_right = gk_Bower_space_left_to_right
    else
    k_space_left_to_right = p7
    endif
    k_space_bottom_to_top = p8
    i_phase = p9
    i_frequency = cpsmidinn(i_midi_key)
    k_gain = ampdb(gk_Bower_level)
    a_gain interp k_gain
    iattack = i(gk_Bower_attack)
    idecay = gi_note_off_release
    isustain = i_duration
    xtratim iattack + idecay + 0.05
    ihertz = cpsmidinn(i_midi_key)
    kfreq = ihertz
    krat rspline 0.006,0.988,1,4
    kvibf = 4.5
    kvibamp = 0
    iminfreq = ihertz / 1.5
    ; The bow amplitude is constant and the envelope is applied after the leveler, 
    ; so the output level does not depend on the unknown output scale of wgbow.
    a_bow wgbow 0.5, kfreq, gk_Bower_pressure, krat, kvibf, kvibamp, gi_Bower_sine, iminfreq
    a_bow dcblock2 a_bow
    a_leveled Cloud7_Leveler a_bow, 0.7071, 0.01
    a_envelope cossegr 0, iattack, 1, isustain, 1, idecay, 0
    a_signal = a_leveled * a_envelope * i_amplitude * a_gain
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; ReverbSC
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    gk_ReverbSC_feedback chnexport "gk_ReverbSC_feedback", 3
    gk_ReverbSC_wet chnexport "gk_ReverbSC_wet", 3
    gi_ReverbSC_delay_modulation chnexport "gi_ReverbSC_delay_modulation", 3
    gk_ReverbSC_frequency_cutoff chnexport "gk_ReverbSC_frequency_cutoff", 3
    
    gk_ReverbSC_feedback init 0.85
    gk_ReverbSC_wet init 0.45
    gi_ReverbSC_delay_modulation init 0.0075
    gk_ReverbSC_frequency_cutoff init 15000
    
    instr ReverbSC
    gk_ReverbSC_dry = 1.0 - gk_ReverbSC_wet
    aleftdry init 0
    arightdry init 0
    aleftin init 0
    arightin init 0
    aleftout init 0
    arightout init 0
    aleftdry inleta "inleft"
    arightdry inleta "inright"
    aleftin butterlp aleftdry, 4000
    arightin butterlp arightdry, 4000
    aleftout, arightout reverbsc aleftin, arightin, gk_ReverbSC_feedback, gk_ReverbSC_frequency_cutoff, sr, gi_ReverbSC_delay_modulation
    aleftwet butterlp aleftout, 7000
    arightwet butterlp arightout, 7000
    a_dry_gain interp gk_ReverbSC_dry
    a_wet_gain interp gk_ReverbSC_wet
    aleftoutmix = aleftdry * a_dry_gain + aleftwet * a_wet_gain
    arightoutmix = arightdry * a_dry_gain + arightwet * a_wet_gain
    outleta "outleft", aleftoutmix
    outleta "outright", arightoutmix
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; MasterOutput
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    gk_MasterOutput_level chnexport "gk_MasterOutput_level", 3 ; 0
    gS_MasterOutput_filename chnexport "gS_MasterOutput_filename", 3 ; ""
    
    gk_MasterOutput_level init 0
    gS_MasterOutput_filename init ""

    chn_k "gk_MasterOutput_output_level_left", 3
    chn_k "gk_MasterOutput_output_level_right", 3

    instr MasterOutput
    aleft inleta "inleft"
    aright inleta "inright"
    k_gain = ampdb(gk_MasterOutput_level)
    a_gain interp k_gain
    printks2 "Master gain: %f\n", k_gain
    i_master_trim init 0.7
    aleft butterlp aleft, 18000
    aright butterlp aright, 18000
    a_out_left = aleft * a_gain * i_master_trim
    a_out_right = aright * a_gain * i_master_trim
    ; Safety limiter so that dense passages soft-limit instead of hard-clipping.
    a_out_left Cloud7_SoftLimit a_out_left
    a_out_right Cloud7_SoftLimit a_out_right
    outs a_out_left, a_out_right
    ; We want something that will play on my phone.
    i_amplitude_adjustment = ampdbfs(-3)
    i_filename_length strlen gS_MasterOutput_filename
    if i_filename_length > 0 then
    prints sprintf("Output filename: %s\n", gS_MasterOutput_filename)
    fout gS_MasterOutput_filename, 18, a_out_left * i_amplitude_adjustment, a_out_right * i_amplitude_adjustment
    endif
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    gk_MasterOutput_output_level_left = dbfsamp(rms(a_out_left))
    gk_MasterOutput_output_level_right = dbfsamp(rms(a_out_right))
    chnset gk_MasterOutput_output_level_left, "gk_MasterOutput_output_level_left"
    chnset gk_MasterOutput_output_level_right, "gk_MasterOutput_output_level_right"
    printks "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", 1, nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1), gk_MasterOutput_output_level_left, gk_MasterOutput_output_level_right
    endin
    
    </CsInstruments>
    <CsScore>
    
    </CsScore>
    </CsoundSynthesizer>
