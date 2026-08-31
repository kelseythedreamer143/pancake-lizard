PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
LIBDIR ?= $(PREFIX)/lib/pancake-lizard
SHAREDIR ?= $(PREFIX)/share/pancake-lizard

LUAJIT ?= luajit

DISPATCHERS = pancake pancake-lizard sryup batter blueberry eggy eggshell

SHARED_SRCS = ../lib/shared/log.lua ../lib/shared/version.lua ../lib/shared/fs.lua ../lib/shared/posix.lua ../lib/shared/argparse.lua ../lib/shared/ipc.lua ../lib/shared/poll.lua ../lib/shared/x11.lua ../lib/shared/desktop.lua ../lib/shared/pty.lua ../lib/shared/pam.lua ../lib/shared/home.lua ../lib/shared/dispatcher.lua

PANCAKE_SRCS = ../pancake/pancake.lua ../pancake/init.lua ../pancake/logs.lua ../pancake/main.lua
PANCAKE_LIZARD_SRCS = pancake-lizard/pancake-lizard.lua pancake-lizard/config.lua pancake-lizard/release.lua pancake-lizard/fetch.lua pancake-lizard/launcher.lua

ALL_SYSTEM_SRCS = $(PANCAKE_SRCS) $(PANCAKE_LIZARD_SRCS) $(SHARED_SRCS)

.PHONY: all install uninstall clean test check-syntax

all:
	@echo "Pancake-Lizard - LuaJIT Desktop Environment"
	@echo "No compilation needed. Run 'make install' to install."

install: $(ALL_SYSTEM_SRCS) $(addprefix ../tools/,$(DISPATCHERS))
	install -d $(DESTDIR)$(BINDIR)
	install -d $(DESTDIR)$(LIBDIR)/shared
	install -d $(DESTDIR)$(LIBDIR)/pancake
	install -d $(DESTDIR)$(LIBDIR)/pancake-lizard
	install -d $(DESTDIR)$(LIBDIR)/sryup
	install -d $(DESTDIR)$(LIBDIR)/batter
	install -d $(DESTDIR)$(LIBDIR)/blueberry
	install -d $(DESTDIR)$(LIBDIR)/eggy
	install -d $(DESTDIR)$(LIBDIR)/eggshell
	install -d $(DESTDIR)$(SHAREDIR)

	for tool in $(DISPATCHERS); do \
		install -m 755 ../tools/$$tool $(DESTDIR)$(BINDIR)/$$tool; \
	done

	cp -r ../pancake $(DESTDIR)$(LIBDIR)/
	cp -r pancake-lizard $(DESTDIR)$(LIBDIR)/
	cp -r ../sryup $(DESTDIR)$(LIBDIR)/
	cp -r ../batter $(DESTDIR)$(LIBDIR)/
	cp -r ../blueberry $(DESTDIR)$(LIBDIR)/
	cp -r ../eggy $(DESTDIR)$(LIBDIR)/
	cp -r ../eggshell $(DESTDIR)$(LIBDIR)/
	cp -r ../lib/shared $(DESTDIR)$(LIBDIR)/

	@echo "Installation complete."
	@echo "Run 'pancake --init <version>' to initialize a release and user configuration."

uninstall:
	for tool in $(DISPATCHERS); do \
		rm -f $(DESTDIR)$(BINDIR)/$$tool; \
	done
	rm -rf $(DESTDIR)$(LIBDIR)/pancake
	rm -rf $(DESTDIR)$(LIBDIR)/pancake-lizard
	rm -rf $(DESTDIR)$(LIBDIR)/sryup
	rm -rf $(DESTDIR)$(LIBDIR)/batter
	rm -rf $(DESTDIR)$(LIBDIR)/blueberry
	rm -rf $(DESTDIR)$(LIBDIR)/eggy
	rm -rf $(DESTDIR)$(LIBDIR)/eggshell
	rm -rf $(DESTDIR)$(LIBDIR)/shared

clean:
	@echo "Nothing to clean (LuaJIT project)"

test:
	@echo "Running dispatcher tests..."
	@bash ./test_dispatchers.sh

check-syntax:
	$(LUAJIT) -b ../pancake/pancake.lua /dev/null
	$(LUAJIT) -b ../pancake/init.lua /dev/null
	$(LUAJIT) -b ../pancake/logs.lua /dev/null
	$(LUAJIT) -b ../pancake/main.lua /dev/null
	$(LUAJIT) -b pancake-lizard/pancake-lizard.lua /dev/null
	$(LUAJIT) -b pancake-lizard/config.lua /dev/null
	$(LUAJIT) -b pancake-lizard/release.lua /dev/null
	$(LUAJIT) -b pancake-lizard/fetch.lua /dev/null
	$(LUAJIT) -b pancake-lizard/launcher.lua /dev/null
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
	$(LUAJIT) -b ../lib/shared/home.lua /dev/null
	$(LUAJIT) -b ../lib/shared/dispatcher.lua /dev/null
	$(LUAJIT) -b ../tools/pancake /dev/null
	$(LUAJIT) -b ../tools/pancake-lizard /dev/null
	$(LUAJIT) -b ../tools/sryup /dev/null
	$(LUAJIT) -b ../tools/batter /dev/null
	$(LUAJIT) -b ../tools/blueberry /dev/null
	$(LUAJIT) -b ../tools/eggy /dev/null
	$(LUAJIT) -b ../tools/eggshell /dev/null
	@echo "All syntax checks passed"