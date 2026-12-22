"""Read the original's rooms: tiles, attributes, palettes and where one can walk."""

import re
from pathlib import Path

from PIL import Image

# room -> (tilemap, tileset picture, palette)
ROOMS = {
    'mason_laboratory': ('mason_laboratory', 'masonlaboratory', 'MasonLaboratoryPal'),
    'deck_machine_room': ('deck_machine_room', 'masonlaboratory', 'MasonLaboratoryPal'),
    'club_lobby': ('club_lobby', 'clublobby', 'ClubLobbyPal'),
    'fighting_club': ('fighting_club', 'fightingclub', 'FightingClubPal'),
    'rock_club': ('rock_club', 'rockclub', 'RockClubPal'),
    'water_club': ('water_club', 'waterclub', 'WaterClubPal'),
    'lightning_club': ('lightning_club', 'lightningclub', 'LightningClubPal'),
    'grass_club': ('grass_club', 'grassclub', 'GrassClubPal'),
    'psychic_club': ('psychic_club', 'psychicclub', 'PsychicClubPal'),
    'science_club': ('science_club', 'scienceclub', 'ScienceClubPal'),
    'fire_club': ('fire_club', 'fireclub', 'FireClubPal'),
    'challenge_hall': ('challenge_hall', 'challengehall', 'ChallengeHallPal'),
    'pokemon_dome_entrance': ('pokemon_dome_entrance', 'pokemondomeentrance', 'PokemonDomeEntrancePal'),
    'pokemon_dome': ('pokemon_dome', 'pokemondome', 'PokemonDomePal'),
    'hall_of_honor': ('hall_of_honor', 'hallofhonor', 'HallOfHonorPal'),
}
for club in ('fighting', 'rock', 'water', 'lightning', 'grass', 'psychic', 'science', 'fire'):
    ROOMS[club + '_club_entrance'] = (club + '_club_entrance', 'clubentrance', club.title() + 'ClubEntrancePal')
FIRST_TILE = 0x80  # tilesets are loaded there: tile $80 is the first of the picture


class Room:
    def __init__(self, source, name):
        source = Path(source) / 'src'
        tilemap, tileset, palette = ROOMS[name]
        self.name = name
        self.width, self.height = (source / f'data/maps/tiles/dimensions/{tilemap}.dimensions').read_bytes()[:2]
        data = (source / f'data/maps/tiles/cgb/{tilemap}.bin').read_bytes()
        self.tiles, self.attributes = data[::2], data[1::2]
        self.walls = (source / f'data/maps/permissions/{tilemap}.bin').read_bytes()
        picture = Image.open(source / f'gfx/tilesets/{tileset}.png').convert('L').point(lambda v: 3 - v // 85)
        columns = picture.width // 8
        self.picture = [picture.crop((i % columns * 8, i // columns * 8, i % columns * 8 + 8, i // columns * 8 + 8))
                        for i in range(columns * (picture.height // 8))]
        self.palettes = palettes(source, palette)

    def draw(self):
        out = Image.new('RGB', (self.width * 8, self.height * 8))
        for i, (tile, attributes) in enumerate(zip(self.tiles, self.attributes)):
            out.paste(self.tile(tile, attributes, self.palettes), (i % self.width * 8, i // self.width * 8))
        return out

    def tile(self, tile, attributes, colours):
        index = self.index(tile, attributes)
        picture = self.picture[index] if index < len(self.picture) else Image.new('L', (8, 8))
        if attributes & 0x20:
            picture = picture.transpose(Image.FLIP_LEFT_RIGHT)
        if attributes & 0x40:
            picture = picture.transpose(Image.FLIP_TOP_BOTTOM)
        out = Image.new('RGB', (8, 8))
        palette = colours[attributes & 7]
        out.putdata([palette[v] for v in picture.get_flattened_data()])
        return out

    def index(self, tile, attributes):
        # the second bank goes on where the first one ends
        return tile + 0x80 if attributes & 8 and tile < 0x80 else (tile - FIRST_TILE) % 256


def palettes(source, name):
    for path in ('data/palettes1.asm', 'data/palettes2.asm'):
        text = (source / path).read_text()
        match = re.search(r'^%s::\n(.*?)(?=^\w+::)' % name, text + 'X::\n', re.M | re.S)
        if match:
            colours = [tuple(int(v) * 255 // 31 for v in rgb) for rgb in
                       re.findall(r'rgb\s+(\d+),\s*(\d+),\s*(\d+)', match[1])]
            return [colours[i:i + 4] for i in range(0, len(colours), 4)]
    raise KeyError(name)
