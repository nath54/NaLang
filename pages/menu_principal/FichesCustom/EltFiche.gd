extends PanelContainer
class_name EltFiche

signal element_pressed(element_id: String);

const TAP_MAX_DISTANCE: float = 12.0;

@export var words_1: Array = [];
@export var words_2: Array = [];
@export var sheet_id: String = "";
@export var element_id: String = "";
@export var lang_src: String = "";
@export var lang_dst: String = "";
var difficulty: int = -1;
var readonly: bool = false;
var _press_active: bool = false;
var _press_position: Vector2 = Vector2.ZERO;

const MOT_SCENE: PackedScene = preload("res://pages/menu_principal/FichesCustom/Mot.tscn");
const VIDE_SCENE: PackedScene = preload("res://pages/menu_principal/FichesCustom/Vide.tscn");

@onready var _mastery_dot: KnowledgeDot = %KnowledgeDot;
@onready var _difficulty_label: Label = %DifficultyLabel;


func setup(
	words_src: Array,
	words_dst: Array,
	sheet: String,
	element: String,
	src_lang: String,
	dst_lang: String,
	is_readonly: bool,
	difficulty_value: Variant = null
) -> void:
	words_1 = words_src;
	words_2 = words_dst;
	sheet_id = sheet;
	element_id = element;
	lang_src = src_lang;
	lang_dst = dst_lang;
	readonly = is_readonly;
	difficulty = _parse_difficulty(difficulty_value);
	if is_node_ready():
		_refresh_mastery_dot();
		_refresh_difficulty_label();
		set_words_col(%Col1, words_1);
		set_words_col(%Col2, words_2);

func _ready() -> void:
	_refresh_mastery_dot();
	_refresh_difficulty_label();

func _parse_difficulty(value: Variant) -> int:
	if typeof(value) == TYPE_INT:
		return int(value);
	if typeof(value) == TYPE_FLOAT:
		var rounded: float = round(float(value));
		if is_equal_approx(float(value), rounded):
			return int(rounded);
	return -1;

func _refresh_difficulty_label() -> void:
	if _difficulty_label == null:
		return;
	if difficulty >= 0:
		_difficulty_label.text = tr("Difficulty: %d") % difficulty;
	else:
		_difficulty_label.text = tr("Difficulty: unknown");

func _refresh_mastery_dot() -> void:
	if _mastery_dot == null:
		return;
	if sheet_id.is_empty() or element_id.is_empty():
		_mastery_dot.set_mastery(0.0, false);
		return;
	#
	var tries: int = Tracking.get_tries(sheet_id, element_id, lang_src, lang_dst);
	var score: float = Tracking.get_score(sheet_id, element_id, lang_src, lang_dst);
	var detail: String = "";
	if tries > 0:
		detail = tr("Attempts: %d") % tries;
	_mastery_dot.set_mastery(score, tries > 0, 1.0, detail);

func set_words_col(col: VBoxContainer, word_list: Array) -> void:
	# Cleaning
	for c in col.get_children():
		c.queue_free();
	# Colone
	col.add_child(VIDE_SCENE.instantiate());
	for w in word_list:
		var mot: Mot = MOT_SCENE.instantiate();
		mot.set_word(w);
		col.add_child(mot);
	col.add_child(VIDE_SCENE.instantiate());


func _on_col_1_ready() -> void:
	set_words_col(%Col1, self.words_1);


func _on_col_2_ready() -> void:
	set_words_col(%Col2, self.words_2);


func _on_bt_edit_ready() -> void:
	%Bt_edit.visible = false;


func _on_bt_supr_ready() -> void:
	%Bt_supr.visible = false;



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
				element_pressed.emit(element_id);
	elif event is InputEventScreenTouch:
		var touch_event: InputEventScreenTouch = event as InputEventScreenTouch;
		if touch_event.pressed:
			_press_active = true;
			_press_position = touch_event.position;
		elif _press_active:
			_press_active = false;
			if touch_event.position.distance_to(_press_position) <= TAP_MAX_DISTANCE:
				element_pressed.emit(element_id);
