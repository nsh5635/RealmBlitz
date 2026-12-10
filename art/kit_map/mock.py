from PIL import Image, ImageDraw, ImageFont
import glob
F=lambda s: ImageFont.truetype("MaplestoryBold.otf",s)
B="/mnt/user-data/uploads/게임용 아트/fantasy_army/Battle Siege/Png/"
def T(n,l): i=Image.open(glob.glob(B+f"Troops/{n}/{n} Lv{l}/Idle/*.png")[0]).convert("RGBA"); return i.crop(i.getbbox())
def E(n): i=Image.open(glob.glob(B+f"Enemies/E{n}/Idle/*.png")[0]).convert("RGBA"); return i.crop(i.getbbox())
S=0.42; W,Ht=720,1280; top=95; mapH=960
g=Image.new("RGBA",(W,Ht),(0,0,0,255)); g.paste(Image.open("art/kit_map/map_kit.png").convert("RGBA"),(0,top))
d=ImageDraw.Draw(g); U=[]
def put(img,x,y,team,hp=1.0,sc=S): U.append((y,x,team,hp,img.resize((round(img.width*sc),round(img.height*sc)),Image.LANCZOS)))
put(E(6),515,top+420,"r",0.8,0.55); put(E(1),200,top+400,"r",0.7); put(E(4),300,top+360,"r")
put(E(7),190,top+610,"r",0.5); put(E(2),262,top+640,"r"); put(E(3),540,top+620,"r",0.4)
put(T("Guard",1),215,top+700,"b",0.9); put(T("Swordman",0),300,top+735,"b"); put(T("Paladin",2),470,top+680,"b",0.7)
put(T("Pikeman",1),400,top+770,"b"); put(T("Archer",0),600,top+740,"b"); put(T("Mage",2),110,top+760,"b",0.6); put(T("Warrior",1),540,top+870,"b")
for y,x,team,hp,im in sorted(U,key=lambda u:u[0]):
    col=(70,130,230) if team=="b" else (220,70,60)
    rw=int(min(max(im.width*0.6,30),110))
    r=Image.new("RGBA",(rw+16,16),(0,0,0,0)); ImageDraw.Draw(r).ellipse((1,1,rw+14,14),outline=col+(230,),width=3)
    g.alpha_composite(r,(int(x-r.width/2),int(y-10))); g.alpha_composite(im,(int(x-im.width/2),int(y-im.height)))
    bw=40; yb=y-im.height-8
    d.rounded_rectangle((x-bw/2-1,yb,x+bw/2+1,yb+6),2,fill=(40,32,24)); d.rounded_rectangle((x-bw/2,yb+1,x-bw/2+int(bw*hp),yb+5),2,fill=col)
def hpbar(x,y,v,col):
    d.rounded_rectangle((x-34,y,x+34,y+10),4,fill=(50,40,30)); d.rounded_rectangle((x-33,y+1,x-33+int(66*v),y+9),4,fill=col)
for x,y,v in [(190,top+310,0.55),(515,top+310,1.0),(360,top+210,1.0)]: hpbar(x,y,v,(214,80,70))
for x,y,v in [(190,top+810,0.85),(515,top+810,0.6),(360,top+952,1.0)]: hpbar(x,y,v,(80,140,220))
d.rectangle((0,0,W,top),fill=(52,70,96)); d.rectangle((0,top-4,W,top),fill=(240,190,90))
d.text((20,22),"행복한성주  Lv.28",font=F(24),fill=(255,255,255))
d.rounded_rectangle((300,10,520,52),14,fill=(255,236,200),outline=(60,48,40),width=3); d.text((370,16),"00:48",font=F(28),fill=(190,60,40))
d.rounded_rectangle((540,10,712,52),14,fill=(255,236,200),outline=(60,48,40),width=3); d.text((588,16),"0 : 0",font=F(24),fill=(60,48,40))
by=top+mapH; d.rectangle((0,by,W,Ht),fill=(52,70,96)); d.rectangle((0,by,W,by+4),fill=(240,190,90))
for i,(n,l,cost) in enumerate([("Guard",1,3),("Archer",0,3),("Pikeman",1,3),("Paladin",2,5)]):
    x=96+i*122; y=by+18
    d.rounded_rectangle((x,y,x+112,y+140),14,fill=(255,236,200),outline=(60,48,40),width=4)
    p=T(n,l); p.thumbnail((104,120)); g.alpha_composite(p,(x+56-p.width//2,y+134-p.height))
    d.ellipse((x-8,y-8,x+26,y+26),fill=(120,90,220),outline=(60,48,40),width=3); d.text((x+3,y-4),str(cost),font=F(22),fill=(255,255,255))
d.text((14,by+18),"다음",font=F(18),fill=(255,236,200))
p=T("Mage",2); p.thumbnail((64,84)); d.rounded_rectangle((10,by+44,80,by+140),10,fill=(230,214,180),outline=(60,48,40),width=3); g.alpha_composite(p,(45-p.width//2,by+136-p.height))
d.rounded_rectangle((96,by+176,580,by+204),12,fill=(30,40,56)); d.rounded_rectangle((98,by+178,98+384,by+202),11,fill=(160,110,240))
d.ellipse((60,by+168,100,by+208),fill=(160,110,240),outline=(60,48,40),width=3); d.text((73,by+174),"8",font=F(22),fill=(255,255,255))
d.rounded_rectangle((598,by+30,712,by+140),16,fill=(120,200,80),outline=(60,48,40),width=4); d.text((612,by+60),"자동",font=F(22),fill=(255,255,255)); d.text((612,by+92),"ON",font=F(22),fill=(255,255,255))
g.convert("RGB").save("art/kit_map/mock_battle2.png")
PW,PH=1320,2868; gh=round(1280*PW/720)
ph=Image.new("RGB",(PW,PH),(14,12,10)); ph.paste(g.convert("RGB").resize((PW,gh),Image.LANCZOS),(0,(PH-gh)//2))
ImageDraw.Draw(ph).text((40,80),"엘도리아 연대기 · 키트 맵 + 키트 유닛 시안 (가상)",font=F(48),fill=(255,220,140))
ph.save("/mnt/user-data/outputs/kit_map_battle_iphone.png")
