## Music v3: every voice is the game's original music-box note (sfx.gd "note" clip),
## rendered offline with clean headroom (no saturation, peak -3 dBFS).
import numpy as np, scipy.signal as sg, subprocess, wave, sys
SR=44100
N={'C':0,'C#':1,'Db':1,'D':2,'D#':3,'Eb':3,'E':4,'F':5,'F#':6,'Gb':6,'G':7,'G#':8,'Ab':8,'A':9,'A#':10,'Bb':10,'B':11}
def nm(s): return 12*(int(s[-1])+1)+N[s[:-1]]
C5=72
_cache={}
def note(m):
    # exactly the game's clip, played back at pitch r = 2^((m-72)/12): frequency and decay both scale with r
    if m in _cache: return _cache[m]
    r=2**((m-C5)/12); dur=1.8/r; n=int(dur*SR); t=np.arange(n)/SR*r
    f=523.25
    s=(np.sin(t*2*np.pi*f)+0.45*np.sin(t*2*np.pi*f*3.01)*np.exp(-t*7)+0.2*np.sin(t*2*np.pi*f*5.4)*np.exp(-t*14))*np.exp(-t*3.2)*0.4
    s[:int(0.002*SR)]*=np.linspace(0,1,int(0.002*SR))
    cap=int(3.0*SR)
    if n>cap: s=s[:cap]; s[-int(0.6*SR):]*=np.linspace(1,0,int(0.6*SR))**2
    else: s[-200:]*=np.linspace(1,0,200)
    _cache[m]=s; return s
def render(spec,out):
    rng=np.random.default_rng(spec['seed']); BEAT=60/spec['bpm']; M=spec['meter']; BAR=M*BEAT
    bars=spec['bars']; total=int(len(bars)*BAR*SR)
    L=np.zeros(total+SR*10); R=np.zeros(total+SR*10)
    def put(m,t,g,pan):
        s=note(m)*g; i=int((t+rng.normal(0,0.004))*SR); i=max(0,i)
        gl=np.sqrt((1-pan)/2)*1.41; gr=np.sqrt((1+pan)/2)*1.41
        L[i:i+len(s)]+=s*gl; R[i:i+len(s)]+=s*gr
    for bi,(ch,mel,fl) in enumerate(bars):
        t0=bi*BAR; root=ch[0]
        # bass: chord root two octaves under the melody, on beat 1 (and the 5th on beat 3 in 4/4)
        if fl.get('bass',1):
            put(root,t0,0.34,0)
            if M==4: put(ch[2] if len(ch)>2 else root+7,t0+2*BEAT,0.22,0)
        # broken-chord accompaniment
        if fl.get('arp'):
            seq=[ch[0]+12,ch[1]+12,ch[2]+12,ch[1]+12] if M==4 else [ch[0]+12,ch[1]+12,ch[2]+12]
            steps=M*2 if fl['arp']=='8' else M
            for k in range(steps):
                if M==3 and k==0 and fl['arp']=='8': continue
                put(seq[k%len(seq)]+(12 if (fl['arp']=='8' and k%2) else 0),t0+k*BAR/steps,0.13*rng.uniform(.85,1),-0.35)
        # countermelody: a high chord tone on beat 1, answered on the last beat
        if fl.get('counter'):
            put(ch[2]+24,t0,0.12,0.45); put(ch[1]+24,t0+(M-1)*BEAT+BEAT/2,0.09,0.45)
        bt=0
        for p,d in mel:
            if p!='R':
                m=nm(p)+spec.get('oct',0)*12; g=0.5*rng.uniform(.9,1)*fl.get('mv',1)
                put(m,t0+bt*BEAT,g,0.15)
                if fl.get('dbl'): put(m+12,t0+bt*BEAT+0.012,0.16,-0.1)
            bt+=d
    for x in (L,R):
        tail=x[total:].copy(); x[:len(tail)]+=tail
    L=L[:total]; R=R[:total]
    def ir(seed):
        r=np.random.default_rng(seed); n=int(2.2*SR); t=np.arange(n)/SR
        h=r.normal(0,1,n)*np.exp(-t/0.45); h=sg.lfilter(*sg.butter(1,4500/(SR/2)),h); h[:int(0.015*SR)]=0; return h/np.sqrt((h**2).sum())
    def cc(x,h): return np.fft.irfft(np.fft.rfft(x)*np.fft.rfft(h,len(x)),len(x))
    w=spec.get('wet',0.22)
    st=np.stack([L+w*cc(L,ir(1))*5, R+w*cc(R,ir(2))*5],1)
    st=sg.filtfilt(*sg.butter(2,30/(SR/2),'high'),st,axis=0)
    pk=np.abs(st).max(); st*=10**(-3/20)/pk   # peak -3 dBFS, no limiting or saturation
    rms=20*np.log10(np.sqrt((st**2).mean()))
    with wave.open(out+'.wav','wb') as f:
        f.setnchannels(2); f.setsampwidth(2); f.setframerate(SR); f.writeframes(np.round(st*32767).astype(np.int16).tobytes())
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',out+'.wav','-c:a','libvorbis','-q:a','7',out+'.ogg'])
    # decode the ogg back and check it never clips
    dec=subprocess.run(['ffmpeg','-loglevel','error','-i',out+'.ogg','-f','s16le','-'],capture_output=True).stdout
    d=np.frombuffer(dec,np.int16); clip=(np.abs(d)>=32700).sum()
    print(out,'%.0fs'%(total/SR),'rms %.1f dBFS'%rms,'decoded peak %.2f dBFS'%(20*np.log10(np.abs(d).max()/32768)),'clipped samples',clip)
