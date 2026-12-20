extends Control

const PAGE_SIZE: int = 100;
const ELT_FICHE_SCENE: PackedScene = preload(
	"res://pages/menu_principal/FichesCustom/EltFiche.tscn"
);

var fiche_path: String = "";
var readonly: bool = false;
var _elements: Dictionary = {};
var _element_ids: Array[String] = [];
var _page_index: int = 0;
var _page_count: int = 1;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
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
		#
		_page_count = maxi(1, ceili(float(_element_ids.size()) / float(PAGE_SIZE)));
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
			readonly
		);
		eltfiche.element_pressed.connect(_on_element_pressed);
		%Elts_Container.add_child(eltfiche);
	#
	UiLib.configure_scroll_touch(%ScrollContainer);
	for child in %Elts_Container.get_children():
		if child is EltFiche:
			(child as EltFiche).mouse_filter = Control.MOUSE_FILTER_PASS;
	_update_page_controls();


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
