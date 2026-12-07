<CsoundSynthesizer>
<CsOptions>
-odac  -m128
</CsOptions>
<CsInstruments>

sr = 44100
ksmps = 32
nchnls = 2
0dbfs = 0.5
seed    120

gisine  ftgen   0,0,4096,10,1
gaRvbSend init 0 

instr Ghosts

 kC randomi rnd(10000), rnd(10000), 1, 2, 4
 kR randomi 1, 2, 2, 3
 kI randomi 1, 5, randomi:k(3,1,1,3), 3

 //transform
 kM = kC / kR
 kD = kI * kM

 //apply to standard model
 aModulator poscil kD, kM
 aCarrier poscil ampdb(port:k(kI*5-42,.1)), kC + aModulator + rnd(1000)
 aOut linen aCarrier, .1, p3 + rnd(100), p3/10
 out aOut, aOut
 iRvbSendAmt  =         0.8               ; reverb send amount (0 - 1)
;add some of the audio from this instrument to the global reverb send variable
gaRvbSend    =         gaRvbSend + (aOut * iRvbSendAmt)

endin

instr DemonStrings ; wgbow instrument
kamp     =        0.2
kfreq    =        p4 - rnd(200)
ipres1   =        p5
ipres2   =        p6 
; kpres (bow pressure) defined using a random spline
kpres    rspline  p5,p6,0.5,2
krat     =        0.5 + rnd(1000)
kvibf    =        0.5
kvibamp  =        0.5
iminfreq =        10
; call the wgbow opcode
aSigL    wgbow    kamp,kfreq,kpres,krat,kvibf,kvibamp,gisine,iminfreq
; modulating delay time
kdel     rspline  0.01,0.1,0.1,0.5
; bow pressure parameter delayed by a varying time in the right channel
kpres    vdel_k   kpres,kdel,0.2,2
aSigR    wgbow    kamp,kfreq,kpres,krat,kvibf,kvibamp,gisine,iminfreq
         outs     aSigL,aSigR
; send some audio to the reverb
gaSendL  =        gaRvbSend + aSigL/3
gaSendR  =        gaRvbSend + aSigR/3
 endin

instr ReverbEffect ; reverb - always on
kroomsize    init      0.8            ; room size (range 0 to 1)
kHFDamp      init      0.3         ; high freq. damping (range 0 to 1)
; create reverberated version of input signal (note stereo input and output)
aRvbL,aRvbR  freeverb  gaRvbSend, gaRvbSend,kroomsize,kHFDamp
             outs      aRvbL, aRvbR ; send audio to outputs
             clear     gaRvbSend    ; clear global audio variable
endin

instr Screams 
idur       =          p3 
iamp       =          p4 
ifrq1      =          p5 
ifrq2      =          p6 
indx1      =          p7 
indx2      =          p8 
kenv       linen      iamp, 0.05, idur, 0.2 
a1, a2     crossfm    ifrq1, ifrq2, indx1, indx2, 1, 1, 1 
outs       a1*kenv, a2*kenv 
endin

instr Horror
kx         init       0.0 
kdx        init       0.1 
kdur       init       p4 
kamp       init       p5 
kndx       init       0 
kmax       init       p6 
kfq1       init       440.0 
kfq2       init       557.0 
knx1       init       3.5 
knx2       init       4.8 
           event      "i", 1, kx, kdur, kamp, kfq1, kfq2, knx1, knx2 
kx         =          kx + kdx 
knx1       =          knx1 - 0.025 
knx2       =          knx2 - 0.075 
kndx       =          kndx + 1 
if (kndx <= kmax) kgoto nextone
           turnoff 
nextone: 
          endin
          
</CsInstruments>
<CsScore>
//changing the ratio at constant index=3
//let some nonsense happen
f 1 0 16384 10 1 0

t 0 20

i "DemonStrings"  0 180 7 0.01 0.1
i "DemonStrings"  0 180 8 0.03 0.1
i "DemonStrings"  0 180 2 0.03 0.09
i "DemonStrings"  0 180 5 0.08 0.9
i "DemonStrings"  0 180 7 0.9 0.9
i "DemonStrings"  0 180 2 0.04 0.1
i "DemonStrings"  0 180 3 0.05 0.11
i "Ghosts" 0 100
i "Ghosts" 320 100
i "Ghosts" 310 100
i "Ghosts" 310 100
i "Ghosts" 410 70

i "Screams" 15.1 1.5 0.1 440 557 -0.25 -6.45 0.05 1.2
i "Horror" 0 100 0.67 0.16 150
i "ReverbEffect" 0 480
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
