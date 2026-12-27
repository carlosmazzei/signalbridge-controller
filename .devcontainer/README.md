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