<CsoundSynthesizer>
<CsOptions>
-o dac -m0d
</CsOptions>

<CsInstruments>

sr = 44100
ksmps = 32
nchnls = 2
0dbfs = 1.0

; Sine table for low bass and pad
giSine ftgen 1, 0, 16384, 10, 1

; Pulse wave for chiptune lead
giPulse ftgen 2, 0, 16384, 7, 1, 8192, 1, 0, -1, 8192, -1

; Saw wave for heavy distorted bass
giSaw ftgen 3, 0, 16384, 7, -1, 8192, 1, 8192, -1

; -------------------------------------------------------------------
; INSTRUMENT 1: Heavy Distorted Bass Line
; -------------------------------------------------------------------
instr Bass
  icps = cpsmidinn(p4) + rnd(60)
  iamp = p5
  
  ; Amp envelope
  kenv madsr 0.01, 0.1, 0.8, 0.1
  
  ; Layered saw/square oscillators with slight detune
  a1 oscili iamp, icps * 0.998, giSaw
  a2 oscili iamp, icps * 1.002, giPulse
  aMix = (a1 + a2) * kenv
  
  ; Resonant low-pass filter (Fixed: moogladder)
  aFilt moogladder aMix, icps * rnd(9), 0.4
  
  ; Waveshaping distortion (Fixed: distort1)
  aDist distort1 aFilt, 2.0, 0.5, 0, 0
  
  out aDist * 0.4, aDist * 0.4
endin

; -------------------------------------------------------------------
; INSTRUMENT 3: Ambient Pad / Vox Backing
; -------------------------------------------------------------------
instr 3
  icps = cpsmidinn(p4) + rnd(200)
  
  ; Slow swell envelope
  kenv madsr 0.4, 0.3, 0.2, 0.5
  
  ; Detuned sine/saw mix for soft vocal/pad texture
  a1 oscili 0.15, icps, giSine
  a2 oscili 0.10, icps * 1.005, giSaw
  
  aPad = (a1 + a2) * kenv
  aFiltered butterlp aPad, 600
  
  out aFiltered, aFiltered
endin

; -------------------------------------------------------------------
; INSTRUMENT 4: Synthesized Drums (Kick, Snare, Hi-Hat)
; -------------------------------------------------------------------
instr Drums
  itype = p4 ; 1 = Kick, 2 = Snare, 3 = Hi-Hat
  
  if itype == 1 then
    ; Kick (Fixed: expon)
    kEnv expon 1.0, 0.2, 0.001
    kPitch line 150, 0.15, 45
    aKick oscili kEnv * 0.8, kPitch, giSine
    out aKick * 2, aKick * 2

  elseif itype == 2 then
    ; Snare (Fixed: expon)
    kEnv expon 1.0, 0.18, 0.001
    aNoise rand kEnv * 0.5
    aBody oscili kEnv * 0.4, 180, giSine
    aSnare = aNoise + aBody
    out aSnare * 2, aSnare * 2

  elseif itype == 3 then
    ; Hi-Hat (Fixed: expon)
    kEnv expon 1.0, 0.05, 0.001
    aHat rand kEnv * rnd(0.9)
    aHatFilter butterhp aHat, 7000
    out aHatFilter*rnd(20), aHatFilter*rnd(20)
  endif
endin

</CsInstruments>
<CsScore>

r 100
t 0 120
; ===================================================================
; DRUM PATTERN (4 Bars Loop)
; p4 values: 1=Kick, 2=Snare, 3=Hi-Hat
; ===================================================================

i "Drums" 0.0  1 1
i "Drums" 0.0  1 2
i "Drums" 0.5  1 2
i "Drums" 0.5  1 1
i "Drums" 1.0  1 2
i "Drums" 1.0  1 2
i "Drums" 1.5  1 1
i "Drums" 2.0  1 1
i "Drums" 3.0  1 2
i "Drums" 4.0  1 1
i "Drums" 4.5  1 2
i "Drums" 5.5  1 1
i "Drums" 6.0  1 2
i "Drums" 6.0  1 2
i "Drums" 6.5  1 1
i "Drums" 6.0  1 1

i "Drums" 0.0  0.5 3
i "Drums" 0.5  0.5 3
i "Drums" 1.0  0.5 3
i "Drums" 1.5  0.5 3
i "Drums" 2.0  0.5 3
i "Drums" 2.5  0.5 3
i "Drums" 3.0  0.5 3
i "Drums" 3.5  0.5 3
i "Drums" 4.0  0.5 3
i "Drums" 4.5  0.5 3
i "Drums" 5.0  0.5 3
i "Drums" 5.5  0.5 3
i "Drums" 6.0  0.5 3
i "Drums" 6.5  0.5 3
i "Drums" 7.0  0.5 3
i "Drums" 7.5  0.5 3
i 4 2.5  0.1 3
i 4 3.0  0.2 1
i 4 3.5  0.2 3
i 4 4.25  0.1 2
i 4 4.5  0.2 3
i 4 4.75  0.2 3
i 4 5.0  0.2 3

; ===================================================================
; BASS LINE (Distorted Driving Synth)
; p4 = MIDI Pitch, p5 = Velocity/Amp
; ===================================================================
i "Bass" 0.0 0.5 0.5 0.8
i 1 0.5 0.4 26 0.3
i 1 1.0 0.4 26 0.3
i 1 1.5 0.4 26 0.3
i 1 2.0 0.4 26 0.3
i 1 2.5 0.4 26 0.3
i 1 3.0 0.4 24 0.3
i 1 3.5 0.4 22 0.3
i 1 4.0 0.4 26 0.3
i 1 4.5 0.4 28 0.3
i 1 5.0 0.4 24 0.3
; ===================================================================
; PAD / VOX
; ===================================================================

i 3 0.0 3.8 60
i 3 0.0 3.8 63
i 3 0.0 3.8 67

s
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
