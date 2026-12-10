<CsoundSynthesizer>
<CsOptions>
; Select audio/midi flags here according to platform
-odac     ;;;realtime audio out
;-iadc    ;;;uncomment -iadc if realtime audio input is needed too
; For Non-realtime ouput leave only the line below:
; -o fmbell.wav -W ;;; for file output any platform
</CsOptions>
<CsInstruments>

sr = 44100
ksmps = 32  
nchnls = 2
0dbfs  = 1

instr 1

kamp = 0.1
kfreq = rnd(840) 
kc1 = p5 * rnd(0.9)
kc2 = p6 * rnd(0.9)
kvdepth = 0.005
kvrate = 6

asig fmbell kamp, kfreq, kc1, kc2, kvdepth, kvrate
     outs asig, asig
endin

instr 2

kamp = 0.1 
kfreq = rnd(240)
kc1 = p5
kc2 = p6
kvdepth = 0.005
kvrate = 1

asig fmbell kamp, kfreq, kc1, kc2, kvdepth, kvrate, 1, 1, 1, 1, 1, p7
     outs asig, asig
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

    outs aoutL, aoutR
endin
</CsInstruments>
<CsScore>
r 100

t 0  60
; sine wave.
f 1 0 32768 10 1

i 1 0 3 .2  5 5 
i 1 + 4 .3 .5 1

s
i 2 0 12 .2  5 5 16
i 2 + 12 .3 .5 1 12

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
