# Cerulean

**Cerulean** is an iOS/iPadOS Minecraft Java Edition launcher based on **Amethyst**. It builds on the Amethyst/PojavLauncher codebase with project-specific changes, native iOS integrations, graphics compatibility work, and launcher improvements.

> Cerulean is an independent community project. It is not an official Minecraft, Mojang, Microsoft, or Amethyst release.

## Engine

Cerulean is **Amethyst-based**, not Air-based. The repository contains the Amethyst Xcode project, Amethyst-derived native launcher code, and its Makefile build system.

## Highlights

- Launch Minecraft Java Edition on supported iOS/iPadOS devices.
- Java runtimes for Java 8, 17, 21, and 25 are packaged by the build system.
- Graphics compatibility components including MobileGlues and other OpenGL/Metal-related libraries.
- LWJGL and native libraries adapted for the iOS environment.
- Touch controls and customizable on-screen control layouts.
- Mod and shader management, including Modrinth-based downloads where supported by the app.
- ZIP modpack import support.
- Multiple installation/package targets, including standard IPA and TrollStore-oriented TIPA builds.
- Automated builds through GitHub Actions.

Feature availability can vary by game version, device, iOS/iPadOS version, renderer, and installation method.

## Requirements

### For users

- A compatible iPhone or iPad.
- A supported iOS/iPadOS version (the project configuration targets iOS 14.0 and later; individual features may require newer versions).
- A legitimate Minecraft account for online account-based play.
- An installation method compatible with the package you download.

Some installation methods or runtime configurations may require additional permissions or JIT support. Follow the instructions provided with the specific release; do not assume every IPA has identical capabilities.

### For building from source

The current build system expects a macOS build environment with:

- Xcode and the iOS SDK (iOS 14.0 SDK or newer).
- Xcode Command Line Tools.
- CMake.
- JDK 8 for the build process.
- `ldid` and `wget`.
- Git with submodule support.

The repository also contains a Makefile-based build workflow and native C/C++ components.

## Build

Clone the repository and its submodules:

```bash
git clone --recurse-submodules https://github.com/Eymen1711/Cerulean-.git
cd Cerulean-
```

If you already cloned it without submodules:

```bash
git submodule update --init --recursive
```

Build the complete application:

```bash
make all
```

Useful targets:

```bash
make help
make native
make java
make jre
make assets
make payload
make package
make clean
```

Common build options:

| Option | Purpose |
| --- | --- |
| `RELEASE=1` | Build using Release configuration |
| `SLIMMED=1` | Also create a package without bundled Java runtimes |
| `SLIMMED_ONLY=1` | Create only the slimmed package |
| `TROLLSTORE_JIT_ENT=1` | Create a TrollStore-oriented TIPA package |
| `PLATFORM=2` | Target iOS |

Example:

```bash
make all RELEASE=1
```

Build outputs are written to the `artifacts/` directory. Exact output names depend on the selected build options and target platform.

## Project layout

| Path | Description |
| --- | --- |
| `Amethyst.xcodeproj/` | Xcode project |
| `Natives/` | Native iOS, C, and C++ components |
| `JavaApp/` | Java-side launcher components |
| `JIT/` | JIT-related integration |
| `Natives/external/` | External dependencies and submodules |
| `controls/` | Control-related project resources |
| `patches/` | Project patches |
| `scripts/` | Build and maintenance scripts |
| `Makefile` | Main build orchestration |

## Compatibility and troubleshooting

Minecraft versions have different Java runtime requirements. Select a Java runtime compatible with the Minecraft version being launched. A game may also fail to start if a required native library, renderer, or platform-specific dependency is unavailable.

When reporting an issue, include:

- Cerulean version or commit.
- Device model and iOS/iPadOS version.
- Minecraft version and mod loader, if applicable.
- Selected Java runtime and renderer.
- The relevant launcher log or crash report.

Please avoid posting account credentials, access tokens, or other private information in issue reports.

## Contributing

Contributions, bug reports, and focused improvements are welcome. Before opening a pull request:

1. Explain the problem or feature being addressed.
2. Keep changes scoped and include relevant build or test details.
3. Mention device and OS versions if the change affects runtime behavior.
4. Do not include copyrighted game assets or private credentials.

## Credits

Cerulean is based on the open-source **Amethyst** project and incorporates work from its upstream contributors and the projects listed in the repository's submodules and license files. See [LICENSE](LICENSE) and the relevant upstream repositories for their respective terms and attribution.

---

**Repository:** https://github.com/Eymen1711/Cerulean-
