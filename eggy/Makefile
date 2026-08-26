# eggy - Pancake Lizard screen locker
# See LICENSE file for copyright and license details.

include config.mk

SRC = eggy.c ${COMPATSRC}
OBJ = ${SRC:.c=.o}

all: eggy

.c.o:
	${CC} -c ${CFLAGS} $<

${OBJ}: config.h config.mk arg.h util.h

config.h:
	cp config.def.h $@

eggy: ${OBJ}
	${CC} -o $@ ${OBJ} ${LDFLAGS}

clean:
	rm -f eggy ${OBJ} eggy-${VERSION}.tar.gz

dist: clean
	mkdir -p eggy-${VERSION}
	cp -R LICENSE Makefile README eggy.1 config.mk \
		${SRC} config.def.h arg.h util.h eggy-${VERSION}
	tar -cf eggy-${VERSION}.tar eggy-${VERSION}
	gzip eggy-${VERSION}.tar
	rm -rf eggy-${VERSION}

install: all
	mkdir -p ${DESTDIR}${PREFIX}/bin
	cp -f eggy ${DESTDIR}${PREFIX}/bin
	chmod 755 ${DESTDIR}${PREFIX}/bin/eggy
	chmod u+s ${DESTDIR}${PREFIX}/bin/eggy
	mkdir -p ${DESTDIR}${MANPREFIX}/man1
	sed "s/VERSION/${VERSION}/g" <eggy.1 >${DESTDIR}${MANPREFIX}/man1/eggy.1
	chmod 644 ${DESTDIR}${MANPREFIX}/man1/eggy.1

uninstall:
	rm -f ${DESTDIR}${PREFIX}/bin/eggy
	rm -f ${DESTDIR}${MANPREFIX}/man1/eggy.1

.PHONY: all clean dist install uninstall
