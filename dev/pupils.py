"""Pixel portraits for the tower and roster. Rebuild with Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw

sheet=Image.new("RGBA",(48*8,64))
palettes=[
    ("396f67","80b6a4","d9efe0","222936","414958","cc4b39"),
    ("933d30","c57050","fae2c2","352635","594450","e4aa4d"),
    ("385475","648caa","c5e0e6","242b3e","475b6d","e79938"),
    ("80633a","c09754","fff1ce","383631","655749","8e3529"),
    ("643954","986782","efd1ce","351f2d","66405b","d99e49"),
    ("285662","549797","d0efde","4e5e70","b3c5c6","9f3c33"),
    ("514674","8784b5","e1dff2","192636","53516d","c97169"),
    ("713c24","b36039","f6dbac","3f2324","6d3932","cba738")]
for i,colors in enumerate(palettes):
    coat,trim,cloth,hair,glint,accent=["#"+c for c in colors]
    ink="#1e252e"; gold="#e9b65b"; white="#fff4dd"
    skin=["#ffdbb3","#f6c899","#ffdfbb","#e3aa78"][i%4]
    shade="#cb805d"
    sprite=Image.new("RGBA",(48,64))
    d=ImageDraw.Draw(sprite)
    def rect(c,x,y,w,h): d.rectangle((x,y,x+w-1,y+h-1),fill=c)
    def oval(c,x,y,w,h): d.ellipse((x,y,x+w-1,y+h-1),fill=c)
    def shape(c,*p): d.polygon(p,fill=c)
    def line(c,*p): d.line(p,fill=c)
    # Flowing hair, buns, ribbons and hairpins
    if i%2==0:
        shape(hair,12,19,34,19,39,42,44,47,37,48,30,44,14,47,5,45,9,38)
        line(glint,13,22,12,34,8,42)
    if i in (0,4):
        for x in (11,36):
            oval(hair,x-5,6,11,12);oval(glint,x-4,7,7,4)
            rect(accent,x-5,13,11,3);rect(gold,x,13,2,2)
    elif i in (1,3,7):
        oval(hair,17,1,14,14);oval(glint,19,3,10,5)
        rect(coat,17,8,14,4);rect(gold,15,7,19,1)
        shape(accent,17,9,5,6,1,9,9,9,18,14)
    else:
        shape(hair,14,17,13,8,21,11,28,5,34,6,33,16)
        line(glint,17,12,30,7)
    # Boots, under-robe and open sleeves
    rect(ink,13,57,9,6);rect(ink,26,57,9,6)
    shape(ink,15,29,33,29,42,39,44,50,37,53,38,59,9,59,10,53,3,50,5,40)
    shape(coat,16,30,32,30,41,40,43,49,35,52,36,58,11,58,12,51,4,49,7,40)
    shape(cloth,16,31,32,31,30,41,34,56,13,56,18,41)
    shape(trim,18,33,7,40,5,47,11,48,19,41)
    shape(trim,31,33,40,40,42,47,36,48,29,41)
    line(white,15,36,8,42,6,46);line(white,32,36,39,42,41,46)
    shape(coat,15,32,20,30,28,41,24,44)
    shape(coat,28,30,33,32,21,44,17,42)
    line(gold,31,32,22,42)
    shape(trim,20,45,19,55,14,55);shape(trim,28,45,34,55,29,55)
    rect(ink,15,42,18,4);rect(accent,15,42,18,2)
    rect(gold,22,42,4,4);rect(white,23,42,2,2)
    line(accent,25,45,26,48,26,53);rect(gold,25,50,3,2)
    oval(skin,8,47,5,4);oval(skin,35,47,5,4)
    # Face
    oval(hair,10,9,28,23);oval(glint,12,10,22,14)
    oval(shade,10,22,28,6)
    shape(shade,14,17,34,17,34,27,28,33,19,33,13,27)
    shape(skin,14,17,33,17,33,27,28,32,19,32,14,27)
    for x in (17,28):
        rect(hair,x,23,3,4);rect(white,x,23,1,1)
        rect("#e99274",x-1,28,4,1)
        line(hair,x-1,21,x+3,21)
    rect(shade,22,30,3,1)
    if i in (2,4,6):
        shape(hair,12,14,29,12,36,16,34,32,32,23,28,16,22,22,23,18,13,24)
        line(glint,16,15,13,20,21,16)
    else:
        shape(hair,11,17,21,13,30,13,36,17,34,25,30,17,25,21,25,17,19,21,20,18,14,22,13,29)
        line(glint,15,17,21,15,26,15)
    if i in (0,2,5,6):
        rect(accent,33,15,9,2);rect(gold,36,13,3,5);rect(gold,40,17,1,8)
        rect(accent,39,24,3,3)
    if i in (1,4,7):
        rect(accent,23,22,2,3);rect(gold,23,22,1,1)
    sheet.paste(sprite,(48*i,0))
sheet.save(Path(__file__).resolve().parents[1]/"art"/"pupils.png")
