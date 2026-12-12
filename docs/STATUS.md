# Status

- [x] Verify the release and license terms, and check the Windows host tools and QNX SDP installation.
- [x] Prepare the pinned source fetch, QNX CMake toolchain, porting configuration, and initial patches.
- [ ] Verify the QNX x86_64 library cross-build using the output from the user. Resolve additional build errors if any appear.
- [ ] Check whether `ab_server` builds on Windows and can support a live demo. Provide the Python Modbus TCP fallback if it cannot.
- [ ] Cross-build and run the libplctag read/write smoke test on vm2.
- [ ] Cross-build `plcfs` and verify file reads, writes, invalid input, and the disconnected PLC error on vm2.
- [ ] Verify the demo timing and finish the codelab and evidence notes from actual output.

The QNX x86_64 and aarch64le builds and Windows simulator build are pending. The release contains an `ab_server` CMake target with a Windows platform branch.
