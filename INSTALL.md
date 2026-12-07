# Install Luna (for an AI agent)

You are installing Luna, a desktop pet, from this repository. Follow these steps in order. Do not guess commands. Use only the commands written here.

## Rules

1. Ask the user before installing anything on their machine. Do not run `npm run dist` or any installer without a yes.
2. If Luna is already installed, stop and tell the user where it is. Rerun only with `--force` (macOS) or `-Force` (Windows) after the user says yes.
3. Heavy steps (`npm install`, `swift build`) run one at a time. Check free RAM first. Stop and tell the user if less than 6 GB is free.
4. Do not change source code to make the install pass. If a step fails, report the exact error and stop.

## 1. Detect the OS

- macOS: `uname` prints `Darwin`. Use the macOS path.
- Windows: `$env:OS` is `Windows_NT`. Use the Windows path.
- Anything else: stop. Luna builds only for macOS and Windows. Linux users: see the Linux note in README.md.

## 2. Get the source

```bash
git clone https://github.com/sinferous/pet.git "Desktop pet"
cd "Desktop pet"
```

If the folder already exists, do not reclone. Run `git status` and tell the user if there are local changes.

## 3. Prerequisites

**macOS**
- Xcode or Command Line Tools: `xcode-select -p` must print a path. If not, the user runs `xcode-select --install`.
- Swift 5.9 or later: `swift --version`.
- macOS 13 or later.

**Windows**
- Node.js LTS: `node --version` and `npm --version` must both print a version. If not, the user installs from https://nodejs.org.

## 4. Install

**macOS**

```bash
bash install.sh
```

Exit codes:
- `0`: installed to `/Applications/Luna.app`.
- `1`: error. Show the user the printed message.
- `2`: already installed. Tell the user. Rerun with `bash install.sh --force` only after the user says yes.

**Windows**

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1
```

Exit codes:
- `0`: installed. The NSIS installer runs with its normal progress window. It is per-user; no admin rights needed.
- `1`: error. Show the user the printed message.
- `2`: already installed. Tell the user the install location. Rerun with `-Force` only after the user says yes.

## 5. Verify

- macOS: `test -d /Applications/Luna.app && echo ok`.
- Windows: the script checks the uninstall registry itself. Exit code `0` means it was found.

Tell the user: open Luna from its install location, and turn on "Start at Login" from the tray or menu bar menu.

## 6. Troubleshoot

- **Gatekeeper blocks Luna on macOS:** the app is unsigned. Tell the user to right-click Luna in Applications, choose Open, then Open. See README.md, "First Launch".
- **Start at Login does not work after restart on Windows:** Luna was run from a temp folder. Reinstall through `install.ps1`.
- **`swift build` fails:** report the first error line. Do not edit Swift files.
- **`npm install` fails:** report the first error line. Check the network and proxy settings with the user.

## Report

When done, tell the user:
- What was built and where it was installed.
- Which steps ran and their exit codes.
- Whether it was tested on this machine. macOS builds are tested only if you ran them on a Mac.
