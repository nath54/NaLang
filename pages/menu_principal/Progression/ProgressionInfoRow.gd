extends PanelContainer
class_name ProgressionInfoRow

# Simple read-only row used for subtopics, confusions and recent answers.

@onready var _title_label: Label = %TitleLabel;
@onready var _detail_label: Label = %DetailLabel;

var _title_text: String = "";
var _detail_text: String = "";
var _has_payload: bool = false;


func _ready() -> void:
	if _has_payload:
		_apply();


func setup(title_text: String, detail_text: String = "") -> void:
	_title_text = title_text;
	_detail_text = detail_text;
	_has_payload = true;
	if is_node_ready():
		_apply();


func _apply() -> void:
	_title_label.text = _title_text;
	_detail_label.text = _detail_text;
	_detail_label.visible = not _detail_text.is_empty();
