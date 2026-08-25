# pancake-lizard suite

oneshot themed suckless stuff because why not

<iframe style="border: 0; width: 100%; height: 120px;" src="https://bandcamp.com/EmbeddedPlayer/album=350663391/size=large/bgcol=333333/linkcol=fe7eaf/tracklist=false/artwork=small/track=317652715/transparent=true/" seamless>
  <a href="https://aphextwin.bandcamp.com/album/donkey-rhubarb">Donkey Rhubarb by Aphex Twin</a>
</iframe>

this is my collection of modified suckless programs, all themed around **OneShot** and made to fit together as one desktop setup.

## what's here

* `dwm` — window manager
* `dmenu` — launcher/menu
* `st` — terminal
* `slock` — screen locker
* `wall.jpg` — wallpaper

## the idea

i wanted my entire X11 setup to feel like one thing instead of a bunch of random programs thrown together.

so i took suckless stuff and fucked with it until it looked and behaved how i wanted.

everything is:

* minimal
* X11
* suckless
* OneShot themed
* heavily customized
* probably held together by duct tape

## why "pancake-lizard"

it has two meanings

1. **[Pancake Lizard by Aphex Twin](https://aphextwin.bandcamp.com/track/pancake-lizard)**
2. **Niko likes pancakes.**

so yeah

**pancake lizard**

## Gentoo

there are ebuilds for the suite in my **headspace** Gentoo repository.

enable it with:

```sh
eselect repository enable headspace
```

then you can install the packages through Portage like normal.

## building manually

each program is its own little suckless project, so you can also just go into whichever one you want:

```sh
cd dwm
make
sudo make install
```

same thing for `dmenu`, `st`, and `slock`.

## structure

```text
pancake-lizard/
├── dmenu/
├── dwm/
├── slock/
├── st/
└── wall.jpg
```

## license

the individual programs keep their respective upstream licenses.

my modifications are distributed alongside the original project sources.
