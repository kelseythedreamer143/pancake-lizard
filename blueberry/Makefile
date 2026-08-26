# blueberry - Pancake Lizard terminal emulator
# See LICENSE file for copyright and license details.
.POSIX:

include config.mk

SRC = blueberry.c x.c rowcolumn_diacritics_helpers.c graphics.c
OBJ = $(SRC:.c=.o)

all: blueberry

config.h:
	cp config.def.h config.h

.c.o:
	$(CC) $(STCFLAGS) -c $<

blueberry.o: config.h st.h win.h graphics.h
x.o: arg.h config.h st.h win.h graphics.h
graphics.c: graphics.h khash.h kvec.h st.h

$(OBJ): config.h config.mk

blueberry: $(OBJ)
	$(CC) -o $@ $(OBJ) $(STLDFLAGS)

clean:
	rm -f blueberry $(OBJ) blueberry-$(VERSION).tar.gz

dist: clean
	mkdir -p blueberry-$(VERSION)
	cp -R FAQ LEGACY TODO LICENSE Makefile README config.mk\
		config.def.h st.info blueberry.1 arg.h st.h win.h $(SRC)\
		blueberry-$(VERSION)
	tar -cf - blueberry-$(VERSION) | gzip > blueberry-$(VERSION).tar.gz
	rm -rf blueberry-$(VERSION)

install: blueberry
	mkdir -p $(DESTDIR)$(PREFIX)/bin
	cp -f blueberry $(DESTDIR)$(PREFIX)/bin
	chmod 755 $(DESTDIR)$(PREFIX)/bin/blueberry
	mkdir -p $(DESTDIR)$(MANPREFIX)/man1
	sed "s/VERSION/$(VERSION)/g" < blueberry.1 > $(DESTDIR)$(MANPREFIX)/man1/blueberry.1
	chmod 644 $(DESTDIR)$(MANPREFIX)/man1/blueberry.1
	tic -sx st.info
	@echo Please see the README file regarding the terminfo entry of blueberry.

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/blueberry
	rm -f $(DESTDIR)$(MANPREFIX)/man1/blueberry.1

.PHONY: all clean dist install uninstall
