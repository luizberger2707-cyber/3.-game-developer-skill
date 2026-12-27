# LEGENDS OF THE FRACTURED WORLD

A 2D action Metroidvania built with Godot 4.3+.

## Open and run
1. Install Godot 4.3 or newer.
2. Clone or download this repository.
3. In Godot Project Manager, choose **Import** and select `game/project.godot`.
4. Run the project (F6/F5 or the Play button).

## Controls
- **A / D** or **Left / Right**: move
- **Space**: jump; press while sliding against a wall (or just after leaving one) to kick away from it; after unlocking the Return Wing in Sky City, press again in mid-air for a double jump
- **J**: melee attack
- **Shift**: dash; the dash also performs one short forward strike against enemies in its path
- **Q**: spend a healing charge
- **E**: interact with nearby characters, quest givers and the shrine
- **K**: open/close the quest journal
- **I**: open/close the inventory and review collected relics and fragments
- **M**: open/close the world map

## Implemented gameplay systems
- Veyr has responsive movement, variable jump, coyote time and jump buffering.
- Dash gives a short burst of movement and brief protection; its forward strike can hit each target once during the dash window and briefly knock common enemies back. Active Sky Sentinel guards and frontal Anchor Guard shields stop the strike's knockback, while a rear hit can break through the Anchor Guard's defense.
- Melee attacks use a timed hit window, cooldown and one hit per target per swing. The third combo hit deals bonus damage; an airborne finisher launches the target and rebounds Veyr upward to support aerial follow-ups.
- Healing charges restore health; collecting a Memory Shard restores one healing charge (up to the player's maximum).
- Common enemies have a 12% Memory Shard drop chance; elite archetypes have a 24% chance, adding a small recovery reward to combat without making every defeat drop loot.
- Every regional boss victory guarantees one Memory Shard at the arena location, giving the player a recovery reward for clearing a major encounter.
- Ashen Crawlers patrol the ground.
- Sky Sentinels can raise a brief, clearly telegraphed guard that blocks incoming hits; striking during its warning interrupts the defense.
- Anchor Guards periodically raise a directional shield after a visible wind-up. It blocks frontal strikes during the short guard window; a successful strike from behind breaks the shield and opens a punish window.
- Frost Rams commit to a slow, heavy charge; a direct collision during the lunge launches Veyr away and upward, while a head-on crash into arena geometry leaves the Ram staggered for 0.85 seconds; collisions from behind, with Veyr, or with floors and ceilings do not trigger the crash punish.
- Slag Walkers also use a distinct heavy lunge: a direct hit launches Veyr away and upward with a slightly lighter impact than the Frost Ram, making the two heavy archetypes feel different while preserving clear counterplay.
- A Slag Walker that crashes head-on into arena geometry during its heavy lunge is briefly staggered for 0.58 seconds; the Frost Ram keeps its longer 0.85-second crash recovery.
- Vellum Wisps can phase-step away from a strike on a cooldown, but their escape is checked against nearby collision so they do not intentionally blink through solid walls.
- Polarity Drones telegraph a magnetic lunge that pulls Veyr toward them at close range, changing how the player should time a dodge.
- Cinder Wisp is a flying ranged enemy that maintains distance, telegraphs an ember burst, and fires a visible projectile after a short wind-up. A successful hit interrupts the charge and forces a brief recovery; the ember is consumed by arena geometry and only damages a valid player target.
- Cinder Wisp ignores zero and negative damage values, so invalid hit events cannot restore its health or cancel its current attack.
- The Ashen Warden is the first boss, with a visible wind-up and charging attack.
- Veyr can parry ordinary boss projectiles with a correctly timed melee strike, sending them back toward their source; a successful return briefly staggers the boss and opens a counterattack window. Projectile impacts fade and shrink after collision, with their hitbox disabled immediately so a disappearing shot cannot hit twice. The Salt Archivist's Orb Return sends its signature projectile back to its owner after the outbound pass. Catching the returning orb interrupts the move and holds the Archivist in recovery for the full 1.35-second counterattack window; the returning projectile itself cannot damage Veyr.
- NPC conversations can start and turn in persistent journal quests; 28 questlines are currently catalogued.
- Quest progress can come from enemy defeats, boss victories, room discovery and collectible evidence.
- NPC dialogue previews the live quest, story description, objective progress and rewards; returning to a quest giver clearly signals when completed objectives are ready to claim. NPC markers show available, active and reward-ready quests with distinct pulse intensity and motion; reward-ready turn-ins are the most prominent. The journal displays each quest's story description, objective progress, fragment reward, relics and traversal abilities before turn-in. Collectible quest evidence pulses in the world, uses an identity color for its NPC, and displays that character's name during brief pickup feedback.
- The inventory panel (I) displays current health and healing charges alongside collected relics, fragment currency, and unlocked traversal abilities. It refreshes when player vitals change, an ability is unlocked, or a quest reward is claimed.
- The world map shows visited regions, discovered rooms, unlocked routes, awakened abilities, each guardian's defeat status, and global guardian completion.
- The Seraph of the Broken Lift uses a directional crosswind attack that pushes Veyr during its active window.
- Orun's "Vozes nas Cinzas" quest now includes the Cinder Wisp encounter in the Ashen World; defeating the wisp advances the objective.
- Regional boss victories are saved in world progression; revisiting a cleared region no longer respawns its guardian.
- Drowned Bell's Current Drift creates an undertow that draws Veyr toward the guardian while two delayed tidal eddies form; the pull strengthens in its second phase, can be escaped by moving decisively out of the current, and is weakened by Tide Pulse. The Frozen Hour's Ice Sweep leaves three staggered frost patches after its melee arc; a patch that connects briefly slows Veyr, with active dashes and damage-invulnerability providing counterplay. The slow lasts slightly longer and is modestly stronger in later phases. Both follow-ups have distinct warning colors and timing. The Fracture Twin's Delayed Mirror teleports away and leaves two staggered violet strike zones at its previous position.
- Defeating regional bosses can unlock traversal abilities; the Return Wing grants a mid-air double jump.
- Sealed route prompts read their requirements from the canonical region manifest and name the missing traversal ability; shortcut prompts clarify when either of two abilities is sufficient.
- Traversal abilities now also affect hazards: Thermal Core blocks lava-vent damage, Purifying Breath negates mire slowdown, Sand Veil weakens desert gusts, Gravitational Anchor stabilizes gravity rifts, Tide Pulse reduces both ordinary and cyclic ocean-current force, Reverse Tide reverses ordinary current fields as well as flood/ebb phases, Mycelial Step strengthens mushroom-spring launches, Resonance expands memory-shard pickup reach and displays a pulsing collection-field halo; shards already present in the room update immediately when the ability is unlocked, and Phase Key shortens spirit-platform downtime.
- Activating a Shrine restores all health and healing charges, grants a brief protection window, and saves a respawn point. Entering a new region also establishes its entrance as a fallback checkpoint until its Shrine is activated.
- Shrine visuals remember which shrine matches the saved respawn point, so revisiting a region still shows the active checkpoint instead of resetting every shrine's appearance.
- Checkpoint locations persist across scene changes and save/load; player state, region progression, quest progress and collected evidence are saved in separate `user://` configuration files.
- HUD displays health, healing charges, quest status and boss health.
- Boss encounter spawners subscribe to guardian signals before adding the boss to the scene tree, so the HUD receives the initial health value as soon as the encounter loads. Phase changes now create an expanding visual ring and announce the new phase in the regional HUD.

## Automated validation
GitHub Actions runs Godot 4.3 headlessly to import the project and launch the main scene. Check the Actions tab for the latest run. A successful headless run checks project loading and startup; it does not replace hands-on testing of controls, timing, balance, and level traversal.

## Current scope and honest status
This repository contains a growing playable foundation and connected progression systems, not the finished 15-region game. The remaining major production work includes completing and balancing region layouts, connecting and polishing all boss encounters, expanding enemy variety, secrets and endings, original art/animation/audio, accessibility, and release builds. Visuals in the current chapter are procedural placeholder shapes and should be replaced with a cohesive original art set before release.


- Boss hazard hitboxes are disabled as soon as their active window ends, preventing lingering collision during cleanup.
- Active boss arena hazards are also cleared when a guardian is defeated or advances to a new phase, preventing old attack patterns from damaging Veyr during victory and transition moments.


- During damage invulnerability, Veyr briefly flashes to communicate the protected window; incoming damage is clamped so negative values cannot restore health.


- Bosses take 22% more damage from rear strikes, rewarding players who reposition around an enemy; frontal hits remain unchanged.

- Common-enemy lunges now commit to the direction shown at the end of their warning; double-lunge enemies re-aim only during the second warning, giving Veyr a fair dodge window instead of mid-charge homing.
- Common-enemy wind-ups now display a forward-pointing attack marker, with distinct cool-color cues for the Polarity Drone and Frost Ram; the marker disappears when the lunge begins or when a hit interrupts the wind-up.

- Common enemies ignore zero or negative damage values, preventing invalid hit events from healing targets or interrupting their attack state.

- World-map shortcuts whose manifest gate lists abilities separated by a slash accept either listed traversal ability; the main route's single-ability gates remain individually locked.

- The world map labels alternate shortcut requirements as “one of” the listed abilities, so route hints match the actual gate logic.

- Boss wind-ups now commit to the direction shown when the warning begins; crossing behind the boss during the tell can dodge the attack instead of having its hitbox turn at the last moment.
- Boss area attacks now lock their target location when the warning begins; moving away during the tell avoids the delayed hazard pattern instead of having it silently follow Veyr.
- Ranged boss attacks also commit to their predicted aim when the warning begins; changing direction during the tell can evade the shot instead of making it turn at launch.
- Boss projectiles now spawn ahead along their committed aim vector, including upward and diagonal shots, rather than always appearing at the boss's horizontal side.
- Projectile visuals now rotate to match their travel direction, including signature returns; parried shots keep their distinct spinning cyan effect.
- Boss projectiles are consumed by solid level geometry on both outbound and return paths; returning shots pass through Veyr without damage but cannot travel through walls.

- A completed three-hit melee combo now breaks the active or winding-up shields of Sky Sentinel and Anchor Guard, opening a short stagger window; ordinary strikes and dash strikes still respect their guard rules.

- The Ancient Throne timed seal gate now tracks doorway occupancy: when its opening timer expires, it stays passable until Veyr has fully crossed, then safely reseals. This prevents the moving barrier from trapping the player.

- Discovering a room now emits a one-time progression event and displays its canonical name in the region HUD; revisiting a room does not repeat the discovery toast.

- The region HUD now reports quest starts, live objective progress, ready-to-claim milestones, and completed turn-ins, so quest progress is visible during exploration without reopening the journal.

- The world map now shows each visited region's exploration percentage and earned milestone count, and marks a region as 100% only after every listed room is discovered and its guardian is defeated. Quest completion toasts use the catalog's display name rather than an internal ID.

- Common enemies can drop 1–3 collectible fragments (52% chance for common archetypes, 78% for elite archetypes); collecting them adds currency to the persistent quest economy. Every regional guardian also guarantees a 12-fragment reward alongside its Memory Shard.

- Fragment pickups display a short floating "+N FRAGMENTOS" message when collected, while the inventory currency total updates immediately.

- Active checkpoint shrines now act as field vendors: for 8 fragments, Veyr can purchase one missing healing charge, with live affordability/capacity feedback and a persistent currency deduction.

- First-time discovery of each canonical room awards 2 persistent fragments. Additional one-time exploration milestones at 25%, 50%, 75% and 100% of a region award 5, 10, 15 and 25 fragments; the HUD announces each milestone and save data prevents repeat farming.

- Emerald Forest now hides a one-time collectible cache above the central canopy platform. Opening it permanently records the secret, awards 25 fragments and adds a Forest Seed relic to the inventory; revisiting cannot duplicate the reward.
- Newly collected relics refresh an already-open inventory immediately, and the world map reports the total number of discovered secret caches.

- Additional one-time caches now reward region-specific relics in the Bone Desert (Sandglass Fossil, 30 fragments), Frozen Mountains (Glacier Star, 35 fragments) and Lost Ocean (Drowned Pearl, 40 fragments). Their unique discovery IDs persist independently and cannot be farmed again.
- Finding the three regional caches unlocks Nima's follow-up quest, O Atlas das Coisas Perdidas, after her initial cartography quest. The regional HUD announces the discovered secret, fragment reward and relic name.
