#!/usr/bin/env python3
"""Build the two SAFARI ZONE maps (Route 38 preserve) from the ASCII layouts below.

    python3 tools/safari_zone/build.py            # write maps/*.ablk (+ tileset blocks)
    python3 tools/safari_zone/build.py --preview  # also render .tmpbuild/safari_preview/*.png

Every block is an existing JOHTO tileset block, plus two blocks this script
appends to the JOHTO tileset (built only from tiles already in johto.png):
  $E4  forest tall grass - looks exactly like $03; the engine reads the block
       id to give the forest its own encounter table
  $E5-$E7  Nugget Bridge style bridge (posts copied from the KANTO tileset
       into blank JOHTO slots; the planks are JOHTO's own tile $07)
  $E8/$E9  plain path with an up / down warp edge (the two maps are linked
       by warps, like the Gen 1 SAFARI ZONE areas)

Biome encounter tables are chosen by the block under the player
(see GetSafariZoneArea in engine/overworld/wildmons.asm):
  "  $03 tall grass  -> the map's own table (meadow)
  f  $E4 forest grass-> SafariZoneForestWildMons
  d  $A9 dirt        -> SafariZoneRockyWildMons (encounters on bare ground)
  u/p mud, puddles   -> SafariZoneMarshWildMons (encounters on bare ground)
  x  $97 snow grass  -> SafariZoneIceWildMons
"""
# fmt: off
import os, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))

FOREST_GRASS = 0xE4
BRIDGE = 0xE5

LEGEND = {
    'T': 0x05,  # tree (wall, no headbutt)
    't': 0x61,  # small trees
    '.': 0x01,  # path - never any encounters
    ',': 0x02,  # short grass
    '"': 0x03,  # tall grass (meadow)
    'f': FOREST_GRASS,
    '*': 0x04,  # flowers
    'd': 0xA9,  # dirt (rocky encounters)
    'o': 0xA8,  # boulders
    'u': 0xA7,  # mud (marsh encounters)
    'p': 0xF0,  # puddle on grass (marsh encounters): $D7 in the yellow slot
    'E': 0x0C,  # entrance mat (warp to the lobby)
    'S': 0x93,  # snowy trees
    's': 0x89,  # snow
    'x': 0x97,  # snowy tall grass (ice encounters)
    'i': 0x88,  # ice
    'n': 0xD8,  # snowman
    'b': BRIDGE,
    'G': 0xEA,  # National Park tree (as in the SAFARI ZONE beta)
    'g': 0xEE,  # National Park wild grass (meadow encounters)
    '(': 0xEB,  # fountain, left half
    ')': 0xEC,  # fountain, right half
    '^': 0xED,  # stairs up a cliff (bottom edge of a terrace)
    '=': 0xEF,  # stairs up onto the snow terrace
    '[': 0x98,  # snow terrace rim, left (hop off)
    ']': 0xAB,  # snow terrace rim, right (hop off)
    '_': 0xAF,  # snow terrace rim, bottom (hop off)
    '{': 0x8C,  # snow terrace rim, bottom-left corner
    '}': 0xAC,  # snow terrace rim, bottom-right corner
    'H': 0x2A,  # cliff topped with trees
    '<': 0x2C,  # cliff topped with trees, left end
    '>': 0x2D,  # cliff topped with trees, right end
    'L': 0xE6,  # bridge posts on the left of the planks
    'R': 0xE7,  # bridge posts on the right of the planks
    'U': 0xE8,  # path warp (walk up) -> SAFARI ZONE NORTH
    'D': 0xE9,  # path warp (walk down) -> SAFARI ZONE
    # 'M' (mesa) and 'w' (water) are auto-tiled below
}

# ---------------------------------------------------------------------------
# Layouts are painted onto a block grid, then tree edges are softened with
# the partial-tree blocks (as on Lake of Rage) so the woods look organic.

LEGEND.update({
    'B': 0x7E,  # big blue tree (accent)
    'K': 0x7F,  # big pink tree (accent)
    'h': 0x9B,  # round shrub
    'Z': 0x47,  # sign (on grass, sign tile = bottom-right)
    'z': 0xB9,  # sign (on grass, sign tile = bottom-left)
    'Y': 0x99,  # snowy small trees
})
MESA = dict(tl=0x6A, t=0x70, tr=0x6F, l=0x68, c=0x71, r=0x69, bl=0x6C, b=0x72, br=0x6D)
WATER = dict(tl=0x30, t=0x31, tr=0x32, l=0x34, c=0x35, r=0x36, bl=0x38, b=0x39, br=0x3A)
# quadrant mask (TL, TR, BL, BR) -> block, trees on short grass / on snow
GRASS_TREES = {
    (0, 0, 0, 0): 0x02, (1, 0, 0, 0): 0x3C, (0, 1, 0, 0): 0x3D, (0, 0, 1, 0): 0x3E,
    (0, 0, 0, 1): 0x3F, (1, 1, 0, 0): 0x5D, (0, 0, 1, 1): 0x65, (1, 0, 1, 0): 0x60,
    (0, 1, 0, 1): 0x62, (1, 1, 1, 0): 0x5C, (1, 1, 0, 1): 0x5E, (1, 0, 1, 1): 0x64,
    (0, 1, 1, 1): 0x66, (1, 1, 1, 1): 0x61,
}
SNOW_TREES = {
    (0, 0, 0, 0): 0x89, (1, 1, 1, 1): 0x99, (1, 1, 0, 1): 0x91, (0, 1, 0, 0): 0x92,
    (0, 1, 0, 1): 0xAA, (1, 1, 0, 0): 0xAE, (0, 0, 1, 1): 0xB0,
}


class Canvas:
    def __init__(self, w, h, fill):
        self.w, self.h = w, h
        self.g = [[fill] * w for _ in range(h)]
        self.keep = set()  # cells the edge softener must not touch
        self.mesas = []    # (x, y, w, h, level): raised terraces

    def mesa(self, x, y, w, h, level=1):
        """A raised terrace; cells inside keep ',' for plain plateau floor."""
        self.mesas.append((x, y, w, h, level))
        self.rect(x, y, w, h, ',')

    def level(self, x, y):
        lv = 0
        for mx, my, mw, mh, ml in self.mesas:
            if mx <= x < mx + mw and my <= y < my + mh:
                lv = max(lv, ml)
        return lv

    def snow_terrace(self, x, y, w, h, stairs):
        """Snowfield with a rocky rim you can hop off; stairs at (stairs, y+h-1)."""
        self.rect(x, y, w, 1, 'S')
        self.rect(x, y + 1, w, h - 2, 's')
        self.rect(x, y + 1, 1, h - 2, '[')
        self.rect(x + w - 1, y + 1, 1, h - 2, ']')
        self.rect(x, y + h - 1, w, 1, '_')
        self.pts('{', (x, y + h - 1))
        self.pts('}', (x + w - 1, y + h - 1))
        self.pts('=', (stairs, y + h - 1))

    def rect(self, x, y, w, h, ch):
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                self.g[yy][xx] = ch

    def pts(self, ch, *cells):
        for x, y in cells:
            self.g[y][x] = ch

    def path(self, *pts, ch='.'):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            for xx in range(min(x0, x1), max(x0, x1) + 1):
                for yy in range(min(y0, y1), max(y0, y1) + 1):
                    self.g[yy][xx] = ch

    def blob(self, x, y, rows, ch):
        """Paint an irregular patch: '#' cells of rows, top-left at (x, y)."""
        for dy, row in enumerate(rows):
            for dx, k in enumerate(row):
                if k != ' ' and 0 < x + dx < self.w - 1 and 0 < y + dy < self.h - 1:
                    self.g[y + dy][x + dx] = ch

    def protect(self, *cells):
        self.keep.update(cells)

    def __getitem__(self, xy):
        x, y = xy
        if 0 <= x < self.w and 0 <= y < self.h:
            return self.g[y][x]
        return 'T'


TREEISH = set('th')  # small trees only; big trees keep clean edges


def soften(c, seed):
    """Grow partial trees into short grass / snow next to the woods."""
    out = {}
    for y in range(c.h):
        for x in range(c.w):
            ch = c[x, y]
            if (x, y) in c.keep or ch not in ',s' or c.level(x, y):
                continue
            table, trees = (GRASS_TREES, TREEISH) if ch == ',' else (SNOW_TREES, set('SY'))
            n, s, w, e = (c[x, y - 1] in trees, c[x, y + 1] in trees,
                          c[x - 1, y] in trees, c[x + 1, y] in trees)
            if not (n or s or w or e):
                continue
            r = (x * 7 + y * 13 + seed * 5 + x * y) % 10
            if r < 3:
                continue  # leave some edges straight
            want = [n or w, n or e, s or w, s or e]
            if r < 6:  # thinner: only the side facing the most trees
                if n and not s:
                    want = [1, 1, 0, 0] if (w or e or r % 2) else [1, 0, 0, 0] if r == 3 else [0, 1, 0, 0]
                elif s and not n:
                    want = [0, 0, 1, 1] if (w or e or r % 2) else [0, 0, 1, 0]
                elif w and not e:
                    want = [1, 0, 1, 0]
                elif e and not w:
                    want = [0, 1, 0, 1]
            mask = tuple(int(bool(v)) for v in want)
            if mask in table:
                out[x, y] = table[mask]
    return out


def big_trees(c, seed):
    """Turn the tree masses into National Park trees (as in the beta SAFARI ZONE),
    with the odd pink one."""
    for y in range(c.h):
        for x in range(c.w):
            if c.g[y][x] in 'Tt':
                r = (x * 31 + y * 17 + seed * 7 + (x ^ y) * 3) % 23
                c.g[y][x] = 'K' if r == 0 else 'G'


def build(c, name):
    big_trees(c, len(name))
    soft = soften(c, len(name))
    out = bytearray()
    for y in range(c.h):
        for x in range(c.w):
            ch = c[x, y]
            lv = c.level(x, y)
            if (x, y) in soft:
                out.append(soft[x, y])
            elif lv and (ch == ',' or (mesa_tile(c, x, y, lv) != MESA['c'] and ch != '^')):
                out.append(mesa_tile(c, x, y, lv))
            elif ch == 'w':
                out.append(autotile(c, x, y, WATER, 'wbLR()'))
            else:
                out.append(LEGEND[ch])
    for (x, y), b in OVERRIDES.get(name, {}).items():
        out[y * c.w + x] = b
    return bytes(out)


def mesa_tile(c, x, y, lv):
    s = lambda xx, yy: c.level(xx, yy) >= lv
    top, bot, lef, rig = not s(x, y - 1), not s(x, y + 1), not s(x - 1, y), not s(x + 1, y)
    v = 't' if top else 'b' if bot else ''
    hz = 'l' if lef else 'r' if rig else ''
    return MESA[(v + hz) or 'c']


def autotile(c, x, y, kind, same):
    s = lambda xx, yy: c[xx, yy] in same
    top, bot, lef, rig = not s(x, y - 1), not s(x, y + 1), not s(x - 1, y), not s(x + 1, y)
    v = 't' if top else 'b' if bot else ''
    hz = 'l' if lef else 'r' if rig else ''
    return kind[(v + hz) or 'c']


def safari_zone():
    """28 x 24. ENTRANCE PLAZA (south), FOUNTAIN LAKE with the bridge and a
    marsh (centre), ROCKY HIGHLANDS - two stacked terraces (west), the BIG
    WOODS (east). Each area has one way in."""
    c = Canvas(28, 24, 'T')
    c.rect(1, 1, 26, 22, ',')
    # --- ROCKY HIGHLANDS (west) ---------------------------------------
    c.rect(1, 1, 8, 21, 'd')
    c.mesa(1, 3, 7, 14)
    c.mesa(2, 5, 4, 5, level=2)
    c.blob(2, 11, ['####', '# ###', ' ####', '  ##'], 'd')   # dirt on the lower terrace
    c.blob(3, 6, ['##', '###'], 'd')                        # dirt on the upper terrace
    c.pts('o', (6, 11), (2, 14), (6, 4), (4, 7))
    c.pts('^', (5, 16), (3, 9))
    c.pts('o', (1, 1), (8, 2), (7, 18), (1, 20), (3, 21), (8, 20), (2, 18))
    c.mesa(1, 18, 2, 2)
    c.blob(4, 18, [' ##', '###'], ',')
    c.pts(',', (8, 1), (8, 3))
    # --- FOUNTAIN LAKE ------------------------------------------------
    c.rect(10, 4, 9, 9, 'w')
    c.rect(13, 4, 1, 9, 'b')
    c.rect(12, 5, 1, 7, 'L')
    c.rect(14, 5, 1, 7, 'R')
    c.pts('(', (16, 8)); c.pts(')', (17, 8))
    c.blob(9, 5, ['p', ' ', '"', '"', 'p', ' ', '"'], '"')
    c.pts('p', (9, 5), (9, 9))
    c.blob(19, 4, ['"', '"', 'p', '"', '"', ' ', 'p', '"', '"'], '"')
    c.pts('p', (19, 6), (19, 10))
    # north bank
    c.blob(9, 1, ['""  ', '"""', ' "'], '"')
    c.blob(16, 1, [' "##', '""""', ' '], '"')
    c.pts('p', (11, 3), (16, 3), (18, 3))
    c.pts('*', (10, 3), (17, 2), (15, 1))
    c.pts('K', (19, 1)); c.pts('G', (9, 3))
    c.path((13, 0), (13, 3))
    c.pts('U', (13, 0))
    # marsh between the lake and the plaza
    c.rect(9, 13, 11, 4, ',')
    c.blob(9, 13, ['####', '####', '### ', ' #'], 'u')
    c.pts('p', (10, 13), (11, 14), (16, 13), (18, 14), (17, 16), (12, 15))
    c.blob(15, 13, ['', '  ##', ' ###'], '"')
    c.blob(15, 15, ['  ##', ' ##'], '"')
    c.path((13, 13), (13, 17))
    c.rect(9, 17, 11, 1, 'G')
    c.pts('.', (13, 17))
    c.pts('K', (10, 17), (16, 17), (19, 17))
    # --- ENTRANCE PLAZA -------------------------------------------------
    c.blob(9, 18, ['ggg', 'gggg', 'ggg', 'g'], 'g')
    c.blob(16, 18, [' ggg', 'gggg', ' ggg', '  g'], 'g')
    c.pts('*', (12, 18), (14, 18), (12, 21), (15, 21), (11, 22))
    c.pts('h', (9, 21), (19, 21))
    c.path((13, 23), (13, 18))
    c.path((13, 19), (8, 19), (5, 19), (5, 17))
    c.path((13, 20), (20, 20))
    c.pts('E', (13, 23))
    c.pts('z', (14, 22))
    # --- BIG WOODS (east) -----------------------------------------------
    c.rect(20, 1, 7, 22, 't')
    c.rect(20, 1, 1, 19, 'G')
    c.blob(21, 2, ['####', '#####', '#####', ' ###'], 'f')
    c.blob(21, 8, ['###', '####', '#####', '####'], 'f')
    c.blob(21, 14, [' ####', '#####', '####', ' ##'], 'g')
    c.blob(22, 18, ['####', '###'], 'f')
    c.pts('G', (23, 3), (25, 9), (22, 10), (24, 15), (21, 19))
    c.pts('K', (25, 4), (21, 12), (25, 17))
    c.pts('B', (23, 12))
    c.path((20, 20), (23, 20), (23, 17), (21, 17), (21, 13), (24, 13), (24, 7), (22, 7), (22, 5))
    # signs
    c.pts('Z', (12, 2), (8, 17), (21, 21))
    c.protect((14, 22), (12, 2), (8, 17), (21, 21))
    return c


def safari_zone_north():
    """28 x 22. WILD MEADOW (south), POND (centre), DEEP FOREST (west), the
    FROSTED PEAK - a snow terrace on top of a cliff (north-east) and the
    MOUNTAIN PASS (south-east)."""
    c = Canvas(28, 22, 'T')
    c.rect(1, 1, 26, 20, ',')
    # --- FROSTED PEAK -----------------------------------------------------
    c.rect(16, 1, 11, 11, 'd')
    c.mesa(17, 1, 10, 11)
    c.snow_terrace(19, 2, 7, 7, stairs=22)
    c.blob(20, 3, ['##  #', '##   ', '   ##', '#  ##'], 'x')
    c.rect(21, 4, 2, 2, 'i')
    c.pts('Y', (24, 3), (20, 7))
    c.pts('o', (18, 3), (25, 10), (18, 9))
    c.pts('d', (19, 10), (20, 10), (18, 6), (18, 7), (23, 10))
    c.pts('o', (16, 1), (16, 5))
    # --- DEEP FOREST (west) -------------------------------------------------
    c.rect(1, 1, 8, 20, 't')
    c.rect(9, 1, 1, 13, 'G')
    c.blob(2, 2, ['####', '#####', '####', ' ##'], 'f')
    c.blob(1, 8, [' ###', '######', '#####', ' ###'], 'f')
    c.blob(2, 14, ['####', '#####', ' ####', '  ##'], 'f')
    c.pts('G', (3, 3), (6, 9), (2, 10), (5, 15), (7, 4))
    c.pts('K', (5, 2), (3, 16))
    c.pts('B', (4, 11))
    c.path((9, 13), (7, 13), (7, 11), (4, 11) if False else (5, 11), (5, 6), (3, 6))
    c.path((7, 13), (7, 17), (4, 17))
    # --- POND ------------------------------------------------------------------
    c.rect(10, 2, 6, 5, 'w')
    c.blob(10, 7, ['uu p', ' p'], 'u')
    c.pts('p', (13, 7), (11, 8), (16, 4), (16, 6))
    c.pts('u', (16, 5))
    c.blob(10, 9, ['""""', '"""""', '  ""'], '"')
    c.pts('*', (15, 8), (14, 1), (11, 1))
    c.pts('K', (15, 1)); c.pts('G', (10, 1))
    # --- WILD MEADOW (south) ---------------------------------------------------
    c.rect(10, 13, 6, 1, 'G')
    c.pts('.', (13, 13))
    c.blob(9, 14, ['gggg', 'ggggg', 'gggg', 'ggg', ' g'], 'g')
    c.blob(15, 14, [' ggg', 'gggg', 'ggg', ' gg'], 'g')
    c.pts('*', (12, 19), (14, 19), (12, 15))
    c.pts('h', (10, 19), (16, 19))
    # --- MOUNTAIN PASS (south-east) -------------------------------------------
    c.rect(17, 13, 10, 8, 'd')
    c.rect(17, 12, 10, 1, 'G')
    c.mesa(21, 14, 5, 5)
    c.mesa(22, 15, 3, 2, level=2)
    c.pts('^', (23, 18), (23, 16))
    c.pts('d', (22, 17), (24, 17))
    c.pts('o', (18, 14), (19, 18), (26, 20), (17, 20), (21, 20), (26, 13))
    c.mesa(17, 15, 2, 2)
    # --- paths ------------------------------------------------------------------
    c.path((13, 21), (13, 8), (16, 8), (16, 9))
    c.path((13, 11), (9, 11), (9, 13))
    c.path((16, 9), (19, 9) if False else (16, 9))
    c.path((13, 12), (19, 12), (19, 11))
    c.path((16, 18), (20, 18), (20, 19))
    c.pts('.', (16, 12))
    c.pts('^', (19, 11))
    c.pts('D', (13, 21))
    c.pts('z', (14, 20))
    c.pts('Z', (12, 12), (18, 13), (8, 15))
    c.protect((14, 20), (12, 12), (18, 13), (8, 15))
    return c


# (x, y) -> block overrides applied after auto-tiling
OVERRIDES = {
    'SafariZone': {(10, 12): 0x35, (11, 12): 0x35},  # surf from the marsh
    'SafariZoneNorth': {(15, 4): 0x35, (15, 5): 0x35},  # pond: surf from the mud
}


# Graphics copied into blank JOHTO slots: (tileset png, its tile) -> johto.png tile
COPIED_TILES = {
    ('kanto', 0x2A): 0x82, ('kanto', 0x2B): 0x83,   # Nugget Bridge posts
    ('kanto', 0x3A): 0x84, ('kanto', 0x3B): 0x85,
    # (Nugget Bridge planks: kanto $4B is the same tile as JOHTO's own $07)
    ('kanto', 0xA8): 0x87,                          # cliff stairs
    # fountain spray, animated by AnimateSafariFountain. Bank-1 tile $58, never
    # $7F: bank-0 $7F is the text box space tile and is never loaded from here.
    ('park', 0x5F): 0xD8,
    ('park', 0x80): 0x80, ('park', 0x81): 0x8E,     # fountain
    ('park', 0x90): 0x8F, ('park', 0x91): 0x90,
    ('park', 0x3A): 0x91, ('park', 0x3B): 0x92,     # National Park wild grass
    ('park', 0x4A): 0x93, ('park', 0x4B): 0x99,
    # National Park big tree (park block $06)
    ('park', 0x0C): 0x9A,
    ('park', 0x0D): 0x9D,
    ('park', 0x0E): 0x9E,
    ('park', 0x0F): 0x9F,
    ('park', 0x1C): 0xA6,
    ('park', 0x1D): 0xAC,
    ('park', 0x1E): 0xAE,
    ('park', 0x1F): 0xB5,
    ('park', 0x2C): 0xBB,
    ('park', 0x2D): 0xBC,
    ('park', 0x2E): 0xC3,
    ('park', 0x2F): 0xC8,
    ('park', 0x3C): 0xC9,
    ('park', 0x3D): 0xCA,
    ('park', 0x3E): 0xCB,
    ('park', 0x3F): 0xCC,
}
PAL_GRAY, PAL_RED, PAL_GREEN, PAL_WATER, PAL_YELLOW, PAL_BROWN = 0, 1, 2, 3, 4, 5
W = 0x14  # animated water
SNOW_TOP = [0x6A, 0x6C, 0x6A, 0x6A, 0x6C, 0x6A, 0x6C, 0x6C]  # top half of snow block $89
SAFARI_BLOCKS = [  # (comment, 16 png tiles, 16 palettes, collision)
    ('safari forest grass', None, None, 'TALL_GRASS, TALL_GRASS, TALL_GRASS, TALL_GRASS'),       # $E4
    ('safari bridge planks', [0x07] * 16, [PAL_BROWN] * 16, 'FLOOR, FLOOR, FLOOR, FLOOR'),       # $E5
    ('safari bridge: water | posts', [W, W, 0x82, 0x83, W, W, 0x84, 0x85] * 2,
     [PAL_WATER, PAL_WATER, PAL_GRAY, PAL_GRAY] * 4, 'WATER, WALL, WATER, WALL'),                  # $E6
    ('safari bridge: posts | water', [0x82, 0x83, W, W, 0x84, 0x85, W, W] * 2,
     [PAL_GRAY, PAL_GRAY, PAL_WATER, PAL_WATER] * 4, 'WALL, WATER, WALL, WATER'),                  # $E7
    ('safari path, warp going up', [0x06] * 16, [PAL_GRAY] * 16,
     'WARP_CARPET_UP, WARP_CARPET_UP, FLOOR, FLOOR'),                                              # $E8
    ('safari path, warp going down', [0x06] * 16, [PAL_GRAY] * 16,
     'FLOOR, FLOOR, WARP_CARPET_DOWN, WARP_CARPET_DOWN'),                                          # $E9
    ('safari National Park tree', [0x9A, 0x9D, 0x9E, 0x9F, 0xA6, 0xAC, 0xAE, 0xB5, 0xBB, 0xBC, 0xC3, 0xC8, 0xC9, 0xCA, 0xCB, 0xCC],
     [PAL_GREEN] * 9 + [PAL_BROWN] * 2 + [PAL_GREEN] * 2 + [PAL_BROWN] * 2 + [PAL_GREEN],
     'WALL, WALL, WALL, WALL'),                                                                    # $EA
    ('safari fountain, left', [W, W, W, 0xD8, W, W, 0xD8, 0x80, W, W, 0xD8, 0x8F, W, W, W, 0xD8],
     [PAL_WATER] * 16, 'WATER, WALL, WATER, WALL'),                                                # $EB
    ('safari fountain, right', [0xD8, W, W, W, 0x8E, 0xD8, W, W, 0x90, 0xD8, W, W, 0xD8, W, W, W],
     [PAL_WATER] * 16, 'WALL, WATER, WALL, WATER'),                                                # $EC
    ('safari cliff stairs', [0x3C] * 8 + [0x87] * 8, [PAL_BROWN] * 16, 'FLOOR, FLOOR, FLOOR, FLOOR'),  # $ED
    ('safari wild grass (National Park)', [0x91, 0x92, 0x91, 0x92, 0x93, 0x99, 0x93, 0x99] * 2,
     [PAL_GREEN] * 16, 'LONG_GRASS, LONG_GRASS, LONG_GRASS, LONG_GRASS'),                          # $EE
    ('safari snow stairs', SNOW_TOP + [0x87] * 8, [PAL_WATER] * 8 + [PAL_BROWN] * 8,
     'FLOOR, FLOOR, FLOOR, FLOOR'),                                                                # $EF
    # A copy of the grass puddle $D7 (flips included) with its rim moved from
    # the red slot to the yellow slot, which neither SAFARI ZONE map uses. The
    # SAFARI ZONE needs its red slot for the entrance mat and the pink trees, so
    # ApplyPuddlePalettes (PUDDLES_GRASS_YELLOW) puts the grass colours there.
    ('safari puddle on grass', ('copy', 0xD7, {PAL_RED: PAL_YELLOW}), None,
     'PUDDLE, PUDDLE, PUDDLE, PUDDLE'),                                                            # $F0
]
FIRST_SAFARI_BLOCK = 0xE4


def ensure_tileset_blocks():
    """(Re)write the SAFARI blocks ($E4 onward) at the end of the JOHTO tileset."""
    from PIL import Image
    png_p = os.path.join(ROOT, 'gfx/tilesets/johto.png')
    johto = Image.open(png_p)
    mode = johto.mode
    johto = johto.convert('L')
    srcs = {}
    for (ts, src), dst in COPIED_TILES.items():
        if ts not in srcs:
            srcs[ts] = Image.open(os.path.join(ROOT, 'gfx/tilesets/%s.png' % ts)).convert('L')
        tile = srcs[ts].crop(((src % 16) * 8, (src // 16) * 8, (src % 16) * 8 + 8, (src // 16) * 8 + 8))
        johto.paste(tile, ((dst % 16) * 8, (dst // 16) * 8))
    johto.convert(mode).save(png_p)

    meta_p = os.path.join(ROOT, 'data/tilesets/johto_metatiles.bin')
    attr_p = os.path.join(ROOT, 'data/tilesets/johto_attributes.bin')
    coll_p = os.path.join(ROOT, 'data/tilesets/johto_collision.asm')
    # Blocks after the SAFARI ones (the glassy pond blocks from $F1,
    # engine/tilesets/glassy_pond.asm) are kept as they are.
    end = FIRST_SAFARI_BLOCK + len(SAFARI_BLOCKS)
    old_meta = bytearray(open(meta_p, 'rb').read())
    old_attr = bytearray(open(attr_p, 'rb').read())
    meta = old_meta[:FIRST_SAFARI_BLOCK * 16]
    attr = old_attr[:FIRST_SAFARI_BLOCK * 16]
    meta_tail, attr_tail = old_meta[end * 16:], old_attr[end * 16:]
    assert len(meta) == FIRST_SAFARI_BLOCK * 16
    lines = open(coll_p).read().rstrip('\n').split('\n')
    coll, coll_tail, count = [], [], 0
    for line in lines:
        if line.strip().startswith('tilecoll'):
            count += 1
            if count > end:
                coll_tail.append(line)
            elif count > FIRST_SAFARI_BLOCK:
                continue
            else:
                coll.append(line)
        elif count <= FIRST_SAFARI_BLOCK:
            coll.append(line)
        else:
            coll_tail.append(line)
    for i, (comment, tiles, pals, collision) in enumerate(SAFARI_BLOCKS):
        if tiles is None:  # forest grass: exact copy of tall grass $03
            meta += meta[0x03 * 16:0x04 * 16]
            attr += attr[0x03 * 16:0x04 * 16]
        elif isinstance(tiles, tuple) and tiles[0] == 'copy':  # (copy, block, {old pal: new pal})
            _, src, remap = tiles
            for j in range(16):
                a = attr[src * 16 + j]
                meta.append(meta[src * 16 + j])
                attr.append((a & ~7) | remap.get(a & 7, a & 7))
        else:
            for t, pal in zip(tiles, pals):
                meta.append(t & 0x7F)
                attr.append((0x08 if t >= 0x80 else 0) | pal)
        coll.append('\ttilecoll %s ; %02x (%s)' % (collision, FIRST_SAFARI_BLOCK + i, comment))
    meta += meta_tail
    attr += attr_tail
    coll += coll_tail
    open(meta_p, 'wb').write(meta)
    open(attr_p, 'wb').write(attr)
    open(coll_p, 'w').write('\n'.join(coll) + '\n')


def main():
    ensure_tileset_blocks()
    maps = {'SafariZone': safari_zone(), 'SafariZoneNorth': safari_zone_north()}
    for name, canvas in maps.items():
        data = build(canvas, name)
        open(os.path.join(ROOT, 'maps/%s.ablk' % name), 'wb').write(data)
        assert len(data) == canvas.w * canvas.h
        print(name, '%d x %d' % (canvas.w, canvas.h))
    if '--preview' in sys.argv:
        sys.path.insert(0, os.path.dirname(__file__))
        from preview import render_map
        outdir = os.path.join(ROOT, '.tmpbuild/safari_preview')
        os.makedirs(outdir, exist_ok=True)
        for name in maps:
            render_map('johto', os.path.join(ROOT, 'maps/%s.ablk' % name), maps[name].w,
                       os.path.join(outdir, name + '.png'), grid=True)


if __name__ == '__main__':
    main()
