# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit lua-single

DESCRIPTION="Pancake-Lizard - LuaJIT-first desktop environment"
HOMEPAGE="https://github.com/pancake-lizard/pancake-lizard"
SRC_URI="https://github.com/pancake-lizard/pancake-lizard/archive/v${PV}.tar.gz"

LICENSE="BSD-3"
SLOT="0"
KEYWORDS="~amd64 ~x86"
IUSE=""

RDEPEND="
	dev-lang/luajit:2
	x11-libs/libX11
	x11-libs/libXinerama
	sys-libs/pam
	virtual/libcrypt
"
DEPEND="${RDEPEND}"

src_install() {
	lua-single_src_install() {
		# Install dispatchers
		for tool in pancake pancake-lizard sryup batter blueberry eggy eggshell; do
			dobin "tools/${tool}"
		done

		# Install system runtime modules
		exeinto /usr/lib/pancake-lizard
		doexe -r pancake
		doexe -r pancake-lizard
		doexe -r shared
	}
	lua-single_src_install
}