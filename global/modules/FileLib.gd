class_name FileLib
extends RefCounted

# Low-level file and directory helpers.

static func list_files_in_directory(path: String) -> Array[String]:
	var dir_elts: Array[String] = [];
	var dir: DirAccess = DirAccess.open(path);
	if dir == null:
		return [];
	#
	dir.list_dir_begin();
	#
	while true:
		var dir_elt: String = dir.get_next();
		if dir_elt == "":
			break
		elif not dir_elt.begins_with("."):
			dir_elts.append(path+dir_elt);
	#
	dir.list_dir_end();
	#
	return dir_elts;

static func list_files_recursive(path: String, suffix: String = "") -> Array[String]:
	var result: Array[String] = [];
	var base: String = path;
	if not base.ends_with("/"):
		base += "/";
	FileLib._collect_files_recursive(base, suffix, result);
	result.sort();
	return result;


static func _collect_files_recursive(
	path: String,
	suffix: String,
	result: Array[String]
) -> void:
	var dir: DirAccess = DirAccess.open(path);
	if dir == null:
		return;
	#
	dir.list_dir_begin();
	var names: PackedStringArray = [];
	while true:
		var dir_elt: String = dir.get_next();
		if dir_elt == "":
			break;
		if dir_elt.begins_with("."):
			continue;
		names.append(dir_elt);
	dir.list_dir_end();
	names.sort();
	#
	for name in names:
		var full_path: String = path + name;
		if DirAccess.dir_exists_absolute(full_path):
			FileLib._collect_files_recursive(full_path + "/", suffix, result);
		elif suffix.is_empty() or full_path.ends_with(suffix):
			result.append(full_path);


static func load_text_file(path: String) -> String:
	var txt: String = FileAccess.get_file_as_string(path);
	return txt;

static func load_file(path: String) -> Dictionary:
	var txt: String = FileAccess.get_file_as_string(path);
	if txt.strip_edges().is_empty():
		return {};
	#
	var parser: JSON = JSON.new();
	if parser.parse(txt) != OK:
		return {};
	#
	var data: Variant = parser.data;
	if typeof(data) != TYPE_DICTIONARY:
		return {};
	#
	return data;

static func save_json_file(path: String, data: Dictionary) -> int:
	var dir_path := path.get_base_dir();
	if not DirAccess.dir_exists_absolute(dir_path):
		var err := DirAccess.make_dir_recursive_absolute(dir_path);
		if err != OK:
			return err;
	var f := FileAccess.open(path, FileAccess.WRITE);
	if f == null:
		return FileAccess.get_open_error();
	f.store_string(JSON.stringify(data, "\t", false, true));
	f.close();
	return OK;
