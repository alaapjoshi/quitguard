NAME := QuitGuard
APP := dist/$(NAME).app
CONTENTS := $(APP)/Contents
MACOS := $(CONTENTS)/MacOS
RESOURCES := $(CONTENTS)/Resources
SOURCES := Sources/*.swift
VERSION := 1.0.0

.PHONY: install run test lint release clean

$(APP)/Contents/MacOS/$(NAME): $(SOURCES) Sources/Info.plist
	mkdir -p $(MACOS) $(RESOURCES)
	swiftc $(SOURCES) -o $(MACOS)/$(NAME) \
		-framework AppKit -framework ApplicationServices -framework CoreGraphics
	cp Sources/Info.plist $(CONTENTS)/Info.plist
	codesign --force --sign - $(APP)

install: $(APP)/Contents/MacOS/$(NAME)
	mkdir -p "$(HOME)/Applications"
	rm -rf "$(HOME)/Applications/$(NAME).app"
	cp -R $(APP) "$(HOME)/Applications/$(NAME).app"

run: $(APP)/Contents/MacOS/$(NAME)
	open $(APP)

test: $(APP)/Contents/MacOS/$(NAME)
	swiftc Sources/HoldTimer.swift Tests/HoldTimerTests.swift -o /tmp/quitguard-hold-tests
	/tmp/quitguard-hold-tests
	./$(MACOS)/$(NAME) --selftest

lint:
	@set -e; for f in Sources/*.swift Tests/*.swift; do test -n "$$f"; done
	@find Sources Tests -name '*.swift' -print0 | xargs -0 wc -l | tail -1 | awk '{ if ($$1 > 400) { print "Sources/ and Tests exceed 400 lines"; exit 1 } }'
	swiftc -parse $(SOURCES)
	@grep -R "https\\?://" -n Sources/*.swift Tests/*.swift README.md Makefile 2>/dev/null && exit 1 || true
	@echo "Lint passed"

release: $(APP)/Contents/MacOS/$(NAME)
	mkdir -p dist
	rm -f dist/$(NAME)-$(VERSION).zip
	cd dist && zip -qry $(NAME)-$(VERSION).zip $(NAME).app
	@shasum -a 256 dist/$(NAME)-$(VERSION).zip

clean:
	rm -rf dist /tmp/quitguard-hold-tests
