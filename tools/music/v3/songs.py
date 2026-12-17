from mb2 import render, nm
import sys
def C(*n): return [nm(x) for x in n]
def build(A_open,A_close,B,chA,chA_close,chB):
    bars=[]
    # S1: melody + bass   S2: + arpeggio   S3: B with arp + counter   S4: A with arp + octave doubling
    for fl,(mel,chs) in [({},(A_open+A_close,chA+chA_close)),({'arp':'q'},(A_open+A_close,chA+chA_close)),
                          ({'arp':'8','counter':1},(B+B,chB+chB)),({'arp':'8','dbl':1},(A_open+A_close,chA+chA_close))]:
        for m,c in zip(mel,chs): bars.append((c,m,fl))
    return bars
# ---- chords (bass register, root first) ----
D=C('D3','F#3','A3'); G=C('G2','B2','D3'); A=C('A2','C#3','E3'); Bm=C('B2','D3','F#3'); Em=C('E2','G2','B2')
FSm=C('F#2','A2','C#3'); Cc=C('C3','E3','G3'); Am=C('A2','C3','E3'); B7=C('B2','D#3','F#3'); D7=C('D3','F#3','C4')
Dm=C('D3','F3','A3'); Bb=C('A#2','D3','F3'); Ff=C('F2','A2','C3'); Gm=C('G2','A#2','D3'); Am5=C('A2','C#3','E3'); C7=C('C3','E3','A#3')
# 1. Winding Up: lilting waltz, D major, 100 BPM
A1=[[('A4',1),('D5',1),('F#5',1)],[('A5',2),('F#5',1)],[('G5',1),('F#5',1),('E5',1)],[('F#5',2),('D5',1)],
    [('A4',1),('D5',1),('F#5',1)],[('B5',2),('A5',1)],[('G5',1),('E5',1),('C#5',1)],[('E5',3)]]
A1c=A1[:7]+[[('D5',3)]]
B1=[[('B4',1),('D5',1),('F#5',1)],[('B5',2),('A5',1)],[('G5',1),('F#5',1),('E5',1)],[('E5',2),('C#5',1)],
    [('C#5',1),('F#5',1),('A5',1)],[('B5',2),('F#5',1)],[('E5',1),('G5',1),('B5',1)],[('A5',2),('C#5',1)]]
T1=dict(seed=3,bpm=100,meter=3,bars=build(A1,A1c,B1,[D,D,G,D,D,G,A,A],[D,D,G,D,D,G,A,D],[Bm,Bm,G,A,FSm,Bm,Em,A]))
# 2. The Thaw: bright and bouncy, G major 4/4, 108 BPM
A2=[[('D5',.5),('G5',.5),('B5',1),('A5',1),('G5',1)],[('F#5',.5),('G5',.5),('A5',2),('R',1)],[('E5',.5),('G5',.5),('B5',1),('A5',1),('G5',1)],[('E5',3),('R',1)],
    [('D5',.5),('G5',.5),('B5',1),('A5',1),('G5',1)],[('F#5',.5),('A5',.5),('D6',2),('C6',1)],[('B5',1),('A5',1),('G5',1),('E5',1)],[('F#5',2),('A5',2)]]
A2c=A2[:7]+[[('G5',3),('R',1)]]
B2=[[('E5',1),('G5',.5),('C6',1.5),('B5',1)],[('B5',1),('A5',.5),('G5',1.5),('D5',1)],[('C6',1),('B5',.5),('A5',1.5),('E5',1)],[('F#5',2),('A5',2)],
    [('E5',1),('G5',.5),('C6',1.5),('B5',1)],[('D6',1),('B5',.5),('G5',1.5),('B5',1)],[('A5',1),('G5',1),('F#5',1),('E5',1)],[('D5',2),('F#5',1),('A5',1)]]
T2=dict(seed=5,bpm=108,meter=4,bars=build(A2,A2c,B2,[G,D,Em,Cc,G,D7,Cc,D],[G,D,Em,Cc,G,D7,Cc,G],[Cc,G,Am,D,Cc,Bm,Am,D]))
# 3. Deep Roots: wistful waltz, E minor, 84 BPM
A3=[[('E5',1),('B5',1.5),('A5',.5)],[('G5',2),('E5',1)],[('F#5',1),('A5',1.5),('G5',.5)],[('F#5',3)],
    [('E5',1),('B5',1.5),('A5',.5)],[('G5',1),('C6',1.5),('B5',.5)],[('A5',1),('G5',1),('F#5',1)],[('D#5',3)]]
A3c=A3[:7]+[[('E5',3)]]
B3=[[('G5',1),('E5',1),('G5',1)],[('B5',2),('D6',1)],[('A5',1),('F#5',1),('A5',1)],[('G5',3)],
    [('C6',1),('A5',1),('E5',1)],[('B5',1.5),('G5',.5),('E5',1)],[('F#5',1),('A5',1),('D#5',1)],[('B4',3)]]
T3=dict(seed=9,bpm=84,meter=3,bars=build(A3,A3c,B3,[Em,Cc,D,Bm,Em,Cc,Am,B7],[Em,Cc,D,Bm,Em,Cc,Am,Em],[Cc,G,D,Em,Am,Em,B7,B7]))
# 4. Beneath: low and mysterious, D minor 4/4, 88 BPM, an octave down
A4=[[('D5',.5),('F5',.5),('A5',1),('G5',.5),('F5',.5),('E5',1)],[('F5',2),('D5',2)],[('C5',.5),('E5',.5),('G5',1),('F5',.5),('E5',.5),('D5',1)],[('C#5',2),('A4',2)],
    [('D5',.5),('F5',.5),('A5',1),('G5',.5),('F5',.5),('E5',1)],[('F5',1),('A#5',1),('A5',1),('G5',1)],[('G5',.5),('F5',.5),('E5',1),('D5',1),('A#4',1)],[('A4',2),('C#5',1),('E5',1)]]
A4c=A4[:7]+[[('D5',3),('R',1)]]
B4=[[('A5',1),('C6',1),('A5',1),('F5',1)],[('G5',2),('E5',2)],[('F5',1),('A5',1),('D6',1),('A5',1)],[('E5',4)],
    [('D5',1),('F5',1),('A#5',1),('A5',1)],[('A5',1),('G5',1),('F5',1),('C5',1)],[('A#4',1),('D5',1),('G5',1),('F5',1)],[('E5',2),('C#5',2)]]
lo=lambda ch:[x for x in ch]
T4=dict(seed=13,bpm=88,meter=4,oct=-1,wet=0.3,bars=build(A4,A4c,B4,[Dm,Bb,Cc,Am5,Dm,Bb,Gm,Am5],[Dm,Bb,Cc,Am5,Dm,Bb,Gm,Dm],[Ff,Cc,Dm,Am5,Bb,Ff,Gm,Am5]))
# bass an octave lower too for Beneath
T4['bars']=[([n-12 for n in c],m,f) for c,m,f in T4['bars']]
# 5. Heartwood: tender, F major waltz, 76 BPM
A5=[[('A4',1),('C5',1),('F5',1)],[('E5',2),('C5',1)],[('D5',1),('F5',1),('A#5',1)],[('A5',2),('G5',1)],
    [('A5',1),('C6',1.5),('A5',.5)],[('F5',2),('D5',1)],[('G5',1),('A#5',1),('A5',1)],[('G5',3)]]
A5c=A5[:7]+[[('F5',3)]]
B5=[[('D6',1.5),('C6',.5),('A#5',1)],[('A5',2),('F5',1)],[('A#5',1.5),('A5',.5),('G5',1)],[('E5',3)],
    [('F5',1),('A5',1),('D6',1)],[('D6',1.5),('C6',.5),('A#5',1)],[('G5',1),('A5',1),('A#5',1)],[('C6',2),('E5',1)]]
T5=dict(seed=17,bpm=76,meter=3,wet=0.28,bars=build(A5,A5c,B5,[Ff,Am,Bb,Cc,Ff,Dm,Gm,C7],[Ff,Am,Bb,Cc,Ff,Dm,Gm,Ff],[Bb,Ff,Gm,Cc,Dm,Bb,Gm,C7]))
ALL={'act1-winding-up':T1,'act2-the-thaw':T2,'act3-deep-roots':T3,'act4-beneath':T4,'act5-heartwood':T5}
for k in (sys.argv[1:] or ALL): render(ALL[k],'out/'+k)
