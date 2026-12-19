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
var _icon_texture: Texture2D = null;
var _mastery_visible: bool = true;

@onready var _mastery_dot: KnowledgeDot = %KnowledgeDot;
@onready var _icon: TextureRect = %TextureRect;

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
	_apply_icon();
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

func set_icon(texture: Texture2D) -> void:
	_icon_texture = texture;
	if is_node_ready():
		_apply_icon();

func set_mastery_visible(visible_value: bool) -> void:
	_mastery_visible = visible_value;
	if is_node_ready() and _mastery_dot != null:
		_mastery_dot.visible = _mastery_visible;

func set_as_parent_folder(up_icon: Texture2D = null) -> void:
	if up_icon != null:
		set_icon(up_icon);
	set_mastery_visible(false);

func _apply_icon() -> void:
	if _icon != null and _icon_texture != null:
		_icon.texture = _icon_texture;

func _apply_mastery() -> void:
	if _mastery_dot != null:
		_mastery_dot.visible = _mastery_visible;
		_mastery_dot.set_mastery(
			_mastery_score,
			_mastery_has_data,
			_mastery_coverage,
			_mastery_detail
		);
