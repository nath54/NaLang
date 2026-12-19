extends HBoxContainer
class_name EditFicheRow

# ============================================================================
# EditFicheRow
# ----------------------------------------------------------------------------
# Template for one editable row inside the sheet editor (EditFiche).
# It contains two LineEdits (source and destination languages) and a remove
# button. The row owns its own data and exposes simple helpers so EditFiche
# does not need to know about the internal node structure anymore.
# ============================================================================

# Emitted when the user presses the remove button of this row.
# The row passes itself so the parent screen can remove the correct instance.
signal remove_requested(row: EditFicheRow);

# Path to the scene template. It is loaded lazily in create() to avoid a
# cyclic preload between this script and the scene that uses it.
const ROW_SCENE_PATH: String = "res://pages/menu_principal/FichesCustom/EltEditRow.tscn";

# Unique identifier of the element edited by this row.
@export var element_id: String = "";

# Deep copy of the element dictionary edited by this row.
# Expected format: { "<lang>": ["word 1", "word 2"], "importance": {...} }.
@export var element: Dictionary = {};

# Language code displayed in the left column.
@export var lang_src: String = "";

# Language code displayed in the right column.
@export var lang_dst: String = "";


# ---------------------------------------------------------------------------
# Scene lifecycle
# ---------------------------------------------------------------------------

# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	# Translate the placeholders here so they follow the current UI locale.
	%SrcEdit.placeholder_text = tr(%SrcEdit.placeholder_text);
	%DstEdit.placeholder_text = tr(%DstEdit.placeholder_text);

	# Connect the remove button only once, from the template itself.
	%RemoveButton.pressed.connect(_on_remove_button_pressed);

	# Apply any data that may have been set by setup() before add_child().
	_apply_element_to_fields();


# ---------------------------------------------------------------------------
# Factory and data API
# ---------------------------------------------------------------------------

# Creates a fully initialised row in one call.
# Usage:
#   var row := EditFicheRow.create(element_id, element, lang_src, lang_dst)
static func create(
	element_id_value: String,
	element_value: Dictionary,
	lang_src_value: String,
	lang_dst_value: String
) -> EditFicheRow:

	# Load the scene (cached by Godot after the first call).
	var scene: PackedScene = load(ROW_SCENE_PATH);
	if scene == null:
		push_error("EditFicheRow: unable to load " + ROW_SCENE_PATH);
		return null;

	# Instantiate the scene
	var row: EditFicheRow = scene.instantiate();
	
	# Give it its initial data.
	row.setup(element_id_value, element_value, lang_src_value, lang_dst_value);
	
	# Return the final constructed node
	return row;


# Stores the row data, deep-copies the element dictionary, and prepares the
# row for display. If the node is already in the scene tree, the fields are
# refreshed immediately; otherwise _ready() will apply them on add_child().
func setup(
	element_id_value: String,
	element_value: Dictionary,
	lang_src_value: String,
	lang_dst_value: String
) -> void:

	# Store the data and deepcopy the element dict
	element_id = element_id_value;
	element = element_value.duplicate(true);
	lang_src = lang_src_value;
	lang_dst = lang_dst_value;

	# Only touch the visual nodes once they actually exist.
	if is_node_ready():
		_apply_element_to_fields();


# Updates the displayed languages and refreshes both LineEdits from element.
func refresh(lang_src_value: String, lang_dst_value: String) -> void:
	
	# Update the nodes attributes
	lang_src = lang_src_value;
	lang_dst = lang_dst_value;

	# If the row is not ready yet, _ready() will apply the stored languages.
	if is_node_ready():
		_apply_element_to_fields();


# Reads the two LineEdits and writes their contents back into element.
# Empty fields erase the corresponding language entry instead of storing [].
func commit(lang_src_value: String, lang_dst_value: String) -> void:
	lang_src = lang_src_value;
	lang_dst = lang_dst_value;

	if not is_node_ready():
		return;

	# Parse both columns from their current text.
	var src_words: Array[String] = _split_words(%SrcEdit.text);
	var dst_words: Array[String] = _split_words(%DstEdit.text);

	# Store or erase the source language words.
	if src_words.is_empty():
		element.erase(lang_src);
	else:
		element[lang_src] = src_words;

	# Store or erase the destination language words.
	if dst_words.is_empty():
		element.erase(lang_dst);
	else:
		element[lang_dst] = dst_words;


# Returns the element identifier associated with this row.
func get_element_id() -> String:
	return element_id;


# Returns a deep copy of the element dictionary so callers cannot mutate the
# row's internal data by accident.
func get_element() -> Dictionary:
	return element.duplicate(true);


# ---------------------------------------------------------------------------
# Internal helpers
# ---------------------------------------------------------------------------

# Pushes the current element dictionary into the two LineEdits.
# Must only be called once the scene children are available (_ready or later).
func _apply_element_to_fields() -> void:
	%SrcEdit.text = _join_words(_words_for_lang(lang_src));
	%DstEdit.text = _join_words(_words_for_lang(lang_dst));


# Returns the word list for a language, or an empty list if the value is
# missing or malformed.
func _words_for_lang(lang: String) -> Array:
	var value: Variant = element.get(lang, []);
	if typeof(value) == TYPE_ARRAY:
		return value;
	return [];


# Emits remove_requested with this row so the parent screen can free it.
func _on_remove_button_pressed() -> void:
	remove_requested.emit(self);


# Joins a word list into a single string separated by "; ".
func _join_words(words: Array) -> String:
	return "; ".join(PackedStringArray(words));


# Splits a text entry into a clean word list.
# Whitespace around each entry is removed and empty entries are ignored.
func _split_words(text: String) -> Array[String]:
	# Prepare the result array.
	var result: Array[String] = [];

	# Split on ";" while keeping empty parts so we can clean them below.
	for part in text.split(";", true):
		# Remove leading and trailing spaces.
		var word: String = part.strip_edges();

		# Keep only non-empty words.
		if not word.is_empty():
			result.append(word);

	# Return the cleaned word list.
	return result;
