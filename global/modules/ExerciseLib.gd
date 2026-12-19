class_name ExerciseLib
extends RefCounted

# Exercise session loading, scoring and answer formatting.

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
			if candidate > score:
				score = candidate;
	elif typeof(answers) == TYPE_STRING:
		score = 1.0 - TextLib.normalized_levenshtein_distance(
			normalized_input,
			TextLib.traite_txt(str(answers))
		);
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
