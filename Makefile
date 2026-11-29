.PHONY: project build test dmg clean

PROJECT := PortholeDefaults.xcodeproj
SCHEME := PortholeDefaults
APP := Porthole Defaults
BUILD_DIR := .build/xcode
RELEASE_DIR := .build/release
VERSION := $(shell sed -n 's/.*MARKETING_VERSION: "\(.*\)"/\1/p' project.yml)
DMG := $(RELEASE_DIR)/Porthole-Defaults-$(VERSION).dmg
# Saved once with: xcrun notarytool store-credentials porthole-defaults
NOTARY_PROFILE ?= porthole-defaults

## Generate the Xcode project (needs XcodeGen)
project:
	xcodegen generate --quiet

build: project
	xcodebuild build -project $(PROJECT) -scheme $(SCHEME) -destination 'generic/platform=macOS' \
		-derivedDataPath $(BUILD_DIR) CODE_SIGNING_ALLOWED=NO -quiet

test: project
	xcodebuild test -project $(PROJECT) -scheme $(SCHEME) -destination 'platform=macOS' \
		-derivedDataPath $(BUILD_DIR) -quiet CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=

## Signed and notarized disk image. Needs a Developer ID Application certificate, DEVELOPMENT_TEAM in
## Config/Local.xcconfig and the saved notarytool credentials. Uploads the image to Apple's notary service only.
dmg: project
	rm -rf $(RELEASE_DIR)
	mkdir -p $(RELEASE_DIR)/image
	xcodebuild archive -project $(PROJECT) -scheme $(SCHEME) -configuration Release \
		-destination 'generic/platform=macOS' -archivePath $(RELEASE_DIR)/$(SCHEME).xcarchive \
		-derivedDataPath $(BUILD_DIR) -allowProvisioningUpdates -quiet
	xcodebuild -exportArchive -archivePath $(RELEASE_DIR)/$(SCHEME).xcarchive \
		-exportOptionsPlist Config/ExportOptions.plist -exportPath $(RELEASE_DIR)/export -allowProvisioningUpdates
	codesign --verify --strict --deep "$(RELEASE_DIR)/export/$(APP).app"
	cp -R "$(RELEASE_DIR)/export/$(APP).app" $(RELEASE_DIR)/image/
	ln -s /Applications $(RELEASE_DIR)/image/Applications
	hdiutil create -volname "$(APP)" -srcfolder $(RELEASE_DIR)/image -format UDZO -ov "$(DMG)"
	codesign --sign "Developer ID Application" --timestamp "$(DMG)"
	xcrun notarytool submit "$(DMG)" --keychain-profile "$(NOTARY_PROFILE)" --wait
	xcrun stapler staple "$(DMG)"
	spctl --assess --type open --context context:primary-signature --verbose "$(DMG)"
	@echo "Ready: $(DMG)"

clean:
	rm -rf .build $(PROJECT)
