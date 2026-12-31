#!/usr/bin/env python3
"""Write the website's Cards page and card pictures from the card game's sources.

    python3 tools/export_website_cards.py

Reads tcg/src (cards, texts, pictures and their palettes) and writes docs/cards.html and
docs/assets/cards/. Run it again after changing a card. Needs Pillow.
"""

import html
import re
import struct
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'tcg/src'
DOCS = ROOT / 'docs'
sys.path.insert(0, str(ROOT / 'tools/tcg/test'))
import card_sources  # noqa: E402

NUM_CARDS = 448
TYPES = ['grass', 'fire', 'water', 'lightning', 'fighting', 'psychic', 'colorless']
SYMBOLS = ['fire', 'grass', 'lightning', 'water', 'fighting', 'psychic', 'colorless']  # gfx/fonts/symbols.png, from tile 1
PACKS = ['Premier', 'Legends', 'Lost Isle', 'Assault', 'Flight', 'Rocket', 'Ambition']
RARITIES = {'CIRCLE': ('●', 'Common'), 'DIAMOND': ('◆', 'Uncommon'), 'STAR': ('★', 'Rare'),
            'WHITESTAR': ('☆', 'Rare'), 'PROMOSTAR': ('★', 'Promo')}
STAGES = {'BASIC': 'Basic', 'STAGE1': 'Stage 1', 'STAGE2': 'Stage 2'}
GIFTS = {
    'the Challenge Cup': 'Challenge Cup prize',
    'visitors.asm': {'IMAKUNI_CARD': 'Win against Imakuni?'},
    'TcgHallOfHonor.asm': 'Hall of Honor',
}
NAV = [('pokedex.html', 'Pokédex'), ('moves.html', 'Moves'), ('items.html', 'Items'), ('cards.html', 'Cards'),
       ('encounters.html', 'Encounters'), ('locations.html', 'Locations'), ('changes.html', 'Pokémon Changes'),
       ('updates.html', 'Game Updates'), ('editor/index.html', 'Save Editor')]
esc = html.escape


def read(name):
    return (SOURCE / name).read_text(encoding='utf-8')


def texts():
    out = {}
    for path in sorted((SOURCE / 'text').glob('text*.asm')):
        if path.stem == 'text_offsets':
            continue
        for label, body in re.findall(r'^(\w+)::?[^\n]*\n((?:\t(?:text|line)\w* "[^\n]*\n)+)', path.read_text(encoding='utf-8'), re.M):
            out[label] = [line for line in re.findall(r'\t(?:text|line)\w* "(.*)"', body)]
    return out


def order():
    return re.findall(r'\tdw ([A-Z]\w+)', read('data/card_order.asm').split('CardsInOrder::')[1])[:NUM_CARDS]


def field(body, comment, kind='(?:db|dw|tx)'):
    match = re.search(rf'\t{kind} ([^;\n]*?) ; {re.escape(comment)}$', body, re.M)
    return match and match[1].strip()


def energies(cost):
    parts = [p.strip() for p in cost.split(',')]
    return [] if parts == ['0'] else [t.lower() for t, n in zip(parts[::2], parts[1::2]) for _ in range(int(n))]


def card(body, text):
    """One card's record as a dict."""
    def words(label):
        if not label or label == 'NONE':
            return ''
        joined = ' '.join(line.strip() or '\n' for line in text[label])
        # words split over two lines: two of them are only hyphenated for the line's end
        joined = joined.replace('Poké- mon', 'Pokémon').replace('trans- lucent', 'translucent')
        return re.sub(r' *\n *', '\n', joined).replace('- ', '-')
    out = {'type': field(body, 'type')[5:], 'gfx': re.search(r'\tgfx (\w+)', body)[1],
           'name': words(field(body, 'name', 'tx')), 'rarity': field(body, 'rarity'),
           'pack': field(body, 'sets').split(' | ')[0], 'const': re.search(r'; sets\n\tdw (\w+)', body)[1]}
    if not out['type'].startswith('PKMN'):
        out['text'] = [t for t in (words(field(body, 'description')), words(field(body, 'description (cont)'))) if t]
        return out
    head, *attacks = re.split(r'\n\t; attack \d\n', body)
    attacks[-1], tail = re.split(r'\n\n(?=\tdb [^\n]* ; retreat cost)', attacks[-1])
    before = field(head, 'pre-evo name')
    out |= {'hp': int(field(head, 'hp')), 'stage': STAGES[field(head, 'stage')], 'from': words(before), 'attacks': []}
    for a in attacks:
        name = field(a, 'name')
        if name == 'NONE':
            continue
        category, damage = field(a, 'category').split(' | ')[0], int(field(a, 'damage'))
        sign = {'DAMAGE_PLUS': '+', 'DAMAGE_MINUS': '−', 'DAMAGE_X': '×'}.get(category, '')
        out['attacks'].append({
            'name': words(name), 'cost': energies(field(a, 'energies', 'energy')), 'power': category == 'POKEMON_POWER',
            'damage': f'{damage}{sign}' if damage else '',
            'text': ' '.join(t for t in (words(field(a, 'description')), words(field(a, 'description (cont)'))) if t)})
    feet, inches = map(int, field(tail, 'length').split(','))
    out |= {'retreat': int(field(tail, 'retreat cost')), 'weakness': field(tail, 'weakness'), 'resistance': field(tail, 'resistance'),
            'kind': words(field(tail, 'category')), 'level': int(field(tail, 'level')),
            'size': f'{feet}′{inches:02}″', 'weight': f"{int(field(tail, 'weight').split('*')[0])} lbs.",
            'flavor': words(field(tail, 'description'))}
    return out


def picture(path, target):
    """A card's picture in its colors: 8x6 tiles, with one palette or (second game) three."""
    image = Image.open(path.with_suffix('.png')).convert('L')
    assert image.size == (64, 48), path
    old = path.with_suffix('.pal')
    data = (old if old.exists() else path.with_suffix('.cardpal')).read_bytes()
    count = 1 if len(data) == 8 else 3
    colors = [tuple((v >> shift & 31) * 255 // 31 for shift in (0, 5, 10)) for v in struct.unpack(f'<{count * 4}H', data[:count * 8])]
    tiles = [byte >> shift & 3 for byte in data[24:36] for shift in (0, 2, 4, 6)] if count == 3 else [0] * 48
    out = Image.new('RGB', image.size)
    for y in range(48):
        for x in range(64):
            shade = 3 - round(image.getpixel((x, y)) / 85)
            out.putpixel((x, y), colors[tiles[y // 8 * 8 + x // 8] * 4 + shade])
    out.quantize(12, dither=Image.Dither.NONE).save(target, optimize=True)
    assert set(Image.open(target).convert('RGB').get_flattened_data() if hasattr(Image.Image, 'get_flattened_data')
               else Image.open(target).convert('RGB').getdata()) <= set(colors), path


def symbols(folder):
    """The game's energy symbols, white on nothing."""
    sheet = Image.open(SOURCE / 'gfx/fonts/symbols.png').convert('L')
    for i, name in enumerate(SYMBOLS, 1):
        tile = sheet.crop((i * 8, 0, i * 8 + 8, 8))
        out = Image.new('LA', (8, 8))
        out.putdata([(255, 255 - v) for v in tile.getdata()])
        out.save(folder / f'energy-{name}.png', optimize=True)


def opponents(text):
    """deck -> its owner's name"""
    config = read('data/duel/duel_configurations.asm')
    return {deck: ' '.join(text[name]) for deck, name in re.findall(r'\tdb (\w+)_ID ; deck ID\n[^\n]*\n\ttx (\w+) ;', config)}


def origins(owners):
    """card -> how to get it"""
    everything, packs = card_sources.cards(), card_sources.packs()
    gifts = card_sources.gifts()
    for name in card_sources.cup_prizes(everything):
        gifts.setdefault(name, set()).add('the Challenge Cup')
    out = {}
    for name in everything:
        found = []
        for pack, held in packs.items():
            if pack.endswith('_PACK') and name in card_sources.in_pack(everything, held):
                found.append(pack[12:-5].replace('_', ' ').title().replace('Of', 'of') + ' booster pack')
            elif 'ENERGY' in pack and name in card_sources.in_pack(everything, held):
                found.append('Energy booster pack')
        for gift in sorted(gifts.get(name, ())):
            place = re.sub(r'(?<=[a-z])(?=[A-Z])', ' ', gift.removeprefix('Tcg').split('.asm')[0].removesuffix('Entrance'))
            known = GIFTS.get(gift)
            if isinstance(known, dict):
                known = known.get(name, 'Win against Ronald')
            if known is None and gift.endswith('_DECK'):
                known = f'First win against {owners[gift]}'
            found.append(known or ('Trade at the ' if 'trade' in gift else 'Gift at the ') + place)
        out[name] = list(dict.fromkeys(found))
        assert found, name
    return out


def energy(name):
    return f'<i class="nrg nrg-{name}" role="img" aria-label="{name.title()} Energy" title="{name.title()}"></i>'


def rich(text):
    text = esc(text, quote=False)
    return re.sub(r'&lt;(FIRE|GRASS|LIGHTNING|WATER|FIGHTING|PSYCHIC|COLORLESS)&gt;', lambda m: energy(m[1].lower()), text).replace('\n', '</p><p>')


def article(c, slug, sources):
    kind = c['type']
    pokemon = kind.startswith('PKMN_')
    color = kind[5:].lower() if pokemon else 'trainer' if kind == 'TRAINER' else 'energy'
    symbol, rarity = RARITIES[c['rarity']]
    pack = 'Promotional' if c['pack'] == 'PROMOS_2' else 'Energy' if c['pack'] == 'ENERGY' else c['pack'].replace('_', ' ').title()
    accent = color
    if color == 'energy':
        basic = kind.removeprefix('ENERGY_').lower()
        accent = basic if basic in TYPES else 'colorless'
    level = f'<span>Lv. {c["level"]}</span>' if pokemon else ''
    if pokemon:
        top = c['stage'] + (f' · Evolves from {esc(c["from"])}' if c['from'] else '')
        side = f'<b>{c["hp"]} HP</b>{energy(color)}'
    else:
        top, side = ('Trainer', '') if color == 'trainer' else ('Energy', energy(accent))
    out = [f'<div class="tcg-top"><div><small>{top}</small><h3>{esc(c["name"])}{level and " " + level}</h3></div><div class="tcg-hp">{side}</div></div>',
           f'<img src="assets/cards/{slug}.png" width="64" height="48" loading="lazy" alt="{esc(c["name"])} card picture">']
    if pokemon:
        out.append(f'<p class="tcg-kind">{esc(c["kind"])} Pokémon · {c["size"]} · {c["weight"]}</p><div class="tcg-moves">')
        for a in c['attacks']:
            tag = '<em>Pokémon Power</em>' if a['power'] else f'<span class="tcg-cost">{"".join(map(energy, a["cost"]))}</span>'
            out.append(f'<div class="tcg-move"><h4>{tag}<span>{rich(a["name"])}</span><b>{a["damage"]}</b></h4>'
                       + (f'<p>{rich(a["text"])}</p>' if a['text'] else '') + '</div>')
        relation = lambda v: '—' if v == 'NONE' else energy(v[3:].lower())
        out.append('</div><dl class="tcg-stats">'
                   f'<div><dt>Weakness</dt><dd>{relation(c["weakness"])}</dd></div>'
                   f'<div><dt>Resistance</dt><dd>{relation(c["resistance"])}</dd></div>'
                   f'<div><dt>Retreat cost</dt><dd>{energy("colorless") * c["retreat"] or "—"}</dd></div></dl>'
                   f'<p class="tcg-flavor">{esc(c["flavor"], quote=False)}</p>')
        rules = ' '.join(f'{a["name"]} {a["text"]}' + (' pokémon power' if a['power'] else '') for a in c['attacks'])
        extra = f'{color} {c["stage"]} lv {c["level"]} lv{c["level"]} {c["hp"]} hp {c["from"]} {c["kind"]} {"dark" if c["name"].startswith("Dark ") else ""}'
    else:
        out.append('<div class="tcg-moves"><div class="tcg-move">' + ''.join(f'<p>{rich(t)}</p>' for t in c['text']) + '</div></div>')
        rules, extra = ' '.join(c['text']), color
    out.append(f'<div class="tcg-foot"><span class="tcg-rarity" title="{rarity}">{symbol} {rarity}</span><span>{pack}</span></div>'
               f'<p class="tcg-get"><b>How to get it</b> {esc(", ".join(sources), quote=False)}</p>')
    search = re.sub(r'\s+', ' ', re.sub(r'<(\w+)>', r'\1', f'{c["name"]} {extra} {rules} {pack} {rarity} {" ".join(sources)}')).lower()
    plain = search.replace('é', 'e')
    if plain != search:
        search += ' ' + ' '.join(sorted({w for w in plain.split() if w not in search.split()}))
    return (f'<article class="tcg tcg-{accent}" id="{slug}" data-search="{esc(search)}" data-type="{color}" data-pack="{pack.lower()}"'
            f' data-rarity="{rarity.lower()}">{"".join(out)}</article>')


def main():
    text = texts()
    records = {}
    for name in ('data/cards.asm', 'data/cards_gr.asm'):
        for body in re.findall(r'^\w+Card:\n(\tdb TYPE_.*?)(?=^\w+Card:|\Z)', read(name), re.M | re.S):
            c = card(body.rstrip() + '\n', text)
            records[c['const']] = c
    listed = order()
    assert len(records) == NUM_CARDS and set(listed) == set(records), (len(records), set(listed) ^ set(records))
    files = dict(re.findall(r'^(\w+CardGfx)::\n\tINCBIN "(gfx/cards/[\w/]+)\.card"', read('gfx_fixed.asm'), re.M))
    sources = origins(opponents(text))
    folder = DOCS / 'assets/cards'
    folder.mkdir(parents=True, exist_ok=True)
    symbols(folder)
    # Energy cards last, like the Trainers: this page is mostly for the Pokémon.
    listed.sort(key=lambda name: (records[name]['type'].startswith('ENERGY') + 0))
    out = []
    for name in listed:
        slug = name.lower().replace('_', '-')
        picture(SOURCE / files[records[name]['gfx']], folder / f'{slug}.png')
        out.append(article(records[name], slug, sources[name]))
    option = lambda values: ''.join(f'<option value="{v.lower()}">{v}</option>' for v in values)
    nav = ''.join(f'<a href="{url}">{label}</a>' for url, label in NAV)
    page = ('<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width">'
            '<title>Cards · Crimson Crystal</title><link rel="stylesheet" href="assets/style.css"></head><body><header>'
            f'<a class="brand" href="index.html">◆ Crimson Crystal</a><nav aria-label="Main navigation">{nav}</nav></header><main>'
            '<section class="head"><p class="eyebrow">TRADING CARD GAME</p><h1>Cards</h1>'
            f'<p>All {NUM_CARDS} cards in the card game: their pictures, what they do and how to get them.</p></section>'
            '<div class="toolbar"><input id="cardSearch" type="search" placeholder="Search cards, attacks or effects" aria-label="Search cards">'
            f'<select id="cardType" aria-label="Card type"><option value="">All types</option>{option(t.title() for t in TYPES)}'
            '<option value="trainer">Trainer</option><option value="energy">Energy</option></select>'
            f'<select id="cardPack" aria-label="Booster pack"><option value="">All packs</option>{option(PACKS + ["Energy", "Promotional"])}</select>'
            f'<select id="cardRarity" aria-label="Rarity"><option value="">All rarities</option>{option(["Common", "Uncommon", "Rare", "Promo"])}</select></div>'
            f'<p id="cardCount" class="tcg-count" aria-live="polite">Showing {NUM_CARDS} cards</p><div class="tcg-grid">{"".join(out)}</div>'
            '<p id="cardEmpty" hidden>No cards match that search.</p>'
            '</main><footer>Pokémon Crimson Crystal</footer><script src="assets/app.js"></script></body></html>')
    (DOCS / 'cards.html').write_text(page, encoding='utf-8', newline='\n')
    print(f'Wrote {len(out)} cards')


if __name__ == '__main__':
    main()
