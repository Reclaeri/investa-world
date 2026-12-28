# Investakidz World — Waste Collection Set

Two original stylized low-poly collection assets designed to complement the Investakidz recycling pickups and cleaning tools. Green molded plastic, warm cream rims, muted yellow handles/hubs and a satin metal trolley frame.

## Models and scale

| Model | Triangles | Overall width × height × depth |
|---|---:|---|
| 01_Collection_Basket.glb | 4,316 | 0.757 × 0.278 × 0.408 m (including handles) |
| 02_Recycling_Trolley.glb | 6,828 | 0.780 × 0.922 × 0.858 m |
| Total | 11,144 | |

Both models are in meters, GLB 2.0, with Y-up orientation, applied mesh rotations and scale, and a ground-level central root. Materials are opaque, texture-free PBR materials embedded in the GLB. Individual moving-part translations are retained intentionally so the pivots remain correct.

## Collection basket

- Open top, actual vent cutouts and modeled interior floor.
- Approximate usable opening: 0.526 × 0.372 m. The larger overall width includes the two handles.
- The body can accommodate the plastic bottle, aluminum can and folded newspaper pickups previously created for Investakidz World. The previews show these existing pickups solely to demonstrate capacity; they are not included in the GLB.
- Root at the ground beneath the basket footprint. Separate side handles have hinge origins for optional folding.

Hierarchy:
    
    Collection_Basket
      Basket_Body
      Basket_Handle_Left
      Basket_Handle_Right

The handle axes are local Z in Godot. Their pivot locations are approximately (-0.272, 0.226, 0) and (0.272, 0.226, 0) meters, relative to the basket root.

## Recycling trolley

- Open collection container with deep modeled interior, cream lip, three interior floor ribs and a satin metal chassis.
- The usable top opening is approximately 0.538 × 0.568 m; interior depth is roughly 0.37 m.
- Two separate 0.30 m diameter wheels with modeled rubber tires and hubcaps.
- Both wheel origins are centered on the axle at (-0.330, 0.150, 0.078) and (0.330, 0.150, 0.078) meters, relative to the root.
- Local -Z points toward the trolley's front; the push handle is at the rear. The front feet support the resting trolley. Tilt slightly onto its wheels for hand-pushed gameplay, if desired.

Hierarchy:

    Recycling_Trolley
      Trolley_Frame_And_Container
      Wheel_Left
      Wheel_Right

For a simple rolling effect in Godot, rotate the independent wheels around local X. An example with delta_distance measured in meters along forward local -Z:

    func roll_wheels(delta_distance: float) -> void:
        var angle = -delta_distance / 0.15
        $Wheel_Left.rotate_x(angle)
        $Wheel_Right.rotate_x(angle)

## Import and validation

Import both GLB files into your Godot 4 project. Instance them below a gameplay Node3D, set up appropriate simple collision shapes, and attach your movement, storage or interactable logic.

Checked GLB v2 structure, vertex/index ranges, finite vertex data, non-degenerate triangles, root ground bounds, and successful Blender re-import. Tested both trolley wheels with independent 90-degree axle-centered rotations and both basket handle pivots. The Godot 4 web runtime was not available for testing; collision shapes, scripts and animation clips are not bundled.
