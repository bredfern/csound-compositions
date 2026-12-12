<CsoundSynthesizer>
<CsOptions>
-o dac -m0d
</CsOptions>

<CsInstruments>

sr = 44100
ksmps = 32
nchnls = 2
0dbfs = 1

; Sine table for low bass and pad
giSine ftgen 1, 0, 16384, 10, 1
gisine  ftgen   0,0,4096,10,1

gaSend init 0

instr Drums
  itype = p4 ; 1 = Kick, 2 = Snare, 3 = Hi-Hat
  
  if itype == 1 then
    ; Kick (Fixed: expon)
    kEnv expon 1.0, 0.2, 0.001
    kPitch line 150, 0.5, 45
    aKick oscili kEnv * 0.8, kPitch, giSine
    out aKick, aKick
    gaSend   =        gaSend + aKick

  elseif itype == 2 then
    ; Snare (Fixed: expon)
    kEnv expon 1.0, 0.18, 0.001
    aNoise rand kEnv * 0.3
    aBody oscili kEnv * 0.4, 180, giSine
    aSnare = aNoise + aBody
    out aSnare, aSnare
    gaSend   =        gaSend + aSnare

  elseif itype == 3 then
    ; Hi-Hat (Fixed: expon)
    kEnv expon 1.0, 0.05, 0.001
    aHat rand kEnv * 0.2
    aHatFilter butterhp aHat, 7000
    out aHatFilter, aHatFilter
    gaSend   =        gaSend + aHatFilter
  endif
endin

instr Bow ; wgbow instrument
kamp     =        0.16
kfreq    =        p4 + rnd(200)
kpres    =        rnd(0.9)
krat     rspline  0.006,0.988,0.1,0.4
kvibf    =        rnd(1000) + 0.1
kvibamp  =        0.01
iminfreq =        100
aSig     wgbow    kamp,kfreq,kpres,krat,kvibf,kvibamp,gisine,iminfreq
aSig     butlp     aSig,rnd(2000) + 1
aSig     pareq    aSig,80,6,0.707
         out     aSig,aSig
gaSend   =        gaSend + aSig
 endin

instr Reverb ; reverb
aRvbL,aRvbR reverbsc gaSend,gaSend, 0.8, 9000
out     aRvbL,aRvbR
clear    gaSend
endin

</CsInstruments>

<CsScore>

r 100
t 0 138
; ===================================================================
; DRUM PATTERN (4 Bars Loop)
; p4 values: 1=Kick, 2=Snare, 3=Hi-Hat
; ===================================================================
; Bar 1
i "Drums" 0.0  0.2 1
i "Drums" 0.0  0.1 3
i "Drums" 0.5  0.1 3
i "Drums" 1.0  0.2 2
i "Drums" 1.0  0.5 3
i "Drums" 1.5  0.1 3
i "Drums" 1.6  0.1 2
i "Drums" 1.7  0.1 3
i "Drums" 1.8  0.1 3

i "Drums" 2.0  0.2 1
i "Drums" 2.0  0.1 2
i "Drums" 2.5  0.1 3
i "Drums" 3.0  0.2 2
i "Drums" 3.0  0.5 3
i "Drums" 3.5  0.1 3
i "Drums" 3.6  0.1 3
i "Drums" 3.7  0.1 3
i "Drums" 3.8  0.1 3

i "Drums" 4.0  0.2 1
i "Drums" 4.0  0.1 2
i "Drums" 4.5  0.1 1
i "Drums" 5.0  0.2 2
i "Drums" 5.0  0.5 2
i "Drums" 5.5  0.1 2
i "Drums" 5.6  0.1 3
i "Drums" 5.7  0.1 3
i "Drums" 5.8  0.1 3

i "Drums" 6.0  0.2 1
i "Drums" 6.0  0.1 3
i "Drums" 7.5  0.1 3
i "Drums" 7.0  0.2 2
i "Drums" 8.0  0.5 3
i "Drums" 8.5  0.1 3
i "Drums" 8.6  0.1 3
i "Drums" 8.7  0.1 3
i "Drums" 8.8  0.1 3

i "Drums" 9.0  0.2 1
i "Drums" 9.0  0.1 2
i "Drums" 9.5  0.1 3
i "Drums" 10.0  0.2 3
i "Drums" 10.0  0.5 2
i "Drums" 10.5  0.1 3
i "Drums" 10.6  0.1 3
i "Drums" 10.7  0.1 3
i "Drums" 10.8  0.1 3

i "Drums" 10.0  0.2 1
i "Drums" 10.0  0.1 3
i "Drums" 10.5  0.1 3
i "Drums" 12.0  0.2 2
i "Drums" 12.0  0.5 3
i "Drums" 12.5  0.1 3
i "Drums" 12.6  0.1 3
i "Drums" 12.7  0.1 3
i "Drums" 12.8  0.1 3

i "Bow"  0 4  120
i "Bow"  0 5  160
i "Bow"  5 6  140
i "Bow"  6 4  224
i "Bow"  6 6  120
i "Bow"  6 7  240

i "Reverb" 0 12.8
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
