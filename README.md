# Sky Current

An original single-arena arcade prototype inspired by classic balloon flight and aerial combat. Built with Godot 4.8 (Compatibility). The aim is a responsive, readable and fun game, not a copy of another game's art or code.

## Milestone 1 — a stable, enjoyable arena

- Preserve readable balloon flight, platform movement, fair enemy behavior, clear scoring and a complete restart/clear/game-over loop.
- Make the prototype reproducible from source, then test ordinary play before extracting more systems or expanding to new levels.
- Use one bounded, evidence-backed change at a time: define acceptance criteria, capture a baseline, implement, review, retest and record the result. Human play-feel approval comes before scope expansion.

## Development baseline (December 18, 2026)

The existing local build has one 960×540 arena; three enemies, two player balloons and three lives; steering, flapping, run/idle transitions; balloon pops (+100), enemy finishes (+200) and bubbles (+50); enemy parachute, reinflation and tumble; and a fish hazard with capture, hold, cleanup and cooldown. Lightning is disabled in level one.

Collision geometry, bubble state, sprite drawing, fish behavior and enemy motion have been extracted into helper scripts. The arena still owns game state, combat, score and rendering orchestration.

The development handoff reports successful controlled checks of running left/right, idle and flap transitions, pop/finish scoring, fish enemy capture and cooldown, and clean startup with three enemies and no debugger errors. These are historical observations, not a fresh-clone test, automated regression suite or performance benchmark. Normal-play regression remains open.

## Initial backlog

1. **P0 — Source baseline:** publish a clean, reproducible Godot project and document original asset provenance; verify fresh import and launch.
2. **P0 — Gameplay regression:** body bounce, platform side/underside collision, balloon pass-through, defeated-enemy fall-through, run transitions at edges/respawn, scoring, pause, restart, clear and game over.
3. **P1 — Verified improvement:** select one observed defect or play-feel opportunity; make a narrow change, independently review and retest it, and capture before/after evidence.
4. **P2 — Refine animation and architecture:** improve readability of fish and balloon cues, then extract combat incrementally with each regression checked.

## Controls in the local baseline

A/D or Left/Right: steer • Space: flap • W or Up: rapid rise • P: pause • R: restart.

## Scope and status

This repository is the public project and backlog. This branch contains the reviewed initial Godot source baseline; clean-clone verification remains pending. Preserve its own character designs and assets; do not include unrelated files, proprietary game assets, credentials or personal information. No license has been selected yet.

## Run the prototype

Install Godot 4.8, import `project.godot` from this checkout, and run the main scene (F6 for the current scene or F5 for the project). The engine will regenerate its `.godot/` cache. See [asset provenance](ASSET_PROVENANCE.md). A clean clone has not yet been smoke-tested.
