extends MarginContainer
class_name RoadmapLessonRow

# ============================================================================
# RoadmapLessonRow
# ----------------------------------------------------------------------------
# Template for one lesson row in the roadmap. It wraps a ButtonFile and
# configures its title, mastery indicator, status and tooltip.
# ============================================================================

# Emitted when the row's button is pressed, forwarding the course path.
signal lesson_pressed(course_path: String)

# Course path opened when the lesson row is pressed.
@export var course_path: String = "";

# Lesson title displayed by the inner button.
@export var title_text: String = "";

# Values applied to the inner ButtonFile.
var _mastery_score: float = 0.0;
var _mastery_has_data: bool = false;
var _mastery_coverage: float = 1.0;
var _mastery_detail: String = "";
var _status_text: String = "";
var _tooltip: String = "";
var _difficulty: int = -1;

@onready var _button: ButtonFile = %ButtonFile;


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_button.bt_pressed.connect(_on_button_pressed);
	_apply();


# Stores the row data and applies it immediately if the node is ready.
func setup(
	course_path_value: String,
	title_value: String,
	mastery: Dictionary,
	status_value: String,
	detail_value: String,
	tooltip_value: String,
	difficulty_value: int = -1
) -> void:
	course_path = course_path_value;
	title_text = title_value;
	_mastery_score = float(mastery.get("score", 0.0));
	_mastery_has_data = bool(mastery.get("has_data", false));
	_mastery_coverage = float(mastery.get("coverage", 0.0));
	_mastery_detail = detail_value;
	_status_text = status_value;
	_tooltip = tooltip_value;
	_difficulty = difficulty_value;
	if is_node_ready():
		_apply();


# Pushes the stored data to the inner ButtonFile.
func _apply() -> void:
	_button.content_return_on_pressed = course_path;
	_button.set_display_text(title_text);
	_button.set_mastery(
		_mastery_score,
		_mastery_has_data,
		_mastery_coverage,
		_mastery_detail
	);
	_button.set_status(_status_text);
	_button.set_difficulty(_difficulty);
	_button.disabled = false;
	_button.tooltip_text = _tooltip;


# Forwards the inner button press with the configured course path.
func _on_button_pressed(content: String) -> void:
	lesson_pressed.emit(content);
