"""Rebuild the original paper, wash landscape and character sprites (Pillow + NumPy)."""
from PIL import Image, ImageDraw, ImageFilter
import numpy as np
import random as r
import math as m
from pathlib import Path

r.seed(159)
np.random.seed(11)
out=Path(__file__).resolve().parents[1]/'art'
S=2
W,H=1084*S,656*S
y,x=np.mgrid[:H,:W].astype('f')/S
def field(w,h=None):
    a=np.random.normal(0,1,(max(2,int(H/(h or w))),max(2,int(W/w)))).astype('f')
    return np.asarray(Image.fromarray(a).resize((W,H),Image.Resampling.BICUBIC))
def clamp(a):return np.clip(a,0,1)
paper=np.array([249,246,236],dtype='f')
grain=field(1)*2.1+field(2)*1.12+field(7)*0.95+field(44)*1.35+field(210)*1.6
base=np.clip(paper+grain[...,None],0,255).astype('uint8')
Image.fromarray(base).save(out/'paper.jpg',quality=94)
im=Image.fromarray(base)
def pt(a,b):return round(S*a),round(S*b)
def line(d,coords,c,w):
    d.line([pt(*p) for p in coords],fill=c,width=max(1,int(w*S)),joint="curve")
def ellipse(d,a,b,rx,ry,c):
    d.ellipse((pt(a-rx,b-ry),pt(a+rx,b+ry)),fill=c)
def poly(d,coords,c):
    d.polygon([pt(*p) for p in coords],c)
def composite(layer):
    global im
    im=Image.alpha_composite(im.convert('RGBA'),layer).convert('RGB')
def layer():
    a=Image.new("RGBA",im.size)
    return a,ImageDraw.Draw(a)
def wash(c,alpha):
    a=Image.new('RGBA',im.size,c)
    a.putalpha(Image.fromarray((clamp(alpha)*255).astype('uint8')))
    composite(a)
dist=np.hypot(x-808,y-123)
wash('#cc5341',clamp(35-dist+grain*.14)*clamp(.90-(y-90)*.007+grain*.011))
def trees(d,a,b,h,c):
    line(d,[(a,b),(a,b-h)],c,h*.045)
    for k in range(18):
        ty=r.uniform(.08,.99)
        rad=h*(.035+.15*ty)*r.uniform(.35,1.3)
        dx=r.choice((-1,1))*rad
        line(d,[(a,b-h+ty*h*.86),(a+dx,b-h+ty*h*.86+rad*.57)],c,h*.067)

def ridge(knots,col,alpha,detail,mist,forest=0):
    xs=np.arange(W)/S
    yy=np.interp(xs,*zip(*knots))
    for length,amt in [(56,10),(19,6),(8,3),(4,1.8),(2,.9),(.6,.65)]:
        yy+=detail*amt*np.interp(xs,np.arange(0,1100,length),np.random.randn(len(np.arange(0,1100,length))))
    depth=y-yy[None,:]
    rock=field(8,78)*.105 + field(3,28)*.059 + field(44,125)*.15+field(1,8)*.04
    fog=field(198,24)*.09
    mask=clamp(depth*2)*clamp(.94-depth/mist+fog)
    wash(col,alpha*mask*clamp(.88+rock+grain*.012))
    a,d=layer()
    for j in range(0,W-5,2):
        px=xs[j]
        py=yy[j]
        if forest and r.random()<.54:
            h=r.uniform(.14,1)*forest*(1.3+.53*m.sin(px*.14))
            trees(d,px,py+h*.24,h,(*col,int(165*alpha*r.uniform(.48,1))))
        if r.random()<.5:
            for i in range(4):
                length=r.uniform(2,55)
                sx=px+r.uniform(-4,4)
                sy=py+r.uniform(0,38)
                line(d,[(sx,sy),(sx-2,sy+length*.35),(sx-8,sy+length)],(*col,int(r.uniform(4,32)*alpha)),r.uniform(.3,1.6))
    composite(a)

ridge([(0,108),(39,127),(142,74),(259,176),(320,142),(418,229),(560,286),(683,214),(741,151),(785,180),(930,79),(1023,145),(1084,99)],(114,136,135),.29,.87,154)
ridge([(0,136),(89,170),(174,123),(221,195),(271,174),(383,268),(536,339),(717,231),(791,195),(818,217),(900,156),(1012,193),(1084,155)],(87,112,113),.39,.7,147,4)
ridge([(0,171),(66,139),(92,170),(155,223),(222,215),(302,263),(396,310),(537,356),(761,296),(828,242),(863,257),(973,182),(995,130),(1084,110)],(65,91,92),.56,.68,131,8)
ridge([(0,210),(106,236),(135,268),(214,273),(261,310),(408,354),(565,397),(825,308),(896,269),(976,254),(1084,203)],(49,75,77),.74,.47,118,11)
# A temple among the trees.
a,d=layer()
def tower(cx,cy,h):
    c=(46,69,69,222)
    line(d,[(cx,cy-h*1.16),(cx,cy)],c,h*.022)
    for k in range(5):
        w=h*(.215-k*.024)
        t=cy-h*k*.186
        roof=t-h*.143
        poly(d,[(cx-w*.62,t),(cx+w*.62,t),(cx+w*.55,roof),(cx-w*.55,roof)],c)
        for s in (-1,0,1):
            line(d,[(cx+s*w*.33,t-2),(cx+s*w*.33,roof+2)],(218,215,193,201),1)
        poly(d,[(cx-w,roof-3),(cx-w*.7,roof-2),(cx,roof-h*.11),(cx+w*.7,roof-2),(cx+w,roof-3),(cx+w*.70,roof+2),(cx-w*.70,roof+2)],c)
tower(952,261,64)
for i in range(9):
    tx,ty=r.uniform(722,816),r.uniform(40,76)
    q=r.uniform(.5,1.1)
    line(d,[(tx-8*q,ty-3*q),(tx-3*q,ty-2*q),(tx,ty+q),(tx+4*q,ty-4*q),(tx+7*q,ty-5*q)],(40,56,54,180),1.25)
composite(a)
wash('#fbf9f0',clamp((y-283)/75)*.83)
wash('#7c9791',clamp((y-338)*.4)*clamp((440-y)/100)*(.18+.05*field(150,4)))
a,d=layer()
for i in range(1250):
    bx,by=r.uniform(0,1084),r.uniform(339,445)
    line(d,[(bx,by),(bx+r.uniform(2,90),by-r.random()*.6)],r.choice([(255,255,255,130),(54,74,73,28)]),r.uniform(.4,1))
for sign in [1,-1]:
    bx,by=(800,363) if sign>0 else (299,348)
    poly(d,[(bx-19,by),(bx-9,by+3),(bx+14,by+3),(bx+19,by)],'#65746e')
    ellipse(d,bx+4,by,6,3,'#63746f')
    line(d,[(bx-6,by),(bx-7,by-6)],'#526762',2)
    ellipse(d,bx-7,by-7,1.5,1.5,'#4c5853')
    line(d,[(bx-11,by-7),(bx-2,by+4)],'#687970',.8)
composite(a)
ridge([(0,298),(105,328),(192,357),(267,388),(542,468),(782,393),(895,359),(978,348),(1084,278)],(46,70,69),.76,.39,138,14)
wash('#faf7ed',clamp((y-395+field(153,64)*9)/140))
wash('#fbf9f0',clamp((1.0-abs(x-542)/390))*clamp((y-271)/105)*.89)
a,d=layer()
ink=(34,55,54,232)
def pine(bx,by,h,direction):
    def branch(px,py,length,ang,w,order):
        ax,ay=px,py
        ang+=r.uniform(-.22,.22)
        for k in range(6):
            ang+=r.uniform(-.32,.32)
            tx=ax+direction*m.cos(ang)*length/6
            ty=ay+m.sin(ang)*length/6
            line(d,[(ax,ay),(tx,ty)],ink,w*(1-.09*k))
            ellipse(d,ax,ay,w*(1-.09*k)*.49,w*(1-.09*k)*.49,ink)
            if order>0 and k in [2,4,5]:
                branch(tx,ty,length*r.uniform(.42,.78),r.choice([-2.91,-.17,-.55,-.89]) if k<5 else -1.32,w*.48,order-1)
            ax,ay=tx,ty
        if order==0:
            for k in range(9):
                tx=ax+r.uniform(-length*.6,length*.6)
                ty=ay-abs(tx-ax)*-.16+r.uniform(-4,1)
                line(d,[(ax,ay),(tx,ty)],ink,1)
                for j in range(29):
                    u=r.uniform(0,m.pi)
                    v=r.uniform(2,9)
                    line(d,[(tx,ty),(tx+m.cos(u)*v*1.6,ty-m.sin(u)*v)],(r.randrange(21,46),r.randrange(42,64),r.randrange(38,60),r.randrange(125,242)),.7)
    branch(bx,by,h*.57,-1.16,h*.067,4)
pine(-38,446,240,1)
pine(1092,452,190,-1)
for dx in (1,-1):
    x0=0 if dx==1 else 1084
    for k in range(8):
        tx=x0+dx*r.uniform(0,104)
        ty=406+abs(tx-x0)*.47+r.uniform(-20,25)
        poly(d,[(tx-dx*100,ty+61),(tx-dx*80,ty-22),(tx,ty),(tx+dx*46,ty+30),(tx+dx*20,ty+85)],(39,59,57,195))
        for i in range(60):
            ellipse(d,tx+r.gauss(0,21),ty+r.gauss(0,7),r.uniform(2,8),r.uniform(1,3),ink)
composite(a)
wash('#faf7ed',clamp((y-386+field(80,30)*11)/86))
# Dark ledge supporting the seated sprite.
a,d=layer()
for i in range(540):
    tx=r.gauss(542,67)
    ty=336+r.random()*19
    v=abs(tx-542)/154
    if v>=1:continue
    line(d,[(tx,ty+4*v),(tx+r.uniform(1,29),ty+4*v)],(44,59,50,int((1-v)*r.uniform(15,107))),r.uniform(.6,2))
composite(a)
ar=np.array(im,dtype='f')+grain[...,None]*.61
Image.fromarray(np.uint8(np.clip(ar,0,255))).save(out/'valley.jpg',quality=96,subsampling=0)

for name,bw,bh in [('stroke',470,128),('tab',360,106)]:
    brush=Image.new('RGBA',(bw,bh))
    bd=ImageDraw.Draw(brush)
    for i in range(1800):
        by=r.triangular(3,bh-4)
        x0=min(32,abs(r.gauss(12,9)))
        x1=bw-min(42,abs(r.gauss(17,11)))
        bd.line([(x0,by+4),(bw*.35,by),(bw*.65,by),(x1,by-4)],(255,255,255,r.randint(237,255)),r.randint(1,6))
    brush.save(out/(name+'.png'))
