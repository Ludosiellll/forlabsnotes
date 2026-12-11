S = '/tmp/claude-0/s/415674455710/scratchpad/subd/'
def figs(num, items):
    """items: list of (kind, ...) where ('fig', X, gender) -> intro + img; other blocks pass through"""
    out = []; k = 0
    for it in items:
        if it[0] == 'fig':
            k += 1
            x, verb = it[1], it[2]
            w = it[3] if len(it) > 3 else None
            out.append(('intro', '%s %s на рисунке %d' % (x, verb, k)))
            img = ('img', S + 'lr%d/Рисунок_%d.png' % (num, k), 'Рисунок %d – %s' % (k, x))
            out.append(img + ((w,) if w else ()))
        elif it[0] == 'lst':
            out.append(('intro', '%s %s в листинге %d' % (it[1], it[2], it[3])))
            out.append(('listing', it[1], it[4]))
        else:
            out.append(it)
    return out
