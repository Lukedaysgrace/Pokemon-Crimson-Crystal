#!/usr/bin/env python3
"""Keep Pokemon whose send-out animation can't play in doubles out of doubles teams.

In a double battle a foe's front-pic animation (the still pic plus every extra
frame tile) has to fit in VRAM bank 1 tiles $00-$7f, since the rest of that
bank holds the HP boxes and the right-hand pics (see GetAnimatedFrontpicBank1
in engine/gfx/load_pics.asm). A Pokemon that needs more than DB_ANIM_TILE_LIMIT
tiles is sent out with only its cry, so no doubles opponent may use one.

Checked: every party of a class in DoubleBattleClasses, every trainer in
DoubleBattleTrainers, both trainers of every TagBattlePairs entry and script
tagbattle, and their open-progression parties. Run by the ROM build;
exits 1 and lists the offenders if any are found.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DB_ANIM_TILE_LIMIT = 128

# Measured from gfx/pokemon/*/front.animated.2bpp. Built pics are measured as
# well (below), so a new or redrawn pic that grows too big is caught too.
DOUBLES_NO_ANIMATION = {
	"ARCANINE_HISUIAN", "AURORUS", "BUTTERFREE", "CERULEDGE", "DUSKNOIR",
	"ELECTRODE_HISUIAN", "FINIZEN", "FURRET", "GRAVELER_ALOLAN", "HYDREIGON",
	"JYNX", "KINGAMBIT", "KROOKODILE", "MILOTIC", "MOLTRES", "MUK", "MURKROW",
	"RAPIDASH_GALARIAN", "SLOWKING_GALARIAN", "SPHEAL", "STARAPTOR", "STARLY",
	"VOLTORB_HISUIAN", "WARWOLF",
}

# pic folders that aren't simply the species constant in lower case
PIC_FOLDER_SPECIES = {
	# Butterfree's female form; whether a trainer's Butterfree is female
	# depends on its DVs, so Butterfree as a whole stays out of doubles
	"butterfreef": "BUTTERFREE",
}


def read(relative):
	return (ROOT / relative).read_text(encoding="utf-8", errors="replace")


def code(line):
	return line.split(";", 1)[0].strip()


def species_constants():
	species = set()
	for line in read("constants/pokemon_constants.asm").splitlines():
		match = re.match(r"\s*const (\w+)", line)
		if match:
			species.add(match.group(1))
	return species


def blacklist(species):
	names = set(DOUBLES_NO_ANIMATION)
	for pic in (ROOT / "gfx/pokemon").glob("*/front.animated.2bpp"):
		if pic.stat().st_size // 16 <= DB_ANIM_TILE_LIMIT:
			continue
		folder = pic.parent.name
		name = PIC_FOLDER_SPECIES.get(folder, folder.upper())
		if name in species:
			names.add(name)
	return names


def double_battle_config():
	classes, trainers = set(), set()
	section = None
	for line in read("data/trainers/double_battles.asm").splitlines():
		if line.startswith("DoubleBattleClasses:"):
			section = classes
			continue
		if line.startswith("DoubleBattleTrainers:"):
			section = trainers
			continue
		args = code(line)
		if section is None or not args.startswith("db "):
			continue
		values = [value.strip() for value in args[3:].split(",")]
		if values == ["-1"]:
			section = None
		elif section is classes:
			classes.add(values[0])
		else:
			trainers.add((values[0], values[1]))
	trainers |= tag_battle_trainers()
	return classes, trainers


def tag_battle_trainers():
	trainers = set()
	for line in read("data/trainers/tag_battle_pairs.asm").splitlines():
		args = code(line)
		if args.startswith("tag_pair "):
			a, b, c, d = [value.strip() for value in args[9:].split(",")]
			trainers |= {(a, b), (c, d)}
	for path in sorted((ROOT / "maps").glob("*.asm")):
		partner = None
		for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
			match = re.fullmatch(r"(tagbattle|loadtrainer) (\w+), (\w+)", code(line))
			if not match:
				continue
			if match.group(1) == "tagbattle":
				partner = match.groups()[1:]
			elif partner:
				trainers |= {partner, match.groups()[1:]}
				partner = None
	return trainers


def party_species(lines, start, species):
	"""Yield (line number, species) for the party starting at lines[start]."""
	for number in range(start + 1, len(lines)):
		args = code(lines[number])
		if args.startswith("db -1") or "next_list_item" in lines[number] or lines[number].endswith(":"):
			return
		match = re.fullmatch(r"dw (\w+)", args)
		if match and match.group(1) in species:
			yield number + 1, match.group(1)


def main():
	species = species_constants()
	banned = blacklist(species)
	classes, trainers = double_battle_config()

	def is_doubles(trainer_class, trainer_id):
		return trainer_class in classes or (trainer_class, trainer_id) in trainers

	problems = []

	path = "data/trainers/parties.asm"
	lines = read(path).splitlines()
	for number, line in enumerate(lines):
		match = re.search(r"next_list_item ; (\w+) \(\d+\) (\w+)", line)
		if not match or not is_doubles(match.group(1), match.group(2)):
			continue
		for line_number, mon in party_species(lines, number, species):
			if mon in banned:
				problems.append(f"{path}:{line_number}: {match.group(1)} {match.group(2)} uses {mon}")

	path = "data/trainers/open_progression.asm"
	lines = read(path).splitlines()
	for number, line in enumerate(lines):
		match = re.match(r"OpenParty_(\w+)_\d+:", line)
		if not match:
			continue
		owner = match.group(1)
		if not any(owner == f"{c}_{i}" for c, i in trainers) and not any(owner.startswith(c + "_") for c in classes):
			continue
		for line_number, mon in party_species(lines, number, species):
			if mon in banned:
				problems.append(f"{path}:{line_number}: {owner} uses {mon}")

	if problems:
		print("Doubles teams use Pokemon whose send-out animation can't play in a double battle", file=sys.stderr)
		print(f"(more than {DB_ANIM_TILE_LIMIT} pic tiles; see tools/audit_doubles_animations.py):", file=sys.stderr)
		for problem in problems:
			print("  " + problem, file=sys.stderr)
		return 1
	return 0


if __name__ == "__main__":
	sys.exit(main())
