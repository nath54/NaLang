class_name ExerciseLib
extends RefCounted

# Exercise session loading, scoring and answer formatting.

static var _validation_backup: Dictionary = {};

static func load_exercises(
	lesson_id: String,
	src: String,
	dst: String
) -> Array[Dictionary]:
	var result: Array[Dictionary] = [];
	if lesson_id.is_empty():
		return result;
	var curriculum: Dictionary = CurriculumLib.load_curriculum(src, dst);
	var lesson: Dictionary = CurriculumLib.find_lesson(curriculum, lesson_id);
	if lesson.is_empty():
		return result;
	var exercise_data: Dictionary = CurriculumLib.load_exercise_data(lesson, src, dst);
	if exercise_data.is_empty():
		return result;
	var subtopics: Variant = exercise_data.get("subtopics", []);
	if typeof(subtopics) != TYPE_ARRAY:
		return result;
	for raw_subtopic in subtopics:
		if typeof(raw_subtopic) != TYPE_DICTIONARY:
			continue;
		var subtopic: Dictionary = raw_subtopic;
		var subtopic_id: String = str(subtopic.get("id", ""));
		var subtopic_title: String = str(subtopic.get("title", ""));
		var raw_exercises: Variant = subtopic.get("exercises", []);
		if typeof(raw_exercises) != TYPE_ARRAY:
			continue;
		for raw_exercise in raw_exercises:
			if typeof(raw_exercise) != TYPE_DICTIONARY:
				continue;
			var exercise: Dictionary = raw_exercise.duplicate(true);
			exercise["_subtopic_id"] = subtopic_id;
			exercise["_subtopic_title"] = subtopic_title;
			result.append(exercise);
	return result;

static func shuffle_exercises(exercises: Array[Dictionary]) -> void:
	for i in range(exercises.size() - 1, 0, -1):
		var j: int = Global.rng.randi_range(0, i);
		var tmp: Dictionary = exercises[i];
		exercises[i] = exercises[j];
		exercises[j] = tmp;

static func shuffled_indices(size: int) -> Array[int]:
	var indices: Array[int] = [];
	for i in range(size):
		indices.append(i);
	for i in range(indices.size() - 1, 0, -1):
		var j: int = Global.rng.randi_range(0, i);
		var tmp: int = indices[i];
		indices[i] = indices[j];
		indices[j] = tmp;
	return indices;

static func score_mcq(exercise: Dictionary, index: int) -> float:
	var answer: int = int(exercise.get("answer", -1));
	return 1.0 if index == answer else 0.0;

static func score_text(exercise: Dictionary, user_input: String) -> float:
	var score: float = 0.0;
	var normalized_input: String = TextLib.traite_txt(user_input);
	var answers: Variant = exercise.get("answer", []);
	if typeof(answers) == TYPE_ARRAY:
		for solution in answers:
			var candidate: float = 1.0 - TextLib.normalized_levenshtein_distance(
				normalized_input,
				TextLib.traite_txt(str(solution))
			);
			var article_score: float = TextLib.optional_article_score(
				user_input,
				str(solution)
			);
			if article_score > candidate:
				candidate = article_score;
			if candidate > score:
				score = candidate;
	elif typeof(answers) == TYPE_STRING:
		score = 1.0 - TextLib.normalized_levenshtein_distance(
			normalized_input,
			TextLib.traite_txt(str(answers))
		);
		var article_score: float = TextLib.optional_article_score(
			user_input,
			str(answers)
		);
		if article_score > score:
			score = article_score;
	return clampf(score, 0.0, 1.0);

static func correct_answer_text(exercise: Dictionary) -> String:
	var exercise_type: String = str(exercise.get("type", ""));
	if exercise_type == "mcq":
		var choices: Variant = exercise.get("choices", []);
		var answer: int = int(exercise.get("answer", -1));
		if typeof(choices) == TYPE_ARRAY and answer >= 0 and answer < choices.size():
			return str(choices[answer]);
		return "";
	var answers: Variant = exercise.get("answer", []);
	if typeof(answers) == TYPE_ARRAY:
		var parts: PackedStringArray = [];
		for solution in answers:
			parts.append(str(solution));
		return " / ".join(parts);
	return str(answers);

static func average_score(scores: Array[float]) -> float:
	var score_sum: float = 0.0;
	for score in scores:
		score_sum += score;
	if scores.is_empty():
		return 0.0;
	return score_sum / float(scores.size());

static func record_answer(
	lesson_id: String,
	subtopic_id: String,
	exercise_id: String,
	src: String,
	dst: String,
	score: float,
	elapsed_ms: int
) -> void:
	CourseProgress.record_exercise(
		lesson_id,
		subtopic_id,
		exercise_id,
		src,
		dst,
		score,
		elapsed_ms
	);

# ---------------------------------------------------------------------------
# Lesson sheet validation
# ---------------------------------------------------------------------------

static func has_lesson_sheet_validation(
	lesson_id: String,
	src: String,
	dst: String
) -> bool:
	var curriculum: Dictionary = CurriculumLib.load_curriculum(src, dst);
	var lesson: Dictionary = CurriculumLib.find_lesson(curriculum, lesson_id);
	if lesson.is_empty():
		return false;
	var sheet_path: String = ExerciseLib._lesson_sheet_path(lesson);
	if sheet_path.is_empty():
		return false;
	return ExerciseLib._sheet_element_count(sheet_path, src, dst) > 0;


static func prepare_lesson_sheet_validation(
	lesson_id: String,
	course_path: String,
	src: String,
	dst: String
) -> bool:
	var curriculum: Dictionary = CurriculumLib.load_curriculum(src, dst);
	var lesson: Dictionary = CurriculumLib.find_lesson(curriculum, lesson_id);
	if lesson.is_empty():
		return false;
	var sheet_path: String = ExerciseLib._lesson_sheet_path(lesson);
	if sheet_path.is_empty():
		return false;
	var total: int = ExerciseLib._sheet_element_count(sheet_path, src, dst);
	if total <= 0:
		return false;
	#
	if Global.lesson_validation_active:
		ExerciseLib.restore_lesson_sheet_validation();
	#
	ExerciseLib._validation_backup = {
		"selected_fiches": Global.quiz_selected_fiches.duplicate(),
		"sens": Global.quiz_sens,
		"quiz_type": Global.quiz_type,
		"tot_questions": Global.quiz_tot_questions,
		"allow_repetitions": Global.current_quiz_allow_repetitions,
	};
	#
	var selected: Array[String] = [sheet_path];
	Global.lesson_validation_active = true;
	Global.lesson_validation_lesson_id = str(lesson.get("id", ""));
	Global.lesson_validation_sheet_path = sheet_path;
	Global.lesson_validation_course_path = course_path;
	Global.lesson_validation_title = str(lesson.get("title", ""));
	Global.quiz_selected_fiches = selected;
	Global.quiz_sens = Global.QUIZ_SENS_SRC_DST;
	Global.quiz_type = Global.QUIZ_TYPE_INPUT;
	Global.quiz_tot_questions = total;
	Global.current_quiz_allow_repetitions = false;
	return true;


static func restore_lesson_sheet_validation() -> void:
	if not ExerciseLib._validation_backup.is_empty():
		var backup: Dictionary = ExerciseLib._validation_backup;
		Global.quiz_selected_fiches.clear();
		var raw_selected: Variant = backup.get("selected_fiches", []);
		if typeof(raw_selected) == TYPE_ARRAY:
			Global.quiz_selected_fiches.assign(raw_selected);
		Global.quiz_sens = int(backup.get("sens", Global.quiz_sens));
		Global.quiz_type = int(backup.get("quiz_type", Global.quiz_type));
		Global.quiz_tot_questions = int(
			backup.get("tot_questions", Global.quiz_tot_questions)
		);
		Global.current_quiz_allow_repetitions = bool(
			backup.get("allow_repetitions", Global.current_quiz_allow_repetitions)
		);
	#
	ExerciseLib._validation_backup = {};
	Global.lesson_validation_active = false;
	Global.lesson_validation_lesson_id = "";
	Global.lesson_validation_sheet_path = "";
	Global.lesson_validation_course_path = "";
	Global.lesson_validation_title = "";


static func finish_lesson_sheet_validation() -> String:
	var course_path: String = Global.lesson_validation_course_path;
	ExerciseLib.restore_lesson_sheet_validation();
	return course_path;


static func _lesson_sheet_path(lesson: Dictionary) -> String:
	var sheet_path: String = CurriculumLib.get_lesson_sheet_path(lesson);
	if sheet_path.is_empty() or not FileAccess.file_exists(
		FicheLib.resolve_fiche_path(sheet_path)
	):
		return "";
	return sheet_path;


static func _sheet_element_count(sheet_path: String, src: String, dst: String) -> int:
	if not FicheLib.charge_fiche(sheet_path):
		return 0;
	var elements: Dictionary = FicheLib.get_fiche_elements(sheet_path);
	var count: int = 0;
	for raw_element in elements.values():
		if typeof(raw_element) != TYPE_DICTIONARY:
			continue;
		var element: Dictionary = raw_element;
		var src_words: Variant = element.get(src, []);
		var dst_words: Variant = element.get(dst, []);
		if (
			typeof(src_words) == TYPE_ARRAY
			and typeof(dst_words) == TYPE_ARRAY
			and not (src_words as Array).is_empty()
			and not (dst_words as Array).is_empty()
		):
			count += 1;
	return count;
