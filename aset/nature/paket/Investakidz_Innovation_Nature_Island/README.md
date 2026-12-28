# Investakidz World — Innovation & Nature Island
Original stylized educational-game asset pack for Digital Detective and Power Up the Island.

## Inventory
- 46 independently importable 3D GLB models, plus one ready-arranged workstation assembly GLB.
- 16 individual PNG assets (6 evidence illustrations and 10 transparent desktop icons).
- 11 major-set previews, one in each requested folder.
- **51,776 triangles** across the 46 independent models, excluding the optional workstation arrangement. The optional assembly has 7,886 triangles and reuses the same designs; do not load its components twice.
- Asset_Manifest.json lists exact filenames, dimensions, triangle counts, node names, and PNG sizes.
- All 3D materials are embedded in the GLBs; there are no required external 3D texture maps. PNGs are separate game artwork.

| Folder | Independent GLBs | PNG art |
|---|---:|---:|
| Digital_Detective/Computer_Workstation | 11 | 0 |
| Digital_Detective/Investigation_Board | 1 | 0 |
| Digital_Detective/Evidence_Images | 0 | 6 |
| Digital_Detective/Desktop_Icons | 0 | 10 |
| Power_Up_the_Island/Solar_Panel | 1 | 0 |
| Power_Up_the_Island/Wind_Turbine | 1 | 0 |
| Power_Up_the_Island/Generator | 1 | 0 |
| Power_Up_the_Island/Technician_Workshop | 13 | 0 |
| Power_Up_the_Island/Energy_Control_Station | 2 | 0 |
| Power_Up_the_Island/Energy_Network_Miniatures | 8 | 0 |
| Power_Up_the_Island/Connectors | 8 | 0 |

## Import in Godot 4

1. Extract the pack and copy both mission folders into your Godot project's assets folder. Preview.png files are for reference only; omit them from game export if desired.
2. Import each GLB as a 3D scene. Instantiate the root separately, or use the optional assembled workstation if preferred.
3. Units are meters. Grounded props generally use the bottom center or ground plane origin; grippable tools and replacement parts use hand/grip or component-center origins. Main/front faces look toward +Z in Godot, Y is up, X is width. Neutral root transforms are applied. Individual child rest poses (e.g. tilted cards) retain meaningful local translations and rotations.
4. Animate named child nodes using your AnimationPlayer, Tween, or mission scripts. Parent attachments to the corresponding root or node. The exact names of all children are in Asset_Manifest.json; suffixes on reused names distinguish locally exported nodes.
5. The materials are simple physically based colors using roughness and limited metalness. A few energy channels have mild emissive color. The transparent magnifier is alpha blended. Use per-instance materials when changing lights or charge state so another instance is not unintentionally changed.
6. For UI meshes, assign a StandardMaterial3D using a ViewportTexture from a SubViewport or an unshaded canvas-generated image. These are individual planar meshes with normalized UVs. Match the viewport aspect ratio to the surface dimensions. Front-facing surfaces are generally +Z; solar surface and horizontal small status elements face their authored normal. If a viewport renders vertically flipped in your particular setup, flip UV Y in its material.
7. For GL Compatibility, use ordinary texture/color emission for glowing channels (glow/bloom post-processing is not required). Avoid high-res textures on every miniature; use small atlas/materials if your project needs fewer draw calls.

## Digital Detective

### Computer workstation
- 00_Investigation_Workstation_Assembly.glb is a ready-arranged version. Individual models 01–11 may instead be placed yourself. The desk surface is 0.74 m high and approximately 1.58 × 0.78 m. Display, keyboard, mouse, swivel chair, lamp, tray, three folder props, and notebook are individually reusable.
- Monitor_Display_Surface is a normalized-UV two-triangle plane, with a 0.548 × 0.317 m visible area. Assign your Godot desktop UI here.
- Chair_Swivel_Seat_and_Back rotates around its lift post. Mouse_Scroll_Wheel may rotate. Lamp_Lower_Arm, Lamp_Upper_Arm, Lamp_Shade use nested joints; their hinges are on local X. Folder_Cover and Notebook_Cover use separate hinges. No keys contain text.

### Investigation board
- The board set includes the freestanding frame, cork panel, lower shelf, four Photo_Card roots, four Note_Card roots, two Document_Sheet roots, ten individual Evidence_Pin nodes, six Connecting_String nodes, two folder props, and one magnifier.
- Each photo, note and document has separate cardstock and a blank normalized-UV Display_Surface. Move the parent card root to rearrange it. Pin and string nodes are separate, so a script can hide/reposition them; scale or replace a string mesh as needed when its endpoints change.
- Evidence images intentionally have no real identifying information, dates or event text. The garden and harbor are original illustrations, not real photographs. Poster and interface composition has intentional blank spaces.

### Evidence PNG guide
Coordinates below refer to the original image pixels with origin at top left; use as approximate content rectangles, then adjust for font size and UI theme. All images can be shown stand-alone in a TextureRect.
- Community garden and old harbor: 1200 × 800, no text needed.
- Community notice board: 1200 × 800, three blank paper regions (left portrait card; upper and lower right cards). They have small artistic angle offsets. Use text overlays aligned to the respective cards.
- Festival poster: 900 × 1200. Approximate title rectangle (120,166,660,230). Three event info fields (222,449,514,54), (222,561,514,54), (222,673,514,54). Use date, location and organizer in the three rows in that order, or assign your preferred fields.
- Simulated message card: 1200 × 800. Header/profile field (169,63,407,60); message field (92,200,1012,155); shared-photo area (115,416,617,278) and blank adjacent area (742,416,344,278).
- Official information card: 1200 × 800. Header field (183,67,834,77); info row fields (195,241,897,91), (195,402,897,91), (195,563,897,91).
- Icons: each individual 256 × 256 RGBA PNG has a transparent canvas and no baked labels. The contact preview is not a spritesheet for gameplay.

## Power Up the Island

### Solar panel station
- Solar_Panel_Hinge is a parent at the cross-axis center; rotate around local X. The authored fixed starting pitch is 19 degrees, baked into the children. Solar_Panel_Frame, Solar_Cell_Surface_Dirt_Overlay_UV, and Solar_Cell_Division_Grid are children of the hinge. The cell plane spans 1.47 × 0.88 m and has normalized UVs for clean/dirty state or dirt masks.
- The stand, end caps, angle-adjustment handle, control box, button and Solar_Control_Display_Surface are distinct components. The handle pivot is at the hinge axis. Keep the angle and handle state synchronized in gameplay. The small control display is 0.211 × 0.105 m. This is a fictional simulator, not real maintenance equipment.

### Wind turbine
- Turbine_Rotor_Pivot is at the central bearing. Rotate around local Z in Godot; it carries the separate hub and all three individually named blades.
- Foundation, tower, generator housing and maintenance access panel are independently named. The base panel pivots near its left vertical side (local Y in Godot). Limit animation ranges to avoid intersections. Large turbine is approximately 5.93 m tall; the mini turbine uses the same visual design.
- Blades have muted orange tips for visibility.

### Virtual generator
- Generator_Removable_Protective_Cover can be lifted or removed; default GLB pose is closed. Preview intentionally shows the cover moved to the side.
- Generator_Mounting_Base, Generator_Housing, Generator_Central_Axle, Generator_Large_Gear, Generator_Small_Gear, Generator_Coupling, and Generator_Core are separate.
- Axle, gears, coupling and core rotate around local X. The gears have modeled open center holes and collars. They are fictional puzzle parts, not dimensioned real engineering parts; use snapping tolerances and your own assembly sequence. No exposed wiring or real-world electrical repair procedure is included.

### Technician workshop
- Independent workbench, diagnostic tablet, cleaning brush, toolbox, tray, 3 replacement gears, centered replacement axle, 2 virtual connector modules, nested adjustable lamp, and component shelf with individually named bins/cases.
- Diagnostic_Tablet_Display_Surface is separate (0.216 × 0.129 m) and blank. Tablet root is near the right-hand grip. Brush root is near the handle. Toolbox_Hinged_Lid rotates about local X with left/right latches separately named. Its preview shows the lid open; GLB is closed.
- Replacement gears are centered on the rotational axis (local Y for the horizontal default orientation in Godot); the axle is centered and aligned local X. The fictional connector module strips can change material independently.

### Energy control and battery
- Energy_Main_Monitor_Display (1.025 × 0.61 m) and Energy_Status_Panel_Display (0.31 × 0.078 m) are separate normalized-UV planes.
- Four allocation rocker switches rotate around their local X hinge, with four separate indicator lights. Three Rotating_Control_Knob nodes rotate around local Y in Godot. Energy_Meter_Rotating_Needle rotates around local Y at the center of the gauge.
- Battery cabinet is independently importable. Five Battery_Charge_Segment nodes and three battery status lights support separately driven active/inactive colors.

### Miniature facilities
- Eight individual puzzle models, each with a 0.61 × 0.61 m neutral base and a separate Connection_Point_Glow mesh on the front edge. The miniature wind turbine has a separate nested rotor pivot; use local Z.
- Miniature footprints are deliberately standardized for easy grid placement. Heights vary to communicate recognizable building silhouettes. The connection points are fictional; trigger them with your own puzzle state rather than real electricity.

### Connector modules
- The four path shapes have centered piece roots and distinct Connector_Energy_Flow_Channel meshes. Decorator cables have Cable_Energy_Flow_Channel; source and destination sockets have Socket_Glow_Channel.
- Rotate flat puzzle pieces about local Y in Godot. Attach via your own snap grid and connection logic. Straight and junction path ends sit about 0.247 m from the center; these pieces are virtual, safe-looking puzzle modules, not real electrical connectors.

## Validation and limitations
GLB binary structure, root hierarchy, modeled geometry, finite vertex normals/positions, zero-area triangle check, normalized UV display surfaces, and Blender GLB re-import were checked. Preview scenes were rendered from the actual geometry, with studio floor and lights excluded from GLBs. Preview layout positions are illustrative. GLBs contain no baked game UI or personal information, no brand marks, and no background scenes.
No Godot project scripts, runtime electrical logic, collision bodies, animation clips, characters, audio, or particle effects are included. These assets are prepared for Godot 4 web workflows but Godot runtime and browser performance were not tested. Set up collisions, hand sockets, animation limits, and shader/ViewportTexture logic to suit your project.
