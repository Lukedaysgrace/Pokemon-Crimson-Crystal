import sys, re
from PIL import Image, ImageDraw
R='/'.join(__file__.split('/')[:-1])
import os
REPO=os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
def load_pal(ts):
    p=os.path.join(REPO,'gfx/tilesets/%s.pal'%ts)
    if not os.path.exists(p): p=os.path.join(REPO,'gfx/tilesets/bg_tiles.pal')
    rows=[]
    for line in open(p):
        line=line.split(';')[0].strip()
        if line.startswith('RGB'):
            nums=[int(x) for x in re.findall(r'\d+',line)]
            rows.append([(nums[i]*8,nums[i+1]*8,nums[i+2]*8) for i in range(0,12,3)])
    return rows[8:16] if len(rows)>=16 else rows[:8]
def load_ts(ts):
    img=Image.open(os.path.join(REPO,'gfx/tilesets/%s.png'%ts)).convert('L')
    meta=open(os.path.join(REPO,'data/tilesets/%s_metatiles.bin'%ts),'rb').read()
    attrp=os.path.join(REPO,'data/tilesets/%s_attributes.bin'%ts)
    attr=open(attrp,'rb').read()
    return img,meta,attr,load_pal(ts)
def tile_img(img,idx,pal):
    w=img.size[0]//8; n=w*(img.size[1]//8)
    t=Image.new('RGB',(8,8),(255,0,255))
    if idx>=n: return t
    x=(idx%w)*8;y=(idx//w)*8
    src=img.crop((x,y,x+8,y+8))
    px=src.load(); out=t.load()
    for yy in range(8):
        for xx in range(8):
            v=px[xx,yy]; c=3-round(v/85)
            out[xx,yy]=pal[c]
    return t
cache={}
def block_img(tsd,b):
    img,meta,attr,pals=tsd
    key=(id(tsd),b)
    if key in cache: return cache[key]
    B=Image.new('RGB',(32,32),(0,0,0))
    for i in range(16):
        o=b*16+i
        if o>=len(meta): continue
        t=meta[o]; a=attr[o]
        idx=t+(0x80 if a&8 else 0)
        pal=pals[a&7] if (a&7)<len(pals) else pals[0]
        ti=tile_img(img,idx,pal)
        if a&0x20: ti=ti.transpose(Image.FLIP_LEFT_RIGHT)
        if a&0x40: ti=ti.transpose(Image.FLIP_TOP_BOTTOM)
        B.paste(ti,((i%4)*8,(i//4)*8))
    cache[key]=B; return B
def render_map(ts,blk,w,out,grid=False,scale=1):
    tsd=load_ts(ts); data=open(blk,'rb').read(); h=len(data)//w
    im=Image.new('RGB',(w*32,h*32))
    for i,b in enumerate(data): im.paste(block_img(tsd,b),((i%w)*32,(i//w)*32))
    if grid:
        d=ImageDraw.Draw(im)
        for x in range(w): d.line([(x*32,0),(x*32,h*32)],fill=(255,0,0))
        for y in range(h): d.line([(0,y*32),(w*32,y*32)],fill=(255,0,0))
        for x in range(w): d.text((x*32+2,2),str(x),fill=(255,0,0))
        for y in range(h): d.text((2,y*32+2),str(y),fill=(255,0,0))
    if scale!=1: im=im.resize((im.size[0]*scale,im.size[1]*scale),Image.NEAREST)
    im.save(out)
def sheet(ts,out,cols=16):
    tsd=load_ts(ts); n=len(tsd[1])//16
    rows=(n+cols-1)//cols
    im=Image.new('RGB',(cols*40,rows*44),(40,40,40)); d=ImageDraw.Draw(im)
    for b in range(n):
        x=(b%cols)*40;y=(b//cols)*44
        im.paste(block_img(tsd,b),(x+4,y+10)); d.text((x+4,y),'%02X'%b,fill=(255,255,0))
    im=im.resize((im.size[0]*2,im.size[1]*2),Image.NEAREST)
    im.save(out)
if __name__=='__main__':
    if sys.argv[1]=='sheet': sheet(sys.argv[2],sys.argv[3])
    else: render_map(sys.argv[2],sys.argv[3],int(sys.argv[4]),sys.argv[5],grid=len(sys.argv)>6)
