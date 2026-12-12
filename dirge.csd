<CsoundSynthesizer>
<CsOptions>
-odac
</CsOptions>
<CsInstruments>
sr      =       44100
ksmps   =       32
nchnls  =       2
0dbfs   =       1
        seed    0

gisine  ftgen   0,0,4096,10,1

gaSend init 0

 instr 1 ; wgbow instrument
kamp     =        0.1
kfreq    =        p4 + rnd(100)
kpres    =        0.2
krat     rspline  0.006,0.988,0.1,0.4
kvibf    =        4.5
kvibamp  =        0
iminfreq =        20
aSig     wgbow    kamp,kfreq,kpres,krat,kvibf,kvibamp,gisine,iminfreq
aSig     butlp     aSig,2000
aSig     pareq    aSig,80,6,0.707
         out      aSig,aSig
gaSend   =        gaSend + aSig/3
 endin

 instr 2 ; reverb
aRvbL,aRvbR reverbsc gaSend,gaSend,0.99,8000
            out     aRvbL,aRvbR
            clear    gaSend
 endin

instr 3 ; Rain Simulator with Wind Gusts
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

    out aoutL, aoutR
    gaSend   =        gaSend + aoutL/3 + aoutR/3
endin

</CsInstruments>
<CsScore>
; instr. 1 (wgbow instrument)
;  p4 = pitch (hertz)
; wgbow instrument
i 1  20 280  20
i 1  20 280  40
i 1  20 280  80
i 1  20 280  160
i 1  20 280  320
i 1  20 280  640
i 1  20 280  1280
i 1  20 280  2460

; reverb instrument
i 2 0 480

i 3 0 30 0.25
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
