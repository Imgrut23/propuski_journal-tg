#!/usr/bin/env python3
"""Проверяет app/assets/schedule.json. Код выхода 1, если есть ошибки."""
import json, pathlib, re, sys

GROUPS = {'4501', '4502', '4503'}
DAYS = {'mon', 'tue', 'wed', 'thu', 'fri', 'sat'}
WEEKS = 18  # как в xls2sched.py
TIME = re.compile(r'([01]?\d|2[0-3])\.[0-5]\d–([01]?\d|2[0-3])\.[0-5]\d')


def check(data):
    errors, seen = [], set()
    for e in data:
        where = f"{e.get('g')} {e.get('d')} неделя {e.get('w')}"
        if e.get('g') not in GROUPS:
            errors.append(f'{where}: неизвестная группа')
        if e.get('d') not in DAYS:
            errors.append(f'{where}: неизвестный день')
        if not isinstance(e.get('w'), int) or not 0 <= e['w'] < WEEKS:
            errors.append(f'{where}: неделя вне семестра')
        key = (e.get('g'), e.get('d'), e.get('w'))
        if key in seen:
            errors.append(f'{where}: день записан дважды')
        seen.add(key)
        if not e.get('p'):
            errors.append(f'{where}: день без пар')
        for p in e.get('p', []):
            if any(not isinstance(p.get(k), str) for k in ('t', 'n', 'time', 's', 'i')):
                errors.append(f'{where}: в паре не хватает полей')
                continue
            if not TIME.fullmatch(p['time']):
                errors.append(f"{where}: странное время «{p['time']}»")
            if not p['s'].strip():
                errors.append(f'{where}: пара без названия')
    for g in sorted(GROUPS - {e.get('g') for e in data}):
        errors.append(f'Нет расписания группы {g}')
    return errors


if __name__ == '__main__':
    path = pathlib.Path(__file__).resolve().parent.parent / 'app/assets/schedule.json'
    found = check(json.loads(path.read_text(encoding='utf8')))
    print('\n'.join(found[:50]) or 'Расписание в порядке')
    sys.exit(1 if found else 0)
