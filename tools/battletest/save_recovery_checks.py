#!/usr/bin/env python3
"""Exercise the link-trade save with simulated power loss at commit boundaries."""

from pc_storage_checks import Rom, SENTINEL, build_party, give_held_item, party_offsets
from runner import Harness


def check_link_save(rom, interrupted_at, expected_species, expected_mail):
    h = rom.h
    for species, message in (('PIDGEY', 0x80), ('SPEAROW', 0x81)):
        build_party(rom, [dict(species=species, level=10, moves=['TACKLE'])])
        give_held_item(rom, party_offsets(rom), 1, h.con.item_id('FLOWER_MAIL'))
        bank, address = rom.sym['sPartyMon1MailMessage']
        rom.sram_write(bank, address, [message, 0x50])
        if species == 'PIDGEY':
            rom.call('SaveGameData')

    if interrupted_at:
        bank, address = h.sym[interrupted_at]
        interrupted = []

        def cut_power(_):
            interrupted.append(True)
            h.pb.register_file.PC = SENTINEL

        h.pb.hook_register(bank, address, cut_power, None)
        try:
            rom.call('SaveAfterLinkTrade')
        finally:
            h.pb.hook_deregister(bank, address)
        assert interrupted, f'Trade never reached {interrupted_at}'
    else:
        rom.call('SaveAfterLinkTrade')

    # Run the boot probe and the Continue loader against the resulting SRAM.
    rom.call('TryLoadSaveData')
    rom.call('TryLoadSaveFile')
    species = rom.species_index(rom.rd('wPartyMon1Species'))
    assert species == h.con.species_index(expected_species), (interrupted_at, species)
    for symbol in ('sPartyMon1MailMessage', 'sPartyMon1MailBackupMessage'):
        message = rom.sram_sym(symbol, 2)
        assert message == bytes([expected_mail, 0x50]), (interrupted_at, symbol, message)
    assert rom.sram_sym('sWritingBackup', 1) == b'\x00', interrupted_at


def main():
    h = Harness(render=False)
    try:
        h.ensure_fixture()
        h.load_fixture()
        rom = Rom(h)
        for interruption, species, message in (
            ('SaveChecksum', 'PIDGEY', 0x80),
            ('SaveBackupPokemonData', 'SPEAROW', 0x81),
            (None, 'SPEAROW', 0x81),
        ):
            check_link_save(rom, interruption, species, message)
            print(f'PASS link trade save at {interruption or "completion"}')
    finally:
        h.pb.stop(save=False)


if __name__ == '__main__':
    main()
