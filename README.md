# GAMEMAKER PALETTE UTILITY

<!-- markdownlint-disable MD013 -->
[![Common Changelog](https://common-changelog.org/badge.svg)](https://common-changelog.org)
![Signed Commits](https://img.shields.io/badge/commits-signed-blue.svg)
![Conventional Commits](https://img.shields.io/badge/Conventional%20Commits-1.0.0-yellow.svg)
![GitHub Release](https://img.shields.io/github/v/release/NinjaMonkeyGames/gm-grid-utility)
<!-- markdownlint-enable MD013 -->
---

## TABLE OF CONTENTS

- [GAMEMAKER PALETTE UTILITY](#gamemaker-palette-utility)
  - [TABLE OF CONTENTS](#table-of-contents)
  - [SUMMERY DESCRIPTION](#summery-description)
  - [WHAT IS THE PURPOSE OF THIS PROJECT ?](#what-is-the-purpose-of-this-project-)
  - [WHO IS THIS REPOSITORY FOR ?](#who-is-this-repository-for-)
  - [API OVERVIEW](#api-overview)
  - [ENVIRONMENT DEPENDENCY MANIFESTO](#environment-dependency-manifesto)
    - [GAMEMAKER](#gamemaker)
    - [IDE](#ide)
      - [VSC (Visual Studio Codium)](#vsc-visual-studio-codium)
      - [VSC EXTENSIONS](#vsc-extensions)
    - [CI TOOLS](#ci-tools)
    - [CI TOOL PLUGINS](#ci-tool-plugins)
    - [SUPPORTING TOOLS](#supporting-tools)
  - [INSTALLATION](#installation)
  - [USAGE](#usage)
  - [SUPPORTING DOCUMENTATION](#supporting-documentation)
  - [KNOWN ISSUES](#known-issues)
  - [CONTACT INFORMATION](#contact-information)
  - [COPYRIGHT](#copyright)

---

## SUMMERY DESCRIPTION

Provides a palette object that can be generated on-the-fly with the `new` keyword.

**Key Features:**

- Button interaction.
- Multiple palettes.

---

## WHAT IS THE PURPOSE OF THIS PROJECT ?

The purpose of this project is to provide a simple way to generate palettes of buttons on-the-fly in GameMaker Studio 2.

---

## WHO IS THIS REPOSITORY FOR ?

This project is for anybody who could make use of a 2D grid in their GameMaker Project and does not want to design one
from scratch.

---

## API OVERVIEW

| Type      | Parameter          | Description                                                        |
| :-------- | :----------------- | :----------------------------------------------------------------- |
| `Sprite`  | `_sprite_enabled`  | Sprite when enabled. One button is made per frame.                 |
| `Sprite`  | `_sprite_disabled` | Sprite when disabled.                                              |
| `Sprite`  | `_sprite_inset`    | Sprite when inset (pressed or toggled on).                         |
| `Real`    | `_scale_enabled`   | Scale when enabled. Also sets the button size (minimum 0.05).      |
| `Real`    | `_scale_disabled`  | Scale when disabled (minimum 0.05).                                |
| `Real`    | `_scale_inset`     | Scale when inset (minimum 0.05).                                   |
| `Real`    | `_alpha_enabled`   | Alpha when enabled, from 0 (transparent) to 1 (opaque).            |
| `Real`    | `_alpha_disabled`  | Alpha when disabled.                                               |
| `Real`    | `_alpha_inset`     | Alpha when toggled on.                                             |
| `Real`    | `_angle_enabled`   | Angle when enabled, in degrees.                                    |
| `Real`    | `_angle_disabled`  | Angle when disabled, in degrees.                                   |
| `Real`    | `_angle_inset`     | Angle when toggled on, in degrees.                                 |
| `Real`    | `_x_offset`        | Draw position (horizontal).                                        |
| `Real`    | `_y_offset`        | Draw position (vertical).                                          |
| `Real`    | `_line_break_qty`  | Buttons per row before wrapping (minimum 1).                       |
| `Sound`   | `_sound_click`     | Played when toggled off, or when a non-sticky button is clicked.   |
| `Sound`   | `_sound_hover`     | Played when the pointer moves onto a button that isn't disabled.   |
| `Sound`   | `_sound_inset`     | Played when toggled on.                                            |
| `Sound`   | `_sound_disabled`  | Played when a disabled button is clicked.                          |

## ENVIRONMENT DEPENDENCY MANIFESTO

### GAMEMAKER

- GameMaker version: `2026.1.0.27`
- Runtime version: `2026.1.0.28`
- Target platforms: Windows, Linux

### IDE

#### VSC (Visual Studio Codium)

Version: 1.121.03429
Commit: 824c4c46a288b839f13b24022655329c2aeb9f81
Date: 2026-05-19T23:32:58Z
Electron: 39.8.8
ElectronBuildId: undefined
Chromium: 142.0.7444.265
Node.js: 22.22.1
V8: 14.2.231.22-electron.0
OS: Linux x64 6.12.113+deb13-amd64

#### VSC EXTENSIONS

| Extension Name                                                    | Version   |
| ----------------------------------------------------------------- | --------- |
| streetsidesoftware.code-spell-checker                             | 4.10.0    |
| github.vscode-github-actions                                      | 0.32.3    |
| dbaeumer.vscode-eslint                                            | 3.0.34    |
| yzhang.markdown-all-in-one                                        | 3.6.2     |
| davidanson.vscode-markdownlint                                    | 0.62.1    |
| redhat.vscode-yaml                                                | 2.0.0     |
| joshbolduc.commitlint                                             | 2.6.3     |

### CI TOOLS

| Tool                                  | Version                           |
|---------------------------------------|-----------------------------------|
| npm                                   | 11.18.0                           |
| cSpell                                | 10.3.0                            |
| eslint                                | 10.11.0                           |
| Markdownlint-Cli2                     | 0.23.2                            |
| Markdownlint                          | 0.41.1                            |
| Commitlint                            | 21.2.2                            |
| Commitlint config-conventional        | 21.2.2                            |
| gm-cli                                | 2.4.1                             |
| cSpell                                | 10.3.0                            |
| semantic-release                      | 25.0.9                            |

    "@semantic-release/changelog": "^7.0.0",
    "@semantic-release/commit-analyzer": "^13.0.1",
    "@semantic-release/github": "^12.0.9",
    "@semantic-release/npm": "^13.1.5",
    "@semantic-release/release-notes-generator": "^14.1.1",

    "eslint": "^10.11.0",
    "eslint-plugin-jsdoc": "^63.3.3",
    "eslint-plugin-json-schema-validator": "^6.3.1",
    "eslint-plugin-jsonc": "^3.4.2",
    "globals": "^17.12.0",
    "i": "^0.3.7",
    "jsonc-eslint-parser": "^3.3.0",

### CI TOOL PLUGINS

| Tool                                      | Version                           |
|-------------------------------------------|-----------------------------------|
| @semantic-release/changelog               | 7.0.0                             |
| @semantic-release/commit-analyzer         | 13.0.1                            |
| @semantic-release/github                  | 12.0.9                            |
| @semantic-release/npm                     | 13.1.5                            |
| @semantic-release/release-notes-generator | 14.1.1                            |
| eslint-plugin-jsdoc                       | 63.3.3                            |
| eslint-plugin-json-schema-validator       | 6.3.1                             |
| eslint-plugin-jsonc                       | 3.4.2                             |
| jsonc-eslint-parser                       | 3.3.0                             |
| globals                                   | 0.3.7                             |

### SUPPORTING TOOLS

Local tool versions.

| Tool                           | Version               |
|--------------------------------|-----------------------|
| NPM                            | 11.18.0               |
| Node                           | 24.11.1               |
| GitHub Desktop                 | 3.4.9-linux1 (x64)    |
| Git                            | 2.47.3-0+deb13u1      |

## INSTALLATION

1. Copy the `obj_grid_controller` and the `obj_unit_test` objects to your own project.

## USAGE

Provide example API usage examples here...

## SUPPORTING DOCUMENTATION

- CONTRIBUTING.md
- CHANGELOG.md
- DEVELOPER.md
- LICENSE.md
- README.md

## KNOWN ISSUES

There are currently no known limitations or bugs...

## CONTACT INFORMATION

Author: Daniel Mallett (Monkey Knuckles)

If you have any problems with the repository or have any suggestions please contact us at <info@NinjaMonkeyGames.com>.

You may also contact us via our [website](https://NinjaMonkeyGames.com).

Any bugs should be raised as an [issue](https://github.com/NinjaMonkeyGames/gm-grid-utility/issues) on
GitHub.

---

## COPYRIGHT

*NinjaMonkeyGames™ Copyright © 2026 All rights reserved.*
