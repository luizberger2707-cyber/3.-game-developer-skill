# Art, Animation, Audio & Production Bible
**Status: pre-production direction only.** No final assets, music or sound effects are included by this document.

## 1. Visual identity
**Core art direction:** hand-crafted 2D fantasy with painterly environmental layers, crisp gameplay silhouettes and restrained luminous accents. The world is melancholic but not uniformly bleak; each region has a distinct emotional temperature.
**Camera:** 2D side view; gameplay camera prioritizes readable platforms and threats. Background parallax uses 3–5 depth layers, with foreground silhouettes never obscuring hazards.
**Palette logic:** region palettes can vary, but interactables use a consistent shape language and secondary outline/brightness cue. Never rely on color alone.
**Lighting:** local light sources tell stories and guide navigation. Boss attack cues use a separate, consistent visual grammar.
**UI:** minimal, diegetic-inspired but high-contrast; readable at 720p and scalable to larger resolutions.

## 2. Veyr model sheet requirements
- Front, side, back and three-quarter views.
- Gameplay silhouette at 32, 48 and 64 pixel character heights.
- Core states: idle amber, damage warning, healing, ability activation and low-health state; each also needs shape/animation cues.
- Palette and material notes for ceramic plates, cloth mantle and core.
- No facial micro-detail that disappears at gameplay scale.
- Weapon grip and attack silhouette checked for all ten weapon styles.

## 3. Animation list and quality bar
Veyr: idle (2 variants), walk, run, start, stop, turn, jump start, rise, apex, fall, land, dash start/loop/end, wall contact, light attack (3-hit set), heavy attack, hurt, knockback, heal, interact, swim, climb, ability cast, death, respawn, victory.
Common enemy: idle, locomotion, notice, wind-up, attack, recovery, hit, defeat. Each enemy family can reuse a rig only if silhouette and timing remain distinct.
Boss: intro, phase transition, all attack tells, active attacks, recovery, stagger, defeat and optional rematch intro. Boss telegraphs must be visible even when partially off-center.
NPC: idle, talk, gesture, quest reaction, shop interaction and post-quest state.
Animation timing should use clear anticipation/active/recovery, with hitboxes aligned to active frames. Animation must not be used as the sole indicator for accessibility-critical states.

## 4. Environment art kits
Every region needs: modular floor/wall/ceiling tiles, foreground trims, background layers, landmarks, doors/gates, checkpoint, breakable object, secret tell, interactable, hazard, ambient particles and room transition treatment.
Regional visual signatures:
- Cinzas: charcoal stone, ember motes, bell metal and collapsed masonry.
- Floresta: layered foliage, root arches, translucent spores, lantern plants.
- Abismo: dark water gradients, coral silhouettes, bubble trails, pressure glass.
- Deserto: fossil shapes, wind-carved stone, glass reflections, moving sand sheets.
- Cidade: suspended architecture, cables, cloud banks, brass lifts.
- Montanhas: ice planes, aurora bands, warm cave pockets, frost particles.
- Vulcão: basalt, cooling cracks, heat distortion, safe vent markers.
- Pântano: reed silhouettes, reflective pools, mask charms, spore lanterns.
- Cogumelos: varied cap silhouettes, mycelium bridges, soft glow and bounce surfaces.
- Catedral: stained glass, stone tracery, dust shafts, resonance glyphs.
- Jardim: translucent petals, memory trees, soft reflections, spectral pathways.
- Império: gear silhouettes, ceramic conduits, conveyors, magnetic tracks.
- Oceano: shipwreck shapes, kelp forests, salt crystal, current ribbons.
- Dimensão: layered geometry, mirrored architecture, phase outlines, horizon shifts.
- Trono: monumental forms assembled from motifs of all prior regions; visual restraint around the final arena.

## 5. VFX language
- Traversal abilities: short, directional effects that clarify movement path and end position.
- Player damage: brief hit flash and clear knockback; optional reduced-flash mode.
- Enemy attacks: telegraph shape persists long enough to read; active effect differs in shape from decorative particles.
- Boss phase change: arena lighting shift and distinct audio motif, never an unannounced damage event.
- Secrets: two-step reveal (subtle clue then confirmation) to reward attention without visual clutter.
- Screen shake is low by default, adjustable to zero.

## 6. Audio identity
Music is adaptive by region and encounter state, with shared melodic fragments that reveal the world connection.
- Cinzas: low strings, distant bell, restrained metallic resonance.
- Floresta: woodwinds, soft plucked strings, insect rhythm.
- Abismo: muffled choir, deep water pulses, sparse high tones.
- Deserto: frame drums, breathy wind, glass harmonics.
- Cidade: brass, harp, airy choir and mechanical lift rhythm.
- Montanhas: glassy strings, soft percussion, aurora-like sustained tones.
- Vulcão: deep brass, industrial percussion and cooling-metal resonance.
- Pântano: wet percussion, bowed strings and distant reed calls.
- Cogumelos: playful plucked strings, wood percussion and soft choir.
- Catedral: organ-like synth, choir and long stone reverb.
- Jardim: piano, strings and breathy choir.
- Império: rhythmic mechanical percussion and brass ostinatos.
- Oceano: deep ambient tones, broad orchestral swells and sonar-like motifs.
- Dimensão: shifting meter, reversed motifs and layered familiar themes.
- Trono: main theme returns in altered arrangements according to ending.

### Sound effects
Required categories: footsteps by surface, landing, jump, dash, attack swing, hit confirmation, damage, heal, interact, UI confirm/cancel, checkpoint, secret reveal, door/gate, enemy notice/attack/recovery, boss phase and defeat, water/heat/wind machinery, NPC voice texture and room ambience.
Mix priorities: player action feedback > enemy attack cues > dialogue/subtitles > music > ambience. Duck music slightly during critical telegraphs and dialogue. Every gameplay-critical audio cue must have a visual counterpart.

## 7. Asset pipeline and naming
- Use consistent names in the form region_room_asset_state_version.
- Keep source files separate from exported game assets.
- Document license/source for every external asset; prefer original commissioned or generated assets with clear rights.
- Export sprite sheets with fixed frame dimensions and pivot conventions.
- Maintain a visual reference sheet per region and an animation timing sheet per character.
- No final asset is accepted without checking it at native gameplay scale.

## 8. Production quality gates
1. Greybox traversal is fun before final art.
2. Veyr silhouette reads at smallest target size.
3. Every enemy attack is readable without relying on color.
4. Boss telegraphs are readable against every arena background.
5. Music loops without audible seams; transitions preserve mood.
6. Sound cues are distinct at normal laptop speakers and headphones.
7. Accessibility settings cover flashes, shake, subtitles, text size and remapping.
8. Performance is measured with a full room of effects, not an empty scene.
