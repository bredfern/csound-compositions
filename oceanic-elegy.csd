<CsoundSynthesizer>
<CsOptions>
-odac ; Output directly to the audio soundcard
</CsOptions>
<CsInstruments>

sr = 44100
ksmps = 32
nchnls = 2
0dbfs = 1.0

seed 201
; Sine table for wgbrass internal vibrato LFO
giSine ftgen 0, 0, 4096, 10, 1

; Global reverb send bus
gaSend init 0
gaRevL init 0
gaRevR init 0

instr 1 ; Conch Shell Waveguide Physical Model
    iAmp = p4
    iFreq = p5 + rnd(0.9)
    
    ; Amplitude envelope for crisp articulation and clean release tails
    kEnv = madsr(0.02, 0.1, 0.85, 0.2)
    
    ; Dynamic lip tension (0.0 - 1.0): rises slightly during attack
    ; Keeping this between ~0.42 and 0.60 prevents octave jumping or choking
    kTension = 0.44 + (kEnv * 0.12)
    
    ; Waveguide brass physical model:
    ; amp, freq, lip_tension, attack, vib_rate, vib_depth, vib_table, min_freq
    aBrass wgbrass iAmp, iFreq, kTension, 0.02, 4.5, 0.015, giSine, iFreq * 0.8
    aBrass dcblock2 aBrass
    
    ; Subtle lip-aperture air noise
    aNoise = noise(iAmp * 0.012, 0)
    aBreath = reson(aNoise, 12, 1000)
    
    aSignal = aBrass + aBreath * 5
    
    ; Thick shell-wall damping (warmer than brass, brighter than wind)
    aFiltered = moogladder(aSignal, 5800, 0.12)
    aOut = aFiltered * kEnv
    
    ; Dry output and global dock reverb send
    outs aOut * 0.75, aOut * 0.75
    gaSend = gaSend + (aOut * 0.5)
endin

; -------------------------------------------------------------
; INSTRUMENT 2: Seagull / Bird Calls (FM Synthesis)
; -------------------------------------------------------------
instr 2
  ; Trigger a bird call every few seconds with varying probability
  kbirdtrig metro 0.35
  kchance random 0, 1

  if (kbirdtrig == 1 && kchance > 0.5) then
    reinit CALL_START
  endif

  CALL_START:
  ; Randomize fundamental pitch and chirp sweep duration
  iBaseFreq random 2000, 3200
  iDuration random 0.15, 0.4

  ; Amplitude envelope for brief chirps
  kenv transeg 0, 0.02, 0, 0.4, iDuration, -4, 0

  ; Pitch sweep down (classic bird chirp contour)
  kpitch line iBaseFreq, iDuration, iBaseFreq * 0.65

  ; Basic FM chirp generator
  amod oscili kpitch * 0.5, kpitch * 1.5
  abird oscili kenv, kpitch + amod

  rireturn

  ; Pan bird calls randomly across the visual field
  ipan random 0.1, 0.9
  outs abird * ipan, abird * (1 - ipan)
  gaSend = gaSend + (abird * 0.5)
endin

instr 99 ; Global Reverb (Open-Air Dock Acoustics)
    aRevL, aRevR reverbsc gaSend, gaSend, 0.88, 17000
    outs aRevL, aRevR
    clear gaSend
endin

instr 3
  ; 1. Ambient Background Swells
  awhite unirand 2.0
  awhite = awhite - 1.0
  apink pinkish awhite

  klfo_slow lfo 0.5, 0.12, 0
  klfo_slow = (klfo_slow + 0.5)

  kcutoff = 120 + (klfo_slow * 800)
  aocean butterlp apink, kcutoff
  aocean = aocean * ((klfo_slow * 0.4) + 0.05)

  ; 2. Periodic Wave Crashes (Slightly randomized trigger)
  kcrashtrig metro 0.1 ; Triggers roughly every 10 seconds
  kcrashenv expseg 0.001, 0.05, 1.0, 1.5, 0.1, 3.0, 0.001 ; Rapid attack, slow decay
  
  ; Filter for crash: bright/hissing white noise opening up dramatically
  kcrashfilter = 800 + (kcrashenv * 3500)
  acrash butterlp awhite, kcrashfilter
  acrash = acrash * kcrashenv * 0.3

  ; Combine Ocean & Crashes
  amix = aocean + acrash

  ; Gentle panning
  kpan lfo 0.2, 0.07, 0
  outs amix * kpan, amix * kpan
  gaSend = gaSend + (amix * 0.125)
endin

instr 4 ; Whale Call Synthesis
    ; 1. Amplitude Envelope (Slow attack, long release)
    iAmp = p4
    aEnv linseg 0, p3*0.3, iAmp, p3*0.4, iAmp*0.8, p3*0.3, 0
    
    ; 2. Pitch Envelope (Descending sweeps typical of whale moans)
    iStartFreq = p5
    iEndFreq = p6
    kPitch linseg iStartFreq, p3, iEndFreq
    
    ; 3. Low-Frequency Oscillator (LFO) for organic trembling
    kVibRate randomi 3, 6, 1 ; Randomize vibrato rate between 3-6Hz
    kVibDepth linseg 0, p3*0.5, 6, p3*0.5, 0 ; Swell the vibrato depth
    kVib oscil kVibDepth, kVibRate
    
    ; 4. Core Oscillators
    ; Main body of the sound (Sine wave)i 1 0 30 2
    aSig oscil aEnv, kPitch + kVib
    
    ; Add a subtle harmonic to give the moan some texture
    aHarm oscil aEnv * 0.3, (kPitch + kVib) * 2.01 
    
    ; 5. Filter to muffle the highs (underwater effect)
    aMix = aSig + aHarm
    aFilt moogladder aMix, kPitch * 3, 0.2
    
    ; 6. Panning (Simulate the whale moving slowly in the water)
    kPan randomi 0.2, 0.8, 0.2
    aL, aR pan2 aFilt, kPan
    
    ; Send dry signal to speakers and wet signal to global reverb
    
    
     kpan lfo 0.2, 0.07, 0
  outs aL * (0.5 + kpan), aR * (0.5 - kpan)
  gaSend = gaSend + (aR + aL * 0.5)
endin

instr 5 ; Rain Simulator with Wind Gusts
    idur = p3
    iamp = p4
    
    ; Global amplitude envelope to prevent clicking
    kenv linseg 0, 0.5, iamp, idur-1.0, iamp, 0.5, 0

    ; WIND GUST MODULATION
    ; randi generates smooth, interpolated random values. 
    ; Here it sweeps ±500 Hz around the base cutoff at a very slow rate (~0.15 Hz / ~6.6s cycle).
    kwind_mod randi 500, 0.15, 0.5
    
    ; Base cutoff frequencies for the background wash
    kbase_wash_L = 1000
    kbase_wash_R = 1200
    
    kcutoff_L = kbase_wash_L + kwind_mod
    kcutoff_R = kbase_wash_R + kwind_mod

    ; LAYER 1: Background Wash (Dense Rain)
    apink pinkish kenv * 0.4
    
    ; Low-pass filters modulated by wind gusts
    arain_wash_L butterlp apink, kcutoff_L
    arain_wash_R butterlp apink, kcutoff_R

    ; LAYER 2: Foreground Drops (Splashes/Impacts)
    kdensity = 350 
    adust dust kenv * 0.6, kdensity
    
    ; Band-pass filters for droplets, subtly influenced by the wind swell
    adrops_L butterbp adust, 2500 + (kwind_mod * 0.4), 800
    adrops_R butterbp adust, 3200 + (kwind_mod * 0.4), 1000

    ; Mix layers and output with stereo spread
    aoutL = arain_wash_L + adrops_L
    aoutR = arain_wash_R + adrops_R

    outs aoutL, aoutR
     ; 3. Reverb Send (Further = More diffuse reflections)  
endin


</CsInstruments>
<CsScore>
r 2
; Set global tempo to 160 BPM
t 0 60

; Keep global reverb active through the final decay tail
i 99 0 25

; p1: instr | p2: start (beats) | p3: duration (beats) | p4: amplitude | p5: frequency (Hz)

; Measure 1: Alternating trill
i 1 0 2 0.34 183

i 1 2 1 0.34 173
i 1 4 2 0.34 163
i 1 6 1 0.34 133

i 2 0 40

i 3 0 40


i 1 2  4 0.22 223
i 1 8  1 0.25 233
i 1 9  2 0.28 283
i 1 11 4 0.26 233
i 1 15 4 0.26 283
i 1 20 4 0.26 233
i 1 24 10 0.27 283
i 1 32 8  0.25 232
i 1 40 2  0.25 282
i 1 42 2  0.25 282
i 1 44 10  0.25 282

i 2 20 14

i 3 30 14

i 4   10.0   6.0   0.36   400   200   ; Deep, long descending moan
i 4   17.5   4.5   0.35   350   150   ; Lower secondary moan
i 4   23.0  3.0   0.34   600   450   ; Higher pitched cry
i 4   20.0   6.0   0.36   400   200   ; Deep, long descending moan
i 4   27.5   4.5   0.35   350   150   ; Lower secondary moan
i 4   23.0  3.0   0.34   600   450   ; Higher pitched cry
i 4   24.0  1.0   0.34   600   250   ; Higher pitched cry

i 5 0 40
i 5 0 30 0.4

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
