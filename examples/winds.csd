<CsoundSynthesizer>
<CsOptions>
-odac -d
</CsOptions>
<CsInstruments>
sr = 44100
ksmps = 32
nchnls = 2
0dbfs = 1.0

instr 1 ; Rain Simulator with Wind Gusts and Panning Droplets
    idur = p3
    iamp = p4
    
    ; Global amplitude envelope to prevent clicking
    kenv linseg 0, 0.5, iamp, idur-1.0, iamp, 0.5, 0

    ; WIND GUST MODULATION
    kwind_mod randi 500, 0.15, 0.5
    
    kbase_wash_L = 1000
    kbase_wash_R = 1200
    
    kcutoff_L = kbase_wash_L + kwind_mod
    kcutoff_R = kbase_wash_R + kwind_mod

    ; LAYER 1: Background Wash (Dense Rain)
    apink pinkish kenv * 0.35
    
    arain_wash_L butterlp apink, kcutoff_L
    arain_wash_R butterlp apink, kcutoff_R

    ; LAYER 2: Foreground Drops (Splashes/Impacts)
    kdensity = 350 
    adust dust kenv * 0.6, kdensity
    
    ; Band-pass filter for the droplet character
    adrop_filtered butterbp adust, 2800 + (kwind_mod * 0.4), 900

    ; STEREO PANNING LFO FOR DROPLETS
    ; randi generates a deviation of ±0.5 at 0.25 Hz (a 4-second cycle).
    ; Adding 0.5 centers the range from 0.0 (full left) to 1.0 (full right).
    kpan_mod randi 0.5, 0.25, 0.5
    kpan = kpan_mod + 0.5

    ; pan2 splits a mono signal into stereo channels based on kpan (0 = Left, 1 = Right)
    adropL, adropR pan2 adrop_filtered, kpan

    ; Mix layers and output
    aoutL = arain_wash_L + adropL
    aoutR = arain_wash_R + adropR

    outs aoutL, aoutR
endin
</CsInstruments>
<CsScore>
; p1=instr, p2=start, p3=duration, p4=amplitude
i 1 0 30 0.8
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
