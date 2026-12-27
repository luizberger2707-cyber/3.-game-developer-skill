# Copilot instructions — LEGENDS OF THE FRACTURED WORLD

## Project
- The Godot project is in `game/`; open `game/project.godot`.
- Target Godot 4.3+ and GDScript. Preserve the existing scene/script architecture and autoloads.
- The game is a 2D action Metroidvania. Prefer complete, playable features over isolated scaffolding.

## Non-negotiable project direction
- Prioritize real gameplay: player abilities, enemy behaviors, boss encounters, region exploration, secrets, NPC quests, progression, save/load, UI feedback, accessibility and polish.
- Do **not** create reusable content-template/model systems for bosses, enemies, rooms or quests. This was explicitly rejected by the project owner.
- Avoid batches that mostly add tests or documentation while leaving gameplay unchanged. Tests and docs should support meaningful gameplay changes.
- Do not replace existing content with placeholders, mock implementations or TODO-only scaffolding.
- Preserve established lore, names, controls, progression gates and save compatibility unless the task explicitly requires a change.

## Git workflow and safety
- Never commit directly to `main`.
- Work on a dedicated task branch based on the project owner's active development branch, `feature/quest-progression-gameplay`, unless the task explicitly specifies another base.
- Open a focused pull request targeting `feature/quest-progression-gameplay`; do not merge it.
- Do not rewrite history, force-push, delete branches, change repository settings, add secrets, or modify billing/plan settings.
- Avoid editing the same files as another active task. Inspect the current branch and open PRs before starting.
- Keep changes scoped. Prefer a coherent playable improvement over many speculative changes.

## Quality requirements
- Inspect related scenes, scripts, autoloads, data files and tests before editing.
- Follow existing GDScript style, typed declarations and signal conventions.
- Add or update regression tests for meaningful behavior changes, but do not claim a test ran unless its command actually completed successfully.
- Run the available validation commands where possible. If Godot is unavailable, say so and report only static checks that were actually performed.
- Never claim manual playtesting, runtime validation, performance gains or completion percentages without evidence.
- Update `game/README.md` only when controls, mechanics or setup materially change.
- Review the final diff for syntax risks, missing scene references, resource paths, save compatibility and unintended scope.

## Definition of done
1. The requested gameplay behavior is implemented in the real game, not only in a test.
2. Relevant tests and validation are run, with failures and unavailable checks reported honestly.
3. The PR description explains player-facing behavior, changed files, validation results and remaining risks.
4. The PR remains unmerged for human review.
