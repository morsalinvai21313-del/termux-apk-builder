#!/usr/bin/env bash
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HOME/.termux-apk-builder"
cp "$DIR/builder.sh" "$HOME/.termux-apk-builder/builder.sh"
chmod +x "$HOME/.termux-apk-builder/builder.sh"
RC="$HOME/.bashrc"; touch "$RC"
grep -q "alias apkbuilder=" "$RC" || echo "alias apkbuilder='bash \$HOME/.termux-apk-builder/builder.sh'" >> "$RC"
echo "✅ Termux APK Builder installed! Type 'apkbuilder' anytime."
echo "📢 Telegram: https://t.me/anonymous_modder_king"
bash "$HOME/.termux-apk-builder/builder.sh"
