#!/usr/bin/env python3
"""Where every card comes from: makes sure that all of them can be had.

    card_sources.py [--list]

Reads the booster packs and cards of both games in tcg/src, who gives which packs
(data/tcg/rewards.asm and the scripts) and which cards scripts give.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
TYPES = ['GRASS', 'FIRE', 'WATER', 'LIGHTNING', 'FIGHTING', 'PSYCHIC', 'COLORLESS', 'TRAINER', 'ENERGY']


def read(name):
    return (ROOT / name).read_text()


def cards():
    """name -> (id, type, rarity, set)"""
    numbers, value = {}, 0
    for line in read('tcg/src/constants/card_constants.asm').splitlines():
        match = re.match(r'\tconst(_def)?\s*(\w+)?', line)
        if match and match[1]:
            value = 0x100 if match[2] == 'FIRST_NEW_CARD' else int(match[2] or 0)
        elif match:
            numbers[match[2]] = value
            value += 1
    out = {}
    text = read('tcg/src/data/cards.asm') + read('tcg/src/data/cards_gr.asm')
    for body in re.split(r'\n(?=\w+Card:|\w+:\n\tdb TYPE)', text):
        kind = re.search(r'db (TYPE_\w+)', body)
        name = re.search(r'\td[bw] ([A-Z][A-Z0-9_]+)(?: ; id)?\n', body[body.index('; sets') if '; sets' in body else 0:])
        rarity, group = re.search(r'db (\w+) ; rarity', body), re.search(r'db (.*?) ; sets', body)
        if kind and rarity and group and name and name[1] in numbers:
            out[name[1]] = numbers[name[1]], kind[1], rarity[1], {group[1].split(' | ')[0].strip()}
    # the second game's packs have cards of the first one too
    text = read('tcg/src/data/booster_packs.asm')
    for group, name in re.findall(r'\tdb CARD_SET_(\w+)\s*; (\w+)', text[text.index('SecondGameCardSets'):]):
        out[name][3].add(group)
    return out


def packs():
    """TCG_BOOSTER_* -> (set, the types it can hold)"""
    order = re.findall(r'\tconst (BOOSTER_(?!LOST_ISLE )\w+?_\w+)\s*;', read('tcg/src/constants/booster_constants.asm'))
    order = [name for name in order if 'CARD_TYPE' not in name]
    table = re.findall(r'\tdw (BoosterPack_\w+)', read('tcg/src/engine/booster_packs.asm'))
    assert len(order) == len(table)
    text, out = read('tcg/src/data/booster_packs.asm'), {}
    for constant, label in zip(order, table):
        body = re.search(rf'^{label}::\n(.*?)(?=^\w|\Z)', text, re.M | re.S)[1]
        chances = [int(n) for n in re.findall(r'\tdb\s+(\d+) ;', body)]
        out['TCG_' + constant] = (re.search(r'booster_set (\w+)', body)[1],
                                  {kind for kind, chance in zip(TYPES, chances) if chance},
                                  re.search(r'\tdw (\w+)', body)[1])
    return out


def booster_type(kind):
    kind = kind.replace('TYPE_PKMN_', '')
    if kind.startswith('TYPE_TRAINER') or kind == 'TYPE_ENERGY_SPECIAL':
        return 'TRAINER'
    return 'ENERGY' if kind.startswith('TYPE_ENERGY') else kind


def in_pack(everything, pack):
    """The cards that can be in a pack."""
    held, types, energy = pack
    out = set()
    for name, (number, kind, rarity, groups) in everything.items():
        if booster_type(kind) == 'ENERGY':  # if there is a chance of any, they are drawn from any set
            ok = energy.startswith('Generate') and number <= 6 or energy == name
            ok = ok or 'ENERGY' in types
        else:
            ok = held in groups and booster_type(kind) in types
        if ok:
            out.add(name)
    return out


def scripts():
    texts = {p.name: p.read_text() for p in (ROOT / 'maps').glob('Tcg*.asm')}
    texts['visitors.asm'] = read('engine/tcg/visitors.asm')
    return texts


def gifts():
    """card -> who gives or trades it"""
    out = {}
    for name, text in scripts().items():
        for card in re.findall(r'setval TCG_CARD_(\w+)\n\tspecial ReceiveCard', text):
            out.setdefault(card.replace('IMAKUNI', 'IMAKUNI_CARD'), set()).add(name)
        for card in re.findall(r'card_trade \w+, \w+, TCG_CARD_(\w+)', text):
            out.setdefault(card, set()).add(name + ' (trade)')
    text = read('data/tcg/rewards.asm')
    for card, deck in re.findall(r'TCG_NEW_CARD_(\w+) ; (\w+)', text):
        out.setdefault(card, set()).add(deck)
    return out


def cup_prizes(everything):
    prizes = re.search(r'\.Prizes:(.*?)\.End:', read('engine/tcg/progress.asm'), re.S)[1]
    return set(re.findall(r'TCG_(?:NEW_)?CARD_(\w+)', prizes))


def main():
    # packs that somebody gives
    given = {}
    text = read('data/tcg/rewards.asm')
    for line in text[text.index('CardBoosterRewards:'):].splitlines():
        for pack in re.findall(r'TCG_BOOSTER_\w+', line):
            given.setdefault(pack, set()).add(line.split(';')[1].strip())
    for name, text in scripts().items():
        for pack in re.findall(r'setval (TCG_BOOSTER_\w+)', text):
            given.setdefault(pack, set()).add(name)
    everything, all_packs = cards(), packs()
    given_cards = gifts()
    for card in cup_prizes(everything):
        given_cards.setdefault(card, set()).add('the Challenge Cup')

    assert len(everything) == 228 + 220 and set(given) <= set(all_packs)
    # the names that scripts use have the right numbers
    wrong = [name for new, name, number in re.findall(r'^TCG_(NEW_)?CARD_(\w+)\s+EQU (\d+)', read('constants/tcg_constants.asm'), re.M)
             if everything[{'IMAKUNI': 'IMAKUNI_CARD'}.get(name, name)][0] != int(number) + (0x100 if new else 0)]
    held = {pack: in_pack(everything, all_packs[pack]) for pack in given}
    missing = []
    for name, (number, *_) in sorted(everything.items(), key=lambda item: item[1][0]):
        sources = sorted(given_cards.get(name, ())) + [pack[12:] for pack in given if name in held[pack]]
        if not sources:
            missing.append(name)
        if '--list' in sys.argv:
            print(f'{number:3} {name:28} {", ".join(sources) or "NOWHERE"}')
    print('packs that nobody gives:', ', '.join(sorted(p[12:] for p in set(all_packs) - set(given))) or 'none')
    print('wrong numbers:', wrong or 'none')
    print('cards that cannot be had:', missing or 'none')
    return bool(missing or wrong)


if __name__ == '__main__':
    sys.exit(main())
