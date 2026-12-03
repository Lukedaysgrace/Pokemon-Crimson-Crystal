# Crystal Clear v2.5.8 follower system

Crystal Clear puts the selected party Pokémon in a reserved overworld object. On an ordinary step, that object moves toward the tile the player is leaving. Talking to it runs a separate script that can choose dialogue by map, nearby tile, Pokémon data, or recent events.

This analysis uses the attached Standard ROM with SHA-256 `70bea2838ab5d1d1c13f5fedd993278b4143bf73f21da0ab68aad6a30c8c33a1`. Addresses are hexadecimal Game Boy bank and CPU addresses. Routine names below describe their roles. The [companion disassembly](crystal-clear-follower-disassembly.txt) includes the opcodes and the relevant script and table references.

## Walking and collision

| ROM address | Role |
| --- | --- |
| `01:4DEA` | Main follower movement handler. Reads the follower's next X/Y and the leader's current X/Y, then picks one cardinal direction. It compares X first and checks Y when X matches. It copies the leader's facing when the coordinates coincide. |
| `01:4EB6`–`01:4EDF` | Ordinary movement dispatch. Waits if the leader is standing or there is no direction to move in. It combines the leader's walk-speed bits with the follower's chosen direction and calls the normal step initializer at `01:60DD`. |
| `20:416B`–`20:41D7`, `20:43C0` | Player's walking eligibility path. It checks directional tile permissions and the destination's walkability before object collision. |
| `20:435A`–`20:438B` | Checks for an object on the destination tile. An object with movement type `$1A`, the type used by the party follower, takes the same clear path as an empty destination. |
| `01:4DCC`, `01:4E47`–`01:4E95`, `01:4F32`–`01:4FBA` | Special follower movement. Door, cave, and staircase tiles have a dedicated branch. Ice has separate handling. A player jump has its own follower path and state flag. |

Ordinary tile collision is handled on the player's step. The follower's ordinary step dispatch uses the player's prior grid position and the shared step initializer. Placement beside the player uses its own collision checks. At `7D:4D27`–`7D:4D9E`, it tries up to four neighboring candidates, checks an allowed list of collision IDs, checks directional restrictions, and rejects a tile if the object lookup at `01:7E0C` finds an occupant. `7D:4C73` stores the chosen coordinates in the follower's map object.

These observations came from a fresh Bulbasaur save in an isolated emulator. Coordinates are the ROM's internal grid coordinates.

| Input | Player before → after | Follower before → after |
| --- | --- | --- |
| Walk right | `(7,7) → (8,7)` | `(7,6) → (7,7)` |
| Reverse into the follower | `(7,7) → (7,6)` | `(7,6) → (7,7)` |
| Walk into the room's right wall | `(11,7) → (11,7)` | `(10,7) → (10,7)` |

## Selection and overworld state

- **Party selection and release** — Select in the party menu enters the callback at `09:4298`, which calls `7D:40A2`. `7D:401F` handles putting the selected Pokémon back on the map. In the emulator, selecting Bulbasaur reached both routines and created map object 1 with movement type `$1A`. [Crystal Clear FAQ](https://github.com/ShockSlayer/ccdocs/blob/master/docs/FAQ.md#how-do-i-choose-my-follower-in-the-overworld)
- **Selected party member vs. overworld visibility** — `$DA03` encodes the party slot and visibility state. Zero means no selection. Values `1–6` identify an active slot and `7–12` retain the slot while the Pokémon is in its ball. `7D:408A` decodes the zero-based party index into `$DA04`. `7D:42AA` checks whether the follower can remain out and `7D:42E7` changes the state to the corresponding in-ball value.
- **Party changes and graphics** — `7D:4101` snapshots the selected party record. `7D:4126`–`7D:4165` searches party records and restores the matching selection. `02:7A2B` and `02:7A33` load the displayed follower or ball appearance. `7D:4329` updates species-dependent object attributes, and `7D:4782` runs as part of the overworld frame update.
- **Doors and map changes** — In play, the follower reappeared on the first floor after taking the stairs and again outside after exiting the house. Object placement and visible state are separate, so the game can briefly position the follower under the player during a warp. [Crystal Clear follower changelog](https://github.com/ShockSlayer/ccdocs/blob/master/docs/changelogs/2_0_BETA_Changelog.md#follower-update)

The generic scripted follower queue is at `01:619C` (enqueue), `01:61CA` (dequeue), `01:65D3` (start), and `02:4542` (initial direction). It uses `$D4CD` and `$D4CE` for leader and follower. Both stayed `$FF` during the party follower walking and interaction tests.

## Surf, return to ball, and release

The walker, the selected party slot, and the Pokémon carrying the player on water are separate pieces of state. `$DA03` keeps the selected party slot when the walking object is removed. `$DA06` tracks the Surf user as a one-based party slot while on water. `$DA07` lets a scene keep the follower in its ball even after the player is back on foot.

| Path | ROM entry points and behavior |
| --- | --- |
| Another party member uses Surf | `03:5079` is the shoreline interaction and `03:502C` chooses the Surf user. The script at `03:4FA7` calls `7D:4607` in this case. That helper sets the in-ball state with `7D:42E7`, switches the follower to the ball graphics, plays the recall movement, then removes map object 1 through `7D:4082`. |
| The active follower uses Surf | `7D:44DF` scans its four moves for `$39` (Surf). If it knows the move, `03:502C` gives its party slot priority. `03:4FCC` takes the alternate transition and calls `7D:465A` to bring the follower underneath the player. The walking object is removed while the same Pokémon occupies the Surf-user slot. The follower's walking-state byte is in the in-ball range in both cases. [Crystal Clear follower changelog](https://github.com/ShockSlayer/ccdocs/blob/master/docs/changelogs/2_0_BETA_Changelog.md#follower-update) |
| Walk back onto land | `20:41D9` is the Surf movement path. On a legal land step, `20:4428` restores the normal player movement state. `7D:4511` handles the pending follower update, uses `7D:401F` to place and release it, restores its sprite and palette, and clears `$DA06`. |
| Mount and dismount Bicycle | `03:5C03` dispatches the bike action. The mount scripts at `03:5C97` and `03:5CAF` call the animated recall helper `7D:4607`. Their `$FA` marker in `$DA06` requests a follower update after movement mode changes. The dismount scripts at `03:5CBF` and `03:5CDA` restore walking and call the release helper at `7D:458A`. |
| Forced recall and release | `7D:45F4` sets the in-ball state and removes the map object without the animated recall sequence. `7D:45D0` attempts to release the selected follower. `7D:42AA` checks for walking mode and the suppression flag, then calls `13:5C85` to test HP and status. Zero HP, sleep, and freeze block release. A Burned Tower B1F cutscene is a documented forced-recall example. [2.0 follower changes](https://github.com/ShockSlayer/ccdocs/blob/master/docs/changelogs/2_0_BABY_Changelog.md#follower-updates) |

I exercised the normal shoreline Surf prompt and stepped ashore in two temporary emulator states. The second state gave the selected Bulbasaur Surf in memory so the same follower could exercise both branches. On water the player state was `$04` and map object 1 was absent. The Surf-user slot was 2 when Squirtle used Surf and 1 when Bulbasaur used it. On shore the player state returned to `$00`, the Surf-user slot cleared, and the original Bulbasaur reappeared. I separately ran the ROM's registered-bike scripts in the emulator. Mounting recalled Bulbasaur, dismounting restored it, and setting `$DA07` kept it in its ball until the flag was cleared and release ran. The release tests also confirmed that sleep, freeze, and zero HP blocked it while poison alone allowed it.

## Other field moves and scene transitions

| Path | ROM entry points and behavior |
| --- | --- |
| Fly | `03:514B` is the departure script. Its special `$BC` calls `7D:443A`, which compares the selected follower index and the field-move user's party index. One branch calls the recall helper at `7D:4607`. The other calls `7D:465A` to move the follower under the player. The arrival path at `03:51D4` sets up a release through `7D:45D0`. [2.0 follower changes](https://github.com/ShockSlayer/ccdocs/blob/master/docs/changelogs/2_0_BABY_Changelog.md#follower-updates) |
| Dig and Escape Rope | Shared setup starts at `03:52C0` and `03:52C7`. Event scripts at `03:5376` and `03:53C8` handle the two paths. They call the recall or joint-movement helpers, then use release paths including `7D:458A` and `7D:4691` on arrival. The 2.5.9 notes document a Forest Path Dig fix that postdates this ROM. [2.5.9 changelog](https://github.com/ShockSlayer/ccdocs/blob/master/docs/changelogs/2_5_9_Changelog.md#fixes) |
| Teleport | The field move starts at `03:55BD` and queues its script at `03:5617`. Its follower branches use `7D:4607` for recall or `7D:467A` for the joint transition, then `7D:4691` or `7D:458A` to handle the follower at the destination. |
| Pits and falls | The overworld-script branch at `40:462F` captures the follower's position relative to the player through `7D:4DF1`. It chooses among joint movement, recall, and re-placement paths based on both tiles and the destination. [2.0 follower changes](https://github.com/ShockSlayer/ccdocs/blob/master/docs/changelogs/2_0_BABY_Changelog.md#follower-updates) · [2.1 follower changes](https://github.com/ShockSlayer/ccdocs/blob/master/docs/changelogs/2_1_0_Changelog.md#follower-changes) |

The field-move and scene entries in this table were identified in the ROM's event bytecode. Individual map and cutscene scripts can add their own suppression, alignment, or release calls. On-field actions such as Cut, Headbutt, and Rock Smash also have follower animations. Those individual callbacks and map scripts are outside this trace. [Crystal Clear follower changelog](https://github.com/ShockSlayer/ccdocs/blob/master/docs/changelogs/2_0_BETA_Changelog.md#follower-update)

## Dialogue and location

Pressing A while facing the follower flows through the normal object event handler at `40:4330`. The emulator selected map object 1, then the script interpreter began reading the follower script at `7F:4BF9`. The script calls native routines and branches into more scripts that choose the reply and animation.

| ROM address | Dialogue input or decision |
| --- | --- |
| `7F:6020`, table at `7F:60E8` | Exact map override. The table has 237 rows for 236 distinct map keys. Each row has a map group byte, a map number byte, and a little-endian pointer in text bank `$2A`. The routine uses the first matching row and returns a false result on a miss. |
| `7F:5038` | Compares the Pokémon's recorded catch location with the current map's world-map landmark, so the check can recognize the same landmark across map IDs. |
| `7F:4DCD`, `7F:51FB`–`7F:527D` | Reads the follower's standing tile and has a separate lookup for nearby tiles, including an exact-map override for one tile reaction. |
| `7F:4F37`, `7F:4FDC`, `7F:6A5B` | Branches on party-mon data, including status and current-versus-max HP thresholds, and looks up species-indexed responses. |
| `7F:69E5`–`7F:6A28` | The last byte of the active follower object stores a reaction value. Script helpers read, write, and clear it. The changelogs document recent-event replies for the stationary Entei and Raikou. [2.2 follower changes](https://github.com/ShockSlayer/ccdocs/blob/master/docs/changelogs/2_2_0_Changelog.md) |

I tested the exact-map routine directly in three genuine overworld states. These are the lookup results for that routine. The dialogue script can take other branches on an ordinary A press.

| Location | Map group and number | Exact-map lookup |
| --- | --- | --- |
| New Bark Town outdoors | `18:04` | `2A:7C8F` |
| Starting house first floor | `18:06` | `2A:754B` |
| Starting house second floor | `18:0E` | No override from this table |

## RAM and debugger references

| Address or offset | Field |
| --- | --- |
| `$DA03`, `$DA04` | Encoded follower selection/state and scratch party index. Other routines also reuse `$DA04` as a direction or command value. |
| `$DA06`, `$DA07`, `$D95D` | Surf-user slot or deferred transition marker, release suppression, and player movement mode. |
| `$DA3A`, `$DA3B` | Current map group and number. |
| `$D4D6`, `$D4FE` | Player and initial follower object structs in the tested states. Resolve map object 1 through `00:1A43` when locating the follower dynamically. |
| Object offsets `+$03`, `+$07`, `+$08`, `+$09` | Movement type, walking direction/speed, facing, and step type. |
| Object offsets `+$0E/+$0F`, `+$10/+$11`, `+$12/+$13` | Next/standing collision IDs, next X/Y, and current X/Y. |
| `$D439`–`$D43B`, `$D44E`–`$D450` | Script interpreter bank/address and the selected pointer bank/address. |
| `$C2DD` | Script result/scratch byte used by the dialogue selectors. |

The emulator tests cover walking, collision, map lookup, both Surf branches, landing, and the shared bike and release scripts. The other field-move entries and individual map-script call sites are mapped statically or documented in the linked changelogs.
