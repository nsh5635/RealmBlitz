from PIL import Image, ImageDraw, ImageFont, ImageFilter
F=lambda s: ImageFont.truetype("MaplestoryBold.otf",s)
C="art/concept_A/cut/"
U={k:Image.open(C+k+".png") for k in ["knight","archer","lancer","mage","swordsman","priest","goblin","orc","minotaur","giant"]}
HS={"knight":78,"archer":80,"lancer":100,"mage":96,"swordsman":84,"priest":96,"goblin":56,"orc":102,"minotaur":122,"giant":230}
def sprite(img,H):
    s=img.resize((max(1,round(img.width*H*2/img.height)),H*2),Image.LANCZOS)
    edge=s.getchannel("A").filter(ImageFilter.MaxFilter(5))
    out=Image.new("RGBA",s.size,(0,0,0,0)); out.paste(Image.new("RGBA",s.size,(45,38,30,255)),(0,0),edge); out.alpha_composite(s)
    return out.resize((out.width//2,out.height//2),Image.LANCZOS)
W,Ht=720,1280; top=95; mapH=960
g=Image.new("RGBA",(W,Ht),(0,0,0,255)); g.paste(Image.open("art/concept_ghibli/battlemap.png").convert("RGBA").resize((W,mapH)),(0,top))
d=ImageDraw.Draw(g); units=[]
def put(k,x,y,team,hp=1.0,flip=False):
    img=sprite(U[k],HS[k]); img=img.transpose(Image.FLIP_LEFT_RIGHT) if flip else img
    units.append((y,k,x,team,hp,img))
def draw():
    for y,k,x,team,hp,img in sorted(units,key=lambda u:u[0]):
        col=(70,130,230) if team=="b" else (220,70,60)
        rw=int(min(max(img.width*0.7,30),150))
        sh=Image.new("RGBA",(rw+18,18),(0,0,0,0)); rd=ImageDraw.Draw(sh)
        rd.ellipse((0,0,rw+17,17),fill=(30,40,20,100)); rd.ellipse((2,2,rw+15,15),outline=col+(220,),width=2)
        g.alpha_composite(sh,(int(x-sh.width/2),int(y-9))); g.alpha_composite(img,(int(x-img.width/2),int(y-img.height)))
        bw=70 if k=="giant" else 42; yb=y-img.height-10
        d.rounded_rectangle((x-bw/2-1,yb,x+bw/2+1,yb+6),2,fill=(40,32,24)); d.rounded_rectangle((x-bw/2,yb+1,x-bw/2+int(bw*hp),yb+5),2,fill=col)
def hpbar(x,y,v,col):
    d.rounded_rectangle((x-36,y,x+36,y+10),4,fill=(60,46,32)); d.rounded_rectangle((x-35,y+1,x-35+int(70*v),y+9),4,fill=col)
for x,y,v in [(190,top+300,0.55),(515,top+300,1.0),(360,top+205,1.0)]: hpbar(x,y,v,(214,96,80))
for x,y,v in [(190,top+800,0.85),(515,top+800,0.6),(360,top+942,1.0)]: hpbar(x,y,v,(96,150,214))
put("giant",525,top+440,"r",0.8); put("minotaur",230,top+425,"r",0.7); put("orc",340,top+375,"r")
put("goblin",150,top+610,"r",0.5); put("goblin",262,top+650,"r"); put("orc",565,top+650,"r",0.4,True)
put("knight",205,top+725,"b",0.9); put("swordsman",305,top+750,"b"); put("lancer",450,top+700,"b",0.7)
put("priest",395,top+810,"b"); put("archer",615,top+770,"b"); put("mage",115,top+800,"b",0.6)
draw()
d.rectangle((0,0,W,top),fill=(74,58,40)); d.rectangle((0,top-4,W,top),fill=(196,160,96))
d.rounded_rectangle((8,8,60,60),10,fill=(232,214,170),outline=(120,90,50),width=3)
kn=U["knight"]; face=kn.crop((int(kn.width*0.25),0,int(kn.width*0.85),int(kn.width*0.6))).resize((48,48)); g.alpha_composite(face,(10,10))
d.text((70,8),"행복한성주",font=F(24),fill=(250,238,206)); d.text((70,40),"Lv.28",font=F(18),fill=(230,210,160))
d.rounded_rectangle((300,10,520,52),12,fill=(232,214,170),outline=(120,90,50),width=3); d.text((370,16),"00:48",font=F(28),fill=(150,50,40))
d.rounded_rectangle((540,10,712,52),12,fill=(232,214,170),outline=(120,90,50),width=3)
d.text((556,18),"탑",font=F(20),fill=(70,110,170)); d.text((588,16),"0 : 0",font=F(24),fill=(90,60,30)); d.text((664,18),"탑",font=F(20),fill=(190,70,60))
d.rounded_rectangle((210,top+10,510,top+50),14,fill=(60,40,28)); d.text((232,top+16),"거인 출현!  마나 2배!",font=F(24),fill=(255,220,120))
by=top+mapH; d.rectangle((0,by,W,Ht),fill=(74,58,40)); d.rectangle((0,by,W,by+4),fill=(196,160,96))
for i,(k,cost) in enumerate([("swordsman",4),("mage",5),("priest",4),("knight",3)]):
    x=96+i*122; y=by+18
    d.rounded_rectangle((x,y,x+112,y+140),12,fill=(240,226,190),outline=(150,110,60),width=4)
    p=U[k]; ph=124; pw=round(p.width*ph/p.height)
    if pw>104: pw=104; ph=round(p.height*pw/p.width)
    g.alpha_composite(p.resize((pw,ph),Image.LANCZOS),(x+56-pw//2,y+136-ph))
    d.ellipse((x-8,y-8,x+26,y+26),fill=(110,170,220),outline=(60,90,140),width=3); d.text((x+3,y-4),str(cost),font=F(22),fill=(255,255,255))
d.text((14,by+18),"다음",font=F(18),fill=(240,220,170))
nk=U["lancer"]; ni=nk.resize((round(nk.width*90/nk.height),90),Image.LANCZOS)
d.rounded_rectangle((10,by+44,80,by+140),10,fill=(225,205,165),outline=(150,110,60),width=3); g.alpha_composite(ni,(45-ni.width//2,by+138-90))
d.rounded_rectangle((96,by+176,580,by+204),12,fill=(50,40,28)); d.rounded_rectangle((98,by+178,98+int(480*0.8),by+202),11,fill=(150,110,220))
for t in range(1,10): d.line((98+t*48,by+178,98+t*48,by+202),fill=(50,40,28),width=2)
d.ellipse((60,by+168,100,by+208),fill=(150,110,220),outline=(90,60,140),width=3); d.text((73,by+174),"8",font=F(22),fill=(255,255,255))
d.rounded_rectangle((598,by+30,712,by+140),14,fill=(120,160,90),outline=(70,100,50),width=4); d.text((612,by+60),"자동",font=F(22),fill=(255,255,240)); d.text((612,by+92),"ON",font=F(22),fill=(255,255,240))
g.convert("RGB").save("art/concept_A/battle_mock_A.png")
PW,PH=1320,2868; s=PW/720; gh=round(1280*s)
ph=Image.new("RGB",(PW,PH),(14,12,10)); ph.paste(g.convert("RGB").resize((PW,gh),Image.LANCZOS),(0,(PH-gh)//2))
ImageDraw.Draw(ph).text((40,80),"엘도리아 연대기 · A안 '그림책 왕국' 전투 화면 (가상)",font=F(46),fill=(240,210,140))
ph.save("/mnt/user-data/outputs/conceptA_battle_iphone.png")
