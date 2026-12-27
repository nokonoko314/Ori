"""SVG を .ico に変換する。使い方: python brand/build_ico.py [アプリアイコン名]  例: b-m
アプリアイコンは crates/winc-app/assets/winc.ico、種類別アイコンは brand/ico/ に出力する。"""
import glob, os, shutil, subprocess, sys, tempfile
from pathlib import Path
from PIL import Image
HERE = Path(__file__).resolve().parent
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
SIZES = [256, 128, 64, 48, 32, 24, 20, 16]
def render(svgs):
    """すべてを 1 枚に並べて描き、切り出す（ブラウザーの起動は 1 回で済む）。"""
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        page, shot = Path(tmp) / "p.html", Path(tmp) / "p.png"
        page.write_text("<style>body{margin:0}img{display:block;width:512px;height:512px}</style>" + "".join(f'<img src="{Path(s).as_uri()}">' for s in svgs), encoding="utf8")
        subprocess.run([EDGE, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1", "--default-background-color=00000000", f"--user-data-dir={tmp}/prof", f"--window-size=512,{512 * len(svgs)}", f"--screenshot={shot}", page.as_uri()], check=True, capture_output=True, timeout=60)
        sheet = Image.open(shot).convert("RGBA")
        return [sheet.crop((0, 512 * i, 512, 512 * (i + 1))) for i in range(len(svgs))]
def write(image, out):
    frames = [image.resize((n, n), Image.LANCZOS) for n in SIZES]
    frames[0].save(out, format="ICO", sizes=[(n, n) for n in SIZES], append_images=frames[1:])
    print(out, out.stat().st_size)
def main():
    name = sys.argv[1] if len(sys.argv) > 1 else "ori"
    app = HERE / "app" / f"{name}.svg"
    types = sorted((HERE / "types").glob("*.svg"))
    images = render([app, *types])
    assets = HERE.parent / "crates/winc-app/assets"
    write(images[0], assets / "winc.ico")
    shutil.copyfile(app, assets / "icon.svg")
    (HERE / "ico").mkdir(exist_ok=True)
    for svg, image in zip(types, images[1:]):
        write(image, HERE / "ico" / f"{svg.stem}.ico")
main()
