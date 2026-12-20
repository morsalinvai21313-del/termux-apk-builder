#!/usr/bin/env bash
# Termux APK Builder v2.0.2
# Clone any Android project from GitHub and build the APK on your phone.
# The finished APK is saved to your Downloads folder.
# Telegram: https://t.me/anonymous_modder_king | https://t.me/+XFqcVyz9T78yYjg1

VERSION="2.0.2"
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

# ---------- v2.0 power features ----------
doctor() {
  header; loading "Running system doctor"
  printf '  %-22s %s\n' "Termux:" "${TERMUX_VERSION:-unknown}"
  printf '  %-22s %s\n' "Java:" "$(command -v java >/dev/null && java -version 2>&1 | head -1 || echo 'not installed')"
  printf '  %-22s %s\n' "Git:" "$(git --version 2>/dev/null || echo 'not installed')"
  printf '  %-22s %s\n' "GitHub login:" "$(gh auth status 2>&1 | grep -m1 'Logged in' || echo 'not logged in')"
  printf '  %-22s %s\n' "Free storage:" "$(df -h "$HOME" | awk 'NR==2{print $4}')"
  printf '  %-22s %s\n' "RAM total:" "$(awk '/MemTotal/{printf "%.1f GB",$2/1048576}' /proc/meminfo 2>/dev/null)"
  printf '  %-22s %s\n' "Android platforms:" "$(ls "$HOME/android-sdk/platforms" 2>/dev/null | tr '\n' ' ' | grep . || echo none)"
  printf '  %-22s %s\n' "Downloads folder:" "$([ -d "$HOME/storage/downloads" ] && echo OK || echo 'run termux-setup-storage')"
}
check_resources() {
  local free_kb; free_kb=$(df -k "$HOME" | awk 'NR==2{print $4}')
  if [ -n "$free_kb" ] && [ "$free_kb" -lt 4194304 ]; then
    echo "  ⚠️ Less than 4 GB free storage. Build may fail — free some space first."
  fi
}
detect_compile_sdk() {
  # Read compileSdk from the project itself instead of guessing.
  grep -RhoE 'compileSdk[ =]+[0-9]+(\.[0-9]+)?|compileSdkVersion[ =]+[0-9]+' \
    --include='*.gradle' --include='*.gradle.kts' . 2>/dev/null \
    | grep -oE '[0-9]+(\.[0-9]+)?' | sort -rn | head -1
}
ensure_platform() {
  local sdk="$1" sdkmanager="$HOME/android-sdk/cmdline-tools/latest/bin/sdkmanager"
  [ -n "$sdk" ] || sdk="36.1"
  if [ -x "$sdkmanager" ] && [ ! -d "$HOME/android-sdk/platforms/android-$sdk" ]; then
    echo "  📦 Project needs Android platform $sdk — installing..."
    yes | "$sdkmanager" --licenses >/dev/null 2>&1
    "$sdkmanager" --sdk_root="$HOME/android-sdk" "platforms;android-$sdk" "build-tools;36.0.0" "platform-tools" \
      || echo "  ⚠️ Platform $sdk install failed; build will show the exact error."
  fi
}
apk_info() {
  local apk="$1" aapt
  aapt=$(ls "$HOME"/android-sdk/build-tools/*/aapt2 2>/dev/null | head -1)
  [ -n "$aapt" ] && "$aapt" dump badging "$apk" 2>/dev/null | grep -E "^package:|application-label:" | head -2
  command -v sha256sum >/dev/null && echo "  🔐 SHA256: $(sha256sum "$apk" | cut -c1-32)..."
}
notify_done() {
  command -v termux-notification >/dev/null 2>&1 && \
    termux-notification --title "APK Builder" --content "$1" 2>/dev/null
  command -v termux-vibrate >/dev/null 2>&1 && termux-vibrate -d 300 2>/dev/null
  return 0
}

setup_env() {
  header; loading "Checking build environment"
  check_resources
  command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock 2>/dev/null
  if ! command -v java >/dev/null 2>&1; then
    echo "  📦 Installing OpenJDK 17..."
    pkg install openjdk-17 -y || { echo "❌ JDK install failed"; return 1; }
  fi
  command -v git >/dev/null 2>&1 || pkg install git -y
  for tool in curl unzip gh; do command -v "$tool" >/dev/null 2>&1 || pkg install "$tool" -y; done
  command -v aapt2 >/dev/null 2>&1 || { echo "  📦 Installing aapt2..."; pkg install aapt2 -y; }
  # An older builder version downloaded Gradle 8.9, which crashes with
  # BufferOverflowException on AGP 9 projects. Replace any wrong version.
  if [ -f "$HOME/.termux-apk-builder/gradle/bin/gradle" ] && \
     ! "$HOME/.termux-apk-builder/gradle/bin/gradle" --version 2>/dev/null | grep -q "Gradle 9.3.1"; then
    echo "  🔄 Old Gradle found — replacing with Gradle 9.3.1..."
    rm -rf "$HOME/.termux-apk-builder/gradle" "$HOME/.gradle/caches/configuration-cache"
  fi
  if [ ! -f "$HOME/.termux-apk-builder/gradle/bin/gradle" ]; then
    echo "  📦 Downloading Gradle 9.3.1 (matches the Dd project)..."
    mkdir -p "$HOME/.termux-apk-builder"
    cd "$HOME/.termux-apk-builder" || return 1
    curl -fL -o gradle.zip https://services.gradle.org/distributions/gradle-9.3.1-bin.zip && \
    unzip -oq gradle.zip && mv gradle-9.3.1 gradle && rm gradle.zip || { echo "❌ Gradle download failed"; return 1; }
  fi
  # Android SDK (command line tools) if missing
  if [ ! -d "$HOME/android-sdk/cmdline-tools" ]; then
    echo "  📦 Downloading Android SDK command-line tools..."
    mkdir -p "$HOME/android-sdk/cmdline-tools"
    # Termux has no /tmp on Android; use its own temp folder instead.
    local tmp_dir="${TMPDIR:-$HOME/.termux-apk-builder/tmp}"
    mkdir -p "$tmp_dir" && cd "$tmp_dir" || return 1
    curl -fL -o cmdtools.zip https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip && \
    unzip -oq cmdtools.zip -d "$HOME/android-sdk/cmdline-tools" && \
    mv "$HOME/android-sdk/cmdline-tools/cmdline-tools" "$HOME/android-sdk/cmdline-tools/latest" || { echo "❌ Android SDK download failed"; return 1; }
  fi
  export ANDROID_HOME="$HOME/android-sdk"
  export ANDROID_SDK_ROOT="$HOME/android-sdk"
  local sdkmanager="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"
  if [ -x "$sdkmanager" ] && [ ! -d "$ANDROID_HOME/platforms/android-36.1" ]; then
    echo "  📦 Installing Android platform 36.1 + build-tools (Dd uses compileSdk 36, minorApiLevel 1) (first time, be patient)..."
    yes | "$sdkmanager" --licenses >/dev/null 2>&1
    "$sdkmanager" --sdk_root="$ANDROID_HOME" "platforms;android-36.1" "build-tools;36.0.0" "platform-tools"
  fi
  # Only set up storage when Downloads is not linked yet.
  # Running it every time makes Termux stop and ask for confirmation,
  # which looks like the tool is stuck.
  if [ ! -d "$HOME/storage/downloads" ]; then
    echo "  📁 Setting up storage access (allow permission if Android asks)..."
    yes | termux-setup-storage 2>/dev/null
  fi
  echo "  ✅ Environment ready: $(java -version 2>&1 | head -1)"
}

build_project() {
  local repo_url="$1" branch="${2:-}" variant="${3:-debug}" name dir
  name=$(basename "$repo_url" .git)
  dir="$HOME/apk-builds/$name"
  mkdir -p "$HOME/apk-builds"
  header; loading "Cloning $name"
  if [ -d "$dir/.git" ]; then
    echo "  🔄 Updating existing clone..."
    git -C "$dir" pull || echo "  ⚠️ Pull failed, using existing code"
  else
    if ! git clone --depth 1 ${branch:+--branch "$branch"} "$repo_url" "$dir" 2>/dev/null; then
      # Private repo (like Dd): plain https clone cannot work without login.
      echo "  🔐 This looks like a private repo. Logging in with GitHub CLI..."
      gh auth status >/dev/null 2>&1 || gh auth login
      local slug
      slug=$(printf '%s' "$repo_url" | sed -E 's#.*github.com[:/]##; s#\.git$##')
      gh repo clone "$slug" "$dir" -- --depth 1 ${branch:+--branch "$branch"} || { echo "❌ Clone failed even after GitHub login."; return 1; }
    fi
  fi
  cd "$dir" || return 1
  echo "sdk.dir=$HOME/android-sdk" > local.properties
  local detected_sdk; detected_sdk=$(detect_compile_sdk)
  [ -n "$detected_sdk" ] && echo "  🎯 Detected compileSdk: $detected_sdk"
  ensure_platform "$detected_sdk"
  local gradle_cmd="gradle"
  [ -x "./gradlew" ] && gradle_cmd="./gradlew"
  [ -x "$HOME/.termux-apk-builder/gradle/bin/gradle" ] && [ "$gradle_cmd" = "gradle" ] && gradle_cmd="$HOME/.termux-apk-builder/gradle/bin/gradle"
  chmod +x ./gradlew 2>/dev/null
  header; loading "Building APK (this can take several minutes)"
  # Remove APKs from earlier builds so a failed build can never
  # copy an old APK and report it as a fresh success.
  find . -path "*/outputs/apk/$variant/*.apk" -delete 2>/dev/null
  local task="assembleDebug"; [ "$variant" = "release" ] && task="assembleRelease"
  echo "  🔨 Running: $gradle_cmd $task"
  local aapt2_arg=()
  [ -x "$PREFIX/bin/aapt2" ] && aapt2_arg=(-Pandroid.aapt2FromMavenOverride="$PREFIX/bin/aapt2")
  set -o pipefail
  "$gradle_cmd" "$task" --no-daemon --max-workers=1 --no-configuration-cache \
    -Dorg.gradle.jvmargs="-Xmx1536m" "${aapt2_arg[@]}" 2>&1 | tee "$HOME/apk-builds/last-build.log"
  local build_status=${PIPESTATUS[0]}
  set +o pipefail
  if [ "$build_status" -ne 0 ]; then
    echo "  🔁 Build failed (code $build_status). Retrying once with clean..."
    "$gradle_cmd" clean "$task" --no-daemon --max-workers=1 --no-configuration-cache \
      -Dorg.gradle.jvmargs="-Xmx1536m" "${aapt2_arg[@]}" 2>&1 | tee -a "$HOME/apk-builds/last-build.log"
    build_status=$?
  fi
  [ "$build_status" -eq 0 ] || echo "  ⚠️ Gradle exited with code $build_status. Full log: $HOME/apk-builds/last-build.log"
  local apk
  apk=$(find . -path "*/outputs/apk/$variant/*.apk" 2>/dev/null | head -1)
  if [ "$build_status" -eq 0 ] && [ -n "$apk" ] && [ -f "$apk" ]; then
    local dest_dir="$HOME/storage/downloads"
    [ -d "$dest_dir" ] || dest_dir="$HOME"
    local dest="$dest_dir/${name}-${variant}.apk"
    cp "$apk" "$dest"
    printf '\n  %s🎉 BUILD SUCCESS!%s\n' "$(c 82)" "$R"
    printf '  📱 APK saved to: %s%s%s\n' "$(c 220)" "$dest" "$R"
    printf '  📦 Size: %s\n' "$(du -h "$dest" | cut -f1)"
    apk_info "$dest"
    echo "$(date '+%Y-%m-%d %H:%M')  $name  $variant  OK  $dest" >> "$HOME/apk-builds/build-history.txt"
    notify_done "Build success: ${name}-${variant}.apk saved to Downloads"
    echo "  👉 Open your Downloads folder and tap the APK to install."
    printf '  Install now? [y/N] '; read -r ans
    case "$ans" in y|Y) command -v termux-open >/dev/null && termux-open "$dest";; esac
  else
    printf '\n  %s❌ BUILD FAILED%s — see errors above.\n' "$(c 196)" "$R"
    echo "  Common fixes: check compileSdk version in build.gradle, run setup again,"
    echo "  or share the error screenshot in our Telegram group: $TG_GROUP"
    echo "$(date '+%Y-%m-%d %H:%M')  $name  $variant  FAILED" >> "$HOME/apk-builds/build-history.txt"
    notify_done "Build failed for $name. Log: ~/apk-builds/last-build.log"
    return 1
  fi
}

menu() {
  while true; do
    header
    printf '  %s[1]%s 🔨 Build APK from GitHub repo URL\n' "$(c 82)" "$R"
    printf '  %s[2]%s 📦 Build my Dd app (Android Modding Tools)\n' "$(c 82)" "$R"
    printf '  %s[3]%s ⚙️  Setup / repair build environment\n' "$(c 82)" "$R"
    printf '  %s[4]%s 🩺 System doctor (check everything)\n' "$(c 82)" "$R"
    printf '  %s[5]%s 📜 Build history & last log\n' "$(c 82)" "$R"
    printf '  %s[6]%s 📢 Telegram channel & group\n' "$(c 82)" "$R"
    printf '  %s[0]%s 🚪 Exit\n' "$(c 196)" "$R"
    printf '\n  %sSelect option:%s ' "$(c 51)" "$R"; read -r opt
    case "$opt" in
      1) printf '  GitHub repo URL: '; read -r url
         [ -n "$url" ] && setup_env && build_project "$url"
         printf '\n  Press Enter...'; read -r _;;
      2) setup_env && build_project "https://github.com/morsalinvai21313-del/Dd.git"
         printf '\n  Press Enter...'; read -r _;;
      3) setup_env; printf '\n  Press Enter...'; read -r _;;
      4) doctor; printf '\n  Press Enter...'; read -r _;;
      5) header; cat "$HOME/apk-builds/build-history.txt" 2>/dev/null || echo "  No builds yet."
         echo; echo "  --- Last build log (tail) ---"; tail -20 "$HOME/apk-builds/last-build.log" 2>/dev/null
         printf '\n  Press Enter...'; read -r _;;
      6) header; printf '  📢 Channel: %s\n  👥 Group  : %s\n' "$TG_CHANNEL" "$TG_GROUP"
         printf '\n  Press Enter...'; read -r _;;
      0) echo "  👋 Goodbye! $TG_CHANNEL"; exit 0;;
      *) echo "  Invalid option."; sleep 1;;
    esac
  done
}

case "${1:-menu}" in
  setup) setup_env;;
  build) [ -n "$2" ] && setup_env && build_project "$2" "${3:-}" "${4:-debug}" || echo "Usage: builder.sh build <github-repo-url> [branch] [debug|release]";;
  doctor) doctor;;
  --help|-h) echo "Usage: builder.sh [setup | doctor | build <github-repo-url> [branch] [debug|release]]  (no arg = menu)";;
  *) menu;;
esac
