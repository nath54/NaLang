extends Control

@onready var _title_label: Label = %Titre;


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Tracking.flush();
	%Label_Score.text = tr("Score: %1.1f / %d") % [Global.quiz_score, Global.quiz_nb_answers];
	%Label_Commentaire.text = tr(Lib.get_quiz_result_comment_key());
	if Global.lesson_validation_active:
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
	%Bt_redo_Quiz.grab_focus();


func _on_bt_quit_quiz_pressed() -> void:
	if Global.lesson_validation_active:
		var course_path: String = Lib.finish_lesson_sheet_validation();
		Global.course_return_path = course_path;
		get_tree().change_scene_to_file(
			"res://pages/menu_principal/NotionsImportantes/Cours.tscn"
		);
		return;
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");


func _on_bt_redo_quiz_pressed() -> void:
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
