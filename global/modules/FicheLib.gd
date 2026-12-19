class_name FicheLib
extends RefCounted

# Vocabulary sheet loading, lookup and custom-sheet helpers.

static func charge_fiche(path: String) -> bool:
	if path in Global.loaded_fiches:
		return true;
	#
	var fiche: Dictionary
	if DiscussionLib.is_discussion_path(path):
		fiche = FicheLib._discussion_to_fiche(path);
	else:
		if not FileAccess.file_exists(path):
			return false;
		fiche = FileLib.load_file(path);
		if not fiche.is_empty():
			FicheLib._normalize_fiche(fiche);
	#
	if fiche.is_empty():
		push_error("Fiche invalide : " + path);
		return false;
	#
	Global.loaded_fiches[path] = fiche;
	#
	return true;

static func _normalize_fiche(fiche: Dictionary) -> void:
	if not fiche.has("elements"):
		return;
	#
	if typeof(fiche["elements"]) != TYPE_ARRAY:
		return;
	#
	var elements: Dictionary = {};
	var i: int = 0;
	for elt in fiche["elements"]:
		elements["legacy_%d" % i] = elt;
		i += 1;
	#
	fiche["elements"] = elements;

static func _discussion_to_fiche(path: String) -> Dictionary:
	if not DiscussionLib.charge_discussion(path):
		return {};
	#
	var discussion: Dictionary = Global.loaded_discussions[path];
	var langs: Array[String] = [];
	var raw_langs: Variant = discussion.get("langs", []);
	if typeof(raw_langs) == TYPE_ARRAY:
		for lang in raw_langs:
			langs.append(str(lang));
	#
	var names: Dictionary = {};
	var raw_names: Variant = discussion.get("name", {});
	if typeof(raw_names) == TYPE_DICTIONARY:
		names = raw_names.duplicate(true);
	#
	var raw_lines: Variant = discussion.get("discussion", {});
	if typeof(raw_lines) != TYPE_DICTIONARY:
		return {};
	#
	var max_lines: int = 0;
	for lang in langs:
		var lines: Variant = raw_lines.get(lang, []);
		if typeof(lines) == TYPE_ARRAY:
			max_lines = maxi(max_lines, lines.size());
	#
	var elements: Dictionary = {};
	for i in range(max_lines):
		var element: Dictionary = {};
		for lang in langs:
			var lines: Variant = raw_lines.get(lang, []);
			if typeof(lines) != TYPE_ARRAY or i >= lines.size():
				continue;
			var text: String = str(lines[i]);
			if text.is_empty():
				continue;
			element[lang] = [text];
		if not element.is_empty():
			elements["line_%d" % i] = element;
	#
	return {
		"schema": 2,
		"id": "discussion_" + path.get_file().get_basename(),
		"name": names,
		"langs": langs,
		"elements": elements,
		"is_discussion": true,
	};

static func get_fiches() -> Array[String]:
	var result: Array[String] = [];
	var official: Array[String] = FileLib.list_files_in_directory(Global.dir_fiches);
	var custom: Array[String] = FileLib.list_files_in_directory(Global.dir_custom_fiches);
	for path in official + custom:
		if path.ends_with(".json"):
			result.append(path);
	return result;

static func get_fiches_availables_for_theses_langs() -> Array[String]:
	#
	var result: Array[String] = [];
	#
	for fiche_path in FicheLib.get_fiches():
		#
		var fiche_lang: Array[String] = FicheLib.get_fiche_langs(fiche_path);
		#
		if (Global.current_lang_src in fiche_lang) and (Global.current_lang_dst in fiche_lang):
			result.append(fiche_path);
	#
	for discussion_path in DiscussionLib.get_discussions_availables_for_theses_langs():
		result.append(discussion_path);
	#
	return result;

static func get_quiz_source_label(path: String) -> String:
	var name: String = FicheLib.get_fiche_nom(path);
	if DiscussionLib.is_discussion_path(path):
		return String(TranslationServer.translate("Discussion: %s")) % name;
	return name;

static func get_fiche_nom(fiche_path: String) -> String:
	# On s'assure que la fiche soit bien chargée
	if not FicheLib.charge_fiche(fiche_path):
		return fiche_path.get_file().get_basename();
	#
	var names: Variant = Global.loaded_fiches[fiche_path].get("name", {});
	if typeof(names) != TYPE_DICTIONARY or names.is_empty():
		return fiche_path.get_file().get_basename();
	#
	if Global.current_lang_src in names:
		return str(names[Global.current_lang_src]);
	return str(names.values()[0]);

static func get_fiche_langs(fiche_path: String) -> Array[String]:
	var langs: Array[String] = [];
	# On s'assure que la fiche soit bien chargée
	if not FicheLib.charge_fiche(fiche_path):
		return langs;
	#
	var raw: Variant = Global.loaded_fiches[fiche_path].get("langs", []);
	if typeof(raw) == TYPE_ARRAY:
		for lang in raw:
			langs.append(str(lang));
	return langs;

static func get_fiche_elements(fiche_path: String) -> Dictionary:
	# On s'assure que la fiche soit bien chargée
	if not FicheLib.charge_fiche(fiche_path):
		return {};
	#
	var elements: Variant = Global.loaded_fiches[fiche_path].get("elements", {});
	if typeof(elements) != TYPE_DICTIONARY:
		return {};
	return elements;

static func get_fiche_id(fiche_path: String) -> String:
	if not FicheLib.charge_fiche(fiche_path):
		return fiche_path;
	#
	var fiche: Dictionary = Global.loaded_fiches[fiche_path];
	if fiche.has("id"):
		return str(fiche["id"]);
	return fiche_path;

static func is_custom_fiche(path: String) -> bool:
	return path.begins_with(Global.dir_custom_fiches);

static func forget_fiche(path: String) -> void:
	Global.loaded_fiches.erase(path);

static func generate_uuid() -> String:
	var crypto := Crypto.new();
	var bytes: PackedByteArray = crypto.generate_random_bytes(16);
	var hex := "";
	for b in bytes:
		hex += "%02x" % b;
	return hex;

static func make_sheet_id(title: String) -> String:
	var slug := "";
	for c in title.to_lower():
		var code: int = c.unicode_at(0);
		if (code >= 97 and code <= 122) or (code >= 48 and code <= 57):
			slug += c;
		elif code == 32 or code == 45 or code == 95:
			if not slug.ends_with("_"):
				slug += "_";
	while slug.ends_with("_"):
		slug = slug.substr(0, slug.length() - 1);
	if slug.is_empty():
		slug = "fiche";
	var id := "%s_%s" % [slug, FicheLib.generate_uuid().substr(0, 6)];
	while FileAccess.file_exists(Global.dir_custom_fiches + id + ".json"):
		id = "%s_%s" % [slug, FicheLib.generate_uuid().substr(0, 6)];
	return id;

static func delete_custom_fiche(path: String) -> bool:
	if not FicheLib.is_custom_fiche(path):
		return false;
	FicheLib.forget_fiche(path);
	return DirAccess.remove_absolute(path) == OK;

static func get_element_key(fiche_id: String, element_id: String) -> String:
	return "%s:%s" % [fiche_id, element_id];

static func build_sheet_data(
	title: String,
	raw_elements: Dictionary,
	original_langs: Array[String],
	original_names: Dictionary,
	editing_path: String,
	editing_sheet_id: String,
	title_lang: String,
	col_lang_src: String,
	col_lang_dst: String
) -> Dictionary:
	if title.is_empty():
		return {"ok": false, "error_key": "The sheet name is required."};
	#
	var elements: Dictionary = {};
	for raw_element_id in raw_elements.keys():
		var element_id: String = str(raw_element_id);
		if element_id.is_empty():
			element_id = FicheLib.generate_uuid();
		var raw_element: Variant = raw_elements[raw_element_id];
		if typeof(raw_element) != TYPE_DICTIONARY:
			continue;
		var element: Dictionary = (raw_element as Dictionary).duplicate(true);
		for key in element.keys():
			if key == "importance":
				continue;
			var value: Variant = element[key];
			if typeof(value) == TYPE_ARRAY and (value as Array).is_empty():
				element.erase(key);
		var has_words: bool = false;
		for key in element.keys():
			if key == "importance":
				continue;
			if (
				typeof(element[key]) == TYPE_ARRAY
				and not (element[key] as Array).is_empty()
			):
				has_words = true;
				break;
		if not has_words:
			continue;
		if not element.has("importance"):
			element["importance"] = {"default": Global.DEFAULT_IMPORTANCE};
		elements[element_id] = element;
	#
	if elements.is_empty():
		return {"ok": false, "error_key": "Add at least one word."};
	#
	var langs: Array[String] = [];
	langs.assign(original_langs);
	for element_id in elements.keys():
		var element: Dictionary = elements[element_id];
		for key in element.keys():
			if key == "importance":
				continue;
			if typeof(element[key]) == TYPE_ARRAY and not element[key].is_empty():
				var lang_key: String = str(key);
				if not lang_key in langs:
					langs.append(lang_key);
	if not col_lang_src in langs:
		langs.append(col_lang_src);
	if not col_lang_dst in langs:
		langs.append(col_lang_dst);
	#
	var names: Dictionary = {};
	if editing_path.is_empty():
		for lang in langs:
			names[lang] = title;
	else:
		names = original_names.duplicate(true);
		var name_lang: String = title_lang;
		if name_lang.is_empty() or not name_lang in langs:
			name_lang = col_lang_src;
		names[name_lang] = title;
		for lang in langs:
			if not names.has(lang):
				names[lang] = title;
	#
	var sheet_id: String = editing_sheet_id;
	var path: String = editing_path;
	if sheet_id.is_empty():
		sheet_id = FicheLib.make_sheet_id(title);
		path = Global.dir_custom_fiches + sheet_id + ".json";
	#
	var data: Dictionary = {
		"schema": 2,
		"id": sheet_id,
		"name": names,
		"langs": langs,
		"elements": elements,
	};
	return {"ok": true, "error_key": "", "path": path, "data": data};
