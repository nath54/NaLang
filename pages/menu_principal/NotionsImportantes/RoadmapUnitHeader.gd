extends VBoxContainer
class_name RoadmapUnitHeader

# ============================================================================
# RoadmapUnitHeader
# ----------------------------------------------------------------------------
# Template for a roadmap unit header: displays the unit title and, when
# present, its description. Styling lives in RoadmapUnitHeader.tscn.
# ============================================================================

# Text displayed in the unit title label.
@export var title_text: String = "";

# Text displayed in the unit description label. Empty hides the label.
@export var description_text: String = "";


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_apply();


# Stores the unit texts and applies them immediately if the node is ready.
func setup(title_value: String, description_value: String) -> void:
	title_text = title_value;
	description_text = description_value;
	if is_node_ready():
		_apply();


# Pushes the stored texts to the labels.
func _apply() -> void:
	%UnitTitle.text = title_text;
	%UnitDescription.text = description_text;
	%UnitDescription.visible = not description_text.is_empty();
