KoiMilGayaaaa - Godot 3.6 GLES2 conversion draft

This package contains the converted project configuration, main scene,
scripts and smoke shader.

IMPORTANT: the large animation frame folders are intentionally not included.
Copy your existing assets/Q1 and assets/Q2 folders into this project folder,
preserving their names and file paths. The scene references those PNGs.

Open project.godot in Godot 3.6. This is a first conversion pass and still
requires validation in the Godot 3.6 editor. Godot 4 scene serialization and
Godot 3 SpriteFrames serialization differ; inspect any import/parser errors.

The 3D PointCloud and Camera3D are not included. The cleaned scene supplied
for conversion already had those removed.
