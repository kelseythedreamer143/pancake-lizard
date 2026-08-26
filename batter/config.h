/* See LICENSE file for copyright and license details. */
/* Default settings; can be overriden by command line. */

static int topbar = 0;                      /* -b  option; if 0, batter appears at bottom     */
/* -fn option overrides fonts[0]; default X11 font or font set */
static const char *fonts[] = {
	"monospace:size=10"
};
static const char *prompt      = NULL;      /* -p  option; prompt to the left of input field */
static const char *colors[SchemeLast][2] = {
	/*     fg         bg       */
	[SchemeNorm] = { "#d0c8c0", "#1a1028" },
	[SchemeSel] = { "#f0e8d8", "#4868a8" },
	[SchemeNormHighlight] = { "#e8a838", "#1a1028" },
	[SchemeSelHighlight] = { "#e8a838", "#4868a8" },
	[SchemeOut] = { "#1a1028", "#e8a838" },
};
/* -l option; if nonzero, batter uses vertical list with given number of lines */
static unsigned int lines      = 15;

/*
 * Characters not considered part of a word while deleting words
 * for example: " /?\"&[]"
 */
static const char worddelimiters[] = " ";
