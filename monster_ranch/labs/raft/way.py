import sys, re, math
from PIL import Image, ImageDraw
rows=[list(map(float,l.split(','))) for l in open(sys.argv[1]) if re.match(r'^\d+,',l)]
src=open('systems/raft/src/shared/Config.luau',encoding='utf-8').read()
rocks=[tuple(map(float,m)) for m in re.findall(r'^\t\t\{ (-?[\d.]+), (-?[\d.]+), ([\d.]+) \}',src,re.M)]
S=1.2;O=300
def pic(runs,step):
    im=Image.new('RGB',(720,720),(120,215,205));d=ImageDraw.Draw(im)
    c=lambda x,z:(int((x+O)*S),int((z+O)*S))
    def ring(x,z,r,**k):
        a,b=c(x-r,z-r),c(x+r,z+r);d.ellipse([a,b],**k)
    ring(0,0,289,outline=(255,255,255));ring(0,0,137,fill=(240,150,200))
    for r in rocks: ring(*r,fill=(200,120,90))
    for q in runs:
        p=[r for r in rows if r[0]==q]
        for i in range(0,len(p),step):
            _,t,x,z,r,*_=p[i]
            fx,fz=-math.sin(r),-math.cos(r)
            for a,w in ((47,21),(4,32),(-42,22)): ring(x+fx*a,z+fz*a,w,outline=(90,90,160))
        d.line([c(r[2],r[3]) for r in p],fill=(20,30,120),width=2)
        w=min(p,key=lambda r:r[8]);print('run',q,'worst',w[8],'at',w[1:5],'v mean',sum(r[5] for r in p)/len(p))
        ring(w[2],w[3],4,fill=(255,0,0))
    return im
a,b=pic([0],30),pic([1,2,3],12)
o=Image.new('RGB',(1440,720));o.paste(a,(0,0));o.paste(b,(720,0));o.save(sys.argv[2])
