extends Control

const PAGE_SIZE: int = 100;
const ELT_FICHE_SCENE: PackedScene = preload(
	"res://pages/menu_principal/FichesCustom/EltFiche.tscn"
);
const SORT_DEFAULT: int = 0;
const SORT_ALPHA_SRC: int = 1;
const SORT_ALPHA_DST: int = 2;
const SORT_KNOWLEDGE: int = 3;
const SORT_DIFFICULTY: int = 4;
const UNKNOWN_DIFFICULTY: int = -1;

var fiche_path: String = "";
var readonly: bool = false;
var _elements: Dictionary = {};
var _element_ids: Array[String] = [];
var _default_element_ids: Array[String] = [];
var _default_order_index: Dictionary = {};
var _sort_keys: Dictionary = {};
var _sort_mode: int = SORT_DEFAULT;
var _sort_descending: bool = false;
var _page_index: int = 0;
var _page_count: int = 1;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_sort_controls();
	if Global.ouverture_fiche != "":
		readonly = Global.ouverture_fiche_readonly;
		var fiche_path_: String = Global.ouverture_fiche;
		Global.ouverture_fiche = "";
		#
		fiche_path = fiche_path_;
		if not Lib.charge_fiche(fiche_path_):
			%Titre.text = tr("Sheet not found");
			return;
		#
		%Titre.text = tr("Sheet: %s") % Lib.get_fiche_nom(fiche_path_);
		#
		_elements = Lib.get_fiche_elements(fiche_path_);
		for element_id in _elements.keys():
			var elt: Dictionary = _elements[element_id];
			var wds1: Array = elt.get(Global.current_lang_src, []);
			var wds2: Array = elt.get(Global.current_lang_dst, []);
			if wds1.is_empty() and wds2.is_empty():
				continue;
			_element_ids.append(str(element_id));
		_default_element_ids = _element_ids.duplicate();
		_default_order_index.clear();
		for i in range(_default_element_ids.size()):
			_default_order_index[_default_element_ids[i]] = i;
		_sort_elements();
		#
		var initial_page: int = clampi(
			Global.ouverture_fiche_page if Global.ouverture_fiche_page >= 0 else 0,
			0,
			_page_count - 1
		);
		Global.ouverture_fiche_page = -1;
		_render_page(initial_page);
		#
		if readonly:
			%Bt_modif.visible = false;
		else:
			%Bt_modif.pressed.connect(_on_bt_modif_pressed);
		%Bt_progression.visible = not _element_ids.is_empty();
		%Bt_progression.pressed.connect(_on_bt_progression_pressed);
		_refresh_return_label();
		%HintLabel.text = tr(
			"Tap a word to see its progression. Use Quiz to practice this sheet."
		);


func _render_page(page_index: int) -> void:
	_page_index = clampi(page_index, 0, _page_count - 1);
	#
	for child in %Elts_Container.get_children():
		%Elts_Container.remove_child(child);
		child.queue_free();
	#
	var start: int = _page_index * PAGE_SIZE;
	var end: int = mini(start + PAGE_SIZE, _element_ids.size());
	for i in range(start, end):
		var element_id: String = _element_ids[i];
		var elt: Dictionary = _elements[element_id];
		var wds1: Array = elt.get(Global.current_lang_src, []);
		var wds2: Array = elt.get(Global.current_lang_dst, []);
		#
		var eltfiche: EltFiche = ELT_FICHE_SCENE.instantiate();
		eltfiche.setup(
			wds1,
			wds2,
			Lib.get_fiche_id(fiche_path),
			element_id,
			Global.current_lang_src,
			Global.current_lang_dst,
			readonly,
			elt.get("difficulty", null)
		);
		eltfiche.element_pressed.connect(_on_element_pressed);
		%Elts_Container.add_child(eltfiche);
	#
	UiLib.configure_scroll_touch(%ScrollContainer);
	for child in %Elts_Container.get_children():
		if child is EltFiche:
			(child as EltFiche).mouse_filter = Control.MOUSE_FILTER_PASS;
	_update_page_controls();


func _setup_sort_controls() -> void:
	%LabelSort.text = tr("Sort:");
	%LabelOrder.text = tr("Order:");
	for i in range(%OptionSort.item_count):
		%OptionSort.set_item_text(i, tr(%OptionSort.get_item_text(i)));
	for i in range(%OptionOrder.item_count):
		%OptionOrder.set_item_text(i, tr(%OptionOrder.get_item_text(i)));
	_sort_mode = clampi(%OptionSort.selected, SORT_DEFAULT, SORT_DIFFICULTY);
	_sort_descending = %OptionOrder.selected == 1;


func _element_text(element_id: String, lang: String) -> String:
	var elt: Variant = _elements.get(element_id, {});
	if typeof(elt) != TYPE_DICTIONARY:
		return "";
	var words: Variant = (elt as Dictionary).get(lang, []);
	if words is Array:
		var parts: PackedStringArray = PackedStringArray();
		for word in words:
			parts.append(str(word));
		return " / ".join(parts);
	return str(words);


func _element_difficulty(element_id: String) -> int:
	var elt: Variant = _elements.get(element_id, {});
	if typeof(elt) != TYPE_DICTIONARY:
		return UNKNOWN_DIFFICULTY;
	var value: Variant = (elt as Dictionary).get("difficulty", null);
	if typeof(value) == TYPE_INT:
		return int(value);
	if typeof(value) == TYPE_FLOAT:
		var rounded: float = round(float(value));
		if is_equal_approx(float(value), rounded):
			return int(rounded);
	return UNKNOWN_DIFFICULTY;


func _build_sort_key(element_id: String) -> Variant:
	match _sort_mode:
		SORT_ALPHA_SRC:
			return _element_text(element_id, Global.current_lang_src).to_lower();
		SORT_ALPHA_DST:
			return _element_text(element_id, Global.current_lang_dst).to_lower();
		SORT_KNOWLEDGE:
			return Tracking.get_score(
				Lib.get_fiche_id(fiche_path),
				element_id,
				Global.current_lang_src,
				Global.current_lang_dst
			);
		SORT_DIFFICULTY:
			return _element_difficulty(element_id);
	return 0;


func _compare_sort_ids(a: String, b: String) -> bool:
	var comparison: int = 0;
	if _sort_mode == SORT_DIFFICULTY:
		var diff_a: int = int(_sort_keys.get(a, UNKNOWN_DIFFICULTY));
		var diff_b: int = int(_sort_keys.get(b, UNKNOWN_DIFFICULTY));
		var unknown_a: bool = diff_a < 0;
		var unknown_b: bool = diff_b < 0;
		if unknown_a != unknown_b:
			return not unknown_a;
		if not unknown_a and diff_a != diff_b:
			comparison = -1 if diff_a < diff_b else 1;
	elif _sort_mode == SORT_KNOWLEDGE:
		var score_a: float = float(_sort_keys.get(a, 0.0));
		var score_b: float = float(_sort_keys.get(b, 0.0));
		if not is_equal_approx(score_a, score_b):
			comparison = -1 if score_a < score_b else 1;
	else:
		var text_a: String = str(_sort_keys.get(a, ""));
		var text_b: String = str(_sort_keys.get(b, ""));
		if text_a != text_b:
			comparison = -1 if text_a.nocasecmp_to(text_b) < 0 else 1;
	if comparison != 0:
		if _sort_descending:
			return comparison > 0;
		return comparison < 0;
	return int(_default_order_index.get(a, 0)) < int(_default_order_index.get(b, 0));


func _sort_elements() -> void:
	_element_ids.clear();
	_sort_keys.clear();
	if _default_element_ids.is_empty():
		_page_count = 1;
		return;
	var sorted_ids: Array[String] = _default_element_ids.duplicate();
	if _sort_mode == SORT_DEFAULT:
		if _sort_descending:
			sorted_ids.reverse();
		_element_ids = sorted_ids;
		_page_count = maxi(1, ceili(float(_element_ids.size()) / float(PAGE_SIZE)));
		return;
	for element_id in _default_element_ids:
		_sort_keys[element_id] = _build_sort_key(element_id);
	sorted_ids.sort_custom(func(a, b): return _compare_sort_ids(a, b));
	_element_ids = sorted_ids;
	_page_count = maxi(1, ceili(float(_element_ids.size()) / float(PAGE_SIZE)));


func _refresh_sorted_page() -> void:
	if _default_element_ids.is_empty():
		return;
	_sort_elements();
	_render_page(0);


func _on_option_sort_item_selected(index: int) -> void:
	_sort_mode = clampi(index, SORT_DEFAULT, SORT_DIFFICULTY);
	_refresh_sorted_page();


func _on_option_order_item_selected(index: int) -> void:
	_sort_descending = index == 1;
	_refresh_sorted_page();


func _update_page_controls() -> void:
	%PageControls.visible = _page_count > 1;
	%PageSpinBox.prefix = tr("Page") + " ";
	%PageSpinBox.suffix = " / %d" % _page_count;
	%PageSpinBox.max_value = _page_count;
	%PageSpinBox.set_value_no_signal(_page_index + 1);
	%Bt_prev.disabled = _page_index <= 0;
	%Bt_next.disabled = _page_index >= _page_count - 1;


func _on_bt_prev_pressed() -> void:
	_render_page(_page_index - 1);


func _on_bt_next_pressed() -> void:
	_render_page(_page_index + 1);


func _on_page_spinbox_value_changed(value: float) -> void:
	_render_page(int(value) - 1);


func _on_bt_modif_pressed() -> void:
	Global.ouverture_fiche = fiche_path;
	Global.ouverture_fiche_readonly = false;
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/EditFiche.tscn");


func _refresh_return_label() -> void:
	if Global.fiche_return_scene.ends_with("Quiz_result.tscn"):
		%BackLabel.text = tr("Back to results");
	elif Global.fiche_return_scene.ends_with("Cours.tscn"):
		%BackLabel.text = tr("Back to course");
	else:
		%BackLabel.text = tr("Back");


func _on_bt_progression_pressed() -> void:
	if fiche_path.is_empty():
		return;
	Global.progression_target = {
		"type": "sheet",
		"sheet_path": fiche_path,
		"readonly": readonly,
		"sheet_page": _page_index,
	};
	Global.progression_return_scene = (
		"res://pages/menu_principal/FichesCustom/Fiche.tscn"
	);
	Global.progression_back_target = {};
	get_tree().change_scene_to_file(
		"res://pages/menu_principal/Progression/Progression.tscn"
	);


func _on_element_pressed(element_id: String) -> void:
	if fiche_path.is_empty() or element_id.is_empty():
		return;
	Global.progression_target = {
		"type": "word",
		"sheet_path": fiche_path,
		"element_id": element_id,
		"readonly": readonly,
		"sheet_page": _page_index,
	};
	Global.progression_return_scene = (
		"res://pages/menu_principal/FichesCustom/Fiche.tscn"
	);
	Global.progression_back_target = {};
	get_tree().change_scene_to_file(
		"res://pages/menu_principal/Progression/Progression.tscn"
	);


func _on_bt_retour_pressed() -> void:
	if not Global.fiche_return_scene.is_empty():
		var target_scene: String = Global.fiche_return_scene;
		Global.fiche_return_scene = "";
		get_tree().change_scene_to_file(target_scene);
		return;
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/ListeFiches.tscn");
