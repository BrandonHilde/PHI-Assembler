# PHI Assembler

`phiasm`, an x86 assembler written in [PHI](https://github.com/BrandonHilde/PHI), for PHI. It reads the assembly
PHI's compiler writes, which is NASM's language, and makes the same bytes NASM does, so that building a PHI
program can need nothing but PHI.

**Where it is:** it assembles everything PHI builds today, for 16, 32 and 64 bits: programs, kernels, boot sectors
and compiled libraries. An option for it in `phi` is written, and in no release yet. [Plan.md](Plan.md) has the
stages, how it works, and how it's checked.

```
phiasm -f bin -o program.bin program.asm
phiasm -f elf64 -o library.o -l library.lst library.asm
```

| Option | |
|---|---|
| `-f bin`, `elf32`, `elf64` | a flat file, or an object |
| `-o FILE` | what to write |
| `-l FILE` | a listing: each line with its place and its bytes |
| `-d NAME=VALUE` | a `%define` from outside |
| `--all-errors` | every mistake, and not only the first 50 |

NASM's `-O` options are taken and do nothing: jumps are always as short as NASM's default makes them. What `phiasm`
doesn't know is an error with its line, never a guess. A word alone on a line that it doesn't know is a label, as
in NASM, and gets a warning.

It has about 1,400 instructions: the general and system ones, x87, SSE to SSE4.2, AES and SHA, and everything with a
VEX prefix (AVX, AVX2, FMA, F16C, BMI1 and BMI2). It has no AVX-512, AMX or XOP, no `%include`, no `struc`, and no
`%define` with arguments.

## Building it

It takes PHI 1.2.1 and, until it can assemble itself, NASM (or on a Mac, Apple's Command Line Tools):

```
./build.sh              # build/macos/phiasm, or ./build.sh linux64 and so on; PHI= says where phi is
```

## Checking it

```
tools/test.py           # its own tests, against what NASM 3.02 made of them
tools/broken.py         # text broken at random: it may not crash, hang, or differ from NASM where both take it
tools/forms.py          # every instruction with many operands, against NASM
tools/check.py FILE...  # any .asm files, against NASM
tools/jumps.py 0 500    # programs made at random of jumps that are only just short, or only just not, against NASM
```

Licensed under the [Apache License 2.0](LICENSE), as PHI is.
