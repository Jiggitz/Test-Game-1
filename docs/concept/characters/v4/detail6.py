import math, random

T = 54  # head offset (shorter neck)


def gear_path(cx, cy, r, n, inner=.8):
    pts = []
    for i in range(n * 4):
        a = 2 * math.pi * i / (n * 4)
        rr = r if i % 4 in (1, 2) else r * inner
        pts.append(f"{cx+rr*math.cos(a):.1f},{cy+rr*math.sin(a):.1f}")
    return "M" + " L".join(pts) + " Z"


def bg_detail():
    s = ''
    r = random.Random(21)
    # dim brass machinery behind her on the right
    for (cx, cy, rr, n, op) in [(500, 210, 70, 14, .18), (560, 330, 46, 10, .14), (470, 420, 34, 8, .12)]:
        s += f'<path d="{gear_path(cx, cy, rr, n)}" fill="#8a7050" opacity="{op}"/>'
        s += f'<circle cx="{cx}" cy="{cy}" r="{rr*.45:.0f}" fill="#1a1618" opacity="{op*1.5:.2f}"/>'
        for k in range(6):
            a = k * math.pi / 3
            s += f'<circle cx="{cx+rr*.66*math.cos(a):.1f}" cy="{cy+rr*.66*math.sin(a):.1f}" r="{rr*.12:.1f}" fill="#1a1618" opacity="{op*1.5:.2f}"/>'
    # minute ticks on the clock
    for k in range(60):
        a = -math.pi / 2 + k * math.pi / 30
        L = 8 if k % 5 == 0 else 4
        s += f'<line x1="{128+112*math.cos(a):.1f}" y1="{540+112*math.sin(a):.1f}" x2="{128+(112-L)*math.cos(a):.1f}" y2="{540+(112-L)*math.sin(a):.1f}" stroke="#c8c0b0" stroke-width="1" opacity=".5"/>'
    # floating dust in the spotlight
    for k in range(60):
        x = r.uniform(60, 540); y = r.uniform(60, 600)
        s += f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r.uniform(.6,2.2):.1f}" fill="#f4e8d0" opacity="{r.uniform(.08,.35):.2f}"/>'
    for k in range(8):
        x = r.uniform(70, 530); y = r.uniform(80, 560)
        s += f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r.uniform(8,20):.0f}" fill="#f4d8a0" opacity=".06" filter="url(#blur3)"/>'
    return s


def hair_strands():
    """Fine strands over the back hair (call inside the head offset group)."""
    s = '<clipPath id="hairclip"><path d="M176,310 C160,200 222,150 300,148 C384,150 444,206 430,320 C440,420 450,520 476,640 L404,660 C386,600 372,560 360,520 L240,520 C228,580 210,640 140,676 C128,580 160,460 176,310 Z"/></clipPath><g clip-path="url(#hairclip)">'
    r = random.Random(5)
    cols = ["#0a0405", "#1a0e0c", "#3a2420", "#5a3a30", "#7a5446", "#9a7060"]
    for k in range(150):
        side = -1 if r.random() < .5 else 1
        x0 = 300 + side * r.uniform(96, 140)
        y0 = r.uniform(250, 340)
        x1 = x0 + side * r.uniform(-10, 40)
        y1 = r.uniform(520, 660)
        amp = r.uniform(8, 18) * (1 if r.random() < .5 else -1)
        ph = r.uniform(0, math.pi)
        pts = []
        for i in range(21):
            t = i / 20
            x = x0 + (x1 - x0) * t + amp * math.sin(t * math.pi * 2.6 + ph) * t
            y = y0 + (y1 - y0) * t
            pts.append(f"{x:.1f},{y:.1f}")
        c = r.choice(cols)
        s += f'<path d="M{" L".join(pts)}" stroke="{c}" stroke-width="{r.uniform(.5,1.3):.1f}" fill="none" opacity="{r.uniform(.25,.6):.2f}"/>'
    s += '</g>'
    # glossy highlight bands where the waves turn toward the light
    for (cx, cy, side) in [(188, 380, -1), (176, 470, -1), (196, 560, -1), (416, 390, 1), (428, 480, 1), (420, 570, 1)]:
        s += f'<path d="M{cx-16},{cy} C{cx-6},{cy-8} {cx+6},{cy-8} {cx+16},{cy}" stroke="#c8a090" stroke-width="2" fill="none" opacity=".12" filter="url(#blur2)"/>'
    # curled ends
    for (cx, cy, d) in [(150, 650, -1), (182, 662, 1), (212, 640, -1), (452, 650, 1), (420, 664, -1), (392, 642, 1)]:
        s += f'<path d="M{cx},{cy-30} C{cx+d*14},{cy-14} {cx+d*12},{cy+8} {cx},{cy+8} C{cx-d*8},{cy+8} {cx-d*8},{cy-2} {cx-d*2},{cy-4}" stroke="#1e110e" stroke-width="7" fill="none" stroke-linecap="round"/>'
        s += f'<path d="M{cx},{cy-28} C{cx+d*12},{cy-14} {cx+d*10},{cy+6} {cx},{cy+6}" stroke="#7a5446" stroke-width="1.2" fill="none" opacity=".6"/>'
    return s


def neck6():
    s = '<path d="M272,400 C274,450 268,510 254,556 C282,572 318,572 346,556 C332,510 326,450 328,400 Z" fill="url(#neck5)"/>'
    o = T - 30
    s += f'<path d="M266,{440+o} C282,{478+o} 318,{478+o} 334,{440+o} L334,{468+o} C316,{500+o} 284,{500+o} 266,{468+o} Z" fill="#b07a68" opacity=".5" filter="url(#blur3)"/>'
    s += '<path d="M318,500 C324,520 332,540 344,556" stroke="#b07a68" stroke-width="6" opacity=".3" fill="none" filter="url(#blur3)"/>'
    # sternocleidomastoid hint
    s += '<path d="M282,510 C288,530 294,546 298,556 M318,510 C312,530 306,546 302,556" stroke="#c89484" stroke-width="2" fill="none" opacity=".35" filter="url(#blur1)"/>'
    # choker: velvet ribbon with gear charm and teal drop
    cy = 524
    s += f'<path d="M272,{cy} C288,{cy+9} 312,{cy+9} 328,{cy} L329,{cy+9} C312,{cy+18} 288,{cy+18} 271,{cy+9} Z" fill="#120c10"/>'
    s += f'<path d="M276,{cy+3} C290,{cy+10} 310,{cy+10} 324,{cy+3}" stroke="#6a5a68" stroke-width="1" fill="none" opacity=".7"/>'
    s += f'<path d="{gear_path(300, cy+14, 8, 8)}" fill="url(#plate)" stroke="#5a3a10" stroke-width=".8"/><circle cx="300" cy="{cy+14}" r="3" fill="#3fbf9f"/><circle cx="299" cy="{cy+13}" r="1" fill="#fff"/>'
    s += f'<path d="M300,{cy+22} l0,6" stroke="#d9b060" stroke-width="1"/><path d="M296,{cy+28} l4,9 l4,-9 Z" fill="#2aa088" stroke="#145a4a" stroke-width=".6"/><path d="M298,{cy+29} l1,4" stroke="#fff" stroke-width=".8" opacity=".7"/>'
    return s


def chest_detail():
    s = ''
    # collarbones with highlights and soft shadow
    s += '<path d="M236,586 C256,594 278,594 292,590 M364,586 C344,594 322,594 308,590" stroke="#fff6f0" stroke-width="2" fill="none" opacity=".5" transform="translate(0,-3)"/>'
    s += '<ellipse cx="300" cy="620" rx="34" ry="22" fill="#c8907c" opacity=".25" filter="url(#blur6)"/>'
    s += '<ellipse cx="270" cy="604" rx="18" ry="8" fill="#fff6ef" opacity=".35" filter="url(#blur3)"/>'
    return s


def jacket_detail():
    s = ''
    # velvet sheen on the shoulders and sleeves
    for (cx, cy, rot) in [(120, 650, -30), (480, 650, 30)]:
        s += f'<ellipse cx="{cx}" cy="{cy}" rx="60" ry="22" fill="#5ab0a8" opacity=".18" filter="url(#blur6)" transform="rotate({rot} {cx} {cy})"/>'
    # gold soutache embroidery on the jacket fronts
    for sd in (-1, 1):
        x0 = 300 + sd * 150
        s += f'<path d="M{x0},700 c{sd*12},-10 {sd*26},-6 {sd*28},6 c{sd*2},12 {-sd*12},16 {-sd*16},6 c{-sd*2},-6 {sd*4},-10 {sd*8},-6 M{x0},700 c{-sd*6},14 {sd*2},30 {sd*14},34 M{x0+sd*6},740 c{sd*10},-8 {sd*22},-4 {sd*26},6" stroke="#e0b868" stroke-width="1.6" fill="none" opacity=".8"/>'
        # brass buttons down the front edge
        for k in range(3):
            bx = 300 + sd * 138; by = 676 + k * 30
            s += f'<circle cx="{bx}" cy="{by}" r="6" fill="url(#brassBall)" stroke="#5a3a10" stroke-width=".8"/><circle cx="{bx}" cy="{by}" r="2.4" fill="none" stroke="#7a5418" stroke-width=".8"/>'
    # piping along the jacket's front edges
    s += '<path d="M168,760 C176,720 180,690 188,652 M432,760 C424,720 420,690 412,652" stroke="#e0b868" stroke-width="2.2" fill="none"/>'
    return s


def corset_detail():
    s = ''
    clip = "M188,652 C220,628 262,640 300,662 C338,640 380,628 412,652 L432,760 L168,760 Z"
    s += f'<clipPath id="corsetclip"><path d="{clip}"/></clipPath><g clip-path="url(#corsetclip)">'
    # boning seams with gold piping
    for x in (214, 256, 344, 386):
        s += f'<path d="M{x},630 C{x+(300-x)*.05},690 {x+(300-x)*.08},730 {x+(300-x)*.1},770" stroke="#2a0810" stroke-width="3" fill="none" opacity=".6"/>'
        s += f'<path d="M{x+1.5},630 C{x+1.5+(300-x)*.05},690 {x+1.5+(300-x)*.08},730 {x+1.5+(300-x)*.1},770" stroke="#d9a850" stroke-width=".9" fill="none" opacity=".7"/>'
    # roundness: sides darker, centre catches the light
    s += '<rect x="160" y="620" width="60" height="160" fill="#000" opacity=".3" filter="url(#blur6)"/><rect x="380" y="620" width="60" height="160" fill="#000" opacity=".35" filter="url(#blur6)"/>'
    s += '<ellipse cx="270" cy="700" rx="40" ry="60" fill="#e87080" opacity=".1" filter="url(#blur9)"/>'
    s += '</g>'
    # lace trim along the neckline: scallops and eyelets
    pts = []
    for i in range(41):
        t = i / 40
        if t < .5:
            u = t / .5
            x = (1-u)**3*188 + 3*(1-u)**2*u*220 + 3*(1-u)*u*u*262 + u**3*300
            y = (1-u)**3*652 + 3*(1-u)**2*u*628 + 3*(1-u)*u*u*640 + u**3*662
        else:
            u = (t - .5) / .5
            x = (1-u)**3*300 + 3*(1-u)**2*u*338 + 3*(1-u)*u*u*380 + u**3*412
            y = (1-u)**3*662 + 3*(1-u)**2*u*640 + 3*(1-u)*u*u*628 + u**3*652
        pts.append((x, y))
    for (x, y) in pts[:-1]:
        s += f'<circle cx="{x:.1f}" cy="{y-4:.1f}" r="4.2" fill="none" stroke="#f0e6d8" stroke-width="1.1" opacity=".85"/>'
        s += f'<circle cx="{x:.1f}" cy="{y-5:.1f}" r="1" fill="#f0e6d8" opacity=".7"/>'
    s += '<path d="M188,652 C220,628 262,640 300,662 C338,640 380,628 412,652" stroke="#e8c470" stroke-width="3" fill="none"/>'
    # rivets along the top edge
    for (x, y) in pts[2:-2:4]:
        s += f'<circle cx="{x:.1f}" cy="{y+5:.1f}" r="1.8" fill="url(#brassBall)"/>'
    # front-centre lacing below the gears
    for k in range(4):
        y = 724 + k * 9
        s += f'<path d="M292,{y} L308,{y+9} M308,{y} L292,{y+9}" stroke="#e8c470" stroke-width="1.4"/>'
        s += f'<circle cx="290" cy="{y}" r="2" fill="#1a0a0a" stroke="#d9a850" stroke-width=".8"/><circle cx="310" cy="{y}" r="2" fill="#1a0a0a" stroke="#d9a850" stroke-width=".8"/>'
    return s


def gear_shine():
    """Specular glints on the corset gears."""
    s = ''
    for (cx, cy, r) in [(222, 676, 20), (300, 700, 26), (286, 742, 16), (380, 672, 15)]:
        s += f'<path d="M{cx-r*.7:.1f},{cy-r*.3:.1f} A{r*.75:.1f},{r*.75:.1f} 0 0,1 {cx-r*.1:.1f},{cy-r*.75:.1f}" stroke="#fff6d0" stroke-width="2" fill="none" opacity=".7" stroke-linecap="round"/>'
        s += f'<circle cx="{cx+3}" cy="{cy+3}" r="{r+2}" fill="#000" opacity=".25" filter="url(#blur2)"/>'
    return s


def hat_detail():
    """Inside the hat's rotate group."""
    s = ''
    r = random.Random(9)
    # brushed metal lines on the crown
    for k in range(26):
        x = 250 + k * 4 + r.uniform(-1, 1)
        s += f'<path d="M{x:.1f},{70+r.uniform(0,6):.1f} L{x+(x-300)*.06:.1f},{150}" stroke="{"#fff0b0" if k%3 else "#6a4a10"}" stroke-width=".6" opacity=".22"/>'
    # rim highlight + top cap engraving
    s += '<ellipse cx="300" cy="64" rx="40" ry="7" fill="none" stroke="#a87a28" stroke-width="1.2"/>'
    s += f'<path d="{gear_path(300, 64, 12, 8)}" fill="none" stroke="#8a6418" stroke-width="1" transform="matrix(1 0 0 .25 0 48)"/>'
    s += '<path d="M190,186 C230,206 370,206 410,186" stroke="#fff2c0" stroke-width="2" fill="none" opacity=".6"/>'
    # rivets around the brim
    for k in range(18):
        a = math.pi * (0.05 + 0.9 * k / 17)
        s += f'<circle cx="{300-106*math.cos(a):.1f}" cy="{186+20*math.sin(a):.1f}" r="1.6" fill="#6a4a10"/>'
    # small gear and chain on the side of the crown
    s += f'<path d="{gear_path(350, 120, 11, 8)}" fill="url(#plate)" stroke="#5a3a10" stroke-width=".8"/><circle cx="350" cy="120" r="3" fill="#5a3a10"/>'
    for k in range(12):
        t = k / 11
        x = 352 + t * 40; y = 130 + 34 * math.sin(t * math.pi) + t * 30
        s += f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="2.6" ry="1.6" fill="none" stroke="#e0b868" stroke-width="1" transform="rotate({k*40} {x:.1f} {y:.1f})"/>'
    # goggle strap buckle
    s += '<rect x="352" y="162" width="10" height="12" rx="1" fill="none" stroke="#e0b868" stroke-width="1.6"/>'
    return s


def earrings():
    """Inside the head group, after the hair."""
    s = ''
    for (x, y) in ((214, 374), (388, 374)):
        s += f'<circle cx="{x}" cy="{y}" r="3" fill="url(#brassBall)"/><path d="M{x},{y+3} l0,10" stroke="#d9b060" stroke-width="1.2"/>'
        s += f'<path d="{gear_path(x, y+19, 7, 7)}" fill="url(#plate)" stroke="#5a3a10" stroke-width=".7"/><circle cx="{x}" cy="{y+19}" r="2.6" fill="#3fbf9f"/>'
        s += f'<path d="M{x},{y+26} l0,6" stroke="#d9b060" stroke-width="1"/><path d="M{x-4},{y+32} l4,10 l4,-10 Z" fill="#2aa088" stroke="#145a4a" stroke-width=".6"/>'
    return s
