"""アプリのアイコン（app/）と、ファイル種類別アイコン（types/）を SVG で書き出す。色と形はここだけを直せばよい。
採用しているのは ori と paper（白い紙）。"""
import io, math, os
HERE = os.path.dirname(os.path.abspath(__file__))
def save(path, text):
    p = os.path.join(HERE, path); os.makedirs(os.path.dirname(p), exist_ok=True)
    with io.open(p, 'w', encoding='utf8', newline='\n') as f: f.write(text)
def grad(i, a, b, y1=52, y2=972):
    return f'<linearGradient id="{i}" x1="0" y1="{y1}" x2="0" y2="{y2}" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient>'
STYLE = 'paper'  # 種類別アイコンの見た目: deep（深い色） / paper（白い紙） / ink（墨の紙）
def app(name, top, bottom, body, defs=''):
    text = f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024" fill="none"><title>{name.title()}</title><defs>{grad("bg", top, bottom)}{defs}</defs><rect x="52" y="52" width="920" height="920" rx="222" fill="url(#bg)"/><rect x="60" y="60" width="904" height="904" rx="214" stroke="#FFFFFF" stroke-opacity="0.2" stroke-width="16"/>{body}</svg>\n'
    save(f'app/{name}.svg', text)
poly = lambda pts, c: f'<polygon points="{" ".join(f"{x:.1f},{y:.1f}" for x, y in pts)}" fill="{c}"/>'
# ori: 1 本の紙の帯を折って輪にした形（O）
hexa = lambda r: [(512 + r * math.cos(math.radians(60 * i - 90)), 512 + r * math.sin(math.radians(60 * i - 90))) for i in range(7)]
O, I = hexa(318), hexa(158)
app('ori', '#2A2F39', '#171A20', ''.join(poly([O[i], O[i + 1], I[i + 1], I[i]], c) for i, c in enumerate(['#FFFFFF', '#C9CED8', '#8F98A8', '#5E7FBE', '#A9B1BF', '#E6E9EF'])))
# kiri: 紙を斜めに切った K
app('kiri', '#F3F1EC', '#DEDAD2', '<rect x="284" y="232" width="128" height="560" fill="#1C1D20"/>' + poly([(446, 546), (446, 391), (605, 232), (760, 232)], '#1C1D20') + poly([(494, 542), (600, 436), (770, 792), (612, 792)], '#A8433A'))
# sumi: 筆で描いた円と、朱の印
app('sumi', '#26272A', '#0F1012', '<circle cx="512" cy="512" r="306" fill="#F4F2ED" mask="url(#m)"/><rect x="650" y="650" width="150" height="150" rx="22" fill="#B5473C" stroke="#141517" stroke-width="26"/>',
    '<mask id="m"><rect width="1024" height="1024" fill="#fff"/><circle cx="580" cy="444" r="220" fill="#000"/></mask>')
# nagi: 波のない海と、水平線の月
app('nagi', '#2C5A6B', '#122B3A', '<path d="M292 486a220 220 0 0 1 440 0z" fill="#F1F5F4"/><rect x="232" y="534" width="560" height="52" rx="26" fill="#F1F5F4"/><rect x="312" y="634" width="400" height="52" rx="26" fill="#9FC0C6"/><rect x="402" y="734" width="220" height="52" rx="26" fill="#5F8E9A"/>')
# mado: 窓と、床に落ちる光
app('mado', '#33424C', '#161E24', '<rect x="326" y="212" width="184" height="352" rx="18" fill="#FFF1D9"/><rect x="546" y="212" width="184" height="352" rx="18" fill="#FFF1D9"/><path d="M326 606h184l-76 206h-184zM546 606h184l-76 206h-184z" fill="url(#f)"/>', grad('f', '#D9C5A0', '#6C6A61', 606, 812))

GLYPH = {
 'pdf': ('PDF', '<path d="M88 96h80M88 118h80M88 140h48"/>'), 'image': ('IMG', '<circle cx="106" cy="100" r="11"/><path d="M76 146l32-34 24 24 16-15 32 33"/>'),
 'web': ('HTML', '<path d="M104 94l-24 26 24 26M152 94l24 26-24 26M138 88l-20 64"/>'), 'word': ('DOC', '<path d="M80 94l16 54 32-46 32 46 16-54"/>'),
 'sheet': ('XLS', '<path d="M80 92h96v58H80zM80 111h96M80 131h96M112 92v58M144 92v58"/>'), 'slide': ('PPT', '<path d="M78 90h100v56H78zM128 146v14M108 134v-14M128 134v-28M148 134v-20"/>'),
 'markdown': ('MD', '<path d="M78 146V96l22 26 22-26v50M158 96v48M142 130l16 16 16-16"/>'), 'text': ('TXT', '<path d="M84 96h88M128 96v54"/>')}
#            深い色          墨の紙で使う明るめの色
TONE = {'pdf': ('#8A4145', '#D08C88'), 'image': ('#3F706B', '#8FBDB5'), 'web': ('#96603C', '#D6A683'), 'word': ('#43587F', '#9BB0D6'),
        'sheet': ('#46704F', '#9AC0A0'), 'slide': ('#7B4A69', '#C99AB8'), 'markdown': ('#5B5380', '#B0A7D6'), 'text': ('#565B63', '#B4B9C2')}
SHEET = 'M62 14h98l50 50v156a22 22 0 0 1-22 22H62a22 22 0 0 1-22-22V36a22 22 0 0 1 22-22z'
for k, (label, glyph) in GLYPH.items():
    deep, soft = TONE[k]; size = 36 if len(label) <= 3 else 30
    for style, paper, edge, fold, line, tag, word in (
        ('deep', deep, 'none', '#FFFFFF66', '#FFFFFF', '#FFFFFF', deep),
        ('paper', '#FAF9F6', '#B9B7B1', '#D9D6CF', deep, deep, '#FFFFFF'),
        ('ink', '#24272E', '#4A4F5A', '#565C68', soft, soft, '#1B1D22')):
        if style != STYLE: continue
        save(f'types/{k}.svg', f'<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256" fill="none"><title>{label}</title><path d="{SHEET}" fill="{paper}" stroke="{edge}" stroke-width="5"/><path d="M160 14l50 50h-32a18 18 0 0 1-18-18z" fill="{fold}"/>'
            f'<g transform="translate(-3 -4)" stroke="{line}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round">{glyph}</g><rect x="56" y="172" width="138" height="52" rx="12" fill="{tag}"/>'
            f'<text x="125" y="{198 + size * .36:.1f}" text-anchor="middle" font-family="Segoe UI, Arial, sans-serif" font-weight="700" font-size="{size}" fill="{word}">{label}</text></svg>\n')
