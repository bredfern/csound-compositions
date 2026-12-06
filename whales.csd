<CsoundSynthesizer>
<CsOptions>
-odac
</CsOptions>
<CsInstruments>

; Global Settings
sr = 44100
ksmps = 32
nchnls = 2
0dbfs = 1.0

; Global variables for the reverb send
gaRevL init 0
gaRevR init 0

instr 1 ; Whale Call Synthesis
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
    ; Main body of the sound (Sine wave)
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
    outs aL, aR
    gaRevL = gaRevL + (aL * 0.7)
    gaRevR = gaRevR + (aR * 0.7)
endin

instr 99 ; The Ocean (Massive Reverb)
    ; reverbsc creates a dense, high-quality reverberation
    aRevL, aRevR reverbsc gaRevL, gaRevR, 0.96, 7000
    outs aRevL, aRevR
    
    ; Clear global variables for the next control pass
    gaRevL = 0
    gaRevR = 0
endin

</CsInstruments>
<CsScore>
; Turn on the global reverb instrument for the duration of the piece (30 seconds)
i 99 0 30

; Play a sequence of Whale Calls
; p1=instr | p2=start | p3=dur | p4=amp | p5=startFreq | p6=endFreq
i 1   0.0   6.0   0.6   400   200   ; Deep, long descending moan
i 1   7.5   4.5   0.5   350   150   ; Lower secondary moan
i 1   13.0  3.0   0.4   600   450   ; Higher pitched cry
i 1   17.0  7.0   0.7   280   100   ; Very deep, rumbling groan
i 1   25.0  4.0   0.5   450   250   ; Fading call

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
