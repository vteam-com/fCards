#!/bin/sh
# Builds the beta for TestFlight and Google Play. Runs on the Mac.
#
# Usage: tool/release_beta.sh ios | android
#   ios      builds and uploads to App Store Connect, where TestFlight picks it up
#   android  builds the signed app bundle to drop on Play Console > Internal testing
set -eu

cd "$(dirname "$0")/.."

# The stores refuse a build number they have seen, so count the commits.
BUILD_NUMBER=$(git rev-list --count HEAD)

# The build itself rewrites the translations and the Swift package lists.
if [ -n "$(git status --porcelain --untracked-files=no -- . ':!lib/gen' ':!*Package.resolved')" ]; then
  echo "ERROR: commit your changes first, so the beta matches a commit."
  exit 1
fi
if grep -q 'YOUR_PROJECT_ID' lib/models/app/firebase_options.dart; then
  echo "ERROR: lib/models/app/firebase_options.dart holds the example values."
  exit 1
fi

case "${1:-}" in
  ios)
    flutter build ipa --release --build-number="$BUILD_NUMBER"
    # This framework ships without two entries Apple requires (error 90057).
    # The export below signs it again.
    PLIST=build/ios/archive/Runner.xcarchive/Products/Applications/Runner.app/Frameworks/TensorFlowLiteC.framework/Info.plist
    plutil -replace MinimumOSVersion -string 26.0 "$PLIST"
    plutil -replace CFBundleShortVersionString -string 0.0.20240626 "$PLIST"
    xcodebuild -exportArchive \
      -archivePath build/ios/archive/Runner.xcarchive \
      -exportOptionsPlist ios/ExportOptions.plist \
      -exportPath build/ios/upload \
      -allowProvisioningUpdates
    ;;
  android)
    if [ ! -f android/key.properties ]; then
      echo "ERROR: android/key.properties is missing. See PUBLISH.md."
      exit 1
    fi
    flutter build appbundle --release --build-number="$BUILD_NUMBER"
    echo "Upload build/app/outputs/bundle/release/app-release.aab"
    ;;
  *)
    echo "Usage: $0 ios | android"
    exit 1
    ;;
esac
