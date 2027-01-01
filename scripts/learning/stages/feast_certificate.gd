extends Control
## Level 1.22: "হরফের অভিযাত্রী". The certificate of the whole stage (CertificateCard), given once with its small feast; its day is
## kept from the first time on, and it stays in "আমার ঝুলি" (ShelfPage.certificates).

signal finished
signal closed
signal home_requested

const Certificates = preload("res://scripts/family/certificates.gd")
const Card = preload("res://scripts/ui/certificate_card.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Certificates.remember_stage(Certificates.STAGE1)
	var card := Card.new()
	card.name = "Certificate"
	card.stage = Certificates.STAGE1
	card.given = true
	card.closed.connect(func() -> void:
		VoiceLines.stop()
		finished.emit()
		queue_free())
	add_child(card)
	VoiceLines.play_next("m29_2")
