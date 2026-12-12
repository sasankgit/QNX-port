# plcfs for QNX

This project ports [libplctag](https://github.com/libplctag/libplctag) to QNX OS 8.0. The demo target is an x86_64 QNX guest in VirtualBox (vm2). The build uses QNX SDP 8.0 and the `qcc` driver. The resource manager and demo are pending cross-build verification. See [project status](docs/STATUS.md).

## 1. Cross-build the library on Windows

The scripts require PowerShell, CMake, Ninja, and Python 3 on PATH. Run these commands in **Command Prompt** so the PowerShell build inherits the SDP environment:

```bat
cd /d N:\dev-stuff\QNX\plcfs-qnx
call "C:\Users\NEVERLOS\qnx800\qnxsdp-env.bat"
powershell -NoProfile -ExecutionPolicy Bypass -File .\build_qnx.ps1
```

The build fetches the [v2.7.3 ZIP](https://github.com/libplctag/libplctag/releases/tag/v2.7.3) into `upstream/` if needed, checks its SHA-256, and applies the numbered patches in a separate build directory. To fetch without building, run `powershell -NoProfile -ExecutionPolicy Bypass -File .\fetch_upstream.ps1`. A successful build prints the location of the static archive, shared library, and public header. For an AArch64 little-endian build, append `-Architecture aarch64le` to the build command.

## Evidence of QNX use

- [cmake/qnx.cmake](cmake/qnx.cmake) selects QNX OS 8.0, the SDP sysroot, and the QNX GCC variant.
- [porting/libplctag-qnx.cmake](porting/libplctag-qnx.cmake) selects the POSIX platform source, enables QNX headers, and links QNX's socket library.
- [patches](patches) records the changes against the pinned release. See [docs/EVIDENCE.md](docs/EVIDENCE.md) for what to capture when running the demo.

## Licensing

Project code uses MPL-2.0. Patches to libplctag use upstream's dual MPL-2.0 or LGPL-2.0-or-later terms. The upstream notices and licenses are in [THIRD_PARTY_LICENSES](THIRD_PARTY_LICENSES).
