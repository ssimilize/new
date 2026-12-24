# What the weather pictures still need (24 Dec, 20:28Z)

For version 5 of the concept page (`design/wild/page`, insert with `python design/wild/page/make/weather/pics.py in`). One small look each, then the full size.

- `scenes/gold_front.luau` (golden front): the monsters, trees and riders are good. There is no wall, only big orange balls: `wp_ground` and `wp_wall` go over
  20,000 triangles for one mesh, so the kit leaves them plain. Split the wall into pieces, less detail in its balls; the golden and the green side of the ground
  as two meshes; camera closer and lower, so that the wall fills the sky.
- `scenes/cat_cloud.luau` (a cat wrings a cloud out): lift the front paws round the cloud (pose `wool` does not lift them), move the cloud forward, aim the
  camera higher so that her head and the hero on it are in the picture, lower and warmer sun.
