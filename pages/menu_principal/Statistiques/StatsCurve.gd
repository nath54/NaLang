class_name StatsCurve
extends PanelContainer

# Reusable progression curve template.
# The plot itself is drawn by StatsCurvePlot; this controller passes the
# points built by StatsLib and updates the three legend values.

@onready var _plot: StatsCurvePlot = %Plot;
@onready var _legend: HBoxContainer = %Legend;
@onready var _empty_label: Label = %EmptyLabel;
@onready var _legend_mastered_label: Label = %LegendMasteredLabel;
@onready var _legend_mastery_label: Label = %LegendMasteryLabel;
@onready var _legend_success_label: Label = %LegendSuccessLabel;

var _points: Array = [];
var _mastered_max: int = 0;


func _ready() -> void:
	_empty_label.text = tr(
		"No answers yet. Complete a quiz to see your progression."
	);
	_apply();


func set_curve(points: Array, mastered_max: int = 0) -> void:
	_points = points.duplicate(true);
	_mastered_max = mastered_max;
	if is_node_ready():
		_apply();


func _apply() -> void:
	_plot.set_points(_points, _mastered_max);
	var has_points: bool = not _points.is_empty();
	_legend.visible = has_points;
	_empty_label.visible = not has_points;
	if not has_points:
		return;
	var last: Dictionary = _points[_points.size() - 1];
	_legend_mastered_label.text = tr("Mastered: %d") % int(
		last.get("mastered", 0)
	);
	_legend_mastery_label.text = tr("Average mastery: %d %%") % int(
		round(float(last.get("mastery", 0.0)) * 100.0)
	);
	_legend_success_label.text = tr("Success rate: %d %%") % int(
		round(float(last.get("success_rate", 0.0)) * 100.0)
	);
