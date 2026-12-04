extends Button
class_name ButtonFile

@export var content_return_on_pressed: String = "";

var display_text: String = "";
var status_text: String = "";
var is_ready: bool = false;

var _mastery_score: float = 0.0;
var _mastery_has_data: bool = false;
var _mastery_coverage: float = 1.0;
var _mastery_detail: String = "";

@onready var _mastery_dot: KnowledgeDot = %KnowledgeDot;

signal bt_pressed(content: String);


func _on_pressed():
	print("bt file pressed -> ", content_return_on_pressed);
	emit_signal("bt_pressed", content_return_on_pressed);

#
func _ready():
	is_ready = true;
	if display_text != "":
		%Label.text = display_text;
	%StatusLabel.text = status_text;
	%StatusLabel.visible = not status_text.is_empty();
	_apply_mastery();

#
func set_display_text(txt: String):
	display_text = txt;
	if is_ready:
		%Label.text = display_text;

func set_status(txt: String) -> void:
	status_text = txt;
	if is_node_ready() and %StatusLabel != null:
		%StatusLabel.text = status_text;
		%StatusLabel.visible = not status_text.is_empty();

func set_mastery(score: float, has_data: bool, coverage: float = 1.0, detail: String = "") -> void:
	_mastery_score = score;
	_mastery_has_data = has_data;
	_mastery_coverage = coverage;
	_mastery_detail = detail;
	if is_node_ready():
		_apply_mastery();

func _apply_mastery() -> void:
	if _mastery_dot != null:
		_mastery_dot.set_mastery(
			_mastery_score,
			_mastery_has_data,
			_mastery_coverage,
			_mastery_detail
		);
