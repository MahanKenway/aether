"""تختهٔ آرت (Art Board) — یک تصویر، همهٔ قضاوتِ بصریِ دیستریکت.

# اجرا:  python tests/_art_board.py            (از ریشهٔ ریپو)
# خروجی: tests/shots/_board.png  +  tests/_art_board.html   (برای تبِ Preview)
#
# چه می‌کند؟ عکس‌های پذیرشِ «صف فشار» (A = ورودیِ R1، B = فرودِ R5) را می‌خواند و در
# یک تصویر می‌چیند:
#   ردیف ۱: A و B کنارِ هم در مقیاسِ ۰٫۵ (کادرِ کامل، همان چیزی که تستِ عکس سنجیده)
#   ردیف ۲: برشِ «سکوی راه‌رفت» از هر دو، با بزرگ‌نماییِ ×۳ (پیکسل‌ها دست‌نخورده)
#   ردیف ۳: برشِ «نوارِ آسمان/پارالاکسی» از هر دو، با بزرگ‌نماییِ ×۳
# روی ردیف ۱، مستطیلِ مبدأِ هر برش هم کشیده می‌شود تا معلوم باشد زوم از کجاست.
#
# چرا این برش‌ها؟ (اندازه‌گیری‌شده روی همین دو PNG، نه حدس):
#   * سکوی راه‌رفت در A: کاشیِ سطح با دورهٔ ۴۸px از y≈۵۴۴ تا y≈۶۱۵ تکرار می‌شود و
#     رانِ نزدیک-سیاهِ زیرِ قاب از y=۶۲۳ شروع می‌شود (همان ثابتِ T_FRAME_TOP_LO در
#     pressure_row_shot.gd). پس پنجرهٔ زوم را روی y=۵۱۴..۶۲۱ گذاشتم تا ۳۰px زمینهٔ
#     بالای سکو + کلِ سطح + لبهٔ بالای قاب را نشان دهد؛ x=۱۴۴ هم روی گریدِ ۴۸px است.
#   * نوارِ آسمان: نوارِ باندِ ۰ در تستِ عکس = کسرِ [۰٫۰۶, ۰٫۲۰] از ارتفاع ⇒
#     y=۳۸..۱۲۹ برای ۶۴۸px. پنجرهٔ زوم y=۳۶..۱۴۳ همان نوار را کامل می‌گیرد و
#     نوارِ روشنِ زیرِ تیرِ بالاییِ قاب (y≈۰..۳۵) را هم به‌عنوان مرجع نگه می‌دارد.
#   * فعالیتِ معنادارِ محتوا (پنجره‌های روشنِ سیلوئت/سازه‌ها) در هر دو PNG بین x≈۲۵۰
#     و x≈۶۷۰ است، پس x=۴۸۰ (وسطِ کادر) برای آسمان و x=۱۴۴ برای سکو انتخاب شد تا
#     برش‌ها هم محتوا داشته باشند و هم بین A و B «هم‌کادر» باشند.
#
# اگر برش‌ها را عوض کردی، همین توضیح را هم به‌روز کن؛ عددِ بدونِ سند، دریفت است.
#
# چرا پایتونِ خالص؟ پروژه Pillow ندارد (نصب هم نمی‌کنیم). خواندن/نوشتنِ PNG با zlib
# استاندارد انجام می‌شود، پس ابزار روی هر ماشینی که پایتون دارد اجرا می‌شود.
#
# نکته: همهٔ خطوطِ چاپ (stdout) انگلیسی/ASCII است — کنسولِ ویندوز اینجا cp1252 است و
# چاپِ متنِ فارسی با UnicodeEncodeError می‌شکند. توضیح‌های فارسی فقط در کامنت‌ها می‌مانند.
"""
import base64
import os
import struct
import sys
import time
import zlib

# درِ اطمینان: هیچ متنِ فارسی‌ای چاپ نمی‌شود، ولی اگر روزی کسی خطِ فارسی به print
# اضافه کرد، این تور جلوی کرشِ UnicodeEncodeError روی کنسولِ cp1252 را می‌گیرد.
try:
    sys.stdout.reconfigure(errors="replace")
except Exception:
    pass

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHOTS = os.path.join(ROOT, "tests", "shots")
SHOT_TEST = os.path.join(ROOT, "tests", "pressure_row_shot.gd")
SHOT_A = os.path.join(SHOTS, "row_entry.png")
SHOT_B = os.path.join(SHOTS, "row_high.png")
OUT_PNG = os.path.join(SHOTS, "_board.png")
OUT_HTML = os.path.join(ROOT, "tests", "_art_board.html")

# ---------------------------------------------------------------- چیدمانِ تخته
MARGIN = 12
GAP = 8
LABEL_H = 18
TILE_W = 576          # = عرضِ عکس/۲ (۱۱۵۲/۲) — مقیاسِ ۰٫۵ دقیق، بدونِ نمونه‌برداریِ غیرِصحیح
TILE_H = 324          # = ارتفاعِ عکس/۲ (۶۴۸/۲)
ZOOM = 3              # بزرگ‌نماییِ برش‌ها
CROP_W = TILE_W // ZOOM   # ۱۹۲
CROP_H = TILE_H // ZOOM   # ۱۰۸
BOARD_W = MARGIN * 2 + TILE_W * 2 + GAP

# برش‌های مشترکِ A و B (هم‌کادر ⇒ مقایسهٔ مستقیم). مستطیل‌ها: (x, y, w, h)
PLATFORM_RECT = (144, 514, CROP_W, CROP_H)
SKY_RECT = (480, 36, CROP_W, CROP_H)

# ---------------------------------------------------------------- رنگ‌ها
BG = (11, 15, 22, 255)
LINE = (34, 51, 68, 255)
TXT = (201, 214, 230, 255)
TXT_HEAD = (232, 240, 255, 255)
TXT_DIM = (137, 154, 178, 255)
MARK_PLATFORM = (0, 255, 200, 255)
MARK_SKY = (255, 190, 80, 255)

# ---------------------------------------------------------------- فونتِ ۵×۷
# جدولِ دستی؛ هر کاراکتر ۷ ردیفِ ۵ ستونه. حروف کوچک نداریم (همه‌چیز بالاکیس).
FONT = {
    " ": ["     "] * 7,
    "A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
    "C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
    "D": ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
    "E": ["#####", "#....", "#....", "####.", "#....", "#....", "#####"],
    "F": ["#####", "#....", "#....", "####.", "#....", "#....", "#...."],
    "G": [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".###."],
    "H": ["#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "I": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "#####"],
    "J": ["..###", "...#.", "...#.", "...#.", "...#.", "#..#.", ".##.."],
    "K": ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
    "L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
    "M": ["#...#", "##.##", "#.#.#", "#...#", "#...#", "#...#", "#...#"],
    "N": ["#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#", "#...#"],
    "O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    "P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
    "Q": [".###.", "#...#", "#...#", "#...#", "#.#.#", "#..#.", ".##.#"],
    "R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
    "S": [".####", "#....", "#....", ".###.", "....#", "....#", "####."],
    "T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
    "U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    "V": ["#...#", "#...#", "#...#", "#...#", "#...#", ".#.#.", "..#.."],
    "W": ["#...#", "#...#", "#...#", "#...#", "#.#.#", "##.##", "#...#"],
    "X": ["#...#", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "#...#"],
    "Y": ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
    "Z": ["#####", "....#", "...#.", "..#..", ".#...", "#....", "#####"],
    "0": [".###.", "#...#", "#..##", "#.#.#", "##..#", "#...#", ".###."],
    "1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
    "2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
    "3": ["####.", "....#", "....#", ".###.", "....#", "....#", "####."],
    "4": ["...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#."],
    "5": ["#####", "#....", "####.", "....#", "....#", "#...#", ".###."],
    "6": ["..##.", ".#...", "#....", "####.", "#...#", "#...#", ".###."],
    "7": ["#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..."],
    "8": [".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###."],
    "9": [".###.", "#...#", "#...#", ".####", "....#", "...#.", ".##.."],
    "-": [".....", ".....", ".....", ".###.", ".....", ".....", "....."],
    ".": [".....", ".....", ".....", ".....", ".....", ".....", "..#.."],
    ",": [".....", ".....", ".....", ".....", ".....", "..#..", ".#..."],
    ":": [".....", "..#..", "..#..", ".....", "..#..", "..#..", "....."],
    "/": ["....#", "....#", "...#.", "..#..", ".#...", "#....", "#...."],
    "+": [".....", "..#..", "..#..", "#####", "..#..", "..#..", "....."],
    "%": ["##..#", "##.#.", "...#.", "..#..", ".#...", ".#.##", "#..##"],
}


# ---------------------------------------------------------------- کدکِ PNG (stdlib)
def _paeth(a: int, b: int, c: int) -> int:
    p = a + b - c
    pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
    if pa <= pb and pa <= pc:
        return a
    if pb <= pc:
        return b
    return c


def read_png(path):
    """PNG را به (w, h, bytearrayِ RGBA8) می‌خواند. بدونِ وابستگیِ بیرونی."""
    with open(path, "rb") as fh:
        data = fh.read()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("not a png: %s" % path)
    pos = 8
    idat = b""
    w = h = bd = ct = None
    plte = trns = None
    while pos < len(data):
        ln = struct.unpack(">I", data[pos:pos + 4])[0]
        typ = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + ln]
        pos += 12 + ln
        if typ == b"IHDR":
            w, h, bd, ct, _comp, _filt, il = struct.unpack(">IIBBBBB", body)
            if bd != 8 or il != 0:
                raise ValueError("unsupported png: bitdepth=%s interlace=%s" % (bd, il))
        elif typ == b"PLTE":
            plte = body
        elif typ == b"tRNS":
            trns = body
        elif typ == b"IDAT":
            idat += body
        elif typ == b"IEND":
            break
    raw = zlib.decompress(idat)
    ch = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ct]
    stride = w * ch
    out = bytearray(stride * h)
    prev = bytearray(stride)
    p = 0
    for y in range(h):
        f = raw[p]
        p += 1
        line = bytearray(raw[p:p + stride])
        p += stride
        if f == 1:
            for i in range(ch, stride):
                line[i] = (line[i] + line[i - ch]) & 0xFF
        elif f == 2:
            for i in range(stride):
                line[i] = (line[i] + prev[i]) & 0xFF
        elif f == 3:
            for i in range(stride):
                a = line[i - ch] if i >= ch else 0
                line[i] = (line[i] + ((a + prev[i]) >> 1)) & 0xFF
        elif f == 4:
            for i in range(stride):
                a = line[i - ch] if i >= ch else 0
                c = prev[i - ch] if i >= ch else 0
                line[i] = (line[i] + _paeth(a, prev[i], c)) & 0xFF
        out[y * stride:(y + 1) * stride] = line
        prev = line
    px = bytearray(w * h * 4)
    for i in range(w * h):
        b = i * ch
        if ct == 6:
            px[i * 4:i * 4 + 4] = out[b:b + 4]
        elif ct == 2:
            px[i * 4:i * 4 + 3] = out[b:b + 3]
            px[i * 4 + 3] = 255
        elif ct == 0:
            v = out[b]
            px[i * 4:i * 4 + 4] = bytes((v, v, v, 255))
        elif ct == 4:
            v = out[b]
            px[i * 4:i * 4 + 4] = bytes((v, v, v, out[b + 1]))
        else:  # ct == 3 (پالت)
            idx = out[b]
            r, g, bl = plte[idx * 3:idx * 3 + 3]
            a = trns[idx] if (trns and idx < len(trns)) else 255
            px[i * 4:i * 4 + 4] = bytes((r, g, bl, a))
    return w, h, px


def write_png(path, w: int, h: int, px: bytearray) -> None:
    raw = bytearray()
    stride = w * 4
    for y in range(h):
        raw.append(0)
        raw += px[y * stride:(y + 1) * stride]

    def chunk(typ: bytes, body: bytes) -> bytes:
        return (struct.pack(">I", len(body)) + typ + body
                + struct.pack(">I", zlib.crc32(typ + body) & 0xFFFFFFFF))

    blob = b"\x89PNG\r\n\x1a\n"
    blob += chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    blob += chunk(b"IDAT", zlib.compress(bytes(raw), 9))
    blob += chunk(b"IEND", b"")
    with open(path, "wb") as fh:
        fh.write(blob)


# ---------------------------------------------------------------- کارِ تصویری
def fill(px: bytearray, w: int, x: int, y: int, cw: int, ch: int, color) -> None:
    row = bytes(color) * cw
    for yy in range(y, y + ch):
        off = (yy * w + x) * 4
        px[off:off + cw * 4] = row


def outline(px: bytearray, w: int, x: int, y: int, cw: int, ch: int, color) -> None:
    fill(px, w, x, y, cw, 1, color)
    fill(px, w, x, y + ch - 1, cw, 1, color)
    fill(px, w, x, y, 1, ch, color)
    fill(px, w, x + cw - 1, y, 1, ch, color)


def crop(px: bytearray, w: int, rect) -> bytearray:
    x, y, cw, ch = rect
    out = bytearray(cw * ch * 4)
    for yy in range(ch):
        src = ((y + yy) * w + x) * 4
        out[yy * cw * 4:(yy + 1) * cw * 4] = px[src:src + cw * 4]
    return out


def halve(px: bytearray, w: int, h: int) -> bytearray:
    """مقیاسِ ۰٫۵ دقیق = نمونه‌برداریِ هر پیکسلِ زوج (بدونِ درون‌یابی)."""
    ow, oh = w // 2, h // 2
    out = bytearray(ow * oh * 4)
    for yy in range(oh):
        sy = yy * 2
        dst = yy * ow * 4
        for xx in range(ow):
            src = (sy * w + xx * 2) * 4
            out[dst + xx * 4:dst + xx * 4 + 4] = px[src:src + 4]
    return out


def zoom(px: bytearray, w: int, h: int, factor: int) -> bytearray:
    """بزرگ‌نماییِ صحیحِ عددی با تکرارِ بلوکی (nearest) — پیکسل‌ها دست‌نخورده می‌مانند."""
    ow, oh = w * factor, h * factor
    out = bytearray(ow * oh * 4)
    for yy in range(h):
        row = bytearray()
        base = yy * w * 4
        for xx in range(w):
            row += px[base + xx * 4:base + xx * 4 + 4] * factor
        for k in range(factor):
            dst = ((yy * factor + k) * ow) * 4
            out[dst:dst + len(row)] = row
    return out


def blit(dst: bytearray, dw: int, src: bytearray, sw: int, sh: int, x: int, y: int) -> None:
    for yy in range(sh):
        d = ((y + yy) * dw + x) * 4
        s = yy * sw * 4
        dst[d:d + sw * 4] = src[s:s + sw * 4]


def text(px: bytearray, w: int, x: int, y: int, s: str, color, scale: int = 2) -> int:
    """متن را با فونتِ ۵×۷ می‌کشد و عرضِ مصرف‌شده را برمی‌گرداند."""
    cx = x
    for chn in s.upper():
        glyph = FONT.get(chn)
        if glyph is None:
            glyph = FONT["-"]
        for gy, row in enumerate(glyph):
            for gx, bit in enumerate(row):
                if bit == "#":
                    fill(px, w, cx + gx * scale, y + gy * scale, scale, scale, color)
        cx += 6 * scale
    return cx - x


def text_w(s: str, scale: int = 2) -> int:
    return len(s) * 6 * scale


# ---------------------------------------------------------------- آمار
def stats(px: bytearray) -> dict:
    """آمارِ سبکِ خودِ این ابزار (نه آستانه‌های پذیرشِ تست): میانگین، تیره، گرم."""
    n = len(px) // 4
    step = max(1, n // 120000)
    tot = dark = warm = 0
    cnt = 0
    for i in range(0, n, step):
        o = i * 4
        r, g, b = px[o], px[o + 1], px[o + 2]
        lum = (r * 299 + g * 587 + b * 114) // 1000
        tot += lum
        if lum < 40:
            dark += 1
        if r >= 60 and r - b >= 48 and r >= g:
            warm += 1
        cnt += 1
    return {"mean": tot // max(1, cnt), "dark": dark / max(1, cnt), "warm": warm / max(1, cnt)}


# ---------------------------------------------------------------- تخته
def render(only_png: bool = False) -> int:
    for p in (SHOT_A, SHOT_B):
        if not os.path.isfile(p):
            print("MISSING %s" % p)
            print("  render the shots first (see tests/pressure_row_shot.gd header):")
            print("  tools/godot/Godot_v4.6-stable_win64_console.exe --path . res://tests/pressure_row_shot.tscn")
            return 1
    t0 = time.time()
    aw, ah, apx = read_png(SHOT_A)
    bw, bh, bpx = read_png(SHOT_B)
    if (aw, ah) != (bw, bh):
        print("FAIL: shots A and B differ in size (%dx%d vs %dx%d)" % (aw, ah, bw, bh))
        return 1
    for rect in (PLATFORM_RECT, SKY_RECT):
        x, y, cw, ch = rect
        if x < 0 or y < 0 or x + cw > aw or y + ch > ah:
            print("FAIL: crop %s is outside the %dx%d frame" % (rect, aw, ah))
            return 1
    if aw != TILE_W * 2 or ah != TILE_H * 2:
        print("WARN: shot is %dx%d but the layout assumes %dx%d"
              % (aw, ah, TILE_W * 2, TILE_H * 2))

    sa, sb = stats(apx), stats(bpx)

    board_h = (MARGIN + 26 + 6 + (LABEL_H + TILE_H) + GAP
               + (LABEL_H + TILE_H) + GAP + (LABEL_H + TILE_H) + GAP + LABEL_H + MARGIN)
    board = bytearray(BG * (BOARD_W * board_h))

    # --- سرتیتر
    y = MARGIN
    text(board, BOARD_W, MARGIN, y + 2, "CONDENSER ROW / ART BOARD - WARPED CITY SKIN", TXT_HEAD, 2)
    text(board, BOARD_W, BOARD_W - MARGIN - text_w("A+B SHOTS AT X0.5 - CROPS AT X3", 2),
         y + 4, "A+B SHOTS AT X0.5 - CROPS AT X3", TXT_DIM, 2)
    y += 26 + 6
    fill(board, BOARD_W, MARGIN, y - 4, BOARD_W - MARGIN * 2, 1, LINE)

    half_a = halve(apx, aw, ah)
    half_b = halve(bpx, bw, bh)

    # هر کاشی سرِ جایش بلافاصله بیت‌به‌بیت آزموده می‌شود (پیش از هر کشیدنِ روی آن؛
    # وگرنه مستطیلِ مبدأِ برش روی عکسِ A/B می‌افتد و آزمون را دروغین می‌شکند).
    bad: list = []
    placed = [0]

    def place(tag, buf, tx, ty):
        blit(board, BOARD_W, buf, TILE_W, TILE_H, tx, ty)
        placed[0] += 1
        for yy in range(0, TILE_H, 37):
            d = ((ty + yy) * BOARD_W + tx) * 4
            s = yy * TILE_W * 4
            if board[d:d + TILE_W * 4] != buf[s:s + TILE_W * 4]:
                bad.append("%s@y%d" % (tag, yy))
                break

    tiles = []          # (tag, x, y) — فقط برای کشیدنِ قابِ نهایی
    # ردیف ۱ — کادرِ کامل
    xa, xb = MARGIN, MARGIN + TILE_W + GAP
    text(board, BOARD_W, xa, y, "A  R1 ENTRY - FULL FRAME (TESTS/SHOTS/ROW_ENTRY.PNG)", TXT, 2)
    text(board, BOARD_W, xb, y, "B  R5 LANDING - FULL FRAME (TESTS/SHOTS/ROW_HIGH.PNG)", TXT, 2)
    y += LABEL_H
    place("A", half_a, xa, y)
    place("B", half_b, xb, y)
    tiles.append(("A", xa, y))
    tiles.append(("B", xb, y))
    for (bx, col) in ((xa, MARK_PLATFORM), (xb, MARK_PLATFORM)):
        outline(board, BOARD_W, bx + PLATFORM_RECT[0] // 2, y + PLATFORM_RECT[1] // 2,
                PLATFORM_RECT[2] // 2, PLATFORM_RECT[3] // 2, col)
    for (bx, col) in ((xa, MARK_SKY), (xb, MARK_SKY)):
        outline(board, BOARD_W, bx + SKY_RECT[0] // 2, y + SKY_RECT[1] // 2,
                SKY_RECT[2] // 2, SKY_RECT[3] // 2, col)
    y += TILE_H + GAP

    # ردیف ۲ و ۳ — برش‌های زوم‌شده
    for (name, rect, col) in (("PLATFORM", PLATFORM_RECT, MARK_PLATFORM),
                              ("SKY", SKY_RECT, MARK_SKY)):
        rxt, ryt, rw, rh = rect
        text(board, BOARD_W, xa, y, "%s ZOOM X%d - A - RECT %d,%d %dX%d" % (name, ZOOM, rxt, ryt, rw, rh), TXT, 2)
        text(board, BOARD_W, xb, y, "%s ZOOM X%d - B - RECT %d,%d %dX%d" % (name, ZOOM, rxt, ryt, rw, rh), TXT, 2)
        y += LABEL_H
        za = zoom(crop(apx, aw, rect), rw, rh, ZOOM)
        zb = zoom(crop(bpx, bw, rect), rw, rh, ZOOM)
        place(name + "/A", za, xa, y)
        place(name + "/B", zb, xb, y)
        tiles.append((name + "/A", xa, y))
        tiles.append((name + "/B", xb, y))
        y += TILE_H + GAP

    # --- پاصفحه: آمارِ همان دو عکس
    foot = ("MEAN/DARK(L<40)/WARM(R-B>=48)   A %d %.1f%% %.1f%%   B %d %.1f%% %.1f%%   SHOT %dX%d"
            % (sa["mean"], sa["dark"] * 100, sa["warm"] * 100,
               sb["mean"], sb["dark"] * 100, sb["warm"] * 100, aw, ah))
    fill(board, BOARD_W, MARGIN, y - 6, BOARD_W - MARGIN * 2, 1, LINE)
    text(board, BOARD_W, MARGIN, y, foot, TXT_DIM, 2)
    y += LABEL_H

    # --- قابِ نهاییِ کاشی‌ها + گزارشِ خودآزمایی
    for (_tag, tx, ty) in tiles:
        outline(board, BOARD_W, tx, ty, TILE_W, TILE_H, LINE)
    print("board %dx%d  tiles=%d  self-check=%s  (%.1fs)"
          % (BOARD_W, board_h, placed[0], "OK" if not bad else "FAIL " + ",".join(bad), time.time() - t0))
    if bad:
        return 1

    write_png(OUT_PNG, BOARD_W, board_h, board)

    # --- هشدارِ کهنگیِ عکس‌ها نسبت به تستِ عکاس
    stale = ""
    if os.path.isfile(SHOT_TEST):
        t_shot = max(os.path.getmtime(SHOT_A), os.path.getmtime(SHOT_B))
        if os.path.getmtime(SHOT_TEST) > t_shot:
            cmd = "tools/godot/Godot_v4.6-stable_win64_console.exe --path . res://tests/pressure_row_shot.tscn"
            stale = "STALE: pressure_row_shot.gd is newer than the shots -> %s" % cmd
            print(stale)
    print("A %s  mean=%d dark=%.1f%% warm=%.1f%%" % (os.path.basename(SHOT_A), sa["mean"], sa["dark"] * 100, sa["warm"] * 100))
    print("B %s  mean=%d dark=%.1f%% warm=%.1f%%" % (os.path.basename(SHOT_B), sb["mean"], sb["dark"] * 100, sb["warm"] * 100))
    print("crops: PLATFORM %s  |  SKY %s  (zoom x%d)" % (PLATFORM_RECT, SKY_RECT, ZOOM))
    print("board -> %s" % OUT_PNG)

    if not only_png:
        # تصاویر به‌صورتِ data-URI جاسازی می‌شوند: سرورِ تبِ Preview فقط همین یک فایلِ
        # HTML را سرو می‌کند و هر مسیرِ نسبیِ کنارش ۴۰۴ می‌شود (آزموده شد). پس بدونِ
        # جاسازی، صفحه با آیکونِ عکسِ شکسته باز می‌شود.
        def data_uri(path: str) -> str:
            with open(path, "rb") as fh:
                return "data:image/png;base64," + base64.b64encode(fh.read()).decode("ascii")

        img = 'style="width:100%;display:block;image-rendering:pixelated"'
        html = (
            "<!doctype html><meta charset=\"utf-8\">\n"
            "<title>Condenser Row - art board</title>\n"
            "<body style=\"margin:0;background:#0b0f16;color:#c9d6e6;font:13px/1.5 system-ui,sans-serif\">\n"
            "<div style=\"padding:10px 14px 4px\">ART BOARD - A/B at x0.5 + platform/sky crops at x3. "
            "Board %dx%d, shots %dx%d.</div>\n"
            "<div style=\"padding:0 14px 8px;color:#8a9ab2\">A mean=%d dark=%.1f%% warm=%.1f%% / B mean=%d dark=%.1f%% warm=%.1f%% "
            "- source: tests/shots/row_entry.png, row_high.png</div>\n"
            "<img src=\"%s\" %s>\n"
            "<div style=\"padding:10px 14px;border-top:1px solid #223\">A - raw %dx%d (tests/shots/row_entry.png)</div>\n"
            "<img src=\"%s\" %s>\n"
            "<div style=\"padding:10px 14px;border-top:1px solid #223\">B - raw %dx%d (tests/shots/row_high.png)</div>\n"
            "<img src=\"%s\" %s>\n"
            "</body>\n"
            % (BOARD_W, board_h, aw, ah,
               sa["mean"], sa["dark"] * 100, sa["warm"] * 100,
               sb["mean"], sb["dark"] * 100, sb["warm"] * 100,
               data_uri(OUT_PNG), img, aw, ah, data_uri(SHOT_A), img, bw, bh, data_uri(SHOT_B), img)
        )
        with open(OUT_HTML, "w", encoding="utf-8") as fh:
            fh.write(html)
        print("html  -> %s (%.0f KB, images inlined)" % (OUT_HTML, os.path.getsize(OUT_HTML) / 1024.0))
    return 0


def _font_selftest() -> int:
    """جدولِ فونت را متنی چاپ می‌کند تا بشود بدونِ دیدنِ تصویر هم درست‌بودنش را خواند."""
    arg = sys.argv[2] if len(sys.argv) > 2 else "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-.,:/+%"
    print("FONT 5x7 - '%s'" % arg)
    for row0 in range(0, len(arg), 8):
        chunk = arg[row0:row0 + 8]
        print(" ".join("  %s  " % c for c in chunk))
        for gy in range(7):
            print(" ".join(glyph_row for glyph_row in
                           (FONT.get(c, FONT["-"])[gy].replace(".", " ").replace("#", "#") + " " for c in chunk)))
        print()
    return 0


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--font":
        sys.exit(_font_selftest())
    out = None
    if "--out" in sys.argv:
        out = sys.argv[sys.argv.index("--out") + 1]
        OUT_PNG = out
    sys.exit(render(only_png=(out is not None)))
