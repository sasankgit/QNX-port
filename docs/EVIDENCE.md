# Evidence of QNX use

Target for the demo is QNX OS 8.0 x86_64 in VirtualBox (vm2), built from Windows with QNX SDP 8.0 and `qcc -Vgcc_ntox86_64`.

Capture the cross-build output and the VM's `uname -a`. For the resource manager demo, capture `cat /dev/plc/temperature` before and after a value change on the simulator. Then write a value from QNX and show the new value on Windows. Capture a failed read after stopping the simulator to verify the `EIO` behavior.

See [README.md](../README.md#evidence-of-qnx-use) for the QNX-specific source and build files available so far. Build and runtime evidence is pending.
