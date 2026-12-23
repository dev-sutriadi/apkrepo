# Raspi + Alpine + Rust App

## Ecosystem-wide ownership contract

| Repository | Responsibility | Explicitly out of scope |
|---|---|---|
| oldraspi-desktop | Architecture, roadmap, shared desktop contracts, decisions, APPLICATIONS.md inventory | App source, OS image build, APK packaging/signing/publication |
| raspi-lite | Alpine 3.25 ARMv6 image, boot/kernel/firmware, base system, X11, IceWM, image CI/releases and hardware tests | App source/releases, APKBUILD and APK repository |
| apkrepo | APKBUILD, package dependencies/layout, APK build/signing, APKINDEX and public publication | App source and OS image |
| App repositories | Source, app tests, ARMv6 CI/build, GitHub Releases, binary/checksum/docs and packaging metadata | APKBUILD/signing/index/public APK deployment and OS image changes |

## Shared rules

- Target Raspberry Pi 1, ARMv6/armhf, Alpine Linux 3.25, X11 and IceWM. Optimize binary size, RAM/CPU, startup and dependency count.
- Keep executable names consistent. Special names: Calculator rcalc, Marberry rmberry, Tetris rtris.
- Port existing software before creating new applications. Do not add optional applications to the OS image without an explicit need.
- Every testable app version must have a GitHub Release. Tags are created/pushed by GitHub Actions only.
- Distinguish CI build, ARMv6 verification, QEMU execution, physical Pi test, GitHub Release, APK publication, and desktop integration. Never infer one from another.
- APKBUILDs exist only in apkrepo unless explicitly requested otherwise. OS images are released only from raspi-lite.
- Verify the public signed APKINDEX and package URL after Pages deployment before announcing an APK as available.
- Update oldraspi-desktop/APPLICATIONS.md when release, executable, package, distribution, test or integration status changes.

## This repository's role: Alpine APK packaging and distribution

Own all packaging and public distribution of applications for Alpine Linux 3.25 / ARMv6 / armhf.

### Must do here
- Maintain APKBUILD recipes, package naming/version/release fields, runtime/build dependencies, install paths, desktop entries and file ownership as appropriate.
- Build APKs in reproducible Alpine armhf environments (QEMU where needed) and verify architecture/ELF compatibility.
- Sign packages and regenerate/sign APKINDEX.tar.gz using the controlled signing workflow.
- Publish the repository site and packages through GitHub Actions / GitHub Pages at https://apkrepo.sutriadi.com/v3.25/main.
- Verify deployed public APKINDEX and package URLs after every publication before reporting availability.
- Track source release/tag and commit used by each APKBUILD. Publish preview/beta/RC packages when ready to test; increment package version/release appropriately.
- Keep private signing keys in GitHub Actions secrets; never commit private keys.

### Must not do here
- Do not modify or own upstream application source code; report source fixes to the app repository.
- Do not create or release the OS image.
- Do not claim a package is public based only on a successful build or artifact upload.
- Do not put APKBUILD files in application repositories unless explicitly requested.

### Handoffs
Application repositories supply tagged source, executable, dependencies, install paths, and packaging metadata. This repository builds/signs/publishes APKs. Report package/version/publication evidence to oldraspi-desktop.

## Related repositories

- https://github.com/dev-sutriadi/oldraspi-desktop
- https://github.com/sutriadi/raspi-lite
- https://github.com/dev-sutriadi/apkrepo
