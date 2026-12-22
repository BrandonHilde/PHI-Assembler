#!/bin/sh
# Builds phiasm for a target (macos, linux, linux64, windows or windows64) into build/TARGET.
# PHI is the compiler to use, if it isn't the `phi` on the PATH.
exec "${PHI:-phi}" build src/phiasm.phi --target "${1:-macos}" -o "build/${1:-macos}"
