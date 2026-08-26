# pancake-lizard suite

oneshot themed suckless stuff because why not

## 🥞 pancake lizard

[![Pancake Lizard — Aphex Twin](https://f4.bcbits.com/img/a350663391_16.jpg)](https://aphextwin.bandcamp.com/track/pancake-lizard)

**[▶ Play Pancake Lizard on Bandcamp](https://aphextwin.bandcamp.com/track/pancake-lizard)**

> pancake lizard by Aphex Twin  
> from *Donkey Rhubarb*

this is my collection of modified suckless programs, plus Pancake Lizard's own desktop components, all themed around **OneShot** and made to fit together as one desktop setup.

## packages

### working

- `sryup` — window manager
- `blueberry` — terminal
- `batter` — launcher/menu
- `eggy` — screen locker
- `pancake-lizard` — X11 session entrypoint

### currently being worked on

- `eggshell` — desktop shell/bar
- `walnut` — picom fork
- `greetd` theme

## the idea

i wanted my entire X11 setup to feel like one thing instead of a bunch of random programs thrown together.

so i took suckless stuff and fucked with it until it looked and behaved how i want. Pancake Lizard is deliberately small and modular.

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

The individual programs can be built independently. The suite is eventually moving toward **Ninja** as its build tool.

## licensing

the individual programs keep their respective upstream licenses.

my original code and modifications are released under **BSD-2-Clause** where applicable. Upstream-derived code remains under its upstream license.
