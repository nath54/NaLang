class_name BackupLib
extends RefCounted

# Export / import of user data as a ZIP archive.
# Archive layout:
#   NaLangBackup/manifest.json
#   NaLangBackup/settings.json
#   NaLangBackup/custom_fiches/...
#   NaLangBackup/tracking/...

const BACKUP_ROOT: String = "NaLangBackup/";
const MANIFEST_PATH: String = BACKUP_ROOT + "manifest.json";
const FORMAT_VERSION: int = 1;
const APP_NAME: String = "NaLang";

const SETTINGS_NAME: String = "settings.json";
const CUSTOM_FICHES_NAME: String = "custom_fiches";
const TRACKING_NAME: String = "tracking";


static func export_user_data(zip_path: String, user_root: String = "user://") -> Dictionary:
	if zip_path.is_empty():
		return _error("empty_path");
	#
	var parent_dir: String = zip_path.get_base_dir();
	if not parent_dir.is_empty() and not DirAccess.dir_exists_absolute(parent_dir):
		var dir_err: int = DirAccess.make_dir_recursive_absolute(parent_dir);
		if dir_err != OK:
			return _error("cannot_create_dir");
	#
	var packer: ZIPPacker = ZIPPacker.new();
	var open_err: int = packer.open(zip_path);
	if open_err != OK:
		return _error("cannot_open_zip");
	#
	var manifest: Dictionary = {
		"app": APP_NAME,
		"format": FORMAT_VERSION,
		"version": str(ProjectSettings.get_setting("application/config/version", "")),
		"created_at": Time.get_datetime_string_from_system(true),
	};
	if not _write_bytes(packer, MANIFEST_PATH, JSON.stringify(manifest, "\t").to_utf8_buffer()):
		packer.close();
		return _error("manifest_write_failed");
	#
	_add_file_if_exists(
		packer,
		user_root.path_join(SETTINGS_NAME),
		BACKUP_ROOT + SETTINGS_NAME
	);
	_add_dir(packer, user_root.path_join(CUSTOM_FICHES_NAME), BACKUP_ROOT + CUSTOM_FICHES_NAME);
	_add_dir(packer, user_root.path_join(TRACKING_NAME), BACKUP_ROOT + TRACKING_NAME);
	#
	var close_err: int = packer.close();
	if close_err != OK:
		return _error("cannot_close_zip");
	return {"ok": true, "path": zip_path};


static func import_user_data(
	zip_path: String,
	user_root: String = "user://",
	apply_settings: bool = true
) -> Dictionary:
	if zip_path.is_empty():
		return _error("empty_path");
	#
	var reader: ZIPReader = ZIPReader.new();
	var open_err: int = reader.open(zip_path);
	if open_err != OK:
		return _error("cannot_open_zip");
	#
	var files: PackedStringArray = reader.get_files();
	if not MANIFEST_PATH in files:
		reader.close();
		return _error("missing_manifest");
	#
	var manifest_bytes: PackedByteArray = reader.read_file(MANIFEST_PATH);
	if manifest_bytes.is_empty():
		reader.close();
		return _error("invalid_manifest");
	var manifest: Variant = JSON.parse_string(manifest_bytes.get_string_from_utf8());
	if typeof(manifest) != TYPE_DICTIONARY:
		reader.close();
		return _error("invalid_manifest");
	#
	var manifest_dict: Dictionary = manifest;
	if str(manifest_dict.get("app", "")) != APP_NAME:
		reader.close();
		return _error("invalid_app");
	if int(manifest_dict.get("format", 0)) != FORMAT_VERSION:
		reader.close();
		return _error("unsupported_format");
	#
	var targets: Dictionary = {};
	for file in files:
		if file == MANIFEST_PATH or file.ends_with("/"):
			continue;
		#
		var relative_path: String = _backup_relative_path(file);
		if relative_path.is_empty():
			reader.close();
			return _error("invalid_path");
		targets[file] = user_root.path_join(relative_path);
	#
	# Validation passed: replace the current user data.
	_delete_file(user_root.path_join(SETTINGS_NAME));
	_delete_dir_recursive(user_root.path_join(CUSTOM_FICHES_NAME));
	_delete_dir_recursive(user_root.path_join(TRACKING_NAME));
	#
	for file in targets.keys():
		var data: PackedByteArray = reader.read_file(file);
		var target: String = targets[file];
		var parent_dir: String = target.get_base_dir();
		if not DirAccess.dir_exists_absolute(parent_dir):
			var dir_err: int = DirAccess.make_dir_recursive_absolute(parent_dir);
			if dir_err != OK:
				reader.close();
				return _error("cannot_create_dir");
		#
		var output: FileAccess = FileAccess.open(target, FileAccess.WRITE);
		if output == null:
			reader.close();
			return _error("cannot_write_file");
		output.store_buffer(data);
		output.close();
	#
	reader.close();
	if apply_settings and user_root == "user://":
		_reload_after_import();
	return {"ok": true, "path": zip_path};


static func _reload_after_import() -> void:
	SettingsLib.load_settings();
	I18nLib.load_translations();
	TranslationServer.set_locale(Global.ui_locale);
	SettingsLib.apply_ui_theme();
	Global.loaded_fiches.clear();
	Global.loaded_discussions.clear();
	Global.fiches_uses.clear();
	Global.discussions_uses.clear();


static func _backup_relative_path(file_path: String) -> String:
	if not file_path.begins_with(BACKUP_ROOT):
		return "";
	#
	var relative_path: String = file_path.substr(BACKUP_ROOT.length());
	if relative_path.is_empty() or relative_path.contains("\\"):
		return "";
	#
	for part in relative_path.split("/"):
		if part.is_empty() or part == "." or part == "..":
			return "";
	#
	if relative_path == SETTINGS_NAME:
		return relative_path;
	if relative_path.begins_with(CUSTOM_FICHES_NAME + "/"):
		return relative_path;
	if relative_path.begins_with(TRACKING_NAME + "/"):
		return relative_path;
	return "";


static func _add_dir(packer: ZIPPacker, source_dir: String, dest_prefix: String) -> void:
	var dir: DirAccess = DirAccess.open(source_dir);
	if dir == null:
		return;
	#
	dir.list_dir_begin();
	var name: String = dir.get_next();
	while name != "":
		if name != "." and name != "..":
			var source_path: String = source_dir.path_join(name);
			var dest_path: String = dest_prefix.path_join(name);
			if dir.current_is_dir():
				_add_dir(packer, source_path, dest_path);
			else:
				_add_file_if_exists(packer, source_path, dest_path);
		name = dir.get_next();
	dir.list_dir_end();


static func _add_file_if_exists(packer: ZIPPacker, source_path: String, dest_path: String) -> void:
	if not FileAccess.file_exists(source_path):
		return;
	#
	var data: PackedByteArray = FileAccess.get_file_as_bytes(source_path);
	_write_bytes(packer, dest_path, data);


static func _write_bytes(packer: ZIPPacker, path: String, data: PackedByteArray) -> bool:
	var start_err: int = packer.start_file(path);
	if start_err != OK:
		return false;
	#
	var write_err: int = packer.write_file(data);
	var close_err: int = packer.close_file();
	return write_err == OK and close_err == OK;


static func _delete_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path);


static func _delete_dir_recursive(path: String) -> void:
	var dir: DirAccess = DirAccess.open(path);
	if dir == null:
		return;
	#
	dir.list_dir_begin();
	var name: String = dir.get_next();
	while name != "":
		if name != "." and name != "..":
			var child_path: String = path.path_join(name);
			if dir.current_is_dir():
				_delete_dir_recursive(child_path);
			else:
				DirAccess.remove_absolute(child_path);
		name = dir.get_next();
	dir.list_dir_end();
	DirAccess.remove_absolute(path);


static func _error(code: String) -> Dictionary:
	return {"ok": false, "error": code};
