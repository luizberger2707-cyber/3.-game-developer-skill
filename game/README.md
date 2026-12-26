# LEGENDS OF THE FRACTURED WORLD

A 2D action Metroidvania built with Godot 4.3+.

## Open and run
1. Install Godot 4.3 or newer.
2. Clone or download this repository.
3. In Godot Project Manager, choose **Import** and select `game/project.godot`.
4. Run the project (F6/F5 or the Play button).

## Controls
- **A / D** or **Left / Right**: move
- **Space**: jump
- **J**: melee attack
- **Shift**: dash
- **Q**: spend a healing charge
- **E**: interact with nearby characters and the shrine

## Current playable chapter: Kingdom of Ash
- Veyr has responsive movement, variable jump, coyote time and jump buffering.
- Dash gives a short burst of movement and brief protection.
- Melee attacks use a timed hit window, cooldown and one hit per target per swing.
- Healing charges restore health; the Memory Shard grants an extra charge.
- Ashen Crawlers patrol the ground.
- Cinder Wisp is a flying enemy that drifts and approaches the player.
- The Ashen Warden is the first boss, with a visible wind-up and charging attack.
- The Elder provides dialogue and the Memory Shard quest.
- The Shrine activates a checkpoint and restores health.
- Quest flags, boss defeat, checkpoint and player position are saved to `user://elyndra_save.cfg`.
- HUD displays health, healing charges, quest status and boss health.

## Automated validation
GitHub Actions runs Godot 4.3 headlessly to import the project and launch the main scene. Check the Actions tab for the latest run. A successful headless run checks project loading and startup; it does not replace hands-on testing of controls, timing, balance, and level traversal.

## Current scope and honest status
This repository now contains a playable first-chapter foundation, not the finished 15-region game. The remaining major production work includes the rest of Elyndra's regions, bosses, enemy families, NPC questlines, secrets, endings, original art/animation/audio, world map, accessibility, balancing and release builds. Visuals in the current chapter are procedural placeholder shapes and should be replaced with a cohesive original art set before release.
