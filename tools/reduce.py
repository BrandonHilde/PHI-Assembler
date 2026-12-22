#!/usr/bin/env python3
"""reduce.py FILE.asm [-o OUT] [--seconds 50]: a smaller program that NASM and phiasm still make differently.

Takes lines out, a big piece at a time and then smaller ones, for as long as both take what's left and
their bytes differ. With --length only a difference in length counts.
"""
import argparse, concurrent.futures as cf, os, subprocess, tempfile, time

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PHIASM = os.path.abspath(os.environ.get('PHIASM', os.path.join(HERE, 'build/macos/phiasm')))


def out(tool, folder, name):
    p = subprocess.run([*tool, '-f', 'bin', '-o', f'{folder}/{name}', f'{folder}/i.asm'], cwd=folder, capture_output=True)
    return open(f'{folder}/{name}', 'rb').read() if p.returncode == 0 else None


def main():
    a = argparse.ArgumentParser()
    a.add_argument('file')
    a.add_argument('-o', default='')
    a.add_argument('--seconds', type=float, default=50)
    a.add_argument('--length', action='store_true')
    o = a.parse_args()

    def differs(lines):
        with tempfile.TemporaryDirectory() as folder:
            open(f'{folder}/i.asm', 'w').write('\n'.join(lines) + '\n')
            mine = out([PHIASM], folder, 'p')
            if mine is None:
                return False
            theirs = out(['nasm', '-w-all'], folder, 'n')
            return theirs is not None and (len(mine) != len(theirs) if o.length else mine != theirs)

    lines = [l for l in open(o.file, errors='surrogateescape').read().split('\n') if l.split(';')[0].strip()]
    if not differs(lines):
        print('they make the same of it')
        return
    stop, size = time.time() + o.seconds, max(1, len(lines) // 4)
    with cf.ThreadPoolExecutor(6) as pool:
        while time.time() < stop:
            at, some = len(lines), False
            while at > 0 and time.time() < stop:
                tries = [(max(0, e - size), e) for e in range(at, max(0, at - 6 * size), -size)]
                good = next((t for t, ok in zip(tries, pool.map(lambda t: differs(lines[:t[0]] + lines[t[1]:]), tries)) if ok), None)
                if good:
                    del lines[good[0]:good[1]]
                    at, some = good[0], True
                else:
                    at = tries[-1][0]
            if size == 1 and not some:
                break
            size = max(1, size // 2) if not some else size
    text = '\n'.join(lines) + '\n'
    if o.o:
        open(o.o, 'w').write(text)
    print(f'{len(lines)} lines')
    if len(lines) < 60:
        print(text)


if __name__ == '__main__':
    main()
