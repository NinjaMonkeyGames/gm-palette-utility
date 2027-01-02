# CONTRIBUTING

This guide explains how to contribute to the repository, covering branching, CI, and the coding standards and best
practices followed across NinjaMonkeyGames projects. Consistent, high-quality code matters just as much as a smooth
development process. Questions? Contact the repository owner using the details in the footer.

---
<!-- cspell:ignore minlen maxlen -->
<!-- markdownlint-disable MD013 -->
## TABLE OF CONTENTS

- [CONTRIBUTING](#contributing)
  - [TABLE OF CONTENTS](#table-of-contents)
  - [GitHub Workflow](#github-workflow)
    - [Branching Workflow](#branching-workflow)
      - [Permanent branches](#permanent-branches)
      - [Supporting branches](#supporting-branches)
      - [Naming conventions](#naming-conventions)
      - [Workflow](#workflow)
        - [Starting a feature](#starting-a-feature)
        - [Starting a release](#starting-a-release)
        - [Starting a hotfix](#starting-a-hotfix)
      - [Pull requests](#pull-requests)
      - [Closing issues](#closing-issues)
    - [Commit message requirements](#commit-message-requirements)
    - [Continuous integration checks](#continuous-integration-checks)
    - [Version control \& the `.yyp` file](#version-control--the-yyp-file)
    - [Code comment style](#code-comment-style)
    - [Spelling exceptions (cspell)](#spelling-exceptions-cspell)
  - [GameMaker Development](#gamemaker-development)
    - [Project Structure](#project-structure)
      - [Index tags](#index-tags)
      - [How the code links to DEVELOPER.md](#how-the-code-links-to-developermd)
    - [Coding Standards \& Best Practices](#coding-standards--best-practices)
      - [1. Naming Conventions](#1-naming-conventions)
      - [2. Global Declarations](#2-global-declarations)
      - [3. Data Structures \& Syntax](#3-data-structures--syntax)
      - [4. Expressions \& Assignment](#4-expressions--assignment)
      - [5. Documentation \& Function Annotations](#5-documentation--function-annotations)
      - [6. Resource Management](#6-resource-management)
      - [7. Testing](#7-testing)
      - [8. Feather (static analysis)](#8-feather-static-analysis)
      - [9. Instance \& Scope Safety](#9-instance--scope-safety)
    - [Adding a New Function](#adding-a-new-function)
      - [1. Write the function](#1-write-the-function)
      - [2. Register its schema](#2-register-its-schema)
      - [3. Add its unit tests](#3-add-its-unit-tests)
      - [4. Document it](#4-document-it)
      - [Adding a constructor parameter](#adding-a-constructor-parameter)
    - [Adding a Unit Test](#adding-a-unit-test)
    - [Combining Modules](#combining-modules)
    - [Principles](#principles)
      - [1. The principle of Model-View-Controller (MVC) separation](#1-the-principle-of-model-view-controller-mvc-separation)
      - [2. The principle of defensive programming](#2-the-principle-of-defensive-programming)
      - [3. The principle of modularity](#3-the-principle-of-modularity)
      - [4. The principle of DRY code](#4-the-principle-of-dry-code)
      - [5. The principle of human-readable code](#5-the-principle-of-human-readable-code)
    - [Code sanity checks](#code-sanity-checks)
  - [CONTACT INFORMATION](#contact-information)
  - [COPYRIGHT](#copyright)
<!-- markdownlint-enable MD013 -->
---

## GitHub Workflow

Everything about how this repository uses git and GitHub: branching, commits, pull requests, CI, and the
repo's own Markdown/config conventions.

### Branching Workflow

This repository follows a Gitflow-style workflow, with one deliberate deviation from strict Gitflow: **feature branches
are squash-merged into `develop`**, rather than merged with a merge commit. Release and hotfix branches still merge
normally (a real merge commit), so `master`'s history and version tags stay intact.

It defines two permanent branches and several types of short-lived supporting branches, each with a specific purpose and
merge direction.

---

#### Permanent branches

| Branch    | Purpose                                                                                     |
| --------- | ------------------------------------------------------------------------------------------- |
| `master`  | Production-ready code only. Every commit on `master` is a release.                          |
| `develop` | Integration branch. Reflects the latest delivered development changes for the next release. |

Nobody commits directly to `master` or `develop`. All changes arrive via pull requests from supporting branches.

---

#### Supporting branches

| Branch  | From      | Merges into | Merge type   | Naming              | Purpose                          |
| ------- | --------- | ----------- | ------------ | ------------------- | -------------------------------- |
| Feature | `develop` | `develop`   | Squash merge | `feature/<name>`    | New or in-progress functionality |
| Release | `develop` | `master`    | Merge commit | `release/<version>` | Stabilise and prepare a release  |
| Hotfix  | `master`  | `master`    | Merge commit | `hotfix/<version>`  | Urgent production fixes          |

Squashing a feature branch collapses all of its commits into a single new commit on `develop`. That commit has no
merge-parent link back to `feature/<name>`, so the branch's individual commits do not appear in `develop`'s history —
only the squashed result does.

**Neither `release/*` nor `hotfix/*` ever merges into `develop` directly.** Both only ever merge _out_ to `master` via
pull request. `develop` picks up everything that lands on `master` — a release, a hotfix, or semantic-release's own
version-bump commit — exclusively through the automated sync pull request that `sync-master-to-develop.yaml` opens from
`master` into `develop` (see [Starting a release](#starting-a-release) / [Starting a hotfix](#starting-a-hotfix)).
Allowing a second, direct `release/*`/`hotfix/*` → `develop` path alongside that sync PR would risk the same commits
landing in `develop`'s history twice, so `check-source-branch` rejects any pull request that targets `release/*` or
`hotfix/*`, or that targets `develop` from anything other than `feature/*` or the sync PR's `master` head.

```mermaid
%%{init: { 'gitGraph': { 'mainBranchName': 'master' }}}%%
gitGraph
   commit id: "init"
   branch develop
   checkout develop
   commit id: "setup"
   branch feature/core
   checkout feature/core
   commit id: "work"
   checkout develop
   commit id: "core (squashed)"
   branch release/v1.0.0
   checkout release/v1.0.0
   commit id: "stabilise"
   checkout master
   merge release/v1.0.0 tag: "v1.0.0"
   checkout develop
   merge master
   checkout master
   branch hotfix/v1.0.1
   checkout hotfix/v1.0.1
   commit id: "fix"
   checkout master
   merge hotfix/v1.0.1 tag: "v1.0.1"
   checkout develop
   merge master
```

---

#### Naming conventions

- Feature branches: `feature/<short-description>` (e.g. `feature/login-page`)
- Release branches: `release/<version>` (e.g. `release/v1.1.0`)
- Hotfix branches: `hotfix/<version>` (e.g. `hotfix/v1.0.1`)

Versions follow [Semantic Versioning](https://semver.org/) (`vMAJOR.MINOR.PATCH`).

---

#### Workflow

##### Starting a feature

```text
git checkout develop
git pull origin develop
git checkout -b feature/<short-description>
```

Push the branch and open a pull request into `develop` when ready. **Squash merge** the pull request — GitHub's "Squash
and merge" option, or the CLI equivalent — so the feature lands on `develop` as one commit. Delete the feature branch
once merged.

##### Starting a release

When `develop` has enough features for a release:

```text
git checkout develop
git pull origin develop
git checkout -b release/<version>
```

Only bug fixes, documentation, and release-related chores (version bumps, changelog) belong on a release branch — no new
features.

While a release branch is open, any change that later lands on `master` (a hotfix, semantic-release's own version-bump
commit, anything) is merged into it automatically by `sync-master-to-develop.yaml` — see
[Starting a hotfix](#starting-a-hotfix) for how.

When the release branch is stable:

1. Open a pull request from `release/<version>` into `master`. Merging tags the resulting commit as `<version>`.
2. `sync-master-to-develop.yaml` automatically **opens** a pull request bringing that merge (and anything else new on
   `master`, including semantic-release's own version-bump commit) into `develop` as a regular merge commit, not squash.
   It does **not** merge that PR — a human still reviews and merges it, same as every other pull request in this repo.
   Merge it once it's ready so the fixes made during stabilisation aren't left behind.
3. Delete the release branch.

##### Starting a hotfix

For an urgent fix to production:

```text
git checkout master
git pull origin master
git checkout -b hotfix/<version>
```

When the fix is ready:

1. Open a pull request from `hotfix/<version>` into `master`. Merging tags the resulting commit as `<version>`.
2. `sync-master-to-develop.yaml` automatically **opens** a pull request bringing that merge into `develop` as a regular
   merge commit, not squash. It does **not** merge that PR — a human still reviews and merges it. Do this promptly so
   the fix is included in future releases.
3. The same workflow also **merges `master` directly into every currently open `release/*` branch**, with no pull
   request and no review gate before the merge lands — `release/*` branches can't receive an incoming PR at all (see
   [Pull requests](#pull-requests)), so a direct push, done automatically, is what closes the "an in-flight release
   can't ship without this fix either" gap. If `master` and a release branch have diverged in a way Git can't merge
   automatically, that branch is skipped and the workflow run fails loudly rather than silently — resolve it the same
   way you would by hand: check out the release branch, merge or rebase `master`'s changes onto it, resolve the
   conflict, and push directly.
4. Delete the hotfix branch.

---

#### Pull requests

- All merges into `master` or `develop` happen via pull request — no direct pushes.
- A pull request into `master` must come from a `release/*` or `hotfix/*` branch. Enforced by the `check-source-branch`
  required status check — see [Continuous integration checks](#continuous-integration-checks).
- `feature/*` → `develop` pull requests must be **squash merged**.
- `release/*` and `hotfix/*` pull requests must use a regular **merge commit** (not squash, not rebase) — this keeps
  `master`'s history and tags accurate. The same applies to the automated `master` → `develop` sync pull request, so the
  stabilisation commits it carries aren't collapsed away.
- Pull requests **into** `release/*` or `hotfix/*` are rejected outright by `check-source-branch` — these branches only
  ever merge _out_ (to `master`). Push fixes to them directly instead; see [Starting a release](#starting-a-release) /
  [Starting a hotfix](#starting-a-hotfix). This is also why keeping an open `release/*` branch in sync with `master` is
  a direct push rather than a pull request — see [Starting a hotfix](#starting-a-hotfix).
- Force-pushing is blocked on every branch **except** `feature/*` and `hotfix/*`, which stay open for rebasing or
  amending your own in-progress work.
- Keep feature branches short-lived and up to date with `develop` to avoid large, conflict-prone merges.

---

#### Closing issues

Issues are closed automatically once the pull request that references them has been merged into `develop`. This is done
by `.github/workflows/close-referenced-issues.yaml`, so there is no need to close them by hand.

The reference must be on its own line, and start with exactly `Close`, `Fix` or `Reference`, followed by the issue
number:

```text
Close #123
```

⚠️ The keyword is case-sensitive, and only these three forms are accepted. Variations such as `close`, `Closes` or
`Fixed` are rejected by commitlint.

---

### Commit message requirements

All commit messages, and `feature/*` → `develop` pull request titles and descriptions (squashing turns the PR title +
body into the actual commit message — see [Supporting branches](#supporting-branches)), must follow
[Conventional Commits](https://www.conventionalcommits.org/) as configured in `.config/commitlint.config.mjs`, with
custom plugins at `.config/signed-off-by-regex.js` and `.config/issue-reference-keyword.js`. Pull request titles and
descriptions are actually checked against `.config/commitlint.pr-message.config.mjs`, a thin wrapper around the same
config — see the note on `Signed-off-by` below for the one rule it changes.

Beyond the standard Conventional Commits format, this project requires:

- A **scope** from a fixed list: `core`, `api`, `ui`, `auth`, `db`, `deps`, `tests`, `config`, `security`, `rebase`.
- A **body** of at least 10 characters, in sentence case.
- A **`Signed-off-by: Name <email@example.com>`** line — a
  [Developer Certificate of Origin](https://developercertificate.org/)-style sign-off, not a cryptographically signed
  commit.
- At least one **issue reference**, on its own line starting with exactly `Close`, `Fix`, or `Reference` — see
  [Closing issues](#closing-issues) for the full explanation of why only these three, and why case and inflection
  matter.

ℹ️ **Imperative mood is encouraged, not enforced.** Aim for subjects like "add X" / "fix Y" rather than "added X" /
"fixed Y" — read it as completing "This commit will ...". `.config/commitlint.config.mjs` has no rule checking this, and
isn't expected to gain one: reliably telling imperative from past-tense/gerund phrasing from a short subject line runs
into real ambiguity (irregular verbs, ordinary words that merely look like the wrong tense), so a linter here would end
up rejecting valid subjects about as often as it let bad ones through. Treat it as a style worth reaching for, not a
check you need to pass.

🔒 **Separately enforced by branch protection, not commitlint:** every commit, on every branch, must be
**cryptographically signed** (GPG or SSH) — this is a repository rule, checked at push time, not a commitlint rule. It's
a different requirement from the `Signed-off-by` line above: that's a DCO-style text trailer commitlint checks the
content of; this is a real cryptographic signature Git itself verifies. Configure commit signing locally (see
[GitHub's guide](https://docs.github.com/en/authentication/managing-commit-signature-verification)) or pushes will be
rejected outright, regardless of message content.

ℹ️ **Don't retype `Signed-off-by` into a `feature/*` → `develop` pull request description.** If your branch's commit
already carries a valid `Signed-off-by` trailer, GitHub auto-fills the PR description from that commit but strips the
trailer out of the auto-filled text — not because it's missing, but because GitHub recognises it as a git trailer and
re-attaches it to the final squash commit automatically from the source commit(s), regardless of what the description
says. Typing it into the description anyway doesn't add coverage (the commit already has it, and `preview / commitlint`
already lints that commit in full on every push); it only creates a second copy, which then shows up duplicated in the
"Squash and merge" button's editable commit message. This is why `.config/commitlint.pr-message.config.mjs` — used to
lint the PR title and description, see [Continuous integration checks](#continuous-integration-checks) — disables the
`signed-off-by` and `signed-off-by-regex` rules for that check specifically; every other rule in it is unchanged.

Example:

```text
feat(core): add player movement

Adds basic WASD movement to the player controller.

Reference #123

Signed-off-by: Jane Doe <jane@example.com>
```

---

### Continuous integration checks

Pushing to one of the branches below, and opening a pull request, trigger automated checks:

| Check                      | Runs on                          | What it checks                                       |
| -------------------------- | -------------------------------- | ---------------------------------------------------- |
| `preview / commitlint`     | Every push*                      | Latest commit (or range); see [requirements][cm]     |
| `preview / markdownlint`   | Every push*                      | Every Markdown file in the repo, `.config/` included |
| `preview / cspell`         | Every push*                      | Spelling across the repo, plus dotfiles (`--dot`)    |
| `preview / shellcheck`     | Every push*                      | Every `*.sh` file via `find`, `.config/` included    |
| `preview / eslint`         | Every push*                      | JS/TS and JSON/JSONC, `.config/eslint.config.js`     |
| `preview / gm-cli-tests`   | Every push*                      | Project's GameMaker test suite passes                |
| `preview / gm-cli-compile` | Every push*                      | Project compiles cleanly (linux target only)         |
| `lint-pr-message`          | feature/* → develop PRs          | Title/body, plus every commit's Signed-off-by        |
| `check-source-branch`      | PRs into 4 branches†             | Source branch is on the allow-list                   |
| `release`                  | Push to master/develop/release/* | Runs semantic-release when warranted                 |
| `sync`                     | Push to master                   | Opens develop sync PR; merges master into release/*  |

[cm]: #commit-message-requirements

\* Push to `feature/*`, `develop`, `release/*`, `hotfix/*`, or `master`.

† `master`, `develop`, `release/*`, or `hotfix/*`.

All seven `preview / *` checks also register a `preview` GitHub Deployment for the commit.

---

### Version control & the `.yyp` file

- Treat `.yyp`/`.yy` files as build output, not hand-edited prose: let the IDE make the change, don't hand-edit the
  JSON, and don't try to manually resolve a `.yyp` merge conflict by eyeballing it — GameMaker's own Source Control
  conflict tools (or a dedicated external merge tool) understand the file's structure in a way a plain text diff
  doesn't.
- Avoid two people adding, renaming, or reordering top-level assets (objects, rooms, scripts) at the same time — the
  `.yyp`'s own resource-order list is a single shared array, and simultaneous changes to it are one of the more
  common sources of GameMaker merge conflicts. Say so in the team channel before a large asset restructure.

---

### Code comment style

In source-code comments (`.mjs`, `.js`, `.sh`, `.yaml`, etc.), prefer backticks (`` ` ``) over single quotes (`'`) when
quoting an identifier, value, file path, or branch name — e.g. `` `feature/*` `` rather than `'feature/*'`. This matches
how this document quotes identifiers and keeps quoting consistent between prose and code.

---

### Spelling exceptions (cspell)

When `preview / cspell` flags a real word that isn't a typo (a name, a technical term, an abbreviation), scope the
fix to the file it actually occurs in — don't add it to `.config/cspell.json`'s top-level `words` list. That list
applies repository-wide, forever, so every addition there quietly disables the check for that word everywhere in the
repo, not just where it's actually used.

- **One-off, in a single file:** add an inline directive as a comment in that file, using whatever comment syntax the
  file itself uses — e.g. `# cspell:ignore someword` in a `.sh`/`.yaml` file, `// cspell:ignore someword` in `.js`,
  or `<!-- cspell:ignore someword -->` in Markdown. Use `cspell:words` instead of `cspell:ignore` if the word should
  actually be recognized (and offered as a suggestion) rather than merely skipped. Either way, the exception applies
  to that one file only.
- **Recurring across a whole file type:** add a scoped entry to `.config/cspell.json`'s `overrides` array instead,
  keyed to a glob — see the existing `**/*.yyp, **/*.yy` entry there for the pattern to follow. This widens the
  exception to every file matching that glob, and no further.
- **Reserve the top-level `words` list** for words that are genuinely project-wide vocabulary — the org/product
  name, a term that recurs across most of the repo — not for something that happens to show up in one place.

---

## GameMaker Development

Everything about writing GML for this project itself — naming, style, structure, and the principles behind
them.

### Project Structure

Every NinjaMonkeyGames utility project is built around one **component**, such as a grid or a palette, and has the same
layout. In this guide, `example` stands for the component's name, so `obj_example_controller` means
`obj_grid_controller` in the grid project and `obj_palette_controller` in the palette project.

| Asset                    | Purpose                                                                         |
| ------------------------ | ------------------------------------------------------------------------------- |
| `rm_main`                | Creation code: sets the caption, runs the tests in CI and loads the controller. |
| `obj_example_controller` | Holds the constructor, and runs every component created from it.                |
| `spt_input_validation`   | Provides `validate()`, and holds one schema per function.                       |
| `obj_unit_test`          | Tests every input. Only created when a CI environment is detected.              |
| `DEVELOPER.md`           | Technical manual: what the component does, its API and its internal logic.      |

The controller is a singleton. Its Create event defines the constructor, its Step and Draw events loop through every
component in `global.example_list`, and its Clean Up event destroys them.

Inside the constructor, each component is split into a `model` struct, a `view` struct and a set of static methods. See
[The principle of Model-View-Controller (MVC) separation][mvc-principle].

#### Index tags

Code is divided into numbered sections, and each section has a matching tag in a comment. Searching for a tag such as
`[3.1a]` takes you straight to its code.

Each file starts with a banner. In the controller's Create event, the validation script and the unit tests, the banner
contains an **overview** that lists every tag in that file:

```gml
// =============================================================================
// EXAMPLE CONTROLLER: CREATE EVENT [Phases 0-4]
// =============================================================================
//
// CREATE EVENT
//   1   Controller initialisation
//       1.1 Singleton guard (paired with Clean Up 7.1)   1.2 Globals
// =============================================================================

// Singleton guard [1.1]
```

| Tag        | Level       | Example                            |
| ---------- | ----------- | ---------------------------------- |
| `[n]`      | Phase       | `[4]` Finalise                     |
| `[n.n]`    | Section     | `[1.1]` Singleton guard            |
| `[n.na]`   | Sub-section | `[3.2a]` First API method          |
| `[n.na.n]` | Step        | `[3.2a.1]` Step inside sub-section |

Numbering starts at 0 and carries on through the controller's events:

| Phase | Event    | Contents                                        |
| ----- | -------- | ----------------------------------------------- |
| `0`   | Create   | Constants and limits                            |
| `1`   | Create   | Controller initialisation                       |
| `2`   | Create   | Constructor setup                               |
| `3`   | Create   | Model and view `3.1`, API `3.2`, events `3.3`   |
| `4`   | Create   | Initial build and registration                  |
| `5`   | Step     | Runs each component's step                      |
| `6`   | Draw     | Runs each component's draw                      |
| `7`   | Clean Up | Destroys components and releases the controller |

`rm_main`, `spt_input_validation` and `obj_unit_test` are numbered separately, and each starts at 0. When referring to a
tag in another file, name the file as well.

Rules for tags:

- Every tag in an overview must exist in the code, and every section in the code must be in the overview.
- A tag must be unique within its file, or within the controller's events.
- Add new items to the end of their section, using the next free letter or number. Don't renumber existing tags, as
  other comments and `DEVELOPER.md` refer to them.
- If a tag does have to change, search the whole project for it, including `DEVELOPER.md`, and update every reference.

#### How the code links to DEVELOPER.md

The comments and [DEVELOPER.md](DEVELOPER.md) describe the same structure at different levels:

| Where          | What it explains                                           |
| -------------- | ---------------------------------------------------------- |
| Overview       | Where everything is in the file.                           |
| Tagged comment | Why that section works the way it does, in a line or two.  |
| JSDoc          | How to call one function: its parameters and return value. |
| `DEVELOPER.md` | How the parts work together, and how to use the component. |

The tags join them up. The "Code sections" part of `DEVELOPER.md` follows the same order as the code, and each of its
headings gives the index tags it covers. To go from the manual to the code, search for the tag. To go from the code to
the manual, search `DEVELOPER.md` for the same tag.

Update `DEVELOPER.md` in the same pull request whenever you change:

| Change                            | Update in `DEVELOPER.md`                                       |
| --------------------------------- | -------------------------------------------------------------- |
| A public method                   | The Methods tables                                             |
| A constructor parameter           | The Constructor table                                          |
| A macro, global or model variable | Its table under "Code sections"                                |
| A tag                             | Every place that mentions it                                   |
| What a component does or can't do | The relevant section, "Known limitations" or "Troubleshooting" |

### Coding Standards & Best Practices

#### 1. Naming Conventions

- **Constants:** Must be declared in `UPPER_CASE`.
- **Macros:** Are shared by the whole project, so prefix new ones with the component's name (e.g.,
  `#macro PALETTE_X_GAP 8`).
- **Local Variables & Parameters:** Must be `lower_case` and prefixed with an underscore (e.g., `_player_health`).
- **Instance, Struct & Global Variables:** Must be `lower_case` with no prefix (e.g., `x_offset`, `global.grid_list`).
  Start booleans with `is_` (e.g., `is_dirty`).
- **Functions & Methods:** Must be `lower_case` and start with a verb where possible (e.g., `set_state`).
- **Assets:** Must be in `snake_case` and prefixed with a prefix type code (e.g., `spr_player_idle`,
  `obj_enemy_boss`).

| Asset Type      | Prefix  | Example                |
|-----------------|---------|------------------------|
| Sprite          | `spr_`  | `spr_player_idle`      |
| Object          | `obj_`  | `obj_player`           |
| Room            | `rm_`   | `rm_level_one`         |
| Script          | `spt_`  | `spt_calculate_damage` |
| Sound/Audio     | `snd_`  | `snd_jump`             |
| Tile Set        | `ts_`   | `ts_forest_tiles`      |
| Font            | `fnt_`  | `fnt_main_menu`        |
| Shader          | `shd_`  | `shd_greyscale`        |
| Animation Curve | `acv_`  | `acv_jump_height`      |
| Sequence        | `seq_`  | `seq_player_death`     |
| Particle System | `ps_`   | `ps_fire_smoke`        |
| Time Source     | `tsrc_` | `tsrc_cooldown_timer`  |
| Path            | `pth_`  | `pth_enemy_patrol`     |

#### 2. Global Declarations

- Declare every global (`global.foo`) in one centralized, well-known place — e.g. a single controller object's Create
  event, or one dedicated init script — rather than scattering first-use declarations across the codebase. `global.`
  variables can technically be created from anywhere, which is exactly why centralizing them is a convention worth
  enforcing. In these projects, that place is:
  - The controller's Create event `[1.2]`, for the component's own globals.
  - The top of `spt_input_validation`, for the schemas.
  - `rm_main`'s creation code, for project-wide settings such as `global.debug_enabled`.
  - `obj_unit_test`, for the test counters.
- Functions may reference global variables but are prohibited from introducing new global symbols. The one exception is
  `spt_input_validation`, whose functions create their own storage if it is missing, because GameMaker doesn't
  guarantee which script runs first.
- Mark persistence deliberately: use a single persistent controller/manager instance (created once, e.g. in the
  project's first room) to survive room changes, rather than marking many individual gameplay objects `persistent`.
  Scattering the persistence flag around makes it hard to reason about what actually survives a room change.

#### 3. Data Structures & Syntax

- **MVC (Model-View-Controller):** This project follows the MVC architecture — see
  [The principle of Model-View-Controller (MVC) separation][mvc-principle] for what that means concretely in
  GameMaker terms.
- **Array Indexing:** Use bracket-nesting syntax exclusively: `array[x][y]`. Tuple-style indexing (e.g.,
  `array[x, y]`) is forbidden.
- **Ternary Operator:** Use `condition ? true_val : false_val` for concise conditional assignments.
- **Code Style:**
  - **Allman Style:** Braces must be on the next line for block structures.
  - **One-Liners:** APL (Allowed Per-Line) style is permitted only for trivial, short statements.
  - **Double equals:** Use `==` when comparing values.
- **Draw Events:** The Draw event must be reserved exclusively for rendering/drawing commands. It is strictly
  prohibited to place game logic, state calculations, or data processing within any Draw event.

  ℹ️ **There are two exceptions to this rule:** toggling draw on or off, and calling `sync_view()`, which rebuilds the
  cached draw data if the model has changed since the last frame.

[mvc-principle]: #1-the-principle-of-model-view-controller-mvc-separation

#### 4. Expressions & Assignment

- **No Magic Numbers:** Do not use literal numeric constants in game logic. Replace them with named constants using
  `#macro` or `enum` — GML's own two constant mechanisms, since it has no `const` keyword (e.g.,
  `#macro SPEED_MAX 120`).
- **Side-Effect Prohibition:** Don't bury an assignment or a function call that has side effects inside a larger
  expression, where it's easy to overlook.
  - _Bad:_ `if (list_add(my_list, item) > 0) { ... }` — the list mutation is hidden inside a condition.
  - _Bad:_ `total = get_score() + get_score();` — when `get_score()` has side effects, it's not obvious it's being
    called twice.
  - _Good:_ pull the call or assignment out onto its own line first, then use the result.
- **Object Instantiation:** All `new` calls must be assigned to a variable immediately. Anonymous instantiation is
  prohibited.
  - _Bad:_ `new Player();`
  - _Good:_ `var _player = new Player();`
- **Respect datatype structure:** Do not use `1` in place of `true`, nor `0` in place of `false`.

#### 5. Documentation & Function Annotations

- **JSDoc:** All functions must use the GameMaker JSDoc system for documentation (`@description`, `@param`, `@returns`,
  and friends) — see GameMaker's own [JSDoc manual page][jsdoc-manual].
- **Annotations:** Explicitly mark functions with `@pure` where applicable — a real Feather-recognized tag that marks
  a function as side-effect-free, which improves autocomplete/optimisation hints and documents intent for reviewers.
  Don't invent tags GameMaker doesn't recognize (e.g. there's no `@since` or `@version`); if you need changelog or
  version history for a function, put it in a regular comment or the commit history instead.
- **Index tags:** Every section of code must have a tag that matches the overview at the top of its file — see
  [Index tags](#index-tags).
- **Comment Philosophy:** Comments should explain the intent ("why" this is done) rather than the mechanics ("what"
  the code does), as the code itself should be self-documenting through clear variable naming.

[jsdoc-manual]:
https://manual.gamemaker.io/monthly/en/The_Asset_Editors/Code_Editor_Properties/JSDoc_Script_Comments.htm

#### 6. Resource Management

- Resources allocated manually (e.g. `ds_list_create`, `buffer_create`, `surface_create`) must be cleaned up in the
  corresponding Clean Up event. GameMaker's garbage collector only reclaims structs and arrays automatically once
  they're unreferenced — `ds_*` data structures, buffers, and surfaces each have their own destroy function and leak
  memory for the rest of the game's run if you don't call it yourself.
- Always check `if (ds_exists(_data, ds_type_list))` before calling `ds_list_destroy`.
- Prefer structs over `ds_map` for plain key-value data. GameMaker's own manual recommends this: "It is recommended
  to use structs over DS maps as they have similar features, are easier to use and are garbage collected
  automatically." Reach for `ds_map` only when you specifically need one of its own functions (e.g. saving/loading
  through `ds_map_secure_save`, or a built-in API that hands you one).

#### 7. Testing

- Every function that takes an argument must have unit tests — see [Adding a Unit Test](#adding-a-unit-test).
- Other new or changed logic should also get coverage in the project's GameMaker test suite where gm-cli's testing
  framework supports it — checked by `preview / gm-cli-tests` (see
  [Continuous integration checks](#continuous-integration-checks)). When something genuinely can't be tested that
  way, say so in the pull request description and how you verified it manually instead.

#### 8. Feather (static analysis)

- GameMaker's built-in static analysis system, Feather, flags likely mistakes — unreachable code, unused variables,
  type mismatches, and more — directly in the IDE as you write. Resolve Feather warnings before opening a pull
  request; don't leave them for a reviewer to catch by hand.
- If a warning is a genuine false positive, silence it with a `// Feather ignore once` directive naming the specific
  warning code (e.g. `// Feather ignore once GM1010`) — the narrowest scope Feather offers — rather than disabling
  it for the whole script or project, and leave a comment saying why it's safe to ignore.

#### 9. Instance & Scope Safety

- **Stored instance ids go stale:** If you cache another instance's id in a variable (a target, a parent reference,
  anything held across frames), that instance can be destroyed later and the stored id becomes invalid. Guard any
  later use of it with `instance_exists()` before reading or writing through it.
- **`with()` reassigns what `self` means:** Inside `with (other_instance) { ... }`, `self` refers to the targeted
  instance, not the instance that ran the `with` statement — `other` refers back to the original caller. Keep this
  straight, especially when nesting `with()` blocks.
- **No function calls as an assignment target:** A function call can't sit directly on the left-hand side of an
  assignment.
  - _Bad:_ `instance_nearest(x, y, obj).speed = 0;` — this errors.
  - _Good:_ `(instance_nearest(x, y, obj)).speed = 0;`, or assign the result to a variable first.

### Adding a New Function

Every function that takes an argument needs four things: the function itself, a schema, unit tests and documentation. A
pull request that is missing one of them isn't finished.

This example adds a method called `set_highlight()`, which highlights one item by its ID.

#### 1. Write the function

Add it to the end of section `3.2` in the controller's Create event, above `step [3.3a]`. Give it the next free tag and
add that tag to the overview. Here the tag is shown as `[3.2x]`.

```gml
    // set_highlight [3.2x]

    /**
     @function set_highlight()
     @description Highlights an item, or clears the highlight.
     @param {Real} _id             Item ID.
     @param {Bool} _is_highlighted True = highlight, false = clear.
     */
    static set_highlight = function(_id, _is_highlighted)
    {
        guard_alive();
        validate("set_highlight", _id, _is_highlighted);

        model.highlighted_id = _is_highlighted ? _id : -1;
        model.is_dirty = true;
    }
```

Keep to this order:

1. **`guard_alive()`** throws an error if the component has been destroyed.
2. **`validate()`** checks the arguments. Pass the function's name, then every argument in the order it is declared.
3. **The change itself** is made to `model` only, never to `view`.
4. **`model.is_dirty = true`** tells the view to rebuild. Leave it out if nothing on screen changes.

Any new model variable, such as `highlighted_id` here, must be declared in the `model` struct `[3.1a]` first. If it
changes what is drawn, use it in `sync_view()` `[3.1c]`.

A function that takes no arguments doesn't need `validate()` or a schema. Neither does an internal function that only
receives values which have already been checked.

#### 2. Register its schema

`validate()` looks up a **schema** with the same name as the function, and throws an error if there isn't one. Add the
schema to the end of stage 3 in `spt_input_validation`, and add its tag to that file's overview. The tag will differ
from the one in the Create event, because the files are numbered separately.

```gml
// set_highlight [3.2x]

schema_register("set_highlight",
[
    { type: "int32", min: 0 },   // Arg 0: _id. Whole number, 0 or above.
    { type: "bool" }             // Arg 1: _is_highlighted. True = highlight, false = clear.
]);
```

A schema is an array with **one rule per argument, in the same order**. The name must match the one passed to
`validate()` exactly, and must be unique in the project.

Choose the narrowest type that fits:

| The argument is                       | Rule type   | Options                                  |
| ------------------------------------- | ----------- | ---------------------------------------- |
| Any number, such as a coordinate      | `real`      | `min`, `max`, `number`                   |
| A whole number, such as an ID         | `int32`     | `min`, `max`                             |
| A whole number too big for `int32`    | `int64`     | `min`, `max`                             |
| True or false                         | `bool`      | None                                     |
| One of a fixed set, such as an `enum` | `whitelist` | `allowed` (required)                     |
| A colour                              | `colour`    | None                                     |
| A sprite, sound, font or other asset  | `asset`     | `kind`, which should always be set       |
| Text                                  | `string`    | `minlen`, `maxlen`                       |
| An array                              | `array`     | `minlen`, `maxlen`, `items`, `positions` |
| A struct                              | `struct`    | `fields`, `sprite_index`                 |
| A DS list                             | `ds_list`   | `minlen`, `maxlen`, `positions`          |
| A DS map                              | `ds_map`    | `minlen`, `maxlen`, `fields`             |

Any rule can also have `nullable: true`, which accepts `undefined`, and `check`, a function for a test that the other
options can't do. The full reference is at the top of `spt_input_validation`.

Common mistakes:

- **Using `real` for an ID or a quantity.** It accepts 4.5. Use `int32`.
- **Typing a limit as a number.** Use the same macro as the rest of the code, so that they can't drift apart.
- **Limiting an enum with `min` and `max`.** List its members in a `whitelist` instead, as it checks the type too.
- **Forgetting "none" values.** If a function accepts -1 to mean "none", the rule needs `min: -1`.
- **Expecting a default to skip the check.** A default value is validated like any other, so it must pass its own rule.
- **Checking something only the component knows**, such as how many items it has. A schema is shared by every component,
  so check this inside the function.

A mistake in the schema itself throws an error starting with `SCHEMA ERROR` as soon as the game starts.

To add a new rule type or option, add it to both `schema_check_table()` `[2.4]` and `validate_value()` `[1.3]` in
`spt_input_validation`, and to the rule reference at the top. Copy the
change to the other projects, as described in [Combining Modules](#combining-modules).

#### 3. Add its unit tests

See [Adding a Unit Test](#adding-a-unit-test).

#### 4. Document it

Add the function to the Methods table in [DEVELOPER.md](DEVELOPER.md), and update the other sections listed in
[How the code links to DEVELOPER.md](#how-the-code-links-to-developermd).

#### Adding a constructor parameter

Constructor parameters follow the same steps, but their order matters in more places. Add a new parameter **to the
end**, so that existing calls still work, and give it a default value. Then update all of these in the same order:

1. The JSDoc and parameter list `[2.1]`
2. The `validate()` call at the top of the constructor
3. The arguments `[2.3]`, and the `model` or `view` struct that uses it
4. The constructor's schema, in section `3.1` of `spt_input_validation`
5. The list of valid arguments in `obj_unit_test` `[2.0]`, along with new tests for it
6. The Constructor table in `DEVELOPER.md`

### Adding a Unit Test

Unit tests are in the Create event of `obj_unit_test`. Section `2` tests the constructor and section `3` tests the
methods, using a temporary component created in `[3.1]`. Add a section for the new function before the one that removes
the temporary component, and add its tag to the overview.

```gml
    // set_highlight [3.x]

    test_equal("set_highlight highlights an item", function()
    {
        test_example.set_highlight(0, true);
        return test_example.model.highlighted_id;
    }, 0);

    test_accepts("set_highlight accepts false", function() { test_example.set_highlight(0, false); });

    test_rejects("set_highlight rejects a negative ID", function() { test_example.set_highlight(-1, true); },
        "SET_HIGHLIGHT ARG 0:");
    test_rejects("set_highlight rejects a decimal ID", function() { test_example.set_highlight(0.5, true); },
        "SET_HIGHLIGHT ARG 0:");
    test_rejects("set_highlight rejects 1 for true", function() { test_example.set_highlight(0, 1); },
        "SET_HIGHLIGHT ARG 1:");
    test_rejects("set_highlight rejects a missing value", function() { test_example.set_highlight(0); },
        "SET_HIGHLIGHT ARG 1:");
```

| Helper           | Passes if                                                          | Use it for             |
| ---------------- | ------------------------------------------------------------------ | ---------------------- |
| `test_accepts()` | The function runs without an error.                                | Valid arguments        |
| `test_rejects()` | The function throws an error containing the expected text.         | Invalid arguments      |
| `test_equal()`   | The function returns the expected value.                           | Results                |
| `accepts_arg()`  | The constructor's schema accepts a value for one argument.         | Constructor parameters |
| `rejects_arg()`  | The constructor's schema rejects a value, with the expected error. | Constructor parameters |

For each argument, test:

- A typical valid value
- Each limit, and the first value beyond it
- The wrong type, such as `"0"` for a number or `1` for a boolean
- A missing value, if the argument is required
- Any special value, such as -1 for "none"

Also test that the function does what it should, not only that it accepts its arguments.

Things to know:

- **Expected text is in uppercase**, because `validate()` converts its messages. Include the argument number, such as
  `ARG 1:`, so that the test can't pass because of a different argument. Arguments are counted from 0.
- **Test functions can't read local variables from outside them.** Use instance variables, such as `test_example`.
- **Tests share one component**, so put back anything that a later test relies on.

To run the tests locally, set the `CI` environment variable to any value and start the game. Each test writes a
`[PASS]` or `[FAIL]` line to the output log, followed by a summary, and then the game closes.

⚠️ **CI reads the result from the log, not from the game's exit code**, which is always 0. It looks for the
`UNIT TESTS COMPLETE: x passed, y failed.` summary and for lines containing `[FAIL]`. Don't change the wording of either
without changing the CI script to match.

Before committing, check that the new tests can fail: comment out the function's `validate()` call, run the tests, and
confirm that they report a failure. Then put it back.

### Combining Modules

Each project is a separate **module**, such as the grid or the palette. Modules don't depend on each other, and each has
its own controller, globals and macros, so several can be used in one project without changing how they work.

The objects are copied across as they are. Only the files that every module has a copy of need to be merged:

| File                   | Keep one copy of                         | Add from the other module              |
| ---------------------- | ---------------------------------------- | -------------------------------------- |
| `spt_input_validation` | Stages `0` to `2`, which are identical   | Stage `3`, its schemas                 |
| `obj_unit_test`        | Stages `0`, `1` and the summary          | Its controller `[0.2]`, and its tests  |
| `rm_main`              | The caption and unit testing sections    | The section that loads its controller  |

1. **Check the names.** Schemas are stored by function name alone, so two modules can't both have a function with the
   same name that calls `validate()`. The second schema would silently replace the first.
2. **Merge the files** as shown above. In `obj_unit_test`, both modules' tests go before the summary, so that it is only
   printed once and covers everything.
3. **Renumber the pasted stages.** The module already there keeps its numbers, and the new one continues after it. For
   example, the grid's schemas stay as stage `3` and the palette's become stage `4`. Update the overview to match.
4. **Update the references.** In the new module's `DEVELOPER.md`, change any tags that refer to these three files.
   Tags in the controller's own events don't change.
5. **Run the unit tests.** The total should be the sum of both modules' tests, less the ones in stage `1`, which are
   shared.

Keep stages `0` to `2` of `spt_input_validation` identical in every project. If you change them in one, copy the
change to the others, otherwise the modules can't be merged this way.

### Principles

#### 1. The principle of Model-View-Controller (MVC) separation

This project follows the MVC pattern, mapped onto GameMaker's own event structure rather than treated as an
abstract idea:

- **Model:** the component's actual state, held in its `model` struct. The Model doesn't know or care how it gets drawn.
- **View:** the `view` struct, `sync_view()` and `draw()`. The `view` struct holds appearance settings and cached draw
  data, `sync_view()` rebuilds that data from the Model when `model.is_dirty` is `true`, and `draw()` renders it. This
  is the existing [Draw Events rule](#3-data-structures--syntax) stated in architectural terms: the View may only read
  the Model to render it, never change it.
- **Controller:** the API methods and `step()`. The methods check their arguments and update the Model. `step()` reads
  input and calls those methods, but never changes the Model directly or draws anything itself.

In practice: if you find yourself changing the Model inside a Draw event, or drawing something from inside a Step
event, that's an MVC violation as much as it is a Draw Events violation — the two rules are the same rule, just
named differently.

#### 2. The principle of defensive programming

All functions must check their input before using it, so that a mistake is caught where it happens and not later on, as
a confusing error somewhere else.

- **An invalid argument** is a mistake in the calling code. `validate()` stops the game with an error that names the
  function and the argument. Don't catch it or quietly correct the value, as this hides the mistake.
- **A valid argument that doesn't apply**, such as the ID of an item that doesn't exist, can happen in normal use.
Ignore it, or return a value such as `undefined` or -1. It must never cause an error.

See [Adding a New Function](#adding-a-new-function) for how to set this up.

#### 3. The principle of modularity

All code must be written with reuse in mind, in small, discrete units.

#### 4. The principle of DRY code

**DRY: don't repeat yourself. WET: write everything twice.**

- DRY code is clean code; WET code is messy code.
- DRY code is fast code; WET code is slow code.
- DRY code is readable code; WET code is confusing code.
- DRY code is efficient code; WET code is wasteful code.
- DRY code is professional code; WET code is sloppy code.
- DRY code is happy code; WET code is sad code.

#### 5. The principle of human-readable code

Micro-optimisations should not come at the expense of clean, human-readable code.

### Code sanity checks

Before committing, ask:

1. Are there any built-in GameMaker functions I can use to optimise this?
2. Have I optimised for performance?
3. Have I followed the design philosophy and coding rules?
4. Does every function that takes an argument have a schema and unit tests, and do all the tests pass?
5. Do the index tags match the overview, and have I updated `DEVELOPER.md`?

---

## CONTACT INFORMATION

Author: Daniel Mallett (Monkey Knuckles)

If you have any problems with the repository or have any suggestions please contact us at <info@ninjamonkeygames.com>.

You may also contact us via our [website](https://ninjamonkeygames.com).

Any bugs should be raised as an [issue](../../issues) on
GitHub — except a security vulnerability, which should go through [SECURITY.md](SECURITY.md) instead of a public
issue.

---

## COPYRIGHT

_NinjaMonkeyGames™ Copyright © 2026 All rights reserved._
