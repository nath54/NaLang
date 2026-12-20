extends Node

# Compatibility facade for the existing Lib.* API.
# The implementation lives in domain modules under global/modules/.

# ---------------------------------------------------------------------------
# Files
# ---------------------------------------------------------------------------

func list_files_in_directory(path: String) -> Array[String]:
	return FileLib.list_files_in_directory(path);

func load_text_file(path: String) -> String:
	return FileLib.load_text_file(path);

func load_file(path: String) -> Dictionary:
	return FileLib.load_file(path);

func save_json_file(path: String, data: Dictionary) -> int:
	return FileLib.save_json_file(path, data);

# ---------------------------------------------------------------------------
# Fiches
# ---------------------------------------------------------------------------

func charge_fiche(path: String) -> bool:
	return FicheLib.charge_fiche(path);

func get_fiches() -> Array[String]:
	return FicheLib.get_fiches();

func get_fiches_availables_for_theses_langs() -> Array[String]:
	return FicheLib.get_fiches_availables_for_theses_langs();

func get_quiz_source_label(path: String) -> String:
	return FicheLib.get_quiz_source_label(path);

func get_fiche_nom(fiche_path: String) -> String:
	return FicheLib.get_fiche_nom(fiche_path);

func get_fiche_langs(fiche_path: String) -> Array[String]:
	return FicheLib.get_fiche_langs(fiche_path);

func get_fiche_elements(fiche_path: String) -> Dictionary:
	return FicheLib.get_fiche_elements(fiche_path);

func get_fiche_id(fiche_path: String) -> String:
	return FicheLib.get_fiche_id(fiche_path);

func is_custom_fiche(path: String) -> bool:
	return FicheLib.is_custom_fiche(path);

func forget_fiche(path: String) -> void:
	FicheLib.forget_fiche(path);

func generate_uuid() -> String:
	return FicheLib.generate_uuid();

func make_sheet_id(title: String) -> String:
	return FicheLib.make_sheet_id(title);

func delete_custom_fiche(path: String) -> bool:
	return FicheLib.delete_custom_fiche(path);

func get_element_key(fiche_id: String, element_id: String) -> String:
	return FicheLib.get_element_key(fiche_id, element_id);

func build_sheet_data(
	title: String,
	raw_elements: Dictionary,
	original_langs: Array[String],
	original_names: Dictionary,
	editing_path: String,
	editing_sheet_id: String,
	title_lang: String,
	col_lang_src: String,
	col_lang_dst: String
) -> Dictionary:
	return FicheLib.build_sheet_data(
		title,
		raw_elements,
		original_langs,
		original_names,
		editing_path,
		editing_sheet_id,
		title_lang,
		col_lang_src,
		col_lang_dst
	);

# ---------------------------------------------------------------------------
# Discussions
# ---------------------------------------------------------------------------

func is_discussion_path(path: String) -> bool:
	return DiscussionLib.is_discussion_path(path);

func charge_discussion(path: String) -> bool:
	return DiscussionLib.charge_discussion(path);

func get_discussions() -> Array[String]:
	return DiscussionLib.get_discussions();

func get_discussions_availables_for_theses_langs() -> Array[String]:
	return DiscussionLib.get_discussions_availables_for_theses_langs();

func get_discussion_nom(path: String, lang: String = "") -> String:
	return DiscussionLib.get_discussion_nom(path, lang);

func get_discussion_langs(path: String) -> Array[String]:
	return DiscussionLib.get_discussion_langs(path);

func get_discussion_discussions(path: String, lang: String) -> Array:
	return DiscussionLib.get_discussion_discussions(path, lang);

# ---------------------------------------------------------------------------
# Mastery
# ---------------------------------------------------------------------------

func get_element_importance(element: Dictionary, lang: String) -> float:
	return MasteryLib.get_element_importance(element, lang);

func get_sheet_mastery(fiche_path: String, src: String, dst: String) -> Dictionary:
	return MasteryLib.get_sheet_mastery(fiche_path, src, dst);

func get_course_mastery(course_path: String, src: String, dst: String) -> Dictionary:
	return MasteryLib.get_course_mastery(course_path, src, dst);

func get_directory_mastery(dir_path: String, src: String, dst: String) -> Dictionary:
	return MasteryLib.get_directory_mastery(dir_path, src, dst);

func get_green_threshold() -> float:
	return MasteryLib.get_green_threshold();

func get_orange_threshold() -> float:
	return MasteryLib.get_orange_threshold();

func is_mastered(score: float, has_data: bool) -> bool:
	return MasteryLib.is_mastered(score, has_data);

func get_curriculum_lesson_mastery(
	lesson: Dictionary,
	src: String,
	dst: String
) -> Dictionary:
	return MasteryLib.get_curriculum_lesson_mastery(lesson, src, dst);

func get_lesson_exercise_mastery(
	lesson: Dictionary,
	src: String,
	dst: String
) -> Dictionary:
	return MasteryLib.get_lesson_exercise_mastery(lesson, src, dst);

# ---------------------------------------------------------------------------
# Curriculum and exercises
# ---------------------------------------------------------------------------

func load_curriculum(src: String, dst: String) -> Dictionary:
	return CurriculumLib.load_curriculum(src, dst);

func get_curriculum_lessons(curriculum: Dictionary) -> Array[Dictionary]:
	return CurriculumLib.get_curriculum_lessons(curriculum);

func find_lesson(curriculum: Dictionary, lesson_id: String) -> Dictionary:
	return CurriculumLib.find_lesson(curriculum, lesson_id);

func find_lesson_by_course(
	curriculum: Dictionary,
	course_path: String,
	src: String,
	dst: String
) -> Dictionary:
	return CurriculumLib.find_lesson_by_course(curriculum, course_path, src, dst);

func get_next_lesson(curriculum: Dictionary, lesson_id: String) -> Dictionary:
	return CurriculumLib.get_next_lesson(curriculum, lesson_id);

func load_exercise_data(lesson: Dictionary, src: String, dst: String) -> Dictionary:
	return CurriculumLib.load_exercise_data(lesson, src, dst);

func load_exercises(
	lesson_id: String,
	src: String,
	dst: String
) -> Array[Dictionary]:
	return ExerciseLib.load_exercises(lesson_id, src, dst);

func shuffle_exercises(exercises: Array[Dictionary]) -> void:
	ExerciseLib.shuffle_exercises(exercises);

func shuffled_indices(size: int) -> Array[int]:
	return ExerciseLib.shuffled_indices(size);

func score_exercise_mcq(exercise: Dictionary, index: int) -> float:
	return ExerciseLib.score_mcq(exercise, index);

func score_exercise_text(exercise: Dictionary, user_input: String) -> float:
	return ExerciseLib.score_text(exercise, user_input);

func get_exercise_correct_answer(exercise: Dictionary) -> String:
	return ExerciseLib.correct_answer_text(exercise);

func average_exercise_score(scores: Array[float]) -> float:
	return ExerciseLib.average_score(scores);

func record_exercise_answer(
	lesson_id: String,
	subtopic_id: String,
	exercise_id: String,
	src: String,
	dst: String,
	score: float,
	elapsed_ms: int
) -> void:
	ExerciseLib.record_answer(
		lesson_id,
		subtopic_id,
		exercise_id,
		src,
		dst,
		score,
		elapsed_ms
	);

func has_lesson_sheet_validation(
	lesson_id: String,
	src: String,
	dst: String
) -> bool:
	return ExerciseLib.has_lesson_sheet_validation(lesson_id, src, dst);

func prepare_lesson_sheet_validation(
	lesson_id: String,
	course_path: String,
	src: String,
	dst: String
) -> bool:
	return ExerciseLib.prepare_lesson_sheet_validation(
		lesson_id,
		course_path,
		src,
		dst
	);

func restore_lesson_sheet_validation() -> void:
	ExerciseLib.restore_lesson_sheet_validation();

func finish_lesson_sheet_validation() -> String:
	return ExerciseLib.finish_lesson_sheet_validation();

# ---------------------------------------------------------------------------
# Quiz
# ---------------------------------------------------------------------------

func get_current_quiz_pair() -> Array[String]:
	return QuizLib.get_current_quiz_pair();

func record_current_quiz_answer(score_value: float, quiz_type: String) -> void:
	QuizLib.record_current_quiz_answer(score_value, quiz_type);

func get_quiz_weight(element_key: String) -> float:
	return QuizLib.get_quiz_weight(element_key);

func select_quiz_next_question() -> String:
	return QuizLib.select_quiz_next_question();

func init_quiz_variables() -> void:
	QuizLib.init_quiz_variables();

func roll_question_direction() -> int:
	return QuizLib.roll_question_direction();

func start_quiz_turn() -> bool:
	return QuizLib.start_quiz_turn();

func submit_quiz_answer(score_value: float, quiz_type: String) -> void:
	QuizLib.submit_quiz_answer(score_value, quiz_type);

func get_quiz_result_ratio() -> float:
	return QuizLib.get_quiz_result_ratio();

func get_quiz_result_comment_key() -> String:
	return QuizLib.get_quiz_result_comment_key();

func score_input_answer(user_input: String, element: Dictionary, ask_src: bool) -> float:
	return QuizLib.score_input_answer(user_input, element, ask_src);

func sanitize_selected_fiches(paths: Array, src: String, dst: String) -> Array[String]:
	return QuizLib.sanitize_selected_fiches(paths, src, dst);

func get_status_snapshot() -> Dictionary:
	return QuizLib.get_status_snapshot();

func format_quiz_status(snapshot: Dictionary) -> String:
	return QuizLib.format_quiz_status(snapshot);

func find_confused_element(
	user_input: String,
	current_element_key: String,
	ask_src: bool,
	answer_score: float
) -> Dictionary:
	return QuizLib.find_confused_element(
		user_input,
		current_element_key,
		ask_src,
		answer_score
	);

func record_confusion_penalty(confusion: Dictionary, quiz_type: String) -> void:
	QuizLib.record_confusion_penalty(confusion, quiz_type);

# ---------------------------------------------------------------------------
# Statistics
# ---------------------------------------------------------------------------

func default_stats_filters() -> Dictionary:
	return StatsLib.default_filters();

func load_history_records() -> Array[Dictionary]:
	return StatsLib.load_history_records();

func load_tracking_states() -> Dictionary:
	return StatsLib.load_tracking_states();

func filter_history_records(
	records: Array,
	src: String,
	dst: String,
	filters: Dictionary = {},
	now_ts: int = -1
) -> Array[Dictionary]:
	return StatsLib.filter_records(records, src, dst, filters, now_ts);

func aggregate_stats_records(
	records: Array,
	src: String,
	dst: String,
	context: Dictionary = {}
) -> Dictionary:
	return StatsLib.aggregate_records(records, src, dst, context);

func build_stats(
	src: String,
	dst: String,
	filters: Dictionary = {},
	context: Dictionary = {}
) -> Dictionary:
	return StatsLib.build_stats(src, dst, filters, context);

func build_lesson_stats(
	src: String,
	dst: String,
	filters: Dictionary = {}
) -> Dictionary:
	return StatsLib.build_lesson_stats(src, dst, filters);

func build_progression_curve(
	records: Array,
	src: String = "",
	dst: String = ""
) -> Array[Dictionary]:
	return StatsLib.build_progression_curve(records, src, dst);

func count_available_words(src: String, dst: String) -> int:
	return StatsLib.count_available_words(src, dst);

func count_custom_sheets() -> int:
	return StatsLib.count_custom_sheets();

func resolve_stat_word_label(
	sheet_id: String,
	element_id: String,
	src: String,
	dst: String
) -> String:
	return StatsLib.resolve_word_label(sheet_id, element_id, src, dst);

func build_lesson_progression(
	lesson: Dictionary,
	src: String,
	dst: String
) -> Dictionary:
	return ProgressionLib.build_lesson_progression(lesson, src, dst);

func build_sheet_progression(
	fiche_path: String,
	src: String,
	dst: String
) -> Dictionary:
	return ProgressionLib.build_sheet_progression(fiche_path, src, dst);

func build_word_progression(
	fiche_path: String,
	element_id: String,
	src: String,
	dst: String
) -> Dictionary:
	return ProgressionLib.build_word_progression(
		fiche_path,
		element_id,
		src,
		dst
	);

# ---------------------------------------------------------------------------
# Text
# ---------------------------------------------------------------------------

func levenshtein_distance(str1: String, str2: String) -> int:
	return TextLib.levenshtein_distance(str1, str2);

func normalized_levenshtein_distance(str1: String, str2: String) -> float:
	return TextLib.normalized_levenshtein_distance(str1, str2);

func strip_parentheses(str: String) -> String:
	return TextLib.strip_parentheses(str);

func traite_txt(str: String) -> String:
	return TextLib.traite_txt(str);

func make_search_key(text: String) -> String:
	return TextLib.make_search_key(text);
