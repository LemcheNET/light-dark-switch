# Light/Dark Switch: a KDE Plasma 6 widget. Nothing here needs sudo.
#
#   make install     install or upgrade the widget for your user
#   make uninstall   remove it
#   make test        the offline tests, the version check, then shellcheck
#   make deb         build dist/light-dark-switch_<VERSION>_all.deb with nfpm (packaging/nfpm.yaml)

SHELL   := /bin/bash
ID      := net.lemche.colormode
DATA    := $(or $(XDG_DATA_HOME),$(HOME)/.local/share)
DEST    := $(DATA)/plasma/plasmoids/$(ID)
KPACKAGE := kpackagetool6 --type Plasma/Applet

.PHONY: help install uninstall test deb
.DEFAULT_GOAL := help

help:
	@sed -n '3,6s/^#   //p' Makefile

install:
	@if [[ -d "$(DEST)" ]]; then \
	    $(KPACKAGE) --upgrade package && echo 'A widget already on the panel shows the new version after: systemctl --user restart plasma-plasmashell'; \
	 else \
	    $(KPACKAGE) --install package && echo 'Right-click the panel, Add Widgets, "Light/Dark Switch".'; \
	 fi
	@test -x "$(DEST)/contents/code/color-mode"

uninstall:
	$(KPACKAGE) --remove $(ID)

test:
	bash test/test-color-mode.sh
	@python3 -c 'import json; v=json.load(open("package/metadata.json"))["KPlugin"]["Version"]; w=open("VERSION").read().strip(); assert v == w, f"metadata.json says {v}, VERSION says {w}"; print("version", v)'
	@if command -v shellcheck >/dev/null; then shellcheck package/contents/code/color-mode test/*.sh && echo "shellcheck clean"; \
	 else echo "shellcheck not installed: sudo apt install shellcheck"; fi

deb:
	@command -v nfpm >/dev/null || { echo "nfpm not installed: go install github.com/goreleaser/nfpm/v2/cmd/nfpm@latest"; exit 1; }
	mkdir -p dist
	VERSION=$$(cat VERSION) nfpm package --config packaging/nfpm.yaml --packager deb --target dist/
