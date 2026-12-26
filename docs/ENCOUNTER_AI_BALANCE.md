# Encounter AI, Boss Mechanics & Balance Specification
**Status: design-only.** Values below are initial tuning targets, not implemented stats. All values must be validated in playtests.

## 1. Combat rules and global tuning targets
- Player baseline health: 6 units; common enemy contact/attack damage: 1; elite attack: 1–2 with strong telegraph; boss signature attack: normally 1, never more than 2 without a generous escape window.
- Standard enemy time-to-defeat target: 2–5 successful basic hits; elite: 6–10; regional boss: 60–110 seconds for a first clear after learning, 35–70 seconds on repeat.
- Player attack recovery target: 0.22–0.38 s for light attacks; heavy attacks 0.55–0.85 s.
- Dash target: 0.18–0.24 s movement burst, 0.12–0.18 s protection, cooldown 0.45–0.7 s. Do not require dash through every attack.
- Healing should be interruptible only by major knockback, not tiny contact; heal animation 0.7–0.9 s with clear feedback.
- Enemy hitstun target: 0.12–0.25 s common, 0.08–0.15 s elite. Bosses resist stun except explicitly vulnerable windows.
- Avoid damage stacking: no more than one hit from the same hazard during a short contact window.
- Telegraphs: common 0.35–0.7 s; elite 0.55–0.9 s; boss 0.7–1.2 s. Large arena attacks can use longer tells.
- Every attack has a visible tell, active region, recovery and counterplay. Never hide damage in decoration.

## 2. Enemy AI archetypes
### Ground patrol
States: Patrol → Notice → Approach → Telegraph → Attack → Recovery → Return. Use a small leash so enemies do not chase through entire rooms. If knocked off a platform, recover or return to a safe spawn marker rather than falling into an inaccessible void.
### Flyer / hover pursuer
States: Hover → Align → Telegraph → Lunge/Projectile → Drift → Reposition. Maintain vertical spacing; do not hover directly over the player's head for prolonged periods. Projectiles have readable travel speed and do not track indefinitely.
### Armored sentinel
States: Guard → FacePlayer → WindUp → Strike → Exposed → Guard. Attacks cannot rotate instantly after wind-up. A successful counter should reward position and timing, not a mandatory weapon.
### Artillery
States: ChooseLane → AimCue → Fire → Cooldown → Relocate. Aim indicator should show the lane, but the projectile should not perfectly follow a moving player after firing.
### Burrower / ambusher
Show a disturbance cue before emerging. Never emerge directly beneath the player without a recovery option. Repeated ambushes must have a minimum spacing interval.
### Support / summoner
Summons are capped, clearly signaled and disappear when the summoner is defeated. Avoid infinite adds.
### Hazard creature
Its body is part of traversal; it should have stable cycles and safe platforms. Do not combine unseen hazard cycles with mandatory precision jumps.

## 3. Enemy tuning matrix
Use HP as a relative unit; starter weapon damage = 1.0.
- Small skirmishers (Sootling, Thorn Skipper, Brine Dart, Dune Skitter, Cloud Mote, Rime Fox, Magma Flea, Mireling, Cap Hopper, Petal Echo, Gearling, Abyssal Minnow, Mirrorling): HP 2–3, damage 1, low stagger resistance.
- Basic ranged/artillery (Sap Slinger, Fossil Archer, Coral Sentinel, Gale Sentry, Slag Thrower, Choir Shade, Rivet Drone, Tide Oracle): HP 3–4, damage 1, moderate cooldown between shots.
- Armored/elite (Coalback Brute, Barkbound Guard, Pressure Crab, Glass Scarab, Halo Warden, Icebound Monk, Obsidian Knight, Bog Tortoise, Gilled Knight, Oathbound Sentinel, Salt Golem, Anchor Husk): HP 6–9, damage 1–2, clear exposed windows.
- Environmental/control enemies (Bell Husk, Root Weaver, Lantern Tick, Lift Leech, Frost Bell, Vent Crawler, Spore Bellows, Kelp Snare, Magnet Mite, Paradox Eye): HP 3–5 or destructible objective, damage 1, threat is area control rather than durability.
- Special/late variants (Memory Wisp, Splitwalker, Phase Hound, Null Herald, Origin Remnant): HP 5–8, damage 1–2, use a single novel mechanic plus familiar pattern; avoid stacking multiple unreadable effects.

## 4. Boss encounter design sheets — regional anchors
All phase transitions use a short animation and a safe reposition window. Boss arena hazards are never activated without a tell.
1. **Ashen Warden** — Phase I: slow approach, two-step sweep, straight charge; punish after wall impact. Phase II: delayed charge feint and ember line; the floor glows before the line activates. Lesson: spacing and dash timing.
2. **Thornmother Vire** — P1: root sweep from one side, seed fan. P2: roots emerge in marked floor lanes; destroy pods to open safe platforms. Lesson: reading arena lanes.
3. **The Drowned Bell** — P1: expanding sound rings with visible ripple. P2: alternating ring heights and current drift. Counter by moving between safe pockets, not by attacking the bell constantly.
4. **Ossuary Colossus** — P1: arm slam and slow sweep. P2: fossil ribs reshape platforms; a clear dust cue marks falling debris. Lesson: using arena changes.
5. **Seraph of the Broken Lift** — P1: gust cones and landing dive. P2: rotating lift platforms and a delayed crosswind. Lesson: platform rhythm and patience.
6. **The Frozen Hour** — P1: freezes selected moving platforms after a frost tell. P2: resumes them in a different order; attacks remain paused during the transition. Lesson: planning around cycles.
7. **Cinder Sovereign** — P1: heated armor, vent burst. P2: cools after heavy attacks, exposing core; avoid standing on glowing basalt. Lesson: bait and punish.
8. **The Mire Matron** — P1: spore arcs and slow sweep. P2: floating pads drift; cleansing pools remain stable. Lesson: safe-zone recognition.
9. **Mycella, Shared Crown** — P1: two linked forms alternate simple attacks. P2: one form mimics the last attack with a delay; shared health bar. Dialogue choice changes the transition scene, not fairness.
10. **The Unwritten Bishop** — P1: resonance lines travel across floor glyphs. P2: stained-glass light panels rotate; bells create a brief counter pulse. Lesson: using environmental tools.
11. **Asha's Regret** — P1: a memory projection repeats a delayed dash. P2: two projections appear, but only one is original; original has a distinct core shimmer and sound cue. Lesson: observation.
12. **The Engine Regent** — P1: conveyor lane and gear sweep. P2: core exposed after a clearly telegraphed piston strike; arena movement pauses during the punish window. Lesson: timing and position.
13. **Leviathan of the Lost Port** — P1: current surge and tail sweep. P2: wreckage shifts after a warning creak; safe cover remains visible. Lesson: current redirection.
14. **The Fracture Twin** — P1: mirrored movement with consistent left/right rules. P2: swaps arena orientation only after a distinct screen-edge cue; no instant input reversal. Lesson: learning mirrored patterns.
15. **The Empty Regent** — P1: measured melee and spacing. P2: arena motifs from three regions appear in a fixed sequence. P3: the Regente offers a pause; the player chooses an ending branch through established story flags. Lesson: mastery and narrative agency.

## 5. Optional and late boss mechanics
16. **Bell-Eater:** sound pulse, short hop, exposed bell core after a missed pulse.
17. **Verdant Stag:** charge can break its own root barricade; cleanse route avoids lethal framing.
18. **The Salt Archivist:** rotating shelves and slow memory orbs; safe center lane.
19. **Dune Cartographer:** two arena layouts alternate after a sand spiral warning.
20. **Glasswing Matriarch:** aerial dive and wing gust; stable landing ledges remain.
21. **The White Ram:** charge puzzle with visible brittle walls; player can dodge without forcing a wall break.
22. **Forgeheart Twin:** two guardians alternate active states; inactive one is harmless.
23. **The Mask Collector:** mask changes are shown by silhouette and color-plus-symbol cue; one attack family per mask.
24. **The Capless King:** bounce arena; missed bounce has recovery platforms.
25. **Choir of One Hundred:** sound lanes form a readable rhythm; never overlap all lanes at once.
26. **The Namekeeper:** memory echoes create decoys; true target has a unique sound cue.
27. **D-0, First Automaton:** polarity puzzle and slow piston attacks; switch states have visible indicators.
28. **The Drowned Captain:** tilted deck shifts after a bell cue; no hazard during camera movement.
29. **The Unmade Veyr:** copies one equipped movement skill at a time, with a visible cooldown ring.
30. **Maera's Last Test:** three short rooms alternating traversal, combat and memory choice; checkpoint between rooms.
31. **The Anchorless:** arena toggles between stable/unstable with floor pattern warning.
32. **The First Architect:** geometric projectile patterns with open center lanes.
33. **The Root Beneath Roots:** large roots sweep in marked lanes; spores reveal safe pockets.
34. **The Tide Without Shore:** current direction changes after a long audible cue; safe eddies are fixed.
35. **The Furnace That Remembers:** familiar heat cycles combine, but never more than two at once.
36. **The Silent Choir:** floor glyphs preview sound waves; player can silence one source to simplify the pattern.
37. **The Fourfold Sentinel:** four short phases, each with a checkpoint and one previously taught mechanic.
38. **The Hollowed Maera:** emotional encounter built around avoiding echoes and choosing when to stop attacking; no sudden punishment.
39. **The Prime Anchor:** spacious arena tests traversal powers one at a time before combining two.
40. **The Regente Vazio, Forma da Origem:** final optional true-form sequence; familiar tells are strengthened, not replaced by random attacks.

## 6. Boss reward and difficulty standards
- Bosses should take 3–6 attempts for a typical first-time player, with difficulty options widening telegraphs and reducing damage rather than changing story access.
- Retry route target under 20 seconds from checkpoint.
- Optional boss reward should be a technique, lore, shortcut or cosmetic, not mandatory progression.
- No boss can require a rare consumable or a single specific weapon.
- Provide a practice/observation opportunity before the hardest version of a pattern.
- Track death location and attack source in debug logs to support tuning, never expose debug overlays in release builds.
