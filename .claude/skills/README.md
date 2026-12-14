# Agent skills for this project

Project-local skills for Claude Code (and other agents that read `.claude/skills`).
They are notes for the coding agent only; the game never loads them
(`.claude/.gdignore` keeps Godot out of this folder).

| Skill | For | Source |
|---|---|---|
| tajweed-runner-verify | run, screenshots, error check with the repo's tests | this repo |
| game-ui-ux | menu flow, HUD, safe areas | awesome-gamedev-agent-skills @407d4b2 (Apache-2.0) |
| godot-ui-control | Godot Control nodes, anchors, themes | awesome-gamedev-agent-skills @407d4b2 |
| game-feel | juice, feedback, timing | awesome-gamedev-agent-skills @407d4b2 |
| godot-3d-essentials | 3D lights, environment, materials | awesome-gamedev-agent-skills @407d4b2 |
| game-visuals | rain, particles, atmosphere | awesome-gamedev-agent-skills @407d4b2 |
| godot-animation | AnimationPlayer / AnimationTree | awesome-gamedev-agent-skills @407d4b2 |
| level-design | pacing, layout, difficulty curve | awesome-gamedev-agent-skills @407d4b2 |
| godot-gdscript-headless-testing | headless GDScript tests | awesome-gamedev-agent-skills @407d4b2 |
| godot-debug-profiler | profiling, mobile performance | godot-ai-skills @4770a8b (MIT) |
| godot-qa-release | QA, mobile checks, export checklists | godot-ai-skills @4770a8b (MIT) |

Third-party skills are copied unchanged; licenses and NOTICE are in `_licenses/`.
Left out on purpose: asset generators and the AAA graphics skill (need paid image/3D
APIs), duplicates of the skills above, engine-specific skills for other engines,
anthropics/skills (nothing Godot-specific), and godot-mcp (needs an editor plugin,
three autoloads written into project.godot, and exposes arbitrary-code tools).
