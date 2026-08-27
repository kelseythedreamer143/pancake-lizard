## Pancake Lizard TODOs

**eggshell**
- [ ] Finish the remaining custom pieces (near done — close it out)
- [ ] Wire up shell-theme's QML to whatever eggshell now exposes

**sryup**
- [ ] Profile arrange/resize path — find where redundant `XMoveResizeWindow`/`XSync` calls happen on tiling ops
- [ ] Skip resizing clients whose geometry didn't change
- [ ] Audit vanitygaps.c — cut if not earning its 809 lines
- [ ] Re-test tiling speed after cuts

**blueberry**
- [ ] Decide what "more usable" means concretely (scrollback? clipboard? URL handling?)
- [ ] Audit graphics.c (Sixel patch, 4393 lines) — keep only if actually used
- [ ] Implement chosen usability fix(es)

**eggy**
- [ ] Build centered password-box UI (bordered rect, palette colors)
- [ ] Replace full-screen blur with: blur on background, focused box on top
- [ ] Add masked input redraw — draw growing/shrinking row of `*` per keypress/backspace
- [ ] Re-check the three stacked diffs (logo/blur, message, user) still play nice together with the new UI

**universal theming**
- [ ] Design the `.lua` schema (hex codes, field names) shared across all apps
- [ ] Decide runtime-embed vs build-time codegen (leaning codegen — no new runtime dep, less invasive)
- [ ] Write the codegen/parser and wire each app's build to consume it
- [ ] Migrate sryup/blueberry/batter/eggy off individual `config.h` colors

**patch/bloat cleanup**
- [ ] Go through each fork's patch list, cut anything unused
- [ ] General opt pass (LLVM/Clang flags, LTO) once patches are settled
