import math, random

DEFS5 = """<radialGradient id="skin5" cx=".4" cy=".36" r=".72"><stop offset="0" stop-color="#fff4ec"/><stop offset=".5" stop-color="#f8dccd"/><stop offset=".85" stop-color="#e8bba6"/><stop offset="1" stop-color="#d49e8a"/></radialGradient>
<linearGradient id="neck5" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#f6d6c6"/><stop offset=".6" stop-color="#eec5b2"/><stop offset="1" stop-color="#cf9a86"/></linearGradient>
<radialGradient id="iris5" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#2a3a44"/><stop offset=".3" stop-color="#8fb0c2"/><stop offset=".62" stop-color="#b9d0dc"/><stop offset=".86" stop-color="#5f7f94"/><stop offset="1" stop-color="#1e2c38"/></radialGradient>
<linearGradient id="lipU5" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#a8323e"/><stop offset="1" stop-color="#8a2230"/></linearGradient>
<linearGradient id="lipL5" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#9a2634"/><stop offset=".45" stop-color="#c2424c"/><stop offset="1" stop-color="#8e2632"/></linearGradient>
<linearGradient id="hair5" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#3e2620"/><stop offset=".5" stop-color="#1e110e"/><stop offset="1" stop-color="#0a0505"/></linearGradient>
<linearGradient id="hairSheen" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#c89a88" stop-opacity="0"/><stop offset=".5" stop-color="#d8b0a0" stop-opacity=".55"/><stop offset="1" stop-color="#c89a88" stop-opacity="0"/></linearGradient>
<filter id="blur3" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="3"/></filter>
<filter id="blur9" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="9"/></filter>
<filter id="blur2" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="2"/></filter>
<filter id="blur6" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="5"/></filter>"""

FACE = ("M300,206 C362,206 402,248 402,302 C402,342 388,372 364,396 "
        "C344,416 320,430 300,430 C280,430 256,416 236,396 "
        "C212,372 198,342 198,302 C198,248 238,206 300,206 Z")


def lock(x0, y0, x1, y1, w, sway, n=2):
    """Filled S-shaped hair lock from (x0,y0) to (x1,y1), width w."""
    pts_l, pts_r = [], []
    steps = 24
    for i in range(steps + 1):
        t = i / steps
        x = x0 + (x1 - x0) * t + sway * math.sin(t * math.pi * n)
        y = y0 + (y1 - y0) * t
        ww = w * (0.55 + 0.45 * math.sin(math.pi * min(1, t * 1.1 + .05)))
        dx = -(y1 - y0); dy = (x1 - x0); L = math.hypot(dx, dy) or 1
        pts_l.append((x + dx / L * ww / 2, y + dy / L * ww / 2))
        pts_r.append((x - dx / L * ww / 2, y - dy / L * ww / 2))
    pts = pts_l + pts_r[::-1]
    return "M" + " L".join(f"{a:.1f},{b:.1f}" for a, b in pts) + " Z"


def back_hair():
    s = ''
    # big dark mass behind head and down both shoulders
    s += ('<path d="M176,310 C160,200 222,150 300,148 C384,150 444,206 430,320 '
          'C440,420 450,520 476,640 L404,660 C386,600 372,560 360,520 L240,520 '
          'C228,580 210,640 140,676 C128,580 160,460 176,310 Z" fill="url(#hair5)"/>')
    s += '<path d="M240,400 L360,400 L368,560 L232,560 Z" fill="#140a0a"/>'
    # wavy locks falling over shoulders, both sides
    r = random.Random(7)
    for (x0, x1, w, sw) in [(186, 150, 46, 16), (210, 176, 40, -14), (232, 206, 30, 12),
                            (414, 452, 46, -16), (392, 420, 40, 14), (370, 392, 28, -12)]:
        d = lock(x0, 300, x1, 650 + r.randint(-20, 20), w, sw, 3)
        s += f'<path d="{d}" fill="url(#hair5)" stroke="#000" stroke-opacity=".25" stroke-width="1"/>'
        # sheen strands
        for k in range(3):
            off = (k - 1) * w * 0.22
            pts = []
            for i in range(25):
                t = i / 24
                x = x0 + off + (x1 - x0) * t + sw * math.sin(t * math.pi * 3)
                y = 300 + (650 - 300) * t
                pts.append(f"{x:.1f},{y:.1f}")
            s += f'<path d="M{" L".join(pts)}" stroke="#b88878" stroke-width="{1.1-k*.2:.1f}" fill="none" opacity="{.22-k*.05:.2f}"/>'
    # cool rim light on the right edge of hair
    s += '<path d="M430,320 C440,420 450,520 476,640" stroke="#b8c8e8" stroke-width="3" fill="none" opacity=".35" filter="url(#blur2)"/>'
    return s


def fur():
    r = random.Random(11)
    s = ''
    for side in (-1, 1):
        # path of the collar: from beside the neck out over the shoulder and down the lapel
        def P(t):
            # quadratic through neck (236,550) -> shoulder (150,580) -> lapel (210,700)
            if t < .6:
                u = t / .6
                x = (1-u)**2*64 + 2*(1-u)*u*120 + u*u*160
                y = (1-u)**2*550 + 2*(1-u)*u*548 + u*u*590
            else:
                u = (t - .6) / .4
                x = (1-u)**2*160 + 2*(1-u)*u*150 + u*u*104
                y = (1-u)**2*590 + 2*(1-u)*u*650 + u*u*700
            return 300 + side * x, y
        # dark soft clumps
        for k in range(70):
            t = r.random(); x, y = P(t)
            x += r.uniform(-14, 14); y += r.uniform(-12, 12)
            col = r.choice(["#1a120e", "#24180f", "#2e2016"])
            s += f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="{r.uniform(12,20):.1f}" ry="{r.uniform(9,14):.1f}" fill="{col}" filter="url(#blur3)"/>'
        # fine guard hairs, curving outward and down
        for k in range(420):
            t = r.random(); x, y = P(t)
            x += r.uniform(-18, 18); y += r.uniform(-14, 14)
            ang = math.atan2(y - 500, (x - 300)) + r.uniform(-.6, .6)
            L = r.uniform(6, 13)
            col = r.choice(["#3a281c", "#4a3424", "#5e4430", "#7a5c42", "#2a1c14"])
            x2 = x + L * math.cos(ang); y2 = y + L * math.sin(ang)
            mx = (x + x2) / 2 + r.uniform(-2.5, 2.5); my = (y + y2) / 2 + r.uniform(-2.5, 2.5)
            s += (f'<path d="M{x:.1f},{y:.1f} Q{mx:.1f},{my:.1f} {x2:.1f},{y2:.1f}" stroke="{col}" '
                  f'stroke-width="{r.uniform(.7,1.5):.1f}" stroke-linecap="round" fill="none" opacity=".75"/>')
        # spotlight sheen on the top of the fur
        x, y = P(.3)
        s += f'<ellipse cx="{x:.0f}" cy="{y-8:.0f}" rx="34" ry="9" fill="#c8a888" opacity=".18" filter="url(#blur3)"/>'
    return s


def neck():
    s = '<path d="M272,400 C274,450 268,510 254,556 C282,572 318,572 346,556 C332,510 326,450 328,400 Z" fill="url(#neck5)"/>'
    # shadow cast by the jaw
    s += '<path d="M266,440 C282,478 318,478 334,440 L334,468 C316,500 284,500 266,468 Z" fill="#b07a68" opacity=".5" filter="url(#blur3)"/>'
    s += '<path d="M316,450 C320,500 330,530 344,556" stroke="#b07a68" stroke-width="6" opacity=".3" fill="none" filter="url(#blur3)"/>'
    # choker
    s += '<path d="M270,502 C286,512 314,512 330,502 L330,511 C314,521 286,521 270,511 Z" fill="#120c10"/>'
    s += '<path d="M276,506 C290,513 310,513 324,506" stroke="#5a4a58" stroke-width="1" fill="none" opacity=".7"/>'
    return s


def eye(ex, ey, side, expr):
    """side=-1 left eye (outer corner to the left), +1 right eye."""
    s = ''
    open_ = 1.0 if expr == "warm" else 0.86
    ix, iy = ex - side * 26, ey + 4         # inner corner
    ox, oy = ex + side * 32, ey - 4         # outer corner (slight lift)
    top = ey - 18 * open_
    bot = ey + 13
    a1x = ix + (ox - ix) * 0.28; a2x = ix + (ox - ix) * 0.72
    upper = f"M{ix},{iy} C{a1x:.1f},{top-2:.1f} {a2x:.1f},{top:.1f} {ox},{oy}"
    lower = f"C{ix+(ox-ix)*0.72:.1f},{bot:.1f} {ix+(ox-ix)*0.3:.1f},{bot+1:.1f} {ix},{iy}"
    shape = upper + " " + lower + " Z"
    cid = f"eyeclip{'L' if side < 0 else 'R'}{expr}"
    # soft eyeshadow: warm mauve, deeper at the outer corner
    s += f'<ellipse cx="{ex+side*4}" cy="{ey-12}" rx="36" ry="15" fill="#b07a80" opacity=".35" filter="url(#blur6)"/>'
    s += f'<ellipse cx="{ex+side*18}" cy="{ey-8}" rx="16" ry="10" fill="#6a3a46" opacity=".35" filter="url(#blur6)"/>'
    # lid highlight under the brow
    s += f'<ellipse cx="{ex+side*6}" cy="{ey-30}" rx="22" ry="6" fill="#fff6f0" opacity=".45" filter="url(#blur3)"/>'
    # crease
    s += f'<path d="M{ix+side*2},{iy-10} C{a1x:.1f},{top-12:.1f} {a2x:.1f},{top-11:.1f} {ox+side*2},{oy-6}" stroke="#a06a68" stroke-width="1.6" fill="none" opacity=".6"/>'
    # eye white + iris clipped
    s += f'<clipPath id="{cid}"><path d="{shape}"/></clipPath>'
    s += f'<path d="{shape}" fill="#f8f4f2"/>'
    s += f'<g clip-path="url(#{cid})">'
    s += f'<path d="{shape}" fill="#c8b8c0" opacity=".35"/>'
    icx, icy = ex + side * 1, ey - 1
    s += f'<circle cx="{icx}" cy="{icy}" r="16" fill="url(#iris5)"/>'
    for k in range(22):
        a = k * 2 * math.pi / 22
        s += (f'<line x1="{icx+6*math.cos(a):.1f}" y1="{icy+6*math.sin(a):.1f}" '
              f'x2="{icx+13*math.cos(a):.1f}" y2="{icy+13*math.sin(a):.1f}" stroke="#e8f2f6" stroke-width=".7" opacity=".45"/>')
    s += f'<circle cx="{icx}" cy="{icy}" r="16" fill="none" stroke="#1a2630" stroke-width="2"/>'
    s += f'<circle cx="{icx}" cy="{icy}" r="5.8" fill="#0a0c10"/>'
    # shadow of upper lid onto the eyeball (depth)
    s += f'<path d="{upper} L{ox},{oy-30} L{ix},{iy-30} Z" fill="#3a2028" opacity=".4" transform="translate(0,5)" filter="url(#blur2)"/>'
    s += '</g>'
    # catchlights
    s += f'<ellipse cx="{icx-5}" cy="{icy-5}" rx="4.4" ry="3.6" fill="#fff"/>'
    s += f'<circle cx="{icx+6}" cy="{icy+6}" r="1.8" fill="#fff" opacity=".85"/>'
    # upper lash line: thick, tapered, small wing
    s += (f'<path d="{upper} L{ox+side*9},{oy-8} L{ox+side*1},{oy+1} '
          f'C{a2x:.1f},{top+4:.1f} {a1x:.1f},{top+3:.1f} {ix},{iy+1} Z" fill="#160a0c"/>')
    def bez(p0, p1, p2, p3, t):
        return (1-t)**3*p0 + 3*(1-t)**2*t*p1 + 3*(1-t)*t*t*p2 + t**3*p3
    for k, t in enumerate([0.5, 0.62, 0.72, 0.8, 0.87, 0.93, 0.98]):
        lx = bez(ix, a1x, a2x, ox, t); ly = bez(iy, top - 2, top, oy, t) + 1
        L = 6 + k * 1.3
        tx = lx + side * L * 0.9; ty = ly - L * 0.9
        s += (f'<path d="M{lx-1.4:.1f},{ly:.1f} Q{lx+side*1:.1f},{ly-L*0.8:.1f} {tx:.1f},{ty:.1f} '
              f'Q{lx+side*2.4:.1f},{ly-L*0.5:.1f} {lx+1.4:.1f},{ly:.1f} Z" fill="#160a0c"/>')
    # lower lash line + waterline
    s += (f'<path d="M{ox-side*2},{oy+2} C{ix+(ox-ix)*0.72:.1f},{bot+1:.1f} {ix+(ox-ix)*0.3:.1f},{bot+2:.1f} {ix+side*3},{iy+2}" '
          f'stroke="#6a3a40" stroke-width="1.4" fill="none" opacity=".75"/>')
    s += f'<ellipse cx="{ex+side*16}" cy="{ey+12}" rx="12" ry="4" fill="#6a3a46" opacity=".25" filter="url(#blur2)"/>'
    # inner corner pink
    s += f'<circle cx="{ix+side*2}" cy="{iy}" r="2.2" fill="#e8a8a8" opacity=".8"/>'
    return s


def brow(ex, ey, side, expr):
    lift = 0 if expr == "warm" else 3
    ix = ex - side * 26; ox = ex + side * 34
    d = (f"M{ix},{ey-33+lift} C{ex-side*8},{ey-40} {ex+side*10},{ey-44} {ex+side*18},{ey-43} "
         f"C{ex+side*26},{ey-42} {ox-side*2},{ey-36} {ox},{ey-31} "
         f"C{ex+side*22},{ey-37} {ex+side*8},{ey-38} {ix+side*2},{ey-28+lift} Z")
    s = f'<path d="{d}" fill="#24140f"/>'
    # hair strokes for softness
    for k in range(7):
        x = ix + side * (k * 7 + 3)
        s += f'<path d="M{x},{ey-24-k*1.6+lift*(1-k/7):.1f} l{side*6},-{5-k*0.4:.1f}" stroke="#3e2620" stroke-width="1" opacity=".7"/>'
    return s


def head(expr="warm"):
    s = '<g transform="rotate(-3 300 320)">'
    # face base with drop shadow behind (into hair)
    s += f'<path d="{FACE}" fill="#000" opacity=".35" transform="translate(6,6)" filter="url(#blur6)"/>'
    s += f'<path d="{FACE}" fill="url(#skin5)"/>'
    s += f'<clipPath id="faceclip{expr}"><path d="{FACE}"/></clipPath><g clip-path="url(#faceclip{expr})">'
    # form shading: key light from upper left, so right side and under-jaw fall into shadow
    s += '<path d="M380,230 C404,280 404,340 380,384 C356,414 322,432 300,436 L420,436 L420,220 Z" fill="#c08a7a" opacity=".42" filter="url(#blur9)"/>'
    s += '<path d="M206,320 C210,360 226,388 250,408 L190,420 Z" fill="#c08a7a" opacity=".22" filter="url(#blur9)"/>'
    # temple shadow + hairline shadow
    s += '<path d="M200,230 C250,214 350,214 400,230 L400,210 L200,210 Z" fill="#8a5a50" opacity=".35" filter="url(#blur6)"/>'
    # eye socket depth
    for ex in (258, 342):
        s += f'<ellipse cx="{ex}" cy="306" rx="34" ry="18" fill="#c89088" opacity=".22" filter="url(#blur6)"/>'
    # highlights: forehead, cheekbones, nose bridge, chin
    s += '<ellipse cx="282" cy="246" rx="44" ry="18" fill="#fffaf4" opacity=".55" filter="url(#blur9)"/>'
    s += '<ellipse cx="240" cy="338" rx="24" ry="11" fill="#fffaf4" opacity=".6" filter="url(#blur6)" transform="rotate(-18 240 338)"/>'
    s += '<ellipse cx="358" cy="338" rx="18" ry="8" fill="#fff4ea" opacity=".35" filter="url(#blur6)" transform="rotate(18 358 338)"/>'
    s += '<ellipse cx="300" cy="416" rx="14" ry="6" fill="#fffaf4" opacity=".5" filter="url(#blur3)"/>'
    # blush
    s += '<ellipse cx="248" cy="360" rx="26" ry="14" fill="#f08a8c" opacity=".32" filter="url(#blur9)"/>'
    s += '<ellipse cx="354" cy="360" rx="24" ry="13" fill="#e07a80" opacity=".3" filter="url(#blur9)"/>'
    s += '<ellipse cx="302" cy="356" rx="10" ry="5" fill="#f08a8c" opacity=".25" filter="url(#blur3)"/>'
    s += '</g>'
    # brows + eyes
    for ex, side in ((258, -1), (342, 1)):
        s += brow(ex, 314, side, expr)
        s += eye(ex, 314, side, expr)
    # nose: small, soft, button tip
    s += '<path d="M312,318 C314,334 318,346 318,354" stroke="#b07a6a" stroke-width="5" fill="none" opacity=".35" filter="url(#blur3)"/>'
    s += '<path d="M294,322 C292,336 293,346 296,352" stroke="#fffaf4" stroke-width="3.5" fill="none" opacity=".7" stroke-linecap="round" filter="url(#blur1)"/>'
    s += '<ellipse cx="302" cy="356" rx="8" ry="4.5" fill="#fff6ee" opacity=".7" filter="url(#blur1)"/>'
    s += '<path d="M290,360 C294,366 308,366 313,360" stroke="#b07a6a" stroke-width="4" fill="none" opacity=".35" filter="url(#blur2)" stroke-linecap="round"/>'
    s += '<path d="M293,362 c1.5,1.5 4,1.5 5,0 M305,362 c1.5,1.5 4,1.5 5,0" stroke="#9a5a50" stroke-width="1.5" fill="none" opacity=".55" stroke-linecap="round"/>'
    # lips: full, soft rose-red, gentle smile
    cy = 392
    if expr == "warm":
        upper = (f"M272,{cy} C280,{cy-6} 288,{cy-11} 295,{cy-9} C298,{cy-8} 300,{cy-6} 301,{cy-6} "
                 f"C302,{cy-6} 304,{cy-8} 307,{cy-9} C314,{cy-11} 322,{cy-6} 330,{cy-1} "
                 f"C318,{cy+1} 308,{cy+1} 301,{cy+1} C294,{cy+1} 284,{cy+2} 272,{cy} Z")
        lower = (f"M272,{cy} C284,{cy+2} 294,{cy+1} 301,{cy+1} C308,{cy+1} 318,{cy+1} 330,{cy-1} "
                 f"C326,{cy+14} 314,{cy+20} 301,{cy+20} C288,{cy+20} 276,{cy+14} 272,{cy} Z")
        seam = f"M270,{cy-1} C284,{cy+3} 318,{cy+3} 332,{cy-2}"
    else:
        upper = (f"M274,{cy} C282,{cy-6} 289,{cy-10} 295,{cy-9} C298,{cy-8} 300,{cy-6} 301,{cy-6} "
                 f"C302,{cy-6} 304,{cy-8} 307,{cy-9} C313,{cy-10} 320,{cy-6} 328,{cy} "
                 f"C318,{cy+1} 308,{cy+1} 301,{cy+1} C294,{cy+1} 284,{cy+1} 274,{cy} Z")
        lower = (f"M274,{cy} C284,{cy+1} 294,{cy+1} 301,{cy+1} C308,{cy+1} 318,{cy+1} 328,{cy} "
                 f"C324,{cy+13} 313,{cy+18} 301,{cy+18} C289,{cy+18} 278,{cy+13} 274,{cy} Z")
        seam = f"M273,{cy} C286,{cy+2} 316,{cy+2} 329,{cy}"
    s += f'<path d="{lower}" fill="url(#lipL5)"/><path d="{upper}" fill="url(#lipU5)"/>'
    s += f'<path d="{seam}" stroke="#4a0c16" stroke-width="2.2" fill="none" stroke-linecap="round"/>'
    # gloss
    s += f'<ellipse cx="306" cy="{cy+9}" rx="11" ry="3.6" fill="#fff" opacity=".5" filter="url(#blur1)"/>'
    s += f'<path d="M288,{cy-6} q5,-3 9,-1" stroke="#fff" stroke-width="1.6" opacity=".45" fill="none" stroke-linecap="round"/>'
    # lower lip shadow
    s += f'<ellipse cx="301" cy="{cy+26}" rx="14" ry="3.5" fill="#b07a6a" opacity=".45" filter="url(#blur2)"/>'
    if expr == "warm":
        s += f'<path d="M331,{cy-3} C335,{cy-1} 336,{cy+3} 334,{cy+5}" stroke="#b07a6a" stroke-width="1.2" fill="none" opacity=".45"/>'
    # beauty mark
    s += '<circle cx="340" cy="376" r="2.2" fill="#4a2018" opacity=".85"/>'
    # front hair: side part on her right, soft sweep across the forehead
    s += ('<path d="M198,300 C186,214 240,170 318,170 C382,172 420,220 404,300 '
          'C400,264 388,240 364,224 C352,236 344,244 336,246 C334,232 334,222 336,214 '
          'C304,240 262,258 226,262 C214,272 206,286 198,300 Z" fill="url(#hair5)"/>')
    s += ('<path d="M336,214 C300,236 262,252 226,262 C246,240 280,214 322,196 Z" fill="url(#hairSheen)" opacity=".8"/>')
    for k in range(9):
        s += (f'<path d="M{334-k*2},{204+k*2} C{300-k*4},{226+k*3} {262-k*3},{244+k*2} {222+k*2},{260+k*1.5:.0f}" '
              f'stroke="{"#7a5048" if k%2 else "#0a0405"}" stroke-width="1.3" fill="none" opacity=".55"/>')
    # sweeping lock that curls past the left cheek
    s += f'<path d="{lock(214, 262, 196, 420, 26, -10, 1.5)}" fill="url(#hair5)"/>'
    s += '<path d="M210,270 C196,320 204,370 200,416" stroke="#9a7068" stroke-width="1.4" fill="none" opacity=".5"/>'
    # lock past right cheek
    s += f'<path d="{lock(400, 250, 408, 440, 30, 9, 1.5)}" fill="url(#hair5)"/>'
    s += '<path d="M406,262 C416,320 406,380 412,430" stroke="#b8c8e8" stroke-width="3" fill="none" opacity=".25" filter="url(#blur2)"/>'
    # baby hairs / flyaways
    r = random.Random(3)
    for k in range(10):
        x = r.uniform(214, 390); y = 172 + abs(x - 300) * 0.22 + r.uniform(-6, 4)
        s += f'<path d="M{x:.0f},{y:.0f} q{r.uniform(-12,12):.0f},-{r.uniform(6,14):.0f} {r.uniform(-20,20):.0f},-{r.uniform(8,18):.0f}" stroke="#2a1814" stroke-width=".8" fill="none" opacity=".6"/>'
    s += '</g>'
    return s
