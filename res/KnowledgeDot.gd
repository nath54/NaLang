extends Control
class_name KnowledgeDot

# Petit indicateur circulaire de maîtrise.
# Gris = jamais travaillé, rouge = à revoir, orange = en progrès, vert = maîtrisé.

@export var dot_radius: float = 7.0
@export var outline_width: float = 1.0

var _score: float = 0.0
var _has_data: bool = false
var _coverage: float = 0.0
var _detail: String = ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	custom_minimum_size = Vector2(
		dot_radius * 2.0 + outline_width * 2.0,
		dot_radius * 2.0 + outline_width * 2.0
	)
	queue_redraw()


func set_mastery(score: float, has_data: bool, coverage: float = 1.0, detail: String = "") -> void:
	_score = clampf(score, 0.0, 1.0)
	_has_data = has_data
	_coverage = clampf(coverage, 0.0, 1.0)
	_detail = detail
	_update_tooltip()
	queue_redraw()


func _update_tooltip() -> void:
	if not _has_data:
		tooltip_text = tr("Not practiced yet")
		return
	#
	var status: String = tr(Tracking.get_mastery_status(_score, true))
	var percent: int = int(round(_score * 100.0))
	tooltip_text = "%s — %d %%" % [status, percent]
	if _coverage < 0.999:
		tooltip_text += " — " + (tr("Coverage: %d %%") % int(round(_coverage * 100.0)))
	if not _detail.is_empty():
		tooltip_text += " — " + _detail


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	#
	var center: Vector2 = size * 0.5
	var color: Color = Tracking.get_mastery_color(_score, _has_data)
	draw_circle(center, dot_radius, color)
	# Léger contour pour détacher le point du fond.
	draw_arc(center, dot_radius, 0.0, TAU, 32, color.darkened(0.25), outline_width, true)
