import glob, math, numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
fp=glob.glob("/home/claude/realmblitz/**/NanumGothic*.ttf",recursive=True)[0]
fb=ImageFont.truetype(fp,22); fs=ImageFont.truetype(fp,15)
def trim(im):
    bb=im.getbbox(); return im.crop(bb) if bb else im
px=Image.open("/home/claude/cut/pixel.png").convert("RGBA")
a=np.asarray(px).copy(); white=(a[...,:3].min(-1)>232).astype(np.uint8); ff=white.copy(); m=np.zeros((a.shape[0]+2,a.shape[1]+2),np.uint8)
for s in ((0,0),(a.shape[1]-1,0),(0,a.shape[0]-1),(a.shape[1]-1,a.shape[0]-1)): cv2.floodFill(ff,m,s,2)
a[...,3]=np.where(ff==2,0,255); px=trim(Image.fromarray(a))
def frames(kind):
    out=[]
    for anim in ("walk","walk","attack"):
        for i in range(8):
            if kind=="pixel": out.append((px,int(round(abs(math.cos(i/8*2*math.pi))*2)) if anim=="walk" else 0,"nearest"))
            elif kind=="cut": out.append((trim(Image.open(f"/home/claude/cut/fr/{anim}_{i}.png")),0,"smooth"))
            else: out.append((trim(Image.open(f"/home/claude/k3d/fr/{anim}_{i}.png")),0,"smooth"))
    return out
F={k:frames(k) for k in ("pixel","cut","3d")}
labels=[("① 카툰 도트",["AI 그림을 진짜 도트로 정리","동작은 프레임마다 따로 그려야 함","(여기선 위아래 흔들림만)"]),
        ("② 일러스트 + 뼈대",["AI 그림 한 장을 부위로 잘라","관절을 돌려서 걷기·공격"]),
        ("③ 3D 카툰",["3D 모델을 만들어","원하는 동작·각도로 찍음"])]
COLW=330; Wt=COLW*3+40; Ht=600; out=[]
for f in range(24):
    fr=Image.new("RGBA",(Wt,Ht),(228,240,250,255)); d=ImageDraw.Draw(fr)
    for c,k in enumerate(("pixel","cut","3d")):
        x0=20+c*COLW
        d.text((x0+8,10),labels[c][0],fill=(20,33,74),font=fb)
        for j,l in enumerate(labels[c][1]): d.text((x0+8,42+j*19),l,fill=(74,78,92),font=fs)
        im,bob,mode=F[k][f]
        hgt=280; sc=hgt/im.height; big=im.resize((max(1,int(im.width*sc)),hgt),Image.NEAREST if mode=="nearest" else Image.LANCZOS)
        fr.alpha_composite(big,(x0+(COLW-big.width)//2, 115-int(bob*sc)))
        gy=470; d.text((x0+14,gy-24),"실제 게임 크기 (키 72px)",fill=(74,78,92),font=fs)
        d.rectangle([x0+10,gy,x0+COLW-10,gy+110],fill=(166,214,90)); d.rectangle([x0+10,gy+85,x0+COLW-10,gy+110],fill=(108,181,68))
        hgt=72; sc=hgt/im.height; sm=im.resize((max(1,int(im.width*sc)),hgt),Image.NEAREST if mode=="nearest" else Image.LANCZOS)
        fr.alpha_composite(sm,(x0+(COLW-sm.width)//2, gy+92-hgt-int(bob*sc)))
    out.append(fr.convert("RGB"))
out[0].save("/mnt/user-data/outputs/art_style_compare.gif",save_all=True,append_images=out[1:],duration=110,loop=0)
out[20].save("/mnt/user-data/outputs/art_style_compare.png")
