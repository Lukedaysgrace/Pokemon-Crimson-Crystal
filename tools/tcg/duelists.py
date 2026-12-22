#!/usr/bin/env python3
"""Write the card clubs' map scripts, with the original's characters and dialogue.

    duelists.py POKETCG_FOLDER

Makes maps/Tcg<...>Club.asm for the eight clubs, and from the same table and
MORE_CHARACTERS: data/tcg/characters.asm (who looks like what on which map),
data/tcg/character_gfx.asm and data/tcg/cup_opponents.asm. The entrances, the
laboratory, the Challenge Hall and the Dome are written by hand.

If one of the clubs' scripts has been changed by hand, use --characters: that leaves
the maps alone.
"""

import argparse
import re
from pathlib import Path

from clubs import CLUBS, constant, direction, warps_of
from rooms import Room

ROOT = Path(__file__).resolve().parents[2]
WIDTH = 18

# Sprite IDs borrowed in the clubs' map group, in the order a map uses them. What
# they look like there is up to data/tcg/characters.asm.
IDS = ['SPRITE_COOLTRAINER_M', 'SPRITE_COOLTRAINER_F', 'SPRITE_YOUNGSTER', 'SPRITE_LASS', 'SPRITE_SUPER_NERD',
       'SPRITE_TEACHER', 'SPRITE_POKEFAN_M', 'SPRITE_GENTLEMAN']

# TCG's colour for a character -> the closest overworld palette here
PALETTES = {'BLUE': 'BLUE', 'INDIGO': 'BLUE', 'PINK': 'PINK', 'PURPLE': 'PINK', 'RED': 'RED', 'YELLOW': 'BROWN',
            'GREEN': 'GREEN', 'WHITE': 'ROCK'}  # LoadCardClubObjectPalette


class Duelist:
    """Text labels of the original, in the order they are said: asking, declined,
    accepted, won, after the packs, lost, asking again once beaten, and for a Club
    Master while the members have not been beaten."""

    def __init__(self, name, deck, ask, no, yes, won, after, lost, again=None, locked=None, at=None, facing=None):
        self.name, self.deck = name, deck
        self.texts = {'Ask': ask, 'No': no, 'Yes': yes, 'Won': won, 'After': after, 'Lost': lost}
        if again:
            self.texts['Again'] = again
        if locked:
            self.texts['Locked'] = locked
        self.at, self.facing = at, facing


T = 'Text'
MEMBERS = {
    'rock': [
        Duelist('Matthew', 'HARD_POKEMON', ['Text0781', 'Text0784'], ['Text0785'], ['Text0786'], ['Text0787'],
                ['Text0789'], ['Text078b'], ['Text0783'], at=(9, 8), facing='LEFT'),
        Duelist('Ryan', 'EXCAVATION', ['Text0795', 'Text0796'], ['Text0797'], ['Text0798'], ['Text0799'],
                ['Text079a'], ['Text079b']),
        Duelist('Andrew', 'BLISTERING_POKEMON', ['Text079c', 'Text079d'], ['Text079e'], ['Text079f'], ['Text07a0'],
                ['Text07a1'], ['Text07a2']),
        Duelist('Gene', 'ROCK_CRUSHER', ['Text07a3', 'Text07a4'], ['Text07a5'], ['Text07a6'], ['Text07a7'],
                ['Text07a9'], ['Text07b0'], ['Text07ab', 'Text07a4'])],
    'grass': [
        Duelist('Brittany', 'ETCETERA', ['Text06e0', 'Text06e2'], ['Text06e3'], ['Text06e4'], ['Text06e5'],
                ['Text06e6'], ['Text06e9'], ['Text06e1', 'Text06e2'], at=(8, 11), facing='LEFT'),
        Duelist('Kristin', 'FLOWER_GARDEN', ['Text0705', 'Text0706'], ['Text0707'], ['Text0708'], ['Text0709'],
                ['Text070a'], ['Text070c']),
        Duelist('Heather', 'KALEIDOSCOPE', ['Text070e', 'Text070f'], ['Text0710'], ['Text0711'], ['Text0712'],
                ['Text0714'], ['Text0716']),
        Duelist('Nikki', 'FLOWER_POWER', ['Text0718', 'Text071a'], ['Text071b'], ['Text071d'], ['Text071f'],
                ['Text0721'], ['Text0722'], ['Text0719', 'Text071a'])],
    'lightning': [
        Duelist('Jennifer', 'PIKACHU', ['Text061b', 'Text061c'], ['Text061d'], ['Text061e'], ['Text061f'],
                ['Text0620'], ['Text0621']),
        Duelist('Nicholas', 'BOOM_BOOM_SELFDESTRUCT', ['Text0622', 'Text0623'], ['Text0624'], ['Text0625'],
                ['Text0626'], ['Text0627'], ['Text0628']),
        Duelist('Brandon', 'POWER_GENERATOR', ['Text062b', 'Text062c'], ['Text062d'], ['Text062e'], ['Text062f'],
                ['Text0630'], ['Text0631']),
        Duelist('Isaac', 'ZAPPING_SELFDESTRUCT', ['Text0633', 'Text0635'], ['Text0636'], ['Text0637'], ['Text0638'],
                ['Text063a'], ['Text063b'], ['Text0634', 'Text0635'], ['Text0632'])],
    'psychic': [
        Duelist('Robert', 'GHOST', ['Text0654', 'Text0655'], ['Text0656'], ['Text0657'], ['Text0658'],
                ['Text0659'], ['Text065a'], at=(9, 10), facing='LEFT'),
        Duelist('Daniel', 'NAP_TIME', ['Text066c', 'Text066d'], ['Text066e'], ['Text066f'], ['Text0670'],
                ['Text0671'], ['Text0672']),
        Duelist('Stephanie', 'STRANGE_POWER', ['Text0673', 'Text0675'], ['Text0676'], ['Text0677'], ['Text0678'],
                ['Text0679'], ['Text067a']),
        Duelist('Murray', 'STRANGE_PSYSHOCK', ['Text067d', 'Text067f'], ['Text0680'], ['Text0681'], ['Text0682'],
                ['Text0684'], ['Text0685'], ['Text067e', 'Text067f'], ['Text067b'])],
    'water': [
        Duelist('Sara', 'WATERFRONT_POKEMON', ['SaraWantsToDuelText', 'SaraWouldYouLikeToDuelText'],
                ['SaraDeclinedDuelText'], ['SaraStartDuelText'], ['SaraPlayerWon1Text'], ['SaraPlayerWon2Text'],
                ['SaraPlayerLostText']),
        Duelist('Amanda', 'LONELY_FRIENDS', ['AmandaWantsToDuelText', 'AmandaWouldYouLikeToDuelText'],
                ['AmandaDeclinedDuelText'], ['AmandaDuelStartText'], ['AmandaPlayerWon1Text'],
                ['AmandaPlayerWon2Text'], ['AmandaPlayerLostText']),
        Duelist('Joshua', 'SOUND_OF_THE_WAVES', ['JoshuaWantsToDuelRepeatText', 'JoshuaWouldYouLikeToDuelText'],
                ['JoshuaDeclinedDuelRepeatText'], ['JoshuaDuelStartText'], ['JoshuaPlayerWonInitial1Text'],
                ['JoshuaPlayerWonRepeat2Text'], ['JoshuaPlayerLostRepeatText']),
        Duelist('Amy', 'GO_GO_RAIN_DANCE', ['AmyWantsToDuelInitialText', 'AmyWouldYouLikeToDuelText'],
                ['AmyDeclinedDuelInitialText'], ['AmyDuelStartInitialText'], ['AmyPlayerWon1Text'],
                ['AmyPlayerWon2Text'], ['AmyPlayerLostText'],
                ['AmyWantsToDuelRepeatText', 'AmyWouldYouLikeToDuelText'], at=(10, 3), facing='DOWN')],
    'fighting': [
        Duelist('Chris', 'MUSCLES_FOR_BRAINS', ['Text077b'], ['Text077c'], ['Text077d'],
                ['ChrisFightingClubPlayerWon1Text'], ['ChrisFightingClubPlayerWon2Text'],
                ['ChrisFightingClubPlayerLostText']),
        Duelist('Michael', 'HEATED_BATTLE', ['Text06d9', 'Text06da'], ['MichaelFightingClubDeclinedDuelText'],
                ['MichaelFightingClubDuelStartText'], ['MichaelFightingClubPlayerWon1Text'],
                ['MichaelFightingClubPlayerWon2Text'], ['MichaelFightingClubPlayerLostText'],
                ['MichaelFightingClubWantsToDuelText', 'MichaelFightingClubWouldYouLikeToDuelText']),
        Duelist('Jessica', 'LOVE_TO_BATTLE', ['Text068d', 'Text068f'], ['Text0690'], ['Text0691'],
                ['JessicaFightingClubPlayerWon1Text'], ['JessicaFightingClubPlayerWon2Text'],
                ['JessicaFightingClubPlayerLostText']),
        Duelist('Mitch', 'FIRST_STRIKE', ['MitchWouldLikeToDuelInitialText', 'MitchWouldYouLikeToDuelText'],
                ['MitchDeclinedInitialText'], ['MitchDuelStartInitialText'], ['MitchPlayerWonInitial1Text'],
                ['MitchPlayerWonInitial3Text'], ['MitchPlayerLostRepeatText'],
                ['MitchWouldLikeToDuelRepeatText', 'MitchWouldYouLikeToDuelText'], ['Mitch3PupilsRemainingText'])],
    'science': [
        Duelist('Joseph', 'FLYIN_POKEMON', ['Text0774', 'Text076d'], ['Text076e'], ['Text0775'], ['Text0776'],
                ['Text0777'], ['Text0778'], at=(5, 5), facing='LEFT'),
        Duelist('David', 'LOVELY_NIDORAN', ['Text074f', 'Text0751'], ['Text0752'], ['Text0753'], ['Text0754'],
                ['Text0755'], ['Text0756']),
        Duelist('Erik', 'POISON', ['Text0757', 'Text0758'], ['Text0759'], ['Text075a'], ['Text075b'],
                ['Text075c'], ['Text075d']),
        Duelist('Rick', 'WONDERS_OF_SCIENCE', ['Text075e', 'Text075f'], ['Text0760'], ['Text0761'], ['Text0762'],
                ['Text076a'], ['Text0765'], ['Text0766'])],
    'fire': [
        Duelist('John', 'ANGER', ['Text06a5', 'Text06a6'], ['Text06a7'], ['Text06a8'], ['Text06a9'], ['Text06aa'],
                ['Text06ab']),
        Duelist('Adam', 'FLAMETHROWER', ['Text06ac', 'Text06ad'], ['Text06ae'], ['Text06af'], ['Text06b0'],
                ['Text06b1'], ['Text06b2']),
        Duelist('Jonathan', 'RESHUFFLE', ['Text06b3', 'Text06b4'], ['Text06b5'], ['Text06b6'], ['Text06b7'],
                ['Text06b8'], ['Text06b9']),
        Duelist('Ken', 'FIRE_CHARGE', ['Text06bd', 'Text06be'], ['Text06bf'], ['Text06c0'], ['Text06c1'],
                ['Text06c3'], ['Text06c4'], ['Text06c6', 'Text06be'])],
}
LOCKED = {  # for the Masters who had no line for it
    'Gene': "Rock doesn't move for just anybody! Show me you can beat the members of my club first.",
    'Nikki': "Oh, hello! Please duel the members of my club first. I'll be waiting among the flowers.",
    'Amy': "Zzz… Beat everybody by the pool, then wake me up…",
    'Rick': "Science goes step by step. First test your deck against the members of my club.",
    'Ken': "I only duel people who are fired up! Beat the members of my club, then come back!",
}
def original_texts(source):
    out, name = {}, None
    for path in sorted((source / 'src/text').glob('text*.asm')):
        for line in path.read_text().splitlines():
            match = re.match(r'(\w+):', line)
            if match:
                name = match[1]
                out[name] = []
            match = re.match(r'\t(?:text|line)\s+"(.*)"', line)
            if match and name:
                out[name].append(match[1])
    return {name: ' '.join(lines) for name, lines in out.items()}


def tidy(text):
    text = text.replace('<RAMNAME>', '<PLAYER>').replace('Pokémon', '#MON')
    text = re.sub(r'\.\.\.+', '…', text).replace('…', '… ').replace(' ,', ',')
    text = re.sub(r'\s+', ' ', text).replace('… …', '…').strip()
    text = re.sub(r'… ([!?.,\'”])', r'…\1', text)
    return text.replace('Duel', 'duel').replace('a match', 'a match')


def length(word):
    return len(word.replace('<PLAYER>', 'xxxxxxx').replace('#MON', 'POKeMON'))


def text_block(label, paragraphs):
    """Text for Crimson's box: 18 characters, two lines at a time."""
    out, first = [label + ':'], True
    for paragraph in paragraphs:
        lines, line = [], ''
        for word in tidy(paragraph).split():
            if line and length(line) + 1 + length(word) > WIDTH:
                lines.append(line)
                line = word
            else:
                line = (line + ' ' + word).strip()
            assert length(word) <= WIDTH, word
        lines.append(line)
        in_box = 0
        for line in lines:
            line = line.replace('"', '')
            if first:
                command, first, in_box = 'text', False, 1
            elif in_box == 0:
                command, in_box = 'para', 1
            elif in_box == 1:
                command, in_box = 'line', 2
            elif re.search(r'[.!?…]$', previous):
                command, in_box = 'para', 1
            else:
                command = 'cont'
            if command == 'para':
                out.append('')
            out.append('\t%s "%s"' % (command, line))
            previous = line
    out.append('\tdone')
    return '\n'.join(out) + '\n'


def npc_headers(source):
    """name -> (sheet, colour) from the original's NPC data."""
    text = (source / 'src/data/npcs.asm').read_text()
    return {'AMY': ('amy', 'BLUE')} | {name: (sheet.lower(), colour) for name, sheet, colour in re.findall(
        r'db NPC_(\w+)\n\tdb SPRITE_OW_(\w+)\n\tdb \w+\n\tdb SPRITE_ANIM_(\w+?)_NPC_UP', text)}


def positions(source, room):
    text = (source / 'src/data/npc_map_data.asm').read_text()
    match = re.search(r'^%sNPCS:\n(.*?)db \$00\n' % room, text, re.M | re.S)
    turn = {'NORTH': 'UP', 'SOUTH': 'DOWN', 'WEST': 'LEFT', 'EAST': 'RIGHT'}
    return {name: (int(x, 16) // 2, int(y, 16) // 2, turn[facing]) for name, x, y, facing in
            re.findall(r'db NPC_(\w+), \$(\w+), \$(\w+), (\w+)', match[1])}


def club_map(source, club, texts, characters, opponents, write):
    name = 'Tcg%sClub' % club.title()
    room = Room(source, club + '_club')
    across = room.width // 2
    where, looks = positions(source, club.title() + 'Club'), npc_headers(source)
    warps = warps_of(source, club.title() + 'Club')
    members = MEMBERS[club]
    master = members[-1]
    out = ['; The %s Club. Made by tools/tcg/duelists.py from the original game.' % club.title(), '',
           '\tobject_const_def']
    out += ['\tconst %s_%s' % (name.upper(), m.name.upper()) for m in members]
    out += ['', name + '_MapScripts:', '\tdb 0 ; scene scripts', '', '\tdb 0 ; callbacks', '']
    for m in members:
        prefix = 'Tcg' + m.name
        if m is master:
            out += [prefix + 'Script:', '\tcard_club_master %s, TCG_%s_DECK, %s' % (
                prefix, m.deck, ', '.join('TCG_%s_DECK' % n.deck for n in members[:-1])), '']
        else:
            out += [prefix + 'Script:', '\tcard_duelist %s, TCG_%s_DECK' % (prefix, m.deck), '']
    for m in members:
        said = dict(m.texts)
        said.setdefault('Again', said['Ask'])
        for slot, labels in said.items():
            out.append(text_block('Tcg%s%sText' % (m.name, slot), [texts[label] for label in labels]))
        if m is master:
            if 'Locked' not in said:
                out.append(text_block('Tcg%sLockedText' % m.name, [LOCKED[m.name]]))
            out.append(text_block('Tcg%sMedalText' % m.name, ['<PLAYER> received the %s MEDAL!' % club.upper()]))
    out += [name + '_MapEvents:', '\tdb 0, 0 ; filler', '', '\tdb %d ; warp events' % len(warps)]
    for i, (x, y, *_) in enumerate(warps):
        out.append('\twarp_event %2d, %2d, %s, %d' % (x, y, constant(name + 'Entrance'), 3 + i))
    out += ['', '\tdb 0 ; coord events', '', '\tdb 0 ; bg events', '', '\tdb %d ; object events' % len(members)]
    taken = set()
    for i, m in enumerate(members):
        key = next(k for k in looks if re.fullmatch(m.name.upper() + r'\d?', k))
        sheet, colour = looks[key]
        if m.at:
            x, y, facing = *m.at, m.facing
        else:
            x, y, facing = where[key]
        assert not room.walls[y * across + x] and (x, y) not in taken, (m.name, x, y)
        taken.add((x, y))
        characters.append((name, IDS[i], sheet))
        opponents[m.deck] = m.name, sheet, PALETTES[colour]
        out.append('\tobject_event %2d, %2d, %s, SPRITEMOVEDATA_STANDING_%s, 0, 0, -1, -1, PAL_NPC_%s, '
                   'OBJECTTYPE_SCRIPT, 0, Tcg%sScript, -1' % (x, y, IDS[i], facing, PALETTES[colour], m.name))
    if write:
        (ROOT / f'maps/{name}.asm').write_text('\n'.join(out) + '\n')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('source', type=Path)
    ap.add_argument('--characters', action='store_true', help='leave the maps as they are')
    args = ap.parse_args()
    texts, characters, opponents = original_texts(args.source), [], {}
    for club in CLUBS:
        club_map(args.source, club, texts, characters, opponents, not args.characters)
    opponents['INVINCIBLE_RONALD'] = 'Ronald', 'ronald', 'BLUE'
    write_characters(characters + MORE_CHARACTERS)
    write_cup_opponents(opponents)


def write_cup_opponents(opponents):
    """In the order of the decks, from the first club member's."""
    text = (ROOT / 'constants/tcg_constants.asm').read_text()
    decks = re.findall(r'\tconst TCG_(\w+)_DECK\b', text)
    decks = decks[decks.index('MUSCLES_FOR_BRAINS'):decks.index('IMAKUNI')] + ['INVINCIBLE_RONALD']
    out = ['; The opponents in the Challenge Cup: character, palette and name.',
           '; Made by tools/tcg/duelists.py, in the order of the TCG_*_DECK constants.', 'CupOpponents:']
    for deck in decks:
        name, sheet, palette = opponents[deck]
        if deck == 'INVINCIBLE_RONALD':
            out += ['\tassert @ - CupOpponents == NUM_CLUB_MEMBERS * (CUP_NAME_LENGTH + 2)', '.Ronald:']
        out.append('\tdb Tcg%s_CHARACTER, PAL_NPC_%s, "%s" ; %s' % (
            SHEETS.get(sheet, sheet).title(), palette, name.upper().ljust(10, '@'), deck))
    (ROOT / 'data/tcg/cup_opponents.asm').write_text('\n'.join(out) + '\n')


# characters on the maps written by hand: map, sprite ID there, sheet
MORE_CHARACTERS = [
    ('TcgMasonLaboratory', 'SPRITE_GRAMPS', 'drmason'),
    ('TcgMasonLaboratory', 'SPRITE_SCIENTIST', 'tech'),
    ('TcgDeckMachineRoom', 'SPRITE_SCIENTIST', 'tech'),
    ('TcgChallengeHall', 'SPRITE_TEACHER', 'gal'),
    ('TcgChallengeHall', 'SPRITE_POKEFAN_M', 'man'),
    ('TcgChallengeHall', 'SPRITE_COOLTRAINER_M', 'CUP_OPPONENT'),
    ('TcgPokemonDome', 'SPRITE_COOLTRAINER_F', 'courtney'),
    ('TcgPokemonDome', 'SPRITE_YOUNGSTER', 'steve'),
    ('TcgPokemonDome', 'SPRITE_SUPER_NERD', 'jack'),
    ('TcgPokemonDome', 'SPRITE_GENTLEMAN', 'rod'),
    ('TcgPokemonDome', 'SPRITE_COOLTRAINER_M', 'ronald'),
] + [row for club, visitor in (
    ('Rock', 'ishihara'), ('Grass', 'lass2'), ('Lightning', 'chap'), ('Psychic', 'pappy'), ('Water', 'gal'),
    ('Fighting', 'man'), ('Science', 'specs'), ('Fire', 'boy')) for row in (
        (f'Tcg{club}ClubEntrance', 'SPRITE_CLERK', 'clerk'),
        (f'Tcg{club}ClubEntrance', 'SPRITE_SUPER_NERD', visitor),
        (f'Tcg{club}ClubEntrance', 'SPRITE_COOLTRAINER_M', 'ronald'),
        (f'Tcg{club}ClubEntrance', 'SPRITE_ROCKER', 'imakuni'))]
SHEETS = {'boy': 'youngster', 'drmason': 'doctormason'}


def write_characters(characters):
    label = lambda sheet: 'Tcg' + SHEETS.get(sheet, sheet).title()
    sheets = sorted({label(sheet) for *_, sheet in characters if sheet != 'CUP_OPPONENT'})
    out = ["; Who looks like whom in the card clubs. Sprite IDs are all in use, so inside the",
           "; clubs' map group some of them show TCG's characters (GetCardClubSprite in",
           "; engine/tcg/characters.asm). What is not listed looks as usual.",
           '; Made by tools/tcg/duelists.py.', '', '\tconst_def']
    out += ['\tconst %s_CHARACTER' % sheet for sheet in sheets]
    out += ['\tconst CUP_OPPONENT_CHARACTER ; whoever PickCupOpponent picked', '', 'CardClubCharacters:']
    out += ['\tcard_character %s, %s, %s' % (constant(name), sprite, sheet if sheet == 'CUP_OPPONENT' else label(sheet))
            for name, sprite, sheet in characters]
    out += ['\tdb -1']
    (ROOT / 'data/tcg/characters.asm').write_text('\n'.join(out) + '\n')
    out = ['; Made by tools/tcg/duelists.py. The pictures are from tools/tcg/characters.py.', '',
           'SECTION "Card Club Characters", ROMX', '',
           "; 12 tiles standing and 12 walking each, in the order of the *_CHARACTER constants",
           'CardClubCharacterGFX::']
    out += ['\tINCBIN "gfx/tcg/characters/%s.2bpp"' % sheet[3:].lower() for sheet in sheets]
    (ROOT / 'data/tcg/character_gfx.asm').write_text('\n'.join(out) + '\n')


if __name__ == '__main__':
    main()
