extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Tracking.flush();
	%Label_Score.text = tr("Score: %1.1f / %d") % [Global.quiz_score, Global.quiz_nb_answers];
	%Label_Commentaire.text = tr(Lib.get_quiz_result_comment_key());
	%HintLabel.text = tr(
		"Practice again to improve your mastery; perfect answers earn a bonus in course exercises."
	);
	%Bt_redo_Quiz.grab_focus();


func _on_bt_quit_quiz_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");


func _on_bt_redo_quiz_pressed() -> void:
	if Global.quiz_type == Global.QUIZ_TYPE_CARTES:
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_cartes.tscn");
	elif Global.quiz_type == Global.QUIZ_TYPE_INPUT:
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_ecrire.tscn");


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled();
		_on_bt_quit_quiz_pressed();
