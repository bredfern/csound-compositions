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
    outs aOut * 0.7, aOut * 0.7
    gaSend = gaSend + (aOut * 0.5)
endin

instr 99 ; Global Reverb (Open-Air Dock Acoustics)
    aRevL, aRevR reverbsc gaSend, gaSend, 0.78, 7000
    outs aRevL, aRevR
    clear gaSend
endin

</CsInstruments>
<CsScore>
; Set global tempo to 160 BPM
t 0 160 

; Keep global reverb active through the final decay tail
i 99 0 12

; p1: instr | p2: start (beats) | p3: duration (beats) | p4: amplitude | p5: frequency (Hz)

; Measure 1: Alternating trill
i 1 0.00 0.40 0.5 783.99 ; G5
i 1 0.50 0.40 0.5 739.99 ; Gb5
i 1 1.00 0.40 0.5 783.99 ; G5
i 1 1.50 0.40 0.5 739.99 ; Gb5
i 1 2.00 0.40 0.5 783.99 ; G5
i 1 2.50 0.40 0.5 739.99 ; Gb5
i 1 3.00 0.40 0.5 783.99 ; G5
i 1 3.50 0.40 0.5 739.99 ; Gb5

; Measure 2: Descending run
i 1 4.00 0.40 0.5 698.46 ; F5
i 1 4.50 0.40 0.5 622.25 ; Eb5
i 1 5.00 0.40 0.5 587.33 ; D5
i 1 5.50 0.40 0.5 523.25 ; C5
i 1 6.00 0.40 0.5 493.88 ; B4
i 1 6.50 1.00 0.5 523.25 ; C5 (Held note)
</CsScore>
</CsoundSynthesizer>