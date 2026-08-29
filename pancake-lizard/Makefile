PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
SHAREDIR ?= $(PREFIX)/share/pancake-lizard
LIBDIR ?= $(PREFIX)/lib/pancake-lizard

LUAJIT ?= luajit

PANCAKE_SRCS = ../pancake/pancake.lua ../pancake/init.lua ../pancake/logs.lua ../pancake/main.lua
PANCAKE_LIZARD_SRCS = pancake-lizard/pancake-lizard.lua pancake-lizard/config.lua pancake-lizard/release.lua pancake-lizard/fetch.lua pancake-lizard/launcher.lua
SRYUP_SRCS = ../sryup/sryup.lua
BATTER_SRCS = ../batter/batter.lua
BLUEBERRY_SRCS = ../blueberry/blueberry.lua
EGGY_SRCS = ../eggy/eggy.lua
EGGSHELL_SRCS = ../eggshell/eggshell.lua
SHARED_SRCS = ../lib/shared/log.lua ../lib/shared/version.lua ../lib/shared/fs.lua ../lib/shared/posix.lua ../lib/shared/argparse.lua ../lib/shared/ipc.lua ../lib/shared/poll.lua ../lib/shared/x11.lua ../lib/shared/desktop.lua ../lib/shared/pty.lua ../lib/shared/pam.lua

ALL_SRCS = $(PANCAKE_SRCS) $(PANCAKE_LIZARD_SRCS) $(SRYUP_SRCS) $(BATTER_SRCS) $(BLUEBERRY_SRCS) $(EGGY_SRCS) $(EGGSHELL_SRCS) $(SHARED_SRCS)

.PHONY: all install uninstall clean test

all:
	@echo "Pancake-Lizard - LuaJIT Desktop Environment"
	@echo "No compilation needed. Run 'make install' to install."

install: $(ALL_SRCS)
	install -d $(DESTDIR)$(BINDIR)
	install -d $(DESTDIR)$(LIBDIR)
	install -d $(DESTDIR)$(SHAREDIR)

	install -m 755 ../pancake/pancake.lua $(DESTDIR)$(BINDIR)/pancake
	install -m 755 pancake-lizard/pancake-lizard.lua $(DESTDIR)$(BINDIR)/pancake-lizard

	cp -r ../pancake $(DESTDIR)$(LIBDIR)/
	cp -r pancake-lizard $(DESTDIR)$(LIBDIR)/
	cp -r ../sryup $(DESTDIR)$(LIBDIR)/
	cp -r ../batter $(DESTDIR)$(LIBDIR)/
	cp -r ../blueberry $(DESTDIR)$(LIBDIR)/
	cp -r ../eggy $(DESTDIR)$(LIBDIR)/
	cp -r ../eggshell $(DESTDIR)$(LIBDIR)/
	cp -r ../lib/shared $(DESTDIR)$(LIBDIR)/

	sed -i '1s|.*|#!/usr/bin/env luajit|' $(DESTDIR)$(BINDIR)/pancake
	sed -i '1s|.*|#!/usr/bin/env luajit|' $(DESTDIR)$(BINDIR)/pancake-lizard

	@echo "Installation complete."
	@echo "Run 'pancake --init <version>' to initialize a release."

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/pancake
	rm -f $(DESTDIR)$(BINDIR)/pancake-lizard
	rm -rf $(DESTDIR)$(LIBDIR)/pancake
	rm -rf $(DESTDIR)$(LIBDIR)/pancake-lizard
	rm -rf $(DESTDIR)$(LIBDIR)/sryup
	rm -rf $(DESTDIR)$(LIBDIR)/batter
	rm -rf $(DESTDIR)$(LIBDIR)/blueberry
	rm -rf $(DESTDIR)$(LIBDIR)/eggy
	rm -rf $(DESTDIR)$(LIBDIR)/eggshell
	rm -rf $(DESTDIR)$(LIBDI../lib/shared

clean:
	@echo "Nothing to clean (LuaJIT project)"

test:
	LUA_PATH="$(LIBDIR)/?.lua;$(LIBDI../lib/shared/?.lua;$(LIBDIR)/pancake/?.lua;$(LIBDIR)/pancake-lizard/?.lua;$(LIBDIR)/sryup/?.lua;$(LIBDIR)/batter/?.lua;$(LIBDIR)/blueberry/?.lua;$(LIBDIR)/eggy/?.lua;$(LIBDIR)/eggshell/?.lua;;" $(LUAJIT) -e "require('log'); require('version'); require('fs'); require('posix'); require('argparse'); require('ipc'); require('poll'); require('x11'); require('desktop'); require('pty'); require('pam'); require('sryup'); require('batter'); require('blueberry'); require('eggy'); require('eggshell'); print('All modules load OK')"

check-syntax:
	$(LUAJIT) -b ../pancake/pancake.lua /dev/null
	$(LUAJIT) -b pancake-lizard/pancake-lizard.lua /dev/null
	$(LUAJIT) -b ../sryup/sryup.lua /dev/null
	$(LUAJIT) -b ../batter/batter.lua /dev/null
	$(LUAJIT) -b ../blueberry/blueberry.lua /dev/null
	$(LUAJIT) -b ../eggy/eggy.lua /dev/null
	$(LUAJIT) -b ../eggshell/eggshell.lua /dev/null
	$(LUAJIT) -b ../lib/shared/log.lua /dev/null
	$(LUAJIT) -b ../lib/shared/version.lua /dev/null
	$(LUAJIT) -b ../lib/shared/fs.lua /dev/null
	$(LUAJIT) -b ../lib/shared/posix.lua /dev/null
	$(LUAJIT) -b ../lib/shared/argparse.lua /dev/null
	$(LUAJIT) -b ../lib/shared/ipc.lua /dev/null
	$(LUAJIT) -b ../lib/shared/poll.lua /dev/null
	$(LUAJIT) -b ../lib/shared/x11.lua /dev/null
	$(LUAJIT) -b ../lib/shared/desktop.lua /dev/null
	$(LUAJIT) -b ../lib/shared/pty.lua /dev/null
	$(LUAJIT) -b ../lib/shared/pam.lua /dev/null
