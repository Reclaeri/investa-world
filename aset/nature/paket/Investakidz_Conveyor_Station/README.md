# Investakidz World — Recycling Conveyor Station

Original stylized, low-poly recycling conveyor, designed to complement the Investakidz waste pickups, collection basket, trolley and cleaning tools. Sage-green enamel, warm cream guards, muted golden accents, satin metal, and a dark teal rubber belt.

## Asset and scale

- GLB 2.0, meters and Y-up, with applied mesh scale/rotation.
- Overall width × height × length: approximately 1.957 × 1.133 × 2.509 m.
- Belt travel direction: local -Z (the entry end is positive Z).
- Belt clear width: 0.650 m; belt outer top: Y = 0.880 m.
- 14,702 triangles, 16 mesh nodes, 25 embedded opaque PBR materials; no external textures.
- Root is at ground level under the conveyor. Moving-part translations preserve their physical pivots.
- Preview waste objects demonstrate capacity and are not included in the GLB.
- No text or logos; the raised bin pictograms are generic shape cues.

## Node hierarchy

    Recycling_Conveyor_Station
      Station_Chassis_Rails_Chutes_Console
      Motor_Housing
      Conveyor_Belt
        Belt_Treads
      Roller_Entry
      Roller_Exit
      Start_Button
      Stop_Button
      Speed_Dial
      Indicator_Green
      Indicator_Amber
      Indicator_Red
      Bin_Organic
      Bin_Plastic
      Bin_Paper
      Bin_Metal

The continuous UV-mapped rubber belt shell stays in place while the visible low-profile tread strips travel around the full belt path as a single animated morph mesh. Roller nodes have centered axles along local X; control buttons, speed dial and indicator lamps have individual physical pivots. No actual motor/physics simulation is embedded.

## Synchronized motion

The GLB contains one animation named **Conveyor_Run_Loop**, duration 0.5333 seconds (one repeating tread pitch of 0.1833 m), with synced channels for Belt_Treads, Roller_Entry, and Roller_Exit. The last tread pattern matches the first spatially; the rollers have a three-fold symmetric end design and rotate by 120 degrees per pitch. Set the imported clip to linear loop in Godot. The default visual belt travel is approximately 0.344 m/s. Set the AnimationPlayer speed scale to change the displayed belt speed.

For example, from a gameplay scene that references the imported AnimationPlayer:

    func start_conveyor(player: AnimationPlayer, speed_multiplier: float = 1.0) -> void:
        var clip = player.get_animation("Conveyor_Run_Loop")
        clip.loop_mode = Animation.LOOP_LINEAR
        player.speed_scale = speed_multiplier
        player.play("Conveyor_Run_Loop")

    func stop_conveyor(player: AnimationPlayer) -> void:
        player.pause()

These snippets illustrate integration; no Godot script, collision shapes, sorting algorithm, or automatically driven pickup objects are bundled. Adjust the Godot gameplay velocity to track the visual belt speed.

## Controls

All control pivots face up in Godot:
- Start_Button: green cap with generic play pictogram; animate local Y downward about 0.008–0.012 m for a press.
- Stop_Button: coral cap with generic stop pictogram; animate local Y downward similarly.
- Speed_Dial: rotate about local Y, typically across a restricted arc.
- Indicator_Green, Indicator_Amber, Indicator_Red: separately named, individually colored lenses with separate embedded materials. Duplicate/adjust the material on the relevant instance to switch its emission strength as gameplay state changes.

## Four outputs

All four shallow ramps begin near the belt edge and slope into their own open bins. Categories and default color cues:

| Bin node | Color | Shape pictogram | Local bin center (X, Y, Z) |
|---|---|---|---|
| Bin_Organic | Green | Leaf | (0.805, 0, 0.90) |
| Bin_Plastic | Blue | Bottle | (0.805, 0, 0.30) |
| Bin_Paper | Muted yellow | Page | (0.805, 0, -0.30) |
| Bin_Metal | Lavender-gray | Can | (0.805, 0, -0.90) |

The bins are separated and named for independent gameplay interactions. Approximate inner top opening per bin: 0.48 × 0.45 m. Chute entry width is approximately 0.32 m. The preview depicts earlier waste pickups on the belt, demonstrating its 0.65 m width.

## Validation

GLB binary structure, index ranges, finite positions and normals, nondegenerate triangles, Y-up ground bounds, component names, independent pivots, eight morph targets, synchronized 0.5333-second motion channels, and tread-loop seam continuity were checked. The GLB was then re-imported into Blender, where both rollers turned by 60 degrees at midcycle and the tread vertices moved about 9.25 cm. Godot 4 web-runtime testing was not available.
