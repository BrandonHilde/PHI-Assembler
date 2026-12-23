# PHI Assembler: the plan

Written 2026-12-22, and kept up to date as it's built. Stages 1 to 4 are done: see [The order](#the-order).

PHI's compiler writes x86 assembly as text and runs NASM to turn it into machine code. PHI Assembler
(the command is `phiasm`) does NASM's part, and is itself a PHI program. NASM stays: which of the two
a build uses is an option.

## What it's for

- **Building a PHI program with nothing but PHI.** On Linux and Windows, NASM is the only outside tool a
  program's build needs: there's no linker and no C library. With `phiasm` in PHI's `.zip`, someone
  unpacks it and builds programs. (QEMU is still what runs a kernel on a computer.)
- **PHI OS.** NASM doesn't run there. An assembler written in PHI can, and PHI can't build programs on
  PHI OS without one.
- **Self-hosting.** A compiler written in PHI needs an assembler. This is the first of its parts.
- **Quicker builds.** NASM is most of a big program's build (the figures are below).

What it doesn't change: the compiler is still C# and needs .NET (inside the release's `phi`), and a macOS
program is still assembled and linked by Apple's clang. Each is a later piece of work.

## Decisions

1. **It's written in PHI, with the standard library only.** In C# it could have been part of `phi` itself,
   but then it couldn't run on PHI OS, and self-hosting would mean writing it again.
2. **It reads NASM's language**, as much of it as PHI uses. The compiler, the runtime (`lib/x86_*`,
   `lib/boot`) and everyone's `asm.` and `x64.` blocks are already written in it, so none of them change.
3. **It makes the same bytes as NASM.** Not just a program that works: the same file. Then every program
   PHI has ever built is a test, a wrong answer is found at its first byte, and changing assembler can't
   change what a program does.
4. **It takes NASM's options** (`-f`, `-o`, `-l`, `-d`), so `phi` runs either the same way.
5. **It never hands over to NASM quietly.** What it can't assemble is an error with the file, the line, what
   it didn't know, and that `--assembler nasm` builds it.
6. **It's x86 only at first** (16, 32 and 64 bits), which is what NASM does for PHI. ARM is in
   [Later](#later).
7. **Its instruction table is written from Intel's and AMD's manuals**, not copied from NASM's. NASM is
   run to check against, and never needed by anyone using `phiasm`.

## What PHI needs from it

Counted on 2026-12-22 in 1,913 `.asm` files that builds on the Mac had left since 9 December: PHI's tests,
the library, PHI OS and its browser, and PHI Media. That's 24.4 million lines, with many programs in
there more than once.

**Instructions.** 302 different ones, in about 700 forms (an instruction with one set of operand kinds).

| Kind | How many |
|---|---|
| general and system | 125 |
| SSE to SSE4.2, those with an `xmm` operand | 135 |
| x87 floating point | 42 |
| AVX | none |

The commonest 50 are 98.3% of all that's written, and the commonest 100 are 99.7%.

**Data and layout.** `db` `dw` `dd` `dq`, `times`, `align` (with and without `db 0`), `equ`, `bits`, `org`,
`section` (with `follows=`, `align=` and `progbits alloc exec nowrite`), `global`, `extern`,
`default rel`, `[map symbols FILE]`, `$` and `$$`, labels that start with a dot (717 in the runtime), `rel` addresses,
`dword`/`near`/`short`, and `o32`.

**Macros**, nearly all in the runtime: `%macro` with a count or a range (`1-4`), `%0` and `%1`, `%1` joined
to a name (`phi_imp_%1`), `%unmacro`, `%ifmacro`, `%ifnmacro`, `%if` with `||`, `&&` and comparisons,
`%ifdef`, `%ifndef`, `%else`, `%define` of a plain value, `%assign`, `%rep`, `%defstr`. There's no
`%include`, no `%define` that takes arguments, and no `struc`.

**What it writes**, and what in PHI reads it:

| Output | Asked for by | Read by |
|---|---|---|
| a flat file, headers and all | every program, kernel and boot sector (`Builder.Assemble`) | the system, or the disk image |
| ELF objects, 32 and 64 bits | `phi build --library` (`Builder.cs`) | `ElfObject.ReadInto`, which makes the `.philib` |
| a listing (`-l`) | `phi test`'s "where it was", `phi profile` | `AddressMap` in `Profiler.cs` |
| a map of the labels | `--debug` on Windows | `Pdb.ReadMap` |
| `TIMES value -N is negative` | a boot sector that's too big | `Builder.Assemble`, for its own message |

**`asm.` blocks** can hold any instruction NASM knows, so a program of someone else's may use one PHI never
writes itself. Stage 6 is for those.

## How long NASM takes

NASM 3.02 on the M1 Mac, a few at once, so the times are rough:

| Program | Lines | `-O1` | `-Ox`, the default |
|---|---|---|---|
| vectorlib's tests, linux64 | 35,551 | 0.25 s | 1.4 s |
| a PHI test, Windows | 93,313 | 0.64 s | 12 s |
| weblib's `use` test, linux | 135,602 | 2.7 s | 12 s |
| the browser, linux64 | 909,277 | 14 s | about 29 minutes (noted 2026-12-19, not timed again) |

`-Ox` makes each jump as short as it can by assembling the whole file again until nothing changes: the
first row's took 29 of those passes, and bigger programs take over 100. `phiasm` reads the text once or twice, and
goes round again over only the pieces whose size isn't settled.

**The goal:** `-Ox`'s bytes in less time than `-O1` takes, for each of these. It's a goal and not a promise
until stage 6 has timed it.

## How it works

```
text ─▶ macros ─▶ lines ─▶ instructions ─▶ pieces ─▶ layout ─▶ addresses filled in ─▶ a flat file or an object
                              ▲                                                     └▶ listing, map
                       instruction table
```

1. **Macros** (`macros.phi`): the text a line at a time, with macros written out. The text is kept in memory,
   since labels are named in it.
2. **Lines** (`lines.phi`, `values.phi`): a label, prefixes, a name, operands. A value is a number, or a label
   plus a number, or something to work out once the labels have places (`$ - $$`, `a - b`).
3. **Instructions** (`x86.phi`, `table.phi`): the table has a row of text for each form, such as
   `'add rm32 imm8s 83 /0 ib'`, read when it starts. (Tried with PHI 1.2.1: 800 rows build for every system but
   PHI OS, which wasn't tried, and the program starts, reads them and ends in about 2 ms.) The rows for one
   instruction are in the order NASM prefers them, since many can be written two ways: `mov eax, ebx` is
   `89 D8` and not `8B C3`.
4. **Pieces** (`code.phi`): code whose size is known goes straight into its section's bytes. What isn't
   settled (a jump to a label further on, a number that depends on one, an `align`, a `times`) is
   a piece of its own, with its smallest size.
5. **Layout** (`code.phi`): go through the pieces in order, giving each an address and deciding its size
   afresh, until a pass changes nothing. In a pass, a label behind has this pass's address and a label ahead has
   the last pass's; in the first pass, a jump ahead is taken to be short. That's NASM's rule (see
   [below](#which-jumps-are-short)). After 1,000 passes that get no nearer to an end, about where NASM gives up,
   go on with pieces only allowed to grow. What still hasn't settled after 1,000 more is a mistake, given with its line.
6. **Writers** (`flat.phi`, `elf.phi`, `listing.phi`, `map.phi`).

None of these open files or print. `phiasm.phi` does that around them, so an editor or a PHI OS program can
use the assembler from inside itself, with text in and bytes or errors out.

**Memory:** the browser is 42 MB of text and 13 MB of code. The goal is under 200 MB for it (NASM takes
62 MB at `-O1`).

### NASM's habits that have to be matched

Each of these was seen in NASM 3.02's output, and each is easy to get wrong:

- `mov rax, 5` is written as `mov eax, 5`; `mov rax, -1` is the 7-byte form; a number past 32 bits is the
  10-byte one.
- `lea eax, [ebx*2]` is written as `[ebx+ebx]`, and `[ebp]` takes a zero byte.
- `add eax, 1000` has a form of its own for `eax`; `add eax, 5` uses the short number instead. `shl eax, 1`,
  `xchg eax, ebx` and `mov eax, [0x1234]` have short forms too.
- `align 8` in code is filled with `90`, one byte at a time.
- In an ELF object, an address is given from the start of its section, even a `global` label's. Only an `extern`
  one is given from the label.
- The parameters of a macro end at each comma that isn't in quotes or `{}`. Brackets don't keep one, so `m [a, b]`
  has two, and an empty one at the end isn't there.

### Which jumps are short

Which jumps end up short was the likeliest thing to get wrong, so it was tried before this was written, with a
model of the layout in Python and random programs of jumps, bytes and `align`:

| Rule | Programs | Not the same as NASM's |
|---|---|---|
| start short, and only ever grow | 3,000 | 50, all with an `align` between jumps |
| decide every jump again in each pass, as in step 5 | 18,000 | 1, which NASM gives up on |

A jump can become short again when code before an `align` grows, which is what the first rule misses. The one
program left is one where NASM goes round 1,005 times and stops with `unable to find valid values for all
labels`. `phiasm` builds that one, by step 5's last sentence.

The model had jumps only. What `phiasm` had to do besides, found by comparing NASM's passes with its own:

- **The first pass sets where the rest end up**, so a name that isn't known yet has to be taken as NASM takes it. As
  an instruction's number, it's the smallest there is (`add eax, LATER` is 3 bytes in that pass). In an address it's
  all 4 bytes. `later - later2` is a small number, since what isn't known cancels. `section.NAME.start` isn't known
  either.
- **An `equ` has the value it had when its line was last gone past**, so one used before its line is a pass behind.
- **`[rel 5]`** is one length in the first pass and another after it.
- **Over 100 passes is ordinary, and over 1,000 happens.** Making pieces only grow after 100 was wrong for 21 of 73
  programs of 1 to 3 MB, and after 1,000 for two of weblib's test programs, which take 1,408 and 1,519. NASM counts
  only the passes that get no nearer, and so does `phiasm`.

**Most of a pass is gone past.** PHI's own compiler, written in PHI, has 233,360 jumps for 64-bit Linux and takes 5,796
passes, and all but the second change some fifty of them. That's how NASM's rule goes in a big program: what has moved so
far in a pass keeps every jump after it long, so each pass settles only the next few. Deciding each one again came to 10 of
the 14.6 seconds it took. So the pieces are in stretches of up to 64, and each keeps how far it could be moved before one of
its jumps changed. A pass looks inside one only when it has moved further than that, or something its jumps go over has
another size. And an instruction that waits for a name (`[rdx + LATER]`) is as long in every pass after the first, unless
the name is an `equ` that depends on labels: a label's own number never matters to its length. The passes are the same ones,
with the same changes in each, and the program takes 2.1 s. `tools/jumps.py` compares: over 9,000 small programs and 400 of
8,000 to 40,000 lines gave what they did before, and every one that NASM can do is NASM's.

### Where NASM is not followed

`phiasm` refuses what NASM warns about and then loses or cuts short: code or data in `.bss`, `[byte ebx + 500]`,
memory with no size said (`inc [ebx]`), and `dd` with nothing after it. Other than that, where both take a program and
make different things of it, it's one of these, all found by `tools/broken.py`:

- **`-label` in a flat file**, with nothing for it to be taken away from. NASM leaves `org` out of it. `phiasm` gives
  the number it says.
- **Code before any `section` line in an object.** NASM puts `.text` after the other sections. `phiasm` puts it first.
- **`.name:` before any other label in an object.** NASM's symbol for it has the last label of the whole file in
  front. `phiasm`'s has nothing.

The last two change an object's bytes but not what a linker makes of it.

## In PHI

Small changes, in PHI's repository:

- `phi build --assembler phi` or `nasm`, on `run`, `test` and `fuzz` too, and `PHI_ASSEMBLER` for the same
  without typing it. NASM is the default until stage 7.
- `phi` looks for `phiasm` where `PHI_PHIASM` says, then beside itself, then on the `PATH`, as `Toolchain.cs`
  does for NASM. NASM is run from two places in `Builder.cs`; both go through one method that picks.
- `--assembler both` builds with each and compares, and a difference is an error naming the first line
  that differs. It's for testing, and it makes every test PHI has a test of the assembler.

## How it's checked

1. **The corpus.** `tools/gather.py` collects the `.asm` of PHI's own builds, each different one once.
   `tools/check.py` assembles each with both and compares the bytes. It's hundreds of megabytes, so it's
   gathered on each computer and isn't in git.
2. **Every form in the table**, with operands made up from a seed, in every size of code it's allowed in, by the
   thousand in one file. This finds what the corpus doesn't happen to use.
3. **Random layouts**, as in [Which jumps are short](#which-jumps-are-short), with `phiasm` in the model's place
   and with `times` and numbers that depend on labels as well.
4. **Mistakes:** a test for each error's words and line. And text broken at random, which must end in an
   error and never a crash or a hang.
5. **Itself.** `phiasm` built with NASM, and `phiasm` built with that one, must be the same file.
6. **PHI's own checks** with `--assembler phi`: `phi test` for every system, `phi fuzz code`, `numbers` and
   `objects`, the library's suites, PHI OS's tests.

NASM 3.02 is the one compared with. Another version may choose differently, so the scripts check it first.

## The order

Each stage ends with something that can be shown to work.

| Stage | What | Done when |
|---|---|---|
| 0. The checker | the corpus, `check.py`, the survey above as a script | the corpus covers every test on every x86 system |
| 1. First programs (done) | macros, lines, values, data, sections, layout, and the commonest 50 instructions | a hello program for linux and linux64 is the same file as NASM's, and runs |
| 2. Ordinary programs (done) | the rest of 32- and 64-bit code, x87 and SSE; errors with their lines | every Linux and Windows program in the corpus is the same, the browser among them |
| 3. Kernels (done, but for starting PHI OS) | 16-bit code, far jumps, control registers, `lgdt`, `o32`; boot sectors | every kernel and 16-bit program is the same, and PHI OS starts |
| 4. Libraries and debugging (written; the `phi` end is checked in stage 5) | ELF objects, the listing, the map | every `.philib` and `.pdb` is the same, and `phi test` says where a hung program was |
| 5. In `phi` | `--assembler`, and `both` | all of [How it's checked](#how-its-checked) passes on Linux, Windows and the Mac |
| 6. Speed, and other people's code | timing and memory; AVX, AVX2, FMA, BMI (done), AES, SHA and the rest of the general instructions, for `asm.` blocks | the goals above are met, or the plan says by how much not; the form tests cover the new ones |
| 7. In a release | `phiasm` in each system's `.zip`; PHI's README, getting-started and architecture pages; the default | a computer with neither NASM nor .NET builds and runs a program from the `.zip` |
| 8. On PHI OS | `PHIASM.BIN`: 8.3 names, 32 bits, a program's memory there | PHI OS assembles a program and runs it |

**What's been checked** (2026-12-22, NASM 3.02 at `-Ox`, on the M1 Mac):

| | |
|---|---|
| programs, kernels and boot sectors up to 9.5 MB of text | 1,903, all the same |
| the 10 larger ones, 12 to 42 MB, PHI OS's browser among them | all the same. NASM takes up to half an hour for one of them |
| objects from building six of the code library's libraries | 18, all the same |
| listings and maps of a sample of the programs | 292, all the same but for macros' lines, which are shown filled in |
| AVX and the rest with a VEX prefix: operands each row takes, and near misses, in all three modes | 42,855 lines NASM takes (older instructions among them): none with other bytes |
| all of NASM's 1,250 or so names that start with `v`, and BMI's, with 209 sets of operands, 64 bits | 3,526 the same, none with other bytes. Every form NASM gives a VEX prefix is there; it gives 1,939 an EVEX one, and `phiasm` refuses those |
| instructions that are a word alone, 16, 32 and 64 bits | the 260 NASM has are the same or refused. 100 of them had been taken for labels, with no bytes and no error |
| a PHI program with AVX2 in an assembly block, for Linux and Windows, 32 and 64 bits | the same programs as with NASM; the two for Linux run (in QEMU) |
| instructions with many operands, 16, 32 and 64 bits | 50,767 lines NASM takes: none with other bytes; 8,874 refused, about half of them for memory with no size said, and others for a size that isn't the instruction's (`addpd xmm0, dword [ebx]`) |
| `phiasm` built by `phi` with `phiasm` as its NASM (`PHI_NASM`), for Linux and Windows, 32 and 64 bits | the same four programs as with NASM |

Stage 1 has layout in it on purpose: everything after it depends on NASM's jumps being matched.

## What could go wrong

- **A layout NASM ends at that this doesn't.** Jumps agree in the model; numbers that depend on labels
  haven't been tried. If a program differs, look at what NASM does and do the same if it's simple. If it isn't,
  that program is checked by running it, and it's written down here.
- **PHI is missing something it needs.** It's a new kind of program for PHI: mostly text and tables. What it
  shows up is fixed in PHI, or noted there, and not worked around quietly.
- **A bug in PHI hides one in the assembler**, since each builds the other. NASM stays as the outside check, and
  stays in the tests after `phiasm` is the default.
- **An antivirus takes it for something harmful.** Windows' Defender has done that to a build's output before
  (`Builder.Assemble` has a message for it). Try the Windows `.zip` on the real PC before a release.

## Later

- **ARM**, in place of `clang -c` for macOS programs. PHI's `MacPlan.md` has measured it: 146 instructions,
  and a Mach-O object to write. Linking and signing would still be Apple's, so on a Mac it doesn't
  free PHI of the Command Line Tools. It matters once there's an ARM PHI OS.
- **Instructions without text:** a compiler written in PHI could hand them straight to the assembler, with no text
  written and read again.
- **A disassembler** from the same table.
- **AVX-512**, if someone needs it: another prefix (EVEX), 32 registers, masks, and one-byte offsets that count in
  bigger steps. NASM uses that prefix for a few AVX instructions too (`vpextrb al, xmm1, 5`, `vpsllw xmm0, [ebx], 5`),
  and those are refused until then. So are `{vex}` and `{evex}` before an instruction.

## For Brandon to decide

Neither holds up stage 0.

1. **When it becomes the default.** Suggested: the first release ships it as an option, and the next one makes it
   the default, once people have used it.
2. **PHI's own documents.** `CONTRIBUTING.md` and `Plan.md` there say self-hosting, with this assembler in it,
   is on hold and not to be started. They should point here once work begins.
