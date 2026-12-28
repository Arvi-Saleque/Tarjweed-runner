extends Control
## Level 2.24: "রূপের অভিযাত্রী", the certificate of stage 2 (CertificateCard). It is given when the last check was passed; who has not passed
## yet plays the check again first and gets it then. It stays in the child's bag (ShelfPage.certificates).

signal finished
signal closed
signal home_requested

const Certificates = preload("res://scripts/family/certificates.gd")
const Card = preload("res://scripts/ui/certificate_card.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")


## The stars of the check that has just been done (0: none).
static func stars_now() -> int:
	return preload("res://scripts/learning/mission_screen.gd").stars_for(MissionSession.results) if MissionSession.results.has("check") else 0


## [shapes met, shapes known well, how many shapes there are, levels passed, levels, stars]
static func progress() -> Array:
	var shapes := {}
	var levels := 0
	var stars := 0
	for level: Dictionary in Curriculum.STAGE2:
		var id := str(level["id"])
		var last := level == Curriculum.STAGE2[-1]
		var won := maxi(Journey.stars(id), stars_now() if last else 0)
		levels += int(Journey.is_passed(id) or last and won >= Journey.PASS_STARS)
		stars += won
		for item: String in level["new"]:
			shapes[item] = true
	var met := 0
	var well := 0
	for item: String in shapes:
		var state := Mastery.state(item)
		met += int(state != "new")
		well += int(state in [Mastery.STATE_GOOD, Mastery.STATE_MASTERED])
	return [met, well, shapes.size(), levels, Curriculum.STAGE2.size(), stars]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if stars_now() < Journey.PASS_STARS and not Journey.is_passed(str(Curriculum.STAGE2[-1]["id"])):
		_go_on.call_deferred()
		return
	Certificates.remember_stage(Certificates.STAGE2)
	var card := Card.new()
	card.name = "Certificate"
	card.stage = Certificates.STAGE2
	card.given = true
	card.closed.connect(_go_on)
	add_child(card)


func _go_on() -> void:
	finished.emit()
	queue_free()
