#!/usr/bin/env python3
"""Run follower movement and map-state regressions on the debug ROM in PyBoy."""

import argparse

from cove_sprite_checks import native_call
from probability_checks import call
from runner import Harness
from state import Request
from symbols import STATE_WAIT


def enter_cherrygrove(h, species='CHARMELEON'):
    """Enter the southern rival trigger with a healthy follower in slot 1."""
    h.load_fixture()
    m = h.battle.mem
    for name, value in {
        'hDebugActive': 0, 'wDebugState': 0, 'wDefaultSpawnpoint': 255,
        'wMapGroup': 26, 'wMapNumber': 3, 'wXCoord': 34, 'wYCoord': 7,
        'wPartyCount': 0, 'wMonType': 0,
    }.items():
        m.write(name, value)
    address = h.sym.addr('wDebugPlayer1')
    mon = dict(species=species, level=36, moves=['SCRATCH'])
    m.write_bytes('wDebugPlayer1', Request(h.battle)._side_bytes(mon))
    call(h, 'DebugBuildPartyMon', B=0, D=address >> 8, E=address & 255)
    m.write('wFollowerState', 1)
    call(h, 'FollowerSnapshotParty')
    m.write('hMapEntryMethod', 0xf1)
    native_call(h, 'EnterMap')
    slot = m.read('wMap17ObjectStructID')
    if slot == 255 or m.read(f'wObject{slot}Sprite') != 0xfe:
        raise RuntimeError('Cherrygrove follower did not spawn')
    return f'wObject{slot}'


def check_follower_movement(h, check):
    m = h.battle.mem

    def advance(movement, frames):
        m.write('wPlayerNextMovement', movement)
        for _ in range(frames):
            call(h, 'HandleNPCStep')

    for visible in (False, True):
        obj = enter_cherrygrove(h)
        m.write('wScriptStackSize', 0)
        call(h, 'Function58b9')  # unfreeze objects after map setup
        advance(0x3e, 1)  # initialize movement
        if visible:
            advance(0x0f, 16)  # step RIGHT, leaving the follower in view
        m.write('wPlayerState', 1)  # PLAYER_BIKE
        bank, ptr = h.sym['FollowerGetOnBikeScript']
        call(h, 'CallScript', A=bank, HL=ptr)
        call(h, 'EnableScriptMode')
        showed_ball = False
        for _ in range(40):
            native_call(h, 'ScriptEvents')
            if not m.read('wScriptMode'):
                break
            native_call(h, 'HandleNPCStep')
            if m.read('wMap17ObjectStructID') != 255 and not (m.read(obj + 'Flags') & 1):
                showed_ball = True
        else:
            raise RuntimeError('FollowerGetOnBikeScript did not finish')
        check(showed_ball == visible and m.read('wFollowerState') == 7
              and m.read('wMap17ObjectStructID') == 255,
              f'bike recall shows the ball only for a visible follower (visible={visible})')

    obj = enter_cherrygrove(h)
    call(h, 'Function58b9')
    advance(0x3e, 1)
    advance(0x30, 32)  # jump_step DOWN
    y = m.read('wPlayerStandingMapY')
    m.write_bytes('wMovementBuffer', [0x46, 16, 0x47])  # step_sleep 16, step_end
    call(h, 'GetMovementData', B=1, C=0, HL=h.sym.addr('wMovementBuffer'))
    advance(0x3e, 17)
    check(m.read(obj + 'StandingMapY') == y - 2 and m.read(obj + 'Struct', 0x23) == 1,
          'follower waits above the ledge throughout a scripted pause')
    advance(0x0f, 16)  # step RIGHT from the landing
    check(m.read(obj + 'StandingMapY') == y and m.read(obj + 'Struct', 0x27) == 4,
          'follower jumps to the landing tile when the player leaves it')

    m.write(obj + 'StandingTile', 0x23)  # COLL_ICE
    call(h, 'FollowerTalkRecentEvent')
    advance(0x3e, 2)
    call(h, 'FollowerTalkRecentEvent')
    check(not m.read('wScriptVar'), 'standing still on ice does not repeat a terrain reaction')
    advance(0x0f, 16)
    check(m.read(obj + 'Struct', 0x27) == 7, 'a step from ice still records a slide')

    # Step ashore to the right, then turn to face the Surf user on the water.
    enter_cherrygrove(h, species='SQUIRTLE')
    call(h, 'FollowerSetInBall')
    call(h, 'FollowerRemoveObject')
    m.write('wJohtoBadges', 1 << 3)  # Fog Badge
    m.write('wTMsHMsEnd', 1, -5)  # HM03 of seven HMs
    m.write('wFollowerSurfSlot', 1)
    m.write('wPlayerStepDirection', 3)
    m.write('wTileLeft', 0x29)  # COLL_WATER
    m.write('wTilePermissions', 0)
    native_call(h, 'FollowerPendingUpdate')
    obj = f"wObject{m.read('wMap17ObjectStructID')}"
    advance(0x3e, 1)
    m.write('wPlayerDirection', 8)  # left

    def press_a():
        m.write('hJoyPressed', 1)
        call(h, 'CheckAPressOW')
        return m.read('wScriptBank'), int.from_bytes(m.read_bytes('wScriptPos', 2), 'little')

    check(m.read(obj + 'StandingMapX') == m.read('wPlayerStandingMapX') - 1
          and press_a() == h.sym['AskSurfScript'] and call(h, 'SurfFunction.TrySurf') == 1,
          'A and party-menu Surf can reboard a follower waiting on the water')
    m.write('wTileLeft', 0)
    check(press_a() == h.sym['FollowerTalkScript'], 'A still talks to a follower on land')
    m.write('wTileLeft', 0x29)
    m.write(obj + 'MovementType', 0x24)  # SPRITEMOVEDATA_SWIM_WANDER
    check(call(h, 'SurfFunction.TrySurf') == 2, 'an ordinary swimmer still blocks Surf')


def check_battle_switch(h, check):
    """Trace the animation branches during a full turn with a manual switch."""
    m = h.battle.mem
    events = []

    def record(event):
        # The walking animation visits its frame label once per column.
        if not events or events[-1] != event:
            events.append(event)

    for action in ('SendOut', 'Recall'):
        for animation in ('frame', 'ball'):
            event = f'{action}.{animation}'
            h.pb.hook_register(*h.sym['FollowerBattle' + event], record, event)

    mon = dict(species='MEW', level=50, ability='NO_ABILITY', moves=['SPLASH'])
    for slot in (1, 2, 7):
        h.load_fixture()
        m.write('wFollowerState', slot)
        events.clear()
        state = h.run_battle(dict(player=mon, player2=dict(mon, species='PIKACHU'),
                                  enemy=mon, move_script=['switch:2'], rng='forced_low'))
        outgoing = 'frame' if slot == 1 else 'ball'
        incoming = 'frame' if slot == 2 else 'ball'
        check(state == STATE_WAIT and events == [
            'SendOut.' + outgoing, 'Recall.' + outgoing, 'SendOut.' + incoming,
        ], f'battle recalls the outgoing party member and sends in the replacement (state={slot})')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--rom', help='debug ROM to test, with matching .sym')
    h = Harness(rom_path=parser.parse_args().rom, render=False)
    failures = []

    def check(condition, label):
        print(('PASS ' if condition else 'FAIL ') + label)
        if not condition:
            failures.append(label)

    try:
        h.ensure_fixture()
        check_follower_movement(h, check)
        obj = enter_cherrygrove(h)
        m = h.battle.mem
        x, y = m.read('wPlayerStandingMapX'), m.read('wPlayerStandingMapY')

        # Trigger a field move directly after a warp, while still hidden.
        m.write('wCurPartyMon', 0)
        m.write('wPlayerDirection', 12)  # right
        m.write('wTilePermissions', 0xf)
        m.write('wScriptStackSize', 0)
        bank, ptr = h.sym['FollowerFieldMoveScript']
        call(h, 'CallScript', A=bank, HL=ptr)
        call(h, 'EnableScriptMode')
        visible_step = False
        for _ in range(100):
            native_call(h, 'ScriptEvents')
            if not m.read('wScriptMode'):
                break
            native_call(h, 'HandleNPCStep')
            if m.read(obj + 'StandingMapX') == x + 1 and not (m.read(obj + 'Flags') & 1):
                visible_step = True
        else:
            raise RuntimeError('FollowerFieldMoveScript did not finish')
        check(visible_step, 'field move shows a follower that was hidden after a warp')
        check(m.read(obj + 'StandingMapX') == x and m.read(obj + 'Flags') & 1,
              'field move ends hidden when no neighbor is reachable')

        def place(dx, dy):
            m.write_bytes(obj + 'StandingMapX', [x + dx, y + dy] * 2)
            m.write(obj + 'Flags', m.read(obj + 'Flags') & ~1)
            m.write(obj + 'StepType', 1)
            call(h, 'FollowerClearInitCoords')

        for dy, vertical in ((-1, 0x10), (1, 0x11)):
            place(0, dy)
            call(h, 'FollowerGuardRight')
            # big_step RIGHT, big_step DOWN/UP, turn_head RIGHT, step_end
            check(m.read('wScriptVar') == 1 and
                  m.read_bytes('wMovementBuffer', 4) == bytes([0x13, vertical, 3, 0x47]),
                  f'rival encounter brings follower into position from dy={dy}')

        place(0, 1)
        for movement, recall in (('down', False), ('up', True)):
            bank, ptr = h.sym['Script_ForcedMovement.MovementData_' + movement]
            m.write('wScriptBank', bank)
            m.write('wFollowerSuppress', 0)
            call(h, 'FollowerSceneCheckMovement', B=bank, C=0, D=ptr >> 8, E=ptr & 255)
            check(m.read('wFollowerSuppress') == (0x80 if recall else 0),
                  f'forced turn_in facing {movement} recalls only on a collision')
        m.write('wFollowerSuppress', 0)

        place(0, 0)
        m.write('wTilePermissions', 0xf)  # no reachable neighbor after a field move
        call(h, 'FollowerBuildReposition')
        check(not m.read('wScriptVar') and m.read(obj + 'Flags') & 1,
              'blocked field-move return hides the follower under the player')
        m.write('wPlayerStandingMapX', x + 1)
        m.write('wPlayerWalking', 7)  # normal step right
        addr = h.sym.addr(obj + 'Struct')
        call(h, 'PartyFollowerMovement', B=addr >> 8, C=addr & 255)
        check(not (m.read(obj + 'Flags') & 1),
              'follower reappears when the player moves away')
        m.write('wPlayerStandingMapX', x)
        m.write('wPlayerWalking', 255)

        # A happy follower should come back down before the reaction ends.
        registers = dict(B=addr >> 8, C=addr & 255)
        m.write(obj + 'SpriteYOffset', 0)
        call(h, 'FollowerStartReaction', A=3, **registers)  # follower_hop
        heights = []
        for _ in range(16):
            call(h, 'FollowerReactionStep', **registers)
            heights.append(-m.read(obj + 'SpriteYOffset') & 255)
        check(heights[::2] == [1, 2, 3, 4, 3, 2, 1, 0] and heights[-1] == 0,
              'happy follower hop rises and falls without snapping back')

        species = call(h, 'GetPokemonIDFromIndex', HL=h.con.species['CHARIZARD'])
        m.write('wPartyMon1Species', species)
        m.write('wPartySpecies', species)
        call(h, 'FollowerRefreshAttributes')
        m.write('wFollowerPartyIndex', 0xfa)  # pending transition
        call(h, 'FollowerFrameUpdate')
        check(m.read(obj + 'SpriteYOffset') in range(250, 253) and
              m.read('wFollowerPartyIndex') == 0xfa,
              'hovering after evolution preserves transition markers')

        m.write('wPartyMon1Status', 1 << 5)  # frostbite
        call(h, 'FollowerValidateSlot')
        check(m.read('wFollowerState') == 1 and m.read('wMap17ObjectStructID') != 255,
              'frostbite still allows a walking follower on Continue')
        m.write('wPartyMon1Status', 3)  # sleep
        call(h, 'FollowerValidateSlot')
        check(m.read('wFollowerState') == 7 and m.read('wMap17ObjectStructID') == 255,
              'Continue removes the saved sprite when sleep prevents walking')

        m.write('wPartyMon1Status', 0)
        m.write('wPlayerDirection', 4)  # facing up, normally places follower below
        m.write_bytes('wTileDown', [0] * 4)
        m.write('wTilePermissions', 0)
        m.write('wScriptVar', 0)  # WIN, checked by the Battle Tower after reloadmap
        native_call(h, 'FollowerRecheckAfterReload')
        check(m.read('wScriptVar') == 0, 'post-battle release preserves the battle result')
        check(m.read('wFollowerState') == 1 and m.read('wMap17ObjectStructID') != 255 and
              m.read('wMap17ObjectYCoord') == y and abs(m.read('wMap17ObjectXCoord') - x) == 1,
              'silent post-battle release avoids the tile below the player')

        for direction, expected in ((3, (x - 1, y)), (255, (x, y + 1))):
            call(h, 'FollowerSetInBall')
            call(h, 'FollowerRemoveObject')
            m.write('wFollowerSurfSlot', 1)
            m.write('wPlayerStepDirection', direction)
            m.write('wTileLeft', 0x29)  # water
            native_call(h, 'FollowerPendingUpdate')
            check((m.read('wMap17ObjectXCoord'), m.read('wMap17ObjectYCoord')) == expected,
                  f'Surf user appears on water only after a step ashore (direction={direction})')

        # Battle Tower swaps out the Youngster for each incoming opponent.
        # With a follower, its graphics slot is no longer the first NPC slot.
        for name, value in {
            'wMapGroup': 22, 'wMapNumber': 12, 'wXCoord': 3, 'wYCoord': 7,
            'wDefaultSpawnpoint': 255, 'hMapEntryMethod': 0xf1, 'wBTChoiceOfLvlGroup': 1,
        }.items():
            m.write(name, value)
        native_call(h, 'EnterMap')
        before = m.read_bytes('wUsedSprites', 8)
        check(before[2] == 0xfe and before[4] == m.read('wMap1ObjectSprite'),
              'Battle Tower has distinct follower and trainer sprites')
        check((m.read('wFollowerColorSlot') & 0xf) in (0, 7, 8),
              'Battle Tower reserves trainer palettes for upcoming opponents')
        m.write('wScriptVar', 2)  # BATTLETOWERBATTLEROOM_YOUNGSTER
        native_call(h, 'LoadOpponentTrainerAndPokemonWithOTSprite')
        after = m.read_bytes('wUsedSprites', 8)
        check(after[:4] == before[:4] and after[5:] == before[5:] and
              after[4] == m.read('wMap1ObjectSprite') == m.read('wBTTempOTSprite'),
              'Battle Tower opponent changes only the trainer graphics slot')

        def prepare_party():
            enter_cherrygrove(h)
            # Identical OT, DVs, catch data and ability slot. A party swap
            # used to look like an evolution of the mon in the original slot.
            size = h.sym.addr('wPartyMon2') - h.sym.addr('wPartyMon1')
            m.write_bytes('wPartyMon2', m.read_bytes('wPartyMon1', size))
            other = call(h, 'GetPokemonIDFromIndex', HL=h.con.species['SQUIRTLE'])
            m.write('wPartyMon2Species', other)
            m.write_bytes('wPartySpecies', [m.read('wPartyMon1Species'), other, 255])
            m.write('wPartyCount', 2)
            call(h, 'FollowerSnapshotParty')

        prepare_party()
        original = m.read('wPartyMon1Species')
        call(h, 'SwapStorageBoxSlots', B=0, C=2, D=0, E=1)
        native_call(h, 'FollowerMapSetupReload')
        check(m.read('wFollowerState') == 2 and m.read('wPartyMon2Species') == original
              and m.read('wFollowerIdentity') == original,
              'reordering in the PC keeps the selected follower even with matching catch data')
        call(h, 'RemoveStorageBoxMon', B=0, C=1)
        native_call(h, 'FollowerMapSetupReload')
        check(m.read('wFollowerState') == 1 and m.read('wPartyMon1Species') == original,
              'removing an earlier PC party slot moves the follower up')

        prepare_party()
        call(h, 'SwapStorageBoxSlots', B=1, C=1, D=0, E=1)
        native_call(h, 'FollowerMapSetupReload')
        check(m.read('wPartyCount') == 1 and not m.read('wFollowerState')
              and m.read('wMap17ObjectStructID') == 255,
              'depositing the follower leaves the next party member unselected')

        prepare_party()
        m.write('wCurPartyMon', 0)
        call(h, 'DepositMonWithDayCareMan')
        native_call(h, 'FollowerPendingUpdate')
        check(not m.read('wFollowerState') and m.read('wMap17ObjectStructID') == 255,
              'leaving the follower at Day Care removes it from the map')

        prepare_party()
        call(h, 'FollowerRemoveObject')
        m.write('wFollowerState', 8)  # second slot in its ball
        call(h, 'FollowerSnapshotParty')
        m.write('wCurPartyMon', 0)
        call(h, 'DepositMonWithDayCareLady')
        check(m.read('wFollowerState') == 7 and m.read('wPartyCount') == 1,
              'Day Care shifts a later follower without releasing it')
        check_battle_switch(h, check)
    finally:
        h.pb.stop(save=False)
    return int(bool(failures))


if __name__ == '__main__':
    raise SystemExit(main())
