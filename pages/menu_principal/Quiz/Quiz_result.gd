extends Control

const AssessmentLibScript = preload("res://global/modules/AssessmentLib.gd");

@onready var _title_label: Label = %Titre;
@onready var _review_button: Button = %Bt_review_sheet;
@onready var _level_change_label: Label = %LevelChangeLabel;

var _assessment_result: Dictionary = {};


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
		%HintLabel.text = tr(
			"Validated words now count in your mastered vocabulary statistics."
		);
		%Bt_quit_Quiz.text = tr("Back to course");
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
	_configure_review_button();
	%Bt_redo_Quiz.grab_focus();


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
