#!/usr/bin/env python3
"""Genera los fondos de ui/assets. Se ejecuta desde la raíz del proyecto."""
import random
MODES=[("",1,"#a964f7","#5fd8ea","#ff9476","#5a62e6","#ffc2a8","#b6f3fb"),
       ("-light",1.5,"#b07cf2","#3fd0de","#ff9d86","#7f93ee","#ff9a6e","#35c3d6")]
for SUF,FILL,V,C,K,I,D1,D2 in MODES:
    random.seed(7)
    def seg(p): return " C"+" ".join(f"{x:.1f} {y:.1f}" for x,y in p)
    def d(p): return f"M{p[0][0]:.1f} {p[0][1]:.1f}"+"".join(seg(p[i:i+3]) for i in range(1,len(p),3))
    def lerp(a,b,t): return [(x+(u-x)*t,y+(v-y)*t) for (x,y),(u,v) in zip(a,b)]
    def between(a,b): 
        r=b[::-1]; return d(a)+f" L{r[0][0]:.1f} {r[0][1]:.1f}"+"".join(seg(r[i:i+3]) for i in range(1,len(r),3))+" Z"
    def grad(id,p,q,stops): return f'<linearGradient id="{id}" gradientUnits="userSpaceOnUse" x1="{p[0]}" y1="{p[1]}" x2="{q[0]}" y2="{q[1]}">'+"".join(f'<stop offset="{o}" stop-color="{c}" stop-opacity="{s}"/>' for o,c,s in stops)+'</linearGradient>'
    # velo: capas apiladas, más densas junto al borde luminoso
    def veil(id,a,b,stops,strength=.06,n=9):
        o=grad(id,a[0],a[-1],stops)
        strength*=FILL
        for i in range(1,n+1): o+=f'<path d="{between(a,lerp(a,b,(i/n)**1.5))}" fill="url(#{id})" fill-opacity="{strength}"/>'
        for w,op in((16,.07),(7,.14),(2,.95)): o+=f'<path d="{d(a)}" fill="none" stroke="url(#{id})" stroke-width="{w}" stroke-opacity="{op}"/>'
        return o+f'<path d="{d(b)}" fill="none" stroke="url(#{id})" stroke-width="1.2" stroke-opacity=".45"/>\n'
    def at(p,t):
        n=(len(p)-1)//3; s=min(int(t*n),n-1); u=t*n-s; q=p[s*3:s*3+4]; c=[(1-u)**3,3*u*(1-u)**2,3*u*u*(1-u),u**3]
        return sum(k*x for k,(x,_) in zip(c,q)),sum(k*y for k,(_,y) in zip(c,q))
    def dust(a,b,n,color,lo,hi):
        o=""
        for _ in range(n):
            x,y=at(lerp(a,b,random.random()**2*.8),random.uniform(lo,hi)); o+=f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{random.uniform(.6,1.7):.1f}" fill="{color}" fill-opacity="{random.uniform(.3,.9):.2f}"/>'
        return o
    def save(n,b): open(f"ui/assets/{n}{SUF}.svg","w").write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 1000" preserveAspectRatio="xMidYMid slice">\n{b}</svg>\n')
    a1=[(1130,-90),(1250,80),(1240,290),(1060,400),(900,500),(720,480),(590,620),(470,750),(420,900),(470,1090)]
    b1=[(1230,-90),(1330,120),(1290,330),(1110,450),(930,560),(760,550),(640,670),(540,770),(500,920),(570,1090)]
    a2=[(1380,-90),(1440,130),(1340,330),(1120,440),(930,530),(700,560),(520,660),(330,770),(210,900),(170,1090)]
    b2=[(1560,-90),(1580,170),(1420,400),(1150,500),(950,590),(740,620),(580,720),(430,820),(320,940),(300,1090)]
    a3=[(1690,300),(1600,470),(1400,560),(1180,590),(960,620),(800,640),(620,740),(470,830),(330,900),(300,1090)]
    b3=[(1690,480),(1560,620),(1400,660),(1190,670),(980,690),(820,720),(680,800),(560,870),(450,960),(430,1090)]
    save("ribbons",
     veil("a",a1,b1,[(0,I,.5),(.25,V,1),(.5,I,.8),(.72,V,1),(.88,C,1),(1,C,.5)])+
     veil("b",a2,b2,[(0,I,.2),(.22,V,.6),(.4,K,1),(.58,V,.8),(.75,K,1),(.9,V,.8),(1,I,.2)],.045)+
     veil("c",a3,b3,[(0,C,.3),(.28,C,1),(.55,I,.8),(.75,V,.8),(1,C,.6)],.05)+
     dust(a2,b2,130,D1,.2,.5)+dust(a2,b2,90,D1,.66,.95)+dust(a3,b3,120,D2,.1,.5))
    def threads(id,a,b,n,c): 
        return grad(id,a[0],a[-1],[(0,c,0),(.35,c,.55),(.7,c,.5),(1,c,0)])+f'<path d="{" ".join(d(lerp(a,b,i/n)) for i in range(n+1))}" fill="none" stroke="url(#{id})" stroke-width="1"/>\n'
    save("threads",
     threads("t",[(520,-60),(760,60),(940,160),(1020,400)],[(760,-60),(900,40),(1030,180),(1040,400)],12,I)+
     threads("u",[(-60,420),(240,360),(460,520),(800,560),(1120,600),(1300,440),(1660,520)],[(-60,760),(200,480),(470,560),(820,590),(1150,620),(1330,700),(1660,820)],16,C)+
     threads("v",[(560,700),(560,820),(640,940),(900,1080)],[(590,700),(620,800),(760,900),(1240,1080)],14,V))
    # anillos: la banda entre dos elipses desplazadas, más luminosa donde se estrecha
    def ell(cx,cy,rx,ry): return f"M{cx-rx:.1f} {cy:.1f} a{rx:.1f} {ry:.1f} 0 1 0 {2*rx:.1f} 0 a{rx:.1f} {ry:.1f} 0 1 0 {-2*rx:.1f} 0 Z"
    def ring(id,cx,cy,rx,ry,w,rot,stops,ox,oy):
        o=grad(id,(cx-rx,cy-ry),(cx+rx,cy+ry),stops)+f'<g transform="rotate({rot} {cx} {cy})">'
        for i in range(1,8):
            k=i/7; o+=f'<path fill-rule="evenodd" d="{ell(cx,cy,rx,ry)} {ell(cx+ox*k,cy+oy*k,rx-w*k,ry-w*k)}" fill="url(#{id})" fill-opacity="{.05*FILL:.3f}"/>'
        out,inn=ell(cx,cy,rx,ry),ell(cx+ox,cy+oy,rx-w,ry-w)
        for p,lw,op in((out,14,.07),(out,6,.14),(out,2,.9),(inn,1.3,.6)): o+=f'<path d="{p}" fill="none" stroke="url(#{id})" stroke-width="{lw}" stroke-opacity="{op}"/>'
        return o+"</g>\n"
    save("rings",
     ring("r",800,520,262,250,44,0,[(0,C,.9),(.3,V,.7),(.6,I,.6),(.82,V,1),(1,C,1)],8,-6)+
     ring("s",800,520,400,170,46,-24,[(0,V,.9),(.25,C,.9),(.5,I,.5),(.8,C,1),(1,V,.8)],-10,5))

    def mesh(id,a,b,n,op): return f'<path d="{" ".join(d(lerp(a,b,i/n)) for i in range(1,n))}" fill="none" stroke="url(#{id})" stroke-opacity="{op}"/>\n'
    def pebble(id,p,c1,c2):
        o=f'<radialGradient id="{id}f" cx=".55" cy=".5" r=".62"><stop offset=".35" stop-color="{c1}" stop-opacity=".03"/><stop offset="1" stop-color="{c2}" stop-opacity="{min(.34*FILL,.5):.2f}"/></radialGradient><linearGradient id="{id}" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{c1}"/><stop offset="1" stop-color="{c2}"/></linearGradient><path d="{p}" fill="url(#{id}f)"/>'
        for w,op in((14,.06),(6,.12),(1.8,.8)): o+=f'<path d="{p}" fill="none" stroke="url(#{id})" stroke-width="{w}" stroke-opacity="{op}"/>'
        return o+"\n"
    # Cintas que se cruzan: la principal cambia de lado en cada curva.
    va=[(330,-80),(180,160),(330,360),(560,500),(800,640),(1080,520),(1230,760),(1310,890),(1420,960),(1700,980)]
    vb=[(600,-80),(560,120),(330,200),(420,420),(520,650),(960,560),(1120,640),(1300,740),(1330,800),(1700,800)]
    ca=[(-80,420),(160,420),(210,640),(420,720),(640,800),(900,560),(1080,640),(1260,720),(1160,960),(1040,1100)]
    cb=[(-80,540),(120,520),(260,760),(470,690),(700,600),(960,640),(1180,720),(1380,800),(1300,980),(1220,1100)]
    ea=[(900,-80),(860,80),(700,140),(600,260),(500,380),(560,520),(720,620),(860,700),(980,700),(1100,690)]
    eb=[(1180,-80),(1100,120),(800,120),(640,290),(540,400),(580,520),(730,610),(860,690),(980,695),(1100,690)]
    save("flow-violet",
     veil("a",va,vb,[(0,V,.35),(.22,V,1),(.42,C,1),(.6,I,.8),(.76,K,1),(.88,V,1),(1,V,.2)],.055)+mesh("a",va,vb,16,.12)+
     dust(va,vb,110,D1,.55,.85)+dust(va,vb,70,D2,.1,.45))
    save("flow-cyan",
     veil("b",ca,cb,[(0,C,.5),(.28,K,1),(.5,V,.7),(.75,C,1),(1,C,.1)],.05)+mesh("b",ca,cb,12,.1)+
     veil("c",ea,eb,[(0,C,.05),(.3,C,.8),(.65,I,.8),(1,C,.05)],.035)+mesh("c",ea,eb,18,.2)+dust(ca,cb,80,D1,.15,.45))
    save("pebbles",
     pebble("p","M1010 150 C1060 120 1080 60 1130 50 C1190 40 1200 120 1160 165 C1120 210 1020 220 1000 190 C990 172 998 158 1010 150 Z",V,C)+
     pebble("q","M1290 330 C1370 290 1480 340 1530 430 C1570 500 1600 560 1560 590 C1510 620 1470 560 1440 510 C1400 440 1330 440 1295 410 C1265 385 1265 345 1290 330 Z",V,K)+
     pebble("r","M70 690 C130 660 170 720 200 780 C225 830 300 840 310 890 C316 930 250 945 200 915 C130 875 120 820 75 780 C40 750 40 706 70 690 Z",K,C))
