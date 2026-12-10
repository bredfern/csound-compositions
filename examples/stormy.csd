<CsoundSynthesizer>
<CsOptions>
  -odac
</CsOptions>

<CsInstruments>
sr = 44100
ksmps = 32
nchnls = 2
0dbfs = 1.0

seed 0

; Global stereo reverb send buses
gaRevL init 0
gaRevR init 0

; -------------------------------------------------------------
; INSTRUMENT 1: Ocean Background + Wave Crashes
; -------------------------------------------------------------
instr 1
  awhite unirand 2.0
  awhite = awhite - 1.0
  apink pinkish awhite

  klfo_slow lfo 0.5, 0.12, 0
  klfo_slow = (klfo_slow + 0.5)

  kcutoff = 120 + (klfo_slow * 800)
  aocean butterlp apink, kcutoff
  aocean = aocean * ((klfo_slow * 0.4) + 0.05)

  kcrashtrig metro 0.1
  kcrashenv expseg 0.001, 0.05, 1.0, 1.5, 0.1, 3.0, 0.001
  
  kcrashfilter = 800 + (kcrashenv * 3500)
  acrash butterlp awhite, kcrashfilter
  acrash = acrash * kcrashenv * 0.3

  amix = aocean + acrash
  kpan lfo 0.2, 0.07, 0
  out amix * (0.5 + kpan), amix * (0.5 - kpan)
endin

; -------------------------------------------------------------
; INSTRUMENT 2: Distant Seagull / Bird Calls
; -------------------------------------------------------------
instr 2
  kbirdtrig metro 0.35
  kchance random 0, 1

  if (kbirdtrig == 1 && kchance > 0.5) then
    reinit CALL_START
  endif

  CALL_START:
  iBaseFreq random 2000, 3200
  iDuration random 0.15, 0.4
  
  ; Distance parameter: 0.0 = right next to you, 1.0 = far down the shore
  iDistance random 0.65, 0.95 
  ipan random 0.1, 0.9

  kenv transeg 0, 0.02, 0, 0.4, iDuration, -4, 0
  kpitch line iBaseFreq, iDuration, iBaseFreq * 0.65

  amod oscili kpitch * 0.5, kpitch * 1.5
  abird oscili kenv * 0.15, kpitch + amod

  ; 1. High-Frequency Air Absorption (Further = Darker/Duller)
  ; Maps distance [0..1] to cutoff [8000 Hz .. 1200 Hz]
  iAirCutoff = 8000 - (iDistance * 6800)
  abird butterlp abird, iAirCutoff

  rireturn

  ; 2. Direct (Dry) Signal Attenuation (Further = Quieter)
  kDryGain = (1 - iDistance) * 0.8
  aDryL = abird * ipan * kDryGain
  aDryR = abird * (1 - ipan) * kDryGain

  ; 3. Reverb Send (Further = More diffuse reflections)
  kWetSend = 0.2 + (iDistance * 0.7)
  gaRevL = gaRevL + (abird * ipan * kWetSend)
  gaRevR = gaRevR + (abird * (1 - ipan) * kWetSend)

  out aDryL, aDryR
endin

; -------------------------------------------------------------
; INSTRUMENT 99: Global Open-Air Reverb
; -------------------------------------------------------------
instr 99
  ; 0.88 feedback = long open-air decay; 5000 Hz = dampened high-end reflections
  aOutL, aOutR reverbsc gaRevL, gaRevR, 0.88, 5000
  
  outs aOutL * 0.6, aOutR * 0.6
  
  ; Clear global buses every control cycle to prevent runaway feedback
  clear gaRevL, gaRevR
endin

</CsInstruments>

<CsScore>
i 1 0 60
i 2 0 60
; Keep reverb instrument running slightly longer (65s) so final calls ring out naturally
i 99 0 65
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
