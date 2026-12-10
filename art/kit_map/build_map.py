# Castle Guards 키트 부품으로 우리 맵(세로 720x960, 위=적, 아래=아군, 가운데 강+다리 2개)을 조립
from PIL import Image, ImageDraw, ImageFilter
import random, colorsys
import numpy as np
P="/mnt/user-data/uploads/게임용 아트/castle_guards/Png/Hud and Gameplay Area/"
import sys
W,H=(int(sys.argv[1]),int(sys.argv[2])) if len(sys.argv)>2 else (720,960)
OUTP=sys.argv[3] if len(sys.argv)>3 else 'art/kit_map/map_kit.png'
SX=W/720
GR=(140,198,63); GRL=(161,216,74); SAND=(255,209,159); SANDE=(236,170,110)
WAT=(41,171,226); WATL=(118,214,240); SHORE=(250,214,160)
BR=(227,120,64); BRD=(160,78,40); OUT=(60,48,40)
rnd=random.Random(7)
m=Image.new("RGBA",(W,H),GR+(255,)); d=ImageDraw.Draw(m)
# 밝은 잔디 블록(키트처럼 각진 패치)
for _ in range(26):
    x=rnd.randrange(0,W-60); y=rnd.randrange(0,H-60); w=int(rnd.randrange(40,110)*SX); h=int(rnd.randrange(30,80)*SX)
    d.rectangle((x,y,x+w,y+h),fill=GRL)
# 강 (계단형 가장자리)
ry0,ry1=H//2-round(40*SX),H//2+round(40*SX)
def river_edge(y,sign):
    pts=[]; x=0
    while x<W:
        step=rnd.choice([40,60,80]); off=rnd.choice([0,0,6,-6,10])
        pts.append((x,y+sign*off,min(W,x+step))); x+=step
    return pts
top=river_edge(ry0,1); bot=river_edge(ry1,1)
for x0,y,x1 in top: d.rectangle((x0,y-8,x1,ry1),fill=SHORE)
for x0,y,x1 in bot: d.rectangle((x0,ry0,x1,y+8),fill=SHORE)
for x0,y,x1 in top: d.rectangle((x0,y-2,x1,ry1),fill=WATL)
for x0,y,x1 in bot: d.rectangle((x0,ry0,x1,y+2),fill=WATL)
for x0,y,x1 in top: d.rectangle((x0,y+6,x1,ry1),fill=WAT)
for x0,y,x1 in bot: d.rectangle((x0,ry0,x1,y-6),fill=WAT)
# 길: 성 → 탑 → 다리 (모래길 + 진한 테두리)
lanes=[round(190*SX),round(515*SX)]; CX=W//2
EY=round(150*SX); AY=H-round(150*SX)
def road(pts,w=34):
    w=round(w*SX)
    for wd,col in [(w+8,SANDE),(w,SAND)]:
        for a,b in zip(pts,pts[1:]): d.line((a,b),fill=col,width=wd)
        for p in pts: d.rectangle((p[0]-wd//2,p[1]-wd//2,p[0]+wd//2,p[1]+wd//2),fill=col)
for lx in lanes:
    road([(CX,EY),(lx,EY),(lx,ry0-10)]); road([(lx,ry1+10),(lx,AY),(CX,AY)])
road([(CX,EY-round(90*SX)),(CX,EY)]); road([(CX,AY),(CX,AY+round(90*SX))])
# 다리
for lx in lanes:
    x0,x1=lx-round(30*SX),lx+round(30*SX); y0,y1=ry0-14,ry1+14
    d.rectangle((x0-3,y0-3,x1+3,y1+3),fill=OUT); d.rectangle((x0,y0,x1,y1),fill=BR)
    for y in range(y0+8,y1,10): d.line((x0,y,x1,y),fill=BRD,width=2)
    for xx in (x0,x1): d.rectangle((xx-5,y0-6,xx+5,y1+6),fill=BRD); d.rectangle((xx-5,y0-6,xx+5,y1+6),outline=OUT,width=2)
# 나무: 가장자리 + 강가
T1=Image.open(P+"Tree.png").convert("RGBA"); T2=Image.open(P+"Tree2.png").convert("RGBA")
def tree(x,y,s=0.42,t=None):
    t=t or T1; s=s*SX; t=t.resize((round(t.width*s),round(t.height*s)),Image.LANCZOS); m.alpha_composite(t,(int(x-t.width/2),int(y-t.height)))
spots=[]
for y in range(int(30*SX),H,int(46*SX)):
    for x in (rnd.randrange(int(8*SX),int(40*SX)),rnd.randrange(W-int(40*SX),W-int(8*SX))): spots.append((x,y))
for _ in range(16):
    x=rnd.choice([int(rnd.randrange(60,130)*SX),int(rnd.randrange(250,320)*SX),int(rnd.randrange(400,470)*SX),int(rnd.randrange(590,660)*SX)]); y=rnd.choice([rnd.randrange(ry0-int(110*SX),ry0-int(20*SX)),rnd.randrange(ry1+int(20*SX),ry1+int(120*SX))])
    spots.append((x,y))
for x,y in sorted(spots,key=lambda p:p[1]): tree(x,y,rnd.choice([0.36,0.42,0.48]),T1 if rnd.random()<0.85 else T2)
# 성/탑 (Castle.png에서 본성 + 작은 탑을 분리)
C=Image.open(P+"Castle.png").convert("RGBA")
keep=C; small=C.crop((238,378,372,578))
def recolor_blue(img):
    a=np.array(img).astype(float)/255; r,g,b,al=a[...,0],a[...,1],a[...,2],a[...,3]
    out=a.copy()
    import colorsys as cs
    h,s,v=np.vectorize(cs.rgb_to_hsv)(r,g,b)
    mask=(s>0.45)&(al>0)&((h<0.12)|(h>0.95))
    h2=np.where(mask,0.60,h); rr,gg,bb=np.vectorize(cs.hsv_to_rgb)(h2,s,v)
    out[...,0],out[...,1],out[...,2]=rr,gg,bb
    return Image.fromarray((out*255).astype(np.uint8),"RGBA")
def place(img,cx,by,s):
    s=s*SX; t=img.resize((round(img.width*s),round(img.height*s)),Image.LANCZOS); m.alpha_composite(t,(int(cx-t.width/2),int(by-t.height)))
# 적(위, 붉은 지붕 그대로) / 아군(아래, 파란 지붕)
place(keep,CX,EY+round(50*SX),0.36); place(small,lanes[0],EY+round(150*SX),0.5); place(small,lanes[1],EY+round(150*SX),0.5)
kb=recolor_blue(keep); sb=recolor_blue(small)
place(sb,lanes[0],AY-round(10*SX),0.5); place(sb,lanes[1],AY-round(10*SX),0.5); place(kb,CX,AY+round(140*SX),0.36)
m.save(OUTP); print("ok")
