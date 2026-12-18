#!/usr/bin/env bash
rm -rf "$HOME/.termux-apk-builder"
if [ -f "$HOME/.bashrc" ]; then
  grep -v "alias apkbuilder=" "$HOME/.bashrc" > "$HOME/.bashrc.tmp" || true
  mv "$HOME/.bashrc.tmp" "$HOME/.bashrc"
fi
echo "✅ Termux APK Builder removed. (Android SDK in ~/android-sdk kept)"
