#!/usr/bin/env python3
"""Конвертер расписания (xls/xlsx формата «РАСПИСАНИЕ УЧЕБНЫХ ЗАНЯТИЙ») в записи для дневника:
   [группа, день, неделя, [[тип, "N пара", время, предмет, детали], ...]]"""
import sys, re, json, openpyxl

DAYS = ['mon','tue','wed','thu','fri','sat']
TIMES = {1:'8.30–<br/>9.50',2:'10.00–<br/>11.20',3:'11.30–<br/>12.50',
         4:'14.20–<br/>15.40',5:'15.50–<br/>17.10',6:'17.20–<br/>18.40'}
FIRST_COL, WEEKS = 5, 18          # колонка E = неделя 0 (31 августа), недель в семестре 18

def kind(subj, det):
    t = (subj+' '+det)
    if re.search(r'Лекция', t): return 'Лекция'
    if re.search(r'Диф\.?\s*зач[её]т', t, re.I): return ''
    if re.search(r'Зач[её]т', t, re.I): return ''
    if re.search(r'т\.\s*[\d.,\-/\s]*\s*с(?=[\s А-ЯЁ<]|$)', t) or re.search(r'\sс\s+[А-ЯЁ]', det): return 'Семинар'
    if re.search(r'т\.\s*[\d.,\-/\s]*\s*пр(?=[\s А-ЯЁ<]|$)', t): return 'Практика'
    return ''

def cell_to_lesson(raw, pair):
    s = str(raw).replace('\r','')
    lines = [re.sub(r'[ \t\u00a0]+',' ',x).strip() for x in s.split('\n') if x.strip()]
    if not lines: return None
    subj, det = lines[0], '<br/>'.join(lines[1:])
    return [kind(subj, det), f'{pair} пара', TIMES[pair], subj, det]

def parse(path):
    wb = openpyxl.load_workbook(path, data_only=True)
    ws = wb.worksheets[0]
    # объединённые ячейки (потоковые лекции на все группы): значение лежит только в левой верхней ячейке
    merged = {}
    for mr in ws.merged_cells.ranges:
        top = ws.cell(mr.min_row, mr.min_col).value
        for rr in range(mr.min_row, mr.max_row+1):
            for cc in range(mr.min_col, mr.max_col+1):
                merged[(rr,cc)] = top
    def val(r, c):
        return merged[(r,c)] if (r,c) in merged else ws.cell(r,c).value
    out = {}        # group -> day -> week -> [lessons]
    day = -1
    for r in range(1, ws.max_row+1):
        a = ws.cell(r,1).value
        if a and re.sub(r'\s','',str(a)).upper() in ('ПОНЕДЕЛЬНИК','ВТОРНИК','СРЕДА','ЧЕТВЕРГ','ПЯТНИЦА','СУББОТА'):
            day += 1
        g = ws.cell(r,3).value
        if day < 0 or g is None or not re.fullmatch(r'\d{4}', str(g).strip()): continue
        # номер пары — в первой строке тройки (колонка B)
        k = r
        while ws.cell(k,2).value is None or not isinstance(ws.cell(k,2).value,(int,float)):
            k -= 1
            if k < 1: break
        pair = int(ws.cell(k,2).value)
        g = str(g).strip()
        for w in range(WEEKS):
            v = val(r, FIRST_COL+w)
            if v in (None, '', 0, '0'): continue
            les = cell_to_lesson(v, pair)
            if les: out.setdefault(g,{}).setdefault(day,{}).setdefault(w,[]).append(les)
    return out

def entries(parsed, groups=None):
    res = []
    for g in sorted(parsed):
        if groups and g not in groups: continue
        for d in range(6):
            for w in range(WEEKS):
                ls = sorted(parsed[g].get(d,{}).get(w,[]), key=lambda x:int(x[1].split()[0]))
                res.append([g, DAYS[d], w, ls])
    return res

if __name__ == '__main__':
    p = parse(sys.argv[1])
    json.dump(entries(p), open(sys.argv[2],'w'), ensure_ascii=False)
    print({g: sum(len(l) for dd in p[g].values() for l in dd.values()) for g in p})
