#!/usr/bin/env python3
"""Random-input fuzzing in many maps: walking, menus, talking. Detect crashes (rst $38) and hangs."""
import sys, io, json, re, os, time, argparse, shutil, random, signal
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/'tools/battletest'))
from runner import Harness
from state import Request
from gameplay_rules_checks import new_game
from probability_checks import call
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
ap.add_argument('--tag',default='monkey'); ap.add_argument('--frames',type=int,default=4000)
ap.add_argument('--start',type=int,default=0); ap.add_argument('--seeds',type=int,default=2)
ap.add_argument('--only')
args=ap.parse_args()
OUT=ROOT/'.tmpbuild'/'deep_audit'/args.tag
OUT.mkdir(parents=True,exist_ok=True)
rom=bytearray(Path(args.rom).read_bytes())
patched=OUT/('rom_'+args.tag)/'pokecrystal_debug.gbc'; patched.parent.mkdir(parents=True,exist_ok=True)
patched.write_bytes(rom); shutil.copy(Path(args.rom).with_suffix('.sym'), patched.with_suffix('.sym'))
h=Harness(rom_path=patched,render=False,instant_text=False,short_delays=True)
crash=[]
h.pb.hook_register(0,0x38,lambda _: (len(crash)<5) and crash.append(1),None)
new_game(h,0)
m=h.battle.mem
st=io.BytesIO(); h.pb.save_state(st)
address=h.sym.addr('wDebugPlayer1'); req=Request(h.battle)
m.write('wPartyCount',0); m.write('wPartySpecies',255)
for slot,(sp,mv) in enumerate([('MEWTWO',['PSYCHIC_M','ICE_BEAM','THUNDERBOLT','FLAMETHROWER']),('TYRANITAR',['EARTHQUAKE','ROCK_SLIDE','CRUNCH','SURF']),('LUGIA',['AEROBLAST','SURF','ICE_BEAM','FLY']),('PIKACHU',['THUNDERBOLT','SURF','FLY','CUT']),('TOTODILE',['SURF','CUT','WATERFALL','WHIRLPOOL'])]):
    m.write_bytes('wDebugPlayer1',req._side_bytes(dict(species=sp,level=60,moves=mv,dvs=0xffff)))
    call(h,'DebugBuildPartyMon',B=slot,D=address>>8,E=address&255)
size=h.sym.addr('wPartyMonNicknamesEnd')-h.sym.addr('wPokemonData')
party=m.read_bytes('wPokemonData',size)
tables={t:m.read_bytes(t,h.sym.addr(t+'End')-h.sym.addr(t)) for t in ('wPokemonIndexTable','wMoveIndexTable','wItemIndexTable')}
st.seek(0); h.pb.load_state(st)
m.write_bytes('wPokemonData',party)
for t,v in tables.items(): m.write_bytes(t,v)
m.write('wOptions',(1<<6)|(1<<7)|1)
m.write('wStatusFlags',m.read('wStatusFlags')|1)        # pokedex
m.write('wPokegearFlags',0x8f)                           # pokegear + all cards
m.write('wJohtoBadges',0xff); m.write('wKantoBadges',0xff)
base=io.BytesIO(); h.pb.save_state(base)
prog=f'{OUT}/monkey_progress_{args.tag}.txt'; resf=f'{OUT}/monkey_results_{args.tag}.jsonl'
names=[n for n in maps if not n.endswith('__scripts')]
targets=[]
for n in names:
    if args.only and args.only not in n: continue
    ev=maps[n]
    if not ev['warps']: continue
    if any(a[3]=='-1' for ln,a in ev['warps']): continue
    x,y=int(ev['warps'][0][1][0]),int(ev['warps'][0][1][1])
    for s in range(args.seeds): targets.append((n,attrs[n],x,y,s))
print(len(targets),'targets',flush=True)
BTN=['up','down','left','right']*3+['a']*3+['b']*3+['start','select']
for k,(name,const,x,y,seed) in enumerate(targets):
    if k<args.start: continue
    open(prog,'w').write(str(k)); signal.alarm(90)
    base.seek(0); h.pb.load_state(base); crash.clear()
    m.write('wMapGroup',C['GROUP_'+const]); m.write('wMapNumber',C['MAP_'+const]); m.write('wXCoord',x); m.write('wYCoord',y)
    m.write('wDefaultSpawnpoint',0xff); m.write('hMapEntryMethod',0xf1); m.write('wMapStatus',1)
    for f in range(200): h.pb.tick(1,False)
    rnd=random.Random(hash((name,seed))&0xffffffff)
    log=[]
    f=0
    while f<args.frames and not crash:
        b=rnd.choice(BTN); hold=rnd.choice([4,8,8,16]); wait=rnd.choice([4,8,16,30])
        log.append(b)
        h.pb.button(b,hold)
        for _ in range(hold+wait):
            h.pb.tick(1,False); f+=1
            if crash: break
    res=dict(map=name,seed=seed,crash=bool(crash),frames=f,end=(m.read('wMapGroup'),m.read('wMapNumber')),last=log[-25:])
    if crash:
        h.pb.tick(1,True); h.pb.screen.image.save(f'{OUT}/monkey_{name}_{seed}.png')
        print('CRASH',res,flush=True)
    open(resf,'a').write(json.dumps(res)+'\n')
    if k%20==0: print(k,name,flush=True)
print('done')
