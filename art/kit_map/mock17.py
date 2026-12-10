# 아이폰 17 Pro Max 실제 해상도(1320x2868) 전체 화면 시안. 안전영역: 위 177px(다이내믹 아일랜드), 아래 102px(홈 바)
from PIL import Image, ImageDraw, ImageFont
import glob
F=lambda s: ImageFont.truetype("MaplestoryBold.otf",s)
B="/mnt/user-data/uploads/게임용 아트/fantasy_army/Battle Siege/Png/"
def T(n,l): i=Image.open(glob.glob(B+f"Troops/{n}/{n} Lv{l}/Idle/*.png")[0]).convert("RGBA"); return i.crop(i.getbbox())
def E(n): i=Image.open(glob.glob(B+f"Enemies/E{n}/Idle/*.png")[0]).convert("RGBA"); return i.crop(i.getbbox())
W,H=1320,2868; SAFE_T,SAFE_B=177,102; HUD=150; MAP_Y=SAFE_T+HUD; MAP_H=2000; BAR_Y=MAP_Y+MAP_H
k=W/720; S=0.42*k
g=Image.new("RGBA",(W,H),(52,70,96,255)); g.alpha_composite(Image.open("art/kit_map/map_kit_17pm.png").convert("RGBA"),(0,MAP_Y))
d=ImageDraw.Draw(g); U=[]
def put(img,x,y,team,hp=1.0,sc=S): U.append((MAP_Y+y,x,team,hp,img.resize((round(img.width*sc),round(img.height*sc)),Image.LANCZOS)))
X=lambda v: round(v*k)
ry0=MAP_H//2-X(40); ry1=MAP_H//2+X(40)
put(E(6),X(515),ry0-X(20),"r",0.8,0.55*k); put(E(1),X(200),ry0-X(50),"r",0.7); put(E(4),X(300),ry0-X(110),"r")
put(E(7),X(190),ry1+X(110),"r",0.5); put(E(2),X(262),ry1+X(140),"r"); put(E(3),X(540),ry1+X(120),"r",0.4)
put(T("Guard",1),X(215),ry1+X(230),"b",0.9); put(T("Swordman",0),X(300),ry1+X(270),"b"); put(T("Paladin",2),X(470),ry1+X(200),"b",0.7)
put(T("Pikeman",1),X(400),ry1+X(330),"b"); put(T("Archer",0),X(600),ry1+X(300),"b"); put(T("Mage",2),X(110),ry1+X(320),"b",0.6); put(T("Warrior",1),X(560),MAP_H-X(150),"b")
for y,x,team,hp,im in sorted(U,key=lambda u:u[0]):
    col=(70,130,230) if team=="b" else (220,70,60)
    rw=int(min(max(im.width*0.6,55),200))
    r=Image.new("RGBA",(rw+30,30),(0,0,0,0)); ImageDraw.Draw(r).ellipse((2,2,rw+27,27),outline=col+(230,),width=5)
    g.alpha_composite(r,(int(x-r.width/2),int(y-18))); g.alpha_composite(im,(int(x-im.width/2),int(y-im.height)))
    bw=74; yb=y-im.height-14
    d.rounded_rectangle((x-bw/2-2,yb,x+bw/2+2,yb+12),4,fill=(40,32,24)); d.rounded_rectangle((x-bw/2,yb+2,x-bw/2+int(bw*hp),yb+10),4,fill=col)
def hpbar(x,y,v,col):
    d.rounded_rectangle((x-62,y,x+62,y+18),8,fill=(50,40,30)); d.rounded_rectangle((x-60,y+2,x-60+int(120*v),y+16),7,fill=col)
EY=X(150); AY=MAP_H-X(150)
for x,y,v in [(X(190),EY+X(160),0.55),(X(515),EY+X(160),1.0),(W//2,EY+X(62),1.0)]: hpbar(x,MAP_Y+y,v,(214,80,70))
for x,y,v in [(X(190),AY,0.85),(X(515),AY,0.6),(W//2,AY+X(150),1.0)]: hpbar(x,MAP_Y+y,v,(80,140,220))
# 상단: 상태바 영역(시계·배터리 자리) + HUD
d.text((90,62),"9:41",font=F(46),fill=(255,255,255)); d.rounded_rectangle((W//2-190,36,W//2+190,140),52,fill=(0,0,0))
y0=SAFE_T; d.rectangle((0,y0,W,MAP_Y),fill=(52,70,96)); d.rectangle((0,MAP_Y-8,W,MAP_Y),fill=(240,190,90))
d.text((40,y0+45),"행복한성주  Lv.28",font=F(44),fill=(255,255,255))
d.rounded_rectangle((560,y0+25,920,y0+120),26,fill=(255,236,200),outline=(60,48,40),width=5); d.text((650,y0+37),"00:48",font=F(56),fill=(190,60,40))
d.rounded_rectangle((960,y0+25,1290,y0+120),26,fill=(255,236,200),outline=(60,48,40),width=5); d.text((1055,y0+40),"0 : 0",font=F(48),fill=(60,48,40))
# 하단 카드 바
by=BAR_Y; d.rectangle((0,by,W,H),fill=(52,70,96)); d.rectangle((0,by,W,by+8),fill=(240,190,90))
cw,ch=210,262; gap=18; x0=170
for i,(n,l,cost) in enumerate([("Guard",1,3),("Archer",0,3),("Pikeman",1,3),("Paladin",2,5)]):
    x=x0+i*(cw+gap); y=by+34
    d.rounded_rectangle((x,y,x+cw,y+ch),26,fill=(255,236,200),outline=(60,48,40),width=7)
    p=T(n,l); p.thumbnail((cw-16,ch-24)); g.alpha_composite(p,(x+cw//2-p.width//2,y+ch-12-p.height))
    d.ellipse((x-14,y-14,x+50,y+50),fill=(120,90,220),outline=(60,48,40),width=5); d.text((x+6,y-8),str(cost),font=F(42),fill=(255,255,255))
d.text((24,by+34),"다음",font=F(34),fill=(255,236,200))
p=T("Mage",2); p.thumbnail((120,160)); d.rounded_rectangle((18,by+84,150,by+270),18,fill=(230,214,180),outline=(60,48,40),width=5); g.alpha_composite(p,(84-p.width//2,by+262-p.height))
d.rounded_rectangle((x0,by+330,1100,by+380),24,fill=(30,40,56)); d.rounded_rectangle((x0+4,by+334,x0+4+int(926*0.8),by+376),22,fill=(160,110,240))
for t in range(1,10): d.line((x0+4+t*92,by+334,x0+4+t*92,by+376),fill=(30,40,56),width=4)
d.ellipse((x0-80,by+315,x0-6,by+389),fill=(160,110,240),outline=(60,48,40),width=5); d.text((x0-58,by+322),"8",font=F(44),fill=(255,255,255))
d.rounded_rectangle((1110,by+40,1296,by+290),30,fill=(120,200,80),outline=(60,48,40),width=7); d.text((1150,by+110),"자동",font=F(44),fill=(255,255,255)); d.text((1162,by+170),"ON",font=F(44),fill=(255,255,255))
d.rounded_rectangle((W//2-180,H-40,W//2+180,H-28),6,fill=(230,230,230))  # 홈 바
g.convert("RGB").save("/mnt/user-data/outputs/kit_battle_17promax.png"); print(g.size)
