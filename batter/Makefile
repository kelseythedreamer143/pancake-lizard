# batter - Pancake Lizard dynamic menu
# See LICENSE file for copyright and license details.

include config.mk

SRC = drw.c batter.c stest.c util.c
OBJ = $(SRC:.c=.o)

all: batter stest

.c.o:
	$(CC) -c $(CFLAGS) $<

config.h:
	cp config.def.h $@

$(OBJ): arg.h config.h config.mk drw.h

batter: batter.o drw.o util.o
	$(CC) -o $@ batter.o drw.o util.o $(LDFLAGS)

stest: stest.o
	$(CC) -o $@ stest.o $(LDFLAGS)

clean:
	rm -f batter stest $(OBJ) batter-$(VERSION).tar.gz

dist: clean
	mkdir -p batter-$(VERSION)
	cp LICENSE Makefile README arg.h config.def.h config.mk batter.1\
		drw.h util.h batter_path batter_run stest.1 $(SRC)\
		batter-$(VERSION)
	tar -cf batter-$(VERSION).tar batter-$(VERSION)
	gzip batter-$(VERSION).tar
	rm -rf batter-$(VERSION)

install: all
	mkdir -p $(DESTDIR)$(PREFIX)/bin
	cp -f batter batter_path batter_run stest $(DESTDIR)$(PREFIX)/bin
	chmod 755 $(DESTDIR)$(PREFIX)/bin/batter
	chmod 755 $(DESTDIR)$(PREFIX)/bin/batter_path
	chmod 755 $(DESTDIR)$(PREFIX)/bin/batter_run
	chmod 755 $(DESTDIR)$(PREFIX)/bin/stest
	mkdir -p $(DESTDIR)$(MANPREFIX)/man1
	sed "s/VERSION/$(VERSION)/g" < batter.1 > $(DESTDIR)$(MANPREFIX)/man1/batter.1
	sed "s/VERSION/$(VERSION)/g" < stest.1 > $(DESTDIR)$(MANPREFIX)/man1/stest.1
	chmod 644 $(DESTDIR)$(MANPREFIX)/man1/batter.1
	chmod 644 $(DESTDIR)$(MANPREFIX)/man1/stest.1

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/batter\
		$(DESTDIR)$(PREFIX)/bin/batter_path\
		$(DESTDIR)$(PREFIX)/bin/batter_run\
		$(DESTDIR)$(PREFIX)/bin/stest\
		$(DESTDIR)$(MANPREFIX)/man1/batter.1\
		$(DESTDIR)$(MANPREFIX)/man1/stest.1

.PHONY: all clean dist install uninstall
