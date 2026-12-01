# Save format

Each bundle uses the game source and linked `.sym` file for that build. See
[PC storage](../../docs/pc_storage_design.md) and
[expanded item IDs](../../docs/item-id-expansion.md).

- Eight 8-KiB SRAM banks, plus a preserved optional RTC trailer (0–64 bytes).
- Main and backup saves each have a game-data checksum and move-table checksum.
  Update the move checksum first because its field is inside the game checksum.
  Format 5 also verifies an independent item-table checksum and signature on
  each copy.
- Normal loading uses main game data with backup box metadata. If main validates
  and the backup phase is interrupted, use active box metadata. If main is invalid,
  use the valid backup and backup metadata. With neither valid, refuse export.
- Runtime party IDs resolve through the save's LE16 conversion-table entries.
  Box records store true indexes. New IDs allocate a free entry without eviction.
  In format 5, the bag and PC store word item indexes, and party, daycare, key
  items and balls use the item conversion table. Boxed held items store their
  high bytes in a parallel SRAM area. Those bytes contribute to the box-record
  checksum.
- Party structs, boxed records, names, counts, pool boundaries, constants and
  field offsets come from generated symbols/constants rather than fixed addresses.
- Box-record checksums are weighted byte sums. Corrupt records are shown as Bad
  Eggs and cannot be silently repaired by an unrelated edit.
- Stored shiny/male flags, ability slots, explicit Hidden Power types, integer
  growth/stat formulas and per-save gameplay rules follow Crimson semantics.

Both physical copies and both box snapshots are synchronized on edited export;
the backup-phase flag is cleared. Unchanged clean saves return their original
bytes. Unknown entities fail validation and remain inspectable.

The current build uses save format 5. The game upgrades supported format-3
and format-4 saves when loaded and saved in-game.

The editor can also edit supported older saves in their original formats. Its
migration control uses a save from the target build as a template. It carries
Pokémon, inventory and supported player fields into that template and uses
the target save's map and event state.
