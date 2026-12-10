<CsoundSynthesizer>
<CsOptions>
-odac -d
</CsOptions>
<CsInstruments>
sr = 44100
ksmps = 32
nchnls = 2
0dbfs = 1.0

instr 1 ; Rain Simulator with Wind Gusts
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
endin
</CsInstruments>
<CsScore>
; p1=instr, p2=start, p3=duration, p4=amplitude
i 1 0 30 2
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
