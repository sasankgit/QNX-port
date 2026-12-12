# Reuse libplctag's POSIX code. QNX provides pthread APIs in libc and
# socket APIs in libsocket. _QNX_SOURCE exposes the socket extensions.
set(PLATFORM_SHIM_PATH "${CMAKE_CURRENT_SOURCE_DIR}/src/platform/posix")
set(POSIX TRUE)
set(EXTRA_LINKER_LIBS socket)
add_compile_definitions(_QNX_SOURCE)
