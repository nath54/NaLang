extends Button
class_name ButtonFiche

@export var texte: String = "";

var _mastery_score: float = 0.0;
var _mastery_has_data: bool = false;
var _mastery_coverage: float = 1.0;
var _mastery_detail: String = "";

@onready var _mastery_dot: KnowledgeDot = %KnowledgeDot;
@onready var _label: Label = %Label;


func _ready() -> void:
	focus_mode = FOCUS_NONE;
	_label.text = texte;
	_apply_mastery();


func set_title(txt: String) -> void:
	texte = txt;
	if is_node_ready() and _label != null:
		_label.text = texte;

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
