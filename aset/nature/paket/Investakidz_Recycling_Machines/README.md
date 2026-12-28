# Investakidz World — Recycling Machine Pack

Four original, stylized, child-friendly fictional recycling machines. The category palette matches the Investakidz conveyor: blue plastic, muted yellow paper, lavender metal and fresh green compost, with shared cream and dark green accents.

## Asset specifications

All dimensions are in metres, using glTF/Godot Y-up, front +Z. Bounds include the default open lid. Each GLB has one ground-centred root and 10 separately named mesh nodes. Mesh geometry has baked transforms; intentional pivot position and lid pose are retained as node transforms. Each GLB is self-contained, with simple PBR color materials and no textures, text, cameras, lights or unrelated staging objects.

| File | Triangles | Size (W × H × D) | Input aperture (W × D) |
| --- | ---: | --- | --- |
| `01_Plastic_Recycling_Machine.glb` | 5,444 | 0.843 × 1.286 × 0.835 m | 0.416 × 0.296 m |
| `02_Paper_Processing_Machine.glb` | 5,200 | 0.913 × 1.191 × 0.792 m | 0.504 × 0.248 m |
| `03_Metal_Processing_Machine.glb` | 5,872 | 0.823 × 1.318 × 0.861 m | 0.392 × 0.300 m |
| `04_Compost_Machine.glb` | 5,378 | 0.845 × 1.286 × 0.861 m | 0.420 × 0.310 m |

## Named components

Each asset uses a prefix of Plastic, Paper, Metal or Compost. For example, Plastic_Lid is the lid of the plastic machine.

- `*_Machine_Housing`: combined static chassis, recessed input, output bay, gauge frame and decorative details.
- `*_Lid`: hinge at rear edge; default rotation X = -68° (open), 0° (closed).
- `*_Control_Lever`: rotates around local X; demonstration extends to 25°.
- `*_Control_Button`: local -Z movement of 0.01 m for pressing into the panel.
- `*_Indicator_Ready` and `*_Indicator_Amber`: independently controllable emissive mesh lenses; animate visibility/emission or duplicate materials for each instance.
- `*_Progress_Glass`: separate translucent lens, glTF alpha BLEND, factor 0.28.
- `*_Progress_Fill`: bottom-centred fill origin; local Y scale 1 = 60%, 1.6667 = full, 0 = empty.
- `*_Output_Tray`: moves forward along local +Z by up to 0.10 m.
- Product mesh: child of the output tray; show/hide or detach/instantiate a collectible as appropriate.

- `Plastic_Output_Recycled_Plastic_Pieces` (Plastic_Recycling_Machine)
- `Paper_Output_Recycled_Paper_Sheets` (Paper_Processing_Machine)
- `Metal_Output_Recycled_Metal_Components` (Metal_Processing_Machine)
- `Compost_Output_Compost_Bag` (Compost_Processing_Machine)

## Processing_Demo animation

A 3-second demonstration at 30 fps, included with each GLB. It starts with the lid open, closes the lid, presses the button and pulls the lever, fills the gauge, extends the output tray, opens the lid, then returns to the starting pose. The indicator lights are separate but not animated by the demo clip; set them using gameplay logic. Product meshes are visible throughout the demonstration; hide them until processing completes if desired. This clip illustrates an imaginary simplified process and does not simulate real machinery.

## Godot 4 integration

1. Copy the GLBs into your Godot project and let the importer create scenes. Use an inherited scene or instantiate them under your own Node3D so custom gameplay scripts survive reimport.
2. For web export, use the Compatibility renderer and test alpha blending of the progress lens on the target browser.
3. Play Processing_Demo through the imported AnimationPlayer, or drive the independent pivots/visibility using an AnimationPlayer, Tween or gameplay script. For precise interaction, keep the machine static while the player interacts with it.
4. Add simple box collision shapes, an Area3D for intake detection, and an output pickup trigger to your own scene. The GLBs deliberately contain no physics, scripts, or automatic waste-to-product conversion.
5. Use the product node as a visual reward. It can be duplicated or detached as part of a pickup system.

## Verification

Four self-contained GLB 2.0 files validated for finite vertex data, non-degenerate triangles, ground-centred roots, expected node hierarchies, translucent progress material and synchronized animation tracks. Reimported into Blender 4.3.2 with lid, lever, button, fill and tray/product motion verified at multiple frames. Godot browser runtime performance and material appearance have not been tested.

The two PNGs in the pack are presentation renders only; studio floor, lights and camera are not part of any GLB.
