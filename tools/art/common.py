from PIL import Image, ImageDraw, ImageChops
import math, random
PAL = {
 'ink':(0x16,0x1C,0x2E),'tan':(0xD5,0xB5,0x83),'teal':(0x3E,0x86,0x98),'cream':(0xEF,0xE1,0xAB),
 'white':(255,255,255),'brown':(0x97,0x7B,0x6B),'slate':(0x40,0x4E,0x75),'lteal':(0x5A,0xB3,0xAC),'pale':(0xED,0xE6,0xAC),
 # 확장색 (성광 계열) — 기존 팔레트와 어울리는 금빛·하늘색
 'gold':(0xF2,0xC9,0x4C),'dgold':(0xC0,0x8A,0x2E),'sky':(0x9C,0xE0,0xE6),'navy':(0x24,0x2F,0x4D),'dnavy':(0x10,0x15,0x24),
}
W = 192
def rgba(name, a=255): return PAL[name] + (a,)
def frame(sheet, col, row): return sheet.crop((col*W, row*W, (col+1)*W, (row+1)*W))
def up(img, k): return img.resize((img.width*k, img.height*k), Image.NEAREST)
def quantize_alpha(img, levels=(0,255)):
    # 픽셀아트 유지: 반투명 제거
    r,g,b,a = img.split()
    a = a.point(lambda v: 255 if v >= 128 else 0)
    return Image.merge('RGBA', (r,g,b,a))
def outline(img, color):
    """불투명 영역 바깥 1px 외곽선"""
    a = img.split()[3]
    out = Image.new('RGBA', img.size, (0,0,0,0))
    px = a.load(); op = out.load(); w,h = img.size
    for y in range(h):
        for x in range(w):
            if px[x,y] == 0:
                for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)):
                    nx,ny = x+dx,y+dy
                    if 0<=nx<w and 0<=ny<h and px[nx,ny] > 0:
                        op[x,y] = color; break
    out.alpha_composite(img)
    return out
