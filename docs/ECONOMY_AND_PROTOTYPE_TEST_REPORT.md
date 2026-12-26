# Economy & Prototype Test Report
**Date:** 2026-12-26  
**Scope:** Static arithmetic simulation of the written economy, consistency checks, and inspection of the latest available Godot CI run.  
**Important:** This is not a playtest of the 40 designed bosses or the complete game. Those systems are not implemented.

## 1. Critical-path economy simulation

### Documented inputs
- 15 regional anchor bosses.
- Each regional anchor rewards 2 Minério de Âncora (MA) and 2 Fragmentos de Memória (FM).
- Weapon tuning ranks cost 3 MA + 1 FM, 5 MA + 2 FM, and 8 MA + 3 FM.
- Four health upgrades cost 2, 4, 6, and 8 FM.
- Health begins at 6 units and has a cap of 10.
- Health upgrade gates require 1, 5, 10, and 15 regional seals.

### Deterministic calculation
| Item | MA | FM |
|---|---:|---:|
| 15 regional anchor rewards | 30 | 30 |
| One weapon fully tuned (all 3 ranks) | 16 | 6 |
| All four health upgrades | 0 | 20 |
| Total planned spend | 16 | 26 |
| Remaining after both | 14 | 4 |

**Result: PASS for the documented critical-path budget.** The 15 anchor rewards alone provide enough for all four health upgrades and one fully tuned weapon, with 14 MA and 4 FM remaining. This assumes the player completes all 15 regional anchors and that each listed reward is granted exactly once.

### Milestone check
| Regional seals reached | FM earned from anchors | Health upgrades unlocked by seal count | Cumulative FM cost |
|---:|---:|---|---:|
| 1 | 2 | Health 1 | 2 |
| 5 | 10 | Health 1–2 | 6 |
| 10 | 20 | Health 1–3 | 12 |
| 15 | 30 | Health 1–4 | 20 |

**Result: PASS on cumulative affordability.** The table proves affordability at the stated seal milestones, not that every player will choose to spend resources in this order.

## 2. Scenario coverage

### Critical-path player
- **PASS, with assumptions:** enough resources for all health upgrades and one full weapon tuning path.
- No optional quest, secret, random drop or grind is needed in this arithmetic model.

### Curious explorer (8–12 side quests)
- **NOT FULLY TESTABLE:** quest rewards are specified as ranges and alternative reward types (FM, MA or Ecos), but no exact reward assignment exists for each of the 50 quests.
- Optional boss and secret-room rewards are also not mapped to exact unique IDs/amounts in a route ledger.
- Therefore a defensible total for this player profile cannot yet be calculated.

### Completionist
- **NOT FULLY TESTABLE:** the document does not enumerate every cache, quest reward, secret reward and shop purchase in a single ledger. The caps (99 MA, 99 FM, 999 Ecos) are stated, but total possible inflow and potential cap waste are not calculable from the current specification.

## 3. Design consistency checks

| Check | Result | Finding |
|---|---|---|
| Regional boss count | PASS | 15 regional anchors are specified. |
| Main-route reward arithmetic | PASS | 15 × 2 gives 30 MA and 30 FM. |
| One weapon upgrade path | PASS | 16 MA + 6 FM total. |
| All health upgrades | PASS | 20 FM total; seal gates align with 1/5/10/15. |
| Health cap | PASS | Start 6 + 4 upgrades = 10. |
| Heal charge cap | PARTIAL | Start 2 + 3 named shrine upgrades = 5, but shrine quest locations/flags and refill edge cases need a route ledger. |
| Ten-weapon progression | DESIGN CHOICE / RISK | Critical path funds one fully tuned weapon, not all ten. This is consistent with the stated budget but requires clear communication that weapon tuning is a specialization choice. |
| NPC state coverage | PARTIAL | The bible gives key lines and flags, but does not yet provide full line-by-line dialogue for every shared state and every branch. |
| Boss numerical balance | NOT TESTABLE | Boss health, attack damage, frame timings, hitbox dimensions and damage windows are not specified as implementation-ready numeric data. |

## 4. Godot validation run

The latest available GitHub Actions run for the game code is:
- Workflow: Godot validation
- Run: 27
- Tested commit: `638ae0fee417735a3264cb1ea6379a7e96c646e2`
- Result: **SUCCESS**
- Steps passed:
  1. Import project and validate scripts (Godot 4.3 headless).
  2. Launch main scene headlessly for 5 seconds.

The latest documentation commits do not change files under `game/**`, so this remains the latest relevant code-validation run. It does not test the written boss roster, NPC trees, economy simulation, player feel, controller support or visual quality.

## 5. Prototype limitations confirmed by scope
The repository currently contains a small Ashen-region prototype (player, Ashen Crawler, Cinder Wisp, Elder NPC, Memory Shard, checkpoint shrine and Ashen Warden). It is not the full 15-region game. The Warden implementation still does not demonstrate the full multi-phase design in the bible, so no claim is made that all boss encounters pass.

## 6. Required fixes before a complete balance pass
1. Create a reward ledger with one row per main-route cache, regional boss, side quest, secret and optional boss.
2. Assign exact rewards and persistent unique IDs to all 50 quests and 30 secret rooms.
3. Decide whether all ten weapons are intended to be independently maxed; if yes, define the intended resource path beyond the critical route.
4. Complete NPC dialogue for all states, conditions, choices and repeat interactions.
5. Convert each boss sheet into numeric implementation data: health, damage, startup/active/recovery frames, cooldowns, hitbox bounds and arena dimensions.
6. Implement encounters and run gameplay tests at 6, 8 and 10 health, with starter weapon and no optional abilities.
7. Add tests for save migration, duplicate reward prevention, resource caps and transaction rollback.

## Final verdict
- **Critical-path economy arithmetic: PASS.**
- **Godot project import and headless launch: PASS on the latest available game-code commit.**
- **Explorer/completionist economy: INCOMPLETE DATA.**
- **40-boss combat balance and 25-NPC in-game behavior: NOT TESTED because they are not implemented.**

No gameplay code, scenes, assets or tuning values were changed during this test.
