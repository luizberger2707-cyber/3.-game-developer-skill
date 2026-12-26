# Characters, Bestiary & Boss Compendium
**Status:** Design-only roster. Names, stats, attacks, art, AI and encounters are not yet implemented.
**Content targets:** 25 important NPCs, 80 regular enemy variants and 40 boss encounters.

## 1. Core cast and 25 important NPCs
Each NPC has a purpose beyond exposition. Quest states must persist, and optional arcs must never block the critical path.

1. **Maera, a Arquiteta Dissidente** — appears through recordings and memory echoes; created Veyr to make an independent choice possible. Arc reveals the origin of the Coração-Âncora.
2. **Ancião Orun** — first hub guide in the Reino das Cinzas; teaches the first memory quest and later questions the player's decisions.
3. **Nima, a Cartógrafa** — maps rooms and sells map markers; moves between hubs as shortcuts open.
4. **Talo, o Ferreiro** — upgrades weapons with ore; asks for regional forge patterns.
5. **Sera, a Guardiã do Braseiro** — maintains the first checkpoint network; her arc concerns rebuilding without restoring the old hierarchy.
6. **Iven, o Mensageiro** — carries notes between regions; can reveal alternate routes and optional NPC reunions.
7. **Aru, a Jardineira** — Floresta Esmeralda; studies the Raiz-Mãe and offers the first environmental side quest.
8. **Vell, o Vigia das Lanternas** — forest lookout; gives clues to hidden paths through visual landmarks.
9. **Mira, a Mergulhadora** — Abismo Submerso; teaches pressure-door symbols and tracks the lost archive.
10. **Dagan, o Guardião de Sal** — protects the drowned archive; his trust changes a late-game shortcut.
11. **Kesh, a Cartógrafa Nômade** — Deserto dos Ossos; maps shifting dunes and sells storm clues.
12. **Oruun, o Vidreiro** — makes lenses for light puzzles; his shop moves to Cidade Celestial.
13. **Elyra, a Mensageira do Zênite** — Cidade Celestial; exposes the council's hidden energy cost.
14. **Irmão Cael** — Montanhas Congeladas; preserves the frozen hour and can choose to release it.
15. **Bram, o Mineiro** — Montanhas/Vulcão; requests help reopening safe mining routes.
16. **Vaska, a Mestra da Forja** — Vulcão Eterno; weapon specialist with a quest about the first fire.
17. **Lume, a Curandeira do Brejo** — Pântano; identifies the source of the corruption and helps cleanse safe zones.
18. **Pip, o Coletor Micelial** — Reino dos Cogumelos; cheerful trader whose memories are split across mushroom rings.
19. **Rainha Mycella** — political leader of the fungal realm; can preserve individuality or choose a voluntary shared memory ritual.
20. **Iria, a Arquivista** — Catedral Esquecida; reconstructs the erased history of the Arquitetos.
21. **Noam, o Cantor de Ecos** — cathedral musician; unlocks resonance clues and optional echo chambers.
22. **Asha, a Jardineira de Almas** — Jardim das Almas; helps residents let go of repeating memories.
23. **D-7, o Autômato Desligado** — Império Mecânico; can become a travelling helper if its identity is restored.
24. **Capitã Thessa** — Oceano Perdido; leads a crew seeking the truth about the sea's memory.
25. **O Regente Vazio** — antagonist; speaks through statues before the final region and confronts Veyr at the Trono dos Antigos.

### NPC state model
Use explicit states: Unmet → Introduced → QuestAvailable → QuestActive → QuestResolved → Epilogue. Branching NPCs may have mutually exclusive resolution flags, but never silently disappear. Dialogue must reflect boss outcomes, major choices and region states. Shops and services remain accessible through at least one hub after their region changes.

## 2. Regular enemy bestiary — 80 variants
Enemy roles: **Skirmisher** pressures movement; **Sentinel** controls space; **Artillery** creates readable ranged lanes; **Hazard** changes traversal; **Support** buffs or summons. Every attack needs anticipation, a clear hitbox and a recovery opportunity.

### Reino das Cinzas (1–6)
1. Ashen Crawler — slow ground patrol; basic approach lesson.
2. Cinder Wisp — hovering pursuer; teaches vertical awareness.
3. Sootling — tiny fast flanker; low health, short telegraph.
4. Bell Husk — stationary sound pulse; safe zones between pulses.
5. Coalback Brute — armored front, vulnerable after a heavy stomp.
6. Ember Moth — drifting projectile pattern; avoidable without dash.

### Floresta Esmeralda (7–12)
7. Thorn Skipper — jumps between roots.
8. Sap Slinger — fires sticky arcs that briefly slow.
9. Barkbound Guard — shielded walker with a clear rear opening.
10. Lantern Tick — clings to ceilings and drops when approached.
11. Root Weaver — creates temporary root walls.
12. Bloom Stag — charging herbivore; can break its own barriers.

### Abismo Submerso (13–18)
13. Brine Dart — fast swimmer in straight bursts.
14. Gloom Jelly — slow floating contact hazard.
15. Coral Sentinel — fires aimed coral shards.
16. Trench Lurker — hides in silt, reveals itself with bubbles.
17. Pressure Crab — creates a short-range pressure wave.
18. Echo Ray — glides in repeated arcs, leaving a visible wake.

### Deserto dos Ossos (19–24)
19. Dune Skitter — burrows between marked sand patches.
20. Fossil Archer — fires a slow, high-contrast bone bolt.
21. Glass Scarab — rolls along slopes and rebounds from walls.
22. Dust Wraith — fades before a predictable dash.
23. Ribcage Stalker — patrols fossil tunnels.
24. Sunspoke Drone — rotates a beam with a safe gap.

### Cidade Celestial (25–30)
25. Cloud Mote — drifts in wind lanes.
26. Brass Courier — quick ground runner.
27. Gale Sentry — pushes the player with visible gust cones.
28. Lift Leech — clings to moving platforms.
29. Halo Warden — rotating shield with timed opening.
30. Skyglass Harrier — dive attack with a long landing recovery.

### Montanhas Congeladas (31–35)
31. Rime Fox — feints then leaps.
32. Icebound Monk — slow staff sweep.
33. Shard Beetle — rolls on ice, vulnerable after impact.
34. Frost Bell — emits a chill ring with a clear radius.
35. Glacier Ram — charge that can crack marked brittle walls.

### Vulcão Eterno (36–41)
36. Magma Flea — hops between safe basalt patches.
37. Furnace Hound — short pursuit, pauses after pounce.
38. Slag Thrower — lobs slow molten clumps.
39. Vent Crawler — emerges from marked vents.
40. Obsidian Knight — heavy guard with a readable overhead strike.
41. Pyrewing — flying sweeper that leaves temporary warm air currents.

### Pântano dos Condenados (42–46)
42. Mireling — moves through shallow pools.
43. Spore Bellows — releases a visible expanding cloud.
44. Reed Stalker — hides among reeds but disturbs them before attacking.
45. Bog Tortoise — slow armored hazard.
46. Lantern Leech — drains temporary energy only while attached; easy to dislodge.

### Reino dos Cogumelos (47–51)
47. Cap Hopper — bounces along fungal platforms.
48. Mycelium Caster — sends a crawling spore wave.
49. Puffball — inflates, then releases a harmless knockback puff.
50. Ring Guardian — circles a fixed point before diving.
51. Gilled Knight — shielded duelist with a clear counter window.

### Catedral Esquecida (52–57)
52. Choir Shade — creates a visible sound lane.
53. Glass Acolyte — refracts projectiles off stained glass.
54. Reliquary Mimic — disguised chest with environmental tells.
55. Bell Keeper — slow area pulse.
56. Ink Scribe — draws temporary floor hazards.
57. Oathbound Sentinel — patrols in pairs with alternating attacks.

### Jardim das Almas (58–62)
58. Petal Echo — repeats a delayed copy of its own movement.
59. Mourning Dove — dives along a marked arc.
60. Memory Wisp — mirrors a simple player action after a delay.
61. Rooted Remnant — anchored ranged attacker.
62. Pale Gardener — tends hostile memory flowers.

### Império Mecânico (63–68)
63. Gearling — small rolling machine.
64. Rivet Drone — fires a short burst with a visible aim line.
65. Conveyor Brute — pushes the player while advancing.
66. Magnet Mite — changes nearby metal platform polarity.
67. Clockwork Hound — patrols, then lunges on a rhythm.
68. Foundry Walker — heavy machine with exposed cooling vents after attacks.

### Oceano Perdido (69–73)
69. Abyssal Minnow — schools in predictable waves.
70. Kelp Snare — stationary reach hazard.
71. Salt Golem — slow armored guardian.
72. Wreck Diver — patrols wreckage and uses buoyancy bursts.
73. Tide Oracle — creates a current lane that can be redirected.

### Dimensão Fragmentada (74–77)
74. Mirrorling — copies the player's last direction after a pause.
75. Phase Hound — alternates between solid and spectral states.
76. Paradox Eye — tracks the player with a slow sweeping beam.
77. Splitwalker — creates a temporary decoy with distinct visual distortion.

### Trono dos Antigos (78–80)
78. Anchor Husk — protects a fixed zone with rotating fragments.
79. Null Herald — telegraphs a short silence field that disables abilities briefly.
80. Origin Remnant — elite hybrid that combines familiar patterns, never unseen attacks.

## 3. Boss roster — 40 encounters
Boss rules: each major attack is telegraphed by animation + sound + arena cue; every phase has a safe learning window; damage never depends on invisible hitboxes. Optional bosses grant lore, upgrades or shortcuts, not mandatory keys. Bosses 1–15 are regional anchors; 16–30 are optional/branching encounters; 31–40 are late-game rematches, guardians and finales.

### Regional anchor bosses (1–15)
1. **Ashen Warden** — Reino das Cinzas; teaches spacing and dash timing. Phase 2 adds a delayed charge; arena has a safe central lane.
2. **Thornmother Vire** — Floresta; root sweeps and seed bursts; destroy marked pods to open safe space.
3. **The Drowned Bell** — Abismo; sound rings travel through water; use current pockets to reposition.
4. **Ossuary Colossus** — Deserto; slow fossil limbs reshape the arena; openings follow each slam.
5. **Seraph of the Broken Lift** — Cidade; wind lanes and rotating platforms; attacks are aligned to platform rhythm.
6. **The Frozen Hour** — Montanhas; pauses and resumes moving hazards; visual frost tells signal every freeze.
7. **Cinder Sovereign** — Vulcão; cycles between heated and cooled armor; vents create counter windows.
8. **The Mire Matron** — Pântano; spore clouds and floating platforms; cleansing pools remain safe.
9. **Mycella, Shared Crown** — Cogumelos; split forms share one health pool; optional dialogue can soften phase transition.
10. **The Unwritten Bishop** — Catedral; resonance waves and light panels; the player can use the arena's bells.
11. **Asha's Regret** — Jardim; memory projections repeat attacks with delays; identify the original.
12. **The Engine Regent** — Império; conveyor lanes, gear rotation and exposed core windows.
13. **Leviathan of the Lost Port** — Oceano; current patterns and wreckage cover; no forced damage during camera transitions.
14. **The Fracture Twin** — Dimensão; mirrored and inverted patterns with consistent visual rules.
15. **The Empty Regent** — Trono; three-part duel testing movement, defense and restraint; final outcome depends on prior choices, not a last-second morality prompt.

### Optional and regional side bosses (16–30)
16. **Bell-Eater** — hidden under the first bell tower; sound pulses and a secret shortcut.
17. **Verdant Stag** — forest grove; a non-hostile creature corrupted by a root node; cleanse or defeat.
18. **The Salt Archivist** — drowned archive; memory projectiles and rotating shelves.
19. **Dune Cartographer** — moving tomb; arena shifts between two readable layouts.
20. **Glasswing Matriarch** — celestial undercity; aerial pattern with safe landing platforms.
21. **The White Ram** — frozen pass; charge puzzle with brittle walls.
22. **Forgeheart Twin** — volcano side chamber; two linked guardians with alternating vulnerability.
23. **The Mask Collector** — swamp; uses masks to change a single clearly signaled attack style.
24. **The Capless King** — mushroom ring; bounce-based encounter with optional no-hit challenge reward.
25. **Choir of One Hundred** — cathedral crypt; several small voices form one readable pattern.
26. **The Namekeeper** — soul garden; memory choice changes dialogue, not access to the main route.
27. **D-0, First Automaton** — mechanical prototype vault; teaches magnet polarity.
28. **The Drowned Captain** — ship graveyard; current and deck tilt mechanics.
29. **The Unmade Veyr** — optional dimension echo; mirrors equipped abilities with clear cooldown tells.
30. **Maera's Last Test** — memory vault; traversal and combat exam, reward is lore and a cosmetic memory aura.

### Late-game guardians and rematches (31–40)
31. **The Anchorless** — optional guardian in the Fracture; alternates stable and unstable arena states.
32. **The First Architect** — hidden cathedral chamber; slow geometric patterns and resonance counters.
33. **The Root Beneath Roots** — deep forest; large-scale arena with safe zones revealed by spores.
34. **The Tide Without Shore** — optional ocean depth; current reversal mastery.
35. **The Furnace That Remembers** — volcanic rematch; combines earlier heat patterns.
36. **The Silent Choir** — endgame cathedral rematch; attacks are shown by floor glyphs and light.
37. **The Fourfold Sentinel** — four-part gauntlet in the dimension; checkpoint between phases.
38. **The Hollowed Maera** — optional memory confrontation; resolves her arc without declaring her evil.
39. **The Prime Anchor** — pre-finale guardian; tests all major traversal abilities in a spacious arena.
40. **The Regente Vazio, Forma da Origem** — true-final encounter available after the memory vault; a final test of learned patterns and the player's chosen resolution.

### Boss reward principles
- Regional anchors grant a story sigil or open a route; the actual traversal ability is found in a nearby designed reward room, never dropped in the middle of an untelegraphed fight.
- Optional bosses grant weapon techniques, health/charge upgrades, lore or shortcuts.
- Rematches reward mastery cosmetics and codex entries, not mandatory progression.
- Retry point is always close; boss runbacks should be short and safe.
