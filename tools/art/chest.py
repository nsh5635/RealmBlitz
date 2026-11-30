from PIL import Image, ImageDraw
U=6; N=32; S=U*N
OUT='/home/claude/gproj/art/ui/'
OL=(43,29,20,255); W1=(150,88,44,255); W2=(118,66,32,255); W3=(184,116,60,255)
G1=(240,192,76,255); G2=(186,128,40,255); G3=(255,236,160,255); DK=(60,36,20,255)
def chest(opened):
    im=Image.new('RGBA',(S,S),(0,0,0,0)); d=ImageDraw.Draw(im)
    def r(x0,y0,x1,y1,c): d.rectangle((x0*U,y0*U,(x1+1)*U-1,(y1+1)*U-1),fill=c)
    # 그림자
    r(5,28,26,29,(0,0,0,70))
    # 몸통
    r(4,16,27,28,OL); r(5,17,26,27,W1)
    for y in (19,22,25): r(5,y,26,y,W2)
    r(5,17,26,17,W3)
    # 금속 띠
    for x in (8,23): r(x-1,16,x,28,OL); r(x-1,17,x,27,G2); r(x-1,17,x-1,27,G1)
    r(4,26,27,27,G2); r(5,26,26,26,G1)
    if not opened:
        # 뚜껑 (둥근)
        r(5,8,26,16,OL); r(4,10,27,16,OL)
        r(6,9,25,15,W1); r(5,11,26,15,W1); r(6,9,25,9,W3); r(5,11,5,15,W2)
        for x in (8,23): r(x-1,8,x,16,OL); r(x-1,9,x,15,G2); r(x-1,9,x-1,15,G1)
        r(4,15,27,16,OL); r(5,15,26,15,G2); r(5,15,26,15,G1)
        # 자물쇠
        r(14,13,17,19,OL); r(15,14,16,18,G1); r(15,17,16,17,DK); r(15,14,16,14,G3)
    else:
        # 빛
        glow=Image.new('RGBA',(S,S),(0,0,0,0)); gd=ImageDraw.Draw(glow)
        for k,a in [(12,60),(9,90),(6,130)]:
            gd.ellipse(((16-k)*U,(14-k)*U,(16+k)*U,(14+k*0.8)*U),fill=(255,230,120,a))
        im.alpha_composite(glow)
        # 열린 뚜껑 (뒤로 젖힘)
        r(5,3,26,9,OL); r(6,4,25,8,W2); r(6,4,25,4,W3)
        for x in (8,23): r(x-1,3,x,9,OL); r(x-1,4,x,8,G2)
        # 안쪽 + 금화·보석
        r(5,14,26,17,OL); r(6,15,25,16,DK)
        for (x,y,c) in [(9,13,G1),(11,12,G3),(13,13,G1),(15,11,G1),(17,12,G3),(19,13,G1),(21,12,G1),(12,14,G2),(16,13,G2),(20,14,G2)]:
            r(x,y,x+1,y+1,OL); r(x,y,x,y,c)
        r(14,10,15,11,(90,200,255,255)); r(18,11,19,12,(240,80,110,255))
        # 반짝이
        for (x,y) in [(6,6),(25,7),(11,2),(21,2)]:
            r(x,y-1,x,y+1,G3); r(x-1,y,x+1,y,G3)
    return im
a=chest(False); b=chest(True)
a.save(OUT+'chest_closed.png'); b.save(OUT+'chest_open.png')
o=Image.new('RGBA',(S*2,S),(40,60,80,255)); o.alpha_composite(a,(0,0)); o.alpha_composite(b,(S,0)); o.save('/tmp/chest.png')
