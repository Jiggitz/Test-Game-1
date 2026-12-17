import numpy as np, scipy.signal as sg, subprocess, wave
SR=44100
N={'C':0,'C#':1,'Db':1,'D':2,'D#':3,'Eb':3,'E':4,'F':5,'F#':6,'Gb':6,'G':7,'G#':8,'Ab':8,'A':9,'A#':10,'Bb':10,'B':11}
def nm(s): return 12*(int(s[-1])+1)+N[s[:-1]]
def m2f(m): return 440*2**((m-69)/12)
def env(n,a,d):
    t=np.arange(n)/SR; e=np.exp(-t/d); ai=int(a*SR)
    if ai>0: e[:ai]*=np.linspace(0,1,ai)
    return e
class R:
    def __init__(s,seed): s.r=np.random.default_rng(seed)
def musicbox(rng,f,dur,v):
    n=int((dur+2.5)*SR); t=np.arange(n)/SR; s=np.zeros(n)
    for r,amp,dec in [(1,1,1.4),(2.0,0.18,0.6),(3.9,0.10,0.25),(5.4,0.04,0.12)]:
        if f*r<12000: s+=amp*np.sin(2*np.pi*f*r*t+rng.uniform(0,6))*np.exp(-t/dec)
    return v*s*env(n,0.004,10)
def pluck(rng,f,dur,v,bright=0.45,decay=1.2):
    n=int((dur+1.6)*SR); L=max(2,int(SR/f)); b=sg.lfilter([bright],[1,-(1-bright)],rng.uniform(-1,1,L))
    out=np.zeros(n); idx=0
    for i in range(n):
        x=b[idx]; b[idx]=0.996*0.5*(x+b[(idx+1)%L]); out[i]=x; idx=(idx+1)%L
    out=sg.lfilter(*sg.butter(2,3200/(SR/2)),out); return v*out*env(n,0.002,decay)
def bowed(rng,f,dur,v):
    n=int((dur+0.8)*SR); t=np.arange(n)/SR; vib=1+0.004*np.sin(2*np.pi*5.2*t)*np.clip(t/0.4,0,1)
    ph=2*np.pi*f*np.cumsum(vib)/SR; s=sum(a*np.sin(h*ph) for h,a in [(1,1),(2,.5),(3,.33),(4,.2),(5,.12),(6,.07)])
    s=sg.lfilter(*sg.butter(2,1800/(SR/2)),s)
    a=int(0.25*SR); r=int(0.6*SR); e=np.ones(n); e[:a]=np.linspace(0,1,a); e[-r:]*=np.linspace(1,0,r)
    return v*s*e*0.5
def pad(rng,notes,dur,v,bright=1.0):
    n=int((dur+1.5)*SR); t=np.arange(n)/SR; s=np.zeros(n)
    for m in notes:
        for det in (-0.12,0.12):
            ff=m2f(m+12)*2**(det/12)
            for h,a in [(1,1),(2,0.35*bright),(3,0.15*bright),(4,0.06*bright)]:
                s+=a*np.sin(2*np.pi*ff*h*t+rng.uniform(0,6))
    a=int(1.0*SR); r=int(1.5*SR); e=np.ones(n); e[:a]=np.linspace(0,1,a)**2; e[-r:]=np.linspace(1,0,r)**2
    return v*s*e*(1+0.08*np.sin(2*np.pi*0.2*t))/len(notes)/2
def bass(rng,f,dur,v):
    n=int((dur+0.4)*SR); t=np.arange(n)/SR
    return v*(np.sin(2*np.pi*f*t)+0.25*np.sin(4*np.pi*f*t)+0.08*np.sin(6*np.pi*f*t))*env(n,0.01,dur*0.9+0.2)
def tick(rng,v,tone):
    n=int(0.06*SR); s=rng.uniform(-1,1,n)*np.exp(-np.arange(n)/SR/0.006)
    return v*sg.lfilter(*sg.butter(2,[tone*0.8/(SR/2),tone*1.2/(SR/2)],'band'),s)
def tock(rng,v,f=190):
    n=int(0.15*SR); t=np.arange(n)/SR; return v*np.sin(2*np.pi*f*t*np.exp(-t*3))*np.exp(-t/0.03)
def steam(rng,dur,v):
    n=int(dur*SR); s=rng.normal(0,1,n); s=sg.lfilter(*sg.butter(2,[700/(SR/2),2500/(SR/2)],'band'),s)
    e=np.sin(np.linspace(0,np.pi,n))**2; return v*s*e

def render(spec,out):
    rng=np.random.default_rng(spec.get('seed',1))
    BEAT=60/spec['bpm']; M=spec['meter']; BAR=M*BEAT
    plan=spec['plan']  # list of (section_flags, prog, melody)
    nb=sum(len(p[1]) for p in plan); total=int(nb*BAR*SR)
    keys=['mb','pl','pad','bass','perc','cm','bw','fx']; tr={k:np.zeros(total+SR*5) for k in keys}
    def add(k,sig,t):
        i=max(0,int((t+rng.normal(0,0.006))*SR)); seg=tr[k][i:i+len(sig)]; seg+=sig[:len(seg)]
    CH=spec['chords']; bar=0
    for flags,prog,mel in plan:
        for b,name in enumerate(prog):
            t0=bar*BAR; ch=CH[name]
            add('pad',pad(rng,ch,BAR,flags.get('pad',0.5),spec.get('padbright',1.0)),t0)
            # melody
            if mel is not None and mel[b] is not None:
                bt=0
                for (p,d) in mel[b]:
                    if p!='R':
                        f=m2f(nm(p)+flags.get('oct',0)*12); v=rng.uniform(0.85,1)
                        lead=flags.get('lead','mb')
                        if lead=='mb': add('mb',musicbox(rng,f,d*BEAT,0.30*v*flags.get('mv',1)),t0+bt*BEAT)
                        elif lead=='pl': add('pl',pluck(rng,f,d*BEAT,0.39*v*flags.get('mv',1)),t0+bt*BEAT)
                        elif lead=='bw': add('bw',bowed(rng,f,d*BEAT,0.30*v*flags.get('mv',1)),t0+bt*BEAT)
                    bt+=d
            if flags.get('sparkle'):
                for k,bb in enumerate(flags['sparkle']):
                    add('cm',musicbox(rng,m2f(ch[(k+b)%len(ch)]+24),0.5*BEAT,0.12),t0+bb*BEAT)
            acc=flags.get('acc')
            if acc=='waltz':
                for beat in range(1,M):
                    for m in ch[1:3]: add('pl',pluck(rng,m2f(m+12),0.8*BEAT,0.09,0.3),t0+beat*BEAT)
            elif acc=='arp':
                seq=[ch[0]+12,ch[1]+12,ch[2]+12,ch[3]+12 if len(ch)>3 else ch[0]+24,ch[2]+12,ch[1]+12]
                for k in range(M*2): add('pl',pluck(rng,m2f(seq[k%len(seq)]),0.5*BEAT,0.075,0.32),t0+k*BEAT/2)
            elif acc=='ostinato':
                pat=[0,2,1,2]
                for k in range(M*2): add('pl',pluck(rng,m2f(ch[pat[k%4]]),0.5*BEAT,0.08,0.28,0.6),t0+k*BEAT/2)
            if flags.get('bass'):
                r=ch[0]; r=r-12 if r>=45 else r
                add('bass',bass(rng,m2f(r),1.6*BEAT if M==3 else 2.5*BEAT,0.32),t0)
                if flags.get('bass2'): add('bass',bass(rng,m2f(ch[2]-24),0.8*BEAT,0.18),t0+(M-1)*BEAT if M==3 else t0+2*BEAT)
            if flags.get('drone'):
                add('bw',bowed(rng,m2f(spec['drone']),BAR,0.18),t0)
            tv=flags.get('tick',0.05)
            for beat in range(M):
                add('perc',tick(rng,tv*(1.3 if beat==0 else 1),1800 if beat==0 else 2600),t0+beat*BEAT)
            if flags.get('tock'): add('perc',tock(rng,0.10,spec.get('tockf',190)),t0)
            if flags.get('steam') and b%4==3: add('fx',steam(rng,BAR*0.9,0.05),t0)
            bar+=1
    for k in tr:
        x=tr[k]; tail=x[total:]; x=x[:total].copy(); x[:len(tail)]+=tail; tr[k]=x
    gains={'mb':1.0,'pl':0.9,'pad':0.55,'bass':0.8,'perc':0.6,'cm':0.8,'bw':0.9,'fx':0.5}
    pans={'mb':0.15,'pl':-0.2,'pad':0,'bass':0,'perc':0.25,'cm':0.35,'bw':-0.1,'fx':-0.3}
    L=np.zeros(total); Rr=np.zeros(total)
    for k,x in tr.items():
        g=gains[k]; p=pans[k]; L+=x*g*np.sqrt((1-p)/2)*1.41; Rr+=x*g*np.sqrt((1+p)/2)*1.41
    def ir(seed,rt):
        r=np.random.default_rng(seed); n=int(rt*4.5*SR); t=np.arange(n)/SR
        x=r.normal(0,1,n)*np.exp(-t/rt); x=sg.lfilter(*sg.butter(1,5000/(SR/2)),x); x[:int(0.02*SR)]=0; return x/np.sqrt((x**2).sum())
    def cconv(x,h): return np.fft.irfft(np.fft.rfft(x)*np.fft.rfft(h,len(x)),len(x))
    wet=spec.get('wet',0.32); rt=spec.get('rt',0.55)
    st=np.stack([L+wet*cconv(L,ir(1,rt))*6, Rr+wet*cconv(Rr,ir(2,rt))*6],1)
    st=sg.filtfilt(*sg.butter(2,spec.get('lp',9000)/(SR/2)),st,axis=0)
    st=sg.filtfilt(*sg.butter(2,35/(SR/2),'high'),st,axis=0)
    st=np.tanh(st*1.2)/1.2
    st*=10**(-18/20)/np.sqrt((st**2).mean()); pk=np.abs(st).max()
    if pk>0.95: st*=0.95/pk
    with wave.open(out+'.wav','wb') as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((st*32767).astype(np.int16).tobytes())
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',out+'.wav','-c:a','libvorbis','-q:a','6',out+'.ogg'])
    # seam check: energy jump at loop point vs typical
    d=np.abs(np.diff(np.concatenate([st[-2000:],st[:2000]]),axis=0)).max()
    print(out,'%.1fs'%(total/SR),'peak %.1f dBFS'%(20*np.log10(np.abs(st).max())),'seam-maxdiff %.3f'%d)
