extends Button
class_name ButtonDiscussion

@export var texte: String = "";

@onready var _label: Label = %Label;


func _ready() -> void:
	focus_mode = FOCUS_NONE;
	_label.text = texte;


func set_title(txt: String) -> void:
	texte = txt;
	if is_node_ready() and _label != null:
		_label.text = texte;
