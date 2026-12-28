"""py -3 tools/audio/night_water.py <out.ogg>: 24 seconds of a quiet harbour at night, made from noise alone (no recording, no tune): water that laps against
stone, a light breeze, the wood of a boat now and then. It loops without a seam (everything is periodic). Needs numpy and ffmpeg."""
import sys,subprocess,wave,os
import numpy as np
R=44100; T=24; N=R*T; rng=np.random.default_rng(7); t=np.arange(N)/R
def band(lo,hi,slope=0.0):
    f=np.fft.rfftfreq(N,1/R); s=np.fft.rfft(rng.standard_normal(N)); g=1/(1+(lo/np.maximum(f,1))**6)/(1+(f/hi)**6)*np.maximum(f,1)**slope
    x=np.fft.irfft(s*g,N); return x/np.std(x)
def swell(*beats): return np.clip(sum(a*(.5+.5*np.sin(2*np.pi*k*t/T+p)) for k,a,p in beats),0,None)
flow=band(180,900,-.5)*(.35+.65*swell((5,.6,.3),(9,.4,2.1)))
lap=band(500,2600,-.7)*swell((7,.7,1.0),(13,.5,.2))**3
breeze=band(90,420,-.4)*(.3+.7*swell((2,.7,4.0),(3,.3,1.0)))
x=.050*flow+.035*lap+.035*breeze
for at,f0 in ((5.3,176),(13.8,151),(20.4,190)):          # wood that gives way
    n=int(.55*R); u=np.arange(n)/R; w=np.sin(2*np.pi*np.cumsum(f0*(1+.10*np.sin(2*np.pi*5*u)))/R)*np.exp(-u*7)*(1-np.exp(-u*60)); i=int(at*R); x[i:i+n]+=.018*w*(1+.6*rng.standard_normal(n)*.4)
x=np.clip(x,-.9,.9); y=np.stack([x,np.roll(x,int(.011*R))],1)
wav=sys.argv[1]+".wav"
with wave.open(wav,"wb") as o: o.setnchannels(2); o.setsampwidth(2); o.setframerate(R); o.writeframes((y*32767).astype("<i2").tobytes())
subprocess.run(["ffmpeg","-y","-loglevel","error","-i",wav,"-c:a","libvorbis","-q:a","2",sys.argv[1]],check=True); os.remove(wav); print(os.path.getsize(sys.argv[1])//1024,"KB rms",round(float(np.sqrt(np.mean(x*x))),3))
