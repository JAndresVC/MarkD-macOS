#!/bin/zsh

set -euo pipefail

script_dir=${0:A:h}
project_dir=${script_dir:h}
app_name="MarkD"
version="1.1"
release_channel="Stable"
default_output="$project_dir/dist/$app_name-$version-Installer.dmg"
derived_data="$project_dir/.build/ReleaseDerivedData"
app_path=${MARKD_APP_PATH:-"$derived_data/Build/Products/Release/$app_name.app"}
signing_identity=${MARKD_SIGNING_IDENTITY:-}
developer_dir=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
dmgbuild="$project_dir/.build/dmg-tools/bin/dmgbuild"
sparkle_tools="$derived_data/SourcePackages/artifacts/sparkle/Sparkle/bin"
local_feed="$project_dir/dist/updates-local"
local_port=8766
local_url="http://localhost:$local_port"
local_signing_account="com.Andres.MarkD.local-updates"
local_update=0
build_settings=()

case "${1:-}" in
    --serve-local-updates)
        if (( $# != 1 )) || [[ ! -f "$local_feed/appcast.xml" ]]; then
            print -u2 "El canal necesita un appcast. Empaqueta primero con --local-updates."
            exit 1
        fi
        print "Canal local de MarkD. Abre MarkD → Buscar actualizaciones…"
        print "Presiona Control-C cuando termines."
        exec "$project_dir/.build/dmg-tools/bin/python" -u -m http.server \
            --bind 127.0.0.1 --directory "$local_feed" "$local_port"
        ;;
    --local-updates)
        if (( $# != 1 )) || [[ -z "$signing_identity" || -n ${MARKD_APP_PATH:-} ]]; then
            print -u2 "Usa --local-updates sin ruta ni MARKD_APP_PATH y con MARKD_SIGNING_IDENTITY."
            exit 2
        fi
        local_update=1
        default_output="$project_dir/dist/$app_name-$version-Local-Installer.dmg"
        shift
        ;;
esac
output_path=${1:-$default_output}

if [[ -e "$output_path" ]]; then
    print -u2 "No se sobrescribió el archivo existente: $output_path"
    exit 2
fi

if [[ "$signing_identity" == "-" ]]; then
    print -u2 "MARKD_SIGNING_IDENTITY debe identificar un certificado del llavero."
    exit 2
fi

if [[ ! -x "$dmgbuild" ]]; then
    print -u2 "Prepara las herramientas del instalador desde la raíz del proyecto:"
    print -u2 "uv venv .build/dmg-tools"
    print -u2 "uv pip install --python .build/dmg-tools/bin/python --require-hashes -r script/dmg/requirements.txt"
    exit 1
fi

if (( local_update )); then
    if [[ -e "$local_feed/${output_path:t}" ]]; then
        print -u2 "Ya existe el DMG de esta beta en el canal local."
        exit 2
    fi
    env DEVELOPER_DIR="$developer_dir" /usr/bin/xcodebuild -quiet \
        -project "$project_dir/MarkD.xcodeproj" -scheme "$app_name" \
        -derivedDataPath "$derived_data" -resolvePackageDependencies \
        -onlyUsePackageVersionsFromResolvedFile
    if ! public_key=$("$sparkle_tools/generate_keys" --account "$local_signing_account" -p); then
        print -u2 "Inicializa la clave de Sparkle del canal local con:"
        print -u2 "'$sparkle_tools/generate_keys' --account '$local_signing_account'"
        exit 1
    fi
    build_settings+=("MARKD_UPDATE_FEED_URL=$local_url/appcast.xml" "MARKD_UPDATE_PUBLIC_KEY=$public_key")
fi

if [[ -z ${MARKD_APP_PATH:-} ]]; then
    print "Compilando $app_name $version $release_channel…"
    env DEVELOPER_DIR="$developer_dir" /usr/bin/xcodebuild \
        -quiet \
        -project "$project_dir/MarkD.xcodeproj" \
        -scheme "$app_name" \
        -configuration Release \
        -destination "platform=macOS" \
        -derivedDataPath "$derived_data" \
        -onlyUsePackageVersionsFromResolvedFile \
        ENABLE_HARDENED_RUNTIME=YES CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO \
        "${build_settings[@]}" build
fi

"$script_dir/test_bundle_metadata.sh" "$app_path"

if (( local_update )); then
    plist="$app_path/Contents/Info.plist"
    if [[ $(/usr/bin/plutil -extract SUFeedURL raw -o - "$plist") != "$local_url/appcast.xml" ||
          $(/usr/bin/plutil -extract SUPublicEDKey raw -o - "$plist") != "$public_key" ]]; then
        print -u2 "La compilación no contiene el canal o la clave pública esperados."
        exit 1
    fi
fi

actual_version=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$app_path/Contents/Info.plist")
actual_sdk=$(/usr/libexec/PlistBuddy -c "Print :DTSDKName" "$app_path/Contents/Info.plist")
actual_channel=$(/usr/libexec/PlistBuddy -c "Print :MarkDReleaseChannel" "$app_path/Contents/Info.plist")

if [[ "$actual_version" != "$version" || "$actual_channel" != "$release_channel" ]]; then
    print -u2 "Los metadatos compilados no coinciden con $version $release_channel."
    exit 1
fi

sdk_version=${actual_sdk#macosx}
if (( ${sdk_version%%.*} < 27 )); then
    print -u2 "$release_channel requiere SDK macOS 27 o posterior para incluir las pestañas nativas. SDK encontrado: $actual_sdk"
    exit 1
fi

/usr/bin/codesign --verify --deep --strict "$app_path"

signing_stage=""
local_stage=""
cleanup() {
    if [[ -n "$signing_stage" ]]; then /bin/rm -rf -- "$signing_stage"; fi
    if [[ -n "$local_stage" ]]; then /bin/rm -rf -- "$local_stage"; fi
}
trap cleanup EXIT

if [[ -n "$signing_identity" ]]; then
    signing_stage=$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/markd-signing.XXXXXX")
    staged_app="$signing_stage/$app_name.app"
    /usr/bin/ditto "$app_path" "$staged_app"
    # Sparkle's services and helpers must share the app's signing identity.
    sparkle_framework="$staged_app/Contents/Frameworks/Sparkle.framework"
    sparkle="$sparkle_framework/Versions/B"
    for component in "$sparkle"/XPCServices/*.xpc "$sparkle/Autoupdate" "$sparkle/Updater.app" "$sparkle_framework"; do
        /usr/bin/codesign --force --sign "$signing_identity" --timestamp=none \
            --preserve-metadata=identifier,entitlements,flags,runtime "$component"
    done
    /usr/bin/codesign --force --sign "$signing_identity" --timestamp=none \
        --preserve-metadata=identifier,entitlements,flags,runtime "$staged_app"
    /usr/bin/codesign --verify --deep --strict "$staged_app"
    app_path="$staged_app"
fi

# Hardened Runtime can reject an ad-hoc bundle even if codesign --verify passes.
team_for() {
    /usr/bin/codesign -dv "$1" 2>&1 | /usr/bin/awk -F= '/^TeamIdentifier=/ {print $2}'
}
team=$(team_for "$app_path")
framework="$app_path/Contents/Frameworks/Sparkle.framework"
if [[ -z "$team" || "$team" == "not set" ]]; then
    print -u2 "Firma la app y Sparkle con la misma identidad antes de empaquetar."
    exit 1
fi
for component in "$framework" "$framework"/Versions/B/{XPCServices/*.xpc,Autoupdate,Updater.app}; do
    if [[ $(team_for "$component") != "$team" ]]; then
        print -u2 "Firma incompatible en ${component:t}."
        exit 1
    fi
done

/bin/mkdir -p "${output_path:h}"

package_path="$output_path"
if (( local_update )); then
    local_stage=$(/usr/bin/mktemp -d "${output_path:h}/.markd-updates.XXXXXX")
    package_path="$local_stage/${output_path:t}"
fi

print "Creando ${output_path:t}…"
"$dmgbuild" \
    -s "$script_dir/dmg/settings.py" \
    -D "app=$app_path" \
    -D "background=$script_dir/dmg/background.png" \
    "Instalar $app_name" \
    "$package_path"

/usr/bin/hdiutil verify "$package_path"
if (( local_update )); then
    "$sparkle_tools/generate_appcast" --account "$local_signing_account" \
        --maximum-deltas 0 --download-url-prefix "$local_url/" "$local_stage"
    "$sparkle_tools/sign_update" --verify --account "$local_signing_account" "$local_stage/appcast.xml"
    /bin/mkdir -p "$local_feed"
    # A check can fetch the old catalog until its replacement is ready.
    /bin/ln "$package_path" "$output_path"
    /bin/ln "$package_path" "$local_feed/${output_path:t}"
    /bin/mv -f "$local_stage/appcast.xml" "$local_feed/appcast.xml"
    print "Catálogo local listo: $local_feed/appcast.xml"
fi
print "DMG listo: $output_path"
