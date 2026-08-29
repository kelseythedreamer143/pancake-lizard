# pancake-lizard suite

OneShot-themed X11 desktop stuff because why not.

## 🥞 pancake lizard

Pancake-Lizard is a small, modular X11 desktop suite built around **LuaJIT**. It combines a window manager, terminal, launcher, screen locker, and desktop shell/bar into one cohesive setup.

The project is intentionally minimal and heavily customizable. The components are designed to work together, while remaining useful on their own.

## components

- `pancake` — CLI and suite management
- `pancake-lizard` — launcher/startup entrypoint
- `sryup` — window manager
- `batter` — launcher/menu
- `blueberry` — terminal
- `eggy` — screen locker
- `eggshell` — desktop shell/bar
- `desktop-portal/` — Pancake-Lizard XDG desktop portal integration
- `lib/shared/` — shared LuaJIT modules used by the components

## current state

Pancake-Lizard is currently under active development toward its first stable release, **v0.1**.

The current rewrite is LuaJIT-first. The old C/C++ implementations of the main desktop components have been replaced by LuaJIT implementations. Native interfaces are handled where necessary through LuaJIT's FFI and shared system modules.

The project currently includes packaging files for:

- Alpine Linux (`APKBUILD`)
- Arch Linux (`PKGBUILD`)
- Gentoo (`.ebuild`)

More packaging targets are planned as the project develops.

## the idea

I wanted my entire X11 setup to feel like one thing instead of a bunch of random programs thrown together.

So I took the parts of the suckless ecosystem I liked, rewrote and reshaped them, and built the Pancake-Lizard components around the same overall design.

Everything is intended to be:

- minimal
- X11-based
- LuaJIT-first
- modular and replaceable
- heavily customizable
- OneShot-themed by default
- usable as individual components or as a complete desktop setup

Pancake-Lizard does not aim to be a traditional full desktop environment. It is a small collection of tools that happen to fit together very well.

## why "pancake-lizard"

It has two meanings:

1. **Pancake Lizard by Aphex Twin**
2. **Niko likes pancakes.**

so yeah

**pancake lizard**

## releases

Release codenames are based on songs and indie games that inspired the project.

- `v0.1` — first stable release
- later releases will have their own codenames

The first stable release is intended to ship with the core Pancake-Lizard tooling and distro packaging needed to install the suite cleanly.

## build system

Pancake-Lizard does not require compiling the LuaJIT-based desktop components.

A Makefile is still provided because Make is useful for installation and project tooling.

The main runtime is LuaJIT rather than a traditional C/C++ build pipeline.

## licensing

Pancake-Lizard's original code is released under the **BSD 3-Clause License**.

Any remaining third-party code or components retain their respective upstream licenses where applicable.
