/* See LICENSE file for copyright and license details. */
/* © 2010 joten <joten@freenet.de> */

struct Monitor {
	char ltsymbol[16];
	float mfact;
	int nmaster;
	double mfacts[LENGTH(tags) + 1];
	int ltaxis[3];
	int ltaxes[LENGTH(tags) + 1][3];
	int num;
	int curtag;
	int prevtag;
	int by;               /* bar geometry */
	int mx, my, mw, mh;   /* screen size */
	int wx, wy, ww, wh;   /* window area  */
	int altTabN;           /* move that many clients forward */
	int nTabs;             /* number of active clients in tag */
	int isAlt;             /* 1,0 */
	int maxWTab;
	int maxHTab;
	int gappih;           /* horizontal gap between windows */
	int gappiv;           /* vertical gap between windows */
	int gappoh;           /* horizontal outer gaps */
	int gappov;           /* vertical outer gaps */
	unsigned int msplit;
	unsigned int msplits[LENGTH(tags) + 1];
	unsigned int seltags;
	unsigned int sellt;
	unsigned int tagset[2];
	int showbar;
	int showbars[LENGTH(tags) + 1];
	int topbar;
	Client *clients;
	Client *sel;
	Client *stack;
	Client **altsnext;
	Monitor *next;
	Window barwin;
	Window tabwin;
	const Layout *lt[2];
	const Layout *lts[LENGTH(tags) + 1];
};

/* function declarations */
static void mirrorlayout(const Arg *arg);
static void rotatelayoutaxis(const Arg *arg);
static void shiftmastersplit(const Arg *arg);

void
mirrorlayout(const Arg *arg)
{
	if(!selmon->lt[selmon->sellt]->arrange)
		return;
	selmon->ltaxis[0] *= -1;
	selmon->ltaxes[selmon->curtag][0] = selmon->ltaxis[0];
	arrange(selmon);
}

void
rotatelayoutaxis(const Arg *arg)
{
	if(!selmon->lt[selmon->sellt]->arrange)
		return;
	if(arg->i == 0) {
		if(selmon->ltaxis[0] > 0)
			selmon->ltaxis[0] = selmon->ltaxis[0] + 1 > 2 ? 1 : selmon->ltaxis[0] + 1;
		else
			selmon->ltaxis[0] = selmon->ltaxis[0] - 1 < -2 ? -1 : selmon->ltaxis[0] - 1;
	} else
		selmon->ltaxis[arg->i] = selmon->ltaxis[arg->i] + 1 > 3 ? 1 : selmon->ltaxis[arg->i] + 1;
	selmon->ltaxes[selmon->curtag][arg->i] = selmon->ltaxis[arg->i];
	arrange(selmon);
}

void
shiftmastersplit(const Arg *arg)
{
	unsigned int n;
	Client *c;

	for(n = 0, c = nexttiled(selmon->clients); c; c = nexttiled(c->next), n++);
	if(!arg || !selmon->lt[selmon->sellt]->arrange || selmon->msplit + arg->i < 1 || selmon->msplit + arg->i > n)
		return;
	selmon->msplit += arg->i;
	selmon->msplits[selmon->curtag] = selmon->msplit;
	arrange(selmon);
}
