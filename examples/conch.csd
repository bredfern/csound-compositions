<CsoundSynthesizer>
<CsOptions>
-odac ; Output directly to the audio soundcard
</CsOptions>
<CsInstruments>

sr = 44100
ksmps = 32
nchnls = 2
0dbfs = 1.0

; Global reverb send bus
gaSend init 0

instr 1 ; Conch Shell Synthesizer (Bright Brass Tuning)
    iAmp = p4
    iFreq = p5 
    
    ; Fast attack and short release for rapid articulation
    kEnv = madsr(0.02, 0.1, 0.8, 0.2)
    
    ; Subtle lip vibrato
    kVib = poscil(0.015, 4.5) 
    kPitch = iFreq * (1 + kVib)

    ; High FM modulation index for bright brassy harmonics
    kModIndex = 2.0 + (kEnv * 4.0)
    aModulator = poscil(iFreq * kModIndex, kPitch)
    aCarrier = poscil(iAmp, kPitch + aModulator)
    
    ; Subtle upper-mid lip friction noise
    aNoise = noise(iAmp * 0.015, 0)
    aBreath = reson(aNoise, 2500, 500)
    
    aSignal = aCarrier + aBreath
    
    ; Opened low-pass filter to preserve upper shell formants
    aFiltered = moogladder(aSignal, 6500, 0.1)
    aOut = aFiltered * kEnv
    
    ; Dry output and global reverb send
    out aOut * 0.7, aOut * 0.7
    gaSend = gaSend + (aOut * 0.5)
endin

instr 99 ; Global Reverb (Open-Air Dock Acoustics)
    aRevL, aRevR reverbsc gaSend, gaSend, 0.78, 7000
    out aRevL, aRevR
    clear gaSend
endin

</CsInstruments>
<CsScore>
; Set global tempo to 160 BPM
t 0 60 

; Keep global reverb active through the final decay tail
i 99 0 2

; p1: instr | p2: start (beats) | p3: duration (beats) | p4: amplitude | p5: frequency (Hz)

; Measure 2: Descending run
i 1 0.00 1.40 0.9 90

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
