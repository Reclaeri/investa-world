# Investakidz World — Cleaning Tools

Original stylized low-poly 3D tools designed to match the Investakidz recycling pickups.

## Models

| GLB | Triangles | Width × height × reach length (m) |
|---|---:|---|
| 01_Litter_Picker.glb | 3,768 | 0.198 × 0.053 × 0.932 |
| 02_Broom.glb | 2,704 | 0.312 × 0.079 × 1.076 |
| 03_Dustpan.glb | 1,186 | 0.322 × 0.124 × 0.388 |
| 04_Cleaning_Gloves.glb | 3,856 | 0.366 × 0.044 × 0.261 |
| 05_River_Net.glb | 5,482 | 0.446 × 0.322 × 1.297 |

Total triangles: 16,996 across all five GLBs. Each uses opaque, embedded PBR materials; no textures or external dependencies.

## Hand attachment

- All GLBs are in meters, Y-up, with applied mesh rotations/scales. Handheld tools extend along local -Z (Godot forward), with the grip centered at the root origin (0,0,0). The model orientation is consistent; adjust the character attachment / bone socket rotation for your specific character.
- The gloves GLB has two individually named, rigid glove meshes, with the local pivot at each wrist. The pair root is centered between the wrists for display; reparent or duplicate each mesh to its corresponding hand attachment and reset its local placement. These are not skinned or finger-rigged.
- Each GLB contains only the intended tool geometry and, where needed, a named pivot or socket. The previews are display-only and may rescale each tool for clarity.

## Litter picker articulation

The default pose has open jaws. Locally rotate each jaw about its Y axis. Opposing rotation of approximately 16–18 degrees closes the gap; tune the endpoints for your target pickup size. The trigger has its own hinge pivot as well.

Scene hierarchy:
    Litter_Picker
      Picker_Body
      Jaw_Left
      Jaw_Right
      Picker_Trigger

Example for the imported root (GDScript, optional):

    func set_grab(amount: float) -> void:
        var t = clampf(amount, 0.0, 1.0)
        $Jaw_Left.rotation_degrees.y = -16.0 * t
        $Jaw_Right.rotation_degrees.y = 16.0 * t
        $Picker_Trigger.rotation_degrees.y = -10.0 * t

## River net capture socket

- The bowl is genuinely open geometry, woven from solid cords, with an internal depth of approximately 0.28 m and an opening about 0.39 × 0.45 m.
- The named Capture_Point node is located at (0, -0.192, -0.945) in Godot-local meters. Its yaw is +90 degrees so the earlier recycling plastic bottle can be parented to it at local identity and fit lengthwise in the basket.
- The 0.301 m recycling bottle was checked against the bowl profiles and fits inside with clearance. The gallery shows this bottle for demonstration only; the net GLB contains no bottle.

## Validation

Checked GLB v2 data, vertex/index integrity, finite normals and positions, absence of degenerate triangles, correct grip roots, picker hinge node transforms, glove wrist origins, net capture socket, and successful re-import in Blender. Tested the picker jaws by opposing rotations after re-import.

No Godot runtime/web build was run. Add your own simple collision shapes, hand attachment transforms, gameplay pickup logic and animations as required.
