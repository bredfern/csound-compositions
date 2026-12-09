<CsoundSynthesizer>
<CsOptions>
; Output audio settings: produce a WAV file and render console output
-o fmbang.wav -d -m0
;-o dac
</CsOptions>
<CsInstruments>

sr = 44100
ksmps = 32
nchnls = 2
0dbfs = 1.0

; Function Table 1: Standard Sine Wave (16384 points)
giSine ftgen 1, 0, 16384, 10, 1

; ====================================================================
; Instrument 1: 4-Operator FM Synthesizer
; ====================================================================
; p4 = Master Amplitude (0.0 - 1.0)
; p5 = Fundamental Frequency (Hz)

; p6, p7, p8, p9   = Frequency Ratios for Op1, Op2, Op3, Op4
; p10, p11, p12, p13 = Modulation Index / Amplitude for Op1, Op2, Op3, Op4
; p14 = Pan (0.0 = Left, 0.5 = Center, 1.0 = Right)

instr 1
    iAmp     = p4
    iFreq    = p5
    
    iRat1    = p6
    iRat2    = p7
    iRat3    = p8
    iRat4    = p9
    
    iIdx1    = p10
    iIdx2    = p11
    iIdx3    = p12
    iIdx4    = p13
    
    iPan     = p14

    ; ----------------------------------------------------------------
    ; Envelopes for Operators (Simple EG with Attack, Decay, Sustain, Release)
    ; ----------------------------------------------------------------
    kEnv1 madsr 0.01, 0.2, 0.8, 0.3
    kEnv2 madsr 0.05, 0.3, 0.5, 0.4
    kEnv3 madsr 0.02, 0.1, 0.6, 0.2
    kEnv4 madsr 0.005, 0.15, 0.4, 0.5

    ; Calculate Operator Base Frequencies
    kFreq1 = iFreq * iRat1
    kFreq2 = iFreq * iRat2
    kFreq3 = iFreq * iRat3
    kFreq4 = iFreq * iRat4

    ; Algorithm 3: 3 Modulators into 1 Carrier ( (Op4 + Op3 + Op2) -> Op1 -> Out )
    aMod4 poscil iIdx4 * kFreq4 * kEnv4, kFreq4, giSine
    aMod3 poscil iIdx3 * kFreq3 * kEnv3, kFreq3, giSine
    aMod2 poscil iIdx2 * kFreq2 * kEnv2, kFreq2, giSine    
    aCar1 poscil iAmp * kEnv1, kFreq1 + aMod4 + aMod3 + aMod2, giSine
    aOut  = aCar1

    ; ----------------------------------------------------------------
    ; Stereo Output & Panning
    ; ----------------------------------------------------------------
    aLeft  = aOut * sqrt(1 - iPan)
    aRight = aOut * sqrt(iPan)
    
    outs aLeft, aRight
endin

</CsInstruments>
<CsScore>
t 0 72

i1 0  2.0 0.7 200  0.1  0.5   3.5  7.1  0.2 4.0  2.0   1.2  0.7 
i1 5  3.0 0.7 199  0.5  0.4   3.5  7.1  0.9 4.0  3.0   1.2  0.7 
i1 10 5.0 0.5 200  0.2  0.4   3.5  5.1  0.1 4.0  1.0   1.2  0.7
i1 15 4.0 0.7 300  0.3  0.5   3.5  2.1  0.9 4.0  2.0   1.2  0.7
i1 20 2.0 0.6 220  0.4  0.5   3.5  1.1  0.6 4.0  4.0   1.2  0.7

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
