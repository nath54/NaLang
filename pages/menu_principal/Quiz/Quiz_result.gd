extends Control

const AssessmentLibScript = preload("res://global/modules/AssessmentLib.gd");
const LessonPlanLibScript = preload("res://global/modules/LessonPlanLib.gd");

@onready var _title_label: Label = %Titre;
@onready var _review_button: Button = %Bt_review_sheet;
@onready var _level_change_label: Label = %LevelChangeLabel;
@onready var _lesson_suggestion_label: Label = %LessonSuggestionLabel;
@onready var _lesson_suggestion_button: Button = %Bt_lesson_suggestion;

var _assessment_result: Dictionary = {};
var _suggested_course_path: String = "";


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Tracking.flush();
	%Label_Score.text = tr("Score: %1.1f / %d") % [Global.quiz_score, Global.quiz_nb_answers];
	%Label_Commentaire.text = tr(Lib.get_quiz_result_comment_key());
	var score_before: float = AssessmentLibScript.get_user_score(
		Global.current_lang_src,
		Global.current_lang_dst
	);
	var source_name: String = "quiz";
	if Global.quiz_is_level_assessment:
		source_name = "assessment";
	elif Global.lesson_validation_active:
		source_name = "lesson_validation";
	if Global.quiz_is_level_assessment:
		_title_label.text = tr("Level assessment results");
		%AssessmentResultLabel.visible = true;
		var result: Dictionary = AssessmentLibScript.analyze_score_level();
		_assessment_result = result;
		if bool(result.get("ok", false)):
			var level_text: String = AssessmentLibScript.format_score(float(result.get("score", 0.0)));
			%AssessmentResultLabel.text = tr("Estimated level: %s") % level_text;
			%HintLabel.text = tr(
				"Your estimated level is %s. Words and lessons below this level are now marked as mastered."
			) % level_text;
		else:
			%AssessmentResultLabel.text = tr("Assessment incomplete");
			%HintLabel.text = tr(
				"Level assessment: answer the questions to estimate your level."
			);
		%Bt_quit_Quiz.text = tr("Back to menu");
		%Bt_redo_Quiz.text = tr("Retake assessment");
	elif Global.lesson_validation_active:
		_title_label.text = tr("Lesson sheet validation");
		_update_lesson_validation_hint();
		%Bt_quit_Quiz.text = tr("Back to lesson");
		%Bt_redo_Quiz.text = tr("Restart validation");
	else:
		%HintLabel.text = tr(
			"Practice again to improve your mastery; perfect answers earn a bonus in course exercises."
		);
	if not Global.quiz_is_level_assessment:
		AssessmentLibScript.update_user_score_from_quiz(
			Global.current_quiz_done_elements,
			Global.quiz_all_elements,
			Global.current_lang_src,
			Global.current_lang_dst,
			source_name,
			Global.quiz_prior_knowledge
		);
	_log_level_progress(score_before);
	_refresh_lesson_suggestion();
	_configure_review_button();
	if Global.lesson_validation_active:
		%Bt_quit_Quiz.grab_focus();
	elif %Bt_redo_Quiz.visible:
		%Bt_redo_Quiz.grab_focus();
	elif _lesson_suggestion_button.visible:
		_lesson_suggestion_button.grab_focus();
	else:
		%Bt_quit_Quiz.grab_focus();


func _update_lesson_validation_hint() -> void:
	var src: String = Global.current_lang_src;
	var dst: String = Global.current_lang_dst;
	var curriculum: Dictionary = Lib.load_curriculum(src, dst);
	var lesson: Dictionary = Lib.find_lesson(curriculum, Global.lesson_validation_lesson_id);
	if lesson.is_empty():
		%HintLabel.text = tr(
			"Validated words now count in your mastered vocabulary statistics."
		);
		return;
	var mastery: Dictionary = Lib.get_curriculum_lesson_mastery(lesson, src, dst);
	if (
		bool(mastery.get("assessment_granted", false))
		or Lib.is_mastered(
			float(mastery.get("score", 0.0)),
			bool(mastery.get("has_data", false))
		)
	):
		%HintLabel.text = tr(
			"Validated words now count in your mastered vocabulary statistics."
		);
		return;
	var exercise_mastery: Variant = mastery.get("exercise_mastery", {});
	if typeof(exercise_mastery) != TYPE_DICTIONARY:
		exercise_mastery = Lib.get_lesson_exercise_mastery(lesson, src, dst);
	var sheet_mastery: Variant = mastery.get("sheet_mastery", {});
	if typeof(sheet_mastery) != TYPE_DICTIONARY:
		sheet_mastery = {};
	var need_exercises: bool = (
		bool(mastery.get("has_exercises", false))
		and not Lib.is_mastered(
			float((exercise_mastery as Dictionary).get("score", 0.0)),
			bool((exercise_mastery as Dictionary).get("has_data", false))
		)
	);
	var need_quiz: bool = (
		bool(mastery.get("has_sheet", false))
		and not Lib.is_mastered(
			float((sheet_mastery as Dictionary).get("score", 0.0)),
			bool((sheet_mastery as Dictionary).get("has_data", false))
		)
	);
	if need_exercises and not need_quiz:
		%HintLabel.text = tr(
			"Validated words now count in your mastered vocabulary statistics. "
			+ "Complete the lesson exercises to master this lesson."
		);
	elif need_quiz and not need_exercises:
		%HintLabel.text = tr(
			"Validated words now count in your mastered vocabulary statistics. "
			+ "Improve the lesson quiz score to master this lesson."
		);
	elif need_exercises and need_quiz:
		%HintLabel.text = tr(
			"Validated words now count in your mastered vocabulary statistics. "
			+ "Complete the exercises and improve the lesson quiz to master this lesson."
		);
	else:
		%HintLabel.text = tr(
			"Validated words now count in your mastered vocabulary statistics."
		);


func _log_level_progress(previous_score: float) -> void:
	var source: String = "quiz";
	var details: Dictionary = {};
	if Global.quiz_is_level_assessment:
		source = "assessment";
		details = _assessment_result;
	elif Global.lesson_validation_active:
		source = "lesson_validation";
	var entry: Dictionary = AssessmentLibScript.log_level_snapshot(
		source,
		previous_score,
		details
	);
	var current_score: float = float(entry.get("score", -1.0));
	if current_score < 0.0:
		_level_change_label.text = tr("Difficulty level: unknown");
		return;
	var current_text: String = AssessmentLibScript.format_score(current_score);
	if previous_score < 0.0:
		_level_change_label.text = tr("Difficulty level: %s (new assessment)") % current_text;
		return;
	var delta: float = current_score - previous_score;
	if absf(delta) < 0.05:
		_level_change_label.text = tr("Difficulty level: %s (unchanged)") % current_text;
		return;
	var delta_text: String = ("+%.1f" % delta) if delta > 0.0 else ("%.1f" % delta);
	_level_change_label.text = tr("Difficulty level: %s → %s (%s)") % [
		AssessmentLibScript.format_score(previous_score),
		current_text,
		delta_text,
	];


func _refresh_lesson_suggestion() -> void:
	var src: String = Global.current_lang_src;
	var dst: String = Global.current_lang_dst;
	var progress: Dictionary = LessonPlanLibScript.evaluate_progression(src, dst);
	var suggestion: Dictionary = {};
	var capped: bool = bool(progress.get("capped", false));
	_lesson_suggestion_label.visible = false;
	_lesson_suggestion_button.visible = false;
	_lesson_suggestion_button.text = tr("Go to lesson");
	_suggested_course_path = "";
	%Bt_redo_Quiz.disabled = false;
	if Global.lesson_validation_active:
		%Bt_redo_Quiz.visible = false;
		if capped:
			_lesson_suggestion_label.text = tr(
				"Progression score capped by lesson: %s (difficulty %d). "
				+ "Your displayed progression score will not increase further, "
				+ "but you can keep practicing."
			) % [
				str(progress.get("cap_lesson_title", "")),
				int(progress.get("cap_difficulty", 0)),
			];
			_lesson_suggestion_label.visible = true;
			var cap_path: String = str(progress.get("cap_course_path", ""));
			if (
				not cap_path.is_empty()
				and cap_path != Global.lesson_validation_course_path
			):
				_suggested_course_path = cap_path;
				_lesson_suggestion_button.text = tr("Go to blocking lesson");
				_lesson_suggestion_button.visible = true;
		return;
	if capped:
		_lesson_suggestion_label.text = tr(
			"Progression score capped by lesson: %s (difficulty %d). "
			+ "Your displayed progression score will not increase further, "
			+ "but you can keep practicing."
		) % [
			str(progress.get("cap_lesson_title", "")),
			int(progress.get("cap_difficulty", 0)),
		];
		suggestion = LessonPlanLibScript.get_lesson_suggestion(
			src,
			dst,
			LessonPlanLibScript.SUGGESTION_MAX_DISTANCE,
			progress
		);
		%Bt_redo_Quiz.visible = true;
	else:
		%Bt_redo_Quiz.visible = true;
		suggestion = LessonPlanLibScript.get_lesson_suggestion(
			src,
			dst,
			LessonPlanLibScript.SUGGESTION_MAX_DISTANCE,
			progress
		);
		if suggestion.is_empty():
			return;
		_lesson_suggestion_label.text = tr(
			"Suggested next lesson: %s (difficulty %d)"
		) % [
			str(suggestion.get("title", "")),
			int(suggestion.get("difficulty", 0)),
		];
	_lesson_suggestion_label.visible = true;
	_suggested_course_path = str(suggestion.get("course_path", ""));
	_lesson_suggestion_button.visible = not _suggested_course_path.is_empty();

func _on_bt_lesson_suggestion_pressed() -> void:
	if _suggested_course_path.is_empty():
		return;
	if Global.quiz_is_level_assessment:
		AssessmentLibScript.finish_assessment_session();
	elif Global.lesson_validation_active:
		Lib.finish_lesson_sheet_validation();
	Global.course_return_path = _suggested_course_path;
	get_tree().change_scene_to_file(
		"res://pages/menu_principal/NotionsImportantes/Cours.tscn"
	);


func _configure_review_button() -> void:
	_review_button.visible = false;
	_review_button.text = tr("Review sheet");
	var sheet_path: String = _review_sheet_path();
	_review_button.visible = not sheet_path.is_empty();


func _review_sheet_path() -> String:
	if Global.lesson_validation_active:
		if Global.lesson_validation_sheet_path.is_empty():
			return "";
		if not FileAccess.file_exists(FicheLib.resolve_fiche_path(Global.lesson_validation_sheet_path)):
			return "";
		return Global.lesson_validation_sheet_path;
	if Global.quiz_selected_fiches.size() != 1:
		return "";
	var sheet_path: String = Global.quiz_selected_fiches[0];
	if not FileAccess.file_exists(FicheLib.resolve_fiche_path(sheet_path)):
		return "";
	return sheet_path;


func _on_bt_review_sheet_pressed() -> void:
	var sheet_path: String = _review_sheet_path();
	if sheet_path.is_empty():
		return;
	Global.ouverture_fiche = sheet_path;
	Global.ouverture_fiche_readonly = true;
	Global.ouverture_fiche_page = -1;
	if Global.lesson_validation_active:
		var course_path: String = Lib.finish_lesson_sheet_validation();
		Global.course_return_path = course_path;
		Global.fiche_return_scene = (
			"res://pages/menu_principal/NotionsImportantes/Cours.tscn"
		);
	else:
		Global.fiche_return_scene = (
			"res://pages/menu_principal/Quiz/Quiz_result.tscn"
		);
	get_tree().change_scene_to_file(
		"res://pages/menu_principal/FichesCustom/Fiche.tscn"
	);


func _on_bt_quit_quiz_pressed() -> void:
	if Global.quiz_is_level_assessment:
		AssessmentLibScript.finish_assessment_session();
		get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");
		return;
	if Global.lesson_validation_active:
		var course_path: String = Lib.finish_lesson_sheet_validation();
		Global.course_return_path = course_path;
		get_tree().change_scene_to_file(
			"res://pages/menu_principal/NotionsImportantes/Cours.tscn"
		);
		return;
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");


func _on_bt_redo_quiz_pressed() -> void:
	if Global.quiz_is_level_assessment:
		if AssessmentLibScript.prepare_assessment(
			Global.current_lang_src,
			Global.current_lang_dst
		):
			get_tree().change_scene_to_file(
				"res://pages/menu_principal/Quiz/Quiz_ecrire.tscn"
			);
		return;
	if Global.lesson_validation_active:
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_ecrire.tscn");
	elif Global.quiz_type == Global.QUIZ_TYPE_CARTES:
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_cartes.tscn");
	elif Global.quiz_type == Global.QUIZ_TYPE_INPUT:
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_ecrire.tscn");


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled();
		_on_bt_quit_quiz_pressed();
