class_name MasteryLib
extends RefCounted

# Element importance and sheet/course mastery.

static func get_element_importance(element: Dictionary, lang: String) -> float:
	if not element.has("importance"):
		return Global.DEFAULT_IMPORTANCE;
	#
	var importance: Variant = element["importance"];
	#
	if typeof(importance) == TYPE_DICTIONARY:
		if importance.has(lang):
			return float(importance[lang]);
		if importance.has("default"):
			return float(importance["default"]);
		return Global.DEFAULT_IMPORTANCE;
	elif typeof(importance) == TYPE_INT or typeof(importance) == TYPE_FLOAT:
		return float(importance);
	#
	return Global.DEFAULT_IMPORTANCE;

static func get_green_threshold() -> float:
	var mastery_cfg: Variant = Tracking.get_config().get("mastery", {});
	if typeof(mastery_cfg) != TYPE_DICTIONARY:
		return Tracking.DEFAULT_MASTERY_GREEN;
	return float(mastery_cfg.get("green_threshold", Tracking.DEFAULT_MASTERY_GREEN));

static func get_orange_threshold() -> float:
	var mastery_cfg: Variant = Tracking.get_config().get("mastery", {});
	if typeof(mastery_cfg) != TYPE_DICTIONARY:
		return Tracking.DEFAULT_MASTERY_ORANGE;
	return float(mastery_cfg.get("orange_threshold", Tracking.DEFAULT_MASTERY_ORANGE));

static func is_mastered(score: float, has_data: bool) -> bool:
	return has_data and score >= MasteryLib.get_green_threshold();

static func get_curriculum_lesson_mastery(
	lesson: Dictionary,
	src: String,
	dst: String
) -> Dictionary:
	var lesson_id: String = str(lesson.get("id", ""));
	var exercise_mastery: Dictionary = MasteryLib._get_lesson_exercise_mastery(
		lesson,
		src,
		dst
	);
	var sheet_mastery: Dictionary = MasteryLib._empty_mastery();
	var sheet_path: String = CurriculumLib.get_lesson_sheet_path(lesson);
	if not sheet_path.is_empty() and FileAccess.file_exists(
		FicheLib.resolve_fiche_path(sheet_path)
	):
		var computed_sheet: Dictionary = MasteryLib.get_sheet_mastery(
			sheet_path,
			src,
			dst
		);
		if int(computed_sheet.get("total", 0)) > 0:
			sheet_mastery = computed_sheet;
	var has_exercises: bool = int(exercise_mastery.get("total", 0)) > 0;
	var has_sheet: bool = int(sheet_mastery.get("total", 0)) > 0;
	var assessment_granted: bool = (
		not lesson_id.is_empty()
		and CourseProgress.is_lesson_mastered_by_assessment(lesson_id, src, dst)
	);
	if assessment_granted:
		if not lesson_id.is_empty():
			CourseProgress.mark_lesson_ever_mastered(lesson_id, src, dst);
		return {
			"score": 1.0,
			"coverage": 1.0,
			"average": 1.0,
			"attempted": 1,
			"total": 1,
			"has_data": true,
			"assessment_granted": true,
			"exercise_mastery": exercise_mastery,
			"sheet_mastery": sheet_mastery,
			"has_exercises": has_exercises,
			"has_sheet": has_sheet,
			"ever_mastered": true,
		};
	var combined: Dictionary = MasteryLib._empty_mastery();
	if has_exercises and has_sheet:
		combined = MasteryLib._combine_masteries(exercise_mastery, sheet_mastery);
	elif has_exercises:
		combined = MasteryLib._copy_mastery(exercise_mastery);
	elif has_sheet:
		combined = MasteryLib._copy_mastery(sheet_mastery);
	if MasteryLib.is_mastered(
		float(combined.get("score", 0.0)),
		bool(combined.get("has_data", false))
	) and not lesson_id.is_empty():
		CourseProgress.mark_lesson_ever_mastered(lesson_id, src, dst);
	combined["assessment_granted"] = false;
	combined["exercise_mastery"] = exercise_mastery;
	combined["sheet_mastery"] = sheet_mastery;
	combined["has_exercises"] = has_exercises;
	combined["has_sheet"] = has_sheet;
	combined["ever_mastered"] = (
		not lesson_id.is_empty()
		and CourseProgress.is_lesson_ever_mastered(lesson_id, src, dst)
	);
	return combined;


static func _copy_mastery(mastery: Dictionary) -> Dictionary:
	return {
		"score": clampf(float(mastery.get("score", 0.0)), 0.0, 1.0),
		"coverage": clampf(float(mastery.get("coverage", 0.0)), 0.0, 1.0),
		"average": clampf(float(mastery.get("average", 0.0)), 0.0, 1.0),
		"attempted": int(mastery.get("attempted", 0)),
		"total": int(mastery.get("total", 0)),
		"has_data": bool(mastery.get("has_data", false)),
	};


static func _combine_masteries(first: Dictionary, second: Dictionary) -> Dictionary:
	var total: int = int(first.get("total", 0)) + int(second.get("total", 0));
	var attempted: int = int(first.get("attempted", 0)) + int(second.get("attempted", 0));
	var score: float = minf(
		float(first.get("score", 0.0)),
		float(second.get("score", 0.0))
	);
	var coverage: float = 0.0;
	if total > 0:
		coverage = float(attempted) / float(total);
	return {
		"score": clampf(score, 0.0, 1.0),
		"coverage": clampf(coverage, 0.0, 1.0),
		"average": clampf(score, 0.0, 1.0),
		"attempted": attempted,
		"total": total,
		"has_data": bool(first.get("has_data", false)) or bool(second.get("has_data", false)),
	};


static func get_lesson_exercise_mastery(
	lesson: Dictionary,
	src: String,
	dst: String
) -> Dictionary:
	return MasteryLib._get_lesson_exercise_mastery(lesson, src, dst);

static func _get_lesson_exercise_mastery(
	lesson: Dictionary,
	src: String,
	dst: String
) -> Dictionary:
	var exercise_data: Dictionary = CurriculumLib.load_exercise_data(lesson, src, dst);
	if exercise_data.is_empty():
		return MasteryLib._empty_mastery();
	#
	var subtopics: Variant = exercise_data.get("subtopics", []);
	if typeof(subtopics) != TYPE_ARRAY:
		return MasteryLib._empty_mastery();
	#
	var lesson_id: String = str(lesson.get("id", ""));
	if lesson_id.is_empty():
		return MasteryLib._empty_mastery();
	#
	return CourseProgress.get_lesson_mastery(lesson_id, src, dst, subtopics);

static func get_sheet_mastery(fiche_path: String, src: String, dst: String) -> Dictionary:
	var sheet_id: String = FicheLib.get_fiche_id(fiche_path);
	var elements: Dictionary = FicheLib.get_fiche_elements(fiche_path);
	#
	var total: int = 0;
	var attempted: int = 0;
	var score_sum: float = 0.0;
	var attempted_score_sum: float = 0.0;
	#
	for element_key in elements.keys():
		var element_id: String = str(element_key);
		var element: Dictionary = elements[element_key];
		var words_src: Array = element.get(src, []);
		var words_dst: Array = element.get(dst, []);
		if words_src.is_empty() or words_dst.is_empty():
			continue;
		#
		total += 1;
		var tries: int = Tracking.get_tries(sheet_id, element_id, src, dst);
		if tries > 0:
			attempted += 1;
			var item_score: float = Tracking.get_score(sheet_id, element_id, src, dst);
			score_sum += item_score;
			attempted_score_sum += item_score;
	#
	return MasteryLib._mastery_result(total, attempted, score_sum, attempted_score_sum);


static func _mastery_result(
	total: int,
	attempted: int,
	score_sum: float,
	attempted_score_sum: float
) -> Dictionary:
	var mastery: float = 0.0;
	var coverage: float = 0.0;
	var average_attempted: float = 0.0;
	if total > 0:
		mastery = score_sum / float(total);
		coverage = float(attempted) / float(total);
	if attempted > 0:
		average_attempted = attempted_score_sum / float(attempted);
	#
	return {
		"score": clampf(mastery, 0.0, 1.0),
		"coverage": clampf(coverage, 0.0, 1.0),
		"average": clampf(average_attempted, 0.0, 1.0),
		"attempted": attempted,
		"total": total,
		"has_data": attempted > 0,
	};

static func _empty_mastery() -> Dictionary:
	return {
		"score": 0.0,
		"coverage": 0.0,
		"average": 0.0,
		"attempted": 0,
		"total": 0,
		"has_data": false,
	};

static func get_course_mastery(course_path: String, src: String, dst: String) -> Dictionary:
	var curriculum: Dictionary = CurriculumLib.load_curriculum(src, dst);
	if curriculum.is_empty():
		return MasteryLib._empty_mastery();
	#
	var lesson: Dictionary = CurriculumLib.find_lesson_by_course(curriculum, course_path, src, dst);
	if lesson.is_empty():
		return MasteryLib._empty_mastery();
	return MasteryLib.get_curriculum_lesson_mastery(lesson, src, dst);

static func get_directory_mastery(dir_path: String, src: String, dst: String) -> Dictionary:
	var curriculum: Dictionary = CurriculumLib.load_curriculum(src, dst);
	if curriculum.is_empty():
		return MasteryLib._empty_mastery();
	#
	var prefix: String = "res://data/cours/%s_%s/" % [src, dst];
	var relative_dir: String = "";
	if dir_path.begins_with(prefix):
		relative_dir = dir_path.substr(prefix.length()).trim_suffix("/");
	#
	var score_sum: float = 0.0;
	var coverage_sum: float = 0.0;
	var attempted: int = 0;
	var total: int = 0;
	var count: int = 0;
	var has_data: bool = false;
	#
	for lesson in CurriculumLib.get_curriculum_lessons(curriculum):
		var course: String = str(lesson.get("course", ""));
		if not relative_dir.is_empty() and not course.begins_with(relative_dir + "/"):
			continue;
		#
		var mastery: Dictionary = MasteryLib.get_course_mastery(prefix + course, src, dst);
		if int(mastery.get("total", 0)) == 0:
			continue;
		#
		count += 1;
		score_sum += float(mastery.get("score", 0.0));
		coverage_sum += float(mastery.get("coverage", 0.0));
		attempted += int(mastery.get("attempted", 0));
		total += int(mastery.get("total", 0));
		has_data = has_data or bool(mastery.get("has_data", false));
	#
	if count == 0:
		return MasteryLib._empty_mastery();
	#
	var score: float = score_sum / float(count);
	return {
		"score": clampf(score, 0.0, 1.0),
		"coverage": clampf(coverage_sum / float(count), 0.0, 1.0),
		"average": clampf(score, 0.0, 1.0),
		"attempted": attempted,
		"total": total,
		"has_data": has_data,
	};
