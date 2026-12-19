"""Check rendered frames as both battlers enter, scroll and exit FIGHT.

The move icons borrow the left backpic's palette. A palette upload one
VBlank early or late can flash the wrong colours even when the maps and
palette buffers are correct at the end of the turn.
"""
from doubles import DEBUG_FLAG_DOUBLE, DoublesHarness
from record_double_menus import PLAYER, ENEMY


def main():
    h = DoublesHarness()
    h.ensure_fixture()
    h.load_fixture()
    h.write_request(dict(player=PLAYER[0], player2=PLAYER[1],
                         enemy=ENEMY[0], enemy2=ENEMY[1],
                         enemy_class="TWINS", rng="seeded", rng_value=0x5A))
    m = h.battle.mem
    m.write("wDebugBattleFlags", DEBUG_FLAG_DOUBLE)
    mode, since, pos = None, 0, None
    samples = {0: [], 2: []}
    weather = {0: [], 2: []}
    cursors = {0: [], 2: []}
    scroll = (40, 60, 80)
    confirm = 100

    def enter(label):
        nonlocal mode, since, pos
        mode, since = label, frame
        # The next selection can start in the same tick that hid the
        # previous arrow. Latch the owner when its move list opens.
        if label == "MoveSelectionScreen":
            pos = m.read("wDBSelecting")

    for label in ("BattleMenu", "MoveSelectionScreen", "DB_GfxHideSelecting"):
        h.pb.hook_register(*h.sym[label], enter, label)

    for frame in range(6000):
        h.pb.tick(1, True)
        if mode == "DB_GfxHideSelecting":
            if pos == 2:
                break
            mode = None
        if mode == "MoveSelectionScreen":
            # Ignore the selection arrow at the top of the sprite and
            # the menu cursor below it. Include the icon row and body.
            screen = h.pb.screen.ndarray
            samples[pos].append(screen[66:96, :80].tobytes())
            cursors[pos].append(screen[104:136, 40:48].tobytes())
            # Sand Stream stays active for both lists. Its four sprites
            # must remain visible even while icon graphics are loading.
            if scroll[0] <= frame - since < confirm:
                weather[pos].append(screen[112:128, 12:28, :3].tobytes())
            if frame - since in scroll:
                h.pb.button("down", 3)
        if (mode is None and frame % 40 == 0 or
                mode == "BattleMenu" and frame - since == 40 or
                mode == "MoveSelectionScreen" and frame - since == confirm):
            h.pb.button("a", 3)
    else:
        raise RuntimeError(f"menu timeout in {mode}: {h.where(12)}")
    h.pb.stop(save=False)
    for pos, frames in samples.items():
        # Roost and Protect skip the target screen. Each input should
        # replace the whole box in one frame, including the icon tiles.
        changes = [i for i in range(1, len(frames)) if frames[i] != frames[i - 1]]
        bounds = (0, *scroll, confirm, len(frames))
        if (frames[-1] != frames[0] or len(changes) != len(bounds) - 1 or
                any(not lo < i < hi for lo, i, hi in zip(bounds, changes, bounds[1:]))):
            raise AssertionError(f"position {pos}: unexpected picture changes at {changes}")
        if len(set(weather[pos])) != 1 or len(set(weather[pos][0])) < 2:
            raise AssertionError(f"position {pos}: missing or flickering weather icon")
        cursor = cursors[pos]
        moved = [i for i in range(scroll[0], confirm) if cursor[i] != cursor[i - 1]]
        if moved != changes[1:-1]:
            raise AssertionError(f"position {pos}: cursor {moved} out of sync with {changes}")
        print(f"ok   position {pos}: {len(frames)} frames, transitions at {changes}")


if __name__ == "__main__":
    main()
