import type { Layout, Region } from '../gamedata/model';

export function itemTableOffsets(l: Layout, r: Region) {
  const prefix = r === l.backup ? 'sBackupItemIndex' : 'sItemIndex';
  return {
    table: l.sram[prefix + 'Table'],
    checksum: l.sram[prefix + 'Checksum'],
    magic: l.sram[prefix + 'Magic'],
  };
}

export function pocketStride(l: Layout, pocket: string) {
  if (pocket === 'key') return 1;
  if (l.tables.item && (pocket === 'items' || pocket === 'pc')) return 3;
  return 2;
}

export function boxedItemHighOffset(l: Layout, pool: number, entry: number) {
  return l.sram.sPokeDBItemHigh + (pool - 1) * l.constants.MONDB_ENTRIES + entry - 1;
}
