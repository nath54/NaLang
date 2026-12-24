class_name CurriculumLib
extends RefCounted

# Curriculum, lesson and exercise loading.

const CURRICULUM_DIR: String = "res://data/curriculum/";

const EXERCISES_DIR: String = "res://data/exercises/";

const FICHES_DIR: String = "res://data/fiches/";

static var _curriculum_cache: Dictionary = {};

static var _exercise_cache: Dictionary = {};

static func load_curriculum(src: String, dst: String) -> Dictionary:
	var key: String = "%s_%s" % [src, dst];
	if _curriculum_cache.has(key):
		return _curriculum_cache[key];
	#
	var path: String = CURRICULUM_DIR + key + ".json";
	var data: Dictionary = {};
	if FileAccess.file_exists(path):
		data = FileLib.load_file(path);
	_curriculum_cache[key] = data;
	return data;

static func get_curriculum_lessons(curriculum: Dictionary) -> Array[Dictionary]:
	var lessons: Array[Dictionary] = [];
	var units: Variant = curriculum.get("units", []);
	if typeof(units) != TYPE_ARRAY:
		return lessons;
	#
	for raw_unit in units:
		if typeof(raw_unit) != TYPE_DICTIONARY:
			continue;
		var unit: Dictionary = raw_unit;
		var raw_lessons: Variant = unit.get("lessons", []);
		if typeof(raw_lessons) != TYPE_ARRAY:
			continue;
		for raw_lesson in raw_lessons:
			if typeof(raw_lesson) == TYPE_DICTIONARY:
				lessons.append(raw_lesson);
	return lessons;

static func find_lesson(curriculum: Dictionary, lesson_id: String) -> Dictionary:
	for lesson in CurriculumLib.get_curriculum_lessons(curriculum):
		if str(lesson.get("id", "")) == lesson_id:
			return lesson;
	return {};

static func get_lesson_sheet_path(lesson: Dictionary) -> String:
	var sheet: String = str(lesson.get("sheet", ""))
	if sheet.is_empty():
		return ""
	return FicheLib.resolve_fiche_path(FICHES_DIR + sheet)


static func find_lesson_by_course(curriculum: Dictionary, course_path: String, src: String, dst: String) -> Dictionary:
	var prefix: String = "res://data/cours/%s_%s/" % [src, dst];
	if not course_path.begins_with(prefix):
		return {};
	var relative_path: String = course_path.substr(prefix.length());
	#
	for lesson in CurriculumLib.get_curriculum_lessons(curriculum):
		if str(lesson.get("course", "")) == relative_path:
			return lesson;
	return {};

static func get_next_lesson(curriculum: Dictionary, lesson_id: String) -> Dictionary:
	var lessons: Array[Dictionary] = CurriculumLib.get_curriculum_lessons(curriculum);
	for i in range(lessons.size() - 1):
		if str(lessons[i].get("id", "")) == lesson_id:
			return lessons[i + 1];
	return {};

static func load_exercise_data(lesson: Dictionary, src: String, dst: String) -> Dictionary:
	var relative_path: String = str(lesson.get("exercises", ""));
	if relative_path.is_empty():
		return {};
	#
	var path: String = EXERCISES_DIR + "%s_%s/" % [src, dst] + relative_path;
	if _exercise_cache.has(path):
		return _exercise_cache[path];
	#
	var data: Dictionary = {};
	if FileAccess.file_exists(path):
		data = FileLib.load_file(path);
	_exercise_cache[path] = data;
	return data;
