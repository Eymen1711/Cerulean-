# Cerulean

**Cerulean** is an independent Minecraft: Java Edition launcher project for iOS and iPadOS. It is developed with help from the **Air** and **Amethyst** launcher projects: their existing work, technical approaches, components, and ideas provide a foundation that Cerulean builds upon and adapts for its own goals.

Cerulean is **not a dual-engine launcher** and does not claim to run two separate engines side by side. Instead, it is a Cerulean project that draws on work from both Air and Amethyst, bringing relevant parts and project-specific changes together in one launcher.

> Cerulean is an independent community project. It is not an official Minecraft, Mojang, Microsoft, Air, or Amethyst release.

## Project overview

The goal of Cerulean is to make Minecraft Java Edition available through an iOS/iPadOS launcher while building on the work already done by projects in this area. Developing a launcher for Apple's mobile platforms involves more than presenting a game menu: the application must coordinate its interface, Java runtime, native libraries, graphics path, input handling, packaging, and device-specific behavior.

Rather than presenting itself as a completely unrelated implementation, Cerulean acknowledges the technical foundation and prior work it receives from Air and Amethyst. The project adapts and develops that work toward a distinct launcher experience. The precise contribution of each upstream project can differ between components; the repository's source tree, submodules, notices, and license files are the authoritative places to identify individual origins.

## Relationship with Air and Amethyst

Cerulean is developed with assistance from **both Air and Amethyst**. Their work informs the project's implementation and development direction. Cerulean uses and adapts relevant upstream work where appropriate, then applies its own project structure, integration work, configuration, and changes.

This relationship should be understood as upstream assistance and adaptation—not as a claim that Cerulean contains two independent game engines operating simultaneously.

- **Amethyst:** provides part of the existing iOS/iPadOS Minecraft Java launcher foundation and related technical work that Cerulean builds upon.
- **Air:** provides additional upstream work, approaches, and launcher-related assistance used in the development of Cerulean.
- **Cerulean:** is the independent project that brings the relevant work together, adapts it, and maintains its own changes and build workflow.

Credit and license obligations for upstream code remain with their respective authors and projects. Please consult the relevant license files and upstream notices before redistributing modified or derived components.

## Goals

The project aims to:

- Provide a Minecraft Java Edition launcher experience on compatible iPhone and iPad devices.
- Build on existing Air and Amethyst work instead of misrepresenting that work as entirely original.
- Keep Cerulean-specific integration and modifications identifiable within the repository.
- Support the Java runtime versions and native components provided by the current build configuration.
- Maintain a practical build and packaging workflow for iOS/iPadOS.
- Improve compatibility across supported game versions, devices, renderers, and installation methods over time.

These are project goals and configured capabilities, not a guarantee that every feature works on every device or Minecraft version.

## Current project highlights

The repository's build configuration and source tree include work related to:

- iOS/iPadOS application and launcher components.
- Java-side launcher components.
- Java runtime packaging for Java 8, 17, 21, and 25.
- Native libraries and platform-specific integration.
- Graphics compatibility components, including MobileGlues and related OpenGL/Metal-oriented libraries.
- LWJGL and native library integration for the mobile environment.
- Touch input and on-screen control resources.
- Mod, shader, and resource-management areas, including Modrinth-based downloads where supported by the application.
- ZIP modpack import support.
- Standard IPA and TrollStore-oriented TIPA packaging targets.
- Automated build workflows through GitHub Actions.

The presence of a component or build target does not necessarily mean that every related feature is complete, enabled by default, or compatible with every configuration. Check the current source, release notes, and issue tracker for the status of a particular feature.

## Requirements

### Using a release

Requirements depend on the selected release and installation package. In general, you will need:

- A compatible iPhone or iPad.
- An iOS/iPadOS version supported by the particular build.
- A legitimate Minecraft account for account-based online play.
- An installation method compatible with the package you choose.
- Any additional runtime permissions or JIT configuration required by that release and device.

The project configuration currently targets iOS 14.0 and later, but individual features and dependencies may require a newer system version. Do not assume every package has the same entitlements, runtime setup, or capabilities.

### Building from source

The current build workflow expects a macOS environment with the required Apple development tools and dependencies, including:

- Xcode and a compatible iOS SDK (iOS 14.0 SDK or newer).
- Xcode Command Line Tools.
- CMake.
- JDK 8 for the build process.
- `ldid` and `wget`.
- Git with submodule support.

Native C/C++ components and the Makefile-based build system are part of the project. Dependency versions and toolchain requirements may change as the project develops.

## Getting the source

Clone the repository together with its submodules:

```bash
git clone --recurse-submodules https://github.com/Eymen1711/Cerulean-.git
cd Cerulean-
```

If the repository was cloned without submodules, initialize them with:

```bash
git submodule update --init --recursive
```

Some components are maintained outside the main repository. Initializing submodules is therefore important for obtaining the source required by the build.

## Building

To build the complete application using the repository's main build workflow:

```bash
make all
```

The Makefile also exposes more focused targets:

| Target | Purpose |
| --- | --- |
| `make help` | Display available build targets and options |
| `make native` | Build native components |
| `make java` | Build Java-side components |
| `make jre` | Prepare or build Java runtime components |
| `make assets` | Prepare project assets |
| `make payload` | Assemble application payload |
| `make package` | Create distributable package output |
| `make clean` | Remove generated build files |

Common build options include:

| Option | Purpose |
| --- | --- |
| `RELEASE=1` | Use the Release configuration |
| `SLIMMED=1` | Also create a package without bundled Java runtimes |
| `SLIMMED_ONLY=1` | Create only the slimmed package |
| `TROLLSTORE_JIT_ENT=1` | Create a TrollStore-oriented TIPA package |
| `PLATFORM=2` | Select the iOS platform target |

For example:

```bash
make all RELEASE=1
```

Build artifacts are written to the `artifacts/` directory. Exact filenames and available package variants depend on the selected options and the current build configuration.

## Repository layout

The main repository includes the following areas:

| Path | Description |
| --- | --- |
| `Amethyst.xcodeproj/` | Xcode project configuration |
| `Natives/` | Native iOS, C, and C++ components |
| `JavaApp/` | Java-side launcher components |
| `JIT/` | JIT-related integration |
| `Natives/external/` | External dependencies and submodules |
| `controls/` | Control-related project resources |
| `patches/` | Project patches |
| `scripts/` | Build and maintenance scripts |
| `Makefile` | Main build orchestration |

This overview is intended as a guide. The actual source tree may change as files and components are reorganized.

## Compatibility notes

Minecraft Java Edition versions can require different Java versions and native libraries. Choose a Java runtime compatible with the Minecraft version you intend to launch. A successful build does not by itself guarantee that a particular game version will run on a particular iOS/iPadOS device.

Compatibility can depend on several factors:

- Device model and available memory.
- iOS/iPadOS version.
- Minecraft version and mod loader.
- Selected Java runtime.
- Renderer and graphics backend.
- Availability and compatibility of native libraries.
- Installation method, entitlements, and runtime configuration.

When a game fails to launch, first check that the selected Java runtime matches the game's requirements. Also verify the renderer and native-library configuration before assuming that the launcher itself is broken.

## Troubleshooting and bug reports

When opening an issue, include enough technical information to reproduce or understand the problem:

1. Cerulean version, release, or commit.
2. Device model and iOS/iPadOS version.
3. Minecraft version and mod loader, if applicable.
4. Selected Java runtime.
5. Selected renderer or graphics backend.
6. The relevant launcher log or crash report.
7. The steps that led to the issue.

Please remove account credentials, access tokens, session identifiers, and other private information before posting logs. Do not share passwords or authentication data in public issues.

## Contributing

Contributions, bug reports, and focused improvements are welcome. Before submitting a change:

1. Describe the problem or improvement clearly.
2. Keep the change focused and explain its impact.
3. Include relevant build or test information.
4. Mention device and OS versions when runtime behavior is affected.
5. Preserve upstream license notices and attribution.
6. Do not add copyrighted game assets, private credentials, or unrelated generated files.

If a change is based on Air, Amethyst, or another upstream project, identify that origin where appropriate and retain the required notices.

## Credits and acknowledgements

Cerulean is developed with help from the **Air** and **Amethyst** launcher projects. Their existing work, ideas, components, and technical approaches contribute to the foundation from which Cerulean is developed. The Cerulean project adapts and builds on relevant upstream work while maintaining its own project-specific integration and modifications.

We acknowledge the developers and contributors behind Air, Amethyst, and the other libraries and tools used by this repository. Their work makes it possible for projects such as Cerulean to continue exploring Minecraft Java Edition on iOS/iPadOS.

All upstream code remains subject to its original license. This README does not replace the license terms or attribution notices supplied by upstream projects. Refer to [LICENSE](LICENSE), submodule metadata, and individual dependency license files for the applicable details.

## Disclaimer

Cerulean is an independent, community-developed project. It is not affiliated with, endorsed by, or officially supported by Mojang Studios, Microsoft, Air, or Amethyst. Minecraft is a trademark of its respective owner. Use of third-party components is subject to their respective licenses and terms.

---

**Repository:** https://github.com/Eymen1711/Cerulean-
