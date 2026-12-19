extends PanelContainer
class_name Mot

@export var mot: String = "";

@onready var _label: Label = %Texte;


func _ready() -> void:
	_apply();


func set_word(word: String) -> void:
	mot = word;
	_apply();


func _apply() -> void:
	if _label != null:
		_label.text = mot;
