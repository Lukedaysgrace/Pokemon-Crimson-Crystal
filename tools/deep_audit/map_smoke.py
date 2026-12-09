#!/usr/bin/env python3
"""Warp to every map (at each of its warp tiles) and verify it loads without crashing."""
import sys, io, json, re, os, time, argparse
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'tools/battletest'))
from runner import Harness
from gameplay_rules_checks import new_game
sys.path.insert(0,str(Path(__file__).resolve().parent))
from common import constants
import static_checks as _sc
C=constants()
_attrs,_maps=_sc.load_maps()
maps={k:{**v,'file':Path(v['file']).stem} for k,v in _maps.items()}
attrs={}
for raw in open(ROOT/'data/maps/attributes.asm'):
    m=re.match(r'\s*map_attributes\s+(\w+),\s*(\w+)',raw)
    if m: attrs[m.group(1)]=m.group(2)
ap=argparse.ArgumentParser()
ap.add_argument('--rom',default=str(ROOT/'pokecrystal_debug.gbc'))
ap.add_argument('--all-warps',action='store_true')
ap.add_argument('--frames',type=int,default=360)
ap.add_argument('--only')
ap.add_argument('--state')
ap.add_argument('--tag',default='fresh')
ap.add_argument('--walk',action='store_true')
ap.add_argument('--start',type=int,default=0)
args=ap.parse_args()
OUT=ROOT/'.tmpbuild'/'deep_audit'/args.tag
OUT.mkdir(parents=True,exist_ok=True)
# patch ROM: disable trainer line-of-sight checks so a party-less player is never challenged
rom=bytearray(Path(args.rom).read_bytes())
symtxt=Path(args.rom).with_suffix('.sym').read_text()
def symaddr(name):
    m=re.search(r'^([0-9a-f]{2,3}):([0-9a-f]{4}) '+re.escape(name)+r'$',symtxt,re.M)
    b,a=int(m.group(1),16),int(m.group(2),16)
    return b*0x4000+(a-0x4000 if b else a)
off=symaddr('CheckTrainerBattle')
rom[off:off+2]=b'\xaf\xc9'
patched=OUT/'rom'/'pokecrystal_debug.gbc'; patched.parent.mkdir(parents=True,exist_ok=True)
patched.write_bytes(rom)
import shutil; shutil.copy(Path(args.rom).with_suffix('.sym'), patched.with_suffix('.sym'))
h=Harness(rom_path=patched,render=False)
crash=[]
h.pb.hook_register(0,0x38,lambda _: (len(crash)<5) and crash.append(h.pb.register_file.PC),None)
if args.state:
    h.pb.load_state(open(args.state,'rb'))
else:
    new_game(h,0)
base=io.BytesIO(); h.pb.save_state(base)
m=h.battle.mem
results=[]
targets=[]
for name,ev in maps.items():
    if name.endswith('__scripts'): continue
    const=attrs[name]
    if args.only and args.only not in name: continue
    ws=ev['warps'] if args.all_warps else ev['warps'][:1]
    pts=[(int(a[0]),int(a[1])) for ln,a in ws] or [(C[const+'_WIDTH'],C[const+'_HEIGHT'])]
    for p in pts: targets.append((name,const,p))
print(len(targets),'targets',flush=True)
t0=time.time()
for idx,(name,const,(x,y)) in enumerate(targets):
    if idx<args.start: continue
    base.seek(0); h.pb.load_state(base); crash.clear()
    g,n=C['GROUP_'+const],C['MAP_'+const]
    m.write('wMapGroup',g); m.write('wMapNumber',n)
    m.write('wXCoord',x); m.write('wYCoord',y)
    m.write('wDefaultSpawnpoint',0xff); m.write('hMapEntryMethod',0xf1)
    m.write('wMapStatus',1)
    ok=False; status=None
    for f in range(args.frames):
        h.pb.tick(1,False)
        if crash: break
    pc=h.pb.register_file.PC
    st=(m.read('wMapGroup'),m.read('wMapNumber'),m.read('wMapStatus'))
    res=dict(map=name,const=const,x=x,y=y,crash=bool(crash),mapstate=st,pc=pc)
    lastmap_warp=any(a[3]=='-1' for ln,a in maps[name]['warps'])
    if args.walk and not crash and not lastmap_warp:
        for d in ('down','left','up','right'):
            if crash: break
            for _ in range(3):
                if crash: break
                h.pb.button(d,8); 
                for f in range(24):
                    h.pb.tick(1,False)
                    if crash: res['crash_dir']=d; break
        res['after_walk']=(m.read('wMapGroup'),m.read('wMapNumber'),m.read('wMapStatus'))
        res['crash']=bool(crash)
    h.pb.tick(1,True)
    h.pb.screen.image.save(f'{OUT}/{args.tag}_{name}_{x}_{y}.png')
    if crash or st[2]!=2 or (st[0],st[1])!=(g,n):
        res['problem']=True
        print('PROBLEM',res,flush=True)
    results.append(res)
    if idx%50==0: print(idx,name,round(time.time()-t0),flush=True)
json.dump(results,open(f'{OUT}/map_smoke_{args.tag}.json','w'),indent=1)
print('done',sum(1 for r in results if r.get('problem')),'problems of',len(results))
