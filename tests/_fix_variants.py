"""Fix Brasswater color-variant textures: use full PNGs, hide roof overlay."""
import re, os

scene = r"C:\Users\IHC\Documents\aether\assets\game\tiles\brasswater\Brasswater\scenes\Brasswater.tscn"
text = open(scene, encoding="utf-8").read()

# Correct ext_resource paths to files that exist (full composites, no _base/_roof)
fixes = {
    'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/warehouse_red_base.png"':
        'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/warehouse_red.png"',
    'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/warehouse_red_roof.png"':
        'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/warehouse_red.png"',
    'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/warehouse_green_base.png"':
        'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/warehouse_green.png"',
    'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/warehouse_green_roof.png"':
        'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/warehouse_green.png"',
    'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/merchant_house_red_base.png"':
        'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/merchant_house_red.png"',
    'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/merchant_house_red_roof.png"':
        'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/merchant_house_red.png"',
    'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/merchant_house_green_base.png"':
        'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/merchant_house_green.png"',
    'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/merchant_house_green_roof.png"':
        'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/merchant_house_green.png"',
    'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/worker_house_red_base.png"':
        'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/worker_house_red.png"',
    'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/worker_house_red_roof.png"':
        'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/worker_house_red.png"',
    'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/worker_row_green_base.png"':
        'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/worker_row_green.png"',
    'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/worker_row_green_roof.png"':
        'path="res://assets/game/tiles/brasswater/Brasswater/assets/buildings/worker_row_green.png"',
}
for a, b in fixes.items():
    text = text.replace(a, b)

# For nodes using full-composite variants, hide the Roof child so roof isn't double-drawn
variant_ids = {"90_wh_red", "92_wh_gr", "94_mh_red", "96_mh_gr", "98_hs_red", "100_row_gr"}

# Split into node blocks and process building nodes that use variant facade ids
parts = re.split(r'(?=\[node name=")', text)
out = []
for block in parts:
    # If Facade uses a variant full texture, mark Roof invisible
    if 'type="Sprite2D"' in block and 'parent=' in block and 'Facade' in block:
        m = re.search(r'texture = ExtResource\("(\d+)"\)', block)
        if m and m.group(1) in variant_ids:
            # we'll handle roof in the following sibling - collect later
            pass
    out.append(block)

# Simpler line-based pass: when Facade texture is a variant id, set next Roof node visible=false
lines = text.splitlines(keepends=True)
result = []
i = 0
while i < len(lines):
    line = lines[i]
    result.append(line)
    if 'name="Facade"' in line or ('Facade' in line and line.startswith('[node')):
        # look ahead for texture in this node and Roof sibling
        j = i + 1
        facade_vid = None
        roof_line_idx = None
        while j < len(lines) and not lines[j].startswith('[node '):
            m = re.search(r'texture = ExtResource\("(\d+)"\)', lines[j])
            if m and facade_vid is None and 'Facade' in line:
                facade_vid = m.group(1)
            j += 1
        # scan sibling roof
        k = j
        while k < len(lines) and not lines[k].startswith('[node name="') or (k < len(lines) and 'Roof' not in lines[k] and lines[k].startswith('[node ')):
            if lines[k].startswith('[node ') and 'Roof' not in lines[k] and k > j:
                break
            if 'name="Roof"' in lines[k] or (lines[k].startswith('[node ') and 'Roof' in lines[k]):
                roof_line_idx = k
                break
            k += 1
            if k > j + 15:
                break
        if facade_vid in variant_ids and roof_line_idx is not None:
            # ensure visible = false on roof node
            if 'visible = false' not in lines[roof_line_idx]:
                result.append(lines[roof_line_idx])
                result.append('visible = false\n')
                i = roof_line_idx + 1
                continue
    i += 1

text = ''.join(result) if False else text  # keep original text; do a cleaner pass below

# Cleaner pass: for each [node ... Roof ...] that is child of a building whose Facade uses variant
blocks = re.split(r'(?=\[node name=")', text)
rebuilt = []
for bi, block in enumerate(blocks):
    rebuilt.append(block)
    if re.search(r'\[node name="Facade"', block) and any(f'ExtResource("{vid}")' in block for vid in variant_ids):
        # next block(s) until Roof
        pass

# Direct approach: inject visible=false into Roof nodes whose parent building Facade uses variants
# Find parent names of variant facades
parents = set()
for m in re.finditer(
    r'\[node name="Facade" type="Sprite2D" parent="Actors/([^"]+)"\][^\[]*texture = ExtResource\("(90_wh_red|92_wh_gr|94_mh_red|96_mh_gr|98_hs_red|100_row_gr)"\)',
    text,
    re.S,
):
    parents.add(m.group(1))
print("variant parents", len(parents), list(parents)[:8])

for parent in parents:
    # Roof node for this parent
    pat = r'(\[node name="Roof" type="Sprite2D" parent="Actors/%s"[^\]]*\])' % re.escape(parent)
    def add_vis(m):
        header = m.group(1)
        if 'visible' in header:
            return header
        return header + '\nvisible = false'
    text2, n = re.subn(pat, add_vis, text, count=1)
    if n:
        text = text2
        print("hid roof for", parent)

open(scene, "w", encoding="utf-8").write(text)
print("saved", scene)
