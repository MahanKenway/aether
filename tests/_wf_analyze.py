"""Sample walls_floor tiles and build labeled contact sheet of best candidates."""
from PIL import Image, ImageDraw
import os

src = r"C:\Users\IHC\Documents\aether\assets\game\tiles\pixel_dungeon\PNG\walls_floor.png"
im = Image.open(src).convert("RGBA")
T = 16
cols, rows = im.width // T, im.height // T
print(im.size, "grid", cols, "x", rows)

# Full sheet at 6x with labels
sc = 6
prev = Image.new("RGBA", (cols * T * sc + 40, rows * T * sc + 20), (15, 15, 20, 255))
d = ImageDraw.Draw(prev)
for r in range(rows):
    for c in range(cols):
        t = im.crop((c * T, r * T, (c + 1) * T, (r + 1) * T)).resize((T * sc, T * sc), Image.NEAREST)
        prev.paste(t, (c * T * sc + 20, r * T * sc + 16), t)
        d.text((c * T * sc + 22, r * T * sc + 18), f"{c},{r}", fill=(255, 255, 0, 255))
prev.save(r"C:\Users\IHC\Documents\aether\tests\_wf_big.png")
print("saved _wf_big.png", prev.size)

# Also save individual promising cells at 8x
out = r"C:\Users\IHC\Documents\aether\tests\_wf_cells"
os.makedirs(out, exist_ok=True)
# Sample a grid of unique-looking tiles
for r in range(rows):
    for c in range(cols):
        t = im.crop((c * T, r * T, (c + 1) * T, (r + 1) * T))
        # skip fully transparent
        if t.getextrema()[3][1] == 0:
            continue
        t.resize((T * 8, T * 8), Image.NEAREST).save(os.path.join(out, f"c{c}_r{r}.png"))
print("cells saved")
