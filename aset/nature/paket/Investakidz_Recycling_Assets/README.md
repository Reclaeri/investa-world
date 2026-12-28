# Investakidz World — Recycling Pickups

Original stylized, low-poly 3D assets for a children’s educational recycling game.

## Files and dimensions

All dimensions are in meters (width × height × depth in glTF / Godot Y-up coordinates).

| GLB | Triangles | Dimensions (m) |
|---|---:|---|
| 01_Plastic_Bottle.glb | 1040 | 0.301 × 0.089 × 0.108 |
| 02_Aluminum_Can.glb | 1348 | 0.102 × 0.136 × 0.102 |
| 03_Flattened_Cardboard.glb | 660 | 0.276 × 0.046 × 0.184 |
| 04_Folded_Newspaper.glb | 298 | 0.179 × 0.024 × 0.239 |
| 05_Plastic_Cup.glb | 908 | 0.122 × 0.131 × 0.122 |
| 06_Food_Wrapper.glb | 976 | 0.312 × 0.026 × 0.108 |
| 07_Dry_Leaves.glb | 1518 | 0.245 × 0.060 × 0.215 |
| 08_Banana_Peel.glb | 880 | 0.275 × 0.108 × 0.238 |

Total mesh triangles: 7,628.

## Godot integration

- Import the GLB files into your Godot 4 project (for example, res://assets/recycling/).
- Each file contains exactly one static, named mesh at an identity transform. Its origin is centered on the footprint at the lowest point, with Y up in glTF.
- Materials are opaque, texture-free PBR materials. No external textures, text, logos, cameras, lights, or unrelated objects are bundled in the GLBs.
- These are static pickups; animate or move the item as a whole. No component requires independent articulation for normal gameplay.
- For pickup/conveyor behavior, instance the GLB beneath your own RigidBody3D or pickup scene and add a simple primitive or convex CollisionShape3D. Collision shapes and scripts are not included.
- For a stylized third-person camera, slightly enlarge the pickup scene uniformly if needed. Keep pivot at the floor/conveyor contact point. The preview intentionally enlarges the can and cup relative to the longer items for readability.

## Validation

GLB v2 binary structure, index ranges, finite positions/normals, zero-area triangle checks, identity transforms, bottom-centered Y-up bounds, and standalone Blender re-import checked. No Godot runtime or web export was available to test.
