<div align="center">

# ⚡ Termux APK Builder

### Clone any Android project from GitHub and build the APK on your phone

![Platform](https://img.shields.io/badge/platform-Android%20Termux-blue?style=for-the-badge)
![Shell](https://img.shields.io/badge/shell-Bash-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green?style=for-the-badge)
![Root](https://img.shields.io/badge/root-not%20required-orange?style=for-the-badge)

**🔨 Clone → Build → 📱 APK saved to your Downloads folder**

📢 **Telegram Channel:** [anonymous_modder_king](https://t.me/anonymous_modder_king)
👥 **Telegram Group:** [Join the group](https://t.me/+XFqcVyz9T78yYjg1)

</div>

---

## 📸 Screenshot

![Menu](screenshots/menu.svg)

## ✨ Features

- 🔨 **One-click build** — paste a GitHub repo URL, get a ready APK
- 📦 **Auto setup** — installs OpenJDK 17, Gradle, Android SDK, aapt2 for you
- 📱 **APK in Downloads** — finished APK is copied to your Downloads folder, tap to install
- 🔄 **Smart update** — already cloned? It pulls the latest code and rebuilds
- 🎨 Animated gradient menu with loading animations
- 🪶 No root needed, works on unrooted phones
- 🎯 **Auto-detect compileSdk** — reads the project config and installs the exact Android platform it needs
- 🔁 **Auto-retry** — a failed build retries once with a clean build
- 🩺 **System doctor** — checks Java, Git, GitHub login, storage, RAM and SDK in one screen
- 📜 **Build history + full logs** — every build is recorded, failures keep the complete log
- 🔐 **APK info** — package name, label and SHA256 shown after a successful build
- 🔔 **Notification + vibration** when the build finishes, with one-tap install
- 🌿 **Branch & release builds** — `apkbuilder build <url> <branch> release`

## 🚀 One-Click Install (Android / Termux)

```bash
pkg update && pkg install git -y && git clone https://github.com/morsalinvai21313-del/termux-apk-builder.git && cd termux-apk-builder && bash install.sh
```

Then just type:

```bash
apkbuilder
```

> Use the **F-Droid** version of Termux. First build downloads JDK/Gradle/Android SDK (about 1–2 GB) — use Wi-Fi and keep 4 GB+ free storage.

## 🎛️ Usage

```bash
apkbuilder                                   # animated menu
apkbuilder build https://github.com/user/repo.git   # build directly
apkbuilder setup                             # setup / repair environment
apkbuilder doctor                            # check Java/Git/storage/SDK
apkbuilder build <url> main release          # release build from a branch
bash uninstall.sh                            # remove
```

Menu options:
1. 🔨 Build APK from GitHub repo URL
2. 📦 Build Dd app (Android Modding Tools)
3. ⚙️ Setup / repair build environment
4. 🩺 System doctor
5. 📜 Build history & last log
6. 📢 Telegram channel & group

## ❓ FAQ

**Build failed?**
Read the error at the end. Common causes: wrong `compileSdk` version, missing dependencies, or low storage/RAM. Share the error screenshot in our [Telegram group](https://t.me/+XFqcVyz9T78yYjg1).

**Private repo?**
Git will ask for your GitHub username + personal access token when cloning.

**Where is my APK?**
`Downloads/<repo-name>-debug.apk` — open Downloads and tap it to install.

**Does it need root?**
No.

## 📢 Community

- Telegram Channel: https://t.me/anonymous_modder_king
- Telegram Group: https://t.me/+XFqcVyz9T78yYjg1

## 📄 License

MIT © [morsalinvai21313-del](https://github.com/morsalinvai21313-del) — free for everyone.

<div align="center">

**⭐ Star this repo if you like it!**

</div>
