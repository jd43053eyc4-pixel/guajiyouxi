from PIL import Image,ImageDraw
from pathlib import Path
out=Path(__file__).resolve().parents[1]/'art'

def shape(col, *p):
    d.polygon(list(zip(p[::2],p[1::2])),fill='#'+col)
def stroke(col, *p):
    d.line(list(zip(p[::2],p[1::2])),fill='#'+col)
def box(col,x,y,w,h):
    d.rectangle((x,y,x+w-1,y+h-1),'#'+col)
def disc(col,x,y,w,h):
    d.ellipse((x,y,x+w-1,y+h-1),'#'+col)
k='19252b'; h='304449'; l='506266'; r='ad3629'; gold='d59c51'; cream='fff6db'
skin='ffdaab'; pink='dc936c'; jade='276263'; light='5e9890'; mid='a1bdb9'; silk='e2eee3'
im=Image.new('RGBA',(64,64))
d=ImageDraw.Draw(im)
# Sash and flyaway hair
shape(r,31,9,24,7,17,9,10,8,15,12,22,10,27,12,20,16,12,16,19,18,23,17,32,12)
stroke('ed6b43',11,9,17,10,23,8,28,10)
shape(k,21,17,17,30,17,39,12,45,6,47,10,48,5,50,24,49,46,52,57,51,53,48,59,48,50,44,47,35,46,22)
shape(h,20,21,17,40,9,47,15,45,20,42,19,47,27,45)
shape(h,44,27,46,42,51,47,46,45,48,49,41,46)
# Topknot, jade pin and fringe
disc(k,26,1,13,12);disc(h,27,2,10,7);box(l,29,3,4,1)
box(k,23,7,21,2);box(gold,23,7,21,1);box(cream,42,6,2,2)
box(r,26,8,12,3);box('e67743',28,8,5,1)
disc(k,17,10,30,28);disc(h,18,11,26,21)
shape(l,19,21,21,16,26,13,32,12,25,15,22,19,27,16,32,16,24,19)
shape(k,23,20,30,17,34,13,32,18,42,17,44,25,41,31,23,31)
disc(pink,18,26,28,6)
shape(pink,22,24,32,18,41,24,41,31,36,35,27,35,22,31)
shape(skin,23,24,30,20,28,24,34,20,40,24,40,30,36,34,28,34,23,30)
shape(k,20,21,21,33,24,36,23,28,24,23,27,20)
shape(k,40,21,41,29,39,35,43,32,44,25)
stroke(k,24,27,26,28,29,28);stroke(k,34,28,37,28,39,27)
box(pink,24,30,3,1);box(pink,37,30,3,1);box(pink,31,31,2,1);box(r,31,23,1,2)
# Robe and wide sleeves
shape(k,25,34,17,37,13,44,10,49,12,55,50,55,53,48,48,39,39,34,35,35,27,35)
shape(mid,24,35,18,38,12,49,15,53,47,54,51,49,46,39,39,36,31,38)
shape(silk,23,36,18,39,14,47,21,44,16,49,24,48,22,45,27,40)
shape(silk,40,37,45,39,50,48,45,46,48,50,40,48,41,45,36,40)
shape(jade,24,35,28,35,37,45,34,48,23,37)
shape(light,24,35,28,36,34,43,31,42)
shape(jade,35,35,40,35,29,49,24,49)
stroke(cream,38,35,28,47);stroke(cream,25,35,31,42)
box(jade,23,47,18,4);box(gold,30,47,4,3)
# Folded legs
shape(k,11,48,20,46,32,51,45,46,53,48,56,53,54,58,47,60,15,60,9,58,7,54)
shape(jade,10,50,18,48,34,55,49,48,54,52,53,57,46,59,18,59,10,57,9,54)
shape(light,10,53,15,49,20,49,33,55,29,57,15,54,24,57,12,56)
shape(light,36,56,48,49,52,51,44,55,52,53,51,56,39,58)
stroke(gold,12,57,20,58,32,58,49,57)
shape(k,16,44,23,40,30,48,34,48,41,40,48,45,42,54,34,52,29,52,20,54)
shape(silk,16,44,21,41,26,44,23,52,20,52)
shape(silk,38,44,42,41,47,45,42,52,39,52)
shape(light,24,44,27,45,25,52,22,52)
shape(light,36,45,39,44,41,52,38,52)
shape(pink,27,47,31,46,35,47,37,50,32,52,26,50)
stroke(skin,27,48,32,49,36,48);box(cream,31,46,2,2)
im.save(out/'sage.png')

for stage in range(3):
    im=Image.new('RGBA',(64,64));d=ImageDraw.Draw(im)
    dark=['a25837','45585a','85432b'][stage]
    fur=['ed9856','a1cbc6','e8ae52'][stage]
    for i in range(-stage,stage+1):
        cx=32+i*12
        shape(dark,32,57,cx-7,35,cx,22-abs(i)*2,cx+7,38,39,58)
        shape(fur,32,56,cx-6,36,cx,24-abs(i)*2,cx+6,37,39,55)
        shape(cream,cx-4,31,cx,23-abs(i)*2,cx+4,31,cx,37)
    disc(dark,19,37,26,24);disc(fur,20,36,24,24);disc(cream,25,39,14,20)
    shape(dark,14,11,26,19,37,19,50,11,48,30,51,34,41,41,32,44,22,41,13,34,16,31)
    shape(fur,15,13,25,20,38,20,49,13,47,30,50,34,32,43,14,34,17,30)
    shape(pink,18,18,23,22,18,26);shape(pink,46,18,41,22,46,26)
    shape(cream,15,32,30,36,32,32,34,36,49,32,42,39,32,43,22,39)
    box(k,24,30,2,4);box(k,38,30,2,4);box(k,31,36,3,2)
    shape(r,32,23,34,26,32,30,30,26)
    box(r,24,43,17,3);box(gold,31,45,4,4)
    im.save(out/('fox%d.png'%stage))
