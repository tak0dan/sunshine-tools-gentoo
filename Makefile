# SPDX-License-Identifier: GPL-3.0-or-later
PREFIX ?= /usr/local
install:
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/sunshine-tools
	install -m755 bin/* $(DESTDIR)$(PREFIX)/bin/
	install -m644 lib/*.sh $(DESTDIR)$(PREFIX)/share/sunshine-tools/
	@echo "installed; scripts find their libs in ../lib or $(PREFIX)/share/sunshine-tools"
test:
	tests/run.sh
