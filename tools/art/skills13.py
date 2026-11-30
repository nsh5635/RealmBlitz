# v0.13 새 스킬 6종 아이콘 (icons.py의 액자·도구 재사용)
import math, os
src=open('/home/claude/art/icons.py').read()
exec(src[:src.index("icons={}")])
def grid(b, rows, pal, ox=0, oy=0):
    d=ImageDraw.Draw(b)
    for y,row in enumerate(rows):
        for x,ch in enumerate(row):
            c=pal.get(ch)
            if c: d.rectangle(((x+ox)*U,(y+oy)*U,(x+ox)*U+U-1,(y+oy)*U+U-1),fill=c+(255,))
def meteor(b):
    d=ImageDraw.Draw(b)
    for i in range(14):
        t=i/13; x=8+t*12; y=6+t*12; r=1.5+t*4.5
        col=(255,int(230-150*t),int(120-100*t))
        for yy in range(int(y-r),int(y+r)+1):
            for xx in range(int(x-r),int(x+r)+1):
                if (xx-x)**2+(yy-y)**2<=r*r: d.rectangle((xx*U,yy*U,xx*U+U-1,yy*U+U-1),fill=col+(230,))
    for yy in range(16,28):
        for xx in range(14,28):
            if (xx-21)**2+(yy-22)**2<=30: d.rectangle((xx*U,yy*U,xx*U+U-1,yy*U+U-1),fill=(110,70,50,255))
            if (xx-20)**2+(yy-21)**2<=8: d.rectangle((xx*U,yy*U,xx*U+U-1,yy*U+U-1),fill=(160,110,80,255))
def snow(b):
    d=ImageDraw.Draw(b); c=(220,245,255,255); cx,cy=16,16
    for k in range(6):
        a=k*math.pi/3
        for r in range(0,11):
            x=cx+math.cos(a)*r; y=cy+math.sin(a)*r
            d.rectangle((int(x)*U,int(y)*U,int(x)*U+U-1,int(y)*U+U-1),fill=c)
        for s in (-1,1):
            for r in range(1,4):
                bx=cx+math.cos(a)*7+math.cos(a+s*2.2)*r; by=cy+math.sin(a)*7+math.sin(a+s*2.2)*r
                d.rectangle((int(bx)*U,int(by)*U,int(bx)*U+U-1,int(by)*U+U-1),fill=c)
    d.rectangle((15*U,15*U,17*U+U-1,17*U+U-1),fill=(120,200,255,255))
def heal(b):
    d=ImageDraw.Draw(b)
    for r,c in [(12,(255,250,200,90)),(9,(255,245,170,140))]:
        for yy in range(32):
            for xx in range(32):
                if (xx-16)**2+(yy-16)**2<=r*r: d.rectangle((xx*U,yy*U,xx*U+U-1,yy*U+U-1),fill=c)
    for (x0,y0,x1,y1) in [(13,7,18,25),(7,13,24,18)]:
        d.rectangle((x0*U,y0*U,x1*U+U-1,y1*U+U-1),fill=(40,150,60,255))
    for (x0,y0,x1,y1) in [(14,8,17,24),(8,14,23,17)]:
        d.rectangle((x0*U,y0*U,x1*U+U-1,y1*U+U-1),fill=(120,235,120,255))
def warcry(b):
    pal={'k':(40,25,20),'r':(230,70,50),'R':(150,30,30),'y':(255,220,90),'w':(255,255,255),'s':(210,210,220)}
    grid(b,[
"..........kk....",
".........kyyk...",
"........kyyyk...",
".......kyyyk....",
"..kkkkkyyyk..k..",
".kRrrrryyk..kw..",
".kRrrrryyk.kw...",
".kRrrrryyk......",
".kRrrrryyk.kww..",
".kRrrrryyk......",
"..kkkkkyyyk.kw..",
".......kyyyk..kw",
"........kyyyk...",
".........kyyk...",
"..........kk....",
"................"],pal,8,8)
    b2=b
def trap(b):
    pal={'k':(30,25,25),'s':(200,205,215),'S':(120,125,140),'n':(140,90,50),'N':(90,55,30)}
    grid(b,[
"................",
"................",
"..k...k...k...k.",
".ksk.ksk.ksk.ksk",
".ksk.ksk.ksk.ksk",
"kssSksSkkssSkssS",
"kssSksSkkssSkssS",
"kNNNNNNNNNNNNNNk",
"knnnnnnnnnnnnnnk",
"kNNNNNNNNNNNNNNk",
".kkkkkkkkkkkkkk.",
"................"],pal,8,12)
def bolt(b):
    pal={'k':(40,30,10),'y':(255,240,90),'Y':(255,255,220),'o':(240,170,30)}
    grid(b,[
".......kkkkk",
"......kYyyk.",
".....kYyyk..",
"....kYyyk...",
"...kYyykkkk.",
"..kYyyyyyok.",
"..kkkkYyok..",
"....kYyok...",
"...kYyok....",
"..kYyok.....",
".kYok.......",
".kok........",
".kk........."],pal,10,9)
icons={}
icons['skill_meteor']=make('skill_meteor',(110,40,30),(40,10,10),[meteor])
icons['skill_freeze']=make('skill_freeze',(40,90,150),(10,30,70),[snow])
icons['skill_heal']=make('skill_heal',(60,120,60),(20,50,25),[heal])
icons['skill_warcry']=make('skill_warcry',(140,60,30),(60,20,10),[warcry])
icons['skill_trap']=make('skill_trap',(80,70,60),(30,25,20),[trap])
icons['skill_lightning']=make('skill_lightning',(60,50,120),(20,15,50),[bolt])
sheet=Image.new('RGBA',(S*len(icons),S),(30,30,30,255))
for i,k in enumerate(icons): sheet.alpha_composite(icons[k],(i*S,0))
sheet.save('/tmp/skills13.png'); print(list(icons))
