#!/usr/bin/env python3
"""Talk to every object_event (and read every bg_event) in every map; detect crashes and stuck scripts."""
import sys, io, json, re, os, time, argparse, shutil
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
ap.add_argument('--only'); ap.add_argument('--tag',default='npc')
ap.add_argument('--budget',type=int,default=1800)
ap.add_argument('--bg',action='store_true')
ap.add_argument('--start',type=int,default=0)
ap.add_argument('--indices')
args=ap.parse_args()
OUT=ROOT/'.tmpbuild'/'deep_audit'/args.tag
OUT.mkdir(parents=True,exist_ok=True)
rom=bytearray(Path(args.rom).read_bytes())
patched=OUT/('rom_'+args.tag)/'pokecrystal_debug.gbc'; patched.parent.mkdir(parents=True,exist_ok=True)
patched.write_bytes(rom); shutil.copy(Path(args.rom).with_suffix('.sym'), patched.with_suffix('.sym'))
h=Harness(rom_path=patched,render=False,instant_text=True,short_delays=True)
crash=[]
h.pb.hook_register(0,0x38,lambda _: (len(crash)<5) and crash.append(1),None)
new_game(h,0)
m=h.battle.mem
st=io.BytesIO(); h.pb.save_state(st)
# build a strong party with the debug builder, then transplant it into the clean state
address=h.sym.addr('wDebugPlayer1'); req=Request(h.battle)
m.write('wPartyCount',0); m.write('wPartySpecies',255)
for slot,(sp,mv) in enumerate([('MEWTWO',['PSYCHIC_M','ICE_BEAM','THUNDERBOLT','FLAMETHROWER']),('TYRANITAR',['EARTHQUAKE','ROCK_SLIDE','CRUNCH','SURF']),('LUGIA',['AEROBLAST','SURF','ICE_BEAM','RECOVER'])]):
    m.write_bytes('wDebugPlayer1',req._side_bytes(dict(species=sp,level=100,moves=mv,dvs=0xffff)))
    call(h,'DebugBuildPartyMon',B=slot,D=address>>8,E=address&255)
size=h.sym.addr('wPartyMonNicknamesEnd')-h.sym.addr('wPokemonData')
party=m.read_bytes('wPokemonData',size)
tables={}
for t in ('wPokemonIndexTable','wMoveIndexTable','wItemIndexTable'):
    tables[t]=m.read_bytes(t,h.sym.addr(t+'End')-h.sym.addr(t))
st.seek(0); h.pb.load_state(st)
m.write_bytes('wPokemonData',party)
for t,v in tables.items(): m.write_bytes(t,v)
m.write('wOptions',(1<<6)|(1<<7)|0x10|1)
print('party',m.read('wPartyCount'),flush=True)
base=io.BytesIO(); h.pb.save_state(base)
OL=C['OBJECT_LENGTH']
def arrive(const,x,y,face):
    base.seek(0); h.pb.load_state(base); crash.clear()
    m.write('wMapGroup',C['GROUP_'+const]); m.write('wMapNumber',C['MAP_'+const]); m.write('wXCoord',x); m.write('wYCoord',y)
    m.write('wDefaultSpawnpoint',0xff); m.write('hMapEntryMethod',0xf1); m.write('wMapStatus',1)
    for f in range(200):
        h.pb.tick(1,False)
        if crash: return False
    # face the target
    h.pb.button(face,3)
    for f in range(12): h.pb.tick(1,False)
    return True
targets=[]
DIRS={'up':(0,1),'down':(0,-1),'left':(1,0),'right':(-1,0)}
for name,ev in maps.items():
    if name.endswith('__scripts'): continue
    if args.only and args.only not in name: continue
    const=attrs[name]
    W,H=C[const+'_WIDTH']*2,C[const+'_HEIGHT']*2
    if not args.bg:
        for i,(ln,a) in enumerate(ev['objs']):
            x,y=int(a[0]),int(a[1])
            targets.append((name,const,'obj',i,ln,x,y,a[11] if len(a)>11 else ''))
    else:
        for i,(ln,a) in enumerate(ev['bgs']):
            x,y=int(a[0]),int(a[1])
            targets.append((name,const,'bg',i,ln,x,y,a[3]))
print(len(targets),'targets',flush=True)
results=[]; t0=time.time()
import signal
prog=f'{OUT}/npc_progress_{args.tag}.txt'
resf=f'{OUT}/npc_results_{args.tag}.jsonl'
for k,(name,const,kind,i,ln,x,y,script) in enumerate(targets):
    if k<args.start: continue
    if args.indices and k not in set(int(x) for x in args.indices.split(',')): continue
    open(prog,'w').write(str(k))
    signal.alarm(120)
    W,H=C[const+'_WIDTH']*2,C[const+'_HEIGHT']*2
    res=dict(map=name,kind=kind,idx=i,line=ln,x=x,y=y,script=script)
    done=False
    for face,(dx,dy) in DIRS.items():
        px,py=x+dx,y+dy
        if not (0<=px<W and 0<=py<H): continue
        if not arrive(const,px,py,face):
            res['crash_on_load']=True; break
        # did we get moved by a scene script? require still on map
        if (m.read('wMapGroup'),m.read('wMapNumber'))!=(C['GROUP_'+const],C['MAP_'+const]): res['left_map_before']=True
        if kind=='obj' and m.read('wObjectMasks',i+1)==0xff:
            res['absent']=True; break
        h.pb.button('a',4)
        started=False; frames=0; last_running=0
        limit=args.budget; f=0; inbattle=0; frames=0
        import random as _r; brnd=_r.Random(k)
        while f<limit:
            h.pb.tick(1,False); f+=1
            if crash: break
            if m.read('wScriptRunning') or m.read('wScriptMode'): started=True
            if m.read('wBattleMode'):
                inbattle+=1; limit=max(limit, f+args.budget) if inbattle<15000 else limit
                if f%24==8: h.pb.button(brnd.choice(['a','a','a','a','down','down','b','up','right']),8)
                continue
            if f%24==10: h.pb.button('a' if (f//24)%4 else 'b',8)
            if started and f>60 and not m.read('wScriptRunning') and m.read('wScriptMode')==0 and m.read('wMapStatus')==2 and m.read('wBattleMode')==0:
                frames=f; break
        else:
            frames=limit
        res.update(face=face,started=started,frames=frames,crash=bool(crash),
                   end_map=(m.read('wMapGroup'),m.read('wMapNumber')),stuck=(started and frames>=limit),battle_frames=inbattle)
        if started or crash: done=True; break
    if crash or res.get('stuck') or res.get('crash_on_load'):
        h.pb.tick(1,True); h.pb.screen.image.save(f'{OUT}/{args.tag}_{name}_{kind}{i}.png')
        print('PROBLEM',res,flush=True)
    results.append(res)
    open(resf,'a').write(json.dumps(res)+'\n')
    if k%100==0: print(k,name,round(time.time()-t0),flush=True); json.dump(results,open(f'{OUT}/npc_smoke_{args.tag}.json','w'))
json.dump(results,open(f'{OUT}/npc_smoke_{args.tag}.json','w'),indent=0)
print('done', sum(1 for r in results if r.get('crash') or r.get('stuck')), 'problems;', sum(1 for r in results if r.get('started')),'interacted of',len(results))
