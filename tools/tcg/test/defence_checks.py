#!/usr/bin/env python3
"""Every attack against everything that weakens or stops one.

usage: defence_checks.py [--only CASE ...] [--card ID ...] [--verbose]

Each attack is used twice on the same table of tcg_standalone.gbc (make tcg-standalone):
once with nothing in the way and once against a protection. What the second one does has
to be the first one's damage and effects changed as the text of the protection says. Powers
are switched off for the first one by a Muk on the attacker's Bench, so that this
also finds out whether Toxic Gas does its work. With the coins all heads, then all tails.
"""

import argparse
import re
import sys

from card_effects import ENERGY, read_cards
from scene import Half, Mon, Scenes

STURDY = 250  # HP for everybody, so that no attack Knocks Out

# target, what the attacker and the target get, what is left of damage d, and whether what
# else the attack does to the target still happens: True, False or 'no condition'
half = lambda d: d // 20 * 10
CASES = {
    'Agility': ('CHANSEY', {}, {'sub1': 'AGILITY'}, lambda d: 0, False),
    'Fly': ('CHANSEY', {}, {'sub1': 'FLY'}, lambda d: 0, False),
    'Barrier': ('CHANSEY', {}, {'sub1': 'BARRIER'}, lambda d: 0, False),
    'Stiffen': ('CHANSEY', {}, {'sub1': 'NO_DAMAGE_STIFFEN'}, lambda d: 0, True),
    'Withdraw': ('CHANSEY', {}, {'sub1': 'NO_DAMAGE_WITHDRAW'}, lambda d: 0, True),
    'Hide in Shell': ('CHANSEY', {}, {'sub1': 'NO_DAMAGE_HIDE_IN_SHELL'}, lambda d: 0, True),
    'Scrunch': ('CHANSEY', {}, {'sub1': 'NO_DAMAGE_SCRUNCH'}, lambda d: 0, True),
    'Harden': ('CHANSEY', {}, {'sub1': 'PREVENT_LESS_THAN_40'}, lambda d: d if d >= 40 else 0, True),
    'Light Screen': ('CHANSEY', {}, {'sub1': 'HALVE_DAMAGE'}, half, True),
    'Minimize': ('CHANSEY', {}, {'sub1': 'REDUCE_BY_20'}, lambda d: max(0, d - 20), True),
    'Snivel': ('CHANSEY', {'sub2': 'REDUCE_BY_20'}, {}, lambda d: max(0, d - 20), True),
    'Growl': ('CHANSEY', {'sub2': 'GROWL'}, {}, lambda d: max(0, d - 10), True),
    'Pounce': ('CHANSEY', {'sub2': 'POUNCE'}, {}, lambda d: max(0, d - 10), True),
    'Defender': ('CHANSEY', {}, {'defender': 1}, lambda d: max(0, d - 20), True),
    '2 Defenders': ('CHANSEY', {}, {'defender': 2}, lambda d: max(0, d - 40), True),
    'PlusPower': ('CHANSEY', {'plus': 1}, {}, lambda d: d and d + 10, True),
    'Doll': ('CLEFAIRY_DOLL', {}, {}, lambda d: d, 'no condition'),
    'Fossil': ('MYSTERIOUS_FOSSIL', {}, {}, lambda d: d, 'no condition'),
    'Thick Skinned': ('SNORLAX', {}, {}, lambda d: d, 'no condition'),
    'Neutralizing Shield': ('MEW_LV8', {}, {}, lambda d: 0, False),
    'Transparency': ('HAUNTER_LV17', {}, {}, lambda d: 0, False),
    'Invisible Wall': ('MR_MIME', {}, {}, lambda d: d if d < 30 else 0, True),
    'Kabuto Armor': ('KABUTO', {}, {}, half, True),
    'Strikes Back': ('MACHAMP', {}, {}, lambda d: d, True),
}
POWERS = ('Doll', 'Fossil', 'Thick Skinned', 'Neutralizing Shield', 'Transparency', 'Invisible Wall', 'Kabuto Armor', 'Strikes Back')
# luck decides these, or they are about something other than the Defending Pokemon (new_cards.py has those)
LEFT_OUT = r'random|damage counters? on the Defending|was attacked last turn|Metronome|replace Ditto|' \
           r'Unless this attack Knocks Out|any number of <FIRE>|half the Defending|reattach|any other effects on the Defending|shuffles his or her Active|[Ss]earch your deck for'


class Attacks(Scenes):
    def constants(self):
        if not hasattr(self, '_c'):
            from card_effects import SRC
            text = (SRC / 'constants/duel_constants.asm').read_text(encoding='utf8')
            self._c = {}
            for kind, name, value in re.findall(r'SUBSTATUS([12])_(\w+)\s+EQU \$([0-9a-f]+)', text):
                self._c[int(kind), name] = int(value, 16)
        return self._c

    def attack(self, number, index, target, mine, theirs, muk, heads, bench_defender=0):
        card = self.cards[number]
        attack = card['attacks'][index]
        energy = [ENERGY[t] for t in range(6) for _ in range(attack['cost'][t])]
        energy += [ENERGY[5 if card['type'] != 5 else 4]] * attack['cost'][6]
        me = Half(Mon(number, energy, hurt=min(20, card['hp'] - 10), plus=mine.get('plus', 0)),
                  [Mon('MUK' if muk else 'ARBOK'), Mon('CHARMANDER')], ['RATTATA', 'BILL'], ['BILL', 'WATER_ENERGY', 'WATER_ENERGY'],
                  ['GEODUDE' if '<FIGHTING> Basic' in attack['text'] else ENERGY[2] if 'basic Energy card' in attack['text'] else number] * 2)
        foe = Half(Mon(target, ['FIRE_ENERGY', 'GRASS_ENERGY'], defender=theirs.get('defender', 0)),
                   [Mon('SQUIRTLE', defender=bench_defender), Mon('PIKACHU_LV12')], ['RATTATA', 'BILL'], ['BILL'])
        c = self.constants()
        if 'sub1' in theirs:
            foe.sub1 = c[1, theirs['sub1']]
        if 'sub2' in mine:
            me.sub2 = c[2, mine['sub2']]
        if re.search('<WATER> Energy cards? attached to that', attack['text']):
            foe.mons[0].energy = ['WATER_ENERGY']
        if 'only use this attack if' in attack['text'] and 'is Asleep' in attack['text']:
            return None, 'needs to be Asleep'
        if 'unless the Defending Pokémon is Asleep' in attack['text'] and not self.find(target).trainer:
            foe.mons[0].status = 2
        first = [i for i, a in enumerate(card['attacks']) if a['name'] and a['kind'] != 'POKEMON_POWER']
        keys = ['down', 'a'] + ['down'] * first.index(index) + ['a']
        self.prepare = lambda: self.m.__setitem__(self.at('wOpponentArenaCardHP'), STURDY)
        several = 'Choose 3' in attack['text']
        choose = ['a', 'down', 'a', 'down', 'a', 'up', 'up'] if several else ['a']
        order = ['a', 'down', 'a', 'down', 'a', 'left', 'a']

        def press(n, where):
            if order and ('HandleProphecyScreen' in self.g.callers() or len(order) < 7 and where == 'HandleYesOrNoMenu'):
                return order.pop(0)
            if where == 'DisplayCardPage' and {'DisplayCardPage', 'OpenCardPage'} & set(self.g.callers()[:4]):
                return 'b'
            return choose[n % len(choose)] if n < 40 else ('a', 'down', 'a', 'b', 'a', 'b', 'b', 'left', 'a', 'down')[n % 10]
        before, after, problem = self.play(me, foe, keys, press, ['heads' if heads else 'tails'], 5, limit=160)
        if problem or not self.after:
            return None, problem or 'the turn never ended'
        a, b = before[1], after[1]
        x = {m.basic: m for m in b.mons}
        t = x.get(a.mons[0].basic)
        if t is None:
            return None, 'it was knocked out'
        old = a.mons[0]
        mine_now = {m.basic: m for m in after[0].mons}.get(before[0].mons[0].basic)
        return {'damage': STURDY - t.hp, 'condition': b.status & 0x7f if b.mons[0] is t and b.status != a.status else 0,
                'poison': b.status & 0x80 if b.mons[0] is t else 0, 'moved': b.mons[0] is not t,
                'Energy': len(old.energy) - len(t.energy), 'effect': b.ArenaCardSubstatus2,
                'weakness': b.ArenaCardChangedWeakness, 'resistance': b.ArenaCardChangedResistance,
                'bench': [y.damage for k, y in x.items() if k != old.basic],
                'own': before[0].mons[0].hp - (mine_now.hp if mine_now else 0), 'own hp': before[0].mons[0].hp,
                'recoil': mine_now is not None, 'wrong': [w for side in after for w in side.wrong() if ' of 1' not in w and ' HP' not in w]}, None


TO_TARGET = ('condition', 'poison', 'moved', 'Energy', 'effect', 'weakness', 'resistance')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--only', nargs='*')
    ap.add_argument('--card', type=int, nargs='*')
    ap.add_argument('--verbose', action='store_true')
    args = ap.parse_args()
    cards, ids = read_cards()
    table = Attacks(cards, ids)
    bad = total = 0
    plain = {}
    for name in args.only or CASES:
        target, mine, theirs, left, effects = CASES[name]
        power, runs, wrong = name in POWERS, 0, 0
        for number in args.card or cards:
            for index, attack in enumerate(cards[number]['attacks']):
                if not attack['name'] or attack['kind'] == 'POKEMON_POWER' or re.search(LEFT_OUT, attack['text']):
                    continue
                for heads in (True, False):
                    if heads if 'until you get tails' in attack['text'] else not heads and 'lip' not in attack['text']:
                        continue
                    key = number, index, heads, target
                    if name == 'Neutralizing Shield' and not table.all[number].stage:
                        expected = lambda d: d  # it only stops evolved Pokemon
                        still = True
                    elif name == 'Transparency' and not heads:
                        expected, still = lambda d: d, True
                    elif power and table.all[number].label == 'Muk' and target not in ('CLEFAIRY_DOLL', 'MYSTERIOUS_FOSSIL'):
                        expected, still = lambda d: d, True  # it brings the Toxic Gas along
                    elif power and target not in ('CLEFAIRY_DOLL', 'MYSTERIOUS_FOSSIL') and 'unless the Defending Pokémon is Asleep' in attack['text']:
                        expected, still = lambda d: d, True  # and has no Power then
                    elif effects is True and 'move all damage counters from' in attack['text']:
                        expected, still = lambda d: d, True  # Trans Damage: moving counters isn't damage
                    else:
                        expected, still = left, effects
                    if key not in plain:
                        plain[key] = table.attack(number, index, target, {}, {}, power and target not in ('CLEFAIRY_DOLL', 'MYSTERIOUS_FOSSIL'), heads)
                    a, problem = plain[key]
                    b, problem2 = table.attack(number, index, target, mine, theirs, False, heads)
                    if problem == problem2 == 'needs to be Asleep':
                        continue  # new_cards.py does that
                    runs += 1
                    if problem and problem2 and power and re.search('[Cc]hoose 1 of the Def|has a Weakness|if the Defending Pokémon is Asleep|unless the Defending', attack['text']):
                        continue  # there is nothing to use it on
                    problems = [p for p in (problem and 'without: ' + problem, problem2) if p]
                    if not problems:
                        want = min(STURDY, expected(a['damage']))
                        if b['damage'] != want:
                            problems.append('damage is %d, not %d' % (b['damage'], want))
                        for what in TO_TARGET:
                            should = a[what]
                            if still is False or still == 'no condition' and what in ('condition', 'poison'):
                                should = 0
                            if b[what] != should:
                                problems.append('%s is %s, not %s' % (what, b[what], should))
                        if mine and 'Do the damage to the new Defending Pokémon' in attack['text']:
                            a = dict(a, bench=[d and left(d) for d in a['bench']])  # Drag Off
                        if b['bench'] != a['bench'] and b['moved'] == a['moved'] and 'Defending' not in attack['text'].split('Bench')[0][-60:]:
                            problems.append('damage to the Bench is %s, not %s' % (b['bench'], a['bench']))
                        own = a['own']
                        # Stare turns the Power off before it could strike back, as in the original
                        if name == 'Strikes Back' and b['damage'] and expected is left and attack['name'] != 'Stare':
                            own = min(a['own hp'], own + 10)
                        if name == 'PlusPower' and own:  # any Active Pokemon, the text says
                            own = min(a['own hp'], own + 10)
                        if name not in ('Kabuto Armor',) and b['own'] != own and not re.search(r'Remove|half the damage|damage counter', attack['text']):
                            problems.append('damage to itself is %d, not %d' % (b['own'], own))
                        problems += b['wrong']
                    if problems:
                        wrong += 1
                        print('%-20s %3d %-16s %-16s %s: %s' % (name, number, cards[number]['name'], attack['name'], 'heads' if heads else 'tails',
                                                               '; '.join(problems)[:300]), flush=True)
                        if args.verbose:
                            print('   ', attack['kind'], attack['text'], '\n   ', a, '\n   ', b)
        total += runs
        bad += wrong
        print('%-20s %d attacks, %d wrong' % (name, runs, wrong), flush=True)
    print('%d attacks, %d wrong' % (total, bad))
    sys.exit(bad > 0)


if __name__ == '__main__':
    main()
