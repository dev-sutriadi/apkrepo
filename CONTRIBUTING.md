# Contributing to apkrepo

This repository is the single packaging and publication authority for the OldRaspi Alpine APK repository. Re-check the current `repo` branch, scripts, and workflow before changing these procedures.

## Scope and target

- Alpine Linux 3.25.
- Raspberry Pi 1 / ARMv6 / `armhf`.
- Public repository: https://apkrepo.sutriadi.com/v3.25/main
- Public packages are served from the GitHub Pages site.
- This repository owns APKBUILD recipes, package builds, signing, APKINDEX generation, and publication.

Application source code and application-specific CI/releases remain in their own repositories. The OS image remains in [raspi-lite](https://github.com/sutriadi/raspi-lite). Architecture, roadmap, integration standards, and inventory remain in [oldraspi-desktop](https://github.com/dev-sutriadi/oldraspi-desktop).

## Branch structure

- `main`: public-facing README and repository usage instructions.
- `repo`: package recipes under `main/<package>/APKBUILD`, public signing key, build/site scripts, and publication workflow.

Make packaging changes on the `repo` branch. Update the public README on `main` when user-facing installation or package-list information changes. Keep the two branches' documentation consistent.

## Recipe ownership and source pinning

All APKBUILD files belong here. Application repositories must not maintain their own APKBUILD unless an explicit exception is requested.

Each recipe should:

- Declare the correct package name, version, release number, description, source URL, architecture, license, and dependencies.
- Target `armhf`; ensure produced executables are genuinely ARMv6-compatible.
- Pin upstream source to an immutable Git commit rather than a moving branch.
- Declare build dependencies and runtime dependencies based on inspection and testing, not guesses.
- Install the correct executable, desktop entry, icons, and required data files to their intended paths.
- Use the project's current checksum and source-fetch conventions.
- Preserve exact executable naming agreed with the application repository and `oldraspi-desktop/APPLICATIONS.md`.

For every upstream application update, pin the new commit and advance `pkgver). For recipe-only changes, increment `pkgrel). Every published update must have a monotonically increasing package version so clients can receive it through `apk upgrade`.

Special executable names: Marberry is `rmberry`; Tetris is `rtris`. Verify package naming and installed executable naming separately; they are not necessarily identical.

## Application handoff requirements

Before packaging a new application or updating its upstream source, obtain from the application maintainer:

- Source repository URL and immutable commit SHA/tag.
- GitHub Release URL and binary asset/checksum where applicable.
- Agreed package name and exact installed executable name.
- Cargo build command, features, lockfile status, and source-fetch requirements.
- Desktop entry and icon paths.
- Required runtime shared libraries, Alpine runtime packages, external tools, fonts, and data files.
- Build dependencies and known ARMv6 limitations.
- Evidence from CI, ELF inspection, QEMU, and physical Raspberry Pi testing, clearly separated.

Do not infer that a binary is ARMv6-compatible from the `armhf` package architecture alone.

## Build and publication workflow

The GitHub Actions workflow `.github/workflows/repo.yml` runs on pushes to `repo` and manual dispatch. It:

1. Checks out the repository and configures QEMU.
2. Uses an Alpine 3.25 `linux/arm/v6` container.
3. Runs `scripts/build-in-alpine.sh` to build recipes with abuild.
4. Checks executable ELF CPU attributes for ARMv6.
5. Generates the static site with `scripts/make-site.sh`.
6. Deploys the site to GitHub Pages.

The build script uses the GitHub Actions secret `APK_PRIVKEY` to sign the package index. The matching public key must be committed under `keys/` and published on the site. The private key must never be committed, placed in an application repository, or included in logs/artifacts.

The workflow cache is only a build optimization. The GitHub Pages site is the public package repository; an Actions run or cached APK is not proof of publication.

## Verification before claiming availability

After a workflow run, verify all of the following against the live public site:

1. The workflow completed successfully, including deployment.
2. The public `APKINDEX.tar.gz` is retrievable.
3. Its signature validates using the published public key.
4. The exact package name and version appear in the signed index.
5. The matching APK is retrievable from the public `armhf` directory.
6. Where practical, install or upgrade the package on Alpine 3.25 armhf and launch the executable.

Only then mark the APK as publicly published in the OldRaspi inventory or tell users to install it. Keep APK publication status separate from physical-device application testing and desktop integration status.

## Release cadence

Publish packages as soon as they are suitable for testing, including preview, nightly, alpha, beta, and release-candidate versions. Do not wait for a final application release if a testable build is available. Advance `pkgver` or `pkgrel` for every package update as appropriate.

## Security and maintenance

- Keep the signing private key only in the protected GitHub Actions secret.
- Confirm the public key matches the secret before signing.
- Do not disable signature verification for published packages.
- Review dependencies and package contents for unnecessary files.
- Remove obsolete package versions only through the repository's established build/index process.
- Keep the package list and installation instructions in the public README synchronized with the actual published index.
- Never report an unpublished or unverified package as available.

## Cross-project synchronization

After publishing or changing a package, update the package inventory/status in `oldraspi-desktop/APPLICATIONS.md`. Report the exact package version, public index verification, and installation test result. Coordinate any image-level package changes with `raspi-lite`; optional applications should remain separately installable APKs.
