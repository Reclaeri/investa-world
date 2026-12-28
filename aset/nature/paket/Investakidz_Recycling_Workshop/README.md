# Investakidz World — Recycling Workshop Kit

Ten original stylized low-poly GLB 2.0 assets, matching the Investakidz recycling series. Warm maple, cream, sage green, muted yellow, blue and aqua form a consistent friendly village-workshop palette. Every GLB is self-contained (simple PBR color materials, no external textures). No readable text, brand names, cameras, lights or unrelated stage objects.

## Asset specifications

Dimensions are approximate world-space bounds in metres (W × H × D, glTF/Godot coordinates). All freestanding objects use ground-centered roots. The handheld screwdriver and hammer intentionally use grip-centered roots to support hand attachment; their geometry therefore extends below their roots in their default orientation. Positive Y is up; the fronts of scene objects face +Z. All mesh transforms are baked, with intentional component pivot offsets retained.

| GLB | Triangles | Bounds (m) | Named mesh components |
| --- | ---: | --- | ---: |
| `01_Workbench.glb` | 2,240 | 1.550 × 0.911 × 0.848 | 2 |
| `02_Material_Shelf.glb` | 2,092 | 0.921 × 1.143 × 0.446 | 1 |
| `03_Recycled_Plastic_Planks.glb` | 222 | 1.150 × 0.057 × 0.444 | 3 |
| `04_Recycled_Metal_Brackets.glb` | 900 | 0.428 × 0.120 × 0.121 | 3 |
| `05_Toy_Screwdriver.glb` | 540 | 0.339 × 0.076 × 0.082 | 1 |
| `06_Toy_Hammer.glb` | 592 | 0.208 × 0.346 × 0.098 | 1 |
| `07_Blueprint_Board.glb` | 782 | 0.438 × 0.367 × 0.180 | 1 |
| `08_Modular_Park_Bench.glb` | 2,548 | 1.160 × 0.858 × 0.546 | 4 |
| `09_Plant_Pot.glb` | 1,048 | 0.290 × 0.246 × 0.290 | 2 |
| `10_Three_Compartment_Recycling_Bin.glb` | 2,932 | 1.090 × 0.550 × 0.458 | 4 |

**Total triangles for one instance of each asset: 13,896.**

## Modular park bench

The bench imports completely assembled, with four direct child mesh nodes. Every component is separately movable and revealable. The two leg assemblies include the backrest support posts. The seat contains three recycled plastic slats; the backrest contains two slats. Small molded flecks suggest recycled plastic.

| Part | Origin in Godot local XYZ (m) |
| --- | --- |
| `Bench_Backrest` | (0.000, 0.724, -0.215) |
| `Bench_Leg_Left` | (-0.490, 0.000, 0.000) |
| `Bench_Leg_Right` | (0.490, 0.000, 0.000) |
| `Bench_Seat` | (0.000, 0.469, 0.000) |

Suggested assembly sequence: hide all four parts initially, reveal both legs, reveal the seat, then reveal the backrest. In Godot, each mesh is a separate Node3D/MeshInstance3D within the imported scene. Use visibility, a Tween, or AnimationPlayer to reveal or move each part to its original imported local position. The exploded preview is a staging arrangement only; it is not baked into the GLB.

## Other interactive components

- `Workbench_Drawer`: separate mesh on the workbench with recessed tray and grip. Translate along local +Z to pull open. The large maple tabletop is intentionally unobstructed in the actual workbench GLB.
- `Plank_Aqua`, `Plank_Blue`, `Plank_Gold`: separate individual planks, center pivots for pickups. Each is roughly 1.15 m long, matching the bench seat slats.
- `Metal_Bracket_1`, `Metal_Bracket_2`, `Metal_Bracket_3`: separate rounded L-brackets with actual modeled bolt holes in both faces.
- `Toy_Screwdriver`: grip-centered root; shaft points along local +X. Rounded, blunt toy tip.
- `Toy_Hammer`: grip-centered root; head above grip along local +Y. Soft, blunt mallet-style hammer head.
- Blueprint board: freestanding tilted display with an illustrated bench drawing, no readable text.
- `Plant_Pot_Hollow_Container` and `Plant_Pot_Saucer`: independent nodes; pot has a real open cavity. No plant is included, allowing you to add one if needed.
- `Bin_Plastic_Container`, `Bin_Paper_Container`, `Bin_Metal_Container`: each is a separately movable open-topped bin, within the shared support frame. Colors match earlier machines: blue plastic, muted yellow paper, lavender metal. Raised pictograms are modeled rather than textured.

## Godot 4 integration

1. Copy individual GLBs into your project. Godot can import them as instanced 3D scenes. Use inherited scenes or wrapper scenes for your game scripts so custom changes survive reimport.
2. Add simple collision shapes and pickup/interaction areas as needed. The GLBs contain visual assets, not game logic or collisions.
3. Use the named bench parts for progressive assembly and the independent materials for collecting/drag-and-drop. Move tool roots to hand sockets; adjust local hand alignment for your character.
4. The single GLB for the planks and brackets contains three separately named meshes, not one fused mesh. You can instance or duplicate each child for individual pickups.
5. The models are designed for a lightweight web scene. Test material appearance and performance in Godot’s Compatibility renderer and your target browser.

## Verification

All 10 GLB files passed binary, hierarchy, finite geometry, triangle integrity, root and baked-transform checks. All were reimported into Blender 4.3.2 and tested for independent child-node transforms. No Godot web-runtime test was performed. No pre-authored assembly animation, collision data, or game scripts are included.

Three PNG presentation renders show the overview, material/tool detail, and separated bench parts. These arrangements, cameras, and studio floor are not included in any GLB.
