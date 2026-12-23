#!/bin/bash
# Baut die App, signiert sie und lädt sie zu TestFlight hoch (nur interne Tester).
# Mit --app-store lässt sich der Build danach auch im App Store einreichen, siehe docs/app-store/README.md.
# Voraussetzungen: siehe README.md
set -euo pipefail
cd "$(dirname "$0")/.."
store=""
case "${1:-}" in
  "") ;;
  --app-store) store=1 ;;
  *) echo "Aufruf: $0 [--app-store]" >&2; exit 2 ;;
esac
if [ -n "$store" ] && [ -n "$(git status --porcelain)" ]; then
  echo "Bitte zuerst alles committen: Der Build soll zu einem Git-Commit passen." >&2; exit 1
fi
xcode="/Volumes/OWC Envoy Ultra/Applications/Xcode.app/Contents/Developer"
if [ -z "${DEVELOPER_DIR:-}" ] && [ -d "$xcode" ]; then export DEVELOPER_DIR="$xcode"; fi

# Ohne Signatur archivieren: ein Entwicklungsprofil gäbe es nur mit registriertem Apple TV.
# Signiert wird beim Export mit dem Vertriebsprofil für TestFlight.
xcodebuild archive -project Lauschbande.xcodeproj -scheme Lauschbande \
  -destination 'generic/platform=tvOS' -archivePath build/Lauschbande.xcarchive \
  CODE_SIGNING_ALLOWED=NO CURRENT_PROJECT_VERSION="$(date +%Y%m%d%H%M)"
# Die Team-ID kommt wie die Bundle-ID aus Config.xcconfig bzw. Local.xcconfig.
team=$(xcodebuild -project Lauschbande.xcodeproj -scheme Lauschbande -configuration Release -showBuildSettings 2>/dev/null \
  | awk '$1 == "DEVELOPMENT_TEAM" {print $3; exit}')
cp Tools/ExportOptions.plist build/ExportOptions.plist
plutil -insert teamID -string "$team" build/ExportOptions.plist
if [ -n "$store" ]; then plutil -replace testFlightInternalTestingOnly -bool NO build/ExportOptions.plist; fi

# Nur Systempfade: Mit rsync aus Homebrew bricht der Export mit "Copy failed" ab.
PATH=/usr/bin:/bin:/usr/sbin:/sbin xcodebuild -exportArchive -archivePath build/Lauschbande.xcarchive \
  -exportOptionsPlist build/ExportOptions.plist -exportPath build/export -allowProvisioningUpdates
echo "Hochgeladen. In einigen Minuten erscheint der Build in App Store Connect unter TestFlight."
