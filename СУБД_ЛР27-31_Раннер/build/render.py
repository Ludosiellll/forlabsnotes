import sys
from PIL import Image, ImageDraw, ImageFont
F = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf', 18)
def render(lines, out, pad=28, lh=28):
    cw = F.getlength('M')
    w = int(max(len(l) for l in lines) * cw + 2 * pad)
    h = len(lines) * lh + 2 * pad - 6
    im = Image.new('RGB', (w, h), 'white'); d = ImageDraw.Draw(im)
    for i, l in enumerate(lines):
        d.text((pad, pad + i * lh), l, font=F, fill='black')
    im.save(out)
if __name__ == '__main__':
    src, out = sys.argv[1], sys.argv[2]
    lines = [l.rstrip() for l in open(src, encoding='utf-8').read().rstrip('\n').split('\n')]
    render(lines, out)
