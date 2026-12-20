extends PanelContainer
class_name ProgressionWordRow

# Clickable word row used on the sheet/lesson progression pages.

signal pressed;

@onready var _dot: KnowledgeDot = %KnowledgeDot;
@onready var _word_label: Label = %WordLabel;
@onready var _detail_label: Label = %DetailLabel;
@onready var _score_label: Label = %ScoreLabel;
@onready var _progress_bar: ProgressBar = %ProgressBar;
@onready var _hit_button: Button = %HitButton;

var _word_text: String = "";
var _detail_text: String = "";
var _score: float = 0.0;
var _score_text: String = "";
var _has_data: bool = false;
var _has_payload: bool = false;


func _ready() -> void:
	_hit_button.pressed.connect(_on_hit_button_pressed);
	if _has_payload:
		_apply();


func setup(
	word_text: String,
	detail_text: String,
	score: float,
	score_text: String,
	has_data: bool = true
) -> void:
	_word_text = word_text;
	_detail_text = detail_text;
	_score = clampf(score, 0.0, 1.0);
	_score_text = score_text;
	_has_data = has_data;
	_has_payload = true;
	if is_node_ready():
		_apply();


func _apply() -> void:
	_word_label.text = _word_text;
	_detail_label.text = _detail_text;
	_detail_label.visible = not _detail_text.is_empty();
	_score_label.text = _score_text;
	_progress_bar.value = _score * 100.0;
	_dot.set_mastery(_score, _has_data, 1.0, _detail_text);


func _on_hit_button_pressed() -> void:
	pressed.emit();
