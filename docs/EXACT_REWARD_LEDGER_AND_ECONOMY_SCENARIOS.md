# Exact Reward Ledger & Economy Scenarios
**Status:** Design specification only. No gameplay code or reward placements are created by this document.
**Purpose:** Replace reward ranges with deterministic, one-time IDs so critical-path, explorer and completionist economies can be simulated before implementation.

## 1. Economy rules
- Every entry below is granted once per unique source ID. Re-entering a room, defeating a respawned common enemy or repeating dialogue grants nothing.
- Resource abbreviations: MA = Minério de Âncora; FM = Fragmentos de Memória; E = Ecos; MR = one regional seal flag.
- The 15 mandatory regional anchor bosses each grant exactly **2 MA + 2 FM + 1 MR**. This is the 30 MA / 30 FM critical-path income.
- Optional bosses grant the listed fixed reward. Their unique story/cosmetic rewards are not converted into currency.
- Quest and secret rewards are separate from boss rewards. No mandatory ability, ending or route requires spending Ecos.
- If a resource cap would be exceeded, the source remains unclaimed and the journal identifies the overflow; never silently destroy a unique reward.
- No repeatable enemy farming is part of the economy.

## 2. Exact rewards for all 50 side quests
| # | Quest ID | Reward |
|---:|---|---|
| 1 | cinzas_que_cantam | 1 FM |
| 2 | sinos_sem_voz | 3 MA |
| 3 | a_forja_adormecida | 2 MA |
| 4 | cartas_ao_braseiro | 8 E |
| 5 | raiz_doente | 1 FM |
| 6 | luzes_no_lago | 10 E |
| 7 | o_cervo_perdido | 1 FM + 8 E |
| 8 | mapa_afogado | 1 FM |
| 9 | o_sino_no_fundo | 10 E |
| 10 | sal_para_os_vivos | 3 MA |
| 11 | dunas_que_mudam | 8 E |
| 12 | vidro_do_amanha | 2 MA |
| 13 | a_caravana_petrificada | 12 E |
| 14 | o_peso_do_ceu | 1 FM |
| 15 | elevadores_em_greve | 3 MA |
| 16 | um_distrito_esquecido | 15 E |
| 17 | a_hora_imovel | 1 FM |
| 18 | minerio_seguro | 3 MA |
| 19 | a_aurora_guardada | 1 FM + 8 E |
| 20 | o_primeiro_fogo | 2 MA |
| 21 | valvulas_do_caldeirao | 3 MA |
| 22 | o_nome_da_fornalha | 10 E |
| 23 | mascaras_de_barro | 1 FM |
| 24 | a_agua_que_cura | 3 MA |
| 25 | vozes_no_poco | 12 E |
| 26 | memorias_de_pip | 1 FM |
| 27 | um_reino_muitas_vozes | 1 FM + 10 E |
| 28 | o_anel_pequeno | 15 E |
| 29 | o_livro_rasurado | 1 FM |
| 30 | a_cancao_certa | 2 MA |
| 31 | nomes_na_pedra | 1 FM |
| 32 | o_bispo_sem_historia | 12 E |
| 33 | deixar_ir | 1 FM |
| 34 | o_lago_dos_nomes | 1 FM + 8 E |
| 35 | uma_flor_para_maera | 1 FM |
| 36 | protocolo_d7 | 2 MA |
| 37 | a_linha_parada | 3 MA |
| 38 | ordens_antigas | 12 E |
| 39 | tripulacao_a_deriva | 1 FM |
| 40 | biblioteca_de_sal | 1 FM + 8 E |
| 41 | o_porto_invertido | 3 MA |
| 42 | o_ultimo_mergulho | 15 E |
| 43 | duas_versoes | 1 FM |
| 44 | o_caminho_nao_tomado | 12 E |
| 45 | a_outra_veyr | 20 E |
| 46 | pontos_de_costura | 3 MA |
| 47 | o_testamento_de_maera | 2 FM |
| 48 | as_quinze_ancoras | 2 FM |
| 49 | a_ultima_prova | 2 FM |
| 50 | um_lugar_para_recomecar | 2 FM + 15 E |

**Quest reward totals:** 26 FM, 37 MA, 228 E. Quest rewards do not include unique non-currency unlocks such as shortcuts, services, cosmetics, map layers or story flags.

## 3. Exact rewards for 30 secret areas
| # | Secret ID | Reward |
|---:|---|---|
| 1 | oficina_de_maera | 1 FM |
| 2 | torre_do_sino_oco | 12 E |
| 3 | arvore_de_dentro | 1 FM |
| 4 | clareira_das_lanternas | 10 E |
| 5 | arquivo_da_concha | 1 FM |
| 6 | fenda_do_eco | 12 E |
| 7 | tumulo_em_movimento | 1 FM |
| 8 | camara_do_vidro | 15 E |
| 9 | distrito_sob_as_nuvens | 1 FM |
| 10 | varanda_do_zenite | 12 E |
| 11 | gruta_morna | 1 FM |
| 12 | observatorio_cego | 15 E |
| 13 | tubo_de_lava_fria | 1 FM |
| 14 | forja_sem_chama | 2 MA |
| 15 | camara_do_sino | 1 FM |
| 16 | ninho_das_mascaras | 15 E |
| 17 | aldeia_do_anel | 1 FM |
| 18 | torre_dos_chapeus | 12 E |
| 19 | camara_mutavel | 1 FM |
| 20 | cripta_dos_fundadores | 2 FM |
| 21 | jardim_reconstruido | 1 FM |
| 22 | estufa_dos_ausentes | 15 E |
| 23 | piso_dos_prototipos | 1 FM |
| 24 | arquivo_de_ceramica | 2 MA |
| 25 | cemiterio_de_navios | 1 FM |
| 26 | biblioteca_de_sal_secreta | 15 E |
| 27 | sala_do_caminho_nao_tomado | 1 FM |
| 28 | espelho_da_origem | 2 FM |
| 29 | cofre_das_quinze | 2 FM |
| 30 | camara_de_maera | 2 FM |

**Secret reward totals:** 22 FM, 4 MA, 133 E. Secret rewards are one-time. If a secret is also the location of a quest objective, the quest and secret IDs remain distinct and each reward is granted only for its own completion.

## 4. Exact rewards for the 25 optional bosses
The 15 regional anchor bosses are not repeated here. These are the other 25 entries in the current 40-boss roster.

| Boss ID | Fixed reward |
|---|---|
| bell_eater | 4 E + Eco do Sino |
| verdant_stag | 4 E + Memória do Bosque |
| salt_archivist | 4 E + Mapa do Arquivo |
| dune_cartographer | 4 E + Bússola |
| glasswing_matriarch | 2 MA + Técnica de Arma |
| white_ram | 4 E + Atalho da Montanha |
| forgeheart_twin | 2 MA + Minério de Âncora (unique cache) |
| mask_collector | 4 E + Máscara Cosmética |
| capless_king | 4 E + Insígnia de Prova |
| choir_hundred | 4 E + Memória de Ressonância |
| namekeeper | 4 E + Memória de NPC |
| d0_first_automaton | 2 MA + Material de Polaridade |
| drowned_captain | 4 E + Marcador de Corrente |
| unmade_veyr | 4 E + Aura de Memória |
| maeras_last_test | Selo da Origem + 10 E |
| anchorless | 4 E + Registro de Fratura |
| first_architect | 4 E + História do Conselho |
| root_beneath_roots | 2 MA + Selo da Floresta |
| tide_without_shore | 2 MA + Selo do Oceano |
| furnace_remembers | 2 MA + Registro da Forja |
| silent_choir | 4 E + Material de Maestria |
| fourfold_sentinel | 8 E + Emblema Quádruplo |
| hollowed_maera | Testemunho Final + 8 E |
| prime_anchor | 2 MA + Selo da Âncora Primordial |
| origin_regent | Final Secreto (no repeatable currency) |

Optional-boss currency subtotal: 82 E and 14 MA. Story, map, shortcut, technique, material and cosmetic rewards are unique unlock flags/items, not additional currency unless explicitly listed.

## 5. Scenario simulations
These are deterministic route profiles, not claims about player behavior.

### Critical path
- 15 regional anchors: 30 MA + 30 FM + 15 MR.
- Spending all four health upgrades: 20 FM.
- Spending one complete weapon tuning path: 16 MA + 6 FM.
- **Balance after both purchases:** 14 MA + 4 FM remain.
- No side quest, secret, optional boss or Ecos purchase is required to finish the standard main route.

### Curious explorer profile
Reference profile: complete the main route, 10 side quests (selected from the 50), and 10 secret areas, without optional bosses.
- Main-route income: 30 MA + 30 FM.
- Side-quest income is determined by the exact IDs in the journal; across the whole quest set, average per quest is 0.52 FM, 0.74 MA and 4.56 E.
- Ten secrets provide between 10 and 14 FM if the player chooses the FM-bearing entries, or a lower amount if they choose Ecos-bearing secrets. The journal/map preview communicates reward type before entry.
- Exact independent bounds for any 10 quests plus any 10 secrets, including the 15 anchors: **30–63 MA, 30–58 FM and 0–273 E**. Each currency's maximum is calculated independently; the three maxima are not guaranteed to occur in the same selection. The minimum for each optional currency is zero because the player can choose sources that award other resource types. This profile can afford all health upgrades and one weapon tune path from the main-route income alone; optional rewards support further specialization/cosmetics. The UI should show a live ledger rather than promise one fixed total.

### Completionist profile
Assuming all 50 quests, all 30 secrets, all 25 optional bosses and all 15 regional anchors are completed:
- Total income: **85 MA, 78 FM and 443 E**.
- After all four health upgrades and one full weapon tuning path: **69 MA, 52 FM and 443 E** remain.
- A single weapon path remains affordable; tuning every weapon is intentionally not completionist-affordable from these rewards alone. Weapon tuning is a specialization choice, respec is free at hubs, and no player is expected to max all ten.
- Cosmetic/hint prices must be checked against the 443 E total. The current price bands permit multiple cosmetics and map hints without requiring repeated farming.

## 6. Required implementation safeguards
1. Use the exact IDs in this ledger as persistent reward keys.
2. Award rewards in the same transaction as the quest/boss/secret completion flag.
3. Save atomically with backup; if a write fails, do not mark the reward claimed.
4. Display reward name and exact resource amounts before a major choice or purchase.
5. Preserve unclaimed rewards if the resource cap is reached.
6. Add automated tests for each unique reward, duplicate completion, cap overflow, save/reload and interrupted-write recovery.
7. During playtests, log resource totals at seals 1, 5, 10 and 15 and after each act.
8. Re-run critical, explorer and completionist simulations whenever a reward, price, boss or quest changes.

## 7. Scope and verification
This ledger completes the **written reward specification** for quests, secrets and optional bosses. The explorer profile is documented with exact independent resource bounds because different valid sets of ten quests/secrets have different reward mixes. A production spreadsheet/test harness should still enumerate all combinations and verify that none of the intended profiles is forced to grind.
No reward code, placement, shop, save migration, level, art or playable content is implemented by this document. Values remain design targets until automated economy tests and human playtests pass.
