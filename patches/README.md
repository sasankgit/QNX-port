# libplctag v2.7.3 patches

Apply in filename order with `patch -p1` from a clean v2.7.3 source tree. The Windows build script does this automatically.

1. `0001-qnx-cmake-platform.patch` routes the QNX build to this project's platform configuration. The generic Unix branch supplies `pthread` as a separate library. QNX's pthread functions are in libc, and its networking functions need `libsocket`.
2. `0002-qnx-random-source.patch` adds `__QNXNTO__` to the platform-specific random helper. It uses the QNX random service's `/dev/urandom` entry when present. The fallback supplies non-cryptographic variation for reconnect backoff, scheduling, and connection identifiers on images without that service.

These patches use MPL-2.0 OR LGPL-2.0-or-later.
