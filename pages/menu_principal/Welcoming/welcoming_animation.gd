extends Node3D

const STEP: float = 0.1
const DURATION: float = 0.5
const MIN_RATIO: float = 0.2
const MAX_RATIO: float = 0.8
const ALPHA_BY_STEP: Array[float] = [0.0, 0.05, 0.75, 1.0, 0.75, 0.05, 0.0]

var _path_follows: Array[PathFollow3D] = []
var _labels: Array[Label3D] = []
var _tween: Tween

@onready var _path: Path3D = %Path3D;


func _ready() -> void:
	for child in _path.get_children():
		if child is PathFollow3D:
			_path_follows.append(child)
			var label: Label3D = _find_label(child)
			_labels.append(label)
			if label != null:
				_set_label_alpha(label, _alpha_for_ratio(child.progress_ratio))


func _on_step_timer_timeout() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()

	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.set_trans(Tween.TRANS_CUBIC)
	_tween.set_ease(Tween.EASE_IN_OUT)

	for i in _path_follows.size():
		var path_follow: PathFollow3D = _path_follows[i]
		var label: Label3D = _labels[i]
		var target: float = path_follow.progress_ratio + STEP

		if target > MAX_RATIO + 0.0001:
			# Passage 0.8 -> 0.2 instantané, sans interpolation.
			path_follow.progress_ratio = MIN_RATIO
			if label != null:
				_set_label_alpha(label, _alpha_for_ratio(MIN_RATIO))
			continue

		_tween.tween_property(path_follow, "progress_ratio", target, DURATION)
		if label != null:
			_tween.tween_property(label, "modulate:a", _alpha_for_ratio(target), DURATION)


func _find_label(path_follow: PathFollow3D) -> Label3D:
	for child in path_follow.get_children():
		if child is Label3D:
			return child
	return null


func _alpha_for_ratio(ratio: float) -> float:
	var index: int = int(round((ratio - MIN_RATIO) / STEP))
	index = clampi(index, 0, ALPHA_BY_STEP.size() - 1)
	return ALPHA_BY_STEP[index]


func _set_label_alpha(label: Label3D, alpha: float) -> void:
	var color: Color = label.modulate
	color.a = alpha
	label.modulate = color
