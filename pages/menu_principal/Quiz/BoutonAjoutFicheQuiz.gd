extends PanelContainer
class_name BoutonAjoutFicheQuiz

const TAP_MAX_DISTANCE: float = 12.0;

@export var texte: String = "";
@export var fiche_path: String = "";
@export var is_selected: bool = false;
@export var bt_texte: String = "add";

signal on_ajout(fiche_path: String, node: BoutonAjoutFicheQuiz);
signal on_remove(fiche_path: String, node: BoutonAjoutFicheQuiz);

@onready var _label: Label = %Label;
@onready var _button: Button = %Button;

var _press_active: bool = false;
var _press_position: Vector2 = Vector2.ZERO;

func update_visual() -> void:

	# Ensure node is ready
	if not is_node_ready():
		return;

	# Color
	if bt_texte == "add":
		if is_selected:
			self_modulate = "#acca7e";
			_button.text = tr("remove");
		else:
			self_modulate = "#ffffff";
			_button.text = tr("add");

	# Text
	_label.text = texte;


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS;
	_button.mouse_filter = Control.MOUSE_FILTER_IGNORE;
	update_visual();


func setup(
	text_value: String,
	path_value: String,
	selected: bool = false,
	action_key: String = "add"
) -> void:

	# Update attributes
	texte = text_value;
	fiche_path = path_value;
	bt_texte = action_key;
	is_selected = selected;

	# Update visual
	update_visual();


# Emit signal and update state
func _on_button_pressed() -> void:
	if is_selected:
		is_selected = false;
		update_visual();
		on_remove.emit(fiche_path, self);
	else:
		is_selected = true;
		update_visual();
		on_ajout.emit(fiche_path, self);


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton;
		if mouse_event.button_index != MOUSE_BUTTON_LEFT:
			return;
		if mouse_event.pressed:
			_press_active = true;
			_press_position = mouse_event.position;
		elif _press_active:
			_press_active = false;
			if mouse_event.position.distance_to(_press_position) <= TAP_MAX_DISTANCE:
				_on_button_pressed();
	elif event is InputEventScreenTouch:
		var touch_event: InputEventScreenTouch = event as InputEventScreenTouch;
		if touch_event.pressed:
			_press_active = true;
			_press_position = touch_event.position;
		elif _press_active:
			_press_active = false;
			if touch_event.position.distance_to(_press_position) <= TAP_MAX_DISTANCE:
				_on_button_pressed();
