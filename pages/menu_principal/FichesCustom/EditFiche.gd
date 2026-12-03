extends Control

const LANG_COL_SRC: int = 0;
const LANG_COL_DST: int = 1;

const LANG_ITEM_SCENE: PackedScene = preload("res://pages/menu_principal/Parametres/Element_Item_Lang.tscn");

var editing_path: String = "";
var editing_sheet_id: String = "";
var original_langs: Array[String] = [];
var original_names: Dictionary = {};
var title_lang: String = "";

var col_lang_src: String = "";
var col_lang_dst: String = "";
var lang_selection: int = LANG_COL_SRC;


func _ready() -> void:
	col_lang_src = Global.current_lang_src;
	col_lang_dst = Global.current_lang_dst;
	if col_lang_src == col_lang_dst:
		for lang in Global.LANGUAGES_NAMES.keys():
			if lang != col_lang_src:
				col_lang_dst = lang;
				break;

	editing_path = Global.ouverture_fiche;
	Global.ouverture_fiche = "";

	_build_language_selector();
	_update_language_buttons();
	#
	%Nom.placeholder_text = tr("Nom de la fiche");
	%Bt_LangSrc.tooltip_text = tr("Changer la langue");
	%Bt_LangDst.tooltip_text = tr("Changer la langue");
	%ConfirmDelete.title = tr("Supprimer la fiche");
	%ConfirmDelete.dialog_text = tr("Supprimer définitivement cette fiche et son historique ?");
	%ConfirmDelete.ok_button_text = tr("Supprimer");
	%ConfirmDelete.cancel_button_text = tr("Annuler");

	if editing_path != "":
		%Titre.text = tr("Modifier la fiche");
		%Bt_Delete.visible = true;
		_load_existing(editing_path);
	else:
		%Titre.text = tr("Nouvelle fiche");
		%Bt_Delete.visible = false;
		_add_row(Lib.generate_uuid(), {});

	_update_error("");


# ---------------------------------------------------------------------------
# Sélection des langues
# ---------------------------------------------------------------------------

func _build_language_selector() -> void:
	for lang in Global.LANGUAGES_NAMES.keys():
		var item: Element_Item_Lang = LANG_ITEM_SCENE.instantiate();
		item.set_lang(lang);
		item.lang_selected.connect(_on_lang_selected);
		%Lang_Selection_Items.add_child(item);


func _update_language_buttons() -> void:
	%Bt_LangSrc.texture_normal = load("res://res/Flags/" + col_lang_src + ".svg");
	%Bt_LangDst.texture_normal = load("res://res/Flags/" + col_lang_dst + ".svg");
	%LangSrcLabel.text = tr(Global.LANGUAGES_NAMES.get(col_lang_src, col_lang_src));
	%LangDstLabel.text = tr(Global.LANGUAGES_NAMES.get(col_lang_dst, col_lang_dst));


func _on_bt_lang_src_pressed() -> void:
	lang_selection = LANG_COL_SRC;
	%PopUp_Select_Language.visible = true;


func _on_bt_lang_dst_pressed() -> void:
	lang_selection = LANG_COL_DST;
	%PopUp_Select_Language.visible = true;


func _on_bt_cancel_lang_pressed() -> void:
	%PopUp_Select_Language.visible = false;


func _on_lang_selected(lang: String) -> void:
	var old_lang: String = col_lang_src if lang_selection == LANG_COL_SRC else col_lang_dst;
	var other_lang: String = col_lang_dst if lang_selection == LANG_COL_SRC else col_lang_src;

	if lang == other_lang:
		_update_error(tr("Choisissez deux langues différentes."));
		%PopUp_Select_Language.visible = false;
		return;

	if lang == old_lang:
		%PopUp_Select_Language.visible = false;
		return;

	# Sauvegarde les saisies en cours pour l'ancienne langue.
	_commit_rows();

	if lang_selection == LANG_COL_SRC:
		col_lang_src = lang;
	else:
		col_lang_dst = lang;

	_update_language_buttons();
	_refresh_rows();
	_update_error("");
	%PopUp_Select_Language.visible = false;


# ---------------------------------------------------------------------------
# Lignes / éléments
# ---------------------------------------------------------------------------

func _load_existing(path: String) -> void:
	if not Lib.charge_fiche(path):
		_update_error(tr("Impossible de charger la fiche."));
		_add_row(Lib.generate_uuid(), {});
		return;
	#
	var data: Dictionary = Global.loaded_fiches[path];
	editing_sheet_id = str(data.get("id", ""));
	#
	original_langs = [];
	var raw_langs: Variant = data.get("langs", []);
	if typeof(raw_langs) == TYPE_ARRAY:
		for lang in raw_langs:
			original_langs.append(str(lang));
	#
	original_names = {};
	var raw_names: Variant = data.get("name", {});
	if typeof(raw_names) == TYPE_DICTIONARY:
		original_names = raw_names.duplicate(true);

	var title: String = "";
	if original_names.has(col_lang_src):
		title = str(original_names[col_lang_src]);
		title_lang = col_lang_src;
	elif original_names.has(col_lang_dst):
		title = str(original_names[col_lang_dst]);
		title_lang = col_lang_dst;
	elif not original_names.is_empty():
		title = str(original_names.values()[0]);
		title_lang = str(original_names.keys()[0]);
	%Nom.text = title;

	var elements: Dictionary = data.get("elements", {});
	for element_id in elements.keys():
		_add_row(str(element_id), elements[element_id]);

	if %Rows.get_child_count() == 0:
		_add_row(Lib.generate_uuid(), {});


func _add_row(element_id: String, element: Dictionary) -> void:
	var row: HBoxContainer = HBoxContainer.new();
	row.add_theme_constant_override("separation", 10);

	var src_edit: LineEdit = LineEdit.new();
	src_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL;
	src_edit.placeholder_text = tr("mot / expression (séparés par ;)");

	var dst_edit: LineEdit = LineEdit.new();
	dst_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL;
	dst_edit.placeholder_text = tr("traduction (séparés par ;)");

	var remove: Button = Button.new();
	remove.text = "X";
	remove.custom_minimum_size = Vector2(40, 0);
	remove.pressed.connect(_remove_row.bind(row));

	row.add_child(src_edit);
	row.add_child(dst_edit);
	row.add_child(remove);

	row.set_meta("src_edit", src_edit);
	row.set_meta("dst_edit", dst_edit);
	row.set_meta("element_id", element_id);
	row.set_meta("element", element.duplicate(true));

	%Rows.add_child(row);
	_refresh_row(row);


func _remove_row(row: Node) -> void:
	row.queue_free();


func _on_bt_add_row_pressed() -> void:
	_add_row(Lib.generate_uuid(), {});


func _join_words(words: Array) -> String:
	return "; ".join(PackedStringArray(words));


func _split_words(text: String) -> Array[String]:
	var result: Array[String] = [];
	for part in text.split(";", true):
		var word: String = part.strip_edges();
		if not word.is_empty():
			result.append(word);
	return result;


func _refresh_row(row: Node) -> void:
	var element: Dictionary = row.get_meta("element", {});
	var src_edit: LineEdit = row.get_meta("src_edit");
	var dst_edit: LineEdit = row.get_meta("dst_edit");
	src_edit.text = _join_words(element.get(col_lang_src, []));
	dst_edit.text = _join_words(element.get(col_lang_dst, []));


func _commit_row(row: Node) -> void:
	var element: Dictionary = row.get_meta("element", {}).duplicate(true);
	var src_edit: LineEdit = row.get_meta("src_edit");
	var dst_edit: LineEdit = row.get_meta("dst_edit");

	var src_words: Array[String] = _split_words(src_edit.text);
	var dst_words: Array[String] = _split_words(dst_edit.text);

	if src_words.is_empty():
		element.erase(col_lang_src);
	else:
		element[col_lang_src] = src_words;

	if dst_words.is_empty():
		element.erase(col_lang_dst);
	else:
		element[col_lang_dst] = dst_words;

	row.set_meta("element", element);


func _commit_rows() -> void:
	for row in %Rows.get_children():
		if row is HBoxContainer and not row.is_queued_for_deletion():
			_commit_row(row);


func _refresh_rows() -> void:
	for row in %Rows.get_children():
		if row is HBoxContainer and not row.is_queued_for_deletion():
			_refresh_row(row);


# ---------------------------------------------------------------------------
# Enregistrement / suppression
# ---------------------------------------------------------------------------

func _build_sheet_data() -> Dictionary:
	var title: String = %Nom.text.strip_edges();
	if title.is_empty():
		return {"ok": false, "error": tr("Le nom de la fiche est obligatoire.")};

	_commit_rows();

	var elements: Dictionary = {};
	for row in %Rows.get_children():
		if not row is HBoxContainer or row.is_queued_for_deletion():
			continue;

		var element_id: String = str(row.get_meta("element_id", ""));
		if element_id.is_empty():
			element_id = Lib.generate_uuid();

		var element: Dictionary = row.get_meta("element", {}).duplicate(true);

		# Nettoie les langues vides.
		for key in element.keys():
			if key == "importance":
				continue;
			var value: Variant = element[key];
			if typeof(value) == TYPE_ARRAY and value.is_empty():
				element.erase(key);

		# Ignore les lignes totalement vides.
		var has_words: bool = false;
		for key in element.keys():
			if key == "importance":
				continue;
			if typeof(element[key]) == TYPE_ARRAY and not element[key].is_empty():
				has_words = true;
				break;
		if not has_words:
			continue;

		if not element.has("importance"):
			element["importance"] = {"default": Global.DEFAULT_IMPORTANCE};
		elements[element_id] = element;

	if elements.is_empty():
		return {"ok": false, "error": tr("Ajoute au moins un mot.")};

	# Langues : toutes celles présentes dans les éléments + les colonnes affichées.
	var langs: Array[String] = [];
	langs.assign(original_langs);
	for element_id in elements.keys():
		var element: Dictionary = elements[element_id];
		for key in element.keys():
			if key == "importance":
				continue;
			if typeof(element[key]) == TYPE_ARRAY and not element[key].is_empty():
				if not str(key) in langs:
					langs.append(str(key));
	if not col_lang_src in langs:
		langs.append(col_lang_src);
	if not col_lang_dst in langs:
		langs.append(col_lang_dst);

	var names: Dictionary = {};
	if editing_path.is_empty():
		# Nouvelle fiche : le titre saisi s'applique à toutes les langues.
		for lang in langs:
			names[lang] = title;
	else:
		# Fiche existante : on conserve les noms déjà définis par langue
		# et on ne met à jour que la langue dont le titre est affiché.
		names = original_names.duplicate(true);
		var name_lang: String = title_lang;
		if name_lang.is_empty() or not name_lang in langs:
			name_lang = col_lang_src;
		names[name_lang] = title;
		for lang in langs:
			if not names.has(lang):
				names[lang] = title;

	var sheet_id: String = editing_sheet_id;
	var path: String = editing_path;
	if sheet_id.is_empty():
		sheet_id = Lib.make_sheet_id(title);
		path = Global.dir_custom_fiches + sheet_id + ".json";

	var data: Dictionary = {
		"schema": 2,
		"id": sheet_id,
		"name": names,
		"langs": langs,
		"elements": elements,
	};

	return {"ok": true, "error": "", "path": path, "data": data};


func _on_bt_save_pressed() -> void:
	var result: Dictionary = _build_sheet_data();
	if not result["ok"]:
		_update_error(result["error"]);
		return;

	var path: String = result["path"];
	var data: Dictionary = result["data"];
	var err: int = Lib.save_json_file(path, data);
	if err != OK:
		_update_error(tr("Impossible d'enregistrer la fiche (erreur %d).") % err);
		return;

	Lib.forget_fiche(path);
	Global.ouverture_fiche = path;
	Global.ouverture_fiche_readonly = false;
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/Fiche.tscn");


func _on_bt_delete_pressed() -> void:
	%ConfirmDelete.popup_centered();


func _on_delete_confirmed() -> void:
	if editing_path.is_empty():
		return;
	Lib.delete_custom_fiche(editing_path);
	Tracking.delete_sheet(editing_sheet_id);
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/ListeFiches.tscn");


func _on_bt_retour_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/ListeFiches.tscn");


func _update_error(message: String) -> void:
	%Error.text = message;
	%Error.visible = not message.is_empty();
