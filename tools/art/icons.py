from PIL import Image, ImageDraw
import os
G='/home/claude/gproj/'
TS=G+'Tiny Swords (Free Pack)/Tiny Swords (Free Pack)/'
OUT=G+'art/ui/'; os.makedirs(OUT,exist_ok=True)
U=6; N=32; S=U*N   # 192px canvas, 6px "pixel"
def frame(bg_top,bg_bot,rim=(232,184,74),rim_dark=(166,108,38)):
    im=Image.new('RGBA',(S,S),(0,0,0,0)); d=ImageDraw.Draw(im)
    def px(x,y,c): d.rectangle((x*U,y*U,x*U+U-1,y*U+U-1),fill=c)
    for y in range(N):
        for x in range(N):
            # rounded corners
            cx=min(x,N-1-x); cy=min(y,N-1-y)
            if cx+cy<2: continue
            edge=min(cx,cy)
            if edge==0 or (cx+cy==2): px(x,y,(43,29,20,255))
            elif edge==1: px(x,y,rim+(255,) if (x+y)%7 else (255,232,150,255))
            elif edge==2: px(x,y,rim_dark+(255,))
            elif edge==3: px(x,y,(43,29,20,255))
            else:
                t=(y-4)/(N-8); band=min(2,int(t*3))
                c=tuple(int(bg_top[i]+(bg_bot[i]-bg_top[i])*band/2) for i in range(3))
                px(x,y,c+(255,))
    return im
def strip(path,idx,fw=None):
    im=Image.open(path).convert('RGBA'); h=im.height; fw=fw or h
    return im.crop((idx*fw,0,idx*fw+fw,h))
def paste_c(base,im,scale=1.0,dx=0,dy=0,resample=Image.NEAREST):
    im=im.resize((int(im.width*scale),int(im.height*scale)),resample)
    base.alpha_composite(im,((S-im.width)//2+dx,(S-im.height)//2+dy))
def clip(base):
    # 안쪽(테두리 4칸 안)만 남기고 바깥 침범 제거 후 테두리 다시 그림
    return base
def make(name,top,bot,layers):
    fr=frame(top,bot)
    inner=Image.new('RGBA',(S,S),(0,0,0,0))
    for f in layers: f(inner)
    # 안쪽 영역 마스크
    m=Image.new('L',(S,S),0); ImageDraw.Draw(m).rounded_rectangle((4*U,4*U,S-4*U-1,S-4*U-1),radius=2*U,fill=255)
    inner.putalpha(Image.composite(inner.getchannel('A'),Image.new('L',(S,S),0),m))
    fr.alpha_composite(inner)
    fr.save(OUT+name+'.png'); return fr
PF=TS+'Particle FX/'
ICON=TS+'UI Elements/UI Elements/Icons/'
WF=G+'Warfare/Warfare/'

def flame(b):
    d=ImageDraw.Draw(b)
    import math
    def px(x,y,c): d.rectangle((x*U,y*U,x*U+U-1,y*U+U-1),fill=c)
    layers=[(11,(120,20,10,255)),(9,(220,60,20,255)),(6.5,(255,150,30,255)),(4,(255,230,90,255)),(2,(255,255,220,255))]
    for r,c in layers:
        for y in range(5,28):
            for x in range(5,27):
                fx=(x-16)+0.5; fy=y-19
                # 물방울 모양: 아래 둥글고 위로 갈수록 뾰족 + 흔들림
                if fy>0: inside=fx*fx+fy*fy*1.3<r*r
                else:
                    w=r*(1+fy/(r*1.9)); w+=math.sin(fy*0.9)*1.2*(r/11)
                    inside=abs(fx-math.sin(fy*0.5)*1.5)<max(0,w)
                if inside: px(x,y,c)
icons={}
icons['skill_aoe']=make('skill_aoe',(70,40,110),(25,15,50),[
    lambda b: paste_c(b,strip(PF+'Explosion_02.png',1),1.1,0,4,Image.LANCZOS),
    lambda b: paste_c(b,Image.open(ICON+'Icon_05.png').convert('RGBA'),1.3,0,-4)])
king=[f for f in os.listdir(WF+'King/King Avatar') if f.endswith('01.png')][0]
def speed(b):
    d=ImageDraw.Draw(b)
    for i,(x,y,l) in enumerate([(30,60,40),(26,96,52),(34,132,36)]):
        d.rectangle((x,y,x+l,y+U-1),fill=(255,226,120,230))
icons['skill_king']=make('skill_king',(150,60,40),(70,20,20),[speed,
    lambda b: paste_c(b,Image.open(WF+'King/King Avatar/'+king).convert('RGBA'),150/Image.open(WF+'King/King Avatar/'+king).width,14,6,Image.LANCZOS)])
icons['skill_fire']=make('skill_fire',(120,40,20),(40,10,5),[flame, lambda b: paste_c(b,strip(PF+'Fire_02.png',3),1.6,0,48)])
icons['skill_water']=make('skill_water',(30,80,140),(10,25,60),[lambda b: paste_c(b,strip(PF+'Water Splash.png',2),1.25,0,10,Image.LANCZOS)])
def wind(b):
    fr=strip(PF+'Dust_02.png',3)
    r,g,bb,a=fr.split()
    tint=Image.merge('RGBA',(r.point(lambda v:int(v*0.6)),g,bb,a))
    paste_c(b,tint,2.6,0,6)
    d=ImageDraw.Draw(b)
    for (x0,y0,w) in [(40,56,70),(60,86,90),(36,120,60)]:
        for k in range(0,w,U): d.rectangle((x0+k,y0+int(6*((k//U)%3==0)),x0+k+U-1,y0+U-1+int(6*((k//U)%3==0))),fill=(220,255,245,220))
icons['skill_wind']=make('skill_wind',(30,110,100),(10,45,45),[wind])
icons['skill_none']=make('skill_none',(90,70,130),(35,25,60),[lambda b: paste_c(b,strip(TS+'Units/Blue Units/Monk/Heal_Effect.png',5),1.0,0,4,Image.LANCZOS)])
sheet=Image.new('RGBA',(S*len(icons),S),(30,30,30,255))
for i,k in enumerate(icons): sheet.alpha_composite(icons[k],(i*S,0))
sheet.save('/tmp/icons_sheet.png'); print(list(icons))
