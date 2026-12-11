"""Дописывает лабораторные в общий отчет СУБД Дениса по спецификациям labs/lrNN.py.
python3 -I build.py BASE.docx OUT.docx lr26 [lr27 ...]"""
import copy, importlib.util, os, re, shutil, subprocess, sys, tempfile, zipfile
from lxml import etree
from PIL import Image
W = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'
R = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships'
q = lambda t: '{%s}%s' % (W, t)
HERE = os.path.dirname(os.path.abspath(__file__))
T = dict(brk=741, head=742, hdr=743, results=749, task=750, p=751, intro=752, lcap=753, code=755,
         cont=778, img=782, fcap=783, qhead=884, q=885, a=886, concl=891)

def load_spec(name):
    sp = importlib.util.spec_from_file_location(name, os.path.join(HERE, 'labs', name + '.py'))
    m = importlib.util.module_from_spec(sp); sp.loader.exec_module(m); return m.LAB

def set_runs(p, parts):
    """parts: list of (text, bold) ; reuse rPr of first run (without b)"""
    runs = p.findall(q('r'))
    base = copy.deepcopy(runs[0].find(q('rPr')))
    for el in list(p):
        if el.tag != q('pPr'):
            p.remove(el)
    for text, bold in parts:
        r = etree.SubElement(p, q('r'))
        rp = copy.deepcopy(base)
        for b in rp.findall(q('b')):
            rp.remove(b)
        if bold:
            bb = etree.Element(q('b'))
            rp.insert(1 if rp.find(q('rFonts')) is not None else 0, bb)
        r.append(rp)
        t = etree.SubElement(r, q('t')); t.text = text
        t.set('{http://www.w3.org/XML/1998/namespace}space', 'preserve')
    return p

def add_br(p):
    r = etree.SubElement(p, q('r'))
    rp = p.find(q('pPr'))
    if rp is not None and rp.find(q('rPr')) is not None:
        r.append(copy.deepcopy(rp.find(q('rPr'))))
    b = etree.SubElement(r, q('br')); b.set(q('type'), 'page')

def build(base, out, labs, breaks, workdir):
    if os.path.exists(workdir):
        shutil.rmtree(workdir)
    with zipfile.ZipFile(base) as z:
        z.extractall(workdir)
    dpath = os.path.join(workdir, 'word/document.xml')
    tree = etree.parse(dpath); body = tree.getroot().find(q('body')); ch = list(body)
    tpl = {k: copy.deepcopy(ch[v]) for k, v in T.items()}
    for k in ('head', 'p', 'code', 'cont', 'img', 'fcap'):
        for x in tpl[k].iter(q('lastRenderedPageBreak')):
            x.getparent().remove(x)
    for x in list(tpl['head']):
        if x.tag in (q('bookmarkStart'), q('bookmarkEnd')):
            tpl['head'].remove(x)
    sect = body.find(q('sectPr'))
    relp = os.path.join(workdir, 'word/_rels/document.xml.rels')
    rels = etree.parse(relp); rroot = rels.getroot()
    rid_n = max(int(x.get('Id')[3:]) for x in rroot) + 1
    docpr = 100; bm_id = 900
    media = os.path.join(workdir, 'word/media'); os.makedirs(media, exist_ok=True)
    seq = []  # (key, kind, lab, info, element)
    tocs = []
    for spec in labs:
        n = spec['num']
        new = []
        def P(kind, el, key=None, info=None):
            new.append(el); seq.append((key, kind, n, info, el))
        P('brk', copy.deepcopy(tpl['brk']))
        h = copy.deepcopy(tpl['head'])
        r0 = h.find(q('r')); r0.find(q('t')).text = 'Лабораторная работа №%d' % n
        bname = '_Toc2470%d%02d' % (n, 1)
        bs = etree.Element(q('bookmarkStart')); bs.set(q('id'), str(bm_id)); bs.set(q('name'), bname)
        be = etree.Element(q('bookmarkEnd')); be.set(q('id'), str(bm_id)); bm_id += 1
        r0.addprevious(bs); r0.addnext(be)
        P('head', h, 'Лабораторная работа №%d' % n)
        tocs.append((n, bname))
        for lab, val in [('Номер учебной группы: ', 'РС02-23'), ('Дата выполнения работы: ', spec['date']),
                         ('Тема работы: ', spec['theme']), ('Цель работы: ', spec['goal']),
                         ('Задание: ', spec['task']), ('Оснащение работы: ', spec['equip'])]:
            P('hdr', set_runs(copy.deepcopy(tpl['hdr']), [(lab, True), (val, False)]), lab + val)
        P('results', copy.deepcopy(tpl['results']), 'Результаты выполнения работы:')
        lnum = 0
        for blk in spec['blocks']:
            kind = blk[0]
            if kind == 'task':
                P('task', set_runs(copy.deepcopy(tpl['task']), [(blk[1] + ' ', True), (blk[2], False)]), blk[1] + ' ' + blk[2])
            elif kind in ('p', 'intro'):
                P(kind, set_runs(copy.deepcopy(tpl[kind]), [(blk[1], False)]), blk[1])
            elif kind == 'listing':
                lnum += 1
                cap, lines = blk[1], blk[2]
                P('lcap', set_runs(copy.deepcopy(tpl['lcap']), [('Листинг %d – %s' % (lnum, cap), False)]), 'Листинг %d – %s' % (lnum, cap), (lnum,))
                for i, line in enumerate(lines):
                    if (n, lnum, i) in breaks:
                        add_br(new[-1])
                        P('cont', set_runs(copy.deepcopy(tpl['cont']), [('Продолжение листинга %d' % lnum, False)]), 'Продолжение листинга %d' % lnum)
                    c = copy.deepcopy(tpl['code'])
                    if line.strip():
                        set_runs(c, [(line, False)])
                    else:
                        for el in list(c):
                            if el.tag != q('pPr'):
                                c.remove(el)
                    P('code', c, line if line.strip() else None, (lnum, i))
            elif kind == 'img':
                path, cap = blk[1], blk[2]
                im = Image.open(path); wpx, hpx = im.size
                cx = min(int(wpx * 6310), 5760000)
                if len(blk) > 3:
                    cx = int(blk[3] * 360000)
                cy = int(cx * hpx / wpx)
                fname = 'subd%d_%d.png' % (n, docpr)
                shutil.copy(path, os.path.join(media, fname))
                rid = 'rId%d' % rid_n; rid_n += 1
                rel = etree.SubElement(rroot, '{http://schemas.openxmlformats.org/package/2006/relationships}Relationship')
                rel.set('Id', rid); rel.set('Type', 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/image'); rel.set('Target', 'media/' + fname)
                e = copy.deepcopy(tpl['img'])
                for x in e.iter():
                    if x.tag.endswith('}extent') or x.tag.endswith('}ext') and x.get('cx'):
                        x.set('cx', str(cx)); x.set('cy', str(cy))
                    if x.tag.endswith('}docPr'):
                        x.set('id', str(docpr)); x.set('name', 'Picture %d' % docpr)
                    if x.tag.endswith('}cNvPr') and x.get('name', '').endswith('.png'):
                        x.set('name', os.path.basename(path))
                    if x.tag.endswith('}blip'):
                        x.set('{%s}embed' % R, rid)
                docpr += 1
                P('img', e, None, (blk[2],))
                P('fcap', set_runs(copy.deepcopy(tpl['fcap']), [(cap, False)]), cap)
            elif kind == 'qhead':
                P('qhead', copy.deepcopy(tpl['qhead']), 'Ответы на контрольные вопросы:')
            elif kind == 'qa':
                P('q', set_runs(copy.deepcopy(tpl['q']), [(blk[1], False)]), blk[1])
                P('a', set_runs(copy.deepcopy(tpl['a']), [('Ответ: ' + blk[2], False)]), 'Ответ: ' + blk[2])
            elif kind == 'concl':
                P('concl', set_runs(copy.deepcopy(tpl['concl']), [('Вывод: ', True), (blk[1], False)]), 'Вывод: ' + blk[1])
            else:
                raise ValueError(kind)
        # manual breaks before paragraphs (for captions/intro): key ('pre', n, idx)
        for el in new:
            sect.addprevious(el)
    # page breaks before selected paragraphs: add br at end of previous paragraph
    for idx, (key, kind, n, info, el) in enumerate(seq):
        if ('pre', n, key) in breaks:
            prev = seq[idx - 1][4]
            add_br(prev)
    # TOC
    sdt = list(body)[38]
    ps = sdt.findall('.//' + q('p'))
    last = ps[-2]
    for n, bname in tocs:
        e = copy.deepcopy(last)
        hl = e.find(q('hyperlink')); hl.set(q('anchor'), bname)
        ts = [t for t in e.iter(q('t'))]
        ts[0].text = 'Лабо'; ts[1].text = 'раторная работа №%d' % n
        ts[-1].text = str(breaks.get(('toc', n), 0))
        for it in e.iter(q('instrText')):
            it.text = ' PAGEREF %s \\h ' % bname
        last.addnext(e); last = e
    tree.write(dpath, xml_declaration=True, encoding='UTF-8', standalone=True)
    rels.write(relp, xml_declaration=True, encoding='UTF-8', standalone=True)
    if os.path.exists(out):
        os.remove(out)
    names = sorted(os.listdir(workdir))
    subprocess.run(['zip', '-q', '-r', '-X', os.path.abspath(out), '[Content_Types].xml'] + [x for x in names if x != '[Content_Types].xml'], cwd=workdir, check=True)
    return seq

def norm(s):
    return re.sub(r'\s+', '', s or '')

def layout(docx, tmp):
    subprocess.run(['soffice', '--headless', '--convert-to', 'pdf', '--outdir', tmp, docx], capture_output=True, check=True)
    pdf = os.path.join(tmp, os.path.splitext(os.path.basename(docx))[0] + '.pdf')
    npg = int(re.search(r'Pages:\s+(\d+)', subprocess.run(['pdfinfo', pdf], capture_output=True, text=True).stdout).group(1))
    pages = [norm(subprocess.run(['pdftotext', '-f', str(i), '-l', str(i), pdf, '-'], capture_output=True, text=True).stdout) for i in range(1, npg + 1)]
    return pdf, pages

def locate(seq, pages, start_page):
    text = ''; owner = []
    for i, p in enumerate(pages):
        if i + 1 < start_page:
            continue
        text += p; owner += [i + 1] * len(p)
    pos = 0; res = []
    for key, kind, n, info, el in seq:
        if not key:
            res.append(None); continue
        k = norm(key)[:24]
        m = re.search(r'(на рисунке|в листинге) (\d+)$', key) if kind == 'intro' else None
        if m:
            # intro text repeats the caption, and justified lines may be reordered by
            # pdftotext: anchor on 'на рисунке N' / 'в листинге N' instead of the prefix
            mm = re.compile(norm(m.group(0)) + r'(?!\d)').search(text, max(0, pos - 600), pos + 6000)
            j = mm.start() if mm else -1; k = mm.group(0) if mm else k
        else:
            j = text.find(k, pos, pos + 6000)
        if j < 0:
            res.append(None); continue
        res.append(owner[j]); pos = j + len(k)
    # fill None with previous
    last = start_page
    out = []
    for r in res:
        last = r if r is not None else last; out.append(r)
    return out

def main():
    base, out = sys.argv[1], sys.argv[2]
    labs = [load_spec(x) for x in sys.argv[3:]]
    work = tempfile.mkdtemp(); tmp = tempfile.mkdtemp()
    breaks = {}
    for it in range(40):
        seq = build(base, out, labs, breaks, work + '/x')
        pdf, pages = layout(out, tmp)
        start = next(i + 1 for i, p in enumerate(pages) if i > 2 and norm('Лабораторная работа №%d' % labs[0]['num']) in p) - 1
        pg = locate(seq, pages, start)
        changed = False
        for idx, (key, kind, n, info, el) in enumerate(seq):
            if kind == 'lcap':
                # caption and first code line on different pages -> break before caption
                nxt = next(j for j in range(idx + 1, len(seq)) if seq[j][1] == 'code' and seq[j][0])
                if pg[idx] and pg[nxt] and pg[nxt] > pg[idx]:
                    # move intro sentence too if it is on the same page as caption
                    pi = idx - 1 if seq[idx - 1][1] == 'intro' and pg[idx - 1] == pg[idx] else idx
                    breaks[('pre', n, seq[pi][0])] = True; changed = True; break
            if kind == 'code' and seq[idx][0]:
                lnum, i = info
                # find previous non-empty code line of same listing
                j = idx - 1
                while j >= 0 and not (seq[j][1] == 'code' and seq[j][0]) and seq[j][1] != 'lcap':
                    j -= 1
                if seq[j][1] == 'code' and pg[j] and pg[idx] and pg[idx] > pg[j]:
                    # break before first line (incl. preceding empty lines) on new page
                    k = j + 1
                    while seq[k][1] == 'code' and not seq[k][0]:
                        k += 1
                    li = seq[k][3][1] if seq[k][1] == 'code' else i
                    if (n, lnum, li) not in breaks:
                        breaks[(n, lnum, li)] = True; changed = True; break
            if kind == 'fcap':
                im = idx - 1
                if pg[idx] and pg[im - 0] is None:
                    pass
            if kind == 'img':
                cap = idx + 1
                prev = idx - 1
                if pg[cap] and pg[prev] and pg[cap] > pg[prev] and seq[prev][1] == 'intro':
                    # image went to the next page alone with caption; keep intro with image
                    if ('pre', n, seq[prev][0]) not in breaks:
                        breaks[('pre', n, seq[prev][0])] = True; changed = True; break
        if changed:
            continue
        # TOC pages
        tocchg = False
        for spec in labs:
            n = spec['num']
            p = next(i + 1 for i, pt in enumerate(pages) if i > 2 and norm('Лабораторная работа №%d' % n) in pt and norm('Номер учебной группы') in pt)
            if breaks.get(('toc', n)) != p:
                breaks[('toc', n)] = p; tocchg = True
        if not tocchg:
            break
    shutil.copy(pdf, os.path.splitext(out)[0] + '.pdf')
    print('iterations', it + 1, 'pages', len(pages))
    for k, v in breaks.items():
        print(k, v)

if __name__ == '__main__':
    main()
