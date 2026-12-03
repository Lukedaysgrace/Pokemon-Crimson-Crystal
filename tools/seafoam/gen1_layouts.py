"""Seafoam Islands as Red/Blue drew them (pokered maps/SeafoamIslands*.blk),
read step by step.  One character per 16x16 step:

  #  rock          L  upper ledge floor   B  lower cave floor   ~  water
  S  carved stairs U  ladder up           D  ladder down        H  hole
  X  exit to Route 20                     R  loose rock         N  inscribed rock
"""

F_1F = """
##############################
##############################
###LLLLLLLLLLLLLLLLLLLL#BBBB##
###LLLLLLLLLLLLLLLLLLLL#BDBB##
###LLLLLLLLLLLLLLLLLLLL#BBBB##
###LLLLDLLL##########S##BBBB##
###LLLLLLLL#BBBBBHBBRBBBHBBB##
###LLLLLLLL#BBBBBBBBRBBBBBBB##
###LLLLLLLL#BBBBBBBBRBBBBBBB##
###LLLLLLLL#BBBBBBBBRBBBBBBB##
###LLLLLLLL#BBBBBBBBRBBBBBBB##
######SS####BBBBBBBBRRRRRRRR##
##BBBBBBBBBBBBBBBBBBRBBBBBBB##
##BBBBBBBBBBBBBBBBBBRBBBBBBB##
##BBBBBBBBBBBBBBBBBBRBBBBBBB##
##BBBBBBBBBBBBBBBBBBRBBDBBBB##
####BB####################BB##
####XX####################XX##
"""

F_B1F = """
###########LLLLLLLL###########
###########LLLLLLLL###########
##BBDBBBBB#LLLLLLLL#BBBBBBBB##
##BBBBBBBB#LLLL##S##BBBBBUBB##
##BB#LLLL##LLLL#BBBBRBBBBBBB##
##BB#LLUL##LLLL#BBBBRBBBBBBB##
##BB#LLLL##LLLL#BBHBRBBHBBBB##
##BB#LL####LLDL#BBBBRBBBBBBB##
##BB#LL##LLLLLL#BBBBRBBBBBBB##
##BB#S###LLLLLL#BBBBRRRRRRRR##
##BBBBBB#LLLLLLLLLL#BBBBBBBB##
##BBBBBB#LLLLLLLLLL#BBBBBDBB##
##BBBBBB#LLLLLLLLLL#BBBBBBBB##
##BBBBBB#S#######S##BBBBBBBB##
##BBBBBBBBBBRBBBBBBBRBBBBBBB##
##BBBBBBBBBBRBBBBBBDRBBUBBBB##
##############################
##############################
"""

F_B2F = """
##############################
##############################
##BBBBBBBBBBBBBBBBBBBB#LLLL###
##BBBUBBBBBBBBBBBBBBBB#LLDL###
##BBBBBBBB#LLLL#BBBBBB#LLLL###
##BBBBBBBB#LLLL#BBBBBB###S####
##BBBBBBBB#LLLL#BBBHRRHBBBBB##
##BBBBBBBB#LLUL#BBBBRRBBBBBB##
###LLLLLLLLLLLLLLLLLL#BBBBBB##
###LLLLLLLLLLLLLLLLLL#BBBBBB##
###LLLLLLLLLLLLLLLLLL##LLLL###
######SS#######LLLLLL##LLUL###
##BBBBBBBBBBBB#LLLLLL##LLLL###
##BBBDBBBBBBBB###S#####LLLL###
##BBBBBBBBBBBBBBBBBBBB#LLDL###
##BBBBBBBBBBBBBRBBBUBB########
##############################
##############################
"""

F_B3F = """
#LLLLLLLL#####~~#####LLLLLLLL#
#LLLLLLLL#####~~#####LLLLLLLL#
#LLLLLLLL#~~~~~~~~~~#LLLLLLLL#
#LLLLLLLL#~~~~~~~~~~#LLLLULLL#
#LLLLLLLL##LLLLLL#~~#LLLLDLLL#
#LLLL#SS###LLLLLL#~~##########
#LLLL#BBDB#LLLLLL#~~#LLLLLLLL#
#LLLL#BBBB#LL##S##~~#LLLLLLLL#
#LLLLLLLLLLLL#~~~~~~#LLLLLLLL#
#LLLLLLLLLLLL#~~~~~~###S#LLLL#
#LLLLLLLLLLLL#~~~~~~~~~~#LLLL#
#LLLLLL####LL#~~~~~~~~~~#LLLL#
#LLLLUL#BB#LLLLLLLL#~~#LLLLLL#
########BB#LLLLLLLL#~~#LLLLLL#
BBBBBBBRBB#LLLLLLLL#~~#LLULLL#
BBBBRBBBBB######SS##~~########
BBBHRBHBBRBBBBBBBBRR~~RBBBBBBB
BBBBRBBBBBBBBBBBBBBR~~RBBBBBBB
"""

F_B4F = """
##~~#LLLLLL#~~#LLLLLLLLLLLL###
##~~#LLLLLL#~~#LLLLLLLLNLLL###
##~~#LLLLLL#~~#LLLLLLLLLLLL###
##~~###S####~~#LLLLLLLLLLLL###
##~~~~~~~~~~~~#LLLLLLLLLLUL###
##~~~~~~~~~~~~#LL######S######
##~~~~#LLLLLLLLLL#~~~~~~~~~~##
##~~~~#LLLLULLLLL#~~~~~~~~~~##
##~~~~#LLLLLLLLLL#~~~~~~~~~~##
##~~~~#LLLLLLLL###~~~~~~~~~~##
##~~~~#LLLLLLLL#~~~~~~~~~~~~##
##~~~~#S#####LL#~~~~~~~~~~~~##
##~~~~~~~~~~#LL#~~~~~~~~~~~~##
##~~~~~~~~~~#LL#~~~~~~~~~~~~##
##~~~~#LLLLLLLLLLLL#~~~~~~~~##
##~~~~#LLNLLLLLLLLL#~~~~~~~~##
###L~~#LLLLLLLLLLLL#~~########
####~~##############~~########
"""

LAYOUTS = {'1F': F_1F, 'B1F': F_B1F, 'B2F': F_B2F, 'B3F': F_B3F, 'B4F': F_B4F}


def grid(name):
    rows = LAYOUTS[name].strip('\n').split('\n')
    assert len(rows) == 18 and all(len(r) == 30 for r in rows), name
    return [list(r) for r in rows]
