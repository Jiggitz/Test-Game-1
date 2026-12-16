import math, random

def gear_path(cx, cy, r, teeth, depth=None, hole=None, rot=0.0):
    depth = depth or r*0.16
    ro, ri = r, r-depth
    pts = []
    n = teeth*4
    for i in range(n):
        a = rot + 2*math.pi*i/n
        rr = ro if (i % 4) in (1, 2) else ri
        # slight taper
        off = (math.pi/n)*0.25*(1 if i%4==1 else -1 if i%4==2 else 0)
        pts.append((cx+rr*math.cos(a+off), cy+rr*math.sin(a+off)))
    d = "M" + " L".join(f"{x:.1f},{y:.1f}" for x, y in pts) + " Z"
    h = hole if hole is not None else r*0.22
    # hole (evenodd)
    d += f" M{cx+h:.1f},{cy:.1f} A{h:.1f},{h:.1f} 0 1,0 {cx-h:.1f},{cy:.1f} A{h:.1f},{h:.1f} 0 1,0 {cx+h:.1f},{cy:.1f} Z"
    return d

def gear(cx, cy, r, teeth, fill="url(#brass)", stroke="#5a3b12", rot=0, spokes=True, opacity=1, cls=""):
    s = f'<g class="{cls}" opacity="{opacity}" style="transform-origin:{cx:.1f}px {cy:.1f}px">'
    s += f'<path d="{gear_path(cx,cy,r,teeth,rot=rot)}" fill="{fill}" fill-rule="evenodd" stroke="{stroke}" stroke-width="{max(0.6,r*0.025):.2f}"/>'
    if spokes and r > 14:
        rin = r*0.62
        s += f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{rin:.1f}" fill="none" stroke="{stroke}" stroke-opacity=".55" stroke-width="{r*0.03:.2f}"/>'
        for k in range(5):
            a = rot + k*2*math.pi/5
            x1, y1 = cx+r*0.24*math.cos(a), cy+r*0.24*math.sin(a)
            x2, y2 = cx+rin*math.cos(a), cy+rin*math.sin(a)
            s += f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" stroke="{stroke}" stroke-opacity=".5" stroke-width="{r*0.07:.2f}" stroke-linecap="round"/>'
        s += f'<circle cx="{cx-r*0.3:.1f}" cy="{cy-r*0.35:.1f}" r="{r*0.18:.1f}" fill="#fff6d0" opacity=".18"/>'
    s += '</g>'
    return s

DEFS = '''
<defs>
 <linearGradient id="brass" x1="0" y1="0" x2="1" y2="1">
  <stop offset="0" stop-color="#f7dc8a"/><stop offset=".35" stop-color="#d4a443"/><stop offset=".7" stop-color="#a8741f"/><stop offset="1" stop-color="#e2bb5e"/></linearGradient>
 <linearGradient id="copper" x1="0" y1="0" x2="1" y2="1">
  <stop offset="0" stop-color="#f4b48a"/><stop offset=".5" stop-color="#b8633a"/><stop offset="1" stop-color="#7a3a1d"/></linearGradient>
 <linearGradient id="bronze" x1="0" y1="0" x2="1" y2="0">
  <stop offset="0" stop-color="#6e4a1e"/><stop offset=".45" stop-color="#c79a4a"/><stop offset=".6" stop-color="#e7c477"/><stop offset="1" stop-color="#5d3c16"/></linearGradient>
 <radialGradient id="fruit" cx=".35" cy=".3" r=".8">
  <stop offset="0" stop-color="#ffe6b8"/><stop offset=".25" stop-color="#f0a050"/><stop offset=".7" stop-color="#b5541f"/><stop offset="1" stop-color="#6b2a0e"/></radialGradient>
 <radialGradient id="glow" cx=".5" cy=".5" r=".5">
  <stop offset="0" stop-color="#ffd98a" stop-opacity=".75"/><stop offset=".5" stop-color="#ffb84a" stop-opacity=".22"/><stop offset="1" stop-color="#ffb84a" stop-opacity="0"/></radialGradient>
 <radialGradient id="coldglow" cx=".5" cy=".5" r=".5">
  <stop offset="0" stop-color="#d8ecff" stop-opacity=".8"/><stop offset=".6" stop-color="#9fc3e6" stop-opacity=".2"/><stop offset="1" stop-color="#9fc3e6" stop-opacity="0"/></radialGradient>
 <filter id="soft" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="6"/></filter>
 <filter id="blur2" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="2.2"/></filter>
 <filter id="bloom" x="-50%" y="-50%" width="200%" height="200%">
  <feGaussianBlur in="SourceGraphic" stdDeviation="5" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
 <filter id="shadow" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="0" dy="6" stdDeviation="8" flood-color="#000" flood-opacity=".45"/></filter>
 <pattern id="wood" width="40" height="400" patternUnits="userSpaceOnUse">
  <rect width="40" height="400" fill="#3b2414"/><path d="M5 0 C9 100 2 200 7 400 M19 0 C23 120 15 260 21 400 M31 0 C35 90 28 210 33 400" stroke="#2c190c" stroke-width="2.5" fill="none" opacity=".7"/></pattern>
</defs>'''

def leaf(x, y, size, ang, color, op=0.85):
    return (f'<g transform="translate({x:.1f},{y:.1f}) rotate({ang:.0f})">'
            f'<path d="M0,0 C{size*0.35:.1f},{-size*0.45:.1f} {size*0.85:.1f},{-size*0.35:.1f} {size:.1f},0 C{size*0.85:.1f},{size*0.35:.1f} {size*0.35:.1f},{size*0.45:.1f} 0,0 Z" fill="{color}" fill-opacity="{op}" stroke="#f3e3a6" stroke-opacity=".7" stroke-width="1"/>'
            f'<line x1="0" y1="0" x2="{size*0.9:.1f}" y2="0" stroke="#f3e3a6" stroke-opacity=".6" stroke-width=".8"/></g>')

def blossom(x, y, r, col="#ffd9e6"):
    s = f'<g transform="translate({x:.1f},{y:.1f})">'
    for k in range(5):
        a = k*72
        s += f'<ellipse cx="0" cy="{-r*0.6:.1f}" rx="{r*0.42:.1f}" ry="{r*0.62:.1f}" fill="{col}" fill-opacity=".9" transform="rotate({a})"/>'
    s += f'<circle r="{r*0.32:.1f}" fill="url(#brass)"/></g>'
    return s

def fruit(x, y, r):
    return (f'<g><line x1="{x:.1f}" y1="{y-r*1.6:.1f}" x2="{x:.1f}" y2="{y-r*0.8:.1f}" stroke="#8a5a1c" stroke-width="1.5"/>'
            f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r:.1f}" fill="url(#fruit)" stroke="#5a250c" stroke-width=".8"/>'
            f'<path d="M{x-r*0.55:.1f},{y:.1f} A{r:.1f},{r:.1f} 0 0,0 {x+r*0.55:.1f},{y:.1f}" fill="none" stroke="#ffd9a0" stroke-opacity=".5" stroke-width="1"/></g>')

def tree(cx, base, height, seed=3, palette=("#5fbf9a", "#8fd6a8", "#e0b24a", "#3f9f8f"), season="autumn", frost=0.0):
    """Returns (svg_parts_back, svg_parts_front, joints)"""
    rnd = random.Random(seed)
    trunk = []
    deco = []
    joints = []
    def branch(x, y, ang, length, width, depth):
        x2 = x + length*math.cos(ang); y2 = y + length*math.sin(ang)
        mx = (x+x2)/2 + rnd.uniform(-1, 1)*length*0.12; my = (y+y2)/2 + rnd.uniform(-1, 1)*length*0.12
        # tapered branch as polygon from two quad curves
        nx, ny = -math.sin(ang), math.cos(ang)
        w1, w2 = width/2, width*0.68/2
        d = (f"M{x+nx*w1:.1f},{y+ny*w1:.1f} Q{mx+nx*(w1+w2)/2:.1f},{my+ny*(w1+w2)/2:.1f} {x2+nx*w2:.1f},{y2+ny*w2:.1f} "
             f"L{x2-nx*w2:.1f},{y2-ny*w2:.1f} Q{mx-nx*(w1+w2)/2:.1f},{my-ny*(w1+w2)/2:.1f} {x-nx*w1:.1f},{y-ny*w1:.1f} Z")
        trunk.append((depth, f'<path d="{d}" fill="url(#bronze)" stroke="#4a2e0e" stroke-width="1.2"/>'))
        # rivets / bands
        if width > 10:
            for t in (0.33, 0.66):
                bx, by = x+(x2-x)*t, y+(y2-y)*t
                bw = width*(1-0.32*t)/2
                trunk.append((depth, f'<line x1="{bx+nx*bw:.1f}" y1="{by+ny*bw:.1f}" x2="{bx-nx*bw:.1f}" y2="{by-ny*bw:.1f}" stroke="#f2d27a" stroke-opacity=".55" stroke-width="{max(1.5,width*0.08):.1f}"/>'))
        if depth > 0 and width > 7:
            joints.append((x2, y2, width))
        if depth == 0 or length < 18:
            # foliage cluster
            for k in range(rnd.randint(10, 15)):
                a = rnd.uniform(0, 2*math.pi); rr = rnd.uniform(0, 34)
                lx, ly = x2 + rr*math.cos(a), y2 + rr*math.sin(a)
                col = rnd.choice(palette)
                deco.append(leaf(lx, ly, rnd.uniform(16, 28), rnd.uniform(0, 360), col, rnd.uniform(.55, .9)))
            if season in ("spring", "summer") and rnd.random() < 0.7:
                deco.append(blossom(x2+rnd.uniform(-14, 14), y2+rnd.uniform(-14, 14), rnd.uniform(6, 9)))
            if season == "autumn" and rnd.random() < 0.55:
                deco.append(fruit(x2+rnd.uniform(-10, 10), y2+rnd.uniform(6, 22), rnd.uniform(7, 10)))
            return
        n = 2 if rnd.random() < 0.75 else 3
        spread = rnd.uniform(0.55, 0.8)
        for i in range(n):
            na = ang + (i-(n-1)/2)*spread + rnd.uniform(-0.12, 0.12)
            branch(x2, y2, na, length*rnd.uniform(0.68, 0.82), width*0.66, depth-1)
    branch(cx, base, -math.pi/2, height*0.30, height*0.12, 5)
    trunk.sort(key=lambda t: -t[0])
    return [t[1] for t in trunk], deco, joints

def text(x, y, s, size=16, fill="#f3e6c4", anchor="start", weight=500, family="'Cormorant Garamond', Georgia, serif", extra=""):
    return f'<text x="{x}" y="{y}" font-family="{family}" font-size="{size}" fill="{fill}" text-anchor="{anchor}" font-weight="{weight}" {extra}>{s}</text>'

UI_FONT = "'Spectral', Georgia, serif"
TITLE_FONT = "'Cinzel', 'Cormorant Garamond', serif"

def brass_frame(x, y, w, h, r=14):
    return (f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="url(#wood)" filter="url(#shadow)"/>'
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="#1c1209" fill-opacity=".35" stroke="url(#brass)" stroke-width="4"/>'
            f'<rect x="{x+8}" y="{y+8}" width="{w-16}" height="{h-16}" rx="{r-6}" fill="none" stroke="#c9a04a" stroke-opacity=".45" stroke-width="1"/>'
            + "".join(f'<circle cx="{cx}" cy="{cy}" r="4" fill="url(#brass)" stroke="#5a3b12"/>' for cx, cy in [(x+14,y+14),(x+w-14,y+14),(x+14,y+h-14),(x+w-14,y+h-14)]))

def pocket_watch(cx, cy, r, frac=0.68, ring=0.42, label="Next Chime", sub="Thaw the second Ring"):
    s = f'<g filter="url(#shadow)">'
    s += f'<circle cx="{cx}" cy="{cy-r-10}" r="9" fill="none" stroke="url(#brass)" stroke-width="5"/>'
    s += f'<rect x="{cx-8}" y="{cy-r-6}" width="16" height="10" rx="3" fill="url(#brass)"/>'
    s += f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="url(#brass)" stroke="#5a3b12" stroke-width="2"/></g>'
    s += f'<circle cx="{cx}" cy="{cy}" r="{r-7}" fill="#f6ecd2" stroke="#8a6420" stroke-width="1.5"/>'
    # craft ring
    rr = r-3.5
    a0 = -math.pi/2; a1 = a0 + 2*math.pi*ring
    large = 1 if ring > 0.5 else 0
    s += f'<path d="M{cx+rr*math.cos(a0):.1f},{cy+rr*math.sin(a0):.1f} A{rr},{rr} 0 {large},1 {cx+rr*math.cos(a1):.1f},{cy+rr*math.sin(a1):.1f}" fill="none" stroke="#7fe0c4" stroke-width="4" stroke-linecap="round" filter="url(#bloom)"/>'
    for k in range(12):
        a = k*math.pi/6
        r1, r2 = r-12, r-(18 if k % 3 == 0 else 15)
        s += f'<line x1="{cx+r1*math.cos(a):.1f}" y1="{cy+r1*math.sin(a):.1f}" x2="{cx+r2*math.cos(a):.1f}" y2="{cy+r2*math.sin(a):.1f}" stroke="#3a2a12" stroke-width="{2 if k%3==0 else 1.2}"/>'
    # milestone sector
    a1 = -math.pi/2 + 2*math.pi*frac
    rs = r-22
    s += f'<path d="M{cx},{cy} L{cx},{cy-rs} A{rs},{rs} 0 {1 if frac>0.5 else 0},1 {cx+rs*math.cos(a1):.1f},{cy+rs*math.sin(a1):.1f} Z" fill="#e2b24a" fill-opacity=".28"/>'
    # small visible gears inside
    s += gear(cx+r*0.25, cy+r*0.28, r*0.2, 10, opacity=.55, spokes=False)
    s += f'<line x1="{cx}" y1="{cy}" x2="{cx+(rs-4)*math.cos(a1):.1f}" y2="{cy+(rs-4)*math.sin(a1):.1f}" stroke="#2a1a08" stroke-width="3" stroke-linecap="round"/>'
    s += f'<circle cx="{cx}" cy="{cy}" r="5" fill="url(#brass)" stroke="#2a1a08"/>'
    return s
