PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin

install:
	install -Dm755 ebusctl $(DESTDIR)$(BINDIR)/ebusctl

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/ebusctl

test:
	bash tests/run_tests.sh

.PHONY: install uninstall test
