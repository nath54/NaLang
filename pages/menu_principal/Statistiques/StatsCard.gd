class_name StatsCard
extends PanelContainer

# Reusable statistic card template.
# The card title can be edited directly in the inspector (`card_title`), while
# values and details are filled by the statistics page through `setup_value()`.

@export var card_title: String = "Statistic";
@export var initial_value: String = "0";
@export var initial_detail: String = "";

@onready var _title_label: Label = %TitleLabel;
@onready var _value_label: Label = %ValueLabel;
@onready var _detail_label: Label = %DetailLabel;

var _value_text: String = "";
var _detail_text: String = "";
var _has_custom_value: bool = false;


func _ready() -> void:
	_title_label.text = tr(card_title);
	_value_label.text = _value_text if _has_custom_value else initial_value;
	_detail_label.text = _detail_text if _has_custom_value else initial_detail;


func setup_value(value_text: String, detail_text: String = "") -> void:
	_value_text = value_text;
	_detail_text = detail_text;
	_has_custom_value = true;
	if is_node_ready():
		_value_label.text = _value_text;
		_detail_label.text = _detail_text;


func set_title(title_text: String) -> void:
	card_title = title_text;
	if is_node_ready():
		_title_label.text = tr(card_title);


func set_detail(detail_text: String) -> void:
	_detail_text = detail_text;
	_has_custom_value = true;
	if is_node_ready():
		_detail_label.text = _detail_text;
