# DevContainer Configuration

This devcontainer provides a complete development environment for the Pico SignalBridge Controller project including:

## Development Tools
- **Build System**: CMake, Make
- **Compilers**: GCC, ARM GCC toolchain
- **Debuggers**: GDB (multiarch), OpenOCD
- **Code Quality**: Uncrustify, Cppcheck, Flawfinder
- **Documentation**: Doxygen

## Testing & Coverage
- **CMocka Test Framework**: Modern C testing with powerful mocking capabilities
- **Coverage Tools**: LCOV, gcovr for HTML reports
- **Test Runners**: CTest integration
- **Mock Framework**: Hardware abstraction layer mocks

## Libraries & Submodules
- **Pico SDK**: Raspberry Pi Pico development SDK
- **FreeRTOS Kernel**: Real-time operating system
- **CMocka**: Unit testing framework for C with mocking support
- **TinyUSB**: USB device/host stack (via Pico SDK)

## VS Code Extensions
- C/C++ IntelliSense and debugging
- CMake Tools integration
- Python
- Doxygen comment generation
- Uncrustify formatting
- SonarLint and C/C++ lint
- Hex editor
- GitHub Copilot and ChatGPT

## Quick Commands
Access via Command Palette (Ctrl+Shift+P) -> "Tasks: Run Task":

- **Initialize Submodules** / **Update Submodules**
- **CMake Configure**
- **Generate Documentation** - Doxygen HTML docs
- **uncrustify** - format current file
- **uncrustify all C/C++ files** - format entire codebase
- **Run Cppcheck (Full Analysis)**, **(Quick Check)** and **(Single File)**

Build, test and coverage run from the terminal with CMake presets:

```bash
cmake --preset pico-release && cmake --build --preset pico-release
cmake --preset host-tests && cmake --build --preset host-tests && ctest --preset host-tests
cmake --build --preset host-tests-coverage
```

## Getting Started
1. Open project in VS Code with DevContainers extension
2. Container builds automatically with all dependencies
3. Run `Tasks: Initialize Submodules` if needed
4. Start coding with full IntelliSense support!

## Rebuild and pinned APT versions

In CI (`.github/workflows/build-all.yml`) the image is rebuilt and pushed to
GHCR only when a file baked into it changes: `Dockerfile`, `dependencies.json`
or `resolve-dependencies.jq`. Otherwise the jobs reuse the published
`devcontainer-embedded-debian:latest` image; Docker layers are cached between
rebuilds. Changes to `post-create.sh` or `install_misra_addon.sh` run from the
checkout and only trigger the firmware and quality jobs. To force a rebuild,
run the workflow manually with **rebuild_devcontainer** enabled.

`dependencies.json` pins exact Debian package versions. The Docker build fails
if a pinned version is no longer available in the configured Trixie repositories.
A `Version ... was not found` error means the manifest needs an update; it is
not a VS Code or Docker startup failure. Security updates can replace older
versions in these repositories.

Refresh the package lists in a working Trixie container, then run the existing
updater from the repository root and inspect the manifest diff:

```sh
sudo apt-get update
.devcontainer/update-dependencies.sh --no-backup
```

The updater needs `jq`, Python and APT, already included in the development
image. It uses the container's package candidates, not packages from macOS.
A package pin can be a string shared by all architectures or an object with
`arm64` and `amd64` versions. The updater preserves entries for other architectures;
the image build fails if its architecture has no pinned version.
Validate the resulting image before retrying **Dev Containers: Rebuild Container**:

```sh
docker build --progress=plain -t signalbridge-devcontainer .devcontainer
```

The `uncrustify` pin is split by architecture because its Debian binary
rebuild version differs between ARM64 and AMD64. Exact version pins against
changing repositories do not provide historical reproducibility; that
requires a Debian snapshot repository as well.

## Running the CI checks without CI

`scripts/run_checks_docker.sh` builds this image and runs, inside it, the
formatting check, release firmware build, Cppcheck/MISRA and host tests. It
needs Docker and initialized submodules. The repository is mounted read-only and
copied into the container, so local build directories are not touched.

```sh
git submodule update --init --recursive
scripts/run_checks_docker.sh
```

Behind a TLS-intercepting proxy (for example a cloud agent session), also set
`EXTRA_CA_CERT` to the proxy CA bundle. The build needs access to
`deb.debian.org`, and the checks clone picotool and Cppcheck addons from GitHub.
