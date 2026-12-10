# AI 노이즈 정리: 배경 제거 -> 모드필터(질감 제거) -> 팔레트 양자화(색 수 제한) -> 외곽선 다시 칠하기
import sys
from PIL import Image, ImageFilter
import numpy as np
from scipy import ndimage
def clean(src,dst,ncol=22):
    im=Image.open(src).convert("RGB"); a=np.asarray(im).astype(int)
    bg=np.median(np.concatenate([a[:10].reshape(-1,3),a[:,:10].reshape(-1,3)]),0)
    diff=np.abs(a-bg).sum(2); soft=diff<=30
    lab,n=ndimage.label(soft); border=np.unique(np.concatenate([lab[0],lab[-1],lab[:,0],lab[:,-1]]))
    bgm=np.isin(lab,border[border>0]); ss=ndimage.sum(soft,lab,range(1,n+1)); bgm|=np.isin(lab,[i+1 for i,v in enumerate(ss) if v>400])
    # 바닥 그림자(배경보다 약간 어두운 회색) 제거
    sh=((diff<=75)|((diff<=140)&(np.arange(a.shape[0])[:,None]>a.shape[0]*0.8)))&((a.max(2)-a.min(2))<18)&(a.sum(2)>330); l2,_=ndimage.label(sh|bgm); bgm=np.isin(l2,np.unique(l2[bgm]))
    fg=~bgm; l3,n3=ndimage.label(fg); s=ndimage.sum(fg,l3,range(1,n3+1)); fg=l3==(int(np.argmax(s))+1); h=ndimage.binary_fill_holes(fg)&~fg; hl,hn=ndimage.label(h); hs=ndimage.sum(h,hl,range(1,hn+1)); fg=fg|np.isin(hl,[i+1 for i,v in enumerate(hs) if v<1500])
    sm=im.filter(ImageFilter.ModeFilter(5)).filter(ImageFilter.MedianFilter(3))
    q=sm.quantize(colors=ncol,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE).convert("RGB")
    q=q.filter(ImageFilter.ModeFilter(3))
    qa=np.asarray(q).copy()
    # 원본의 진한 선은 그대로 살림
    dark=a.sum(2)<170; qa[dark]=[38,30,26]
    out=np.dstack([qa,fg*255]).astype(np.uint8)
    ys,xs=np.where(fg); out=out[ys.min():ys.max()+1,xs.min():xs.max()+1]
    Image.fromarray(out,"RGBA").save(dst)
if __name__=="__main__":
    for k in sys.argv[1:]: clean(f"art/concept_A2/raw/{k}.png",f"art/concept_A2/cut/{k}.png")
