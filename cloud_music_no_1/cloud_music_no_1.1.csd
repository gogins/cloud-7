<CsoundSynthesizer>
<CsMeta cloud7-shader>
#version 300 es
            #line 1160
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
gk_overlap 0 20 4.262228
gk_MasterOutput_level -50 50 0
gi_Composition_density 0 127 96.847711
gi_Composition_tempo 2 480 293.305704
gk_ReverbSC_wet 0 1 0.45
gk_ReverbSC_feedback 0 1 0.85
gk_ReverbSC_delay_modulation 0 0.01 0.0075
gk_ReverbSC_frequency_cutoff 0 20000 9000
folder Guitar
gk_Guitar_level -50 50 -9.272503
folder Plucked
gk_Plucked_level -50 50 -3.485409
folder FMWaterBell
gk_FMWaterBell_level -50 50 32.289355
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
gk_YiString_level -50 50 42.992191
folder Harpsichord
gk_Harpsichord_level -50 50 18.66009
folder Zakian Flute
gk_ZakianFlute_level -50 50 43.649815
folder Kung4
gk_Kung4_level -50 50 13.349774
folder Kung2
gk_Kung2_level -50 50 32.289355
folder Bower
gk_Bower_level -50 50 42.992191
gk_Bower_pressure 0 5 0.25
</CsMeta>
    <CsOptions>
    -+msg_color=0 -m162 -d --sample-accurate -f -odac 
    </CsOptions>
    <CsInstruments>
    
    sr = 48000
    ksmps = 128
    nchnls = 2
    0dbfs = 100
    
    gi_ampmidicurve_dynamic_range init .375
    gi_ampmidicurve_exponent init 5
    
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
    connect "Guitar", "outleft", "ReverbSC", "inleft"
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
    connect "ZakianFlute", "outleft", "ReverbSC", "inleft"
    connect "ReverbSC", "outleft", "MasterOutput", "inleft"
    connect "ReverbSC", "outright", "MasterOutput", "inright"
    
    alwayson "ReverbSC"
    alwayson "MasterOutput"
    
    gk_Guitar_midi_dynamic_range chnexport "gk_Guitar_midi_dynamic_range", 3 ; 127
    gk_Guitar_midi_dynamic_range init 30
    gk_Guitar_level chnexport "gk_Guitar_level", 3
    gk_Guitar_level init 0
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
    ;; i_declick_minimum = .003
    i_declick_minimum = .008
    i_attack = .001 / i_frequency + i_declick_minimum
    i_exponent = 7
    a_physical_envelope transeg 0,   i_attack, i_exponent,  1,   i_physical_decay, -i_exponent,  0
    ; The de-clicking envelope must have attack and release segments that damp 
    ; artifacts in the signal. The duration of these segments depends on 
    ; the behavior of the instrument, and may vary as a function of frequency.
    i_declick_attack = i_attack
    i_declick_release = gi_note_off_release
    ; The end of the note must be extended _past_ the end of the release segment.
    xtratim gi_note_off_release + 0.05
    a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
    ; The envelope of the instrument is the product of the physical envelope times 
    ; the declicking envelope. 
    a_envelope = a_physical_envelope * a_declicking_envelope
    ; That envelope is then low-pass filtered to remove most discontinuities.
    a_filtered_envelope tonex a_envelope, 15, 4
    a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain
    
    #ifdef USE_SPATIALIZATION
    a_spatial_reverb_send init 0
    a_bsignal[] init 16
    a_bsignal, a_spatial_reverb_send Spatialize a_signal, k_space_front_to_back, k_space_left_to_right, k_space_bottom_to_top
    outletv "outbformat", a_bsignal
    outleta "out", a_spatial_reverb_send
    #else
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    #endif
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    gk_Plucked_midi_dynamic_range chnexport "gk_Plucked_midi_dynamic_range", 3 ; 127
    gk_Plucked_midi_dynamic_range init 30
    gk_Plucked_space_left_to_right chnexport "gk_Plucked_space_left_to_right", 3
    gk_Plucked_space_left_to_right init .5
    gk_Plucked_level chnexport "gk_Plucked_level", 3
    gk_Plucked_level init 50
    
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
    i_declick_release = gi_note_off_release
    ; The end of the note must be extended _past_ the end of the release segment.
    xtratim gi_note_off_release + 0.05
    a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
    ; The envelope of the instrument is the product of the physical envelope times 
    ; the declicking envelope. 
    a_envelope = a_physical_envelope * a_declicking_envelope
    ; That envelope is then low-pass filtered to remove most discontinuities.
    a_filtered_envelope tonex a_envelope, 15, 4
    a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain
    
    #ifdef USE_SPATIALIZATION
    a_spatial_reverb_send init 0
    a_bsignal[] init 16
    a_bsignal, a_spatial_reverb_send Spatialize a_signal, k_space_front_to_back, k_space_left_to_right, k_space_bottom_to_top
    outletv "outbformat", a_bsignal
    outleta "out", a_spatial_reverb_send
    #else
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    #endif
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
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
    
    gk_FMWaterBell_level init -8
    gi_FMWaterBell_attack init 0.002
    gi_FMWaterBell_release init 0.5
    gi_FMWaterBell_piece_release init 0.75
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
    if p3 == -1 then
    i_duration = 1000
    else
    i_duration = p3
    endif
    ; One of the envelopes in this instrument should be releasing, and use this:
    i_sustain = 1000
    xtratim gi_FMWaterBell_attack + gi_FMWaterBell_piece_release + 0.05
    i_midi_key = p4
    i_midi_dynamic_range = i(gk_FMWaterBell_midi_dynamic_range)
    i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.6 - i_midi_dynamic_range / 2)
    k_space_front_to_back = p6
    if p7 ==0 then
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
    i_releasing_attack = 0.03
    if gi_FMWaterBell_attack > i_releasing_attack then
    i_releasing_attack = gi_FMWaterBell_attack
    endif
    i_releasing_release = gi_FMWaterBell_piece_release
    a_signal fmbell	1, i_frequency, gk_FMWaterBell_index, gk_FMWaterBell_crossfade, gk_FMWaterBell_vibrato_depth, gk_FMWaterBell_vibrato_rate, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine, gi_FMWaterBell_cosine ;, gi_FMWaterBell_sustain
    a_declicking cossegr 0, i_releasing_attack, 1, i_duration, 1, i_releasing_release, 0
    a_smoothed tonex a_declicking, 8, 4
    i_fmbell_lp = i_frequency * 8
    if i_fmbell_lp > 7500 then
    i_fmbell_lp = 7500
    endif
    a_signal butterlp a_signal, i_fmbell_lp
    a_signal = a_signal * i_amplitude * a_smoothed * k_gain
    
    #ifdef USE_SPATIALIZATION
    a_spatial_reverb_send init 0
    a_bsignal[] init 16
    a_bsignal, a_spatial_reverb_send Spatialize a_signal, k_space_front_to_back, k_space_left_to_right, k_space_bottom_to_top
    outletv "outbformat", a_bsignal
    outleta "out", a_spatial_reverb_send
    #else
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    #endif
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    gk_YiString_midi_dynamic_range chnexport "gk_YiString_midi_dynamic_range", 3 ;  127
    gk_YiString_level chnexport "gk_YiString_level", 3 ;  0
    gk_YiString_reverb_send chnexport "gk_YiString_reverb_send", 3 ;  .5
    gk_YiString_chorus_send chnexport "gk_YiString_chorus_send", 3 ;  .5
    gi_YiString_overlap chnexport "gi_YiString_overlap", 3 ;  .1
    
    gk_YiString_midi_dynamic_range init 20
    gk_YiString_level init 30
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
    xtratim gi_note_off_release + 0.05
    a_physical_envelope transeg 0.0, iattack / 2.0, 1.5, i_amplitude / 2.0, iattack / 2.0, -1.5, i_amplitude, isustain, 0.0, i_amplitude, idecay / 2.0, 1.5, i_amplitude / 2.0, idecay / 2.0, -1.5, 0
    ;ampenv = madsr:a(1, 0.1, 0.95, 0.5)
    a_signal = vco2(1, i_frequency)
    a_signal = moogladder(a_signal, 6000, 0.1)
    
    ; The de-clicking envelope must have attack and release segments that damp 
    ; artifacts in the signal. The duration of these segments depends on 
    ; the behavior of the instrument, and may vary as a function of frequency.
    i_declick_attack = iattack
    i_declick_release = gi_note_off_release
    a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
    ; The envelope of the instrument is the product of the physical envelope times 
    ; the declicking envelope. 
    a_envelope = a_physical_envelope * a_declicking_envelope
    ; That envelope is then low-pass filtered to remove most discontinuities.
    a_filtered_envelope tonex a_envelope, 15, 4
    a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain 
    
    #ifdef USE_SPATIALIZATION
    a_spatial_reverb_send init 0
    a_bsignal[] init 16
    a_bsignal, a_spatial_reverb_send Spatialize a_signal, k_space_front_to_back, k_space_left_to_right, k_space_bottom_to_top
    outletv "outbformat", a_bsignal
    outleta "out", a_spatial_reverb_send
    #else
    a_signal_reverb = a_signal * gk_YiString_reverb_send
    a_signal_chorus = a_signal * gk_YiString_chorus_send
    a_out_left, a_out_right pan2 a_signal_reverb, p7
    outleta "outleft", a_out_left
    outleta "outright",  a_out_right
    a_out_left, a_out_right pan2 a_signal_chorus, p7
    outleta "chorusleft", a_out_left 
    outleta "chorusright", a_out_right 
    ;printks "YiString         %9.4f  %9.4f\n", 0.5, a_out_left, a_out_right
    #endif
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    gk_Harpsichord_level chnexport "gk_Harpsichord_level", 3
    gk_Harpsichord_pick chnexport "gk_Harpsichord_pick", 3
    gk_Harpsichord_reflection chnexport "gk_Harpsichord_reflection", 3
    gk_Harpsichord_pluck chnexport "gk_Harpsichord_pluck", 3
    gk_Harpsichord_midi_dynamic_range chnexport "gk_Harpsichord_midi_dynamic_range", 3
    gk_Harpsichord_space_left_to_right chnexport "gk_Harpsichord_space_left_to_right", 3
    
    gk_Harpsichord_level init 0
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
    xtratim gi_note_off_release + 0.05
    i_declick_attack init .0008
    i_declick_release = gi_note_off_release
    a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
    a_physical_fade = a_physical_envelope * a_declicking_envelope
    apluck pluck 1, kHz, iHz, 0, 1
    aharp poscil a_physical_fade, kHz, gi_Harpsichord_harptable
    aharp2 balance apluck, aharp
    a_signal = (apluck + aharp2)
    a_filtered_envelope tonex a_declicking_envelope, 22, 4
    a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain 
    
    
    #ifdef USE_SPATIALIZATION
    a_spatial_reverb_send init 0
    a_bsignal[] init 16
    a_bsignal, a_spatial_reverb_send Spatialize a_signal, k_space_front_to_back, k_space_left_to_right, k_space_bottom_to_top
    outletv "outbformat", a_bsignal
    outleta "out", a_spatial_reverb_send
    #else
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    #endif
    ;printks "Harpsichord      %9.4f   %9.4f\n", 0.5, a_out_left, a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    gk_ZakianFlute_midi_dynamic_range chnexport "gk_ZakianFlute_midi_dynamic_range", 3 ;  20
    gk_ZakianFlute_level chnexport "gk_ZakianFlute_level", 3 ;  0
    gk_ZakianFlute_pan chnexport "gk_ZakianFlute_pan", 3 ;  .5
    gi_ZakianFLute_seed chnexport "gi_ZakianFLute_seed", 3 ;  .5
    gi_ZakianFLute_space_left_to_front chnexport "gi_ZakianFLute_space_left_to_front", 3 ;  .5
    
    gk_ZakianFlute_midi_dynamic_range init 20
    gk_ZakianFlute_level init -16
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
    // aenvelope transeg 1.0, 20.0, -10.0, 0.05
    aenvelope transegr 1.0, 20.0, -10.0, 0.05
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
    i_declick_release = gi_note_off_release
    ; The end of the note must be extended _past_ the end of the release segment.
    xtratim gi_note_off_release + 0.05
    a_declicking_envelope cossegr 0, i_declick_attack, 1,  i_duration, 1,  i_declick_release, 0
    ; That envelope is then low-pass filtered to remove most discontinuities.
    a_filtered_envelope tonex a_declicking_envelope, 22, 4
    a_signal = a_signal * i_amplitude * a_filtered_envelope * k_gain 
    
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    #ifdef USE_SPATIALIZATION
    a_spatial_reverb_send init 0
    a_bsignal[] init 16
    a_bsignal, a_spatial_reverb_send Spatialize a_signal, k_space_front_to_back, k_space_left_to_right, k_space_bottom_to_top
    outletv "outbformat", a_bsignal
    outleta "out", a_spatial_reverb_send
    #else
    a_signal *= .7
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    #endif
    endin
    
    gi_Kung4_detune_cents chnexport "gk_Kung4_detune_cents", 3
    gi_Kung4_detune_cents init 8
    gk_Kung4_level chnexport "gk_Kung4_level", 3
    gk_Kung4_level init -20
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
    gi_Kung4_release init 0.75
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
    ;i_instrument_duration -= (2 * i_instrument_attack)
    aadsr cossegr 0, i_instrument_attack, 1.0, i_duration, 1.0, gi_Kung4_release, 0
    amodi cossegr 0, i_instrument_attack, 5, i_duration, 3, gi_Kung4_release, 0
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
    a_gate tonex aadsr, 8, 4
    a1 = amodi*(amodr_eps-1/amodr_eps)/2
    a1ndx = abs(a1*2/20) ;a1*2 is normalized from 0-1.
    a2 = amodi*(amodr_eps+1/amodr_eps)/2
    a3 tablei a1ndx, gi_Kung4_ln, 1 ;lookup tbl in f3, normal index
    ao1 poscil a1, ipch, gi_Kung4_cosine ;cosine
    a4 = exp(-0.5*a3+ao1)
    ao2 poscil a2*ipch, ipch, gi_Kung4_cosine ;cosine
    a_out_left poscil 1000*a4, ao2+cpsoct(ioct+ishift), gi_Kung4_sine ;fnl outleft
    a_out_right poscil 1000*a4, ao2+cpsoct(ioct-ishift), gi_Kung4_sine ;fnl outright
    xtratim gi_Kung4_release + 0.05
    a_out_left = a_out_left * i_amplitude * a_gate * k_gain
    a_out_right = a_out_right * i_amplitude * a_gate * k_gain
    a_out_left butterlp a_out_left, 8500
    a_out_right butterlp a_out_right, 8500
    
    outleta "outleft", a_out_left 
    outleta "outright", a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    /**
     * This is yet another attempt to adapt this beautiful sound for use in 
     * wider contexts. 
     *
     * In its original form this could not work without artifacts because of the 
     * k-rate frequency modulation of the pluck opcode.
     */
    gi_Kung2_detune_cents chnexport "gk_Kung2_detune_cents", 3
    gi_Kung2_detune_cents init 8
    gk_Kung2_level chnexport "gk_Kung2_level", 3
    gk_Kung2_level init 0
    gk_Kung2_midi_dynamic_range chnexport "gk_Kung2_midi_dynamic_range", 3
    gk_Kung2_midi_dynamic_range init 30
    gk_Kung2_space_left_to_right chnexport "gk_Kung2_space_left_to_right", 3
    gk_Kung2_space_left_to_right init .5
    gi_Kung2_sine ftgen 0, 0, 65537, 10, 1
    gi_Kung2_release init 0.75
    opcode Kung2_, aa, 0
    setksmps 1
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
    icps = cpsoct(ioct)
    icpsleft = cpsoct(ioct + ishift)
    icpsright = cpsoct(ioct - ishift)
    ag pluck 1, icps, 1000, gi_Kung2_sine, 1
    agleft pluck 1, icpsleft, 1000, gi_Kung2_sine, 1
    agright pluck 1, icpsright, 1000, gi_Kung2_sine, 1
    i_declick_minimum = .008
    i_attack = .001 / i_frequency + i_declick_minimum
    a_declicking_envelope cossegr 0, i_attack, 1, i_duration, 1, gi_Kung2_release, 0
    a_pluck_gate tonex a_declicking_envelope, 8, 4
    a_out_gate tonex a_declicking_envelope, 8, 4
    xtratim gi_Kung2_release + 0.05
    ag = ag * a_pluck_gate
    agleft = agleft * a_pluck_gate
    agright = agright * a_pluck_gate
    a_out_left = agleft * k_gain * i_amplitude * a_out_gate
    a_out_right = agright * k_gain * i_amplitude * a_out_gate
    a_out_left butterlp a_out_left, 9000
    a_out_right butterlp a_out_right, 9000 
    xout a_out_left, a_out_right
    endop
    
    instr Kung2
    a_out_left, a_out_right Kung2_
    outleta "outleft", a_out_left 
    outleta "outright", a_out_right
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    endin
    
    gk_Bower_midi_dynamic_range chnexport "gk_Bower_midi_dynamic_range", 3
    gk_Bower_attack chnexport "gk_Bower_attack", 3
    gk_Bower_release chnexport "gk_Bower_release", 3
    gk_Bower_level chnexport "gk_Bower_level", 3
    gk_Bower_pressure chnexport "gk_Bower_pressure", 3
    gk_Bower_space_left_to_right chnexport "gk_Bower_space_left_to_right", 3
    
    gk_Bower_midi_dynamic_range init 20
    gk_Bower_attack init .125
    gk_Bower_release init 0.35
    gk_Bower_level init 0
    gk_Bower_pressure init 0.25
    gk_Bower_space_left_to_right init 0.75
    
    gi_Bower_sine ftgen 0,0,65537,10,1
    
    instr Bower
    i_instrument = p1
    i_time = p2
    if p3 == -1 then
    i_duration = 1000
    else
    i_duration = p3
    endif
    i_midi_key = p4
    i_midi_dynamic_range = i(gk_Bower_midi_dynamic_range)
    i_midi_velocity = p5 * i_midi_dynamic_range / 127 + (63.5 - i_midi_dynamic_range / 2)
    k_space_front_to_back = p6
    if p7 == 0 then
    k_space_left_to_right = gk_Bower_space_left_to_right
    else
    k_space_left_to_right = p7
    endif
    k_space_bottom_to_top = p8
    k_space_bottom_to_top = p8
    i_phase = p9
    i_frequency = cpsmidinn(i_midi_key)
    ; Adjust the following value until "overall amps" at the end of performance is about -6 dB.
    i_level_correction = 66
    i_normalization = ampdb(-i_level_correction) / 2
    i_amplitude = ampdb(i_midi_velocity) * i_normalization
    k_gain = ampdb(gk_Bower_level)
    iattack = i(gk_Bower_attack)
    idecay = gi_note_off_release
    isustain = i_duration
    iamp = i_amplitude
    xtratim iattack + idecay + 0.05
    kenvelope transegr 0.0, iattack / 2.0, 1.5, iamp / 2.0, iattack / 2.0, -1.5, iamp, isustain, 0.0, iamp, idecay / 2.0, 1.5, iamp / 2.0, idecay / 2.0, -1.5, 0
    ihertz = cpsmidinn(i_midi_key)
    kamp = kenvelope
    kfreq = ihertz
    kpres = 0.25
    krat rspline 0.006,0.988,1,4
    kvibf = 4.5
    kvibamp = 0
    iminfreq = i(kfreq) / 1.5
    aSig wgbow kamp,kfreq,gk_Bower_pressure,krat,kvibf,kvibamp,gi_Bower_sine,iminfreq
    a_declick cossegr 0, iattack, 1, isustain, 1, idecay, 0
    a_declick_smooth tonex a_declick, 22, 4
    a_signal = aSig * kenvelope * a_declick_smooth * k_gain
    
    prints "%-24s i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d\n", nstrstr(p1), p1, p2, p3, p4, p5, p7, active(p1)
    #ifdef USE_SPATIALIZATION
    a_spatial_reverb_send init 0
    a_bsignal[] init 16
    a_bsignal, a_spatial_reverb_send Spatialize a_signal, k_space_front_to_back, k_space_left_to_right, k_space_bottom_to_top
    outletv "outbformat", a_bsignal
    outleta "out", a_spatial_reverb_send
    #else
    a_out_left, a_out_right pan2 a_signal, k_space_left_to_right
    outleta "outleft", a_out_left
    outleta "outright", a_out_right
    #endif
    ;printks "Blower         i %9.4f t %9.4f d %9.4f k %9.4f v %9.4f p %9.4f #%3d l%9.4f r%9.4f\n", 1, p1, p2, p3, p4, p5, p7, active(p1), dbamp(rms(a_out_left)), dbamp(rms(a_out_right))
    endin
    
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
    aleftoutmix = aleftdry * gk_ReverbSC_dry + aleftwet * gk_ReverbSC_wet
    arightoutmix = arightdry * gk_ReverbSC_dry + arightwet * gk_ReverbSC_wet
    outleta "outleft", aleftoutmix
    outleta "outright", arightoutmix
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
    k_gain = ampdb(gk_MasterOutput_level)
    printks2 "Master gain: %f\n", k_gain
    iamp init 1
    i_master_trim init 0.7
    aleft butterlp aleft, 18000
    aright butterlp aright, 18000
    a_out_left = aleft * k_gain * i_master_trim
    a_out_right = aright * k_gain * i_master_trim
    outs a_out_left, a_out_right
    ; We want something that will play on my phone.
    i_amplitude_adjustment = ampdbfs(-3) / 32767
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
