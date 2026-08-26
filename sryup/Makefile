# sryup - Pancake Lizard window manager
# See LICENSE file for copyright and license details.

include config.mk

SRC = drw.c sryup.c util.c
OBJ = ${SRC:.c=.o}

all: sryup

.c.o:
	${CC} -c ${CFLAGS} $<

${OBJ}: config.h config.mk

config.h:
	cp config.def.h $@

sryup: ${OBJ}
	${CC} -o $@ ${OBJ} ${LDFLAGS}

clean:
	rm -f sryup ${OBJ} sryup-${VERSION}.tar.gz

dist: clean
	mkdir -p sryup-${VERSION}
	cp -R LICENSE Makefile README config.def.h config.mk\
		sryup.1 drw.h util.h ${SRC} sryup.png transient.c sryup-${VERSION}
	tar -cf sryup-${VERSION}.tar sryup-${VERSION}
	gzip sryup-${VERSION}.tar
	rm -rf sryup-${VERSION}

install: all
	mkdir -p ${DESTDIR}${PREFIX}/bin
	cp -f sryup ${DESTDIR}${PREFIX}/bin
	chmod 755 ${DESTDIR}${PREFIX}/bin/sryup
	mkdir -p ${DESTDIR}${MANPREFIX}/man1
	sed "s/VERSION/${VERSION}/g" < sryup.1 > ${DESTDIR}${MANPREFIX}/man1/sryup.1
	chmod 644 ${DESTDIR}${MANPREFIX}/man1/sryup.1

uninstall:
	rm -f ${DESTDIR}${PREFIX}/bin/sryup\
		${DESTDIR}${MANPREFIX}/man1/sryup.1

.PHONY: all clean dist install uninstall
