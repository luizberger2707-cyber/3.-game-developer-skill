# Legends of the Fractured World — Godot project

This is the playable project folder for the 2D Metroidvania.

## Requirements
- Godot **4.3** or newer (the automated validation currently pins 4.3).

## Open the project
1. Download or clone this repository.
2. In Godot Project Manager, choose **Import**.
3. Select `game/project.godot`.
4. Run the project with F6/F5 or the Play button.

## Current controls
- **A / D** or **Left / Right arrows**: move
- **Space**: jump
- **J**: melee attack

## Current playable slice
- Veyr's movement includes acceleration, air control, coyote time and jump buffering.
- Melee combat has a short active hit window, cooldown and one-hit-per-swing target tracking.
- Veyr has health, temporary invulnerability and knockback.
- Ashen Crawlers patrol, damage the player on contact, take hits and briefly recoil.
- The HUD displays the player's health.

## Validation
A GitHub Actions workflow in `.github/workflows/godot-validation.yml` imports the project in headless Godot 4.3 and launches the main scene. A successful workflow run is the automated engine-level validation; it does not replace hands-on gameplay testing.

## Current limitations
- Art is still placeholder geometry.
- No checkpoint/save system yet.
- Player defeat currently restores health and returns Veyr to the initial position.
- This is the first playable slice, not the complete planned game.
