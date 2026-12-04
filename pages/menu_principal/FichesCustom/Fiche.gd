extends Control

var fiche_path: String = "";
var readonly: bool = false;
var elt_node := preload("res://pages/menu_principal/FichesCustom/EltFiche.tscn");

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Global.ouverture_fiche != "":
		readonly = Global.ouverture_fiche_readonly;
		var fiche_path_: String = Global.ouverture_fiche;
		Global.ouverture_fiche = "";
		#
		fiche_path = fiche_path_;
		if not Lib.charge_fiche(fiche_path_):
			%Titre.text = tr("Fiche introuvable");
			return;
		var data: Dictionary = Global.loaded_fiches.get(fiche_path_, {});
		#
		%Titre.text = tr("Fiche : %s") % Lib.get_fiche_nom(fiche_path_);
		#
		var elements: Dictionary = data.get("elements", {});
		for element_id in elements.keys():
			var elt: Dictionary = elements[element_id];
			var wds1: Array = elt.get(Global.current_lang_src, []);
			var wds2: Array = elt.get(Global.current_lang_dst, []);
			if wds1.is_empty() and wds2.is_empty():
				continue;
			#
			var eltfiche: EltFiche = elt_node.instantiate();
			eltfiche.words_1 = wds1;
			eltfiche.words_2 = wds2;
			eltfiche.sheet_id = Lib.get_fiche_id(fiche_path_);
			eltfiche.element_id = str(element_id);
			eltfiche.lang_src = Global.current_lang_src;
			eltfiche.lang_dst = Global.current_lang_dst;
			eltfiche.readonly = readonly;
			%Elts_Container.add_child(eltfiche);
		#
		if readonly:
			%Bt_modif.visible = false;
		else:
			%Bt_modif.pressed.connect(_on_bt_modif_pressed);
		#
		var container: VBoxContainer = $CenterContainer/Container;
		var hint: Label = Lib.make_hint_label(tr("Tap a word to see its details. Use Quiz to practice this sheet."));
		container.add_child(hint);
		container.move_child(hint, $CenterContainer/Container/HBoxContainer2.get_index() + 1);


func _on_bt_modif_pressed() -> void:
	Global.ouverture_fiche = fiche_path;
	Global.ouverture_fiche_readonly = false;
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/EditFiche.tscn");


func _on_bt_retour_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/ListeFiches.tscn");
