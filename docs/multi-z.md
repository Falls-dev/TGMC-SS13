# Multi-Z

[English](#english) · [Русский](#русский)

## English

**Playing, mapping and running connected floors**

This guide covers this TGMC fork. **Z1, Z2 and Z3 below are local floors in a DMM**, counted from the bottom. The server assigns world Z numbers at load time. Use relative floors in gameplay and connected-level helpers in code.

| I want to… | Start here |
|---|---|
| See, climb or fight across floors | [Player controls](#player-controls) |
| Build a colony or ship | [Map setup](#map-setup) |
| Make a building visible from the street | [Exterior rendering](#exterior-rendering) |
| Add stairs, ladders or transport | [Vertical routes](#vertical-routes) |
| Make a roof destructible | [Damage and propagation](#damage-and-propagation) |
| Load an event map or add a deathmatch arena | [Administration](#administration) |
| Understand or debug the code | [Implementation](#implementation) · [Verification](#verification) |

### Player controls

These are default hotkeys. If you have a custom profile, check the action names in keybindings.

| Control | Action |
|---|---|
| **L** — Look Up | Tap to look up, release to keep looking, tap again to return. From a downward view, the first press returns to your floor. |
| **;** — Look Down | Hold to look through a transparent tile or nearby opening. Release to return unless you selected a persistent focus. |
| **Shift + mouse wheel** | Change viewing direction or step through visible exterior levels. |
| **Ctrl + mouse wheel**, **Page Up / Page Down** | Request physical movement up/down. A valid route or ability is required. BYOND may label the keys `Northeast` and `Southeast` under **Move Upwards / Move Downwards**. |
| **IC → Set Look Up Level** | Choose a relative height for **L**, or **Automatic (nearby roof)**. The menu lists currently visible heights. |
| **IC → Focus Level** | Keep a visible level in view while moving. Losing sight ends focus. Choose **My floor** to return. |
| **IC → Toggle Building Cutaways** | Toggle views through exterior openings for your client. Off by default to keep roofs intact on screen. |
| **Ghost.Follow → Z-Level Up / Z-Level Down / Choose Z-Level** | Move an observer between connected levels at the same X/Y position. |

Looking changes the camera. Your body, weapon and exposure stay on your actual floor. A solid ceiling stops the upward view. When looking down, face the opening you want to use; the game also checks neighboring tiles. Glass can allow vision while still blocking passage.

#### Moving and fighting

- **Climbing rope:** hold it in your active hand and face the adjacent roof or solid floor edge. Press **Page Up** or use the rope in hand to climb. Face outward over open air and press **Page Down** to rappel. The rope reaches two floors, takes two seconds per floor and requires a clear vertical path and a free landing. Diagonal climbs are unavailable. The movement keys prioritize ladders, then the active rope, then your jetpack.
- **Marine equipment:** find climbing ropes under **Специализированное** in the marine weapons vendor. Equip a standard or heavy marine jetpack on your back. Face a ledge with open air overhead and press **Page Up** to fly to the first landing ahead. At the edge, face outward and press **Page Down** to fly down. Ladders take priority. For a specific landing, select **Use jetpack** and aim at a visible roof or through open space at a lower surface. Fuel, cooldown, armor-dependent range and collisions still apply.
- **Xeno attacks from above:** aim through an opening at the lower landing for Pounce or Charge. For Warrior Lunge or Panther Adrenaline Jump, aim at a visible victim and leave room to land beside them. Line and cone acid sprays run down open ledges. Standard Spitter acid can leave a pool on the lower tile if it reaches the ground without hitting anything first.
- **Stairs:** walk along the flight toward the upper landing. To descend, step back onto the stair opening. An unprotected opening can cause a fall.
- **Ladder:** left-click to ascend, right-click to descend. With an item in hand these clicks can send the item up/down. Drag the ladder onto yourself to look through it.
- **Wall crawling:** runners, drones, hunters, sentinels, spitters and facehuggers can grip walls. Larvae cannot. Face an adjacent wall and use **Alien → Climb Wall (Experimental)** or **Page Up**. The first action grips; repeat to climb. Move sideways to follow supported corners. Each vertical step takes one second. To descend from a roof, face outward over open air and press **Page Down**. On solid ground, **Page Down** releases the grip. Stop pulling first. Losing support over air can cause a fall.
- **From the street:** aim at a visible projected rooftop occupant or surface. You can shoot or throw without pressing **L**. A visible crawler's body is targetable; the shadow shows its position below.
- **From above:** aim through open space at the ground or an occupant. To hit a prone target or finish a critical xeno, aim at its tile. A shot aimed past it keeps ordinary prone-target protection. Bullets, beams, spit, flame, throws and eligible pounces still need a clear route. Cover, glass, range, accuracy, IFF and ability restrictions still apply.

- **Chimera:** Blink can target a visible upper landing with clear air above you or a lower landing through an opening. Abduction can return you and your victim to the roof after a successful tackle. Closing the route or destroying the launch tile prevents the return.
- **Warlock:** aim Psychic Crush at a visible roof or through an opening. The warning and damage spread on the selected floor. Keep the vertical route open while channeling.

#### Artillery and supply drops

Shift-click through targeting binoculars to read X, Y and Z. Ctrl-click in rangefinder mode to send all three coordinates to linked artillery. Standard, knee and double mortars, howitzers and MLRS also accept a floor from the targeting panel or minimap. Range and scatter use horizontal distance.

Fire from open sky. Incoming shells and orbital strikes hit the highest intact surface in the impact column. An open shaft lets a round reach the floor below. Deploy orbital and supply beacons or activate a supply antenna on an exposed tile. The supply console can also select a ground-map floor manually. A covered landing or a beacon moving off the selected tile during loading cancels delivery.

#### AD-71E Blackfoot

Use the movement keys to taxi with the engines off. The tug is optional and speeds up taxiing. In hover or forward flight, **Page Up / Page Down** changes altitude by one connected level. The entire 3×3 hull must fit. Descending to street level keeps the aircraft airborne; use **Land** to touch down.

Spawn `/obj/vehicle/sealed/blackfoot` on a clear 3×3 ground-map site. The base aircraft has a Chimera launcher and Hornet door gun. The `/minigun`, `/transport` and `/pararescue` variants replace the rear module. No round-start placements or role changes are required.

1. Drag yourself onto the hull. Buckle into the pilot seat at the south end of the cabin. **Large vehicle skill 3** is required only for the pilot. Resist to leave a seat. Click a side exit on the ground.
2. Use **Blackfoot flight controls** to deploy wings, start engines and take off (21 seconds). Hover uses movement keys and burns three fuel units per second. Forward flight moves automatically and burns one per second. Turn with movement keys. Return to hover to land (18 seconds). Leave the entire landing zone clear.
3. Toggle targeting and left-click ahead to fire. The rear gunner fires aft with the ramp open. Transport bars let passengers use their own guns. In pararescue hover, open the ramp, deploy the winch and click the ramp to descend. Moving retracts the line.
4. Radar and night vision share the battery. Radar places up to twelve contacts on marine minimaps within 45 tiles. Shoot the ground shadow to hit the aircraft.
5. Apply `/obj/item/blackfoot_module` subtypes to the empty, stowed hull. Reload using `/obj/item/blackfoot_ammo` subtypes on the hull or crew seat. Chimera takes star shells or HE. Drag `/obj/structure/blackfoot_tug` onto a stowed aircraft to taxi. To refuel and recharge, park centered on `/obj/structure/blackfoot_pad` and click the hull.

The cabin and controls are adapted for TGMC. The landing pad combines the original pump and computer. Weapons use TGMC projectile effects; the rescue dispensers supply trauma kits. Source: local RU-CMSS13 checkout (`106aa619d7`), Blackfoot vehicle, hardpoints and transport interior. Blackfoot icons and VTOL sound effects: CM-SS13 development team and RU-CM contributors, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).

### Map setup

#### First building: two storeys and a playable roof

Start from [Exterior Test Yard](../_maps/map_files/exterior_test/exterior_test.dmm) and its [JSON](../_maps/exterior_test.json). For a clean example, make a **31×31×3** DMM. Use the same coordinates on every floor.

| Local floor | Inside X=11–21, Y=12–20 (inclusive) | Outside |
|---|---|---|
| Z1 | Ground floor, perimeter `/turf/closed/wall`, entrance, stairs. Paint the entire footprint including walls with `/area/building_exterior`. | Outdoor terrain and outdoor area. |
| Z2 | Ordinary second-floor area, floors and walls. Leave openings above the stairs. Add a ladder at e.g. `(16,16,2)`. | `/turf/open/openspace` in an outdoor area. |
| Z3 | Walkable `/turf/open/floor/roof`, including over perimeter walls. Put the matching ladder at `(16,16,3)`. | `/turf/open/openspace` in an outdoor area. |

For a northbound last stair at `(14,15,1)`, leave `(14,15,2)` open and put a clear solid landing at `(14,16,2)`. Keep the shaft clear of furniture. Give upper roofing `baseturfs = /turf/open/openspace` where removing it should uncover air. Use `/turf/open/floor/glass` for a **walkable window**. A map's bottom floor needs real terrain beneath the playable space.

**Do not offset upper floors north in the editor.** The renderer adds the visual offset. Paint indoor and outdoor areas on every floor. Configure power, lighting, weather, ceiling and minimap properties as usual. A ceiling setting alone does not create physical roofing.

#### Register a round-start map

1. Save `_maps/map_files/my_colony/my_colony.dmm`. Start at `(1,1,1)` and use consecutive levels.
2. Create `_maps/my_colony.json`:

```json
{
  "map_name": "My Colony",
  "map_path": "map_files/my_colony",
  "map_file": "my_colony.dmm",
  "traits": [{"Ground": true}, {"Ground": true}, {"Ground": true}],
  "height_autosetup": true
}
```

3. Add a test entry to [`config/maps.txt`](../config/maps.txt):

```text
map my_colony
    minplayers 1000
endmap
```

4. Restart the server to read the new configuration. Select **Server → Change Ground Map → My Colony** for the next round. The high threshold follows the Yard's test setup; adjust it before public rotation. A playable game mode also needs its usual spawn, objective, landing and other map-specific landmarks.

Use one trait object per physical floor. `map_file` can also be an ordered list such as `["ground.dmm", "upper.dmm", "roof.dmm"]`, bottom first. With automatic linking enabled, the bottom gets `Up`, the middle gets `Up` and `Down`, and the top gets `Down`. If you disable `height_autosetup`, define both ends of each intended link yourself. Never link to an unrelated stack.

For ships, see [Multi-Z Debugging](../_maps/multiz_debug.json) and its [DMM](../_maps/map_files/multiz_debug/multiz_debug.dmm). Use `"Marine Main Ship": true` per ship level and **Change Ship Map** for registered ships. [Green Hell](../_maps/medium_green.json) shows a three-level ground map with different traits by floor. Its ordinary areas do not automatically opt into exterior projection.

### Exterior rendering

Choose **one** method per building. Both use real stacked turfs. Neither creates rooms, walls, stairs or a roof.

#### Area detection

Paint `/area/building_exterior` on the lowest storey only, or opt a custom area into detection in DM:

```dm
/area/my_colony/workshop
    name = "Workshop"
    outside = FALSE
    ceiling = CEILING_METAL
    exterior_levels = -1
    roof_support_range = 3
```

Recompile after adding a DM type. A subtype of your existing colony area can retain its lighting and power settings. Areas inherit `roof_support_range = 3`. To disable collapse, set it to `0` in every participating area.

| Setting | Meaning |
|---|---|
| `exterior_levels = 0` | Default on ordinary areas. No automatic exterior. |
| `exterior_levels = -1` | Find the tallest continuous stack of solid tiles above the patch. Empty sky ends a column. |
| `exterior_levels = 2` | Explicitly include two levels above ground, counting the roof. Useful below an unrelated higher structure. |
| `roof_support_range = 0` | Disable the support simulation. Positive values set the horizontal support distance. |

**One building can contain several existing areas.** Set `exterior_levels = -1` on each participating ground-floor area, including corridors and perimeter walls. For example, add these settings to the corresponding room definitions:

```dm
/area/my_colony/medical
    exterior_levels = -1

/area/my_colony/surgery
    exterior_levels = -1
```

Rooms sharing a north, south, east or west edge now form one exterior. The rooms retain their names, power, lighting and minimap settings. Diagonal contact does not join rooms. Leave courtyards and gaps disabled (`exterior_levels = 0`). A manual exterior landmark in the connected region takes precedence over automatic detection.

The whole building uses the greatest detected or explicit height and the largest `roof_support_range` among its rooms. To separate touching buildings or wings with different roof heights, set `exterior_group = "hospital"` on all rooms of one building and `exterior_group = "garage"` on the other. Unnamed areas join other unnamed areas. Matching names never bridge a gap. Detection runs during map loading.

#### Manual rectangle

Place `/obj/effect/landmark/building_exterior` **once** at the southwest corner of the lowest storey, on the same tile as the corner wall. For the example above use `(11,12,1)` and set:

```dm
footprint_width = 11
footprint_height = 9
upper_levels = 2
roof_support_range = 0
```

Width extends east and height north, both including perimeter walls. `upper_levels` excludes the ground and includes the roof: one storey plus roof = `1`, two plus roof = `2`, three plus roof = `3`. Manual rectangles include every tile inside, regardless of area. Avoid overlapping rectangles.

#### What players see

From outside on the base level, each higher floor projects one tile north per level. Walk inside the footprint or move the camera to another level to see the ordinary map. The north overhang fades nearby. Solid plating on the top level is visible and accepts rope hooks.

For a continuous south-facing facade, stack walls of the same material at matching X/Y coordinates. Regular metal uses [dedicated sprites](../icons/turf/walls/exterior_metal.dmi). Reinforced metal, wood, brick and other compatible walls reuse the middle strip of their own 32×32 smoothing sprites. The renderer generates and caches these sections automatically. Windows, different materials and gaps end a run. Walls without matching horizontal smoothing states keep their original appearance.

### Vertical routes

- **Stairs:** `/obj/structure/stairs/multiz`; `dir` points uphill. Chain pieces in that direction. Leave open space above the flight and solid floor one tile beyond its final piece on the upper level. `force_open_above = TRUE` can replace the turf above; check what it would remove.
- **Ordinary ladders:** place `/obj/structure/ladder` at identical X/Y on every participating level. The ladder can render its own opening in a solid floor. Crafted ladders link separately from mapped ones.
- **ID-linked ladders:** `/obj/structure/ladder/id_linked` uses a shared `id` and consecutive `height` values, e.g. `0, 1, 2`. Use distinct IDs per route. This special connection does not establish a general vertical link for projectiles or falling.
- **Elevators:** search the debug DMM for `testvator`. Copy a complete shaft, platform, stops, doors and controls. Give the transport landmark `specific_transport_id`, buttons `id`, panels and indicators `linked_elevator_id`, and lift doors `transport_linked_id` with the same unique value. Keep the shaft clear and check each landing.
- **Trams:** use the debug map's complete tram assembly as a reference. Keep platform pieces, navigation and station beacons, rails, controllers, doors and power together. Test each destination. A tram route does not create Z links.

### Damage and propagation

Local sounds travel between connected floors. Each storey counts as three tiles of distance. At each crossing, an opening at the source or listener retains 80% volume; a solid deck retains 35% and blocks sounds that respect walls. This approximation does not search for distant stairwells.

CAS and ship railgun rounds strike the highest exposed surface on arrival. Strafing runs check each tile separately. Blast pressure can punch through an exterior deck from either side. Thresholds: glass 100, wooden roofing 150, other roofing and plain plating 200, reinforced glass and plain iron flooring 300. A newly breached deck absorbs half its threshold before vertical falloff. Protected hulls and indestructible tiles remain intact.

| System | Through an open vertical route |
|---|---|
| Blast | The first reachable opening seeds one weaker wave per new floor. Its initial power is `(remaining power − falloff) × 0.6`. A shared visited list prevents a return wave. |
| Flamer fire | A flame with at least two ticks and heat 6 after decay tries vertical spread once. The new flame gets half the remaining ticks and 60% heat, rounded down, and continues only in its travel direction. |
| Smoke and gas | Smoke-based clouds, including chemical and xeno variants, can spread up and down. A vertical step costs one radius unit. The same bloom cannot repeatedly fill its own tile. This describes cloud effects, not a full atmospheric pressure simulation. |
| Falling | Open space uses normal gravity, movement and impact rules. Flying, anchored or otherwise protected entities can behave differently. |

Solid floors and directional Z blockers stop these paths. Transparent glass alone does not open a route. A blast that destroys a roof can expose a new route.

**Area-generated buildings default to a three-tile support range.** Enabling `exterior_levels` also enables collapse unless you override the range. Manual landmarks keep their own setting (default `0`). A wall supports the tile directly above it. Support extends up to three steps north, east, south or west through connected floors, walls and roofing. Place load-bearing walls on each storey. Open space interrupts a span.

After damage, support is recalculated from the bottom up. If the last supporting wall is destroyed, the upper deck and its walls can fall away, taking the roof with them. A surviving wall within range can save a section. Players and loose items fall through the new openings. The ground level stays intact. Hull floors and indestructible tiles remain fixed and support their neighbours.

Ladder segments on collapsed tiles are removed before occupants fall. Segments on intact floors keep their remaining links.

Existing spans longer than the configured range keep their current reach until a closer support is added. Tiles with no path to a support stay in place until they first gain one. Check the load paths before publishing a map.

**Direct blast damage** also works without support simulation. Within an exterior footprint, heavy blasts (`EXPLODE_HEAVY`, 200) can breach upper roofing and ordinary `/turf/open/floor/plating`, including plating left by a wall destroyed in that blast. Hull floors are protected. From the street, a dark recess marks a hole flanked by intact surfaces on opposite sides. Demolished sections lose their shading. The actual hole remains open on the upper floor.

### Administration

#### Spawn a multi-Z DMM during a round

1. Prepare **one trusted `.dmm`**, two to four consecutive floors from Z1, within the current world width and height. Include real turfs and areas. Use unique machinery and transport IDs.
2. With `R_FUN`, choose **Debug → Map template - Upload → Normal**. Review validation errors. Upload stores the template.
3. Choose **Debug → Map template - Place**, select the uploaded file and confirm **Spawn**. Check the displayed dimensions and floor count.
4. Follow the admin message's **JMP** link to the center of the bottom level. Inspect the landing before sending players. Use ghost floor controls to check the other levels.

Multi-floor placement allocates isolated `Away` levels, centered independently of your current tile. They remain until restart. Single-level placement still uses your current location and can overwrite map content. Shuttle templates use a different workflow. Runtime loading does not select a ground map or replace EORD. Objects still initialize normally and may interact with global systems.

#### EORD rotation

**EORD** is end-of-round deathmatch; **EORG** is the internal template and folder name. Put each completed multi-floor arena in one of these locations:

- `_maps/modularmaps/EORG/<name>_z.dmm`, e.g. [four-floor Mansion](../_maps/modularmaps/EORG/cs_mansion_z.dmm).
- `_maps/modularmaps/EORG/multiz/<name>.dmm`, [directory guide](../_maps/modularmaps/EORG/multiz/README.md).

Use consecutive floors from Z1. Place `/obj/effect/landmark/deathmatch` on safe walkable tiles on any desired floor. Use `/area/deathmatch` or custom areas. Do not add a second EORG modular spawner. No map JSON or template subtype is required for these multi-floor files.

At startup each eligible single-floor template and discovered multi-floor file has equal weight. A selected multi-floor arena loads on its own connected CentCom levels. The original Admin Level marker loads a random 46×46 single-floor arena if no deathmatch spawns registered. Round end uses the previously registered locations. Runtime `Away` maps do not add EORD spawn points.

To force a test, temporarily enable this line in [`config/config.txt`](../config/config.txt), then restart:

```text
EORD_MULTIZ_MAP modularmaps/EORG/cs_mansion_z.dmm
```

Comment it out again to restore rotation. Keep drafts outside discovery paths.

### Implementation

1. **Map loading.** [`SSmapping.LoadGroup`](../code/controllers/subsystem/mapping.dm) parses bounds, creates level traits, allocates levels and centers the maps. The [level manager](../code/modules/mapping/space_management/zlevel_manager.dm) tracks connected stacks and plane offsets. Runtime [templates](../code/modules/mapping/map_template.dm) reserve all levels together before loading, then initialize atoms, modular maps, atmos machinery, weather, smoothing and minimaps.
2. **Connections.** Use `GET_TURF_ABOVE`, `GET_TURF_BELOW`, `get_step_multiz()` and `is_on_connected_level()` instead of assuming neighboring world Z numbers connect. [`get_multiz_shot_step()`](../code/modules/mapping/space_management/multiz_helpers.dm) checks `zPassOut` and `zPassIn` on both sides. Movement additionally uses `can_z_move()`, `zMove()` and `zFall()`.
3. **Rendering.** [Open space](../code/game/turfs/open/openspace.dm) exposes lower levels through transparent planes. The [exterior renderer](../code/modules/mapping/space_management/building_exterior.dm) builds surface images, samples upper lighting, groups viewers by camera Z once per tick and culls off-screen buildings. It shares roof snapshots and caches per-viewer sightlines. Tile changes invalidate geometry. Visibility checks filter hidden occupants and only mirror HUD images the viewer already has.
4. **Input and combat.** [Mouse helpers](../code/modules/projectiles/gun_helpers.dm) reverse the projection and correct lower-floor scaling. [Projectiles](../code/modules/projectiles/projectile.dm) resolve an open column to a surface, then check actual trajectory and collisions. A projected image never moves the target. [Crawler rendering](../code/modules/mob/living/carbon/xenomorph/wall_crawl.dm) ties the visible body to its moving shadow.
5. **Damage.** See [blast cells](../code/datums/autocells/explosion.dm), [fire](../code/modules/projectiles/guns/_shared_ammo_objects.dm), [smoke](../code/game/objects/effects/effect_system/smoke.dm) and [roof turfs](../code/game/turfs/roof_types.dm). Support changes use a delayed, deduplicated check so a batch of tile changes settles first.

### Verification

Build after DM changes. In PowerShell, with BYOND and the project's Node dependencies installed, adjust the executable path:

```powershell
$env:DM_EXE = 'D:\byond\bin\dm.exe'
node tools/build/build.js build
```

Use **Exterior Test Yard** as the ground map. The [runtime fixture](../_maps/map_files/exterior_test/stack_test.dmm) is a small three-floor test, not a playable colony. [Exterior tests](../code/modules/unit_tests/exterior_roof.dm) cover runtime loading, support loss, vertical effects, aiming, movement and openings. [EORD tests](../code/modules/unit_tests/mapping.dm) check rotation discovery and spawn isolation. The runtime exterior test skips other ground maps.

| Symptom | Check |
|---|---|
| No upper floor or no Look Up choice | Verify both link traits, a clear column above the viewer, and the actual camera location. |
| Building disappears in the yard | Check the painted patch or manual rectangle. A player inside it sees the ordinary map. |
| Roof floats or shifts twice | Align X/Y, include the roof in the height, remove manual visual offsets and check for duplicate landmarks. |
| Stair drops the player | Check `dir`, the opening above the last piece and the **next** upper tile. |
| Rope or crawler fails | Check facing, free hands/active rope, wall support, pulling, blocked air and occupied landing. |
| Roof stays up | Check the support range, hull protection, remaining support paths and initial support. |
| Mansion always loads | Check the active server's `EORD_MULTIZ_MAP` override. |
| Performance drops | Compare the same camera route with cutaways on/off. Check oversized footprints, overlapping projections, many visible effects and repeated tile changes. |

Before deploying, test with two live clients on different floors. Check cursor aim, lighting, crawler movement, fall damage, roof changes and camera return. Server tests alone cannot verify client rendering, physical key delivery or multiplayer frame rate.

---

[English](#english) · [Русский](#русский)

## Русский

**Игра, создание карт и загрузка связанных этажей**

Руководство для этой сборки TGMC. **Z1, Z2 и Z3 в примерах — локальные этажи внутри DMM**, снизу вверх. При загрузке сервер назначает им номера Z в игровом мире. В игре удобнее выбирать этаж относительно персонажа, в коде — пользоваться функциями перехода между связанными уровнями.

| Задача | Раздел |
|---|---|
| Смотреть, перемещаться и стрелять между этажами | [Управление](#управление) |
| Создать колонию или корабль | [Настройка карты](#настройка-карты) |
| Показать здание с улицы | [Отображение зданий](#отображение-зданий) |
| Добавить лестницы, лифт или трамвай | [Пути между этажами](#пути-между-этажами) |
| Сделать разрушаемую крышу | [Разрушения и распространение эффектов](#разрушения-и-распространение-эффектов) |
| Загрузить карту для события или добавить арену | [Администрирование](#администрирование) |
| Разобраться в коде или найти ошибку | [Как устроена система](#как-устроена-система) · [Проверка](#проверка) |

### Управление

В таблице указаны клавиши по умолчанию. Если вы меняли раскладку, найдите действие по английскому названию в настройках клавиш.

| Управление | Действие |
|---|---|
| **L** — Look Up | Нажмите и отпустите, чтобы смотреть вверх. Повторное нажатие вернёт камеру. Если вы смотрели вниз, первое нажатие вернёт вас на свой этаж. |
| **;** — Look Down | Удерживайте, чтобы смотреть вниз через прозрачную клетку или соседний проём. При отпускании камера вернётся, если вы не закрепили вид через Focus Level. |
| **Shift + колесо мыши** | Сменить направление взгляда или перейти между видимыми этажами здания. |
| **Ctrl + колесо мыши**, **Page Up / Page Down** | Попытаться переместиться вверх или вниз. Нужен доступный путь или подходящая способность. В BYOND клавиши могут называться `Northeast` и `Southeast`, действия — **Move Upwards / Move Downwards**. |
| **IC → Set Look Up Level** | Выбрать высоту для клавиши **L** или **Automatic (nearby roof)** — автоматический выбор ближайшей крыши. В списке доступны видимые сейчас этажи. |
| **IC → Focus Level** | Закрепить камеру на видимом этаже при движении. При потере обзора фокус сбрасывается. Для возврата выберите **My floor**. |
| **IC → Toggle Building Cutaways** | Включить или выключить вид внутрь здания через проёмы. Настройка индивидуальная. По умолчанию выключена, чтобы в изображении крыши не появлялись вырезы. |
| **Ghost.Follow → Z-Level Up / Z-Level Down / Choose Z-Level** | Переместить наблюдателя на связанный этаж с сохранением координат X/Y. |

При смене обзора перемещается камера. Персонаж и оружие остаются на своём этаже, и там же по вам могут попасть. Сплошное перекрытие закрывает обзор вверх. Чтобы посмотреть вниз, повернитесь к нужному проёму: игра проверяет и соседние клетки. Сквозь стекло можно видеть, хотя пройти через него нельзя.

#### Перемещение и бой

- **Верёвка:** держите её в активной руке и повернитесь к соседнему краю крыши или пола. Для подъёма нажмите **Page Up** или активируйте верёвку в руке. Для спуска повернитесь с края в сторону открытого воздуха и нажмите **Page Down**. Дальность — до двух этажей, время — две секунды на этаж. Нужны свободный проход по вертикали и незанятое место выхода. По диагонали забраться нельзя. Приоритет клавиш перемещения: лестница, верёвка в активной руке, реактивный ранец.
- **Снаряжение морпеха:** верёвки есть в разделе **Специализированное** оружейного автомата. Наденьте на спину обычный или тяжёлый реактивный ранец. Встаньте под открытым небом, повернитесь к выступу и нажмите **Page Up**, чтобы взлететь на первую доступную площадку впереди. Для спуска встаньте на краю, повернитесь наружу и нажмите **Page Down**. Лестница имеет приоритет. Чтобы выбрать конкретное место, используйте **Use jetpack** и цельтесь в видимую крышу или через проём в поверхность внизу. Учитываются запас топлива, перезарядка, дальность с учётом брони и столкновения.
- **Атака ксеноморфов сверху:** для Pounce или Charge цельтесь через проём в место приземления. Для Lunge у Warrior или Adrenaline Jump у Panther выберите видимую жертву, рядом с которой можно приземлиться. Струя и конус кислоты стекают с открытых краёв. Если обычный плевок Spitter достигнет выбранной клетки внизу, ни во что не попав по пути, там останется лужа кислоты.
- **Лестничный марш:** идите вдоль ступеней к верхней площадке. Для спуска шагните обратно в лестничный проём. В незащищённую шахту можно упасть.
- **Вертикальная лестница:** ЛКМ — подняться, ПКМ — спуститься. С предметом в руке те же кнопки позволяют перебросить его вверх или вниз. Перетащите лестницу на своего персонажа, чтобы заглянуть на другой этаж.
- **Лазание по стенам:** доступно Runner, Drone, Hunter, Sentinel, Spitter и Facehugger. Личинки не умеют лазать. Повернитесь к соседней стене и выберите **Alien → Climb Wall (Experimental)** или нажмите **Page Up**. Первое действие цепляет за стену, следующее поднимает. Двигайтесь вдоль стены, чтобы огибать углы с опорой. Один этаж занимает секунду. Для спуска с крыши повернитесь наружу, в сторону открытого воздуха, и нажмите **Page Down**. На твёрдом полу **Page Down** отпускает стену. Сначала перестаньте тащить других. Потеряв опору над пустотой, можно упасть.
- **С улицы:** цельтесь в видимого противника или поверхность на проекции крыши. Стрелять и бросать предметы можно без **L**. У ползущего по стене ксеноморфа можно целиться в видимое тело; тень показывает его положение внизу.
- **Сверху:** цельтесь через открытое пространство в землю или противника. Чтобы попасть в лежащего противника или добить ксеноморфа в критическом состоянии, цельтесь в его клетку. При выстреле дальше по линии огня сохраняется обычная защита лежащих целей. Пулям, лучам, плевкам, огню, броскам и доступным прыжкам ксеноморфов нужен свободный путь. Укрытия, стекло, дальность, точность, IFF и ограничения способностей продолжают действовать.

- **Chimera:** Blink позволяет переместиться на видимую площадку сверху, если над вами свободно, или вниз через проём. После успешного захвата Abduction возвращает вас и жертву на крышу. Если проход перекрыт или место старта разрушено, вернуться не получится.
- **Warlock:** цельтесь Psychic Crush в видимую крышу или вниз через проём. Предупреждение и урон распространяются на выбранном этаже. Во время подготовки способности проход между этажами должен оставаться открытым.

#### Артиллерия и сброс снабжения

Shift + клик через прицельный бинокль показывает X, Y и Z. Ctrl + клик в режиме дальномера передаёт все три координаты связанным орудиям. Для обычного, коленного и двуствольного миномётов, гаубицы и РСЗО этаж также можно выбрать на панели наведения или миникарте. Дальность и разброс рассчитываются по горизонтали.

Над орудием должно быть открытое небо. Снаряды и орбитальные удары попадают в верхнюю целую поверхность в точке падения. Через проём снаряд может попасть на этаж ниже. Ставьте маяки орбитального удара и снабжения и включайте антенну снабжения под открытым небом. На консоли снабжения этаж наземной карты можно выбрать вручную. Если при погрузке площадку перекроют или маяк сдвинется с выбранной клетки, доставка отменится.

#### AD-71E Blackfoot

При выключенных двигателях можно рулить клавишами движения. Тягач необязателен и ускоряет руление. В висении и горизонтальном полёте **Page Up / Page Down** поднимают или опускают аппарат на один связанный уровень. Для манёвра нужно свободное пространство 3×3. На уровне улицы аппарат остаётся в воздухе. Для посадки выберите **Land**.

Создайте `/obj/vehicle/sealed/blackfoot` на свободной площадке 3×3 на наземной карте. Базовая комплектация — пусковая установка Chimera и кормовой гранатомёт Hornet. Варианты `/minigun`, `/transport` и `/pararescue` отличаются кормовым модулем.

1. Перетащите персонажа на корпус. Пристегнитесь в кресле пилота на южном конце салона. **Навык управления крупной техникой 3** нужен только пилоту. Чтобы отстегнуться, используйте Resist. На земле нажмите на боковой выход.
2. В меню **Blackfoot flight controls** разложите крылья, запустите двигатели и взлетите (21 секунда). В висении управляйте движением клавишами направления. Расход топлива — три единицы в секунду. В горизонтальном полёте аппарат движется сам, расходует одну единицу в секунду и поворачивает по нажатию клавиш. Перед посадкой (18 секунд) перейдите в висение. Площадка должна оставаться свободной.
3. Включите прицел и стреляйте левой кнопкой мыши вперёд. Кормовой стрелок ведёт огонь назад при открытой рампе. В транспортном варианте можно пристегнуться к боковым поручням и стрелять из своего оружия. В спасательном варианте в режиме висения откройте рампу, выпустите трос и нажмите на рампу для спуска. При движении трос убирается.
4. Радар и прибор ночного видения расходуют общий заряд. Радар отмечает до 12 целей в радиусе 45 клеток на миникартах морпехов. Чтобы попасть по аппарату с земли, стреляйте по тени.
5. Для замены модуля примените подтип `/obj/item/blackfoot_module` к пустому аппарату со сложенными крыльями. Для перезарядки используйте подтип `/obj/item/blackfoot_ammo` на корпусе или кресле экипажа. Chimera принимает осветительные и фугасные снаряды. Для руления перетащите `/obj/structure/blackfoot_tug` на сложенный аппарат. Для заправки и зарядки поставьте его по центру `/obj/structure/blackfoot_pad` и нажмите на корпус.

Кабина и управление адаптированы под TGMC. Заправочная площадка совмещает насос и компьютер. Оружие использует эффекты боеприпасов TGMC, медицинские автоматы выдают наборы для лечения травм.

### Настройка карты

#### Первое здание: два этажа и доступная крыша

Откройте [Exterior Test Yard](../_maps/map_files/exterior_test/exterior_test.dmm) и его [JSON](../_maps/exterior_test.json). Для отдельного примера создайте DMM размером **31×31×3**. На всех этажах используйте одинаковые координаты.

| Локальный этаж | В пределах X=11–21, Y=12–20 включительно | Снаружи |
|---|---|---|
| Z1 | Первый этаж, `/turf/closed/wall` по периметру, вход, ступени. Закрасьте всю площадь, включая стены, зоной `/area/building_exterior`. | Уличное покрытие и уличная зона. |
| Z2 | Обычная зона второго этажа, пол и стены. Оставьте проёмы над ступенями. Поставьте вертикальную лестницу, например в `(16,16,2)`. | `/turf/open/openspace` в уличной зоне. |
| Z3 | Крыша `/turf/open/floor/roof`, в том числе над наружными стенами. Поставьте вторую часть лестницы в `(16,16,3)`. | `/turf/open/openspace` в уличной зоне. |

Если последняя ступень в `(14,15,1)` направлена на север, оставьте `(14,15,2)` открытой, а в `(14,16,2)` положите твёрдый пол для выхода. Не загромождайте проход мебелью. Там, где после снятия крыши должен остаться воздух, задайте кровле `baseturfs = /turf/open/openspace`. Для **прозрачного пола, по которому можно ходить**, используйте `/turf/open/floor/glass`. На нижнем этаже под игровой зоной должно быть реальное основание.

**Не сдвигайте верхние этажи на север в редакторе.** Визуальный сдвиг добавит рендерер. На каждом этаже разметьте внутренние и уличные зоны. Настройте питание, свет, погоду, потолок и цвет миникарты как обычно. Свойство потолка само по себе не создаёт физическую крышу.

#### Регистрация карты для загрузки в начале раунда

1. Сохраните `_maps/map_files/my_colony/my_colony.dmm`. Начните с `(1,1,1)`, нумеруйте этажи без пропусков.
2. Создайте `_maps/my_colony.json`:

```json
{
  "map_name": "My Colony",
  "map_path": "map_files/my_colony",
  "map_file": "my_colony.dmm",
  "traits": [{"Ground": true}, {"Ground": true}, {"Ground": true}],
  "height_autosetup": true
}
```

3. Добавьте тестовую запись в [`config/maps.txt`](../config/maps.txt):

```text
map my_colony
    minplayers 1000
endmap
```

4. Перезапустите сервер, чтобы он прочитал новую конфигурацию. Выберите **Server → Change Ground Map → My Colony** для следующего раунда. Высокий порог игроков взят из настроек тестового двора. Перед включением в обычную ротацию измените его. Для полноценной игры нужны также точки появления, цели, посадочные площадки и другие объекты выбранного режима.

На каждый физический этаж нужен один объект в `traits`. В `map_file` можно передать список файлов снизу вверх: `["ground.dmm", "upper.dmm", "roof.dmm"]`. При автоматическом связывании нижний уровень получает `Up`, средний — `Up` и `Down`, верхний — `Down`. Если отключить `height_autosetup`, оба конца каждого перехода придётся задать вручную. Не связывайте этажи с посторонними картами.

Для корабля посмотрите [Multi-Z Debugging](../_maps/multiz_debug.json) и его [DMM](../_maps/map_files/multiz_debug/multiz_debug.dmm). Для каждой палубы укажите `"Marine Main Ship": true`. Зарегистрированные корабли выбираются через **Change Ship Map**. [Green Hell](../_maps/medium_green.json) показывает наземную карту с тремя уровнями и разными свойствами этажей. Обычные зоны Green Hell сами по себе не включают проекцию фасадов.

### Отображение зданий

Выберите **один** способ для каждого здания. Оба используют реальные клетки на связанных этажах. Комнаты, стены, лестницы и крышу нужно разместить в редакторе.

#### Автоматическое определение по зоне

На самом нижнем этаже здания закрасьте его контур и внутреннюю площадь зоной `/area/building_exterior`. Другой вариант — включить определение у своей зоны в DM:

```dm
/area/my_colony/workshop
    name = "Workshop"
    outside = FALSE
    ceiling = CEILING_METAL
    exterior_levels = -1
    roof_support_range = 3
```

После добавления нового типа DM перекомпилируйте проект. Если создать подтип существующей зоны колонии, можно унаследовать её настройки освещения и питания. Зоны наследуют `roof_support_range = 3`. Чтобы отключить обрушение, задайте `0` во всех зонах здания.

| Параметр | Значение |
|---|---|
| `exterior_levels = 0` | По умолчанию у обычных зон. Автоматическое определение выключено. |
| `exterior_levels = -1` | Найти самый высокий непрерывный столб сплошных клеток над зоной. Открытый воздух прерывает столб. |
| `exterior_levels = 2` | Явно включить два уровня над первым этажом, считая крышу. Полезно, если выше есть другая конструкция. |
| `roof_support_range = 0` | Выключить расчёт опор. Положительное число задаёт дальность поддержки по горизонтали на каждом этаже. |

**В одном здании может быть несколько существующих зон.** Задайте `exterior_levels = -1` у каждой нужной зоны первого этажа, включая коридоры и наружные стены. Например, добавьте эти настройки в определения соответствующих комнат:

```dm
/area/my_colony/medical
    exterior_levels = -1

/area/my_colony/surgery
    exterior_levels = -1
```

Комнаты с общей границей на севере, юге, востоке или западе получают один фасад. Названия, питание, освещение и настройки миникарты каждой комнаты сохраняются. Соприкосновения по диагонали недостаточно. Для дворов и промежутков оставьте `exterior_levels = 0`. Ручной маркер фасада в связанном участке имеет приоритет над автоматическим определением.

Для всего здания используются наибольшая из найденных или заданных высот и максимальный `roof_support_range` среди его зон. Чтобы разделить соседние здания или крылья с крышами разной высоты, задайте `exterior_group = "hospital"` во всех комнатах одного здания и `exterior_group = "garage"` в другом. Зоны без имени группы объединяются с другими зонами без группы. Одинаковое имя не соединяет участки через промежуток. Система определяет границы при загрузке карты.

#### Прямоугольник с ручным маркером

Поставьте `/obj/effect/landmark/building_exterior` **один раз** в юго-западном углу нижнего этажа, на клетке угловой стены. В примере это `(11,12,1)`. Задайте переменные:

```dm
footprint_width = 11
footprint_height = 9
upper_levels = 2
roof_support_range = 0
```

Ширина отсчитывается на восток, глубина — на север. Наружные стены входят в размеры. `upper_levels` исключает первый этаж и включает крышу: один этаж с крышей = `1`, два = `2`, три = `3`. В ручной прямоугольник входят все клетки внутри него независимо от зон. Избегайте пересечений прямоугольников.

#### Что видит игрок

С улицы на нижнем уровне каждый следующий этаж отображается на одну клетку севернее предыдущего. Когда персонаж входит в контур здания или камера переходит на другой уровень, появляется обычный вид карты. У северной стены нависающая часть изображения становится полупрозрачной. Сплошной настил на верхнем уровне тоже отображается, за него можно зацепить верёвку.

Для непрерывного южного фасада ставьте стены одного материала друг над другом на одинаковых координатах X/Y. Для обычного металла используются [готовые спрайты](../icons/turf/walls/exterior_metal.dmi). Для армированных, деревянных, кирпичных и других совместимых стен рендер автоматически создаёт и кеширует секции фасада из средней полосы исходных спрайтов 32×32. Окна, смена материала и разрывы прерывают непрерывный участок. Если в DMI нет подходящих состояний для горизонтального соединения стен, сохраняется исходный вид.

### Пути между этажами

- **Лестничный марш:** `/obj/structure/stairs/multiz`. `dir` указывает направление подъёма. Расставьте ступени цепочкой в этом направлении. Над маршем оставьте открытый воздух, а на верхнем этаже на одну клетку дальше последней ступени — твёрдую площадку. `force_open_above = TRUE` может заменить клетку сверху; проверьте, что при этом исчезнет.
- **Обычные вертикальные лестницы:** ставьте `/obj/structure/ladder` на одинаковых X/Y на каждом участвующем этаже. Лестница может отобразить собственный проём в сплошном полу. Построенные в раунде лестницы соединяются отдельно от размещённых в редакторе.
- **Лестницы по ID:** у `/obj/structure/ladder/id_linked` задайте общий `id` и последовательные значения `height`, например `0, 1, 2`. У каждого маршрута должен быть свой ID. Такая лестница сама по себе не соединяет уровни для стрельбы и падения.
- **Лифт:** найдите `testvator` в тестовой карте корабля. Перенесите шахту, платформу, остановки, двери и управление целиком. Задайте одно уникальное значение в `specific_transport_id` маркера транспорта, `id` кнопок, `linked_elevator_id` панелей и индикаторов, `transport_linked_id` дверей лифта. Освободите шахту и проверьте выход на каждом этаже.
- **Трамвай:** используйте полную конструкцию с тестовой карты. Перенесите части платформы, навигационные и станционные маяки, рельсы, контроллеры, двери и питание. Проверьте каждую остановку. Маршрут трамвая сам по себе не создаёт связей между Z-уровнями.

### Разрушения и распространение эффектов

Локальные звуки распространяются между связанными этажами. Каждый этаж считается за три клетки расстояния. На каждом переходе проём у источника или слушателя сохраняет 80% громкости, сплошное перекрытие — 35%. Звуки, для которых учитываются стены, через перекрытие не проходят. Поиск обходного пути через удалённые лестницы не выполняется.

Авиация и корабельный рельсотрон поражают верхнюю открытую поверхность в момент попадания. При обстреле полосы каждая клетка проверяется отдельно. Взрыв может пробить перекрытие здания с любой стороны. Пороги мощности: стекло — 100, деревянная крыша — 150, прочая кровля и обычная обшивка — 200, армированное стекло и обычный железный пол — 300. При пробитии волна теряет половину порога до расчёта вертикального затухания. Корпусные и неразрушимые полы остаются целыми.

| Система | Поведение в открытом вертикальном проходе |
|---|---|
| Взрыв | Первый доступный проём запускает одну ослабленную волну на каждом новом этаже. Начальная мощность: `(оставшаяся мощность − затухание) × 0,6`. Общий список посещённых этажей предотвращает возврат волны. |
| Огонь огнемёта | После уменьшения времени горения огонь с остатком от двух тактов и жаром от 6 один раз пытается распространиться по вертикали. Новое пламя получает половину оставшихся тактов и 60% жара с округлением вниз. Дальше оно распространяется только в том же направлении. |
| Дым и газ | Облака на основе системы дыма, включая химические и ксеноморфные, распространяются вверх и вниз. Один вертикальный шаг расходует единицу радиуса. Одно облако не заполняет одну и ту же клетку повторно. Это механика облаков; давление всей атмосферы она не моделирует. |
| Падение | В открытом пространстве действуют обычные правила гравитации, движения и удара при падении. Летающие и закреплённые объекты могут вести себя иначе. |

Сплошные перекрытия и объекты, блокирующие проход по вертикали в соответствующем направлении, останавливают распространение. Прозрачное стекло не открывает проход. Пробитая взрывом крыша может открыть новый путь.

**Для зданий, определяемых по зонам, дальность поддержки по умолчанию — три клетки.** При включении `exterior_levels` автоматически включается и обрушение, если дальность не переопределена. У ручных маркеров собственная настройка (по умолчанию `0`). Стена поддерживает клетку прямо над ней и ещё до трёх клеток по соседним полам, стенам и кровле без диагоналей. Размещайте несущие стены на каждом этаже. Проёмы прерывают путь до опоры.

После разрушения опоры пересчитываются снизу вверх. Если уничтожить последнюю несущую стену, может обрушиться перекрытие вместе со стенами верхнего этажа, а за ними и крыша. Уцелевшая стена в пределах заданного расстояния может удержать часть здания. Игроки и незакреплённые предметы падают в образовавшиеся проёмы. Первый этаж сохраняется. Полы с `hull_floor` и неразрушимые клетки остаются на месте и поддерживают соседние клетки.

Секции вертикальной лестницы на обрушившихся клетках удаляются до падения игроков и предметов. На уцелевших этажах сохраняются остальные соединения лестницы.

Если на карте пролёт длиннее заданного расстояния, система сохраняет его исходную дальность до появления более близкой опоры. Полностью изолированные клетки остаются на месте, пока впервые не получат опору. Перед публикацией карты проверьте расположение несущих стен.

**Прямой урон от взрыва** действует и без расчёта опор. В пределах контура здания сильный взрыв (`EXPLODE_HEAVY`, 200) может пробить кровлю и обычный настил `/turf/open/floor/plating` на верхних этажах, включая настил под разрушенной тем же взрывом стеной. Полы с `hull_floor` защищены. С улицы пролом выглядит как тёмное углубление, пока с двух противоположных сторон есть целые секции. После их разрушения затемнение исчезает. На самом этаже проём остаётся открытым.

### Администрирование

#### Загрузка многоуровневой DMM во время раунда

1. Подготовьте **один проверенный файл `.dmm`** с двумя, тремя или четырьмя последовательными этажами от Z1. Размеры должны укладываться в ширину и высоту текущего мира. Укажите реальные клетки и зоны. Используйте уникальные ID механизмов и транспорта.
2. С правом `R_FUN` выберите **Debug → Map template - Upload → Normal**. Проверьте сообщения валидатора. На этом этапе шаблон сохраняется в списке.
3. Откройте **Debug → Map template - Place**, выберите загруженный файл и подтвердите **Spawn**. Перед подтверждением сверьте размеры и число этажей.
4. По ссылке **JMP** в сообщении администраторам перейдите в центр нижнего этажа. Проверьте место прибытия до переноса игроков. Остальные этажи осмотрите через меню наблюдателя.

Многоуровневая карта получает отдельные связанные уровни `Away`. Она размещается по центру независимо от вашей позиции и остаётся до перезапуска. Одноуровневый шаблон по-прежнему размещается у вашей текущей позиции и может перезаписать содержимое карты. Для шаттлов предусмотрен отдельный порядок загрузки. Загрузка во время раунда не меняет наземную карту и арену EORD. Объекты инициализируются как обычно и могут взаимодействовать с глобальными системами.

#### Ротация EORD

**EORD** — бой в конце раунда. **EORG** — внутреннее название шаблонов и каталога. Готовую многоуровневую арену сохраните одним файлом в одном из двух мест:

- `_maps/modularmaps/EORG/<название>_z.dmm`, например [четырёхуровневая Mansion](../_maps/modularmaps/EORG/cs_mansion_z.dmm).
- `_maps/modularmaps/EORG/multiz/<название>.dmm`, [описание каталога](../_maps/modularmaps/EORG/multiz/README.md).

Нумеруйте этажи без пропусков от Z1. На безопасных проходимых клетках нужных этажей поставьте `/obj/effect/landmark/deathmatch`. Используйте `/area/deathmatch` или свои зоны. Не добавляйте второй спавнер модульной карты EORG. Для этих многоуровневых файлов не нужны JSON и отдельный подтип шаблона.

При запуске каждый доступный одноэтажный шаблон и каждый найденный многоуровневый файл имеют одинаковый вес. Выбранная многоуровневая арена загружается на собственных связанных уровнях CentCom. Если точки появления не зарегистрированы, исходный маркер на Admin Level загружает случайную одноэтажную арену 46×46. В конце раунда используются уже зарегистрированные точки. Карты `Away`, загруженные в раунде, не добавляют точки появления EORD.

Для принудительного теста временно включите строку в [`config/config.txt`](../config/config.txt) и перезапустите сервер:

```text
EORD_MULTIZ_MAP modularmaps/EORG/cs_mansion_z.dmm
```

Чтобы вернуть обычную ротацию, снова закомментируйте строку. Храните черновики вне каталогов автоматического поиска.

### Как устроена система

1. **Загрузка карты.** [`SSmapping.LoadGroup`](../code/controllers/subsystem/mapping.dm) читает границы, назначает свойства этажей, выделяет уровни и центрирует карты. [Менеджер уровней](../code/modules/mapping/space_management/zlevel_manager.dm) хранит связи и смещения плоскостей отрисовки. При загрузке [шаблона](../code/modules/mapping/map_template.dm) во время раунда все этажи резервируются вместе. После размещения инициализируются игровые объекты, модульные карты, атмосферное оборудование, погода, сглаживание и миникарты.
2. **Связи.** Используйте `GET_TURF_ABOVE`, `GET_TURF_BELOW`, `get_step_multiz()` и `is_on_connected_level()`. Соседние номера Z в мире могут принадлежать разным картам. [`get_multiz_shot_step()`](../code/modules/mapping/space_management/multiz_helpers.dm) проверяет `zPassOut` и `zPassIn` по обе стороны перехода. Для перемещения также используются `can_z_move()`, `zMove()` и `zFall()`.
3. **Отрисовка.** [Открытое пространство](../code/game/turfs/open/openspace.dm) показывает нижние этажи через прозрачные плоскости. [Рендерер зданий](../code/modules/mapping/space_management/building_exterior.dm) создаёт изображения поверхностей, учитывает освещение верхних этажей, раз в игровой тик группирует зрителей по уровню камеры и пропускает здания за границами экрана. Состояние крыши общее для зрителей, линии видимости кэшируются отдельно для каждого. Изменение клеток сбрасывает кэш геометрии. Скрытые персонажи отфильтровываются, из HUD копируются только уже доступные зрителю значки.
4. **Ввод и бой.** [Обработка мыши](../code/modules/projectiles/gun_helpers.dm) переводит координаты проекции обратно на реальный этаж и учитывает масштаб нижних уровней. [Снаряды](../code/modules/projectiles/projectile.dm) находят поверхность под открытым столбом воздуха и проверяют реальную траекторию и столкновения. Проекция не перемещает цель. [Отрисовка ползущего ксеноморфа](../code/modules/mob/living/carbon/xenomorph/wall_crawl.dm) привязывает видимое тело к движущейся тени.
5. **Урон.** См. [волны взрыва](../code/datums/autocells/explosion.dm), [огонь](../code/modules/projectiles/guns/_shared_ammo_objects.dm), [дым](../code/game/objects/effects/effect_system/smoke.dm) и [клетки крыши](../code/game/turfs/roof_types.dm). Изменения опор запускают отложенную проверку. Несколько изменений за короткое время объединяются в один пересчёт.

### Проверка

После изменений DM соберите проект. В PowerShell при установленных BYOND и зависимостях Node укажите свой путь к компилятору:

```powershell
$env:DM_EXE = 'D:\byond\bin\dm.exe'
node tools/build/build.js build
```

Выберите **Exterior Test Yard** наземной картой. [Тестовая DMM](../_maps/map_files/exterior_test/stack_test.dmm) — небольшой трёхуровневый пример для загрузки в раунде. Для полноценной игры он не предназначен. [Тесты зданий](../code/modules/unit_tests/exterior_roof.dm) проверяют загрузку, потерю опоры, вертикальные эффекты, прицеливание, движение и проёмы. [Тесты EORD](../code/modules/unit_tests/mapping.dm) проверяют обнаружение арен и изоляцию точек появления. Тест загрузки здания во время раунда пропускается на других наземных картах.

| Проблема | Что проверить |
|---|---|
| Нет верхнего этажа или варианта в Look Up | Связь с обеих сторон, свободный столб над персонажем и фактическую позицию камеры. |
| Здание пропадает во дворе | Разметку зоны или границы прямоугольника. Внутри контура видна обычная карта. |
| Крыша висит отдельно или смещена дважды | Совпадение X/Y, включение крыши в высоту, отсутствие ручного смещения и лишних маркеров. |
| Игрок падает с лестницы | `dir`, проём над последней ступенью и **следующую** клетку верхнего этажа. |
| Не работает верёвка или лазание | Направление взгляда, активную руку, опору, перетаскивание, свободное пространство и занятость места выхода. |
| Крыша не падает | Дальность поддержки, тип кровли, `hull_floor`, оставшиеся пути к опорам и наличие опоры до разрушения. |
| Всегда загружается Mansion | Активную настройку `EORD_MULTIZ_MAP` в конфигурации сервера. |
| Падает производительность | Сравните один маршрут камеры с включёнными и выключенными вырезами. Проверьте слишком большие контуры, пересечения проекций, количество видимых эффектов и частые изменения клеток. |

Перед запуском на сервере проверьте карту с двух клиентов на разных этажах. Проверьте прицеливание мышью, освещение, движение по стенам, урон от падения, разрушение крыши и возврат камеры. Одних серверных тестов недостаточно для проверки изображения, нажатий клавиш и частоты кадров в сетевой игре.

[English](#english) · [Русский](#русский)
