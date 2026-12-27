extends RefCounted
## ShapeWays - how the hand goes over the body of a joined shape, in the body's own box (0..1, y down), from the right to the
## left. Taken from the font's own outline (art_source/stage2/tools/ways.py), the teeth set in by hand. Letters with the same
## body share a way; what is only a dot apart is written alike.

const BODIES := {
	"ba@initial": [[0.86, 0.05], [0.83, 0.22], [0.89, 0.48], [0.90, 0.62], [0.75, 0.79], [0.51, 0.83], [0.02, 0.84]],
	"ba@medial": [[0.99, 0.76], [0.75, 0.76], [0.58, 0.62], [0.60, 0.08], [0.55, 0.45], [0.46, 0.60], [0.32, 0.75], [0.01, 0.76]],
	"ba@final": [[0.99, 0.77], [0.77, 0.76], [0.64, 0.60], [0.68, 0.06], [0.63, 0.50], [0.55, 0.67], [0.36, 0.78], [0.16, 0.75], [0.08, 0.62], [0.04, 0.37], [0.04, 0.04]],
}
## Letter -> whose body it has.
const LIKE := {"02_ba": "ba", "03_ta": "ba", "04_tha": "ba"}


static func of(item: String) -> Array:
	var at := item.find("@")
	return BODIES.get(str(LIKE.get(item.substr(0, at), "")) + item.substr(at), []) if at > 0 else []
