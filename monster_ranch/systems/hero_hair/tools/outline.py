# python systems/hero_hair/tools/outline.py, after tools/outline.luau: which heads are alike, and all of them on one page (build/shots/hero_outline.png)
import sys
from PIL import Image, ImageDraw
import numpy as np
N=60
rows=[l.split(' ') for l in open('build/hero_outline.txt').read().splitlines()]
M={}
for i,s,t in rows:
    a=np.frombuffer(t.encode(),dtype=np.uint8).reshape(2,N,N)-48
    M[i]=(s,a.astype(bool))
# her head and shoulders are there for everybody
yy,xx=np.mgrid[0:N,0:N]
def body(m):
    return m
def like(a,b):
    r=[]
    for k in (0,1):
        A,B=a[k],b[k]
        best=0
        for d in (-1,0,1):
            C=np.roll(B,d,0); best=max(best,(A&C).sum()/max(1,(A|C).sum()))
        r.append(best)
    return r[0]*.65+r[1]*.35
ids=sorted(M)
near=[]
for i in ids:
    l=sorted(((like(M[i][1],M[j][1]),j) for j in ids if j!=i),reverse=True)
    near.append((l[0][0],i,l[:3]))
near.sort(reverse=True)
for s,i,l in near[:26]:
    print(f"{i:14s} {M[i][0]:12s} "+", ".join(f"{j} {v:.2f}" for v,j in l))
C=13; W=N*2+6; H=N+14
im=Image.new('RGB',(C*W,((len(ids)-1)//C+1)*H),'white'); d=ImageDraw.Draw(im)
for n,i in enumerate(ids):
    x,y=n%C*W,n//C*H
    for k in (0,1):
        m=M[i][1][k]
        im.paste(Image.fromarray(np.where(m,40,235).astype(np.uint8)),(x+k*N,y))
    d.text((x+2,y+N),i,fill='red')
im.save('build/shots/hero_outline.png'); print(im.size)
