class_name LessonPlanLib
extends RefCounted

# Lesson difficulty, hard caps and next-lesson suggestions.
#
# Each curriculum lesson carries a difficulty score 0..100 or "unknown".
# Unknown lessons are ignored for caps and suggestions. A scored lesson that
# has never been mastered acts as a hard cap for progression: the effective
# user score is min(user_score, lowest difficulty among never-mastered lessons).
# Once a lesson has been mastered at least once, losing current mastery does
# not re-apply the cap. Advanced or optional lessons are intentionally scored
# high (B1+) so vocabulary learners are not forced through them early.

const AssessmentLibScript = preload("res://global/modules/AssessmentLib.gd");

const SUGGESTION_MAX_DISTANCE: float = 8.0;


static func get_lesson_difficulty(lesson: Dictionary) -> int:
	var raw: Variant = lesson.get("difficulty", null);
	if typeof(raw) == TYPE_INT:
		var value: int = int(raw);
		if value >= 0 and value <= 100:
			return value;
	elif typeof(raw) == TYPE_FLOAT:
		var rounded: float = round(float(raw));
		if is_equal_approx(float(raw), rounded):
			var value: int = int(rounded);
			if value >= 0 and value <= 100:
				return value;
	return -1;


static func get_lesson_course_path(lesson: Dictionary, src: String, dst: String) -> String:
	var course: String = str(lesson.get("course", ""));
	if course.is_empty():
		return "";
	return "res://data/cours/%s_%s/%s" % [src, dst, course];


static func is_lesson_mastered(lesson: Dictionary, src: String, dst: String) -> bool:
	var mastery: Dictionary = MasteryLib.get_curriculum_lesson_mastery(lesson, src, dst);
	return MasteryLib.is_mastered(
		float(mastery.get("score", 0.0)),
		bool(mastery.get("has_data", false))
	);


static func evaluate_progression(src: String, dst: String) -> Dictionary:
	var raw_score: float = AssessmentLibScript.get_user_score(src, dst);
	var curriculum: Dictionary = CurriculumLib.load_curriculum(src, dst);
	var lessons: Array[Dictionary] = CurriculumLib.get_curriculum_lessons(curriculum);
	var mastered_ids: Dictionary = {};
	var ever_mastered_ids: Dictionary = {};
	for lesson in lessons:
		var lesson_id: String = str(lesson.get("id", ""));
		if lesson_id.is_empty():
			continue;
		var mastery: Dictionary = MasteryLib.get_curriculum_lesson_mastery(
			lesson,
			src,
			dst
		);
		if MasteryLib.is_mastered(
			float(mastery.get("score", 0.0)),
			bool(mastery.get("has_data", false))
		):
			mastered_ids[lesson_id] = true;
		if CourseProgress.is_lesson_ever_mastered(lesson_id, src, dst):
			ever_mastered_ids[lesson_id] = true;
	return evaluate_lessons(
		src,
		dst,
		raw_score,
		lessons,
		mastered_ids,
		ever_mastered_ids
	);


static func _sort_progression_entries(entries: Array[Dictionary]) -> void:
	entries.sort_custom(func(a, b):
		var da: int = int(a.get("difficulty", 100));
		var db: int = int(b.get("difficulty", 100));
		if da != db:
			return da < db;
		return int(a.get("order", 0)) < int(b.get("order", 0));
	);


static func evaluate_lessons(
	src: String,
	dst: String,
	raw_score: float,
	lessons: Array,
	mastered_ids: Dictionary = {},
	ever_mastered_ids: Variant = null
) -> Dictionary:
	var ever_ids: Dictionary = mastered_ids;
	if typeof(ever_mastered_ids) == TYPE_DICTIONARY:
		ever_ids = ever_mastered_ids;
	var unmastered: Array[Dictionary] = [];
	var never_mastered: Array[Dictionary] = [];
	var mastered_count: int = 0;
	var ever_mastered_count: int = 0;
	for index in range(lessons.size()):
		var raw_lesson: Variant = lessons[index];
		if typeof(raw_lesson) != TYPE_DICTIONARY:
			continue;
		var lesson: Dictionary = raw_lesson;
		var difficulty: int = get_lesson_difficulty(lesson);
		if difficulty < 0:
			continue;
		var lesson_id: String = str(lesson.get("id", ""));
		var currently_mastered: bool = mastered_ids.has(lesson_id);
		var ever_mastered: bool = currently_mastered or ever_ids.has(lesson_id);
		if ever_mastered:
			ever_mastered_count += 1;
		if currently_mastered:
			mastered_count += 1;
			continue;
		var entry: Dictionary = {
			"lesson": lesson,
			"difficulty": difficulty,
			"order": index,
			"id": lesson_id,
			"title": str(lesson.get("title", "")),
			"course_path": get_lesson_course_path(lesson, src, dst),
		};
		unmastered.append(entry);
		if not ever_mastered:
			never_mastered.append(entry);
	_sort_progression_entries(unmastered);
	_sort_progression_entries(never_mastered);
	var has_cap: bool = not never_mastered.is_empty();
	var cap_entry: Dictionary = never_mastered[0] if has_cap else {};
	var cap_difficulty: int = int(cap_entry.get("difficulty", 100));
	var effective_score: float = raw_score;
	var capped: bool = false;
	if raw_score >= 0.0 and has_cap:
		effective_score = minf(raw_score, float(cap_difficulty));
		capped = raw_score >= float(cap_difficulty) - 0.0001;
	var cap_lesson: Dictionary = {}
	if has_cap:
		var raw_lesson: Variant = cap_entry.get("lesson", {});
		if typeof(raw_lesson) == TYPE_DICTIONARY:
			cap_lesson = raw_lesson;
	return {
		"raw_score": raw_score,
		"effective_score": effective_score,
		"capped": capped,
		"has_cap": has_cap,
		"cap_lesson": cap_lesson,
		"cap_lesson_id": str(cap_entry.get("id", "")),
		"cap_lesson_title": str(cap_entry.get("title", "")),
		"cap_course_path": str(cap_entry.get("course_path", "")),
		"cap_difficulty": cap_difficulty,
		"lessons_total": lessons.size(),
		"lessons_mastered": mastered_count,
		"lessons_ever_mastered": ever_mastered_count,
		"unmastered": unmastered,
		"never_mastered": never_mastered,
	};


static func get_lesson_suggestion(
	src: String,
	dst: String,
	max_distance: float = SUGGESTION_MAX_DISTANCE,
	progression: Dictionary = {}
) -> Dictionary:
	var progress: Dictionary = (
		progression if not progression.is_empty() else evaluate_progression(src, dst)
	);
	if bool(progress.get("capped", false)):
		return _suggestion_from_progress_entry(progress, progress.get("cap_lesson", {}), 0.0);
	var score: float = float(progress.get("effective_score", -1.0));
	if score < 0.0:
		return {};
	var best: Dictionary = {};
	var best_distance: float = 1000000.0;
	for raw_entry in progress.get("unmastered", []):
		if typeof(raw_entry) != TYPE_DICTIONARY:
			continue;
		var entry: Dictionary = raw_entry;
		var distance: float = absf(float(entry.get("difficulty", 0)) - score);
		if distance > max_distance:
			continue;
		if (
			distance < best_distance
			or (
				is_equal_approx(distance, best_distance)
				and int(entry.get("difficulty", 100)) < int(best.get("difficulty", 100))
			)
		):
			best = entry;
			best_distance = distance;
	if best.is_empty():
		return {};
	return {
		"lesson": best.get("lesson", {}),
		"lesson_id": str(best.get("id", "")),
		"title": str(best.get("title", "")),
		"course_path": str(best.get("course_path", "")),
		"difficulty": int(best.get("difficulty", 0)),
		"distance": best_distance,
		"capped": false,
	};


static func _suggestion_from_progress_entry(
	progress: Dictionary,
	_lesson: Dictionary,
	distance: float
) -> Dictionary:
	var cap_lesson: Dictionary = progress.get("cap_lesson", {});
	return {
		"lesson": cap_lesson,
		"lesson_id": str(progress.get("cap_lesson_id", "")),
		"title": str(progress.get("cap_lesson_title", "")),
		"course_path": str(progress.get("cap_course_path", "")),
		"difficulty": int(progress.get("cap_difficulty", 0)),
		"distance": distance,
		"capped": true,
	};
