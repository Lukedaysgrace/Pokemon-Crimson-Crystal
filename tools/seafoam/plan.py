"""Where everything goes on each Seafoam floor (step coordinates).

warps:    (x, y, destination floor or map, destination warp number) in
          map-event order.  The Red/Blue warps come first, then the holes and
          the spots where a falling player lands.
boulders: Strength boulders (see maps/SeafoamIslands*.asm for which appear when).
items:    (x, y, item) - the Polished Crystal Seafoam items.
currents: {(x, y): direction} water that sweeps a surfer along until the
          boulders from the floor above dam it.
"""


def fill(cells, direction):
    return {c: direction for c in cells}


def rect(x0, x1, y0, y1):
    return [(x, y) for y in range(y0, y1 + 1) for x in range(x0, x1 + 1)]


B3F_CURRENTS = {}
B3F_CURRENTS.update(fill(rect(14, 15, 0, 1), 'DOWN'))     # inlet at the top
B3F_CURRENTS.update(fill(rect(10, 17, 2, 3), 'RIGHT'))
B3F_CURRENTS.update(fill(rect(18, 19, 2, 9), 'DOWN'))     # the boulders land at 18-19,6
B3F_CURRENTS.update(fill(rect(14, 17, 8, 9), 'DOWN'))     # below the stairs at 15,7
B3F_CURRENTS.update(fill(rect(14, 19, 10, 11), 'RIGHT'))
B3F_CURRENTS.update(fill(rect(22, 23, 10, 11), 'LEFT'))   # keeps surfers off the stairs at 23,9
B3F_CURRENTS.update(fill(rect(20, 21, 10, 16), 'DOWN'))   # down the falls to B4F (row 17 drops you)
# Water you surf onto from stairs stays still: the game reads a current there
# as a waterfall and won't let you surf onto it.
del B3F_CURRENTS[(15, 8)]

# The west channel loops a surfer back round to the stairs at 7,11, so the
# steps up to ARTICUNO (7,3) can't be reached until the boulders dam it.
B4F_CURRENTS = {}
B4F_CURRENTS.update(fill(rect(2, 3, 0, 3) + rect(12, 13, 0, 3), 'DOWN'))
B4F_CURRENTS.update(fill(rect(6, 13, 4, 5), 'LEFT'))
B4F_CURRENTS.update(fill(rect(2, 5, 4, 11), 'DOWN'))
B4F_CURRENTS.update(fill(rect(2, 5, 12, 13), 'RIGHT'))

FLOORS = {
    '1F': {
        'warps': [
            (4, 17, 'ROUTE_20', 1), (5, 17, 'ROUTE_20', 1),
            (26, 17, 'ROUTE_20', 2), (27, 17, 'ROUTE_20', 2),
            (7, 5, 'B1F', 2), (25, 3, 'B1F', 7), (23, 15, 'B1F', 5),
            (17, 6, 'B1F', 8), (24, 6, 'B1F', 9),                     # holes
        ],
        'boulders': [(18, 10), (26, 7)],
        'hidden': [(13, 13, 'ESCAPE_ROPE')],
    },
    'B1F': {
        'warps': [
            (4, 2, 'B2F', 1), (7, 5, '1F', 5), (13, 7, 'B2F', 3), (19, 15, 'B2F', 4),
            (23, 15, '1F', 7), (25, 11, 'B2F', 6), (25, 3, '1F', 6),
            (17, 7, '1F', 8), (24, 7, '1F', 9),                       # landings
            (18, 6, 'B2F', 8), (23, 6, 'B2F', 9),                     # holes
        ],
        'boulders': [(17, 6), (22, 6)],
        'items': [(12, 1, 'LIGHT_CLAY'), (27, 14, 'ICE_HEAL')],
        'hidden': [(6, 13, 'ICE_HEAL')],
    },
    'B2F': {
        'warps': [
            (5, 3, 'B1F', 1), (5, 13, 'B3F', 1), (13, 7, 'B1F', 3), (19, 15, 'B1F', 4),
            (25, 3, 'B3F', 4), (25, 11, 'B1F', 6), (25, 14, 'B3F', 5),
            (18, 7, 'B1F', 10), (23, 7, 'B1F', 11),                   # landings
            (19, 6, 'B3F', 6), (22, 6, 'B3F', 7),                     # holes
        ],
        'boulders': [(18, 6), (23, 6)],
        'items': [(23, 12, 'WATER_STONE')],
        'hidden': [(7, 9, 'PEARL'), (24, 9, 'PEARL')],
    },
    'B3F': {
        'warps': [
            (5, 12, 'B2F', 2), (8, 6, 'B4F', 1), (25, 4, 'B4F', 2), (25, 3, 'B2F', 5),
            (25, 14, 'B2F', 7),
            (16, 6, 'B2F', 10), (22, 6, 'B2F', 11),                   # landings
            (3, 16, 'B4F', 3), (6, 16, 'B4F', 3),                     # holes
        ],
        'boulders': [(5, 14), (3, 15), (8, 14), (9, 14)],
        'dam': [(18, 6), (19, 6)],
        'items': [(2, 1, 'REVIVE'), (27, 7, 'BIG_PEARL')],
        'hidden': [(26, 12, 'MAX_REVIVE'), (7, 6, 'RARE_CANDY')],
        'currents': B3F_CURRENTS,
        # surfing over the falls drops the player to B4F
        'coord_warps': {(20, 17): ('B4F', 20, 16), (21, 17): ('B4F', 21, 16)},
    },
    'B4F': {
        'warps': [
            (11, 7, 'B3F', 2), (25, 4, 'B3F', 3),
            (3, 16, 'B3F', 8),                                        # landing
        ],
        'dam': [(4, 15), (5, 15)],
        'items': [(10, 0, 'NEVERMELTICE'), (26, 0, 'ULTRA_BALL')],
        'objects': [(6, 1, 'ARTICUNO')],
        'articuno': (6, 1),
        'currents': B4F_CURRENTS,
    },
}
