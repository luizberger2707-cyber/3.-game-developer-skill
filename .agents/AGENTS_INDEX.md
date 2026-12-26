# Specialist Agent Roster — LEGENDS OF THE FRACTURED WORLD

These 16 files define reusable specialist roles and working instructions. They are **not 16 autonomous processes running in the background**. The orchestrator can consult/invoke the relevant role instructions during a task; actual parallel execution depends on the tools and runtime available at that time.

## The 16 specialists
1. [Game Director & Orchestrator](agents/game-director.md)
2. [Metroidvania Systems & Progression Architect](agents/systems-progression.md)
3. [World & Level Designer](agents/world-level.md)
4. [Player Movement Specialist](agents/player-movement.md)
5. [Combat & Game-Feel Designer](agents/combat-design.md)
6. [Boss Encounter Designer](agents/boss-encounters.md)
7. [Enemy AI & Encounter Designer](agents/enemy-ai.md)
8. [Narrative Director & Lore Editor](agents/narrative-director.md)
9. [NPC, Dialogue & Quest Designer](agents/quest-npc.md)
10. [Art Director & Visual Consistency Lead](agents/art-director.md)
11. [Character & Animation Director](agents/character-animation.md)
12. [Environment Art & World-Building Artist](agents/environment-art.md)
13. [VFX, Lighting & Readability Specialist](agents/vfx-lighting.md)
14. [Composer & Sound Designer](agents/audio-music.md)
15. [UI/UX & Accessibility Designer](agents/ui-accessibility.md)
16. [Godot Technical Lead, QA & Release Engineer](agents/godot-tech-qa.md)

## Collaboration protocol
- Game Director owns scope and resolves cross-discipline conflicts.
- Systems, World/Level and Narrative roles approve progression, geography and canon changes together.
- Movement, Combat, Boss and Enemy AI roles review every combat/traversal feature that affects player fairness.
- Art, Animation, Environment, VFX and Audio roles share a common visual/audio readability target.
- UI/Accessibility reviews every player-facing system.
- Godot Tech/QA reviews architecture and validates implementation; human playtesting remains required.
- A change is accepted only when its design is documented, implementation is reviewed (if authorized), and tests/playtests provide evidence.

## Activation rule
The roster is prepared for future development. It does not authorize implementation by itself. Follow the user's latest explicit instruction before creating or modifying game code, scenes, levels or final assets.


## Expanded 100-role production roster
The full coordinated catalog of 100 specialist roles, work allocation, dependencies and acceptance rules is in [AGENT_100_ROSTER.md](AGENT_100_ROSTER.md). The original 16 specialist instruction files remain individually available; agent 17 (Gameplay Producer) and agent 18 (Technical Producer) were also added as individual profiles. The remaining roles are defined in the consolidated 100-role roster rather than 100 separate autonomous workers.
