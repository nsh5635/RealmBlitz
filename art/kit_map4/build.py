# v3: 진영별 성(돌 성 vs 고블린 나무 요새) + 진영별 장식 + 구름 그림자 + 성 위치 위로: 아이폰 17 Pro Max 1320x2868 전체 화면
# 1) 상단 띠 제거(맵 위 겹침 HUD) 2) 성·탑 로얄 비율 3) 전장 안 나무 제거·은은한 길·체크 잔디 4) 큰 건물+체력숫자/레벨 5) 얼굴 클로즈업 카드
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import glob, random, numpy as np, colorsys
F=lambda s: ImageFont.truetype("MaplestoryBold.otf",s)
BS="/mnt/user-data/uploads/게임용 아트/fantasy_army/Battle Siege/Png/"
CG="/mnt/user-data/uploads/게임용 아트/castle_guards/Png/Hud and Gameplay Area/"
W,H=1320,2868; BAR=int(H*0.86)
P=lambda r: int(H*r)
L=[int(W*0.21),int(W*0.79)]; CX=W//2
DY=.045
EK,ET,RV,OT,OK=P(.038+DY),P(.215+DY),P(.46+DY),P(.648+DY),P(.722+DY)   # 적 성, 적 탑, 강, 우리 탑, 우리 성 (건물 중심)
FX0,FX1,FY0,FY1=130,W-130,P(.115+DY),P(.775+DY)               # 전장 사각형
rnd=random.Random(3)
def PT(y): return min(1,max(0,(y-P(.05))/(P(.80)-P(.05))))
def PERSP(y): return 0.76+0.30*PT(y)          # 크기 원근: 위 0.76 → 아래 1.06
def UPERSP(y): return 0.76+0.50*PT(y)**1.4  # 유닛 원근: 위 0.76 → 아래 1.26 (가까울수록 더 빨리 커짐)
def SXF(y): return 0.74+0.26*PT(y)            # 땅 가로 원근: 위가 좁은 사다리꼴
def WX(x,y): return CX+(x-CX)*SXF(y)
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
# 5) 진영별 바닥 꾸밈
fr=random.Random(11)
for _ in range(0):   # 적 진영: 그을린 땅 (제외)
    x=fr.randrange(FX0+80,FX1-80); y=fr.randrange(FY0+60,RV-120); r=fr.randrange(40,80)
    sc_=Image.new("RGBA",(r*4,r*2),(0,0,0,0)); ImageDraw.Draw(sc_).ellipse((0,0,r*4-1,r*2-1),fill=(110,100,50,70)); g.alpha_composite(sc_.filter(ImageFilter.GaussianBlur(14)),(x-r*2,y-r))
for _ in range(22):  # 우리 진영: 꽃밭
    x=fr.randrange(FX0+60,FX1-60); y=fr.randrange(RV+120,FY1-60)
    if abs(x-CX)<120: continue
    for _k in range(5):
        fx,fy=x+fr.randrange(-28,28),y+fr.randrange(-14,14); c=fr.choice([(255,235,90),(255,140,170),(255,255,255),(170,150,255)])
        d.ellipse((fx-7,fy-7,fx+7,fy+7),fill=c); d.ellipse((fx-3,fy-3,fx+3,fy+3),fill=(250,190,60))
for k in range(6):   # 우리 진영: 돌길 (성 → 가운데)
    y=OK-160-k*70; d.ellipse((CX-30+(k%2)*18,y-16,CX+30+(k%2)*18,y+16),fill=(205,200,185),outline=(150,145,130),width=3)
# 땅을 원근 변형(행마다 가로 축소)
A=np.array(g); B=np.empty_like(A); B[...]=(70,118,50,255)
xs=np.arange(W)
for y in range(H):
    sx=SXF(y); src=CX+(xs-CX)/sx; ok=(src>=0)&(src<W-1)
    B[y,ok]=A[y,src[ok].astype(int)]
g=Image.fromarray(B,"RGBA"); d=ImageDraw.Draw(g)
# 다리
SS="/mnt/user-data/uploads/게임용 아트/simple_summer/PNG/Top-Down Simple Summer_"
def prop(name): 
    import os
    p=SS+"Prop - "+name+".png"; p=p if os.path.exists(p) else SS+"prop - "+name+".png"
    return Image.open(p).convert("RGBA")
def put_prop(name,x,by,w,flip=False):
    x=WX(x,by); w=round(w*PERSP(by))
    t=prop(name); t=t.resize((w,round(t.height*w/t.width)),Image.LANCZOS)
    if flip: t=t.transpose(Image.FLIP_LEFT_RIGHT)
    g.alpha_composite(t,(int(x-t.width/2),int(by-t.height)))
BRG=prop("Wooden Bridge Vertical")
for lx in L:
    bw=round(170*PERSP(RV)); t=BRG.resize((bw,round(BRG.height*bw/BRG.width)),Image.LANCZOS); g.alpha_composite(t,(int(WX(lx,RV)-bw/2),RV-t.height//2))
for x in (CX-120,CX+150,90,W-80): put_prop(rnd.choice(["Rock 02","Rock 03","Rock 04"]),x,RV+18,rnd.choice([40,55,70]))
# 바깥 숲 (전장 밖에만)
T1=Image.open(CG+"Tree.png").convert("RGBA"); T2=Image.open(CG+"Tree2.png").convert("RGBA")
def tree(x,y,s,t):
    x=WX(x,y); s=s*PERSP(y); t=t.resize((round(t.width*s),round(t.height*s)),Image.LANCZOS); g.alpha_composite(t,(int(x-t.width/2),int(y-t.height)))
spots=[]
for y in range(-40,P(.12+DY),70):
    for x in range(-30,W+60,90):
        if abs(x-CX)>330 or y<60: spots.append((x+rnd.randrange(-20,20),y+rnd.randrange(-10,10)))
for y in range(P(.12+DY),BAR+80,85):
    spots.append((rnd.randrange(-25,30),y)); spots.append((rnd.randrange(W-30,W+25),y))
for y in range(-40,BAR+80,80):
    for x in (-160,-90,W+90,W+160): spots.append((x+rnd.randrange(-15,15),y))
for x,y in sorted(spots,key=lambda p:p[1]): tree(x,y,rnd.choice([0.7,0.8,0.9]),T1 if rnd.random()<0.85 else T2)
# 적 진영(위): 고블린 야영지
put_prop("Tent",CX-300,FY0-20,200); put_prop("Tent",CX+310,FY0-30,190,True); put_prop("Campfire",CX-470,FY0-10,120)
put_prop("Wooden Barrel",CX+470,FY0-10,70); put_prop("Wooden Barrel",CX+520,FY0+0,60); put_prop("Tree Stump Tall",CX-560,FY0+10,90)
# 측면 띠: 적 반쪽은 빨간 깃발, 우리 반쪽은 파란 깃발 + 울타리·덤불·바위
for side,x in (("L",70),("R",W-70)):
    put_prop("Red Banner",x,P(.20+DY),78); put_prop("Red Banner",x,P(.36+DY),78)
    put_prop("Blue Banner",x,P(.58+DY),78); put_prop("Blue Banner",x,P(.72+DY),78)
    put_prop("Bushes Small",x,P(.29+DY),90); put_prop("Rock 01",x,P(.41+DY),70); put_prop("Bushes Medium",x,P(.52+DY),100); put_prop("Wooden Barrel",x,P(.66+DY),56)
# 우리 진영(아래): 마을 (카드 바 위로 살짝 보이게)
put_prop("Windmill",200,BAR+120,330); put_prop("House",W-190,BAR+150,250); put_prop("Well",CX-330,BAR+20,110); put_prop("Wooden Cart",CX+340,BAR+10,150)
put_prop("Wooden Fence Horizontal",CX-200,FY1+P(.05)+30,150); put_prop("Wooden Fence Horizontal",CX+200,FY1+P(.05)+30,150)
# 전장 안 가장자리 장식(전투 동선 밖)
for x,y,n,w in [(FX0+50,FY0+60,"Bushes Small",80),(FX1-50,FY0+70,"Rock 02",60),(FX0+40,FY1-40,"Rock 03",60),(FX1-50,FY1-50,"Bushes Small",80),(FX0+45,RV-110,"Rock 05",40),(FX1-45,RV+150,"Bushes Small",70)]:
    put_prop(n,x,y,w)
# 스프라이트를 원근 배치하는 도우미
def put_img(img,x,by,w):
    x=WX(x,by); w=round(w*PERSP(by)); t=img.resize((w,round(img.height*w/img.width)),Image.LANCZOS); g.alpha_composite(t,(int(x-t.width/2),int(by-t.height)))
def glow_ring(x,y,r,col):
    x=WX(x,y); r=r*PERSP(y); gl=Image.new("RGBA",(int(r*2.6),int(r*1.3)),(0,0,0,0))
    ImageDraw.Draw(gl).ellipse((0,0,gl.width-1,gl.height-1),fill=col+(90,),outline=col+(220,),width=5); g.alpha_composite(gl.filter(ImageFilter.GaussianBlur(2)),(int(x-gl.width/2),int(y-gl.height/2)))
# 1) 거점: 적 진영 보물상자 / 우리 진영 마나 우물 (차지하면 보너스)
glow_ring(CX,RV-250,110,(255,200,60)); put_prop("Treasure Chest",CX,RV-230,120)
glow_ring(CX+170,RV+330,110,(200,110,255)); put_prop("Well",CX+170,RV+350,130)
# 2) 부서지는 바리케이드: 성 앞
for y_,side in ((ET+120,"r"),(OT-60,"b")):
    put_prop("Wooden Fence Horizontal",CX-120,y_,150); put_prop("Wooden Fence Horizontal",CX+120,y_,150)
    put_prop("Wooden Barrel",CX-215,y_+10,60); put_prop("Wooden Barrel",CX+215,y_+10,60)
# 3) 덤불 매복지 (진영 양옆)
for y_ in (RV-330,RV+420):
    for x_ in (FX0+150,FX1-150): put_prop("Bushes Large",x_,y_,190)
# 5) 적 진영 해골 장대
def skull_pole():
    im=Image.new("RGBA",(80,200),(0,0,0,0)); dd=ImageDraw.Draw(im)
    dd.rectangle((35,60,45,198),fill=(120,80,45),outline=(60,40,25),width=2)
    dd.ellipse((12,8,68,60),fill=(240,235,220),outline=(60,50,40),width=3); dd.rectangle((24,48,56,72),fill=(240,235,220),outline=(60,50,40),width=3)
    dd.ellipse((22,24,36,40),fill=(40,30,30)); dd.ellipse((44,24,58,40),fill=(40,30,30)); dd.polygon([(40,42),(35,50),(45,50)],fill=(40,30,30))
    return im
SK=skull_pole()
for x_,y_ in ((FX0+110,ET+40),(FX1-110,ET+40),(CX-330,RV-140),(CX+330,RV-140)): put_img(SK,x_,y_,60)
put_prop("Campfire",CX+300,RV-300,100)
# 4) 중립 동물: 닭
def chicken(flip=False):
    im=Image.new("RGBA",(100,90),(0,0,0,0)); dd=ImageDraw.Draw(im)
    dd.ellipse((14,26,86,82),fill=(255,255,250),outline=(70,60,50),width=4); dd.ellipse((56,6,90,40),fill=(255,255,250),outline=(70,60,50),width=4)
    dd.polygon([(66,6),(72,-4),(78,6),(84,0),(86,10)],fill=(230,60,50)); dd.polygon([(88,22),(100,26),(88,30)],fill=(255,170,40),outline=(120,70,20))
    dd.ellipse((74,16,80,22),fill=(30,30,30)); dd.ellipse((26,42,52,64),fill=(235,232,220))
    dd.line((40,80,36,90),fill=(230,140,40),width=4); dd.line((58,80,62,90),fill=(230,140,40),width=4)
    return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im
for x_,y_,f_ in ((CX+260,RV+560,False),(CX+330,RV+600,True),(CX-380,RV+640,False),(CX+60,RV-400,True)): put_img(chicken(f_),x_,y_,62)
# 건물: 크게, 단순하게
TW="/mnt/user-data/uploads/게임용 아트/towers_guard_magic/PNG/Watchtower and Magic Tower_"
TWR=lambda n,l: Image.open(TW+f"{n} - Level {l}.png").convert("RGBA")
def place(img,cx,cy,w,wx=1.0):
    cx=int(WX(cx,cy)); k=PERSP(cy); w=round(w*k); hh=round(img.height*w/img.width); w=round(w*wx)
    t=img.resize((w,hh),Image.LANCZOS); g.alpha_composite(t,(cx-t.width//2,cy-t.height//2)); return t.height
blds=[]
blds.append(("r",CX,EK,place(TWR("Wooden Watchtower",4),CX,EK,270,1.28))); blds+= [("r",x,ET,place(TWR("Wooden Watchtower",3),x,ET,200,1.15)) for x in L]
blds+= [("b",x,OT,place(TWR("Brick Watchtower",3),x,OT,200,1.15)) for x in L]; blds.append(("b",CX,OK,place(TWR("Brick Watchtower",4),CX,OK,270,1.28)))
def badge(x,y):
    d.polygon([(x,y+8),(x+10,y),(x+20,y+8),(x+30,y),(x+40,y+8),(x+40,y+44),(x,y+44)],fill=(250,200,40),outline=(90,60,20)); d.text((x+11,y+6),"2",font=F(32),fill=(90,60,20))
def bhp(x,y,hp,col):
    badge(x-110,y-6); d.rounded_rectangle((x-64,y,x+120,y+34),10,fill=(40,32,28)); d.rounded_rectangle((x-60,y+4,x-60+int(176*hp/1512),y+30),8,fill=col)
    d.text((x-56,y-8),str(hp),font=F(36),fill=(255,255,255),stroke_width=4,stroke_fill=(40,32,28))
for team,x,y,h in blds:
    col=(236,70,90) if team=="r" else (70,160,240)
    hp=1512 if (x!=CX) else 2400
    yy=y-h//2-46 if team=="r" else y+h//2+8
    if team=="r" and x==CX: yy=y+h//2+6
    if team=="b" and x==CX: yy=y-h//2-40
    bhp(int(WX(x,y)),yy,hp if x!=CX else 2400,col)
# 유닛
def T(n,l): i=Image.open(glob.glob(BS+f"Troops/{n}/{n} Lv{l}/Idle/*.png")[0]).convert("RGBA"); return i.crop(i.getbbox())
def E(n): i=Image.open(glob.glob(BS+f"Enemies/E{n}/Idle/*.png")[0]).convert("RGBA"); return i.crop(i.getbbox())
S=0.8; U=[]
def put(img,x,y,team,hp=1.0,sc=S):
    sc=sc*UPERSP(y); U.append((y,x,team,hp,img.resize((round(img.width*sc),round(img.height*sc)),Image.LANCZOS)))
put(E(6),L[1]+20,RV-150,"r",0.8,0.92); put(E(1),L[0]+40,RV-170,"r",0.7); put(E(4),L[0]+190,RV-330,"r")
put(E(7),L[0]+10,RV+230,"r",0.5); put(E(2),L[0]+150,RV+280,"r"); put(E(3),L[1]-40,RV+250,"r",0.4)
put(T("Guard",1),L[0]+40,RV+420,"b",0.9); put(T("Swordman",0),L[0]+220,RV+470,"b"); put(T("Paladin",2),L[1]+10,RV+190,"b",0.7)
put(T("Pikeman",1),CX-60,RV+300,"b"); put(T("Archer",0),L[1]+90,OT-120,"b"); put(T("Mage",2),L[0]-90,OT-110,"b",0.6)
for y,x,team,hp,im in sorted(U,key=lambda u:u[0]):
    x=int(WX(x,y))
    col=(70,160,240) if team=="b" else (236,70,90)
    rw=int(min(max(im.width*0.6,60),220))
    r=Image.new("RGBA",(rw+30,32),(0,0,0,0)); ImageDraw.Draw(r).ellipse((2,2,rw+27,29),fill=(0,0,0,50),outline=col+(230,),width=5)
    g.alpha_composite(r,(int(x-r.width/2),int(y-18))); g.alpha_composite(im,(int(x-im.width/2),int(y-im.height)))
    bw=80; yb=y-im.height-16
    d.rounded_rectangle((x-bw/2-3,yb,x+bw/2+3,yb+14),5,fill=(40,32,28)); d.rounded_rectangle((x-bw/2,yb+3,x-bw/2+int(bw*hp),yb+11),4,fill=col)
# 구름 그림자 + 구름 (평면 카툰, 두 톤)
def cloud(cx,cy,sc,alpha=235):
    cl=Image.new("RGBA",(int(520*sc),int(260*sc)),(0,0,0,0)); cd=ImageDraw.Draw(cl)
    blobs=[(0.18,0.62,0.17),(0.35,0.42,0.22),(0.58,0.38,0.25),(0.78,0.58,0.18),(0.5,0.66,0.2)]
    for dy,col in ((0.06,(205,215,230)),(0,(255,255,255))):
        for bx,by,r in blobs:
            R=r*cl.width*0.5; X=bx*cl.width; Y=(by+dy)*cl.height
            cd.ellipse((X-R,Y-R,X+R,Y+R),fill=col+(alpha,))
    return cl
def shadow(cx,cy,sc):
    sh=cloud(0,0,sc); a=np.array(sh); a[...,:3]=(20,40,20); a[...,3]=(a[...,3]>0)*55
    sh=Image.fromarray(a).filter(ImageFilter.GaussianBlur(14)); g.alpha_composite(sh,(int(cx-sh.width/2),int(cy-sh.height/2)))
shadow(CX+250,P(.36+DY),1.6); shadow(CX-380,P(.70),1.3)
for cx,cy,sc in [(W-200,P(.03),1.0),(140,P(.995),0.0001)]:
    c=cloud(0,0,sc); g.alpha_composite(c,(int(cx-c.width/2),int(cy-c.height/2)))
# 6) 새 떼
def bird(dd,x,y,sz):
    dd.arc((x-sz,y-sz/2,x,y+sz/2),200,340,fill=(50,50,60),width=4); dd.arc((x,y-sz/2,x+sz,y+sz/2),200,340,fill=(50,50,60),width=4)
for bx_,by_,bs in ((900,P(.33),26),(950,P(.315),22),(1005,P(.335),20),(860,P(.35),18),(1040,P(.32),16)): bird(d,bx_,by_,bs)
shadow(CX-260,P(.30+DY),1.1)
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
# 회전판 덱(8장): 원의 윗부분만 보이게
import math
RAR={"common":((110,150,200),(205,225,250),(120,190,90)),"rare":((240,150,40),(255,228,170),(130,190,80)),
     "epic":((165,70,235),(232,200,255),(110,170,90)),"legend":((250,200,60),(255,245,200),(120,185,90))}
def card_bg(w,h,rar):
    frame,sky,hill=RAR[rar]
    a=np.zeros((h,w,4),np.uint8)
    for y in range(h):
        t=y/h; top=np.array(sky); bot=np.array(frame)*0.55+np.array(sky)*0.45
        a[y,:,:3]=(top*(1-t)+bot*t).astype(np.uint8); a[y,:,3]=255
    bg=Image.fromarray(a,"RGBA")
    ray=Image.new("RGBA",(w,h),(0,0,0,0)); rd=ImageDraw.Draw(ray)
    for k in range(10):
        a0=k*36; cx,cy=w/2,h*0.42
        rd.polygon([(cx,cy),(cx+math.cos(math.radians(a0))*w*1.2,cy+math.sin(math.radians(a0))*w*1.2),(cx+math.cos(math.radians(a0+14))*w*1.2,cy+math.sin(math.radians(a0+14))*w*1.2)],fill=(255,255,255,38))
    bg.alpha_composite(ray)
    glow=Image.new("RGBA",(w,h),(0,0,0,0)); ImageDraw.Draw(glow).ellipse((w*0.08,h*0.05,w*0.92,h*0.7),fill=(255,255,235,120)); bg.alpha_composite(glow.filter(ImageFilter.GaussianBlur(22)))
    return bg
def portrait_fill(img,w,h):
    # 머리부터 몸통까지: 카드 비율로 잘라 카드를 꽉 채움(아래 빈 공간 없음)
    A=np.array(img)[...,3]; H0=img.height; band=A[int(H0*0.2):int(H0*0.6)]
    xs=np.nonzero(band)[1]; cx=int(np.median(xs)) if len(xs) else img.width//2
    top=np.nonzero(A.any(1))[0][0]
    ch_=int(H0*0.78); cw_=int(ch_*w/h)
    x0=cx-cw_//2; crop=Image.new("RGBA",(cw_,ch_),(0,0,0,0)); crop.alpha_composite(img.crop((max(0,x0),top,min(img.width,x0+cw_),top+ch_)),(max(0,-x0),0))
    return crop.resize((w,h),Image.LANCZOS)
def frame(x,y,w,h,rar):
    c=RAR[rar][0]
    if rar=="common":   # 단순한 파란 테두리
        d.rounded_rectangle((x-3,y-3,x+w+3,y+h+3),22,fill=(30,30,40)); d.rounded_rectangle((x,y,x+w,y+h),20,fill=c)
    elif rar=="rare":   # 두꺼운 주황 테두리 + 금 리벳
        d.rounded_rectangle((x-5,y-5,x+w+5,y+h+5),24,fill=(70,35,10)); d.rounded_rectangle((x,y,x+w,y+h),22,fill=c)
        d.rounded_rectangle((x+3,y+3,x+w-3,y+16),8,fill=(255,200,110))
        for px,py in [(x+12,y+12),(x+w-12,y+12),(x+12,y+h-12),(x+w-12,y+h-12)]: d.ellipse((px-7,py-7,px+7,py+7),fill=(255,220,120),outline=(120,60,10),width=2)
    elif rar=="epic":   # 보라 이중 테두리 + 보석 + 빛
        gl=Image.new("RGBA",(w+60,h+60),(0,0,0,0)); ImageDraw.Draw(gl).rounded_rectangle((20,20,w+40,h+40),26,fill=(200,120,255,170)); g.alpha_composite(gl.filter(ImageFilter.GaussianBlur(10)),(x-30,y-30))
        d.rounded_rectangle((x-5,y-5,x+w+5,y+h+5),24,fill=(50,10,70)); d.rounded_rectangle((x,y,x+w,y+h),22,fill=c); d.rounded_rectangle((x+6,y+6,x+w-6,y+h-6),18,outline=(235,200,255),width=3)
        for px,py in [(x+w//2,y+2)]: d.polygon([(px,py-14),(px+14,py),(px,py+14),(px-14,py)],fill=(120,230,255),outline=(40,20,60),width=3)
    else:               # 전설: 무지개 테두리 + 왕관
        gl=Image.new("RGBA",(w+70,h+70),(0,0,0,0)); ImageDraw.Draw(gl).rounded_rectangle((20,20,w+50,h+50),28,fill=(255,230,120,200)); g.alpha_composite(gl.filter(ImageFilter.GaussianBlur(12)),(x-35,y-35))
        rb=Image.new("RGBA",(w+10,h+10)); ra=np.zeros((h+10,w+10,4),np.uint8)
        for yy in range(h+10):
            for k,col in enumerate([(255,90,90),(255,180,60),(250,240,90),(90,220,120),(80,170,255),(190,110,255)]): pass
        hue=(np.add.outer(np.arange(h+10),np.arange(w+10))/(w+h+20))
        import colorsys as cs
        rgb=np.vectorize(lambda t: cs.hsv_to_rgb(t,0.65,1.0),otypes=[float,float,float])(hue)
        ra[...,0],ra[...,1],ra[...,2]=[(c_*255).astype(np.uint8) for c_ in rgb]; ra[...,3]=255
        rb=Image.fromarray(ra,"RGBA"); m=Image.new("L",rb.size,0); ImageDraw.Draw(m).rounded_rectangle((0,0,w+9,h+9),26,fill=255)
        d.rounded_rectangle((x-8,y-8,x+w+8,y+h+8),28,fill=(60,40,10)); g.paste(rb,(x-5,y-5),m)
        cx_=x+w//2; d.polygon([(cx_-34,y+6),(cx_-34,y-22),(cx_-17,y-8),(cx_,y-30),(cx_+17,y-8),(cx_+34,y-22),(cx_+34,y+6)],fill=(255,210,60),outline=(110,70,10),width=3)
def level_tag(x,y,lv,rar):
    c=RAR[rar][0]; w=96
    d.rounded_rectangle((x,y,x+w,y+40),12,fill=(25,20,35),outline=c,width=3); d.text((x+12,y+2),"Lv."+str(lv),font=F(30),fill=(255,255,255))

WCX,WCY=CX,H+1094         # 다이얼 중심(화면 아래 밖) — 작은 원
RD=1080                   # 다이얼 원판 반지름(하단에 살짝만 보임)
RC=1250                   # 카드가 부채꼴로 놓이는 반지름
mana=8
SP=14                    # 카드 간격(도) — 겹치게
# 다이얼 원판
sh=Image.new("RGBA",(W,H),(0,0,0,0)); ImageDraw.Draw(sh).ellipse((WCX-RD-20,WCY-RD-10,WCX+RD+20,WCY+RD+30),fill=(0,0,0,120)); g.alpha_composite(sh.filter(ImageFilter.GaussianBlur(18)))
d.ellipse((WCX-RD,WCY-RD,WCX+RD,WCY+RD),fill=(70,40,22)); d.ellipse((WCX-RD+14,WCY-RD+14,WCX+RD-14,WCY+RD-14),fill=(122,74,40))
for r in range(RD-40,150,-44): d.ellipse((WCX-r,WCY-r,WCX+r,WCY+r),outline=(104,62,32),width=6)
for k in range(24):
    a=math.radians(-180+k*15); px,py=WCX+math.cos(a)*(RD-26),WCY+math.sin(a)*(RD-26); d.ellipse((px-8,py-8,px+8,py+8),fill=(250,205,90),outline=(110,70,20),width=2)
# 카드 8장: 45도 간격, 맨 위가 '선택' 칸
deck=[("Guard",1,3,"common",9),("Archer",0,3,"rare",7),("Pikeman",1,3,"epic",5),("Paladin",3,5,"legend",3),
      ("Mage",2,4,"rare",6),("Swordman",0,3,"common",8),("Warrior",1,4,"epic",4),("Assasin",0,3,"rare",6)]
cw,ch=420,586
NAME={"Guard":"기사","Archer":"궁수","Pikeman":"창병","Paladin":"기마병","Mage":"마법사","Swordman":"검사","Warrior":"광전사","Assasin":"암살자"}
STAR={"common":1,"rare":2,"epic":3,"legend":4}
PAPER_RNG=np.random.default_rng(7)
def paper(w,h):
    # 종이: 크림색 + 미세한 섬유 노이즈 + 가장자리 살짝 어둡게
    base=np.zeros((h,w,3),np.float32); base[...]=(244,234,210)
    base+=PAPER_RNG.normal(0,5,(h,w,1))
    fib=PAPER_RNG.random((h,w))>0.996; base[fib]-=28
    yy,xx=np.mgrid[0:h,0:w]; edge=np.minimum(np.minimum(xx,w-1-xx),np.minimum(yy,h-1-yy)); base-=np.clip(14-edge,0,14)[...,None]*2.2
    return Image.fromarray(np.clip(base,0,255).astype(np.uint8),"RGB").convert("RGBA")
DESC={"Paladin":("돌진: 처음 부딪힌 적에게 2배 피해. 배치 시 주변 아군 방어력 +20% (5초).","\"왕의 깃발이 서는 곳에 내 창이 먼저 닿는다.\""),
 "Guard":("수호: 받는 피해 -30%. 가까운 적을 도발한다.","\"이 문은 내가 지킨다.\""),
 "Archer":("원거리. 공중 유닛도 공격 가능.","\"바람을 읽는 자가 과녁을 얻는다.\""),
 "Pikeman":("기병에게 추가 피해 +50%.","\"말이 빠르면 창은 길면 된다.\""),
 "Mage":("범위 마법: 뭉친 적을 한꺼번에 공격.","\"불꽃은 거짓말을 하지 않는다.\""),
 "Swordman":("빠른 배치. 균형 잡힌 근접 전사.","\"검 한 자루면 충분하다.\""),
 "Warrior":("광폭: 체력이 절반 이하일 때 공격속도 +40%.","\"피가 끓는다!\""),
 "Assasin":("잠입: 적 후방의 가장 약한 유닛을 노린다.","\"그림자는 소리를 내지 않는다.\"")}
TYPE={"Paladin":"유닛 · 기사 · 기병","Guard":"유닛 · 보병","Archer":"유닛 · 궁병","Pikeman":"유닛 · 창병","Mage":"유닛 · 마법사","Swordman":"유닛 · 보병","Warrior":"유닛 · 전사","Assasin":"유닛 · 암살자"}
PT={"Paladin":"5/9","Guard":"2/10","Archer":"3/4","Pikeman":"4/6","Mage":"5/4","Swordman":"3/5","Warrior":"6/7","Assasin":"5/3"}
def wrap(d,txt,f,maxw):
    out=[];line=""
    for wd in txt.split(" "):
        t=(line+" "+wd).strip()
        if d.textlength(t,font=f)>maxw and line: out.append(line); line=wd
        else: line=t
    if line: out.append(line)
    return out
def make_card(n,l,cost,rar,lv,sel):
    # 매직 더 개더링식 배치: 이름줄(+마나) / 그림 / 유형줄(+등급) / 능력·글귀 상자 / 공·체 상자
    pad=40; C=Image.new("RGBA",(cw+pad*2,ch+pad*2),(0,0,0,0)); x,y=pad,pad
    shd=Image.new("RGBA",C.size,(0,0,0,0)); ImageDraw.Draw(shd).rounded_rectangle((x+6,y+12,x+cw+6,y+ch+12),22,fill=(0,0,0,130)); C.alpha_composite(shd.filter(ImageFilter.GaussianBlur(10)))
    col,light,_=RAR[rar]; d2=ImageDraw.Draw(C)
    # 바깥 검은 테 + 등급색 프레임
    d2.rounded_rectangle((x,y,x+cw,y+ch),22,fill=(22,18,16))
    fr=Image.new("RGBA",(cw-28,ch-28),col+(255,)); fa=np.array(fr).astype(np.float32)
    fa[...,:3]*=np.linspace(1.15,0.75,ch-28)[:,None,None]; fa+=PAPER_RNG.normal(0,6,(ch-28,cw-28,1))*np.array([1,1,1,0])
    fr=Image.fromarray(np.clip(fa,0,255).astype(np.uint8)); fm=Image.new("L",fr.size,0); ImageDraw.Draw(fm).rounded_rectangle((0,0,cw-29,ch-29),12,fill=255); C.paste(fr,(x+14,y+14),fm)
    if rar=="legend":
        rb=[(255,90,90),(255,190,60),(90,210,120),(80,160,255),(190,110,255)]
        for k,cc in enumerate(rb): d2.rectangle((x+14,y+14+k*(ch-28)//5,x+20,y+14+(k+1)*(ch-28)//5),fill=cc); d2.rectangle((x+cw-20,y+14+k*(ch-28)//5,x+cw-14,y+14+(k+1)*(ch-28)//5),fill=cc)
    def bar(y0,h):
        pm=Image.new("L",(cw-56,h),0); ImageDraw.Draw(pm).rounded_rectangle((0,0,cw-57,h-1),h//2,fill=255)
        C.paste(paper(cw-56,h),(x+28,y0),pm); d2.rounded_rectangle((x+28,y0,x+cw-28,y0+h),h//2,outline=(60,45,30),width=3)
    # 이름줄
    bar(y+26,54); lt="Lv."+str(lv)
    d2.rounded_rectangle((x+36,y+34,x+36+d2.textlength(lt,font=F(24))+16,y+72),10,fill=(60,45,35)); d2.text((x+44,y+36),lt,font=F(24),fill=(255,236,200))
    nx=x+36+d2.textlength(lt,font=F(24))+26; d2.text((nx,y+30),NAME.get(n,n),font=F(38),fill=(40,28,20))
    ok=cost<=mana; gx,gy=x+cw-58,y+53
    d2.ellipse((gx-25,gy-25,gx+25,gy+25),fill=(205,60,215) if ok else (110,100,120),outline=(40,20,40),width=3)
    tw=d2.textlength(str(cost),font=F(40)); d2.text((gx-tw/2,gy-26),str(cost),font=F(40),fill=(255,255,255),stroke_width=3,stroke_fill=(70,15,80))
    # 그림
    aw,ah=cw-64,236; ax_,ay_=x+32,y+88
    art=card_bg(aw,ah,rar); art.alpha_composite(portrait_fill(T(n,l),aw,ah)); C.paste(art,(ax_,ay_))
    d2.rectangle((ax_-3,ay_-3,ax_+aw+2,ay_+ah+2),outline=(30,22,16),width=4)
    # 유형줄 + 등급 별
    ty=ay_+ah+8; bar(ty,44); d2.text((x+44,ty+7),TYPE.get(n,"유닛"),font=F(26),fill=(40,28,20))
    n_=STAR[rar]; sp=22
    for k in range(n_):
        sx=x+cw-48-k*sp; sy=ty+22
        pts=[(sx+math.cos(math.radians(-90+q*36))*(11 if q%2==0 else 5),sy+math.sin(math.radians(-90+q*36))*(11 if q%2==0 else 5)) for q in range(10)]
        d2.polygon(pts,fill=(255,210,60),outline=(110,70,15))
    # 능력·글귀 상자
    by=ty+54; bh=y+ch-30-by
    pm=Image.new("L",(cw-64,bh),0); ImageDraw.Draw(pm).rectangle((0,0,cw-65,bh-1),fill=255); C.paste(paper(cw-64,bh),(x+32,by),pm)
    d2.rectangle((x+32,by,x+cw-32,by+bh),outline=(60,45,30),width=2)
    ab,fl=DESC.get(n,("",""))
    ly=by+10
    for ln in wrap(d2,ab,F(24),cw-90): d2.text((x+44,ly),ln,font=F(24),fill=(30,22,16)); ly+=31
    ly+=4; d2.line((x+70,ly,x+cw-70,ly),fill=(170,150,120),width=2); ly+=8
    for ln in wrap(d2,fl,F(21),cw-100): d2.text((x+50,ly),ln,font=F(21),fill=(110,90,70)); ly+=27
    # 공격/체력 상자
    pt=PT.get(n,"1/1"); pw=d2.textlength(pt,font=F(34))+30
    d2.rounded_rectangle((x+cw-30-pw,y+ch-58,x+cw-24,y+ch-14),10,fill=(232,220,196),outline=(40,30,20),width=3)
    d2.text((x+cw-27-pw+12,y+ch-60),pt,font=F(34),fill=(30,22,16))
    return C
def tilt(img,bot=0.80,vs=1.0):
    # 카드를 세운 느낌: 카메라에 가까운 윗부분은 넓게, 바닥(아래)은 좁게
    w,h=img.size; nh=int(h*vs); dx=w*(1-bot)/2
    dst=[(0,0),(w,0),(w-dx,nh),(dx,nh)]; src=[(0,0),(w,0),(w,h),(0,h)]
    A=[];B=[]
    for (X,Y),(x,y) in zip(dst,src):
        A.append([X,Y,1,0,0,0,-x*X,-x*Y]); B.append(x); A.append([0,0,0,X,Y,1,-y*X,-y*Y]); B.append(y)
    co=np.linalg.solve(np.array(A,float),np.array(B,float))
    out=img.transform((w,nh),Image.PERSPECTIVE,tuple(co),Image.BICUBIC)
    # 바닥 쪽을 살짝 어둡게(땅에 닿는 그늘)
    sh=Image.new("RGBA",(w,nh),(0,0,0,0)); a=np.zeros((nh,w),np.uint8); a[:]=np.linspace(0,60,nh)[:,None].astype(np.uint8)
    m=np.array(out)[...,3]; a=np.minimum(a,m); sh.putalpha(Image.fromarray(a)); out.alpha_composite(sh)
    return out
# 통(드럼) 모양: 카드가 세로로 선 원통 둘레에 붙어 있고, 통을 돌려 고름
def quad(img,dst,size):
    w,h=img.size; src=[(0,0),(w,0),(w,h),(0,h)]; A=[];B=[]
    for (X,Y),(x,y) in zip(dst,src):
        A.append([X,Y,1,0,0,0,-x*X,-x*Y]); B.append(x); A.append([0,0,0,X,Y,1,-y*X,-y*Y]); B.append(y)
    co=np.linalg.solve(np.array(A,float),np.array(B,float)); return img.transform(size,Image.PERSPECTIVE,tuple(co),Image.BICUBIC)
# 손에 쥔 부채: 아래 한 점(엄지)을 축으로 카드가 펼쳐짐 → 아래는 좁고 위는 넓음
FR=760; FSTEP=12; CSC=1.0
for k in range(3,8): pass
items=[(( k-3)*FSTEP,c) for k,c in enumerate(deck) if abs((k-3)*FSTEP)<=40]
ch0=(ch+80)*CSC*1.04; PY=2372+FR+ch0/2
for a,c in sorted(items,key=lambda t:-abs(t[0])):
    sel=a==0
    card=make_card(*c,sel)
    if sel:
        gl=Image.new("RGBA",card.size,(0,0,0,0)); ImageDraw.Draw(gl).rounded_rectangle((20,20,card.width-20,card.height-20),30,fill=(255,240,150,200)); card=Image.alpha_composite(gl.filter(ImageFilter.GaussianBlur(16)),card)
    sc=CSC*(1.04 if sel else 1.0)
    card=card.resize((int(card.width*sc),int(card.height*sc)),Image.LANCZOS)
    shade=int(5*abs(a))
    if shade>0:
        sh=Image.new("RGBA",card.size,(20,10,30,0)); al=np.minimum(np.array(card)[...,3],shade).astype(np.uint8); sh.putalpha(Image.fromarray(al)); card.alpha_composite(sh)
    r=math.radians(a); cx=CX+FR*math.sin(r); cy=PY-FR*math.cos(r)
    im=card.rotate(-a,resample=Image.BICUBIC,expand=True)
    g.alpha_composite(im,(int(cx-im.width/2),int(cy-im.height/2)))
# 선택 표시 화살표

# 마나: 표시선(화면 85%) 아래 왼쪽 보석 + 둘레 10칸 링 / 자동: 오른쪽
LINE=int(H*0.85)
# 마나: 어두운 유리 패널 + 깎은 수정 아이콘 + 얇은 10칸 눈금 (굵은 테두리 없이 담백하게)
def glass(x0,y0,x1,y1,r):
    sh=Image.new("RGBA",(W,H),(0,0,0,0)); ImageDraw.Draw(sh).rounded_rectangle((x0,y0+6,x1,y1+6),r,fill=(0,0,0,110)); g.alpha_composite(sh.filter(ImageFilter.GaussianBlur(10)))
    pn=Image.new("RGBA",(W,H),(0,0,0,0)); pd=ImageDraw.Draw(pn)
    pd.rounded_rectangle((x0,y0,x1,y1),r,fill=(18,14,34,205)); pd.rounded_rectangle((x0+1,y0+1,x1-1,y1-1),r,outline=(255,255,255,55),width=2)
    pd.rounded_rectangle((x0+10,y0+4,x1-10,y0+(y1-y0)//2),r,fill=(255,255,255,14)); g.alpha_composite(pn)
def crystal(cx,cy,s_):
    top=(cx,cy-s_); l=(cx-s_*0.62,cy-s_*0.15); r_=(cx+s_*0.62,cy-s_*0.15); bot=(cx,cy+s_); mid=(cx,cy-s_*0.05)
    d.polygon([top,l,mid],fill=(236,170,255)); d.polygon([top,mid,r_],fill=(196,108,246))
    d.polygon([l,bot,mid],fill=(150,62,214)); d.polygon([mid,bot,r_],fill=(112,40,176))
    d.line([top,r_,bot,l,top],fill=(255,230,255),width=2)
PX0,PY0,PX1,PY1=34,2236,500,2346
import os
MV=int(os.environ.get("MANA",mana)); MAXED=MV>=10
if MAXED:  # 가득 차면 패널 둘레에 은은한 보랏빛 후광
    hl=Image.new("RGBA",(W,H),(0,0,0,0)); ImageDraw.Draw(hl).rounded_rectangle((PX0-10,PY0-10,PX1+10,PY1+10),34,fill=(190,80,255,150)); g.alpha_composite(hl.filter(ImageFilter.GaussianBlur(22)))
glass(PX0,PY0,PX1,PY1,26)
if MAXED:
    ed=Image.new("RGBA",(W,H),(0,0,0,0)); ImageDraw.Draw(ed).rounded_rectangle((PX0+1,PY0+1,PX1-1,PY1-1),26,outline=(220,150,255,170),width=3); g.alpha_composite(ed)
gl=Image.new("RGBA",(W,H),(0,0,0,0)); ImageDraw.Draw(gl).ellipse((PX0+22,PY0+12,PX0+104,PY0+92),fill=(200,90,255,120)); g.alpha_composite(gl.filter(ImageFilter.GaussianBlur(14)))
crystal(PX0+62,PY0+50,36)
d.text((PX0+112,PY0+8),str(MV),font=F(64),fill=(255,255,255))
d.text((PX0+112+d.textlength(str(MV),font=F(64))+6,PY0+34),"/10",font=F(28),fill=(190,175,215))
sx0=PX0+22; sw=(PX1-PX0-44)/10; sy=PY1-22
for k in range(10):
    x0=sx0+k*sw+2; x1=sx0+(k+1)*sw-2
    d.rounded_rectangle((x0,sy,x1,sy+9),4,fill=(214,110,255) if k<MV else (70,60,95))
if MAXED:  # 눈금 전체에 번지는 빛 + 하이라이트
    bl=Image.new("RGBA",(W,H),(0,0,0,0)); ImageDraw.Draw(bl).rounded_rectangle((sx0,sy-6,sx0+sw*10,sy+15),10,fill=(235,150,255,170)); g.alpha_composite(bl.filter(ImageFilter.GaussianBlur(9)))
    for k in range(10):
        x0=sx0+k*sw+2; x1=sx0+(k+1)*sw-2; d.rounded_rectangle((x0,sy,x1,sy+9),4,fill=(232,150,255)); d.line((x0+4,sy+2,x1-4,sy+2),fill=(255,230,255),width=2)
    d.text((PX1-118,PY0+20),"MAX",font=F(34),fill=(245,200,255),stroke_width=3,stroke_fill=(110,30,150))
# 자동 버튼도 같은 유리 패널로
glass(W-214,2236,W-34,2346,26)
d.text((W-190,2252),"AUTO",font=F(30),fill=(190,175,215))
d.rounded_rectangle((W-190,2292,W-110,2330),19,fill=(96,200,110)); d.ellipse((W-148,2295,W-114,2327),fill=(255,255,255))
d.text((W-96,2290),"ON",font=F(32),fill=(255,255,255))
# 회전 안내: 선택 카드 양옆 꺾쇠
for sgn in (-1,1):
    x=CX+sgn*640; y=-999
    d.polygon([(x,y-26),(x+sgn*24,y),(x,y+26)],fill=(255,230,150),outline=(90,60,10),width=3)
d.rounded_rectangle((W//2-180,H-40,W//2+180,H-28),6,fill=(230,230,230))
g.convert("RGB").save("/mnt/user-data/outputs/eldoria_wheel_17promax.png"); print("ok")
