#!/usr/bin/env bash
# Termux APK Builder v1.0.0
# Clone any Android project from GitHub and build the APK on your phone.
# The finished APK is saved to your Downloads folder.
# Telegram: https://t.me/anonymous_modder_king | https://t.me/+XFqcVyz9T78yYjg1

VERSION="1.0.0"
TG_CHANNEL="https://t.me/anonymous_modder_king"
TG_GROUP="https://t.me/+XFqcVyz9T78yYjg1"
c() { printf '\033[38;5;%sm' "$1"; }; R=$'\033[0m'

gradient() {
  local text="$1" colors=(196 202 208 214 220 226 190 154 118 82 46 51 45 39 33 99 135 171 207) i=0 ch
  while IFS= read -r -n1 ch; do
    [ -z "$ch" ] && continue
    printf '\033[38;5;%sm%s' "${colors[$((i % ${#colors[@]}))]}" "$ch"; i=$((i+1))
  done <<EOF
$text
EOF
  printf '%s\n' "$R"
}
loading() {
  local label="${1:-Loading}" frames='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏' i
  [ -t 1 ] || { echo "$label..."; return; }
  for i in $(seq 0 20); do
    printf '\r%s%s%s %s [%s%%]   ' "$(c 51)" "${frames:i%10:1}" "$R" "$label" "$((i*5))"
    sleep 0.04
  done
  printf '\r\033[K%s✔%s %s ready\n' "$(c 82)" "$R" "$label"
}
header() {
  clear 2>/dev/null || true
  gradient ' █████╗ ██████╗ ██╗  ██╗    ██████╗ ██╗   ██╗██╗██╗     ██████╗ '
  gradient '██╔══██╗██╔══██╗██║ ██╔╝    ██╔══██╗██║   ██║██║██║     ██╔══██╗'
  gradient '███████║██████╔╝█████╔╝     ██████╔╝██║   ██║██║██║     ██║  ██║'
  gradient '██╔══██║██╔═══╝ ██╔═██╗     ██╔══██╗██║   ██║██║██║     ██║  ██║'
  gradient '██║  ██║██║     ██║  ██╗    ██████╔╝╚██████╔╝██║███████╗██████╔╝'
  gradient '╚═╝  ╚═╝╚═╝     ╚═╝  ╚═╝    ╚═════╝  ╚═════╝ ╚═╝╚══════╝╚═════╝ '
  printf '%s  ⚡ TERMUX APK BUILDER v%s%s  %s| Clone → Build → APK in Downloads%s\n' "$(c 51)" "$VERSION" "$R" "$(c 244)" "$R"
  printf '%s  📢 Channel: %s%s\n' "$(c 220)" "$TG_CHANNEL" "$R"
  printf '%s  👥 Group  : %s%s\n' "$(c 220)" "$TG_GROUP" "$R"
  gradient '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━'
}

setup_env() {
  header; loading "Checking build environment"
  if ! command -v java >/dev/null 2>&1; then
    echo "  📦 Installing OpenJDK 17..."
    pkg install openjdk-17 -y || { echo "❌ JDK install failed"; return 1; }
  fi
  command -v git >/dev/null 2>&1 || pkg install git -y
  command -v aapt2 >/dev/null 2>&1 || { echo "  📦 Installing aapt2..."; pkg install aapt2 -y; }
  if ! command -v gradle >/dev/null 2>&1 && [ ! -f "$HOME/.termux-apk-builder/gradle/bin/gradle" ]; then
    echo "  📦 Downloading Gradle 8.9..."
    mkdir -p "$HOME/.termux-apk-builder"
    cd "$HOME/.termux-apk-builder" || return 1
    curl -L -o gradle.zip https://services.gradle.org/distributions/gradle-8.9-bin.zip && \
    unzip -q gradle.zip && mv gradle-8.9 gradle && rm gradle.zip
  fi
  # Android SDK (command line tools) if missing
  if [ ! -d "$HOME/android-sdk/cmdline-tools" ]; then
    echo "  📦 Downloading Android SDK command-line tools..."
    mkdir -p "$HOME/android-sdk/cmdline-tools"
    cd /tmp || return 1
    curl -L -o cmdtools.zip https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip && \
    unzip -q cmdtools.zip -d "$HOME/android-sdk/cmdline-tools" && \
    mv "$HOME/android-sdk/cmdline-tools/cmdline-tools" "$HOME/android-sdk/cmdline-tools/latest" 2>/dev/null
  fi
  export ANDROID_HOME="$HOME/android-sdk"
  export ANDROID_SDK_ROOT="$HOME/android-sdk"
  local sdkmanager="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"
  if [ -x "$sdkmanager" ] && [ ! -d "$ANDROID_HOME/platforms/android-34" ]; then
    echo "  📦 Installing Android platform 34 + build-tools (first time, be patient)..."
    yes | "$sdkmanager" --licenses >/dev/null 2>&1
    "$sdkmanager" "platforms;android-34" "build-tools;34.0.0" "platform-tools"
  fi
  termux-setup-storage 2>/dev/null
  echo "  ✅ Environment ready: $(java -version 2>&1 | head -1)"
}

build_project() {
  local repo_url="$1" name dir
  name=$(basename "$repo_url" .git)
  dir="$HOME/apk-builds/$name"
  mkdir -p "$HOME/apk-builds"
  header; loading "Cloning $name"
  if [ -d "$dir/.git" ]; then
    echo "  🔄 Updating existing clone..."
    git -C "$dir" pull || echo "  ⚠️ Pull failed, using existing code"
  else
    git clone --depth 1 "$repo_url" "$dir" || { echo "❌ Clone failed. Check the URL / repo is public or you have access."; return 1; }
  fi
  cd "$dir" || return 1
  echo "sdk.dir=$HOME/android-sdk" > local.properties
  local gradle_cmd="gradle"
  [ -x "./gradlew" ] && gradle_cmd="./gradlew"
  [ -x "$HOME/.termux-apk-builder/gradle/bin/gradle" ] && [ "$gradle_cmd" = "gradle" ] && gradle_cmd="$HOME/.termux-apk-builder/gradle/bin/gradle"
  chmod +x ./gradlew 2>/dev/null
  header; loading "Building APK (this can take several minutes)"
  echo "  🔨 Running: $gradle_cmd assembleDebug"
  "$gradle_cmd" assembleDebug --no-daemon \
    -Dorg.gradle.jvmargs="-Xmx1536m" \
    -Pandroid.aapt2FromMavenOverride="$PREFIX/bin/aapt2" 2>&1 | tail -40
  local apk
  apk=$(find . -path '*/outputs/apk/debug/*.apk' 2>/dev/null | head -1)
  if [ -n "$apk" ] && [ -f "$apk" ]; then
    local dest_dir="$HOME/storage/downloads"
    [ -d "$dest_dir" ] || dest_dir="$HOME"
    local dest="$dest_dir/${name}-debug.apk"
    cp "$apk" "$dest"
    printf '\n  %s🎉 BUILD SUCCESS!%s\n' "$(c 82)" "$R"
    printf '  📱 APK saved to: %s%s%s\n' "$(c 220)" "$dest" "$R"
    printf '  📦 Size: %s\n' "$(du -h "$dest" | cut -f1)"
    echo "  👉 Open your Downloads folder and tap the APK to install."
  else
    printf '\n  %s❌ BUILD FAILED%s — see errors above.\n' "$(c 196)" "$R"
    echo "  Common fixes: check compileSdk version in build.gradle, run setup again,"
    echo "  or share the error screenshot in our Telegram group: $TG_GROUP"
    return 1
  fi
}

menu() {
  while true; do
    header
    printf '  %s[1]%s 🔨 Build APK from GitHub repo URL\n' "$(c 82)" "$R"
    printf '  %s[2]%s 📦 Build my Dd app (Android Modding Tools)\n' "$(c 82)" "$R"
    printf '  %s[3]%s ⚙️  Setup / repair build environment\n' "$(c 82)" "$R"
    printf '  %s[4]%s 📢 Telegram channel & group\n' "$(c 82)" "$R"
    printf '  %s[0]%s 🚪 Exit\n' "$(c 196)" "$R"
    printf '\n  %sSelect option:%s ' "$(c 51)" "$R"; read -r opt
    case "$opt" in
      1) printf '  GitHub repo URL: '; read -r url
         [ -n "$url" ] && setup_env && build_project "$url"
         printf '\n  Press Enter...'; read -r _;;
      2) setup_env && build_project "https://github.com/morsalinvai21313-del/Dd.git"
         printf '\n  Press Enter...'; read -r _;;
      3) setup_env; printf '\n  Press Enter...'; read -r _;;
      4) header; printf '  📢 Channel: %s\n  👥 Group  : %s\n' "$TG_CHANNEL" "$TG_GROUP"
         printf '\n  Press Enter...'; read -r _;;
      0) echo "  👋 Goodbye! $TG_CHANNEL"; exit 0;;
      *) echo "  Invalid option."; sleep 1;;
    esac
  done
}

case "${1:-menu}" in
  setup) setup_env;;
  build) [ -n "$2" ] && setup_env && build_project "$2" || echo "Usage: builder.sh build <github-repo-url>";;
  --help|-h) echo "Usage: builder.sh [setup | build <github-repo-url>]  (no arg = menu)";;
  *) menu;;
esac
