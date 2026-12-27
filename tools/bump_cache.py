#!/usr/bin/env python3
"""bump_cache.py <коммит до push>: поднимает ?v= у изменённых файлов сайта.

Если версию уже подняли вручную, второй раз не поднимает.
"""
import pathlib, re, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent


def git(*args):
    return subprocess.run(['git', '-C', str(ROOT), *args], check=True,
                          capture_output=True).stdout.decode('utf8')


def main(before):
    changed = [f for f in git('diff', '--name-only', before, 'HEAD', '--', 'web').split('\n') if f]
    if not changed or 'web/sw.js' in changed:
        return  # sw.js уже пересобрали вручную
    index = ROOT / 'web/index.html'
    html = index.read_bytes().decode('utf8')
    old = git('show', f'{before}:web/index.html')
    for f in changed:
        ref = re.compile(r'(["\'](?:\./)?' + re.escape(f[len('web/'):]) + r'\?v=)(\d+)')
        now, was = ref.search(html), ref.search(old)
        if now and was and now[2] == was[2]:
            html = ref.sub(lambda m: m[1] + str(int(m[2]) + 1), html)
    index.write_bytes(html.encode('utf8'))
    subprocess.run([sys.executable, str(ROOT / 'tools/sync_sw.py')], check=True)


if __name__ == '__main__':
    main(sys.argv[1])
