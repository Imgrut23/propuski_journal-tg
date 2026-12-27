#!/usr/bin/env python3
"""Обновляет расписание приложения и сайта из .xlsx (разбор берётся из xls2sched.py).

Заменяются только группы, найденные в файле. На сайте меняется лишь
web/data/sched-groups.js (группы, которые там уже есть).
"""
import json, pathlib, re, subprocess, sys
from xls2sched import DAYS, entries, parse

ROOT = pathlib.Path(__file__).resolve().parent.parent


def plain(text):
    return text.replace('<br/>', '\n')


def main(path):
    rows = entries(parse(path))
    if not rows:
        sys.exit('В файле не найдено ни одной пары: проверьте формат расписания')
    groups = {r[0] for r in rows}

    app = ROOT / 'app/assets/schedule.json'
    data = [e for e in json.loads(app.read_text(encoding='utf8')) if e['g'] not in groups]
    for g, d, w, lessons in rows:
        if lessons:
            data.append({'g': g, 'd': d, 'w': w, 'p': [
                {'t': t, 'n': n, 'time': time.replace('<br/>', ''), 's': plain(s), 'i': plain(i)}
                for t, n, time, s, i in lessons]})
    data.sort(key=lambda e: (e['g'], DAYS.index(e['d']), e['w']))
    app.write_text(json.dumps(data, ensure_ascii=False, separators=(',', ':')), encoding='utf8')

    site = ROOT / 'web/data/sched-groups.js'
    text = site.read_text(encoding='utf8')
    start, end = text.index('['), text.rindex(']') + 1
    old = json.loads(text[start:end])
    on_site = {r[0] for r in old} & groups
    if on_site:
        new = [r for r in old if r[0] not in on_site] + [r for r in rows if r[0] in on_site]
        new.sort(key=lambda r: (r[0], DAYS.index(r[1]), r[2]))
        if new != old:
            body = json.dumps(new, ensure_ascii=False, separators=(',', ':'))
            site.write_text(text[:start] + body + text[end:], encoding='utf8')
            # сбросить кэш сайта
            index = ROOT / 'web/index.html'
            html = index.read_bytes().decode('utf8')
            html = re.sub(r'(data/sched-groups\.js\?v=)(\d+)',
                          lambda m: m[1] + str(int(m[2]) + 1), html)
            index.write_bytes(html.encode('utf8'))
            subprocess.run([sys.executable, str(ROOT / 'tools/sync_sw.py')], check=True)
    print('Обновлены группы:', ', '.join(sorted(groups)))


if __name__ == '__main__':
    main(sys.argv[1])
