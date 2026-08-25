/* See LICENSE file for copyright and license details. */

/* alt-tab configuration */
static const unsigned int tabModKey    = 0x40;
static const unsigned int tabCycleKey  = 0x17;
static const unsigned int tabPosY      = 1;
static const unsigned int tabPosX      = 1;
static const unsigned int maxWTab      = 600;
static const unsigned int maxHTab      = 200;

/* appearance */
static const unsigned int borderpx  = 1;
static const unsigned int snap      = 32;
static const unsigned int gappih    = 10;
static const unsigned int gappiv    = 10;
static const unsigned int gappoh    = 10;
static const unsigned int gappov    = 10;
static       int smartgaps          = 0;
static const int showbar            = 1;
static const int topbar             = 1;
static const char *fonts[]          = { "monospace:size=10" };
static const char dmenufont[]       = "monospace:size=10";
static const char col_gray1[]       = "#1a1028";
static const char col_gray2[]       = "#382848";
static const char col_gray3[]       = "#d0c8c0";
static const char col_gray4[]       = "#f0e8d8";
static const char col_cyan[]        = "#4868a8";
static const char *colors[][3]      = {
	[SchemeNorm] = { col_gray3, col_gray1, col_gray2 },
	[SchemeSel]  = { col_gray4, col_cyan,  col_cyan  },
};

/* tagging */
static const char *tags[] = { "1", "2", "3", "4", "5", "6", "7", "8", "9" };
#include "flextile.h"

static const Rule rules[] = {
	{ "Gimp", NULL, NULL, 0, 1, 0, -1 },
	{ "Firefox", NULL, NULL, 1 << 8, 0, 0, -1 },
};

static const float mfact = 0.55;
static const int resizehints = 1;
static const int layoutaxis[] = { 1, 2, 2 };
static const int lockfullscreen = 1;
static const int refreshrate = 120;
#define FORCE_VSPLIT 1
#include "vanitygaps.c"

static const Layout layouts[] = {
	{ "[]=", tile }, { "[M]", monocle }, { "[@]", spiral }, { "[\\]", dwindle },
	{ "H[]", deck }, { "TTT", bstack }, { "===", bstackhoriz }, { "HHH", grid },
	{ "###", nrowgrid }, { "---", horizgrid }, { "::: ", gaplessgrid },
	{ "|M|", centeredmaster }, { ">M>", centeredfloatingmaster }, { "><>", NULL }, { NULL, NULL },
};

#define MODKEY Mod4Mask
#define TAGKEYS(KEY,TAG) \
	{ MODKEY, KEY, view, {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask, KEY, toggleview, {.ui = 1 << TAG} }, \
	{ MODKEY|ShiftMask, KEY, tag, {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask|ShiftMask, KEY, toggletag, {.ui = 1 << TAG} },
#define SHCMD(cmd) { .v = (const char*[]){ "/bin/sh", "-c", cmd, NULL } }

static char dmenumon[2] = "0";
static const char *dmenucmd[] = { "dmenu_run", "-m", dmenumon, "-fn", dmenufont, "-nb", col_gray1, "-nf", col_gray3, "-sb", col_cyan, "-sf", col_gray4, NULL };
static const char *rebootcmd[] = { "doas", "shutdown", "-r", "+0", NULL };
static const char *termcmd[] = { "st", NULL };

static const Key keys[] = {
	{ Mod1Mask, XK_q, killclient, {0} },
	{ Mod4Mask, XK_q, spawn, {.v = termcmd } },
	{ Mod4Mask, XK_space, spawn, {.v = dmenucmd } },
	{ Mod4Mask|ShiftMask, XK_q, quit, {0} },
	{ MODKEY|ShiftMask, XK_Delete, spawn, {.v = rebootcmd } },
	{ MODKEY, XK_b, togglebar, {0} },
	{ MODKEY, XK_j, focusstack, {.i = +1 } },
	{ MODKEY, XK_k, focusstack, {.i = -1 } },
	{ MODKEY, XK_i, shiftmastersplit, {.i = +1} },
	{ MODKEY, XK_d, shiftmastersplit, {.i = -1} },
	{ MODKEY, XK_h, setmfact, {.f = -0.05} },
	{ MODKEY, XK_l, setmfact, {.f = +0.05} },
	{ MODKEY, XK_u, incrgaps, {.i = +1 } },
	{ MODKEY|ShiftMask, XK_u, incrgaps, {.i = -1 } },
	{ MODKEY, XK_o, incrogaps, {.i = +1 } },
	{ MODKEY|ShiftMask, XK_o, incrogaps, {.i = -1 } },
	{ MODKEY, XK_Tab, view, {0} },
	{ MODKEY, XK_t, setlayout, {.v = &layouts[0]} },
	{ MODKEY, XK_f, setlayout, {.v = &layouts[13]} },
	{ MODKEY, XK_m, setlayout, {.v = &layouts[1]} },
	{ MODKEY|ShiftMask, XK_space, togglefloating, {0} },
	{ MODKEY|ShiftMask, XK_f, togglefullscr, {0} },
	{ MODKEY, XK_comma, focusmon, {.i = -1 } },
	{ MODKEY, XK_period, focusmon, {.i = +1 } },
	{ MODKEY|ShiftMask, XK_comma, tagmon, {.i = -1 } },
	{ MODKEY|ShiftMask, XK_period, tagmon, {.i = +1 } },
	{ Mod1Mask, XK_Tab, altTabStart, {0} },
	TAGKEYS(XK_1, 0) TAGKEYS(XK_2, 1) TAGKEYS(XK_3, 2) TAGKEYS(XK_4, 3) TAGKEYS(XK_5, 4)
	TAGKEYS(XK_6, 5) TAGKEYS(XK_7, 6) TAGKEYS(XK_8, 7) TAGKEYS(XK_9, 8)
	{ MODKEY|ControlMask, XK_t, rotatelayoutaxis, {.i = 0} },
	{ MODKEY|ControlMask, XK_Tab, rotatelayoutaxis, {.i = 1} },
	{ MODKEY|ControlMask|ShiftMask, XK_Tab, rotatelayoutaxis, {.i = 2} },
	{ MODKEY|ControlMask, XK_Return, mirrorlayout, {0} },
};

static const Button buttons[] = {
	{ ClkLtSymbol, 0, Button1, setlayout, {0} },
	{ ClkLtSymbol, 0, Button3, setlayout, {.v = &layouts[1]} },
	{ ClkWinTitle, 0, Button2, zoom, {0} },
	{ ClkStatusText, 0, Button2, spawn, {.v = termcmd } },
	{ ClkClientWin, MODKEY, Button1, movemouse, {0} },
	{ ClkClientWin, MODKEY, Button2, togglefloating, {0} },
	{ ClkClientWin, MODKEY, Button3, resizemouse, {0} },
	{ ClkTagBar, 0, Button1, view, {0} },
	{ ClkTagBar, 0, Button3, toggleview, {0} },
	{ ClkTagBar, MODKEY, Button1, tag, {0} },
	{ ClkTagBar, MODKEY, Button3, toggletag, {0} },
};
