extends Control

const DATA_PATH: String = "res://data/fiches/";
@onready var ListeFiches = %ListeFiches;

var bt_node = preload("res://pages/menu_principal/FichesCustom/Bt_Fiche.tscn");
var _sheet_buttons: Array[ButtonFiche] = [];
var _default_hint: String = "";

func _on_bt_retour_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");

func _make_search_key(text: String) -> String:
	var parts: Array[String] = [];
	for word in text.split(" ", false):
		var part: String = Lib.traite_txt(word);
		part = part.replace("→", "").replace("←", "");
		part = part.replace("—", "").replace("–", "").replace("−", "");
		if not part.is_empty():
			parts.append(part);
	if parts.is_empty():
		return "";
	return " " + " ".join(parts) + " ";


func add_fiche_button(f_name: String, f_path: String, readonly: bool) -> ButtonFiche:
	var mbt: ButtonFiche = bt_node.instantiate();
	mbt.texte = f_name;
	mbt.set_meta("search_key", _make_search_key(f_name));
	mbt.set_meta("sheet_path", f_path);
	ListeFiches.add_child(mbt);
	_sheet_buttons.append(mbt);
	#
	mbt.pressed.connect(click_fiche_bt.bind(f_path, readonly));
	#
	return mbt;


func _on_search_text_changed(_new_text: String) -> void:
	_apply_search_filter();


func _apply_search_filter() -> void:
	var query: String = _make_search_key(%SearchBar.text.strip_edges());
	var visible_count: int = 0;
	for button in _sheet_buttons:
		var search_key: String = str(button.get_meta("search_key", ""));
		var matches: bool = query.is_empty() or search_key.contains(query);
		button.visible = matches;
		if matches:
			visible_count += 1;
	#
	if query.is_empty():
		%HintLabel.text = _default_hint;
	elif visible_count == 0:
		%HintLabel.text = tr("No sheets match your search.");
	else:
		%HintLabel.text = tr("Search results: %d") % visible_count;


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
				label += " " + tr("(custom)");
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
		_default_hint = tr("No sheets for this language pair yet. Create one with +.");
	elif Global.ui_locale != "fr":
		_default_hint = tr("Practice a sheet in Quiz to improve its mastery.");
	else:
		_default_hint = %HintLabel.text;
	%HintLabel.text = _default_hint;
	_apply_search_filter();

func _on_bt_nouvelle_fiche_pressed() -> void:
	Global.ouverture_fiche = "";
	Global.ouverture_fiche_readonly = false;
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/EditFiche.tscn");
