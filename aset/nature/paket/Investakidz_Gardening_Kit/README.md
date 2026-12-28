# Investakidz World — Gardening Kit

Original stylized low-poly garden tools and three simplified plant varieties, matching the warm village-and-technology aesthetic of the Investakidz recycling and workshop kits. Sage greens, cream, muted yellow, terracotta, fresh leaves and ripe fruit colors are shared across the objects. All 16 GLB 2.0 files are self-contained, using simple PBR color materials, with no external textures, readable text, logos, cameras or studio objects.

## Asset specifications

Dimensions are the approximate bounds in metres, using glTF / Godot Y-up and +Z facing front. The hand shovel intentionally has its root at the middle of the grip (blade points local +X), while all containers and plant stages use a planting/ground-centred root. Very small stem footprints can extend about 1 mm below the origin for solid ground contact. Mesh transforms are applied, with intentional part placement and pivots retained.

| GLB | Triangles | W × H × D (m) | Named mesh parts |
| --- | ---: | --- | ---: |
| `01_Hand_Shovel.glb` | 960 | 0.426 × 0.062 × 0.127 | 1 |
| `02_Seed_Pouch.glb` | 792 | 0.156 × 0.196 × 0.093 | 3 |
| `03_Compost_Bucket.glb` | 1,390 | 0.351 × 0.384 × 0.306 | 3 |
| `04_Garden_Pot.glb` | 1,364 | 0.284 × 0.230 × 0.284 | 3 |
| `05_Sunflower_Seed.glb` | 208 | 0.095 × 0.028 × 0.054 | 1 |
| `06_Sunflower_Sprout.glb` | 188 | 0.105 × 0.112 × 0.053 | 2 |
| `07_Sunflower_Young.glb` | 708 | 0.190 × 0.233 × 0.137 | 2 |
| `08_Sunflower_Mature.glb` | 2,364 | 0.283 × 0.583 × 0.187 | 3 |
| `09_Tomato_Seed.glb` | 172 | 0.094 × 0.029 × 0.064 | 1 |
| `10_Tomato_Sprout.glb` | 188 | 0.091 × 0.103 × 0.038 | 2 |
| `11_Tomato_Young.glb` | 1,116 | 0.193 × 0.185 × 0.133 | 2 |
| `12_Tomato_Mature.glb` | 4,140 | 0.284 × 0.434 × 0.198 | 5 |
| `13_Lettuce_Seed.glb` | 162 | 0.086 × 0.020 × 0.038 | 1 |
| `14_Lettuce_Sprout.glb` | 188 | 0.086 × 0.085 × 0.052 | 2 |
| `15_Lettuce_Young.glb` | 1,404 | 0.162 × 0.108 × 0.166 | 3 |
| `16_Lettuce_Mature.glb` | 3,536 | 0.282 × 0.172 × 0.283 | 4 |

Total for one instance of every exported file (including all 12 alternate plant stages): **18,880 triangles**.
Total for the four garden objects and the three mature plants only: **14,546 triangles**.

## Growth stages

Each variety is authored as four separate GLBs, with a shared ground-centred root. The seed assets are deliberately oversized collectibles, not literal real-world seed sizes. The stems, leaves, flower head and fruits use simplified stylized shapes for legibility in a third-person camera.

| Plant | Seed | Sprout | Young plant | Mature |
| --- | --- | --- | --- | --- |
| Sunflower | 05 | 06 | 07 | 08 |
| Tomato | 09 | 10 | 11 | 12 |
| Lettuce | 13 | 14 | 15 | 16 |

The mature sunflower has a separate flower-head node, the mature tomato has three independently movable fruit nodes, and both lettuce stages have separate leaf-ring groups. The young plant stages are the three seedlings requested. The preview progression is a staged lineup only; no extra variants or scene assets have been fused into the GLBs.

## Interactive parts

- `Shovel_Grip_and_Scoop`: grip-centred root; shallow curved, wide blunt blade. Blade direction local +X; adjust hand socket orientation for your character.
- `Seed_Pouch_Cloth_Body`, `Seed_Pouch_Drawstring`, `Seed_Pouch_Seed_Embossing`: named independent meshes. The drawstring is positioned at the neck. No opening or untying animation is included.
- `Compost_Bucket_Hollow_Body`: genuinely hollow open bucket.
- `Compost_Bucket_Removable_Compost`: independent inside fill, show/hide after compost is used.
- `Compost_Bucket_Swing_Handle`: centered pivot at local (0, 0.192, 0), aligned with X-axis hinge attachments. Rotate about local X for swing motion.
- `Garden_Pot_Open_Container`, `Garden_Pot_Saucer`, `Garden_Pot_Removable_Soil`: independent pot parts. Planting surface height is approx. 0.186 m above pot root. Hide the soil to show the open interior.
- `Sunflower_Mature_Flower_Head`: movable sunflower bloom, centered at head.
- `Tomato_Mature_Fruit_1`, `Tomato_Mature_Fruit_2`, `Tomato_Mature_Fruit_3`: separately moveable ripe or ripening fruits.
- Plant stem and leaf nodes are independent, allowing simple optional sway or reveal animations.

## Godot 4 integration

1. Copy the GLBs into your project and instantiate the imported scenes under your game logic. Keep your scripts in a wrapper scene or inherited scene.
2. For growth, choose a plant variety and keep just its active stage instanced at a planting anchor. Replace the stage scene at the same translation/rotation/scale when watering or time progression completes. A plant in the supplied pot should use a planting anchor around (0, 0.186, 0) relative to the pot root.
3. For the bucket, animate the local X rotation of the named handle node; change fill visibility for full / empty states. Hide or remove fruit nodes when harvested.
4. Add simple gameplay CollisionShape3D, interaction Areas, pickups and growth timers externally. No collision shapes, game logic, rigging, or preauthored animation clips are included.
5. Test the assets in Godot 4 Compatibility renderer and your target web browser.

## Validation

All 16 GLB files checked for binary format, hierarchy, finite vertex and normal data, triangle integrity, transforms, and expected roots. Each model was reimported into Blender 4.3.2 and checked for independent child-node transforms, including the bucket handle and mature tomato fruit parts. Godot web-runtime performance and material appearance have not been tested.

PNG presentation renders show the gardening kit, growth stages and tools. Lighting, camera, floor and presentation positions are not included in the GLBs. The growth chart shows sunflower / tomato / lettuce from top to bottom and seed / sprout / young / mature left to right.
