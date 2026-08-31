# pancake-lizard suite

OneShot-themed X11 desktop stuff because why not.

## 🥞 pancake lizard

Pancake-Lizard is a small, modular X11 desktop suite built around **LuaJIT**. It combines a window manager, terminal, launcher, screen locker, and desktop shell/bar into one cohesive setup.

The project is intentionally minimal and heavily customizable. The components are designed to work together, while remaining useful on their own.

## components

- `pancake` — CLI and suite management
- `pancake-lizard` — session launcher/startup entrypoint
- `sryup` — window manager
- `batter` — launcher/menu
- `blueberry` — terminal
- `eggy` — screen locker
- `eggshell` — desktop shell/bar
- `desktop-portal/` — Pancake-Lizard XDG desktop portal integration
- `lib/shared/` — shared LuaJIT modules used by the components

## architecture

Pancake-Lizard uses a **dispatcher-based architecture**. The system installation provides tiny entrypoint binaries in `/usr/bin/` that locate and execute the user's actual configuration scripts from `~/.config/pancake-lizard/`.

### system installation (`/usr/bin/`)

```text
/usr/bin/
├── pancake
├── pancake-lizard
├── sryup
├── batter
├── blueberry
├── eggy
└── eggshell
```

These are **dispatchers** — not implementations. Each dispatcher:
1. Parses dispatcher-specific options (`--help`, `--home`)
2. Determines the target user's home directory
3. Locates `<home>/.config/pancake-lizard/<tool>/<tool>.lua`
4. Executes that LuaJIT script with forwarded arguments

### user configuration (`~/.config/pancake-lizard/`)

```text
~/.config/pancake-lizard/
├── pancake/
│   └── pancake.lua
├── pancake-lizard/
│   └── pancake-lizard.lua
├── sryup/
│   └── sryup.lua
├── batter/
│   └── batter.lua
├── blueberry/
│   └── blueberry.lua
├── eggy/
│   └── eggy.lua
└── eggshell/
    └── eggshell.lua
```

**The user's configuration directory is the source of truth.** The actual component implementations live here and are fully user-customizable.

### runtime data (`~/.local/share/pancake/`)

```text
~/.local/share/pancake/
├── releases/
│   └── <version>/
│       ├── main.lua
│       ├── version.lua
│       ├── components.lua
│       └── config.lua
├── current -> releases/<version>/
├── VERSION
└── logs/
```

Release data and logs are kept separate from configuration.

## startup flow

The intended graphical-session startup:

```text
startx
  ↓
.xinitrc
  ↓
exec pancake-lizard
  ↓
Pancake-Lizard dispatcher
  ↓
set environment variables
  ↓
locate user's Pancake-Lizard configuration
  ↓
load configured Lua scripts
  ↓
start configured desktop components
```

A normal `.xinitrc` simply contains:

```sh
exec pancake-lizard
```

The user does NOT need to manually launch `sryup &`, `eggshell &`, etc. — Pancake-Lizard starts the configured session components.

## usage

### initializing

After system installation:

```bash
pancake --init v0.1
```

This:
1. Downloads/creates the release in `~/.local/share/pancake/releases/v0.1/`
2. Creates the user configuration structure in `~/.config/pancake-lizard/`
3. Sets the current release symlink

### running tools

Each tool dispatcher forwards arguments to the user's configuration script:

```bash
# Run sryup (window manager) using your config
sryup

# Run with explicit home directory (useful for root/testing)
sryup --home=/home/aubrey

# Run as root targeting a user's config
sudo sryup --home=/home/aubrey

# Forward arguments to the user script
sryup --home=/home/aubrey --display :1 --foo bar
```

The dispatcher consumes only `--home` and `--help`. Everything else is passed to the Lua script.

### dispatcher options

All tools support:

```bash
--home=PATH     Use PATH as the target user's home directory
--home PATH     Use PATH as the target user's home directory (space syntax)
--help, -h      Show dispatcher help
```

### root execution

**Root execution is allowed.** There is no blanket prohibition. The `--home` option exists specifically so callers (including root) can explicitly select which user's configuration to use.

```bash
# Valid: root running tool for a specific user
sudo sryup --home=/home/aubrey

# Valid: root running for root's own config
sudo sryup

# Valid: testing with arbitrary home
sryup --home=/tmp/test-home
```

## configuration

Each component's user configuration is a Lua script that can:

- Override default settings
- Customize keybindings, colors, layouts
- Hook into component lifecycle events
- Replace components entirely

The default configurations created by `pancake --init` provide sensible defaults and demonstrate the configuration API.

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