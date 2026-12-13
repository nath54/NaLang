class_name DictionarySheetLib
extends RefCounted

# Virtual sheets backed by the processed frequency-ranked dictionaries.
# No per-level JSON sheet is stored: loading a virtual sheet reads the
# requested level directly from the pair's .jsonl.gz dictionary file.

const PREFIX: String = "dictionary://";
const PROCESSED_DIR: String = "res://data/dictionary/processed/";
const INDEX_PATH: String = PROCESSED_DIR + "index.json";
const LEVEL_MIN: int = 1;
const LEVEL_MAX: int = 20;
const DEFAULT_IMPORTANCE: float = 0.5;

static var _index_cache: Dictionary = {};
static var _pair_cache: Dictionary = {};


static func is_dictionary_sheet_path(path: String) -> bool:
	return path.begins_with(PREFIX);


static func make_sheet_path(pair_id: String, level: int) -> String:
	return "%s%s/%d" % [PREFIX, pair_id, level];


static func parse_sheet_path(path: String) -> Dictionary:
	if not is_dictionary_sheet_path(path):
		return {};
	#
	var rest: String = path.substr(PREFIX.length());
	var parts: PackedStringArray = rest.split("/");
	if parts.size() != 2:
		return {};
	#
	var pair_id: String = parts[0];
	var level: int = int(parts[1]);
	if pair_id.is_empty() or level < LEVEL_MIN or level > LEVEL_MAX:
		return {};
	#
	return {
		"pair_id": pair_id,
		"level": level,
	};


static func load_index() -> Dictionary:
	if not _index_cache.is_empty():
		return _index_cache;
	#
	if not FileAccess.file_exists(INDEX_PATH):
		return {};
	#
	var data: Dictionary = FileLib.load_file(INDEX_PATH);
	if data.is_empty():
		return {};
	#
	_index_cache = data;
	return _index_cache;


static func _get_pair_meta(pair_id: String) -> Dictionary:
	if _pair_cache.has(pair_id):
		return _pair_cache[pair_id];
	#
	var index: Dictionary = load_index();
	var pairs: Variant = index.get("pairs", []);
	if typeof(pairs) != TYPE_ARRAY:
		return {};
	#
	for pair in pairs:
		if typeof(pair) != TYPE_DICTIONARY:
			continue;
		if str(pair.get("id", "")) == pair_id:
			_pair_cache[pair_id] = pair;
			return pair;
	#
	return {};


static func get_sheet_paths() -> Array[String]:
	var result: Array[String] = [];
	var index: Dictionary = load_index();
	var pairs: Variant = index.get("pairs", []);
	if typeof(pairs) != TYPE_ARRAY:
		return result;
	#
	for pair in pairs:
		if typeof(pair) != TYPE_DICTIONARY:
			continue;
		var pair_id: String = str(pair.get("id", ""));
		var file_name: String = str(pair.get("file", ""));
		if pair_id.is_empty() or file_name.is_empty():
			continue;
		if not FileAccess.file_exists(PROCESSED_DIR + file_name):
			continue;
		for level in range(LEVEL_MIN, LEVEL_MAX + 1):
			result.append(make_sheet_path(pair_id, level));
	#
	return result;


static func get_sheet_id(path: String) -> String:
	var parsed: Dictionary = parse_sheet_path(path);
	if parsed.is_empty():
		return path;
	return "dictionary_%s_level_%d" % [parsed["pair_id"], parsed["level"]];


static func get_sheet_langs(path: String) -> Array[String]:
	var parsed: Dictionary = parse_sheet_path(path);
	if parsed.is_empty():
		return [];
	var pair: Dictionary = _get_pair_meta(str(parsed["pair_id"]));
	if pair.is_empty():
		return [];
	var result: Array[String] = [];
	var src: String = str(pair.get("source_lang", ""));
	var dst: String = str(pair.get("target_lang", ""));
	if not src.is_empty():
		result.append(src);
	if not dst.is_empty():
		result.append(dst);
	return result;


static func get_sheet_label(path: String) -> String:
	var parsed: Dictionary = parse_sheet_path(path);
	if parsed.is_empty():
		return path;
	#
	var pair: Dictionary = _get_pair_meta(str(parsed["pair_id"]));
	if pair.is_empty():
		return path;
	#
	var src: String = str(pair.get("source_lang", "")).to_upper();
	var dst: String = str(pair.get("target_lang", "")).to_upper();
	var level: int = int(parsed["level"]);
	return TranslationServer.translate("Dictionary level %d (%s → %s)") % [level, src, dst];


static func get_level_entry_count(path: String) -> int:
	var parsed: Dictionary = parse_sheet_path(path);
	if parsed.is_empty():
		return 0;
	var pair: Dictionary = _get_pair_meta(str(parsed["pair_id"]));
	if pair.is_empty():
		return 0;
	var levels: Variant = pair.get("levels", {});
	if typeof(levels) != TYPE_DICTIONARY:
		return 0;
	return int(levels.get(str(parsed["level"]), 0));


static func _element_id(entry: Dictionary) -> String:
	var lemma: String = str(entry.get("lemma", ""));
	var pos: String = str(entry.get("pos", ""));
	return "entry_" + (lemma + "\u0001" + pos).sha256_text().substr(0, 20);


static func _add_element(elements: Dictionary, entry: Dictionary, src: String, dst: String) -> void:
	var lemma: String = str(entry.get("lemma", "")).strip_edges();
	if lemma.is_empty():
		return;
	#
	var translations: Array[String] = [];
	var raw_translations: Variant = entry.get("translations", []);
	if typeof(raw_translations) == TYPE_ARRAY:
		for translation in raw_translations:
			var value: String = str(translation).strip_edges();
			if not value.is_empty() and not value in translations:
				translations.append(value);
	if translations.is_empty():
		return;
	#
	var element_id: String = _element_id(entry);
	if elements.has(element_id):
		var existing: Dictionary = elements[element_id];
		var existing_dst: Array = existing.get(dst, []);
		for translation in translations:
			if not translation in existing_dst:
				existing_dst.append(translation);
		existing[dst] = existing_dst;
		return;
	#
	var element: Dictionary = {
		"importance": {"default": DEFAULT_IMPORTANCE},
	};
	element[src] = [lemma];
	element[dst] = translations;
	elements[element_id] = element;


static func build_fiche(path: String) -> Dictionary:
	var parsed: Dictionary = parse_sheet_path(path);
	if parsed.is_empty():
		return {};
	#
	var pair: Dictionary = _get_pair_meta(str(parsed["pair_id"]));
	if pair.is_empty():
		return {};
	#
	var src: String = str(pair.get("source_lang", ""));
	var dst: String = str(pair.get("target_lang", ""));
	var file_name: String = str(pair.get("file", ""));
	if src.is_empty() or dst.is_empty() or file_name.is_empty():
		return {};
	#
	var dictionary_path: String = PROCESSED_DIR + file_name;
	if not FileAccess.file_exists(dictionary_path):
		return {};
	#
	var level: int = int(parsed["level"]);
	var file: FileAccess = FileAccess.open(dictionary_path, FileAccess.READ);
	if file == null:
		push_error("DictionarySheetLib: impossible de lire " + dictionary_path);
		return {};
	#
	var compressed: PackedByteArray = file.get_buffer(file.get_length());
	file.close();
	var decompressed: PackedByteArray = compressed.decompress_dynamic(
		-1,
		FileAccess.COMPRESSION_GZIP
	);
	if decompressed.is_empty():
		push_error("DictionarySheetLib: decompression impossible pour " + dictionary_path);
		return {};
	#
	var elements: Dictionary = {};
	for line in decompressed.get_string_from_utf8().split("\n"):
		if line.strip_edges().is_empty():
			continue;
		#
		var parsed_line: Variant = JSON.parse_string(line);
		if typeof(parsed_line) != TYPE_DICTIONARY:
			continue;
		#
		var entry: Dictionary = parsed_line;
		var entry_level: int = int(entry.get("level", 0));
		if entry_level > level:
			break;
		if entry_level < level:
			continue;
		_add_element(elements, entry, src, dst);
	#
	if elements.is_empty():
		return {};
	#
	var label: String = get_sheet_label(path);
	return {
		"schema": 2,
		"id": get_sheet_id(path),
		"name": {src: label, dst: label},
		"langs": [src, dst],
		"elements": elements,
		"is_dictionary": true,
		"dictionary_pair": str(parsed["pair_id"]),
		"dictionary_level": level,
	};
