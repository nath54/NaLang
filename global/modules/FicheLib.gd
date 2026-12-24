class_name FicheLib
extends RefCounted

# Vocabulary sheet loading, lookup and custom-sheet helpers.

static var _flat_to_real: Dictionary = {};
static var _real_to_flat: Dictionary = {};
static var _index_ready: bool = false;


static func refresh_fiche_index() -> void:
	_flat_to_real.clear();
	_real_to_flat.clear();
	FicheLib._index_fiche_root(Global.dir_fiches);
	FicheLib._index_fiche_root(Global.dir_custom_fiches);
	_index_ready = true;


static func _ensure_fiche_index() -> void:
	if not _index_ready:
		FicheLib.refresh_fiche_index();


static func _index_fiche_root(root: String) -> void:
	var base: String = root;
	if not base.ends_with("/"):
		base += "/";
	for real_path in FileLib.list_files_recursive(base, ".json"):
		var flat_path: String = base + real_path.get_file();
		if _flat_to_real.has(flat_path):
			push_error(
				"Duplicate fiche filename: %s (%s / %s)" % [
					flat_path,
					str(_flat_to_real[flat_path]),
					real_path,
				]
			);
			continue;
		_flat_to_real[flat_path] = real_path;
		_real_to_flat[real_path] = flat_path;


static func resolve_fiche_path(path: String) -> String:
	FicheLib._ensure_fiche_index();
	if _flat_to_real.has(path):
		return str(_flat_to_real[path]);
	return path;


static func to_flat_fiche_path(path: String) -> String:
	FicheLib._ensure_fiche_index();
	if _flat_to_real.has(path):
		return path;
	if _real_to_flat.has(path):
		return str(_real_to_flat[path]);
	if path.begins_with(Global.dir_fiches):
		return Global.dir_fiches + path.get_file();
	if path.begins_with(Global.dir_custom_fiches):
		return Global.dir_custom_fiches + path.get_file();
	return path;


static func flat_fiche_exists(path: String) -> bool:
	FicheLib._ensure_fiche_index();
	if _flat_to_real.has(path) or _real_to_flat.has(path):
		return true;
	return FileAccess.file_exists(path);

static func charge_fiche(path: String) -> bool:
	var key: String = FicheLib.to_flat_fiche_path(path);
	if key in Global.loaded_fiches:
		return true;
	#
	var fiche: Dictionary
	if DiscussionLib.is_discussion_path(path):
		fiche = FicheLib._discussion_to_fiche(path);
	else:
		var real_path: String = FicheLib.resolve_fiche_path(key);
		if not FileAccess.file_exists(real_path):
			return false;
		fiche = FileLib.load_file(real_path);
		if not fiche.is_empty():
			FicheLib._normalize_fiche(fiche);
	#
	if fiche.is_empty():
		push_error("Fiche invalide : " + path);
		return false;
	#
	Global.loaded_fiches[key] = fiche;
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
	FicheLib.refresh_fiche_index();
	var result: Array[String] = [];
	for raw_path in _flat_to_real.keys():
		result.append(str(raw_path));
	result.sort();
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
	var key: String = FicheLib.to_flat_fiche_path(fiche_path);
	# On s'assure que la fiche soit bien chargée
	if not FicheLib.charge_fiche(key):
		return fiche_path.get_file().get_basename();
	#
	var names: Variant = Global.loaded_fiches[key].get("name", {});
	if typeof(names) != TYPE_DICTIONARY or names.is_empty():
		return fiche_path.get_file().get_basename();
	#
	if Global.current_lang_src in names:
		return str(names[Global.current_lang_src]);
	return str(names.values()[0]);

static func get_fiche_langs(fiche_path: String) -> Array[String]:
	var langs: Array[String] = [];
	var key: String = FicheLib.to_flat_fiche_path(fiche_path);
	# On s'assure que la fiche soit bien chargée
	if not FicheLib.charge_fiche(key):
		return langs;
	#
	var raw: Variant = Global.loaded_fiches[key].get("langs", []);
	if typeof(raw) == TYPE_ARRAY:
		for lang in raw:
			langs.append(str(lang));
	return langs;

static func get_fiche_elements(fiche_path: String) -> Dictionary:
	var key: String = FicheLib.to_flat_fiche_path(fiche_path);
	# On s'assure que la fiche soit bien chargée
	if not FicheLib.charge_fiche(key):
		return {};
	#
	var elements: Variant = Global.loaded_fiches[key].get("elements", {});
	if typeof(elements) != TYPE_DICTIONARY:
		return {};
	return elements;

static func get_fiche_id(fiche_path: String) -> String:
	var key: String = FicheLib.to_flat_fiche_path(fiche_path);
	if not FicheLib.charge_fiche(key):
		return fiche_path;
	#
	var fiche: Dictionary = Global.loaded_fiches[key];
	if fiche.has("id"):
		return str(fiche["id"]);
	return fiche_path;

static func is_custom_fiche(path: String) -> bool:
	if path.begins_with(Global.dir_custom_fiches):
		return true;
	return FicheLib.to_flat_fiche_path(path).begins_with(Global.dir_custom_fiches);

static func forget_fiche(path: String) -> void:
	Global.loaded_fiches.erase(FicheLib.to_flat_fiche_path(path));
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
	while FicheLib.flat_fiche_exists(Global.dir_custom_fiches + id + ".json"):
		id = "%s_%s" % [slug, FicheLib.generate_uuid().substr(0, 6)];
	return id;

static func delete_custom_fiche(path: String) -> bool:
	var flat_path: String = FicheLib.to_flat_fiche_path(path);
	if not flat_path.begins_with(Global.dir_custom_fiches):
		return false;
	var real_path: String = FicheLib.resolve_fiche_path(flat_path);
	FicheLib.forget_fiche(flat_path);
	var removed: bool = DirAccess.remove_absolute(real_path) == OK;
	FicheLib.refresh_fiche_index();
	return removed;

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
	var path: String = "";
	if sheet_id.is_empty():
		sheet_id = FicheLib.make_sheet_id(title);
		path = Global.dir_custom_fiches + sheet_id + ".json";
	else:
		path = FicheLib.to_flat_fiche_path(editing_path);
	#
	var data: Dictionary = {
		"schema": 2,
		"id": sheet_id,
		"name": names,
		"langs": langs,
		"elements": elements,
	};
	return {"ok": true, "error_key": "", "path": path, "data": data};
