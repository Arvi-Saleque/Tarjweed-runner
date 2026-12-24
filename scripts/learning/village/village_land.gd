extends RefCounted
## VillageLand - where the lanes, yards and garden earth of "my village" lie.
## Read by tools/blender/places/plan.py, which paints the land from it
## (assets/premium/myvillage/T_Land.png). Things here have no painted shadow:
## most of the village can be moved, so its shadows are the light's.

const PLACES := [
]
## Trodden earth: [[x, z] ..., half width] and round yards [x, z, radius].
const PATHS := [
	[[[-32.0, -7.6], [32.0, -7.6]], 1.0],
	[[[-1.0, -6.6], [0.8, -3.4], [2.4, -0.6], [2.6, 3.0], [2.2, 5.0]], 0.62],
	[[[2.6, -0.4], [6.6, -2.4], [8.3, -4.6]], 0.50],
	[[[2.4, 3.4], [-0.6, 4.4], [-4.6, 4.9], [-9.6, 4.4]], 0.45],
	[[[5.0, 1.2], [8.6, 2.0], [11.6, 2.8]], 0.55],
	[[[-26.0, 5.6], [26.0, 5.6]], 0.42],
	[[[-10.7, -9.2], [-9.2, -7.8]], 0.8],
]
const YARDS := [
	[3.0, 0.6, 3.6],
	[-1.8, 3.7, 1.6],
	[11.2, -2.6, 1.6],
	[-12.4, -9.8, 2.2],
]
