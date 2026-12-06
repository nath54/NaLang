extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	Tracking.flush();
	%Label_Score.text = tr("Score: %1.1f / %d") % [Global.quiz_score, Global.quiz_nb_answers];
	#
	var ratio: float = 0.0;
	if Global.quiz_nb_answers > 0:
		ratio = Global.quiz_score / float(Global.quiz_nb_answers);
	#
	if ratio >= 1.0:
		%Label_Commentaire.text = tr("Perfect score, well done!");
	elif Global.quiz_nb_answers == 0:
		%Label_Commentaire.text = tr("No question was answered.");
	elif ratio >= 0.8:
		%Label_Commentaire.text = tr("Almost perfect, just a little more effort!");
	elif ratio >= 0.6:
		%Label_Commentaire.text = tr("Good score, keep it up!");
	elif ratio >= 0.5:
		%Label_Commentaire.text = tr("More than half, keep going!");
	elif ratio >= 0.3:
		%Label_Commentaire.text = tr("Bad score, you need to practice!");
	else:
		%Label_Commentaire.text = tr("Very bad score, you need to start practicing!");
	if Global.ui_locale != "fr":
		%HintLabel.text = tr("Practice again to improve your mastery; perfect answers earn a bonus in course exercises.");

#
func _on_bt_quit_quiz_pressed():
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");

#
func _on_bt_redo_quiz_pressed():
	if Global.quiz_type == Global.QUIZ_TYPE_CARTES:
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_cartes.tscn");
	elif Global.quiz_type == Global.QUIZ_TYPE_INPUT:
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_ecrire.tscn");
