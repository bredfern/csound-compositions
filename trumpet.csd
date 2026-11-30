<CsoundSynthesizer>
<CsOptions>
-odac ; Output directly to the audio soundcard
</CsOptions>
<CsInstruments>

sr = 44100
ksmps = 32
nchnls = 2
0dbfs = 1.0

; Sine table for wgbrass internal vibrato LFO
giSine ftgen 0, 0, 4096, 10, 1

; Global reverb send bus
gaSend init 0

instr 1 ; Conch Shell Waveguide Physical Model
    iAmp = p4
    iFreq = p5
    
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
    aBreath = reson(aNoise, 2400, 500)
    
    aSignal = aBrass + aBreath
    
    ; Thick shell-wall damping (warmer than brass, brighter than wind)
    aFiltered = moogladder(aSignal, 5800, 0.12)
    aOut = aFiltered * kEnv
    
    ; Dry output and global dock reverb send
    outs aOut * 0.75, aOut * 0.75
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