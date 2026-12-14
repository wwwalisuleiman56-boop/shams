import wave, math, array, os
SR = 16000
TN = [('square',[880,0,880,0,880],.12,.1),('sine',[1318,988,1318,988],.25,.4),('square',[1046,1318,1568],.1,.09),('sine',[392,523,659,784,659,523],.3,.35),('triangle',[1568,2093,1760,2349],.18,.3),('sine',[523,659,784,1046],.22,.25),('sawtooth',[220,0,220,0,330],.15,.12),('sine',[330,392,494,392,330],.35,.4),('square',[1200,0,1200,0,1200,0,1200],.09,.05),('sawtooth',[1000,1400,1000,1400],.2,.18),('sine',[262,330,392],.5,.6),('triangle',[440,554,659,880,659,554],.28,.3),('square',[784,988,1175,988],.12,.11),('triangle',[523,659,784,988,1175,988,784],.15,.3)]
def wv(t, ph):
    if t == 'sine': return math.sin(ph)
    if t == 'square': return 1.0 if math.sin(ph) >= 0 else -1.0
    if t == 'triangle': return 2 / math.pi * math.asin(math.sin(ph))
    return 2 * ((ph / (2 * math.pi)) % 1) - 1
os.makedirs('native/res/raw', exist_ok=True)
for n, (t, fs, step, ln) in enumerate(TN):
    cyc = len(fs) * step + ln + 0.8
    N = int(cyc * SR); buf = [0.0] * N
    amp = 0.5 if t in ('square', 'sawtooth') else 0.8
    for i, f in enumerate(fs):
        if not f: continue
        s0 = int(i * step * SR)
        for k in range(int((ln + .05) * SR)):
            if s0 + k >= N: break
            x = k / SR
            buf[s0 + k] += wv(t, 2 * math.pi * f * x) * min(1, x / .02) * math.exp(-3.5 * x / ln) * amp
    reps = int(25 / cyc) + 1
    data = array.array('h', [int(max(-1, min(1, v)) * 20000) for v in buf] * reps)
    with wave.open('native/res/raw/tone%d.wav' % n, 'wb') as o:
        o.setnchannels(1); o.setsampwidth(2); o.setframerate(SR); o.writeframes(data.tobytes())
print('tones ok')
