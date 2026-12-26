# Project Context

## Overview

**Simple Party Pet Frames** is a World of Warcraft addon that renders compact,
secure click-to-target frames for party members' pets (`partypet1`–`partypet4`).
It leaves Blizzard's default unit frames, settings, and CVars untouched, hides
in raids, and saves custom positions per character in `SimplePartyPetFramesDB`.

See [README.md](../README.md) for player-facing features, installation, and
slash commands.

## Key Files

- [simple-party-pet-frames.toc](../simple-party-pet-frames.toc): Addon manifest
  targeting WoW Forever (`16001`), with CurseForge metadata
  (`## X-Curse-Project-ID: 1906666`, `## Author: LucienVE`,
  `## Version: @project-version@`, `## Category: Unit Frames`).
- [SimplePartyPetFrames.lua](../SimplePartyPetFrames.lua): Runtime addon
  implementation.
- [.pkgmeta](../.pkgmeta): Packager configuration defining the addon folder name
  (`simple-party-pet-frames`), manual changelog source, and excluded dev files.
- [CHANGELOG.md](../CHANGELOG.md): Markdown release notes uploaded verbatim to
  CurseForge.
- [.github/workflows/typecheck.yml](../.github/workflows/typecheck.yml):
  Reusable LuaLS static typecheck workflow triggered on `main`/`master` pushes,
  pull requests, and `workflow_call`.
- [.github/workflows/release.yml](../.github/workflows/release.yml): Release
  pipeline running presubmit typechecks before packaging and uploading to
  CurseForge.

## CurseForge Packaging and Release Pipeline

Releases are built and uploaded with `BigWigsMods/packager@v2`:

- **Target game flavor:** `BigWigsMods/packager@v2` maps `## Interface: 16001`
  automatically to WoW Forever (CurseForge game ID `88568`). Do not add
  `## Interface-Forever:` because the client and `wow_toc_validate` flag it as
  an unrecognized directive.
- **Version substitution:** `## Version: @project-version@` is replaced with the
  Git tag name during packaging.
- **Excluded paths:** `.pkgmeta` ignores `.github`, `.gitignore`, `.luarc.json`,
  `.types`, `assets`, `docs`, `scripts`, and `types.lua` so the release archive
  contains only `simple-party-pet-frames.toc`, `SimplePartyPetFrames.lua`,
  `LICENSE`, `README.md`, and `CHANGELOG.md`.
- **Manual changelog:** `manual-changelog` reads [CHANGELOG.md](../CHANGELOG.md)
  as Markdown. Treat existing release sections as immutable.
- **Presubmit gate:** [release.yml](../.github/workflows/release.yml) calls
  [typecheck.yml](../.github/workflows/typecheck.yml) as the `verify` job before
  running the `release` job. Scoping `typecheck.yml`'s `push` trigger to
  `branches: [main, master]` avoids duplicate runs when pushing tags.

## Publishing Releases

1. Ensure the `CF_API_KEY` repository secret is configured in GitHub Actions
   with a valid CurseForge API token. If `CF_API_KEY` is missing,
   `BigWigsMods/packager@v2` silently skips uploading and exits with code `0`.
2. Add a new version section at the top of [CHANGELOG.md](../CHANGELOG.md).
3. Push a version tag matching `'v*'` or `'[0-9]*.[0-9]*.[0-9]*'` (for example,
   `v0.9.0`) to trigger a CurseForge release build.

Running [release.yml](../.github/workflows/release.yml) manually via
`workflow_dispatch` on an untagged ref uploads an **Alpha** build to CurseForge.

## Decisions

- **Single unsuffixed TOC:** Omitted `enable-toc-creation` and `externals` from
  [.pkgmeta](../.pkgmeta) because the addon currently targets one flavor with no
  external libraries.
- **Least-privilege permissions:** Set `permissions: contents: read` at the
  workflow level in [release.yml](../.github/workflows/release.yml) to cover
  both `verify` and `release`.
