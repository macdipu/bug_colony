# Owner decisions (M9.12): recommendations

Three questions are open in `progress/MEMORY.md`. Each has a recommendation
and what it costs, so the answer can be one word. Nothing here is decided
until the owner says so.

**Answers (owner, 2026-12-19):** 1. keep 15 levels. 2. no Workshop in MVP.
3. no food source loss in MVP.

## 1. Level count: keep 15 or cut to 10 (decided: keep 15)

**Recommend: keep 15.**

- All 15 are built, have a story line and a solution, and are won by the
  level bot (`tool/play_level.dart`, checked 2026-12-12).
- Chapter 1 teaches the basics, chapter 2 adds cave-ins, flooding, entrance
  risk and fog, chapter 3 adds crowding and combined missions (table in
  `GAME_DESIGN.md` §9).
- Cutting to 10 means choosing five levels to drop and re-checking the
  difficulty curve and the unlock chain; it saves no code.
- The first session (§15.4) needs only the first five levels, so the extra
  ten do not slow down onboarding.

If the owner wants 10 anyway, drop 1-2, 1-3, 2-2, 3-2 and 3-4, which each
repeat an idea that another level also teaches.

## 2. Workshop: what should it do (decided: none in MVP)

**Recommend: leave it out of the MVP.**

- A room with no function is dead weight; the four rooms built (storage,
  nursery, barracks, queen chamber) already cover storage, growth, defence
  and the queen.
- If one is wanted later, "faster construction" is the cheapest: builders
  work faster while a finished Workshop exists. It needs one SimConfig
  number, one structure type and a test, about half a day.
- A Workshop that gates upgrades would tie the shop to level play, which
  conflicts with the rule that every goal is reachable without extras.

## 3. Food source loss as an MVP hazard (decided: not in MVP)

**Recommend: not in the MVP.**

- Food nodes already run out, and fog (M9.7) forces the player to find new
  ones, so food pressure exists.
- Cave-ins, starvation, flooding and spiders give four hazards that arrive
  gradually (§8); a fifth adds balancing work with little new decision.
- If wanted later: an event that removes a node at a set time (a JSON field
  next to `caveIns`), about half a day with tests.
