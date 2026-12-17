from engine import render
import sys
def two(x): return x+x
# ---------- 1. Winding Up (Act I): curious music-box waltz ----------
from compose_data import melA1,melB1,progA1,progB1,CH1
T1=dict(seed=7,bpm=84,meter=3,chords=CH1,plan=[
 (dict(pad=.6,lead='mb'),progA1,melA1),
 (dict(acc='waltz',bass=1,bass2=1,tock=1),progA1,melA1),
 (dict(lead='pl',sparkle=[0,1.5],acc='waltz',bass=1),progB1,melB1),
 (dict(lead='pl',sparkle=[.5,1.5,2.5],acc='waltz',bass=1,bass2=1,tock=1),progA1,melA1),
 (dict(mv=.8,acc='waltz',bass=1),progA1,melA1[:12]+[None]*4)])
# ---------- 2. The Thaw (Act II): bright, flowing, hopeful ----------
CH2={'G':[43,47,50,54],'D':[50,54,57,62],'Em':[40,43,47,50],'C':[48,52,55,59],'Am':[45,48,52,55],'Bm':[47,50,54,57]}
pA2=['G','D','Em','C','G','D','C','D']; pA2b=['G','D','Em','C','G','D','C','G']
mA2=[[('B4',1),('D5',1),('G5',1.5),('F#5',.5)],[('F#5',2),('E5',1),('D5',1)],[('E5',1),('G5',1),('B5',1.5),('A5',.5)],[('G5',3),('R',1)],
 [('B4',1),('D5',1),('G5',1),('A5',1)],[('B5',1.5),('A5',.5),('F#5',2)],[('E5',1),('G5',1),('E5',1),('C5',1)],[('D5',3),('R',1)]]
mA2b=mA2[:7]+[[('G5',4)]]
pB2=['Em','C','G','D','Am','Bm','C','D']
mB2=[[('G5',1.5),('F#5',.5),('E5',2)],[('E5',1),('G5',1),('C6',2)],[('B5',1.5),('A5',.5),('G5',2)],[('F#5',2),('A5',2)],
 [('A5',1.5),('G5',.5),('E5',2)],[('F#5',1),('D5',1),('B4',2)],[('C5',1),('E5',1),('G5',1),('E5',1)],[('F#5',3),('R',1)]]
T2=dict(seed=11,bpm=92,meter=4,chords=CH2,wet=.28,plan=[
 (dict(pad=.55,lead='mb',acc='arp'),pA2+pA2b,mA2+mA2b),
 (dict(lead='mb',acc='arp',bass=1,bass2=1,tock=1),pA2+pA2b,mA2+mA2b),
 (dict(lead='pl',acc='arp',bass=1,sparkle=[0,2]),pB2+pB2,mB2+mB2),
 (dict(lead='pl',sparkle=[.5,1.5,2.5,3.5],acc='arp',bass=1,bass2=1,tock=1),pA2+pA2b,mA2+mA2b),
 (dict(mv=.8,acc='arp',bass=1),pA2+pA2b,mA2+[None]*8)])
# ---------- 3. Deep Roots (Act III): wistful, minor, cello ----------
CH3={'Em':[40,43,47,50],'C':[48,52,55,59],'G':[43,47,50,54],'D':[50,54,57,62],'Am':[45,48,52,55],'B':[47,51,54,57]}
pA3=['Em','C','G','D','Em','C','Am','B']; pB3=['C','G','D','Em','Am','Em','B','B']
mA3=[[('B4',1.5),('E5',.5),('G5',1)],[('G5',2),('E5',1)],[('D5',1.5),('B4',.5),('D5',1)],[('F#5',3)],
 [('G5',1.5),('F#5',.5),('E5',1)],[('C5',1),('E5',1),('G5',1)],[('A5',1.5),('G5',.5),('E5',1)],[('D#5',3)]]
mB3=[[('E5',1),('G5',1),('C6',1)],[('B5',2),('G5',1)],[('A5',1.5),('F#5',.5),('D5',1)],[('E5',3)],
 [('C5',1),('E5',1),('A5',1)],[('G5',1.5),('F#5',.5),('E5',1)],[('F#5',1),('D#5',1),('B4',1)],[('B4',3)]]
T3=dict(seed=23,bpm=72,meter=3,chords=CH3,wet=.36,rt=.7,lp=8000,plan=[
 (dict(pad=.6,lead='mb',tick=.035),pA3+pA3,mA3+mA3),
 (dict(lead='bw',oct=-1,acc='waltz',bass=1,tick=.04),pA3+pA3,mA3+mA3),
 (dict(lead='mb',sparkle=[0],acc='waltz',bass=1,tick=.04),pB3+pB3,mB3+mB3),
 (dict(lead='bw',oct=-1,sparkle=[1,2],acc='waltz',bass=1,bass2=1,tock=1,tick=.04),pA3+pA3,mA3+mA3),
 (dict(lead='mb',mv=.75,bass=1,tick=.035),pA3+pA3,mA3+[None]*8)])
# ---------- 4. Beneath (Act IV): Underworks, mysterious clockwork ----------
CH4={'Dm':[50,53,57,62],'C':[48,52,55,60],'Bb':[46,50,53,58],'A':[45,49,52,57],'Gm':[43,46,50,55],'F':[41,45,48,53]}
pA4=['Dm','Dm','C','C','Bb','Bb','A','A']; pB4=['Gm','Dm','F','C','Gm','Bb','A','A']
mA4=[[('A4',1),('D5',1),('F5',2)],[('E5',1),('D5',1),('A4',2)],[('G4',1),('C5',1),('E5',2)],[('D5',1),('C5',1),('G4',2)],
 [('F4',1),('Bb4',1),('D5',2)],[('F5',1.5),('E5',.5),('D5',2)],[('C#5',2),('E5',2)],[('A4',4)]]
mB4=[[('D5',2),('G5',2)],[('F5',2),('A5',1),('F5',1)],[('A5',2),('C6',1),('A5',1)],[('G5',4)],
 [('Bb5',1.5),('A5',.5),('G5',2)],[('F5',1.5),('E5',.5),('D5',2)],[('E5',2),('C#5',2)],[('A4',2),('R',2)]]
T4=dict(seed=31,bpm=76,meter=4,chords=CH4,drone=38,tockf=150,wet=.4,rt=.8,lp=7000,padbright=.6,plan=[
 (dict(pad=.5,drone=1,acc='ostinato',tick=.06,steam=1),pA4+pA4,[None]*8+mA4),
 (dict(lead='mb',acc='ostinato',bass=1,tock=1,tick=.06,steam=1),pA4+pA4,mA4+mA4),
 (dict(lead='bw',oct=-1,acc='ostinato',bass=1,drone=1,tick=.05),pB4+pB4,mB4+mB4),
 (dict(lead='mb',sparkle=[1,3],acc='ostinato',bass=1,bass2=1,tock=1,tick=.06,steam=1),pA4+pA4,mA4+mA4),
 (dict(pad=.5,drone=1,acc='ostinato',tick=.06,mv=.7,lead='mb'),pA4+pA4,mA4+[None]*8)])
# ---------- 5. Heartwood (Act V): tender, snowfall, resolution ----------
CH5={'F':[41,45,48,52],'Am':[45,48,52,55],'Bb':[46,50,53,57],'C':[48,52,55,58],'Dm':[50,53,57,60],'Gm':[43,46,50,53],'Csus':[48,53,55,60]}
pA5=['F','Am','Bb','C','Dm','Bb','Gm','Csus']; pB5=['Bb','C','Am','Dm','Gm','C','F','F']
mA5=[[('C5',1),('F5',1),('A5',1)],[('G5',1.5),('E5',.5),('C5',1)],[('D5',1),('F5',1),('Bb5',1)],[('A5',2),('G5',1)],
 [('F5',1.5),('E5',.5),('D5',1)],[('D5',1),('F5',1),('D5',1)],[('Bb4',1),('D5',1),('G5',1)],[('F5',2),('E5',1)]]
mB5=[[('F5',1),('Bb5',1),('D6',1)],[('C6',2),('Bb5',1)],[('A5',1.5),('G5',.5),('E5',1)],[('F5',3)],
 [('G5',1),('Bb5',1),('D6',1)],[('C6',1.5),('Bb5',.5),('G5',1)],[('A5',3)],[('F5',2),('R',1)]]
T5=dict(seed=41,bpm=66,meter=3,chords=CH5,wet=.4,rt=.75,lp=8500,plan=[
 (dict(pad=.6,lead='mb',tick=.03),pA5+pA5,mA5+mA5),
 (dict(lead='mb',acc='waltz',bass=1,tick=.035,sparkle=[2]),pA5+pA5,mA5+mA5),
 (dict(lead='bw',acc='waltz',bass=1,bass2=1,tick=.035,sparkle=[0,1.5]),pB5+pB5,mB5+mB5),
 (dict(lead='mb',acc='waltz',bass=1,bass2=1,tock=1,tick=.035,sparkle=[.5,1.5,2.5]),pA5+pA5,mA5+mA5),
 (dict(lead='mb',mv=.75,bass=1,tick=.03),pA5+pA5,mA5+[None]*8)])
ALL={'act1-winding-up':T1,'act2-the-thaw':T2,'act3-deep-roots':T3,'act4-beneath':T4,'act5-heartwood':T5}
for k in (sys.argv[1:] or ALL): render(ALL[k],'out/'+k)
