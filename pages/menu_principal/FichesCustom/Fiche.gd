extends Control

const PAGE_SIZE: int = 100;

var fiche_path: String = "";
var readonly: bool = false;
var elt_node := preload("res://pages/menu_principal/FichesCustom/EltFiche.tscn");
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
		_render_page(0);
		#
		if readonly:
			%Bt_modif.visible = false;
		else:
			%Bt_modif.pressed.connect(_on_bt_modif_pressed);
		if Global.ui_locale != "fr":
			%HintLabel.text = tr("Tap a word to see its details. Use Quiz to practice this sheet.");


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
		var eltfiche: EltFiche = elt_node.instantiate();
		eltfiche.words_1 = wds1;
		eltfiche.words_2 = wds2;
		eltfiche.sheet_id = Lib.get_fiche_id(fiche_path);
		eltfiche.element_id = element_id;
		eltfiche.lang_src = Global.current_lang_src;
		eltfiche.lang_dst = Global.current_lang_dst;
		eltfiche.readonly = readonly;
		%Elts_Container.add_child(eltfiche);
	#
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


func _on_bt_retour_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/ListeFiches.tscn");
