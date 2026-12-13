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

func is_dictionary_sheet_path(path: String) -> bool:
	return DictionarySheetLib.is_dictionary_sheet_path(path);

func get_dictionary_sheet_paths() -> Array[String]:
	return DictionarySheetLib.get_sheet_paths();

func get_dictionary_sheet_label(path: String) -> String:
	return DictionarySheetLib.get_sheet_label(path);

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
