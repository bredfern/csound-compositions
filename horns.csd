<CsoundSynthesizer>
<CsOptions>
-odac -d
</CsOptions>
<CsInstruments>

sr = 44100
ksmps = 32
nchnls = 2
0dbfs = 1.0

; Function Table 1: Impulse Response file (Update filename/path if needed)
; GEN01 loads external audio samples (0 = autodetect format/size)
;ftable1 ftgen 1, 0, 0, 1, "assets/impuls20.aiff", 0, 0, 0

; Function Table 2: Sine wave table for internal vibrato generator
;ftable2 ftgen 2, 0, 4096, 10, 1;

; Instrument: Physical Modeling Vocal/Horn Resonator
instr 1
    ; Score parameters
    iAmp = p4                       ; Overall amplitude scaling
    iFreq = p5                      ; Target frequency in Hz (e.g. ~146.83 Hz for D2)
    iPhoneme = p6                   ; Formant vocal model index (0-16, e.g., 8 = 'ooo', 7 = 'uhh')

    ; Amplitude Envelope
    kAmpEnv mxadsr 0.1, 0.2, 0.85, 0.3
    kAmp = iAmp * kAmpEnv

    ; Pitch Envelope & Vibrato Parameters
    kFreq line iFreq * 0.98, p3, iFreq ; Pitch stabilization attack
    kForm = 0.8                        ; Formant gain (0.0 to 1.2)
    kVibFreq = 5.0                     ; Vibrato rate in Hz
    kVibAmp = 0.05                     ; Vibrato depth

    ; Perry Cook Vocal/Formant Physical Model Opcode
    ; Syntax: ares voice kamp, kfreq, kphoneme, kform, kvibf, kvamp, ifn, ivfn
    aVoice voice kAmp, kFreq, iPhoneme, kForm, kVibFreq, kVibAmp, 1, 2

    ; Low-Pass Resonant Filter to match shell/conch enclosure dampening
    kCutoff line 1200, p3, 850
    aFiltered moogladder aVoice, kCutoff, 0.2

    ; Stereo Output
    outs aFiltered, aFiltered
endin

</CsInstruments>
<CsScore>

; Score Fields:
; p1   p2 (start)   p3 (dur)   p4 (amp)   p5 (freq Hz)   p6 (phoneme ID)

; Low horn/conch tone using vocal formant 'ooo' (Phoneme 8) at 146.83 Hz
i 1    0            3.5        0.8        146.83         8

e
</CsScore>

</CsoundSynthesizer>




<bsbPanel>
 <label>Widgets</label>
 <objectName/>
 <x>100</x>
 <y>100</y>
 <width>320</width>
 <height>240</height>
 <visible>true</visible>
 <uuid/>
 <bgcolor mode="background">
  <r>240</r>
  <g>240</g>
  <b>240</b>
 </bgcolor>
</bsbPanel>
<bsbPresets>
</bsbPresets>
