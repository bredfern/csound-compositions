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
    
    kenv linseg 0, 0.5, iamp, idur-1.0, iamp, 0.5, 0

    kwind_mod randi 500, 0.15, 0.5
    
    kbase_wash_L = 1000
    kbase_wash_R = 1200
    
    kcutoff_L = kbase_wash_L + kwind_mod
    kcutoff_R = kbase_wash_R + kwind_mod

    apink pinkish kenv * 0.35
    
    arain_wash_L butterlp apink, kcutoff_L
    arain_wash_R butterlp apink, kcutoff_R

    kdensity = 350 
    adust dust kenv * 0.6, kdensity
    
    adrop_filtered butterbp adust, 2800 + (kwind_mod * 0.4), 900

    kpan_mod randi 0.5, 0.25, 0.5
    kpan = kpan_mod + 0.5

    adropL, adropR pan2 adrop_filtered, kpan

    ; Output individual rain signals to global channels or mix directly
    amixL = arain_wash_L + adropL
    amixR = arain_wash_R + adropR

    ; Send rain mix to global variables for master processing
    chnmix amixL, "raindrop_L"
    chnmix amixR, "raindrop_R"
endin

instr 2 ; Deep Thunder Rumble
    idur = p3
    iamp = p4

    kenv expseg iamp, 0.05, iamp, idur - 0.05, 0.001
    anoise noise kenv, 0

    kcut_L linseg 160, idur * 0.4, 90, idur * 0.6, 55
    kcut_R linseg 140, idur * 0.4, 80, idur * 0.6, 50

    athunder_L butterlp anoise, kcut_L
    athunder_R butterlp anoise, kcut_R

    ; Send thunder to global mixing bus
    chnmix athunder_L * 0.9, "thunder_L"
    chnmix athunder_R * 0.9, "thunder_R"
endin

instr 3 ; Master Storm & Valley Reverb Processor
    ; Read mixed signals from instruments 1 and 2
    ainL chnget "raindrop_L"
    ainR chnget "raindrop_R"
    
    ainL chnget "thunder_L" ; accumulate thunder
    ainR chnget "thunder_R"

    ; Clear channels for next k-cycle
    chnclear "raindrop_L"
    chnclear "raindrop_R"
    chnclear "thunder_L"
    chnclear "thunder_R"

    ; REVERBSC PARAMETERS FOR MOUNTAIN VALLEY
    ; kfeedback: 0.88 creates a very long, expansive decay time
    ; kcutoff: 8000 Hz high-frequency absorption mimics open-air atmospheric dampening
    kfeedback = 0.88
    kcutoff = 8000

    arevL, arevR reverbsc ainL, ainR, kfeedback, kcutoff

    ; Wet/Dry Mix (35% wet reverb blended with direct audio for spatial depth)
    kwet = 0.35
    kdry = 0.85

    aoutL = (ainL * kdry) + (arevL * kwet)
    aoutR = (ainR * kdry) + (arevR * kwet)

    outs aoutL, aoutR
endin

</CsInstruments>
<CsScore>
; Master reverb bus runs for the entire duration (36 seconds)
i 3 0 36 1.0

; Rain instrument
i 1 0 35 0.8

; Rolling thunder strikes
i 2 6  7  0.85
i 2 17 9  0.95
i 2 28 6  0.7
</CsScore>
</CsoundSynthesizer>