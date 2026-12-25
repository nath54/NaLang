class_name StatsCurvePlot
extends Control

# Custom-drawn plot area used by StatsCurve.tscn.
# Each series can be enabled independently so a page can split raw counts and
# percentage rates into separate plots. Visual parameters are exported so they
# can be tweaked in the inspector.

@export var background_color: Color = Color(0.5, 0.5, 0.5, 0.12);
@export var grid_color: Color = Color(0.5, 0.5, 0.5, 0.28);
@export var axis_color: Color = Color(0.65, 0.65, 0.65, 0.65);
@export var mastered_color: Color = Color(0.3, 0.78, 0.45, 1.0);
@export var mastery_color: Color = Color(0.42, 0.62, 0.98, 1.0);
@export var success_color: Color = Color(0.96, 0.65, 0.24, 1.0);
@export var level_color: Color = Color(0.62, 0.4, 0.95, 1.0);
@export var line_width: float = 2.0;
@export var point_radius: float = 3.0;
@export var padding: float = 12.0;
@export var grid_lines: int = 4;
@export var show_mastered: bool = true;
@export var show_mastery: bool = true;
@export var show_success: bool = true;
@export var show_level: bool = false;
@export var scale_font_size: int = 11;
@export var scale_color: Color = Color(0.45, 0.45, 0.45, 0.9);

var _points: Array = [];
var _mastered_max: int = 0;


func set_points(points: Array, mastered_max: int = 0) -> void:
	_points = points.duplicate(true);
	_mastered_max = mastered_max;
	queue_redraw();


func _draw() -> void:
	var plot_size: Vector2 = size;
	if plot_size.x <= padding * 2.0 or plot_size.y <= padding * 2.0:
		return;
	var plot_rect: Rect2 = Rect2(
		Vector2(padding, padding),
		plot_size - Vector2(padding * 2.0, padding * 2.0)
	);
	draw_rect(plot_rect, background_color, true);
	for index in range(grid_lines + 1):
		var ratio: float = float(index) / float(maxi(grid_lines, 1));
		var y: float = plot_rect.position.y + plot_rect.size.y * ratio;
		draw_line(
			Vector2(plot_rect.position.x, y),
			Vector2(plot_rect.end.x, y),
			grid_color,
			1.0
		);
	draw_line(
		plot_rect.position,
		Vector2(plot_rect.position.x, plot_rect.end.y),
		axis_color,
		1.0
	);
	draw_line(
		Vector2(plot_rect.position.x, plot_rect.end.y),
		plot_rect.end,
		axis_color,
		1.0
	);
	if _points.is_empty():
		return;
	#
	var mastered_points: PackedVector2Array = PackedVector2Array();
	var mastery_points: PackedVector2Array = PackedVector2Array();
	var success_points: PackedVector2Array = PackedVector2Array();
	var level_points: PackedVector2Array = PackedVector2Array();
	var count: int = _points.size();
	var max_mastered: int = maxi(_mastered_max, 1);
	for index in count:
		var point: Dictionary = _points[index];
		var x_ratio: float = 0.5;
		if count > 1:
			x_ratio = float(index) / float(count - 1);
		var x: float = plot_rect.position.x + plot_rect.size.x * x_ratio;
		if show_mastered:
			var mastered_ratio: float = clampf(
				float(point.get("mastered", 0)) / float(max_mastered),
				0.0,
				1.0
			);
			mastered_points.append(Vector2(
				x,
				plot_rect.end.y - plot_rect.size.y * mastered_ratio
			));
		if show_mastery:
			var mastery_ratio: float = clampf(
				float(point.get("mastery", 0.0)),
				0.0,
				1.0
			);
			mastery_points.append(Vector2(
				x,
				plot_rect.end.y - plot_rect.size.y * mastery_ratio
			));
		if show_success:
			var success_ratio: float = clampf(
				float(point.get("success_rate", 0.0)),
				0.0,
				1.0
			);
			success_points.append(Vector2(
				x,
				plot_rect.end.y - plot_rect.size.y * success_ratio
			));
		if show_level:
			var point_score: Variant = point.get("score", point.get("level", 0));
			var level_ratio: float = clampf(
				float(point_score) / 100.0,
				0.0,
				1.0
			);
			level_points.append(Vector2(
				x,
				plot_rect.end.y - plot_rect.size.y * level_ratio
			));
	if show_mastered:
		_draw_series(mastered_points, mastered_color);
	if show_mastery:
		_draw_series(mastery_points, mastery_color);
	if show_success:
		_draw_series(success_points, success_color);
	if show_level:
		_draw_series(level_points, level_color);
	_draw_scale_labels(plot_rect);


func _draw_series(points: PackedVector2Array, color: Color) -> void:
	if points.is_empty():
		return;
	if points.size() == 1:
		draw_circle(points[0], point_radius, color);
		return;
	draw_polyline(points, color, line_width, true);
	draw_circle(points[points.size() - 1], point_radius + 1.0, color);


func _draw_scale_labels(plot_rect: Rect2) -> void:
	var font: Font = get_theme_default_font();
	if font == null:
		return;
	var top_text: String = "";
	var bottom_text: String = "";
	if show_level and not (show_mastered or show_mastery or show_success):
		top_text = "100";
		bottom_text = "0";
	elif show_mastered and not (show_mastery or show_success or show_level):
		top_text = str(maxi(_mastered_max, 0));
		bottom_text = "0";
	elif (show_mastery or show_success) and not (show_mastered or show_level):
		top_text = "100 %";
		bottom_text = "0 %";
	else:
		return;
	var baseline_top: float = plot_rect.position.y + float(scale_font_size) + 4.0;
	var baseline_bottom: float = plot_rect.end.y - 4.0;
	draw_string(
		font,
		Vector2(plot_rect.position.x + 6.0, baseline_top),
		top_text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1.0,
		scale_font_size,
		scale_color
	);
	draw_string(
		font,
		Vector2(plot_rect.position.x + 6.0, baseline_bottom),
		bottom_text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1.0,
		scale_font_size,
		scale_color
	);
