#!/bin/bash
# Jerry macOS release builder.
# Usage: ./release.sh [universal|arm64|x86_64|all]
# Default: all three builds, minimum macOS Ventura 13.0.
#
# Optional:
#   TEAM=YOUR_TEAM_ID
#   MACOS_MIN_VERSION=13.0
#   SIGN_IDENTITY="Developer ID Application: Name (TEAMID)"
#   NOTARY_PROFILE=jerry
#   PROJECT=jerry.xcodeproj SCHEME=jerry APP_NAME=Jerry DIST_DIR=build/dist

set -Eeuo pipefail

ARCH_MODE="${1:-all}"
TEAM="${TEAM:-6X566R9P46}"
MACOS_MIN_VERSION="${MACOS_MIN_VERSION:-13.0}"
SIGN_IDENTITY="${SIGN_IDENTITY:-}"
NOTARY_PROFILE="${NOTARY_PROFILE:-jerry}"
PROJECT="${PROJECT:-jerry.xcodeproj}"
SCHEME="${SCHEME:-jerry}"
APP_NAME="${APP_NAME:-Jerry}"
DIST_DIR="${DIST_DIR:-build/dist}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

log() { printf '\n==> %s\n' "$*"; }
die() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

command -v xcodebuild >/dev/null 2>&1 || die "xcodebuild not found; select/install Xcode."
command -v codesign >/dev/null 2>&1 || die "codesign not found."
[[ -d "$PROJECT" ]] || die "Xcode project not found: $PROJECT"
[[ "$MACOS_MIN_VERSION" == "13.0" ]] || die "This release is deliberately pinned to macOS 13.0+ (Ventura)."

case "$ARCH_MODE" in
  universal) ARCH_LIST=("universal:arm64 x86_64") ;;
  arm64)     ARCH_LIST=("arm64:arm64") ;;
  x86_64)    ARCH_LIST=("x86_64:x86_64") ;;
  all)       ARCH_LIST=("universal:arm64 x86_64" "arm64:arm64" "x86_64:x86_64") ;;
  *)         die "Use universal, arm64, x86_64, or all." ;;
esac

[[ -n "$TEAM" ]] || die "Set TEAM to your Apple Developer Team ID."
[[ -n "$NOTARY_PROFILE" ]] || die "Set NOTARY_PROFILE to your saved notarytool Keychain profile."

if [[ -z "$SIGN_IDENTITY" ]]; then
  SIGN_IDENTITY="$(
    security find-identity -v -p codesigning 2>/dev/null |
      awk -v team="($TEAM)" '/Developer ID Application:/ && index($0, team) {
        n = split($0, fields, "\""); if (n >= 2) { print fields[2]; exit }
      }'
  )"
fi
[[ -n "$SIGN_IDENTITY" ]] || die "No Developer ID Application identity found for team $TEAM."
security find-identity -v -p codesigning 2>/dev/null | grep -Fq "$SIGN_IDENTITY" ||
  die "Signing identity is not installed in Keychain: $SIGN_IDENTITY"

mkdir -p "$DIST_DIR"
DIST_DIR="$(cd "$DIST_DIR" && pwd)"

build_one() {
  local arch_label="$1" archs_setting="$2"
  local work="build/release-${arch_label}-macos${MACOS_MIN_VERSION}"
  local archive="$work/${SCHEME}.xcarchive"
  local export_dir="$work/export"
  local dmg_root="$work/dmg-root"

  log "Archiving ${APP_NAME} (${arch_label}) for macOS ${MACOS_MIN_VERSION}+"
  rm -rf "$work"
  mkdir -p "$work"

  xcodebuild \
    -project "$PROJECT" \
    -scheme "$SCHEME" \
    -configuration Release \
    -destination 'generic/platform=macOS' \
    -archivePath "$archive" \
    -derivedDataPath "$work/DerivedData" \
    archive \
    ARCHS="$archs_setting" \
    ONLY_ACTIVE_ARCH=NO \
    MACOSX_DEPLOYMENT_TARGET="$MACOS_MIN_VERSION" \
    ENABLE_HARDENED_RUNTIME=YES \
    CODE_SIGN_STYLE=Manual \
    CODE_SIGN_IDENTITY="$SIGN_IDENTITY" \
    DEVELOPMENT_TEAM="$TEAM" \
    OTHER_CODE_SIGN_FLAGS="--timestamp"

  cat > "$work/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key><string>developer-id</string>
  <key>teamID</key><string>${TEAM}</string>
  <key>signingStyle</key><string>manual</string>
  <key>signingCertificate</key><string>${SIGN_IDENTITY}</string>
</dict>
</plist>
PLIST

  log "Exporting Developer ID application"
  xcodebuild -exportArchive \
    -archivePath "$archive" \
    -exportPath "$export_dir" \
    -exportOptionsPlist "$work/ExportOptions.plist"

  local app=""
  while IFS= read -r candidate; do
    if [[ -d "$candidate" ]]; then app="$candidate"; break; fi
  done < <(find "$export_dir" -maxdepth 3 -type d -name '*.app' -print)
  [[ -n "$app" && -d "$app/Contents" ]] || die "No exported .app found in $export_dir"

  local info="$app/Contents/Info.plist"
  local executable version build_number bundle_id binary actual_archs
  executable=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$info")
  version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$info")
  build_number=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$info")
  bundle_id=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$info")
  binary="$app/Contents/MacOS/$executable"
  [[ -f "$binary" ]] || die "Main executable missing: $binary"

  log "Checking architecture slices"
  actual_archs="$(lipo -archs "$binary")"
  printf 'Architectures: %s\n' "$actual_archs"
  case "$arch_label" in
    universal)
      [[ " $actual_archs " == *" arm64 "* && " $actual_archs " == *" x86_64 "* ]] ||
        die "Universal executable must contain arm64 and x86_64."
      ;;
    arm64)  [[ " $actual_archs " == *" arm64 "* ]] || die "arm64 slice missing." ;;
    x86_64) [[ " $actual_archs " == *" x86_64 "* ]] || die "x86_64 slice missing." ;;
  esac

  log "Verifying app code signature"
  codesign --verify --deep --strict --verbose=2 "$app"

  rm -rf "$dmg_root"
  mkdir -p "$dmg_root"
  ditto "$app" "$dmg_root/${APP_NAME}.app"
  ln -s /Applications "$dmg_root/Applications"

  local dmg="$DIST_DIR/${APP_NAME}-${version}-${build_number}-macos13plus-${arch_label}.dmg"
  rm -f "$dmg"
  log "Creating and signing DMG"
  hdiutil create -volname "$APP_NAME" -srcfolder "$dmg_root" -ov -format UDZO "$dmg"
  codesign --force --sign "$SIGN_IDENTITY" --timestamp "$dmg"
  codesign --verify --verbose=2 "$dmg"

  log "Submitting DMG to Apple notarization"
  xcrun notarytool submit "$dmg" \
    --keychain-profile "$NOTARY_PROFILE" \
    --wait \
    --output-format json | tee "$work/notarization.json"

  log "Stapling and validating notarization ticket"
  xcrun stapler staple "$dmg"
  xcrun stapler validate "$dmg"
  spctl --assess --type open --context context:primary-signature --verbose=4 "$dmg"

  printf '\nREADY: %s\n' "$dmg"
  printf 'Bundle: %s | Version: %s (%s) | Minimum macOS: %s | Architectures: %s\n' \
    "$bundle_id" "$version" "$build_number" "$MACOS_MIN_VERSION" "$actual_archs"
}

for entry in "${ARCH_LIST[@]}"; do
  label="${entry%%:*}"
  archs="${entry#*:}"
  build_one "$label" "$archs"
done

log "Generating SHA-256 checksums"
(
  cd "$DIST_DIR"
  shopt -s nullglob
  dmg_files=(./*.dmg)
  ((${#dmg_files[@]} > 0)) || exit 1
  shasum -a 256 "${dmg_files[@]}" > SHA256SUMS.txt
)

printf '\nAll requested builds completed and notarized.\n'
printf 'Distribution directory: %s\n' "$DIST_DIR"
