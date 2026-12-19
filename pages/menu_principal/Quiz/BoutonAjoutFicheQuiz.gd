extends PanelContainer
class_name BoutonAjoutFicheQuiz

@export var texte: String = "";
@export var fiche_path: String = "";
var bt_texte: String = "add";

signal on_ajout(fiche_path: String, node: BoutonAjoutFicheQuiz);

@onready var _label: Label = %Label;
@onready var _button: Button = %Button;


func _ready() -> void:
	_label.text = texte;
	_button.text = tr(bt_texte);


func setup(text_value: String, path_value: String, action_key: String = "add") -> void:
	texte = text_value;
	fiche_path = path_value;
	bt_texte = action_key;
	if is_node_ready():
		_label.text = texte;
		_button.text = tr(bt_texte);


func _on_button_pressed() -> void:
	on_ajout.emit(fiche_path, self);
