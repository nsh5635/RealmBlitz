# 로얄 비교 반영안: 아이폰 17 Pro Max 1320x2868 전체 화면
# 1) 상단 띠 제거(맵 위 겹침 HUD) 2) 성·탑 로얄 비율 3) 전장 안 나무 제거·은은한 길·체크 잔디 4) 큰 건물+체력숫자/레벨 5) 얼굴 클로즈업 카드
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import glob, random, numpy as np, colorsys
F=lambda s: ImageFont.truetype("MaplestoryBold.otf",s)
BS="/mnt/user-data/uploads/게임용 아트/fantasy_army/Battle Siege/Png/"
CG="/mnt/user-data/uploads/게임용 아트/castle_guards/Png/Hud and Gameplay Area/"
W,H=1320,2868; BAR=int(H*0.82)
P=lambda r: int(H*r)
L=[int(W*0.20),int(W*0.80)]; CX=W//2
EK,ET,RV,OT,OK=P(.18),P(.25),P(.46),P(.62),P(.69)   # 적 성, 적 탑, 강, 우리 탑, 우리 성 (건물 중심)
FX0,FX1,FY0,FY1=60,W-60,P(.115),P(.775)               # 전장 사각형
rnd=random.Random(3)
g=Image.new("RGBA",(W,H),(74,120,52,255)); d=ImageDraw.Draw(g)
# 바깥: 짙은 숲 바닥
d.rectangle((0,0,W,BAR),fill=(70,118,50))
# 전장: 체크무늬 잔디
G1,G2=(150,204,72),(140,196,64); T=66
for y in range(FY0,FY1,T):
    for x in range(FX0,FX1,T):
        d.rectangle((x,y,min(x+T,FX1),min(y+T,FY1)),fill=G1 if ((x-FX0)//T+(y-FY0)//T)%2==0 else G2)
# 성 자리 돌출부(로얄처럼 가운데 위아래가 튀어나옴)
for y0,y1 in [(FY0-P(.05),FY0),(FY1,FY1+P(.05))]:
    for y in range(y0,y1,T):
        for x in range(CX-200,CX+200,T):
            d.rectangle((x,y,min(x+T,CX+200),min(y+T,y1)),fill=G1 if ((x-CX)//T+(y-y0)//T)%2==0 else G2)
# 테두리 그림자
d.rectangle((FX0-6,FY0-6,FX1+6,FY1+6),outline=(60,95,40),width=10)
# 은은한 길(진한 잔디) : 탑 → 다리
LANE=(122,176,56)
for lx in L:
    d.rectangle((lx-48,ET,lx+48,OT),fill=LANE)
d.rectangle((CX-48,EK,CX+48,ET-40),fill=LANE); d.rectangle((CX-48,OT+40,CX+48,OK),fill=LANE)
for lx in L:
    d.rectangle((min(lx,CX)-0,ET-48,max(lx,CX),ET+48),fill=LANE) if False else None
# 강
RH=70; d.rectangle((0,RV-RH//2-10,W,RV+RH//2+10),fill=(250,214,160)); d.rectangle((0,RV-RH//2-4,W,RV+RH//2+4),fill=(118,214,240)); d.rectangle((0,RV-RH//2+6,W,RV+RH//2-6),fill=(41,171,226))
# 다리
for lx in L:
    x0,x1,y0,y1=lx-66,lx+66,RV-90,RV+90
    d.rectangle((x0-5,y0-5,x1+5,y1+5),fill=(60,48,40)); d.rectangle((x0,y0,x1,y1),fill=(227,120,64))
    for y in range(y0+14,y1,18): d.line((x0,y,x1,y),fill=(170,82,42),width=4)
    for xx in (x0,x1): d.rectangle((xx-9,y0-10,xx+9,y1+10),fill=(160,78,40),outline=(60,48,40),width=3)
# 바깥 숲 (전장 밖에만)
T1=Image.open(CG+"Tree.png").convert("RGBA"); T2=Image.open(CG+"Tree2.png").convert("RGBA")
def tree(x,y,s,t): t=t.resize((round(t.width*s),round(t.height*s)),Image.LANCZOS); g.alpha_composite(t,(int(x-t.width/2),int(y-t.height)))
spots=[]
for y in range(-40,BAR+60,70):
    for x in (rnd.randrange(-10,40),rnd.randrange(W-40,W+10)): spots.append((x,y))
for x in range(-20,W+40,95):
    if not (CX-230<x<CX+230):
        spots.append((x,FY0-rnd.randrange(10,60))); spots.append((x,FY0-rnd.randrange(110,170)))
        spots.append((x,FY1+rnd.randrange(130,190))); spots.append((x,BAR+40))
for x in range(-20,W+40,110): spots.append((x,rnd.randrange(60,140)))
for x,y in sorted(spots,key=lambda p:p[1]): tree(x,y,rnd.choice([0.75,0.85,0.95]),T1 if rnd.random()<0.85 else T2)
# 건물: 크게, 단순하게
C=Image.open(CG+"Castle.png").convert("RGBA"); small=C.crop((238,378,372,578))
def blue(img):
    a=np.array(img).astype(float)/255; r,gg,b,al=a[...,0],a[...,1],a[...,2],a[...,3]
    h,s,v=np.vectorize(colorsys.rgb_to_hsv)(r,gg,b); m=(s>0.45)&(al>0)&((h<0.12)|(h>0.95))
    rr,g2,bb=np.vectorize(colorsys.hsv_to_rgb)(np.where(m,0.60,h),s,v); a[...,0],a[...,1],a[...,2]=rr,g2,bb
    return Image.fromarray((a*255).astype(np.uint8),"RGBA")
def place(img,cx,cy,w):
    t=img.resize((w,round(img.height*w/img.width)),Image.LANCZOS); g.alpha_composite(t,(cx-t.width//2,cy-t.height//2)); return t.height
blds=[]
blds.append(("r",CX,EK,place(C,CX,EK,330))); blds+= [("r",x,ET,place(small,x,ET,190)) for x in L]
cb,sb=blue(C),blue(small)
blds+= [("b",x,OT,place(sb,x,OT,190)) for x in L]; blds.append(("b",CX,OK,place(cb,CX,OK,330)))
def badge(x,y):
    d.polygon([(x,y+8),(x+10,y),(x+20,y+8),(x+30,y),(x+40,y+8),(x+40,y+44),(x,y+44)],fill=(250,200,40),outline=(90,60,20)); d.text((x+11,y+6),"2",font=F(32),fill=(90,60,20))
def bhp(x,y,hp,col):
    badge(x-110,y-6); d.rounded_rectangle((x-64,y,x+120,y+34),10,fill=(40,32,28)); d.rounded_rectangle((x-60,y+4,x-60+int(176*hp/1512),y+30),8,fill=col)
    d.text((x-56,y-8),str(hp),font=F(36),fill=(255,255,255),stroke_width=4,stroke_fill=(40,32,28))
for team,x,y,h in blds:
    col=(236,70,90) if team=="r" else (70,160,240)
    hp=1512 if (x!=CX) else 2400
    yy=y-h//2-46 if team=="r" else y+h//2+8
    if team=="r" and x==CX: yy=y-h//2-50
    bhp(x,yy,hp if x!=CX else 2400,col)
# 유닛
def T(n,l): i=Image.open(glob.glob(BS+f"Troops/{n}/{n} Lv{l}/Idle/*.png")[0]).convert("RGBA"); return i.crop(i.getbbox())
def E(n): i=Image.open(glob.glob(BS+f"Enemies/E{n}/Idle/*.png")[0]).convert("RGBA"); return i.crop(i.getbbox())
S=0.8; U=[]
def put(img,x,y,team,hp=1.0,sc=S): U.append((y,x,team,hp,img.resize((round(img.width*sc),round(img.height*sc)),Image.LANCZOS)))
put(E(6),L[1]+20,RV-150,"r",0.8,1.0); put(E(1),L[0]+40,RV-170,"r",0.7); put(E(4),L[0]+190,RV-330,"r")
put(E(7),L[0]+10,RV+230,"r",0.5); put(E(2),L[0]+150,RV+280,"r"); put(E(3),L[1]-40,RV+250,"r",0.4)
put(T("Guard",1),L[0]+40,RV+420,"b",0.9); put(T("Swordman",0),L[0]+220,RV+470,"b"); put(T("Paladin",2),L[1]-60,RV+380,"b",0.7)
put(T("Pikeman",1),CX+40,RV+560,"b"); put(T("Archer",0),L[1]+90,OT-120,"b"); put(T("Mage",2),L[0]-90,OT-110,"b",0.6)
for y,x,team,hp,im in sorted(U,key=lambda u:u[0]):
    col=(70,160,240) if team=="b" else (236,70,90)
    rw=int(min(max(im.width*0.6,60),220))
    r=Image.new("RGBA",(rw+30,32),(0,0,0,0)); ImageDraw.Draw(r).ellipse((2,2,rw+27,29),fill=(0,0,0,50),outline=col+(230,),width=5)
    g.alpha_composite(r,(int(x-r.width/2),int(y-18))); g.alpha_composite(im,(int(x-im.width/2),int(y-im.height)))
    bw=80; yb=y-im.height-16
    d.rounded_rectangle((x-bw/2-3,yb,x+bw/2+3,yb+14),5,fill=(40,32,28)); d.rounded_rectangle((x-bw/2,yb+3,x-bw/2+int(bw*hp),yb+11),4,fill=col)
# 상단 겹침 HUD (안전영역 아래)
d.text((90,62),"9:41",font=F(46),fill=(255,255,255),stroke_width=3,stroke_fill=(0,0,0)); d.rounded_rectangle((W//2-190,36,W//2+190,140),52,fill=(0,0,0))
y0=200
d.text((40,y0),"고블린 족장",font=F(58),fill=(255,110,120),stroke_width=6,stroke_fill=(50,20,30))
d.text((40,y0+76),"Lv.31  ·  트로피 1,240",font=F(38),fill=(255,255,255),stroke_width=5,stroke_fill=(30,30,30))
d.rounded_rectangle((W-300,y0-10,W-30,y0+140),18,fill=(20,20,24,220),outline=(255,255,255),width=3)
d.text((W-245,y0),"남은 시간",font=F(32),fill=(220,220,220)); d.text((W-262,y0+42),"1:48",font=F(78),fill=(255,255,255))
# 점수(부순 탑) 왼쪽 가운데
for i,(c,txt) in enumerate([((236,70,90),"0"),((70,160,240),"1")]):
    yy=RV-110+i*120; d.rounded_rectangle((20,yy,110,yy+90),16,fill=(20,20,24),outline=c,width=5); d.text((48,yy+10),txt,font=F(60),fill=c)
# 하단 카드 바
d.rectangle((0,BAR,W,H),fill=(36,92,190)); d.rectangle((0,BAR,W,BAR+10),fill=(70,140,230)); d.rectangle((0,BAR,230,H),fill=(30,78,165))
def portrait(img):
    # 머리·어깨 클로즈업: 몸통 중심(알파 가중 중앙값) 기준 정사각형
    a=np.array(img)[...,3]; h=img.height; band=a[int(h*0.2):int(h*0.6)]
    xs=np.nonzero(band)[1]; cx=int(np.median(xs)) if len(xs) else img.width//2
    s=int(h*0.7); x0=max(0,cx-s//2)
    return img.crop((x0,0,x0+s,s))
cw,ch=236,286; x0=270
cards=[("Guard",1,3,(120,170,230)),("Archer",0,3,(150,200,120)),("Pikeman",1,3,(230,180,110)),("Paladin",2,5,(200,140,220))]
for i,(n,l,cost,bg) in enumerate(cards):
    x=x0+i*(cw+22); y=BAR+40
    d.rounded_rectangle((x,y,x+cw,y+ch),22,fill=(40,40,48))
    card=Image.new("RGBA",(cw-16,ch-16),bg+(255,)); cd=ImageDraw.Draw(card)
    for k in range(0,ch,24): cd.line((0,k,cw,k-60),fill=tuple(min(255,c+18) for c in bg),width=10)
    p=portrait(T(n,l)); sc=(cw-16)/p.width; p=p.resize((round(p.width*sc),round(p.height*sc)),Image.LANCZOS)
    card.alpha_composite(p,(0,6))
    mask=Image.new("L",card.size,0); ImageDraw.Draw(mask).rounded_rectangle((0,0,card.width,card.height),16,fill=255)
    g.paste(card,(x+8,y+8),mask)
    cx_,cy_=x+cw//2,y+ch-6
    d.ellipse((cx_-44,cy_-44,cx_+44,cy_+44),fill=(200,60,220),outline=(255,255,255),width=5); d.text((cx_-17,cy_-40),str(cost),font=F(66),fill=(255,255,255),stroke_width=4,stroke_fill=(90,20,110))
d.text((50,BAR+60),"다음:",font=F(44),fill=(255,255,255))
p=portrait(T("Mage",2)); p.thumbnail((136,170)); d.rounded_rectangle((40,BAR+130,190,BAR+320),16,fill=(150,120,200),outline=(255,255,255),width=4); g.alpha_composite(p,(115-p.width//2,BAR+142))
d.rounded_rectangle((40,BAR+340,190,BAR+400),20,fill=(120,200,80),outline=(255,255,255),width=4); d.text((58,BAR+346),"자동ON",font=F(36),fill=(255,255,255))
# 마나 바
by=BAR+392
d.rounded_rectangle((x0,by,W-40,by+60),26,fill=(20,30,60)); d.rounded_rectangle((x0+6,by+6,x0+6+int((W-52-x0)*0.8),by+54),22,fill=(220,70,230))
for t in range(1,10): xx=x0+6+t*(W-52-x0)//10; d.line((xx,by+6,xx,by+54),fill=(20,30,60),width=4)
d.ellipse((x0-60,by-30,x0+60,by+90),fill=(220,70,230),outline=(255,255,255),width=5); d.text((x0-24,by-8),"8",font=F(70),fill=(255,255,255),stroke_width=4,stroke_fill=(90,20,110))
d.text((x0+80,by+62),"최대: 10",font=F(34),fill=(255,220,250))
d.rounded_rectangle((W//2-180,H-40,W//2+180,H-28),6,fill=(230,230,230))
g.convert("RGB").save("/mnt/user-data/outputs/eldoria_battle_v2_17promax.png"); print("ok")
