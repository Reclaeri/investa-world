# Investakidz World — Detective Equipment Kit

Five original child-friendly stylized low-poly 3D props for an educational digital literacy game. Coordinated blue, teal, cream and warm yellow colors match the village-and-technology aesthetic. All GLBs are self-contained PBR models with no readable text, personal information, logos, images, external textures, cameras, lights or unrelated staging objects.

## Asset specifications

Dimensions below are approximate default-pose bounds in metres, using glTF/Godot Y-up coordinates. Every object is modelled at compact child-friendly handheld scale, with a grip-centered root instead of a ground-centered origin. All mesh transforms are applied; intentional part translations and pivots are retained. Display and camera fronts face local +Z in Godot. The magnifier handle extends downward from the lens; notebook and folder are front-facing and closed in their neutral exported pose.

| GLB | Triangles | W × H × D (m) | Mesh parts |
| --- | ---: | --- | ---: |
| `01_Investigation_Tablet.glb` | 2,996 | 0.229 × 0.153 × 0.040 | 3 |
| `02_Digital_Camera.glb` | 3,856 | 0.149 × 0.111 × 0.088 | 5 |
| `03_Magnifying_Glass.glb` | 1,780 | 0.122 × 0.226 × 0.035 | 2 |
| `04_Notebook_and_Pencil.glb` | 3,180 | 0.155 × 0.170 × 0.034 | 4 |
| `05_Document_Folder.glb` | 1,604 | 0.160 × 0.209 × 0.031 | 4 |

**Total: 13,416 triangles** for one instance of all five props.

## Named components and pivots

### Investigation tablet
- `Tablet_Protective_Body_and_Bezel`: rounded casing and molded rear details, root grip at right-hand side.
- `Tablet_Screen`: separate UV-mapped, blank blue glass display. Assign your own material or viewport texture using the normalized imported UVs.
- `Tablet_Action_Button`: independent face button, translate along local Z for pressing.

### Digital camera
- `Camera_Protective_Body`: stationary shell, cream face, grip, flash and status details. Root near right-side grip.
- `Camera_Lens_Assembly`: independent optical barrel, centered on optical axis. Move along local Z for a short extend/retract effect.
- `Camera_Shutter_Button`: separate yellow button with top-centered origin; local Y translation for pressing.
- `Camera_Rear_Display`: blank independent UV-mapped screen.
- `Camera_Rear_Control_Button`: separate circular rear button.

### Magnifying glass
- `Magnifier_Frame_and_Handle`: truly open annular frame and soft grip, object origin at center of handle.
- `Magnifier_Transparent_Lens`: separately named convex lens with simple tinted alpha blending (base-color alpha 0.26, glTF BLEND). Geometry is transparent, but does not simulate optical magnification or refraction. Add a shader or gameplay effect if needed. For web export, test transparency sorting in Compatibility renderer.

### Notebook with pencil
- `Notebook_Back_Pages_and_Binding`: stationary teal back, blank page block and spiral binding. Root near lower right edge.
- `Notebook_Front_Cover`: separate cover with pivot along left spine; rotate local Y (vertical hinge) to open.
- `Notebook_Pencil_Holder`: true open loop around the pencil.
- `Notebook_Removable_Pencil`: separate pencil positioned in holder with origin near a natural writing grip, so you can detach it or attach it to a character hand. The tip is deliberately blunt.

### Document folder
- `Folder_Tabbed_Back_and_Spine`: tabbed back and lower fold. Root near lower right hold.
- `Folder_Front_Cover`: independently movable front flap with lower-edge hinge pivot; rotate local X to open.
- `Folder_Removable_Blank_Documents`: independently selectable stack of blank sheets with no personal information.
- `Folder_Closure_Tab`: individually movable yellow closure tab pivoted near top fold.

## Godot 4 integration

1. Copy GLBs into the project and instance imported scenes. For handheld props, parent the prop root to the character hand attachment/socket and adjust rotation/position for the avatar grip.
2. Assign a material or viewport texture to either screen. Both displays have normalized UVs and no baked readable information.
3. Use the named component nodes to animate the buttons, lens, notebook cover, folder flap and closure tab. The pencil may be reparented/detached for writing actions.
4. Add your own pickup triggers, collision shapes, character attachment offsets, camera photo logic and digital literacy gameplay. No scripted device functions, rigs or pre-authored animation clips are included.
5. Test in Godot 4 with the Compatibility renderer and target browser.

## Verification

All five models passed GLB structural checks, finite vertex/normal data, triangle integrity, applied-transform and expected hierarchy checks. Both screens contain normalized UV coordinates, and the magnifier lens has a glTF alpha BLEND material. All files were reimported into Blender 4.3.2 and individual part transforms tested. Godot web runtime performance and material appearance have not been tested.

PNG previews show the actual exported geometry. The alternate preview illustrates rear device details, opened notebook/folder and transparent magnifier glass over the folder paper. Temporary render poses, studio lights and ground plane are excluded from all GLBs.
