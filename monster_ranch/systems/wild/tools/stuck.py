"""Where the piece that says "wild" is stuck into the fur of each body (client/Mark): writes systems/wild/src/shared/Stuck.luau.

    python systems/wild/tools/stuck.py        half a minute, 1 core, no queue; then look at build/labs/stuck/sheet1.jpg, sheet2.jpg, sheet4.jpg

It draws the far copy of every body in content/pets from before and from behind, tries the points of the skin over the eyes, and takes the
one where the leaf is seen best from both sides, near the crown, and covers no eye.
"""
import subprocess,time
from pathlib import Path
Path('build/labs/stuck').mkdir(parents=True,exist_ok=True)
Path('build/labs/stuck/rows.txt').write_text(subprocess.run([str(Path.home()/'.rokit/bin/lune.exe'),'run','systems/wild/tools/stuck'],capture_output=True,text=True,encoding='utf-8',check=True).stdout,encoding='utf-8')
import json,sys,numpy as np,numba as nb
from PIL import Image,ImageDraw
N=84
rows=[]
for l in open('build/labs/stuck/rows.txt',encoding='utf-8'):
    if not l.startswith('ROW'): continue
    p=l.split(); crown=np.array([float(v) for v in p[3].split(',')]); eyes=np.array([[float(v) for v in e.split(',')] for e in p[4].split('/')]) if len(p)>4 else np.zeros((0,5))
    t=np.fromfile(f'build/labs/stuck/{p[1]}_{p[2]}.f32',np.float32).reshape(-1,12)
    w=np.clip((np.linalg.norm(eyes[0,:3]-eyes[1,:3]) if len(eyes)>1 else .3)*1.75,.3,.75)
    rows.append((p[1],int(p[2]),crown,eyes,t,w))
kit=json.load(open('build/labs/stuck/kit.json'))
def mesh(name):
    v=[];c=[]
    for q in kit[name]:
        x=np.array([q['x'],q['y'],q['z']]).T; f=np.array(q['f']).reshape(-1,3)-1
        v.append(x[f]); k=np.array(q['c']); k=k[::3] if len(k)>=3*len(f) else np.resize(k,len(f)); c.append(np.stack([k//65536,k//256%256,k%256],1))
    return np.concatenate(v),np.concatenate(c)
@nb.njit(cache=True)
def draw(tri,col,im,z,ids,who,n):
    for i in range(len(tri)):
        a,b,c=tri[i,0],tri[i,1],tri[i,2]
        ar=(b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
        if abs(ar)<1e-9: continue
        nx=(b[1]-a[1])*(c[2]-a[2])-(b[2]-a[2])*(c[1]-a[1]); ny=(b[2]-a[2])*(c[0]-a[0])-(b[0]-a[0])*(c[2]-a[2]); L=(nx*nx+ny*ny+ar*ar)**.5+1e-9
        s=.62+.38*abs(ar)/L
        for y in range(max(0,int(min(a[1],b[1],c[1]))),min(n-1,int(max(a[1],b[1],c[1]))+1)+1):
            for x in range(max(0,int(min(a[0],b[0],c[0]))),min(n-1,int(max(a[0],b[0],c[0]))+1)+1):
                px,py=x+.5,y+.5
                w1=((b[0]-px)*(c[1]-py)-(b[1]-py)*(c[0]-px))/ar; w2=((c[0]-px)*(a[1]-py)-(c[1]-py)*(a[0]-px))/ar; w3=1-w1-w2
                if w1<0 or w2<0 or w3<0: continue
                d=w1*a[2]+w2*b[2]+w3*c[2]
                if d>z[y,x]:
                    z[y,x]=d; ids[y,x]=who
                    for k in range(3): im[y,x,k]=col[i,k]*s
def cam(v,crown,w,back,n,yaw=0.):
    span=3.4*w; q=v-(crown+np.array([0,.12*w,0])); s=-1. if back else 1.
    a=np.radians(yaw); x=q[...,0]*np.cos(a)-q[...,2]*np.sin(a); zz=q[...,0]*np.sin(a)+q[...,2]*np.cos(a)
    e=np.radians(12.); depth=-zz*s; y=q[...,1]
    X=(-x*s if True else x)/span*n+n/2; Y=-(y*np.cos(e)-depth*np.sin(e)*-0)/span*n+n/2 if False else n/2-(y*np.cos(e)-depth*np.sin(e))/span*n
    return np.stack([X,Y,(depth*np.cos(e)+y*np.sin(e))/span*n],-1)
def ang(ax,t):
    c,s=np.cos(t),np.sin(t)
    return np.array({'x':[[1,0,0],[0,c,-s],[0,s,c]],'y':[[c,0,s],[0,1,0],[-s,0,c]],'z':[[c,-s,0],[s,c,0],[0,0,1]]}[ax])
def place(v,r,P):
    R=ang('z',P['rz'])@ang('x',P.get('rx',0.)); return (v*P['s']*r[5])@R.T+P['at']
base={}
def views(r,n,back,yaw=0.):
    k=(r[0],r[1],n,back,yaw)
    if k not in base:
        im=np.full((n,n,3),(120,190,235) if n>100 else 0,np.float64); z=np.full((n,n),-1e9); ids=np.zeros((n,n),np.int64)
        t=cam(r[4][:,:9].reshape(-1,3,3).astype(float),r[2],r[5],back,n,yaw); draw(t,r[4][:,9:].astype(float),im,z,ids,1,n); base[k]=(im,z,ids)
    return [a.copy() for a in base[k]]
def one(r,m,P,n,back,yaw=0.):
    im,z,ids=views(r,n,back,yaw); v=cam(place(m[0],r,P),r[2],r[5],back,n,yaw)
    z0=np.full((n,n),-1e9); i0=np.zeros((n,n),np.int64); draw(v,m[1].astype(float),np.zeros((n,n,3)),z0,i0,2,n)
    draw(v,m[1].astype(float),im,z,ids,2,n)
    all_=max(1,(i0==2).sum()); seen=(ids==2)
    eye=0
    if not back and len(r[3]):
        yy,xx=np.mgrid[0:n,0:n]+.5; sp=3.4*r[5]
        for e in r[3]:
            c=cam(e[None,:3],r[2],r[5],False,n,yaw)[0]; el=((xx-c[0])/(e[3]/sp*n))**2+((yy-c[1])/(e[4]/sp*n))**2<1.3; eye+=(seen&el).sum()/max(1,el.sum())
    return im,seen.sum()/(n*n)*100,seen.sum()/all_,eye

S=1.4 # as in client/Mark
m={n:mesh('wild/mark_'+n) for n in ('leaf','pin','berry')}
def skin(r,n=96):
    t=r[4]; v=t[:,:9].reshape(-1,3,3).astype(float); sp=3.4*r[5]; c=r[2]
    q=np.stack([-(v[...,0]-c[0])/sp*n+n/2, n/2-(v[...,1]-c[1])/sp*n, -v[...,2]/sp*n],-1)
    z=np.full((n,n),-1e9); draw(q,t[:,9:].astype(float),np.zeros((n,n,3)),z,np.zeros((n,n),np.int64),1,n)
    def at(x,y):
        i=int(n/2-(x-c[0])/sp*n); j=int(n/2-(y-c[1])/sp*n)
        return -z[j,i]*sp/n if 0<=i<n and 0<=j<n and z[j,i]>-1e8 else None
    return at
def v_top(r): return r[4][:,[1,4,7]].max()
t0=time.time(); table={}; tot=[]
for r in rows:
    w,c=r[5],r[2]; at=skin(r); ey=r[3][:,1].mean() if len(r[3]) else c[1]-.4*w
    half=r[3][:,4].mean() if len(r[3]) else .1
    lo=(r[3][:,2].mean() if len(r[3]) else c[2])-.2*w; cand=[]
    for x in np.arange(.08,.62,.09):
        for y in np.arange(ey+half+.08*w,max(c[1],ey+.4*w,ey+half+.3*w)+.45*w,.11*w):
            z=at(x*w,y)
            if z is None or not lo<=z<=c[2]+.25*w: continue # on her head, not on a tail or a feeler behind it
            for rz in (-.35,-.7,-1.05):
                P=dict(at=np.array([x*w,y,z+.04*w]),rz=rz,rx=.15,s=S)
                _,fa,fv,e=one(r,m['leaf'],P,48,False); e+=one(r,m['pin'],P,48,False)[3]+one(r,m['berry'],P,48,False)[3]; _,ba,bv,_=one(r,m['leaf'],P,48,True)
                val=fv+.8*min(bv,.6)/.6-4*e-.5*abs(x-.28)-.35*abs(y-c[1])/w-.25*abs(rz+.7)
                cand.append((val,P,fv,bv,e))
    if not cand: # its eyes are the highest of it: between or beside them, never over them
        for x in np.arange(0,.95,.08):
            for y in np.arange(ey-half,v_top(r),.08*w):
                z=at(x*w,y)
                if z is None or not lo<=z<=c[2]+.25*w: continue # on her head, not on a tail or a feeler behind it
                for rz in (-.2,-.7,-1.05,-1.3):
                    P=dict(at=np.array([x*w,y,z+.04*w]),rz=rz,rx=.15,s=S)
                    _,fa,fv,e=one(r,m['leaf'],P,48,False); e+=one(r,m['pin'],P,48,False)[3]+one(r,m['berry'],P,48,False)[3]; _,ba,bv,_=one(r,m['leaf'],P,48,True)
                    cand.append((fv+.8*min(bv,.6)/.6-4*e,P,fv,bv,e))
    if not cand: print('NONE',r[0],r[1]); continue
    b=max(cand,key=lambda q:q[0]); table[(r[0],r[1])]=b[1]; tot.append((r[0],r[1],*[one(r,m[k],b[1],84,bk)[i] for k in m for bk,i in ((False,2),(True,2),(False,3))]))
o=np.array([t[2:] for t in tot]); print(f'{time.time()-t0:.0f}s',len(table))
for i,k in enumerate(m): print(k,'front seen',o[:,3*i].mean().round(2),'under half',[(t[0],t[1]) for t in tot if t[2+3*i]<.5],'back seen',o[:,3*i+1].mean().round(2),'none behind',[(t[0],t[1]) for t in tot if t[3+3*i]<.05],'eye',[(t[0],t[1],round(t[4+3*i],2)) for t in tot if t[4+3*i]>.02])
def sheet2(size,path,n=170,only=None):
    rs=[r for r in rows if r[1]==size and (r[0],r[1]) in table]; cols=12; img=Image.new('RGB',(cols*n,((len(rs)*2+cols-1)//cols)*n)); d=ImageDraw.Draw(img); k=list(m)
    for i,r in enumerate(rs):
        for b in (0,1):
            q=2*i+b; im=one(r,m[only or k[i%3]],table[(r[0],r[1])],n,bool(b))[0]; img.paste(Image.fromarray(np.clip(im,0,255).astype(np.uint8)),(q%cols*n,q//cols*n)); d.text((q%cols*n+3,q//cols*n+2),f"{r[0]} {r[1]}",fill=(0,0,0))
    img.save(path,quality=88)
sheet2(2,'build/labs/stuck/sheet2.jpg')

sheet2(1,'build/labs/stuck/sheet1.jpg'); sheet2(4,'build/labs/stuck/sheet4.jpg')
out=["""--[[
	Stuck: where the piece that says "wild" is stuck into the fur (client/Mark), for each body: { x, y, z, lean }, from her crown in
	shares of her height, on her real skin. Generated by systems/wild/tools/stuck.py out of content/pets: no eye is covered, and the piece
	is seen from before and from behind. Run it again when a head has changed.
]]
return {
"""]
for l in sorted({k[0] for k in table}):
    out.append(f"\t{l} = {{")
    for g in range(1,5):
        if (l,g) in table:
            P=table[(l,g)]; c=next(r[2] for r in rows if (r[0],r[1])==(l,g)); a=P['at']-c
            out.append(f" [{g}] = {{ {a[0]:.3f}, {a[1]:.3f}, {a[2]:.3f}, {P['rz']:.2f} }},")
    out.append(" },\n")
out.append("}\n"); open('systems/wild/src/shared/Stuck.luau','w',encoding='utf-8',newline='\n').write("".join(out))
