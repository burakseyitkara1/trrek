.PHONY: release build test format lint check hooks clean app install icon perf dmg

# On Command Line Tools-only hosts, swiftlint needs TOOLCHAIN_DIR to find sourcekitd, and
# swift test needs the Testing macro plugin path passed explicitly (otherwise it is
# intermittently missing). Xcode hosts need neither.
DEVELOPER_DIR_PATH := $(shell xcode-select -p 2>/dev/null)
ifeq ($(DEVELOPER_DIR_PATH),/Library/Developer/CommandLineTools)
LINT_ENV := TOOLCHAIN_DIR=$(DEVELOPER_DIR_PATH)
TEST_FLAGS := -Xswiftc -plugin-path -Xswiftc $(DEVELOPER_DIR_PATH)/usr/lib/swift/host/plugins/testing
endif

build:
	swift build -c release --arch arm64

test:
	swift test $(TEST_FLAGS)

format:
	swiftformat .

lint:
	@command -v swiftformat >/dev/null || { echo "swiftformat is not installed (brew install swiftformat)"; exit 1; }
	@command -v swiftlint >/dev/null || { echo "swiftlint is not installed (brew install swiftlint)"; exit 1; }
	swiftformat --lint . && $(LINT_ENV) swiftlint lint --strict

check: test lint

hooks:
	scripts/install-hooks.sh

# The version defaults to the one in Sources/TrrekEngine/Version.swift; pass VERSION=X.Y.Z to override.
VERSION ?= $(shell sed -nE 's/.*string = "([0-9]+\.[0-9]+\.[0-9]+)".*/\1/p' Sources/TrrekEngine/Version.swift)
BUILD ?= 1

# Package dist/trrek.app (signed with the local identity when present, ad-hoc otherwise).
app:
	scripts/build-app.sh --version $(VERSION) --build $(BUILD)

# Build an unsigned preview of the release disk image, dist/trrek.dmg.
dmg: app
	scripts/make-dmg.sh dist/trrek.app dist/trrek.dmg

# Install into ~/Applications and register with Launch Services.
install: app
	mkdir -p ~/Applications && rm -rf ~/Applications/trrek.app && cp -R dist/trrek.app ~/Applications/ && /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f ~/Applications/trrek.app

# Generate dist/AppIcon.icns.
icon:
	scripts/make-icon.sh dist/AppIcon.icns

# Idle check of the installed (or dist) app: fails above 15 MB physical footprint or 1% CPU.
perf:
	scripts/perf.sh

clean:
	rm -rf .build dist

# Signed, notarized release published to GitHub (see scripts/release.sh). Usage: make release VERSION=X.Y.Z
release:
	scripts/release.sh --version $(VERSION)
