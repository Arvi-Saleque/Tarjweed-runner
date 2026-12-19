Big sky files for PCs (Extreme mode)
====================================

Copy Poly Haven "Pure Sky" EXR (or HDR) files here, keeping their download
names. Git ignores this folder, and the Android and Web exports leave it out,
so these big files stay on your PC.

  kloofendal_48d_partly_cloudy_puresky_2k.exr   kloofendal_48d_partly_cloudy_puresky_4k.exr
  qwantani_sunset_puresky_2k.exr                 qwantani_sunset_puresky_4k.exr
  qwantani_dusk_1_puresky_2k.exr                 qwantani_dusk_1_puresky_4k.exr
  qwantani_night_puresky_2k.exr                  qwantani_night_puresky_4k.exr
  kloofendal_overcast_puresky_2k.exr             kloofendal_overcast_puresky_4k.exr

Which size the game uses (scripts/extreme/extreme_sky.gd):
  PC, graphics High   -> 4K, else 2K, else 1K
  PC, graphics Medium -> 2K, else 1K
  Graphics Low, phone, browser -> 1K (the 1K files are in ../hdri/)

After copying, open the project in Godot once so it imports them (the first
import of a 4K file takes a while). Keep Godot's default import settings for
these files: Compress Mode "Lossless" and Mipmaps off.
