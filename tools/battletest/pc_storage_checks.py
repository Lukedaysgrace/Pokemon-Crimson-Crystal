#!/usr/bin/env python3
"""Routine-level checks for the Bill's PC storage system (engine/pc/).

Every check runs the real ROM routines through a call sentinel, starting
from the battle-test DEBUG-menu fixture (a fresh new game). The focus is
16-bit correctness: species, moves and held items must round-trip through
box storage as true indexes, whatever runtime IDs the session happens to
have assigned, including across a save and a cold reboot.

Run from the repository root (after `make debug`):
    python3 tools/battletest/pc_storage_checks.py
"""

import io
import random
import sys
from pathlib import Path

from pyboy import PyBoy

from runner import Harness
from state import Battle, Request

SENTINEL = 0xC0F0
STACK = 0xC0EC

NUM_BOXES = 25
MONS_PER_BOX = 20
MONDB_ENTRIES = 254
SAVEMON_LEN = 0x39
PARTY_LEN = 6

PCSWAP = ['OK', 'SAVE_REQUIRED', 'PARTY_FULL', 'BOX_FULL', 'LAST_HEALTHY', 'HOLDING_MAIL']
PCSTORE = ['CUR_BOX', 'OTHER_BOX', 'FULL', 'SAVE_REQUIRED']
PC_MENU_MODE, PC_SWAP_MODE, PC_ITEM_MODE = 0, 1, 2


class Rom:
    """Calls ROM routines and reads/writes WRAM/SRAM by symbol."""

    def __init__(self, h):
        self.h = h
        self.pb = h.pb
        self.m = h.battle.mem
        self.sym = h.sym
        self.con = h.con

    # ---- calls ----
    def call(self, symbol, a=0, bc=0, de=0, hl=0, frames=2400):
        pb = self.pb
        bank, address = self.sym[symbol]
        pb.memory[SENTINEL:SENTINEL + 3] = [0xF3, 0x18, 0xFE]  # di; jr @
        pb.memory[STACK:STACK + 2] = [SENTINEL & 255, SENTINEL >> 8]
        pb.memory[0xFF70] = 1
        if bank:
            pb.memory[0x2000] = bank
            self.m.write('hROMBank', bank)
        r = pb.register_file
        r.SP = STACK
        r.A, r.F = a, 0
        r.B, r.C = bc >> 8, bc & 255
        r.D, r.E = de >> 8, de & 255
        r.HL = hl
        r.PC = address
        # Interrupts stay as the fixture left them (enabled), so routines
        # that wait for VBlank still work.
        pb.memory[0xFFFF] = pb.memory[0xFFFF] | 1
        for _ in range(frames):
            pb.tick(1, False)
            if r.PC in (SENTINEL + 1, SENTINEL + 3):
                f = r.F
                return dict(a=r.A, f=f, z=bool(f & 0x80), c=bool(f & 0x10),
                            bc=(r.B << 8) | r.C, de=(r.D << 8) | r.E, hl=r.HL,
                            b=r.B, c_=r.C, d=r.D, e=r.E)
        raise RuntimeError(f'{symbol} did not return: PC={r.PC:04x} {self.h.where()}')

    # ---- memory ----
    def addr(self, name):
        return self.sym.addr(name)

    def rd(self, name, off=0):
        return self.m.read(name, off)

    def wr(self, name, value, off=0):
        self.m.write(name, value, off)

    def rdb(self, name, n, off=0):
        return self.m.read_bytes(name, n, off)

    def wrb(self, name, data, off=0):
        self.m.write_bytes(name, bytes(data), off)

    def sram(self, bank, address, n):
        ram = self.pb.cartridge_ram if hasattr(self.pb, 'cartridge_ram') else None
        return bytes(self.pb.memory[bank, address + i] for i in range(n))

    def sram_write(self, bank, address, data):
        for i, v in enumerate(data):
            self.pb.memory[bank, address + i] = v

    def sram_sym(self, name, n, off=0):
        bank, address = self.sym[name]
        return self.sram(bank, address + off, n)

    # ---- 16-bit tables ----
    def species_index(self, runtime):
        return self.m.species_index_of(runtime)

    def move_index(self, runtime):
        return self.m.move_index_of(runtime)

    def item_index(self, runtime):
        return self.m.item_index_of(runtime)


def party_offsets(rom):
    base = rom.addr('wPartyMon1')
    f = lambda n: rom.addr('wPartyMon1' + n) - base
    return dict(species=f('Species'), item=f('Item'), moves=f('Moves'), id=f('ID'),
                exp=f('Exp'), statexp=f('StatExp'), dvs=f('DVs'), pp=f('PP'),
                happiness=f('Happiness'), pkrus=f('PokerusStatus'), caught=f('CaughtData'),
                level=f('Level'), personality=f('Personality'),
                hp_type=f('HiddenPowerType'), status=f('Status'), unused=f('Unused'),
                hp=f('HP'), maxhp=f('MaxHP'), stats=f('Stats'),
                length=rom.addr('wPartyMon2') - base)


class Mon:
    """A mon described by true indexes, independent of runtime IDs."""

    def __init__(self, species, item, moves, raw, nickname, ot, egg):
        self.species, self.item, self.moves = species, item, tuple(moves)
        self.raw, self.nickname, self.ot, self.egg = raw, nickname, ot, egg

    def key(self, o):
        r = self.raw
        return (self.species, self.item, self.moves, self.egg,
                r[o['id']:o['id'] + 2], r[o['exp']:o['exp'] + 3], r[o['statexp']:o['statexp'] + 10],
                r[o['dvs']:o['dvs'] + 2], bytes((b & 0xC0) if self.moves[i] else 0 for i, b in enumerate(r[o['pp']:o['pp'] + 4])),
                r[o['happiness']], r[o['pkrus']], r[o['caught']:o['caught'] + 2],
                r[o['level']], r[o['personality']], r[o['hp_type']], r[o['unused']] & 0xC0,
                self.nickname, self.ot)


def trim_name(b):
    b = bytes(b)
    return b.split(b'\x50', 1)[0][:10]


def read_party_mon(rom, o, slot):
    """slot is 1-based."""
    base = rom.addr('wPartyMon1') + (slot - 1) * o['length']
    raw = bytes(rom.pb.memory[base + i] for i in range(o['length']))
    species = rom.species_index(raw[o['species']])
    item = rom.item_index(raw[o['item']])
    moves = [rom.move_index(raw[o['moves'] + i]) for i in range(4)]
    nick = trim_name(rom.rdb('wPartyMonNicknames', 11, (slot - 1) * 11))
    ot = trim_name(rom.rdb('wPartyMonOT', 11, (slot - 1) * 11))
    egg = rom.rd('wPartySpecies', slot - 1) == 0xFD
    return Mon(species, item, moves, raw, nick, ot, egg)


def read_temp_mon(rom, o):
    base = rom.addr('wTempMon')
    raw = bytes(rom.pb.memory[base + i] for i in range(o['length']))
    species = rom.species_index(raw[o['species']])
    item = rom.item_index(raw[o['item']])
    moves = [rom.move_index(raw[o['moves'] + i]) for i in range(4)]
    nick = trim_name(rom.rdb('wTempMonNickname', 11))
    ot = trim_name(rom.rdb('wTempMonOT', 11))
    egg = rom.rd('wTempMonIsEgg') != 0
    idx = rom.rd('wTempMonSpeciesIndex') | rom.rd('wTempMonSpeciesIndex', 1) << 8
    mon = Mon(species, item, moves, raw, nick, ot, egg)
    mon.species_index_field = idx
    return mon


class Checks:
    def __init__(self):
        self.count = 0
        self.failures = []

    def __call__(self, cond, label):
        self.count += 1
        if not cond:
            self.failures.append(label)
            print('FAIL PC ' + label, flush=True)
        return cond


def build_party(rom, mons):
    """mons: list of Request side dicts. Rebuilds the party from scratch."""
    request = Request(rom.h.battle)
    rom.wr('wPartyCount', 0)
    rom.wr('wPartySpecies', 0xFF)
    rom.wr('wMonType', 0)
    address = rom.addr('wDebugPlayer1')
    for slot, spec in enumerate(mons):
        rom.wrb('wDebugPlayer1', request._side_bytes(spec))
        rom.call('DebugBuildPartyMon', bc=slot << 8, de=address)


def set_party_extras(rom, o, slot, *, nickname=None, egg=False, shiny=False, male=None,
                     pokerus=None, item_index=None, pp_ups=None, happiness=None, caught=None):
    base = rom.addr('wPartyMon1') + (slot - 1) * o['length']
    mem = rom.pb.memory
    if nickname is not None:
        enc = encode_text(nickname)
        rom.wrb('wPartyMonNicknames', enc + [0x50] * (11 - len(enc)), (slot - 1) * 11)
    if egg:
        rom.wr('wPartySpecies', 0xFD, slot - 1)
    flags = mem[base + o['unused']]
    if shiny:
        flags |= 0x80
    if male is not None:
        flags = (flags & ~0x40) | (0x40 if male else 0)
    mem[base + o['unused']] = flags
    if pokerus is not None:
        mem[base + o['pkrus']] = pokerus
    if pp_ups is not None:
        for i, n in enumerate(pp_ups):
            pp = mem[base + o['pp'] + i]
            mem[base + o['pp'] + i] = (pp & 0x3F) | (n << 6)
    if happiness is not None:
        mem[base + o['happiness']] = happiness
    if caught is not None:
        mem[base + o['caught']] = caught[0]
        mem[base + o['caught'] + 1] = caught[1]


def encode_text(s):
    out = []
    for ch in s:
        if 'A' <= ch <= 'Z':
            out.append(0x80 + ord(ch) - ord('A'))
        elif 'a' <= ch <= 'z':
            out.append(0xA0 + ord(ch) - ord('a'))
        elif '0' <= ch <= '9':
            out.append(0xF6 + ord(ch) - ord('0'))
        else:
            out.append(0x7F)
    return out[:10]


def give_held_item(rom, o, slot, item_index):
    """Converts a true item index to this session's runtime ID via the ROM."""
    res = rom.call('GetItemIDFromIndex', hl=item_index)
    base = rom.addr('wPartyMon1') + (slot - 1) * o['length']
    rom.pb.memory[base + o['item']] = res['a']
    return res['a']


def box_pointer(rom, box, slot):
    return rom.call('GetStorageBoxPointer', bc=(box << 8) | slot)['de']


def box_mon(rom, o, box, slot):
    res = rom.call('GetStorageBoxMon', bc=(box << 8) | slot)
    if res['z']:
        return None, res
    return read_temp_mon(rom, o), res


def swap(rom, frm, to):
    """frm/to = (box, slot). Box 0 = party."""
    res = rom.call('SwapStorageBoxSlots', bc=(to[0] << 8) | to[1], de=(frm[0] << 8) | frm[1])
    return res['a']


def scramble_runtime_tables(rom):
    """Forget every runtime ID nothing in WRAM references, then pin a batch of
    unrelated species/moves/items so the remaining IDs differ from before."""
    rom.call('ForceGarbageCollection')
    for index in range(400, 300, -3):
        rom.call('GetPokemonIDFromIndex', hl=index)
    for index in range(440, 300, -5):
        rom.call('GetMoveIDFromIndex', hl=index)


def all_box_mons(rom, o):
    out = {}
    for box in range(1, NUM_BOXES + 1):
        for slot in range(1, MONS_PER_BOX + 1):
            mon, res = box_mon(rom, o, box, slot)
            if mon is not None:
                out[(box, slot)] = (mon, res['c'])
    return out


# ---------------------------------------------------------------------------

def main():
    # Native MBC30: the surrogate MBC5 header maps RTC register selects
    # $08-$0C onto RAM banks 0-4, which would corrupt saved PokeDB records.
    h = Harness(render=False, cartridge='native')
    h.ensure_fixture()
    h.load_fixture()
    rom = Rom(h)
    con = rom.con
    o = party_offsets(rom)
    check = Checks()

    for symbol in ('wDebugState', 'hDebugActive', 'hDebugRNGMode', 'wLinkMode', 'wInBattleTowerBattle'):
        rom.wr(symbol, 0)

    # The fixture is a new game: InitializeBoxes ran from the intro.
    name = rom.sram_sym('sNewBox1Name', 9)
    check(name[:5] == bytes(encode_text('BOX') + [0x7F] + encode_text('1'))[:5], 'new game named box 1 "BOX 1"')
    empty = all(box_pointer(rom, b, s) & 0xFF == 0 for b in (1, 13, 25) for s in (1, 10, 20))
    check(empty, 'new game boxes are empty')

    # ---- 1. round trip of 16-bit species/moves/items through a box ----
    party_specs = [
        dict(species='SALAMENCE', level=55, item='LEFTOVERS',
             moves=['DRAGON_DANCE' if 'DRAGON_DANCE' in con.moves else 'FLAMETHROWER',
                    'PLAY_ROUGH', 'FIRE_FANG', 'AQUA_JET']),
        dict(species='HONCHKROW', level=40, item='POLKADOT_BOW',
             moves=['SUCKER_PUNCH', 'DARK_PULSE', 'WILD_CHARGE', 'HEAT_CRASH']),
        dict(species='PIKACHU', level=12, moves=['THUNDERSHOCK']),
        dict(species='BAGON', level=5, item='MIRAGE_MAIL', moves=['ICE_FANG', 'THUNDER_FANG']),
        dict(species='AMBIPOM', level=30, item='PEARL_STRING', moves=['SPIRIT_BREAK', 'FAIRY_WIND']),
        dict(species='SHELGON', level=33, item='BIG_NUGGET', moves=['BITTER_BLADE']),
    ]
    build_party(rom, party_specs)
    check(rom.rd('wPartyCount') == 6, 'built a party of six')
    set_party_extras(rom, o, 1, nickname='Mence', shiny=True, male=True, pokerus=0x23,
                     pp_ups=[3, 0, 2, 1], happiness=222, caught=(0x45, 0x91))
    set_party_extras(rom, o, 2, nickname='Crowley', male=False, pp_ups=[1, 1, 1, 1])
    set_party_extras(rom, o, 3, egg=True)
    set_party_extras(rom, o, 5, pokerus=0x10)  # cured strain
    for slot, spec in enumerate(party_specs, 1):
        if 'item' in spec:
            give_held_item(rom, o, slot, con.item_id(spec['item']))
    before = [read_party_mon(rom, o, s) for s in range(1, 7)]
    for slot, spec in enumerate(party_specs, 1):
        check(before[slot - 1].species == con.species_index(spec['species']),
              f'setup: party {slot} species index')
        check(before[slot - 1].item == (con.item_id(spec['item']) if 'item' in spec else 0),
              f'setup: party {slot} held item index {before[slot-1].item:#x}')

    # Deposit everything except the Pikachu-egg's partner. Mail can't go in.
    r = swap(rom, (0, 4), (1, 0))
    check(PCSWAP[r] == 'HOLDING_MAIL', f'depositing a Mail holder is refused (got {PCSWAP[r]})')
    deposited = {}
    for party_slot in (6, 5, 3, 2, 1):  # back to front keeps slot numbers stable
        mon = read_party_mon(rom, o, party_slot)
        r = swap(rom, (0, party_slot), (1, 0))
        if party_slot == 1:
            # only the Bagon (holding mail) remains: last healthy mon
            pass
        check(PCSWAP[r] == 'OK', f'deposit party {party_slot} -> box 1 (got {PCSWAP[r]})')
        deposited[party_slot] = mon
    check(rom.rd('wPartyCount') == 1, 'five deposits left one party mon')
    check(read_party_mon(rom, o, 1).key(o) == before[3].key(o), 'remaining party mon is the Bagon')
    r = swap(rom, (0, 1), (1, 0))
    check(PCSWAP[r] in ('HOLDING_MAIL', 'LAST_HEALTHY'), 'cannot deposit the last party mon')

    # Box 1 order: 6,5,3,2,1 at slots 1..5.
    order = [6, 5, 3, 2, 1]
    for slot, party_slot in enumerate(order, 1):
        mon, res = box_mon(rom, o, 1, slot)
        want = deposited[party_slot]
        check(mon is not None and not res['c'], f'box 1 slot {slot} holds a valid record')
        if mon is None:
            continue
        check(mon.key(o) == want.key(o),
              f'box 1 slot {slot}: exact round trip of party {party_slot} '
              f'(species {mon.species:#x}/{want.species:#x} item {mon.item:#x}/{want.item:#x} '
              f'moves {mon.moves}/{want.moves})')
        check(mon.species_index_field == want.species, f'box 1 slot {slot}: wTempMonSpeciesIndex')

    # ---- 2. decoding does not depend on this session's runtime IDs ----
    scramble_runtime_tables(rom)
    for slot, party_slot in enumerate(order, 1):
        mon, res = box_mon(rom, o, 1, slot)
        check(mon is not None and mon.key(o) == deposited[party_slot].key(o),
              f'after runtime-table churn, box 1 slot {slot} decodes identically')

    # ---- 3. withdraw restores a usable party mon ----
    for slot in range(5, 0, -1):
        r = swap(rom, (1, slot), (0, 0))
        check(PCSWAP[r] == 'OK', f'withdraw box 1 slot {slot} (got {PCSWAP[r]})')
    check(rom.rd('wPartyCount') == 6, 'withdrew all five')
    for s in range(2, 7):
        mon = read_party_mon(rom, o, s)
        want = deposited[order[::-1][s - 2]]
        check(mon.key(o) == want.key(o), f'withdrawn party {s} matches the deposited mon')
        hp = mon.raw[o['hp']] << 8 | mon.raw[o['hp'] + 1]
        maxhp = mon.raw[o['maxhp']] << 8 | mon.raw[o['maxhp'] + 1]
        check(want.egg or (hp == maxhp and hp > 0), f'withdrawn party {s} is fully healed ({hp}/{maxhp})')
        for i in range(4):
            if mon.moves[i]:
                check(mon.raw[o['pp'] + i] & 0x3F > 0, f'withdrawn party {s} move {i+1} has PP')
    for b in range(1, 6):
        check(box_pointer(rom, 1, b) & 0xFF == 0, f'box 1 slot {b} emptied by withdrawal')

    edge_cases(rom, o, check)
    h.load_fixture()
    rom = Rom(h)
    for symbol in ('wDebugState', 'hDebugActive', 'hDebugRNGMode', 'wLinkMode', 'wInBattleTowerBattle'):
        rom.wr(symbol, 0)
    rom, expected = mass_deposit_and_reboot(h, rom, o, check)
    rom, expected = ui_session(h, rom, check, expected)
    rom, expected = full_storage(h, rom, check, expected)

    print(f'{check.count} checks, {len(check.failures)} failures')
    return 1 if check.failures else 0


def legal_pools(con):
    species = [v for k, v in con.species.items()
               if 1 <= v <= con.num_pokemon and 'RETIRED' not in k and k not in ('AEGISLASH_BLADE', 'EGG')]
    species = sorted(set(species))
    moves = sorted({v for k, v in con.moves.items()
                    if 1 <= v <= con.num_attacks and 'RETIRED' not in k and k != 'STRUGGLE'})
    items = sorted({v for k, v in con.items.items()
                    if v and 'RETIRED' not in k and 'MAIL' not in k and not k.startswith(('TM_', 'HM_'))
                    and v not in range(0x111, 0x118) and v != 0x12d and v < 0xff00})
    return species, moves, items


def mass_deposit(h, rom, o, check, rng, total):
    """Builds mons five at a time in party slots 2-6 and deposits them. Returns
    {(box, slot): Mon} for everything deposited."""
    con = rom.con
    species, moves, items = legal_pools(con)
    index_to_name = {}
    for k, v in con.species.items():
        index_to_name.setdefault(v, k)
    move_names = {}
    for k, v in con.moves.items():
        move_names.setdefault(v, k)
    item_names = {}
    for k, v in con.items.items():
        item_names.setdefault(v, k)
    expected = {}
    # deterministic species order that cycles through the whole roster so the
    # 100-entry runtime species table must be recycled many times
    order = species[:]
    rng.shuffle(order)
    made = 0
    while made < total:
        batch = []
        for _ in range(min(5, total - made)):
            sp = order[(made + len(batch)) % len(order)]
            mv = rng.sample(moves, rng.randint(1, 4))
            spec = dict(species=index_to_name[sp], level=rng.randint(2, 100),
                        moves=[move_names[m] for m in mv], dvs=rng.randrange(65536))
            if rng.random() < 0.7:
                spec['item'] = item_names[rng.choice(items)]
            batch.append(spec)
        lead = dict(species='MEW', level=100, moves=['TACKLE'])
        build_party(rom, [lead] + batch)
        for slot in range(2, 2 + len(batch)):
            set_party_extras(rom, o, slot,
                             nickname=''.join(rng.choice('ABCDEFGHIJKLMNOPQRSTUVWXYZ') for _ in range(rng.randint(1, 10))),
                             egg=rng.random() < 0.1, shiny=rng.random() < 0.2, male=rng.random() < 0.5,
                             pokerus=rng.choice([0, 0, 0, 0x12, 0x30]), pp_ups=[rng.randint(0, 3) for _ in range(4)],
                             happiness=rng.randrange(256), caught=(rng.randrange(256), rng.randrange(256)))
            spec = batch[slot - 2]
            if 'item' in spec:
                give_held_item(rom, o, slot, con.item_id(spec['item']))
        for slot in range(1 + len(batch), 1, -1):
            mon = read_party_mon(rom, o, slot)
            res = rom.call('SwapStorageBoxSlots', bc=(1 << 8) | 0, de=slot)  # box b picked below
            r = res['a']
            if PCSWAP[r] == 'BOX_FULL':
                # find the next box with room
                placed = False
                for box in range(2, NUM_BOXES + 1):
                    res = rom.call('SwapStorageBoxSlots', bc=(box << 8) | 0, de=slot)
                    if PCSWAP[res['a']] == 'OK':
                        placed = True
                        break
                    if PCSWAP[res['a']] != 'BOX_FULL':
                        break
                r = res['a']
            if not check(PCSWAP[r] == 'OK', f'mass deposit #{made}: {PCSWAP[r]}'):
                return expected
            where = (res['b'], res['c_'])
            check(where not in expected, f'mass deposit #{made}: slot {where} reused')
            expected[where] = mon
            made += 1
    return expected


def verify_boxes(rom, o, check, expected, label):
    found = all_box_mons(rom, o)
    check(set(found) == set(expected), f'{label}: occupied slots match ({len(found)} vs {len(expected)})')
    bad = 0
    for where, want in expected.items():
        got = found.get(where)
        if got is None:
            continue
        mon, corrupt = got
        ok = not corrupt and mon.key(o) == want.key(o)
        if not ok:
            bad += 1
            if bad <= 5:
                print(f'  {label} {where}: species {mon.species:#x}/{want.species:#x} item {mon.item:#x}/{want.item:#x} '
                      f'moves {mon.moves}/{want.moves} egg {mon.egg}/{want.egg} corrupt={corrupt}')
                names = ['species','item','moves','egg','id','exp','statexp','dvs','ppups','happiness','pkrus',
                         'caught','level','personality','hp_type','shiny/male','nick','ot']
                for n, a, b in zip(names, mon.key(o), want.key(o)):
                    if a != b:
                        print(f'     {n}: got {a!r} want {b!r}')
        species = rom.call('GetStorageBoxSpecies', bc=(where[0] << 8) | where[1])
        if species['hl'] != want.species:
            bad += 1
            if bad <= 5:
                print(f'  {label} {where}: GetStorageBoxSpecies {species["hl"]:#x} != {want.species:#x}')
    check(bad == 0, f'{label}: all {len(expected)} stored mons decode exactly ({bad} mismatches)')


def save_game(h, rom):
    """Native SaveGameData, then persist SRAM by stopping the emulator."""
    rom.call('SaveGameData', frames=6000)


def reboot_and_continue(h, check):
    """Stops PyBoy (writing SRAM), boots a new emulator from the same ROM
    and SRAM, and chooses CONTINUE. Returns the new Rom."""
    from save_menu_checks import begin_native_call
    from ui_checks import tile_text
    clean_rom = Path(h._rom_tempdir.name) / 'pokecrystal_debug.gbc'
    h.pb.stop(save=True)
    h.pb = PyBoy(str(clean_rom), window='null', cgb=True, sound_emulated=False)
    h.pb.set_emulation_speed(0)
    h.pb.hook_register(0, 0x100, lambda _: None, None)
    h.battle = Battle(h.pb, h.sym, h.con)
    h.battle.textbox_contexts = set()
    h.text_context = None
    m = h.battle.mem
    continued = []
    bank, address = h.sym['MainMenu_Continue']
    h.pb.hook_register(bank, address, lambda _: continued.append(True), None)
    h.tick(400)
    for _ in range(80):
        if 'CONTINUE' in tile_text(h):
            break
        h.press('start', hold=4, wait=16)
        h.press('a', hold=4, wait=16)
    check('CONTINUE' in tile_text(h), 'reboot offers CONTINUE')
    h.pb.button_release('a')
    h.pb.button_release('start')
    h.tick(120)
    for _ in range(300):
        h.press('a', hold=8, wait=24)
        if continued and m.read('wMapStatus') == 2:
            break
    h.pb.button_release('a')
    h.tick(120)
    check(bool(continued) and m.read('wMapStatus') == 2, 'CONTINUE reached the overworld')
    return Rom(h)


def prepare_overworld(rom):
    from cove_sprite_checks import native_call
    for symbol in ('wDebugState', 'hDebugActive', 'hDebugRNGMode', 'wLinkMode', 'wInBattleTowerBattle'):
        rom.wr(symbol, 0)
    rom.wr('wDefaultSpawnpoint', 255)
    rom.wr('wMapGroup', 1)
    rom.wr('wMapNumber', 15)
    rom.wr('wXCoord', 32)
    rom.wr('wYCoord', 4)
    rom.wr('hMapEntryMethod', 0xF1)
    native_call(rom.h, 'EnterMap')


def mass_deposit_and_reboot(h, rom, o, check):
    rng = random.Random(16)
    prepare_overworld(rom)
    expected = mass_deposit(h, rom, o, check, rng, 230)
    verify_boxes(rom, o, check, expected, 'after 230 deposits')
    scramble_runtime_tables(rom)
    verify_boxes(rom, o, check, expected, 'after runtime-table churn')

    # Keep a healthy, mail-free party for the save
    build_party(rom, [dict(species='MEW', level=100, moves=['TACKLE']),
                      dict(species='SALAMENCE', level=50, item='PEARL_STRING', moves=['PLAY_ROUGH'])])
    give_held_item(rom, o, 2, rom.con.item_id('PEARL_STRING'))
    party_before = [read_party_mon(rom, o, s).key(o) for s in (1, 2)]
    save_game(h, rom)
    rom = reboot_and_continue(h, check)
    o = party_offsets(rom)
    check([read_party_mon(rom, o, s).key(o) for s in (1, 2)] == party_before, 'party survives save + reboot')
    verify_boxes(rom, o, check, expected, 'after save + cold reboot')
    scramble_runtime_tables(rom)
    verify_boxes(rom, o, check, expected, 'after reboot + runtime-table churn')
    return rom, expected


def record_location(rom, de):
    """(sram bank, address) of PokeDB pointer de, and its item-high sidecar."""
    pool, i = de >> 8, (de & 255) - 1
    a_bank, a = rom.sym['sBoxMons1A' if pool == 1 else 'sBoxMons2A']
    b_bank, b = rom.sym['sBoxMons1B' if pool == 1 else 'sBoxMons2B']
    where = (a_bank, a + i * SAVEMON_LEN) if i < 143 else (b_bank, b + (i - 143) * SAVEMON_LEN)
    side_bank, side = rom.sym['sPokeDBItemHigh']
    return where, (side_bank, side + (pool - 1) * MONDB_ENTRIES + i)


def backup_pointer(rom, box, slot):
    bank, base = rom.sym['sBackupNewBox1']
    stride = rom.addr('sBackupNewBox2') - base
    entry = rom.sram(bank, base + (box - 1) * stride + slot - 1, 1)[0]
    banks_off = rom.addr('sNewBox1Banks') - rom.addr('sNewBox1')
    flags = rom.sram(bank, base + (box - 1) * stride + banks_off, 3)
    bit = (flags[(slot - 1) // 8] >> ((slot - 1) % 8)) & 1
    return 0 if not entry else ((2 if bit else 1) << 8) | entry


def edge_cases(rom, o, check):
    con = rom.con
    build_party(rom, [dict(species='MEW', level=100, moves=['TACKLE']),
                      dict(species='SALAMENCE', level=60, item='PEARL_STRING',
                           moves=['PLAY_ROUGH', 'FIRE_FANG', 'AQUA_JET', 'HEAT_CRASH']),
                      dict(species='BAGON', level=20, item='COMET_SHARD', moves=['ICE_FANG'])])
    give_held_item(rom, o, 2, con.item_id('PEARL_STRING'))
    give_held_item(rom, o, 3, con.item_id('COMET_SHARD'))
    salamence, bagon = read_party_mon(rom, o, 2), read_party_mon(rom, o, 3)
    check(PCSWAP[swap(rom, (0, 3), (5, 7))] == 'OK', 'edge: deposit into an explicit slot (box 5 slot 7)')
    check(PCSWAP[swap(rom, (0, 2), (5, 0))] == 'OK', 'edge: deposit into the first free slot of box 5')
    check(box_pointer(rom, 5, 1) & 255 and box_pointer(rom, 5, 7) & 255, 'edge: slots 5/1 and 5/7 used')
    mon, _ = box_mon(rom, o, 5, 1)
    check(mon.key(o) == salamence.key(o), 'edge: Salamence kept PEARL_STRING (index $11c) in the box')

    # --- copy-on-write against the saved snapshot ---
    rom.call('SaveGameData', frames=6000)
    old = box_pointer(rom, 5, 1)
    check(backup_pointer(rom, 5, 1) == old, 'edge: saving copies the box list to the backup snapshot')
    (bank, addr), (sb, sa) = record_location(rom, old)
    saved_record, saved_high = rom.sram(bank, addr, SAVEMON_LEN), rom.sram(sb, sa, 1)
    check(saved_high[0] == 0x01, 'edge: item high byte $01 stored in the sidecar')
    box_mon(rom, o, 5, 1)
    rom.wr('wTempMonItem', rom.call('GetItemIDFromIndex', hl=con.item_id('BIG_NUGGET'))['a'])
    res = rom.call('UpdateStorageBoxMonFromTemp')
    check(res['z'], 'edge: UpdateStorageBoxMonFromTemp succeeded')
    new = box_pointer(rom, 5, 1)
    check(new != old, 'edge: editing a saved box mon writes a fresh record')
    check(rom.sram(bank, addr, SAVEMON_LEN) == saved_record and rom.sram(sb, sa, 1) == saved_high,
          'edge: the saved record and its item sidecar are untouched')
    mon, _ = box_mon(rom, o, 5, 1)
    check(mon.item == con.item_id('BIG_NUGGET'), 'edge: edited mon holds BIG_NUGGET ($11b)')
    rom.call('LoadStorageSystem')  # what a reset without saving does
    mon, _ = box_mon(rom, o, 5, 1)
    check(box_pointer(rom, 5, 1) == old and mon.item == con.item_id('PEARL_STRING'),
          'edge: reloading without saving restores the saved version')

    # --- corruption -> Bad Egg (record and sidecar are both checksummed) ---
    rom.sram_write(sb, sa, [0x00])
    mon, res = box_mon(rom, o, 5, 1)
    check(res['c'] and mon.egg and mon.nickname.startswith(bytes(encode_text('BAD'))),
          'edge: a damaged item-high byte turns the record into a Bad Egg')
    rom.sram_write(sb, sa, saved_high)
    mon, res = box_mon(rom, o, 5, 1)
    check(not res['c'] and mon.key(o) == salamence.key(o), 'edge: restoring the byte restores the mon')
    rom.sram_write(bank, addr + 0x10, [rom.sram(bank, addr + 0x10, 1)[0] ^ 0x40])
    mon, res = box_mon(rom, o, 5, 1)
    check(res['c'], 'edge: a damaged record byte is detected')
    sp = rom.call('GetStorageBoxSpecies', bc=(5 << 8) | 1)
    check(sp['a'] & 1, 'edge: GetStorageBoxSpecies reports the Bad Egg as an Egg')
    idres = rom.call('GetStorageBoxMonID', bc=(5 << 8) | 1)
    check(not idres['z'] and idres['a'] and idres['de'] == 0, 'edge: GetStorageBoxMonID reports the Bad Egg as an Egg')
    rom.sram_write(bank, addr, saved_record)

    # --- release ---
    rom.call('RemoveStorageBoxMon', bc=(5 << 8) | 7)
    check(box_pointer(rom, 5, 7) & 255 == 0, 'edge: release empties the slot')
    check(box_mon(rom, o, 5, 7)[0] is None, 'edge: released slot reads as empty')

    # --- a wild catch with a full party goes to the box with true indexes ---
    build_party(rom, [dict(species='MEW', level=100, moves=['TACKLE'])] * 6)
    for species, level in (('DUDUNSPARCE', 31), ('ANNIHILAPE', 45)):
        runtime = rom.call('GetPokemonIDFromIndex', hl=con.species_index(species))['a']
        rom.wr('wTempEnemyMonSpecies', runtime)
        rom.wr('wCurPartySpecies', runtime)
        rom.wr('wCurPartyLevel', level)
        rom.call('LoadEnemyMon', frames=6000)
        rom.wr('wCurPartySpecies', runtime)
        rom.wr('wCurPartyLevel', level)
        wild_moves = [rom.move_index(rom.rd('wEnemyMonMoves', i)) for i in range(4)]
        res = rom.call('SendMonIntoBox')
        check(res['c'], f'edge: caught {species} was sent to the PC')
        where = (rom.rd('wTempMonBox'), rom.rd('wTempMonSlot'))
        rom.call('SetBoxMonCaughtData')
        rom.wrb('wTempMonNickname', encode_text('Catch') + [0x50] * 6)
        ot_id = 0x1234 if species == 'ANNIHILAPE' else (rom.rd('wPlayerID') << 8 | rom.rd('wPlayerID', 1))
        rom.wrb('wTempMonID', [ot_id >> 8, ot_id & 255])
        check(rom.call('UpdateStorageBoxMonFromTemp')['z'], f'edge: {species} caught data committed')
        mon, res = box_mon(rom, o, *where)
        check(mon is not None and mon.species == con.species_index(species) and mon.moves == tuple(wild_moves)
              and mon.raw[o['level']] == level and mon.nickname == bytes(encode_text('Catch')),
              f'edge: boxed {species} (index {con.species_index(species):#x}) decodes with its wild moves')
        sp = rom.call('GetStorageBoxSpecies', bc=(where[0] << 8) | where[1])
        check(sp['hl'] == con.species_index(species), f'edge: GetStorageBoxSpecies sees {species}')
        idres = rom.call('GetStorageBoxMonID', bc=(where[0] << 8) | where[1])
        check(idres['de'] == ot_id, f'edge: GetStorageBoxMonID reads the OT ID of {species}')

    # The current box is full: a catch goes to the next box with room,
    # wrapping from box 25 to box 1, and CurBoxFullCheck switches to it.
    for _ in range(4):
        build_party(rom, [dict(species='MEW', level=100, moves=['TACKLE'])] +
                    [dict(species='PICHU', level=5, moves=['THUNDERSHOCK'])] * 5)
        for slot in range(6, 1, -1):
            swap(rom, (0, slot), (25, 0))
    check(all(box_pointer(rom, 25, s) & 255 for s in range(1, 21)), 'edge: box 25 filled')
    rom.wr('wCurBox', 24)
    runtime = rom.call('GetPokemonIDFromIndex', hl=con.species_index('HONCHKROW'))['a']
    for symbol in ('wTempEnemyMonSpecies', 'wCurPartySpecies'):
        rom.wr(symbol, runtime)
    rom.wr('wCurPartyLevel', 22)
    rom.call('LoadEnemyMon', frames=6000)
    rom.wr('wCurPartySpecies', runtime)
    rom.wr('wCurPartyLevel', 22)
    res = rom.call('SendMonIntoBox')
    check(res['c'] and PCSTORE[res['a']] == 'OTHER_BOX', f'edge: full current box reports OTHER_BOX ({PCSTORE[res["a"]]})')
    check(rom.rd('wTempMonBox') == 1, f'edge: the catch wrapped around to box 1 (box {rom.rd("wTempMonBox")})')
    res = rom.call('CurBoxFullCheck')
    check(not res['z'] and rom.rd('wCurBox') == 0, 'edge: CurBoxFullCheck switches the current box to box 1')
    free = rom.call('CountFreeSlotsInReceivingBox')['a']
    used = sum(1 for s in range(1, 21) if box_pointer(rom, 1, s) & 255)
    check(free == 20 - used, f'edge: CountFreeSlotsInReceivingBox = {free} (box 1 has {used} mons)')

    # MonCheck (scripts' "do you own one?") searches the boxes; Eggs don't count
    dud = con.species_index('DUDUNSPARCE')
    def mon_check():
        rom.wr('wScriptVar', rom.call('GetPokemonIDFromIndex', hl=dud)['a'])
        rom.call('MonCheck')
        return rom.rd('wScriptVar')
    check(mon_check() == 1, 'edge: MonCheck finds the boxed Dudunsparce')
    where = next(w for w in [(b, s) for b in range(1, 26) for s in range(1, 21)]
                 if rom.call('GetStorageBoxSpecies', bc=(w[0] << 8) | w[1])['hl'] == dud)
    box_mon(rom, o, *where)
    rom.wr('wTempMonIsEgg', 1)
    rom.call('UpdateStorageBoxMonFromTemp')
    check(mon_check() == 0, 'edge: MonCheck ignores a boxed Egg of that species')
    box_mon(rom, o, *where)
    rom.wr('wTempMonIsEgg', 0)
    rom.call('UpdateStorageBoxMonFromTemp')
    check(mon_check() == 1, 'edge: MonCheck finds it again once it is not an Egg')

    # Lucky Number show: only the boxed Annihilape has ID 04660
    rom.wrb('wLuckyIDNumber', [0x12, 0x34])
    rom.wrb('wPlayerID', [0x55, 0x55])
    for slot in range(6):
        rom.wrb('wPartyMon1ID', [0x55, 0x55], slot * o['length'])
    seen = []
    bank, address = rom.sym['CheckForLuckyNumberWinners.print']
    rom.pb.hook_register(bank, address, lambda _: seen.append(
        (rom.rd('wScriptVar'), rom.rd('wTempByteValue'), rom.species_index(rom.rd('wCurPartySpecies')))), None)
    try:
        rom.call('CheckForLuckyNumberWinners', frames=300)
    except RuntimeError:
        pass  # it goes on to print the result and waits for the player
    rom.pb.hook_deregister(bank, address)
    check(bool(seen), 'edge: Lucky Number found a winner')
    if seen:
        prize, box, species = seen[0]
        check(prize == 1, f'edge: Lucky Number matched all five digits (prize {prize})')
        check(box != 0, 'edge: Lucky Number reports a box match')
        check(species == con.species_index('ANNIHILAPE'), 'edge: Lucky Number names the boxed species')


def full_storage(h, rom, check, expected):
    o = party_offsets(rom)
    rng = random.Random(500)
    free = NUM_BOXES * MONS_PER_BOX - len(expected)
    expected = dict(expected)
    more = mass_deposit(h, rom, o, check, rng, free)
    check(not set(more) & set(expected), 'full: new deposits used only empty slots')
    expected.update(more)
    check(len(expected) == NUM_BOXES * MONS_PER_BOX, f'full: all {len(expected)} slots are occupied')
    verify_boxes(rom, o, check, expected, 'all 500 slots full')

    # one more: party -> box must report a full storage system
    build_party(rom, [dict(species='MEW', level=100, moves=['TACKLE']),
                      dict(species='BAGON', level=9, moves=['ICE_FANG'])])
    r = swap(rom, (0, 2), (1, 0))
    check(PCSWAP[r] == 'BOX_FULL', f'full: depositing into a full box reports BOX_FULL ({PCSWAP[r]})')
    res = rom.call('NewStorageBoxPointer')
    check(res['c'] and res['z'], 'full: NewStorageBoxPointer reports every box full')
    res = rom.call('CheckStorageSpaceForCapture')
    check(res['c'] and PCSTORE[res['a']] == 'FULL', 'full: a capture would be refused (box full)')

    # save so active == backup, then churn records with withdraw/deposit pairs
    rom.call('SaveGameData', frames=6000)
    statuses = []
    for i in range(12):
        where = (1 + i, 3)
        mon = expected[where]
        r = swap(rom, where, (0, 0))
        if not check(PCSWAP[r] == 'OK', f'full: withdraw {where} ({PCSWAP[r]})'):
            break
        r = swap(rom, (0, 3), where)
        statuses.append(PCSWAP[r])
        if PCSWAP[r] == 'OK':
            continue
        check(PCSWAP[r] == 'SAVE_REQUIRED', f'full: redeposit {where} without a free record ({PCSWAP[r]})')
        check(rom.rd('wPartyCount') == 3, 'full: a refused deposit keeps the mon in the party')
        rom.call('SaveGameData', frames=6000)
        r = swap(rom, (0, 3), where)
        check(PCSWAP[r] == 'OK', f'full: after saving the redeposit works ({PCSWAP[r]})')
        mon_now, _ = box_mon(rom, o, *where)
        check(mon_now.key(o) == mon.key(o), f'full: {where} unchanged after the save-required round trip')
        break
    check('SAVE_REQUIRED' in statuses and statuses.index('SAVE_REQUIRED') == 8,
          f'full: exactly 8 spare records before a save is required ({statuses})')
    rom.call('SaveGameData', frames=6000)
    rom = reboot_and_continue(h, check)
    o = party_offsets(rom)
    verify_boxes(rom, o, check, expected, 'full storage after save + reboot')

    # Use up the spare records, then let the PC screen ask for a save.
    for i in range(8):
        where = (1 + i, 3)
        swap(rom, where, (0, 0))
        check(PCSWAP[swap(rom, (0, rom.rd('wPartyCount')), where)] == 'OK', f'full: churn {where}')
    target = (10, 3)
    held = expected.pop(target)
    check(PCSWAP[swap(rom, target, (0, 0))] == 'OK', 'full: withdraw before the UI save prompt')
    party = read_party(rom, o)
    from ui_checks import tile_text
    h.render = True
    ui = PCUI(h, rom, Path('.venv/pc-ui'))
    ui.open()
    browse_all_boxes(ui, rom, check, expected)
    ui.mode(PC_SWAP_MODE)
    ui.go((0, len(party)))
    ui.press('a', 40)
    ui.go(target)
    ui.press('a', 90)
    text = tile_text(h)
    ui.shot('must-save')
    check('must save' in text, 'full: the PC asks to save when the database is full')
    ui.press('a', 60)  # YES
    for _ in range(60):
        if rom.rd('wPartyCount') == len(party) - 1:
            break
        ui.press('a', 30)
    ui.shot('after-forced-save')
    expected[target] = party.pop()
    check_model(rom, o, check, expected, party, 'full: deposit retried after the forced save', live_ui=True)
    ui.close()
    check(ui.returned(), 'full: PC closed after the forced save')
    rom = reboot_and_continue(h, check)
    o = party_offsets(rom)
    # the forced save happened before the deposit, so a reset restores the
    # mon to the party: that is the saved state
    expected_saved = dict(expected)
    party_saved = party + [expected_saved.pop(target)]
    check_model(rom, o, check, expected_saved, party_saved, 'full: state after the forced save + reboot')
    return rom, expected


def browse_all_boxes(ui, rom, check, expected):
    """Pages through every box on the real PC screen and compares the icon
    list it builds (true species index, egg and shiny bits) with the model."""
    con = rom.con
    female_butterfree = con.species.get('NUM_POKEMON', con.num_pokemon) + 1
    bad = []
    for box in list(range(1, NUM_BOXES + 1)):
        ui.to_box(box)
        ui.h.tick(30)
        raw = rom.rdb('wBillsPC_BoxList', MONS_PER_BOX * 2)
        for slot in range(1, MONS_PER_BOX + 1):
            entry = raw[2 * slot - 2] | raw[2 * slot - 1] << 8
            mon = expected.get((box, slot))
            want = 0
            if mon is not None:
                species = mon.species
                if species == con.species_index('BUTTERFREE') and not mon.raw[ui.o['unused']] & 0x40:
                    species = female_butterfree
                elif species == con.species_index('UNOWN'):
                    # letter forms (UNOWN_ICON_FORMS + 1-26), from the DVs
                    atkdef, spdspc = mon.raw[ui.o['dvs']:ui.o['dvs'] + 2]
                    middle = ((atkdef >> 5 & 3) << 6 | (atkdef >> 1 & 3) << 4
                              | (spdspc >> 5 & 3) << 2 | (spdspc >> 1 & 3))
                    species = female_butterfree + middle // 10 + 1
                want = species | (0x8000 if mon.egg else 0) | (0x4000 if mon.raw[ui.o['unused']] & 0x80 else 0)
            if entry != want:
                bad.append((box, slot, hex(entry), hex(want)))
    check(not bad, f'PC screen icon lists match all 25 boxes ({bad[:5]})')
    ui.shot('browsed')


class PCUI:
    """Drives the real Bill's PC screen with button presses."""
    PARTYPOS = {1: 0x30, 2: 0x31, 3: 0x40, 4: 0x41, 5: 0x50, 6: 0x51}

    def __init__(self, h, rom, shots_dir=None):
        self.h, self.rom = h, rom
        self.o = party_offsets(rom)
        self.shots_dir = shots_dir
        self.n = 0

    def open(self):
        from save_menu_checks import begin_native_call
        self.closed = []
        bank, address = self.h.sym['CloseSubmenu']
        if not getattr(self, '_hooked', False):
            self.h.pb.hook_register(bank, address, lambda _: self.closed.append(True), None)
            self._hooked = True
        # The real entry is the Pokecenter PC menu, whose OpenText has
        # reloaded the font (a map-name sign borrows letter tiles).
        self.rom.call('LoadStandardFont')
        begin_native_call(self.h, '_BillsPC')
        self.h.tick(240)

    def close(self):
        from ui_checks import tile_text
        for _ in range(6):
            self.press('b', 40)
            if 'Continue' in tile_text(self.h):
                break
        self.press('down', 20)
        self.press('a', 60)
        for _ in range(120):
            if self.returned():
                return
            self.h.tick(4)

    def returned(self):
        return bool(self.closed)

    def shot(self, name):
        if self.shots_dir:
            self.n += 1
            self.h.pb.screen.image.save(str(self.shots_dir / f'{self.n:02d}-{name}.png'))

    def pos(self):
        return self.rom.rd('wBillsPC_CursorPos')

    def press(self, button, wait=20):
        self.h.press(button, hold=4, wait=wait)

    def goto(self, target):
        for _ in range(40):
            p = self.pos()
            if p == target:
                return
            py, px, ty, tx = p >> 4, p & 15, target >> 4, target & 15
            crossing = (px < 2) != (tx < 2)
            if py == 0:
                self.press('down', 16)
            elif crossing and not 3 <= py <= 5:
                self.press('down' if py < 3 else 'up', 16)
            elif px != tx and (crossing or py == ty):
                self.press('right' if tx > px else 'left', 16)
            elif py != ty:
                self.press('down' if ty > py else 'up', 16)
            else:
                self.press('right' if tx > px else 'left', 16)
        raise RuntimeError(f'cursor stuck at {self.pos():02x}, wanted {target:02x}')

    @staticmethod
    def boxpos(slot):
        return (((slot - 1) // 4 + 1) << 4) | ((slot - 1) % 4 + 2)

    def to_box(self, box):
        # Row 0 is the box title: left/right there switch boxes.
        for _ in range(12):
            p = self.pos()
            if p >> 4 == 0:
                break
            self.press('right' if p & 15 < 2 else 'up', 16)
        for _ in range(NUM_BOXES):
            if self.rom.rd('wCurBox') + 1 == box:
                return
            cur = self.rom.rd('wCurBox') + 1
            self.press('right' if (box - cur) % NUM_BOXES <= NUM_BOXES // 2 else 'left', 40)
        raise RuntimeError(f'could not reach box {box}')

    def go(self, where):
        box, slot = where
        if box == 0:
            self.goto(self.PARTYPOS[slot])
        else:
            if self.rom.rd('wCurBox') + 1 != box:
                self.to_box(box)
            target = self.boxpos(slot)
            if self.pos() >> 4 == 0:
                # leave the title row straight down, then move within the box
                self.press('down', 16)
            self.goto(target)

    def mode(self, want):
        for _ in range(4):
            if self.rom.rd('wBillsPC_CursorMode') == want:
                return
            self.press('select', 30)
        raise RuntimeError('could not set the cursor mode')

    def move(self, frm, to):
        self.go(frm)
        self.press('a', 40)
        self.go(to)
        self.press('a', 90)


def read_party(rom, o):
    return [read_party_mon(rom, o, s) for s in range(1, rom.rd('wPartyCount') + 1)]


def check_model(rom, o, check, expected, party, label, live_ui=False):
    if live_ui:
        # Routine calls hijack the CPU: verify on a throwaway copy of the
        # machine, then resume the PC screen exactly where it was.
        snapshot = io.BytesIO()
        rom.pb.save_state(snapshot)
        try:
            return check_model(rom, o, check, expected, party, label)
        finally:
            snapshot.seek(0)
            rom.pb.load_state(snapshot)
    verify_boxes(rom, o, check, expected, label)
    got = read_party(rom, o)
    check(len(got) == len(party), f'{label}: party size {len(got)} == {len(party)}')
    for i, (a, b) in enumerate(zip(got, party), 1):
        if not check(a.key(o) == b.key(o), f'{label}: party slot {i} matches'):
            print(f'   party {i}: species {a.species:#x}/{b.species:#x} item {a.item:#x}/{b.item:#x}')


def with_item(rom, o, mon, item_index):
    """Copy of a Mon whose held item index is replaced."""
    clone = Mon(mon.species, item_index, mon.moves, mon.raw, mon.nickname, mon.ot, mon.egg)
    return clone


def ui_session(h, rom, check, expected):
    o = party_offsets(rom)
    expected = dict(expected)
    party = read_party(rom, o)
    shots = Path('.venv/pc-ui')
    shots.mkdir(parents=True, exist_ok=True)
    h.render = True
    ui = PCUI(h, rom, shots)
    ui.open()
    ui.shot('open')
    check(rom.rd('wBillsPC_CursorPos') == 0x12, 'PC opened with the cursor on box slot 1')

    # 1. withdraw with the swap cursor: box 1 slot 1 -> party slot 3
    ui.mode(PC_SWAP_MODE)
    ui.move((1, 1), (0, 3))
    party.append(expected.pop((1, 1)))
    ui.shot('withdrawn')
    check_model(rom, o, check, expected, party, 'UI withdraw', live_ui=True)

    # 2. swap an occupied box slot (box 2 slot 5) with that party mon
    ui.move((0, 3), (2, 5))
    party[2], expected[(2, 5)] = expected[(2, 5)], party[2]
    ui.shot('swapped')
    check_model(rom, o, check, expected, party, 'UI party<->box swap', live_ui=True)

    # 3. box -> box across boxes, onto an empty slot (box 1 slot 1 is free)
    ui.move((2, 5), (1, 1))
    expected[(1, 1)] = expected.pop((2, 5))
    check_model(rom, o, check, expected, party, 'UI box->box move', live_ui=True)

    # 4. item mode: give a boxed mon's expanded item (index above $ff) to party
    #    slot 2 (holds PEARL_STRING): the items swap
    ui.mode(PC_ITEM_MODE)
    where = min(w for w, mon in expected.items() if w[0] == 2 and mon.item > 0xff)
    src = expected[where]
    dst = party[1]
    ui.move(where, (0, 2))
    ui.shot('item-swap')
    expected[where] = with_item(rom, o, src, dst.item)
    party[1] = with_item(rom, o, dst, src.item)
    check(src.item > 0xff and dst.item == rom.con.item_id('PEARL_STRING'),
          'item test uses two expanded (16-bit) items')
    check_model(rom, o, check, expected, party, 'UI expanded-item swap', live_ui=True)

    # 5. move an item between two boxed mons in different boxes
    src_where, dst_where = (3, 4), (4, 4)   # CLEAR_AMULET -> COMET_SHARD
    src, dst = expected[src_where], expected[dst_where]
    ui.move(src_where, dst_where)
    expected[src_where] = with_item(rom, o, src, dst.item)
    expected[dst_where] = with_item(rom, o, dst, src.item)
    check_model(rom, o, check, expected, party, 'UI box<->box item swap', live_ui=True)

    # 6. summary screen of a boxed mon shows its 16-bit moves by name
    from ui_checks import tile_text
    ui.mode(PC_MENU_MODE)
    where = next(w for w, m in sorted(expected.items())
                 if not m.egg and sum(1 for mv in m.moves if mv > 255) >= 1 and w[0] == 4)
    mon = expected[where]
    ui.go(where)
    ui.press('a', 40)
    ui.press('down', 20)
    ui.press('a', 120)
    names = [rom.con.moves_by_index[mv].replace('_', ' ') for mv in mon.moves if mv]
    page_text = ''
    for _ in range(4):
        page_text = tile_text(h)
        if 'MOVES' in page_text or all(n[:8] in page_text for n in names):
            break
        ui.press('right', 60)
    ui.shot('summary-moves')
    check(all(n[:8] in page_text for n in names), f'UI summary of {where} lists its moves {names}')
    for _ in range(6):
        ui.press('b', 60)
        if rom.rd('wBillsPC_CursorMode') == PC_MENU_MODE and 'MOVES' not in tile_text(h):
            break

    # 7. release a boxed mon through the menu (holding an expanded item)
    where = next(w for w, m in sorted(expected.items()) if not m.egg and m.item >= 0x100 and w[0] == 6)
    ui.go(where)
    ui.press('a', 40)
    for _ in range(4):
        ui.press('down', 20)
    ui.press('a', 60)
    text = tile_text(h)
    check('Really release' in text, 'UI release asks for confirmation')
    ui.press('up', 20)  # NO -> YES
    ui.press('a', 90)
    check('released' in tile_text(h), 'UI release confirmed')
    ui.press('a', 90)
    ui.shot('released')
    del expected[where]
    check_model(rom, o, check, expected, party, 'UI release', live_ui=True)

    # close the PC: B, then answer NO to "Continue Box operations?"
    ui.close()
    check(ui.returned(), 'PC closed and returned')
    ui.shot('closed')

    # save, reboot and compare everything again
    rom.call('SaveGameData', frames=6000)
    rom = reboot_and_continue(h, check)
    o = party_offsets(rom)
    check_model(rom, o, check, expected, party, 'UI session after save + reboot')
    return rom, expected


if __name__ == '__main__':
    sys.exit(main())
