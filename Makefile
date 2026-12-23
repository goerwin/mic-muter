PROJECT := MicMuter.xcodeproj
SCHEME := Mic Muter
CONFIGURATION ?= Debug
BUILD_DIR := .build
DERIVED_DATA := $(BUILD_DIR)/DerivedData
SOURCE_PACKAGES := $(BUILD_DIR)/SourcePackages
DIST_DIR := dist
APP_NAME := Mic Muter
APP_SOURCE := $(DERIVED_DATA)/Build/Products/Release/$(APP_NAME).app

# Set by CI from git tag. Default keeps `make release` working.
VERSION ?= 1.0.0
CODE_SIGNING_IDENTITY ?=
# A release signed with CODE_SIGNING_IDENTITY (CI) signs manually, for the personal team.
CODE_SIGN_STYLE ?= $(if $(strip $(CODE_SIGNING_IDENTITY)),Manual)
DEVELOPMENT_TEAM ?= $(if $(strip $(CODE_SIGNING_IDENTITY)),PCZ58H68H5)
DOTFILES_DIR ?= $(HOME)/Projects/dotfiles

CODE_SIGNING_ARGS = $(if $(strip $(CODE_SIGNING_IDENTITY)),CODE_SIGN_IDENTITY="$(CODE_SIGNING_IDENTITY)") \
	$(if $(strip $(CODE_SIGN_STYLE)),CODE_SIGN_STYLE="$(CODE_SIGN_STYLE)") \
	$(if $(strip $(DEVELOPMENT_TEAM)),DEVELOPMENT_TEAM="$(DEVELOPMENT_TEAM)")

XCODEBUILD = SWIFTPM_MODULECACHE_OVERRIDE="$(CURDIR)/$(BUILD_DIR)/SwiftPMModuleCache" xcodebuild \
	-project "$(PROJECT)" \
	-scheme "$(SCHEME)" \
	-destination 'platform=macOS' \
	-derivedDataPath "$(DERIVED_DATA)" \
	-clonedSourcePackagesDirPath "$(SOURCE_PACKAGES)" \
	CLANG_MODULE_CACHE_PATH="$(CURDIR)/$(BUILD_DIR)/ClangModuleCache"

.PHONY: ci build test lint install icons release release-patch release-minor release-major clean

build:
	@mkdir -p "$(BUILD_DIR)/SwiftPMModuleCache" "$(BUILD_DIR)/ClangModuleCache"
	$(XCODEBUILD) -configuration "$(CONFIGURATION)" MIC_MUTER_BUILD_CHANNEL=Development build

ci: lint test build

test:
	@mkdir -p "$(BUILD_DIR)/SwiftPMModuleCache"
	SWIFTPM_MODULECACHE_OVERRIDE="$(CURDIR)/$(BUILD_DIR)/SwiftPMModuleCache" swift test --scratch-path "$(BUILD_DIR)/SwiftPM"
	xcrun swiftc -parse-as-library -o "$(BUILD_DIR)/MenuBarIconSmokeTest" Sources/MicMuter/State/MicStatus.swift Sources/MicMuter/UI/Components/MicGlyph.swift Sources/MicMuter/UI/MenuBar/MenuBarIcon.swift Tests/MicMuterAppTests/MenuBarIconSmokeTest.swift
	"$(BUILD_DIR)/MenuBarIconSmokeTest"

lint:
	xcrun swift-format lint --configuration .swift-format --strict --recursive Package.swift Sources Tests

install:
	./Scripts/install.zsh

icons:
	swift "$(DOTFILES_DIR)/lib/make-icons.swift" Resources/MicMuterIcon.svg \
		--mac Resources/Assets.xcassets/AppIcon.appiconset --png 256:Resources/readme-icon.png

# Build universal Release .app and package into $(DIST_DIR) as MicMuter-$(VERSION).dmg.
release:
	@mkdir -p "$(BUILD_DIR)/SwiftPMModuleCache" "$(BUILD_DIR)/ClangModuleCache"
	$(XCODEBUILD) -configuration Release ARCHS="arm64 x86_64" ONLY_ACTIVE_ARCH=NO MARKETING_VERSION="$(VERSION)" CURRENT_PROJECT_VERSION="$(VERSION)" $(CODE_SIGNING_ARGS) build
	@test -d "$(APP_SOURCE)" || { echo "expected an app at $(APP_SOURCE)" >&2; exit 1; }
	"$(DOTFILES_DIR)/lib/mac-release/dmg.zsh" "$(APP_SOURCE)" "$(DIST_DIR)"

release-patch release-minor release-major:
	"$(DOTFILES_DIR)/lib/mac-release/tag.zsh" $(@:release-%=%)

clean:
	rm -rf "$(BUILD_DIR)" "$(DIST_DIR)"
