class_name StatsCurve
extends PanelContainer

# Reusable progression curve template.
# The plot itself is drawn by StatsCurvePlot; this controller passes the
# points built by StatsLib and updates the visible legend values.
# Series visibility is exported so the statistics page can split raw counts
# and percentage rates into separate plots.

@export var show_mastered: bool = true;
@export var show_mastery: bool = true;
@export var show_success: bool = true;
@export var show_level: bool = false;

@onready var _plot: StatsCurvePlot = %Plot;
@onready var _legend: HBoxContainer = %Legend;
@onready var _empty_label: Label = %EmptyLabel;
@onready var _mastered_item: HBoxContainer = %MasteredItem;
@onready var _mastery_item: HBoxContainer = %MasteryItem;
@onready var _success_item: HBoxContainer = %SuccessItem;
@onready var _level_item: HBoxContainer = %LevelItem;
@onready var _legend_mastered_label: Label = %LegendMasteredLabel;
@onready var _legend_mastery_label: Label = %LegendMasteryLabel;
@onready var _legend_success_label: Label = %LegendSuccessLabel;
@onready var _legend_level_label: Label = %LegendLevelLabel;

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
	_configure_series();
	_plot.set_points(_points, _mastered_max);
	var has_points: bool = not _points.is_empty();
	var has_series: bool = show_mastered or show_mastery or show_success or show_level;
	_legend.visible = has_points and has_series;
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
	_legend_level_label.text = tr("Level: %.1f") % float(
		last.get("score", last.get("level", 0))
	);


func _configure_series() -> void:
	_plot.show_mastered = show_mastered;
	_plot.show_mastery = show_mastery;
	_plot.show_success = show_success;
	_plot.show_level = show_level;
	_mastered_item.visible = show_mastered;
	_mastery_item.visible = show_mastery;
	_success_item.visible = show_success;
	_level_item.visible = show_level;
