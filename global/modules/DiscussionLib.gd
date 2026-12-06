class_name DiscussionLib
extends RefCounted

# Bilingual dialogue loading and lookup.

static func is_discussion_path(path: String) -> bool:
	return path.begins_with(Global.dir_discussions) and path.ends_with(".json");

static func charge_discussion(path: String) -> bool:
	if path in Global.loaded_discussions:
		return true;
	#
	if not FileAccess.file_exists(path):
		return false;
	#
	var discussion: Dictionary = FileLib.load_file(path);
	if discussion.is_empty():
		push_error("Discussion invalide : " + path);
		return false;
	#
	Global.loaded_discussions[path] = discussion;
	#
	return true;

static func get_discussions() -> Array[String]:
	var result: Array[String] = [];
	for path in FileLib.list_files_in_directory(Global.dir_discussions):
		if path.ends_with(".json"):
			result.append(path);
	return result;

static func get_discussions_availables_for_theses_langs() -> Array[String]:
	#
	var result: Array[String] = [];
	#
	for path in DiscussionLib.get_discussions():
		#
		var discussion_langs: Array[String] = DiscussionLib.get_discussion_langs(path);
		#
		if (Global.current_lang_src in discussion_langs) and (Global.current_lang_dst in discussion_langs):
			result.append(path);
	#
	return result;

static func get_discussion_nom(path: String, lang: String = "") -> String:
	if lang.is_empty():
		lang = Global.current_lang_src;
	#
	# On s'assure que la discussion soit bien chargée
	if not DiscussionLib.charge_discussion(path):
		return path.get_file().get_basename();
	#
	var names: Variant = Global.loaded_discussions[path].get("name", {});
	if typeof(names) != TYPE_DICTIONARY or names.is_empty():
		return path.get_file().get_basename();
	#
	if lang in names:
		return str(names[lang]);
	return str(names.values()[0]);

static func get_discussion_langs(path: String) -> Array[String]:
	var langs: Array[String] = [];
	# On s'assure que la discussion soit bien chargée
	if not DiscussionLib.charge_discussion(path):
		return langs;
	#
	var raw: Variant = Global.loaded_discussions[path].get("langs", []);
	if typeof(raw) == TYPE_ARRAY:
		for lang in raw:
			langs.append(str(lang));
	return langs;

static func get_discussion_discussions(path: String, lang: String) -> Array:
	# On s'assure que la discussion soit bien chargée
	if not DiscussionLib.charge_discussion(path):
		return [];
	#
	var discussion: Variant = Global.loaded_discussions[path].get("discussion", {});
	if typeof(discussion) != TYPE_DICTIONARY:
		return [];
	#
	var lines: Variant = discussion.get(lang, []);
	if typeof(lines) != TYPE_ARRAY:
		return [];
	return lines;
