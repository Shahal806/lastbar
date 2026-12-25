import sys,numpy as np,random,heapq
from PIL import Image,ImageDraw,ImageFont
INK=np.array([[27,18,48],[91,70,136],[246,223,164],[229,72,77]],np.uint8)
B=np.array([[0]]);
for _ in range(3): B=np.block([[4*B,4*B+2],[4*B+3,4*B+1]])
B=(B+.5)/64
HERO=['.oooo.','oooooo','oeooeo','oooooo','.oooo.','.o..o.'];GL={'A':'010101111101101','B':'110101110101110','L':'100100100100111','R':'110101110101101','S':'011100010001110','T':'111010010010010',' ':'0'*15}
def maze(w,h,rng,loops):
    g=np.ones((h,w),bool);st=[(1,1)];g[1,1]=0;N=[(0,1),(1,0),(0,-1),(-1,0)]
    while st:
        x,y=st[-1];o=[(a,b) for a,b in N if 0<x+2*a<w-1 and 0<y+2*b<h-1 and g[y+2*b,x+2*a]]
        if not o: st.pop();continue
        a,b=rng.choice(o);g[y+b,x+a]=g[y+2*b,x+2*a]=0;st.append((x+2*a,y+2*b))
    for y in range(1,h,2):
        for x in range(1,w,2):
            s=[(a,b) for a,b in N if g[y+b,x+a]]
            if len(s)==3 and rng.random()<loops:
                o=[(a,b) for a,b in s if 0<x+2*a<w-1 and 0<y+2*b<h-1]
                if o:a,b=rng.choice(o);g[y+b,x+a]=0
    return g
def flow(floor,src):
    H,W=floor.shape;d=np.full((H,W),1e9);d[src]=0;q=[(0,src)]
    while q:
        c,(y,x)=heapq.heappop(q)
        if c>d[y,x]:continue
        for a,b,k in((0,1,1),(1,0,1),(0,-1,1),(-1,0,1),(1,1,1.414),(1,-1,1.414),(-1,1,1.414),(-1,-1,1.414)):
            v,u=y+a,x+b
            if 0<=v<H and 0<=u<W and floor[v,u] and c+k<d[v,u]: d[v,u]=c+k;heapq.heappush(q,(c+k,(v,u)))
    return d
def sprite(c,rows,x,y,m,k=1):
    for j,r in enumerate(rows):
        for i,ch in enumerate(r):
            if ch in m:c[y+j*k:y+j*k+k,x+i*k:x+i*k+k]=m[ch]
def scene(W,H,blocks,t,tw,th,lit,hero,eyes,reach,seed,links,k=1):
    rng=random.Random(seed);wall=np.zeros((H,W),bool);floor=wall.copy();gs=[]
    for bx,by in blocks:
        g=maze(tw,th,rng,.75);gs.append(g);G=np.kron(g,np.ones((t,t),bool)).astype(bool)
        wall[by:by+th*t,bx:bx+tw*t]=G;floor[by:by+th*t,bx:bx+tw*t]=~G
    for x0,y0,x1,y1 in links: wall[y0:y1,x0:x1]=0;floor[y0:y1,x0:x1]=1
    bx,by=blocks[lit];hx,hy=bx+hero[0]*t,by+hero[1]*t
    d=flow(floor,(hy+t//2,hx+t//2));v=np.where(floor,np.clip(1-d/reach,0,1),0)
    near=v.copy()
    for r in range(t):
        n=near.copy();n[1:]=np.maximum(n[1:],near[:-1]);n[:-1]=np.maximum(n[:-1],near[1:]);n[:,1:]=np.maximum(n[:,1:],near[:,:-1]);n[:,:-1]=np.maximum(n[:,:-1],near[:,1:]);near=n
    Y,X=np.mgrid[:H,:W];b=B[Y%8,X%8];c=np.zeros((H,W),np.uint8)
    q=max(3,t//3);row=Y//q;joint=(Y%q==q-1)|((X+(row%2)*q)%(2*q)==2*q-1)
    c[wall&~joint&(b<np.maximum(.16 if t>8 else .34,np.clip(near*2.4,0,1)))]=1
    c[floor&(b<np.clip(v*2.6,0,1))]=1
    c[floor&(b<np.clip(v*1.75-.3,0,1))]=2
    c[hy:hy+t,hx:hx+t]=2
    o=(t-6*k)//2;sprite(c,HERO,hx+o,hy+o,{'o':0,'e':2},k)
    ex,ey=blocks[eyes[0]][0]+eyes[1]*t,blocks[eyes[0]][1]+eyes[2]*t
    return c,gs,(ex,ey)
def eye(c,p,t,k):
    x,y=p;c[y:y+t,x:x+t]=0;m=t//2
    c[y+m-k:y+m+k,x+m-2*k:x+m-k]=3;c[y+m-k:y+m+k,x+m+k:x+m+2*k]=3
# poster: a battery of four cells, only the last one lit
W,H,t=720,960,12;tw,th=39,15;X0=126;Y0=92;blocks=[(X0,Y0+i*(th*t+12)) for i in range(4)]
links=[]
for i,x in enumerate((9,27,15)):
    y=blocks[i+1][1];links.append((X0+x*t,y-12-t,X0+x*t+t,y+t))
c,gs,e=scene(W,H,blocks,t,tw,th,3,(19,9),(1,25,7),760,11,links,1)
assert not gs[3][9,19] and not gs[1][7,25]
eye(c,e,t,2)
c[Y0-14:Y0-4,W//2-48:W//2+48]=1; c[Y0-11:Y0-7,W//2-2:W//2+2]=2
im=Image.fromarray(INK[np.kron(c,np.ones((4,4),np.uint8))]);dr=ImageDraw.Draw(im)
F=sys.argv[1]+'/' # folder with Jura-Light.ttf
small=ImageFont.truetype(F+'Jura-Light.ttf',46);big=ImageFont.truetype(F+'Jura-Light.ttf',150)
for i,n in enumerate(('100','75','50','25')):
    y=blocks[i][1]*4;dr.text((X0*4-56,y),n,font=small,fill=tuple(INK[2] if i==3 else (138,114,186)),anchor='rt')
base=3640
dr.text((X0*4-8,base),'Last Bar',font=big,fill=tuple(INK[2]),anchor='ls')
dr.text(((X0+tw*t)*4,base),'It hears the walls.',font=small,fill=tuple(int(a) for a in (170,150,205)),anchor='rs')
im.save('last-bar-poster.png')
# menu cover, 640x480
W,H,t=320,240,7;tw,th=9,17;blocks=[(22+i*(63+7),92) for i in range(4)]
links=[(x0-7-t,92+y*t,x0+t,92+y*t+t) for (x0,_),y in zip(blocks[1:],(5,11,7))]
c,gs,e=scene(W,H,blocks,t,tw,th,0,(3,9),(2,5,7),190,5,links,1)
eye(c,e,t,1);c[92+48:92+72,22+273+3:22+273+8]=1
k=6;x=(W-31*k)//2
for ch in 'LAST BAR':
    for i,bit in enumerate(GL[ch]):
        if bit=='1':c[34+i//3*k:34+i//3*k+k,x+i%3*k:x+i%3*k+k]=2
    x+=4*k
p=Image.fromarray(np.kron(c,np.ones((2,2),np.uint8)));p.putpalette(INK.flatten().tolist());p.save('cover.png')
im.resize((900,1200),Image.LANCZOS).save('view.png');im.crop((900,2500,2100,3300)).save('crop.png')
