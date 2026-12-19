<div align="center">

# DesktopTidy

**A cleaner Mac desktop, in one click.**

A lightweight macOS menu bar app that temporarily hides desktop file and folder icons—without moving or deleting anything.

[![Latest Release](https://img.shields.io/github/v/release/kazu1253/DesktopTidy?label=latest%20release)](https://github.com/kazu1253/DesktopTidy/releases/latest)
[![macOS](https://img.shields.io/badge/macOS-26.5%2B-222222?logo=apple&logoColor=white)](#requirements)
[![Build & Tests](https://github.com/kazu1253/DesktopTidy/actions/workflows/macos.yml/badge.svg)](https://github.com/kazu1253/DesktopTidy/actions/workflows/macos.yml)

### [Download DesktopTidy for macOS](https://github.com/kazu1253/DesktopTidy/releases/latest)

[**Download the latest release**](https://github.com/kazu1253/DesktopTidy/releases/latest) · [Installation guide](#installation) · [Features](#features) · [Build from source](#build-from-source)

</div>

---

## Overview

DesktopTidy keeps your desktop visually clear whenever you need a distraction-free workspace, a presentation, or a clean screen recording. It lives in your Mac's menu bar, so you can hide or restore desktop icons whenever you want.

**Your files stay exactly where they are.** DesktopTidy changes Finder's desktop-icon visibility setting and restarts Finder to apply it. It does not move or delete your files.

## Download

**[Get the latest version from GitHub Releases →](https://github.com/kazu1253/DesktopTidy/releases/latest)**

In the release's **Assets** section, download the ZIP ending in `macOS-universal.zip`. The universal build supports both Apple silicon and Intel Macs.

> **Note:** DesktopTidy is distributed with an ad-hoc signature and is **not notarized by Apple**. macOS may display a security warning when you first open it. Only install software from sources you trust, and verify the download checksum if desired.

## Installation

1. Open the [latest release page](https://github.com/kazu1253/DesktopTidy/releases/latest).
2. Under **Assets**, download `DesktopTidy-<version>-macOS-universal.zip`.
3. Unzip the downloaded file.
4. Drag **DesktopTidy.app** into your **Applications** folder.
5. Open DesktopTidy from Applications. Its icon will appear in your menu bar.

If macOS blocks the app, first verify the source and checksum, then follow [Apple's guidance for safely opening Mac apps](https://support.apple.com/en-us/102445).

## Features

| Feature | What it does |
| --- | --- |
| **Hide desktop icons** | Temporarily hides desktop files and folders from view. |
| **Restore in one click** | Makes desktop icons visible again from the menu bar. |
| **Automatic restore** | Optionally restores icons after **10, 30, or 60 minutes**. |
| **Manual mode** | Keeps icons hidden until you choose to restore them. |
| **Cancel timer** | Cancels a scheduled automatic restore without changing the current visibility. |
| **Launch at login** | Optionally starts DesktopTidy when you log in to macOS. |
| **No file changes** | Never moves or deletes desktop items. |

## How to use

Open the DesktopTidy menu bar menu and select the option to hide desktop items. Choose no timer or a 10-, 30-, or 60-minute automatic restore. Select the option to show desktop items whenever you want them back.

You can also cancel a pending restore timer or enable **Launch at Login** from the menu.

**Important:** Automatic restore timers run only while DesktopTidy is open. If you quit while icons are hidden, reopen the app to restore them.

## Requirements

- **macOS 26.5 or later**
- **Apple silicon or Intel Mac**
- No external dependencies for building from source

## Verify your download

Each release provides a matching `.zip.sha256` checksum file. Download it alongside the ZIP, open Terminal in that folder, and run:

```bash
shasum -a 256 -c DesktopTidy-1.0.2-macOS-universal.zip.sha256
```

This example is for **v1.0.2**. Replace the filename with the matching version for newer releases. A successful checksum confirms the ZIP matches the published checksum; it does not replace Apple's notarization.

## Build from source

To build or run the project yourself, install **Xcode 26.5**, open `DesktopTidy.xcodeproj`, choose the `DesktopTidy` scheme and **My Mac**, then run the project.

Run the macOS test suite:

```bash
xcodebuild test -project DesktopTidy.xcodeproj -scheme DesktopTidy \
  -destination 'platform=macOS' -parallel-testing-enabled NO
```

Create a distributable ZIP and checksum:

```bash
scripts/package.sh
```

Packaging outputs are written to `build/release/`.

## Releases and development

- [**Latest download and release notes**](https://github.com/kazu1253/DesktopTidy/releases/latest)
- [**All releases**](https://github.com/kazu1253/DesktopTidy/releases)
- [**Build and test results**](https://github.com/kazu1253/DesktopTidy/actions/workflows/macos.yml)
- [**Source code**](https://github.com/kazu1253/DesktopTidy)

---

<div align="center">

**DesktopTidy** · Keep your desktop clear. Keep your files untouched.

[Download](https://github.com/kazu1253/DesktopTidy/releases/latest) · [Back to top](#desktoptidy)

</div>
