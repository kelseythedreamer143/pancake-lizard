# pancake-lizard suite

oneshot themed suckless stuff because why not

## 🥞 pancake lizard

[![Pancake Lizard — Aphex Twin](https://f4.bcbits.com/img/a350663391_16.jpg)](https://aphextwin.bandcamp.com/track/pancake-lizard)

**[▶ Play Pancake Lizard on Bandcamp](https://aphextwin.bandcamp.com/track/pancake-lizard)**

> pancake lizard by Aphex Twin  
> from *Donkey Rhubarb*

this is my collection of modified suckless programs, plus Pancake Lizard's own desktop components, all themed around **OneShot** and made to fit together as one desktop setup.

## what's here

### working

- `sryup` — window manager, based on `dwm` / X11
- `blueberry` — terminal, based on `st`
- `batter` — launcher/menu, based on `dmenu`
- `eggy` — screen locker, based on `slock`
- `pancake-lizard` — Pancake Lizard X11 session entrypoint

### currently being worked on

- `eggshell` — the desktop shell/bar, based on Quickshell 0.3.1 and being aggressively stripped down for Pancake Lizard
  - X11-focused
  - Wayland-specific code is being removed
  - Linux desktop-service integrations that aren't needed are being removed
  - the goal is a much smaller, lighter shell with no unnecessary dependencies
  - themes are intended to live in `~/.config/pancake/theme.lua`
  - intended to work independently of the WM, so `sryup`, `bspwm`, `i3`, etc. can be used
- `src/Makefile` — planned build system for the Pancake tools; longer-term the project is moving toward **Ninja** (with CMake only used to generate `build.ninja` where appropriate)
- **Butterscotch** — planned file manager; name/implementation still being figured out

### planned / future

- replace the existing WM bar with `eggshell`
- keep wallpaper handling external/lightweight (for example, `feh`) rather than making the shell responsible for everything
- optional **iwd-specific** network status support: network name, connection state, etc.; no NetworkManager requirement
- portability to non-Linux systems, especially BSD/X11 environments
- keep the core desktop independent of systemd, elogind, NetworkManager, Wayland, and other Linux-specific desktop infrastructure

## the idea

i wanted my entire X11 setup to feel like one thing instead of a bunch of random programs thrown together.

so i took suckless stuff and fucked with it until it looked and behaved how i want. Pancake Lizard is deliberately small and modular: the WM, shell, launcher, terminal, and other tools don't need to be one giant monolith.

everything is:

- minimal
- X11
- suckless-inspired / modified suckless software
- OneShot themed by default
- heavily customized
- modular and replaceable
- built around LLVM/Clang

## why "pancake-lizard"

it has two meanings:

1. **[Pancake Lizard by Aphex Twin](https://aphextwin.bandcamp.com/track/pancake-lizard)**
2. **Niko likes pancakes.**

so yeah

**pancake lizard**

## Gentoo

there are ebuilds for the suite in my **headspace** Gentoo repository.

## build system

The individual suckless-derived programs can still be built independently with their normal build systems. The long-term goal for the suite is to have a simple top-level build that builds all Pancake tools, with **Ninja** as the eventual build tool.

## licensing

the individual programs keep their respective upstream licenses.

my original code and modifications are released under **BSD-2-Clause** where applicable. Upstream-derived code remains under its upstream license (for example, MIT/X11 for the relevant suckless projects and LGPL-3.0 for Quickshell-derived code).
