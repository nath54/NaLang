extends Control

const DATA_PATH: String = "res://data/fiches/";
@onready var ListeFiches = %ListeFiches;

var bt_node = preload("res://pages/menu_principal/FichesCustom/Bt_Fiche.tscn");

func _on_bt_retour_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");

func add_fiche_button(f_name: String, f_path: String, readonly: bool) -> ButtonFiche:
	var mbt: ButtonFiche = bt_node.instantiate();
	mbt.texte = f_name;
	ListeFiches.add_child(mbt);
	#
	mbt.pressed.connect(click_fiche_bt.bind(f_path, readonly));
	#
	return mbt;


func click_fiche_bt(fp: String, readonly: bool) -> void:
	Global.ouverture_fiche = fp;
	Global.ouverture_fiche_readonly = readonly;
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/Fiche.tscn");


func _ready() -> void:
	#
	var sheet_count: int = 0;
	for fp in Lib.get_fiches():
		if not fp.ends_with(".json"):
			continue;
		#
		var langs: Array[String] = Lib.get_fiche_langs(fp);
		#
		if (Global.current_lang_src in langs) and (Global.current_lang_dst in langs):
			#
			var readonly: bool = not Lib.is_custom_fiche(fp);
			var label: String = Lib.get_fiche_nom(fp);
			if not readonly:
				label += " " + tr("(perso)");
			var mbt: ButtonFiche = add_fiche_button(label, fp, readonly);
			#
			var mastery: Dictionary = Lib.get_sheet_mastery(
				fp,
				Global.current_lang_src,
				Global.current_lang_dst
			);
			var coverage: float = float(mastery.get("coverage", 0.0));
			var detail: String = tr("Coverage: %d %%") % int(round(coverage * 100.0));
			mbt.set_mastery(
				float(mastery.get("score", 0.0)),
				bool(mastery.get("has_data", false)),
				coverage,
				detail
			);
			sheet_count += 1;
	#
	if sheet_count == 0:
		var hint: Label = Lib.make_hint_label(tr("No sheets for this language pair yet. Create one with +."));
		ListeFiches.add_child(hint);
	else:
		var hint: Label = Lib.make_hint_label(tr("Practice a sheet in Quiz to improve its mastery."));
		ListeFiches.add_child(hint);
		ListeFiches.move_child(hint, 0);

func _on_bt_nouvelle_fiche_pressed() -> void:
	Global.ouverture_fiche = "";
	Global.ouverture_fiche_readonly = false;
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/EditFiche.tscn");

