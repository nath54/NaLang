extends PanelContainer
class_name EltFiche

@export var words_1: Array = [];
@export var words_2: Array = [];
@export var sheet_id: String = "";
@export var element_id: String = "";
@export var lang_src: String = "";
@export var lang_dst: String = "";
var readonly: bool = false;

const MOT_SCENE: PackedScene = preload("res://pages/menu_principal/FichesCustom/Mot.tscn");
const VIDE_SCENE: PackedScene = preload("res://pages/menu_principal/FichesCustom/Vide.tscn");

@onready var _mastery_dot: KnowledgeDot = %KnowledgeDot;


func setup(
	words_src: Array,
	words_dst: Array,
	sheet: String,
	element: String,
	src_lang: String,
	dst_lang: String,
	is_readonly: bool
) -> void:
	words_1 = words_src;
	words_2 = words_dst;
	sheet_id = sheet;
	element_id = element;
	lang_src = src_lang;
	lang_dst = dst_lang;
	readonly = is_readonly;
	if is_node_ready():
		_refresh_mastery_dot();
		set_words_col(%Col1, words_1);
		set_words_col(%Col2, words_2);

func _ready() -> void:
	_refresh_mastery_dot();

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
