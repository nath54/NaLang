extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	Tracking.flush();
	%Label_Score.text = tr("Score : %1.1f / %d") % [Global.quiz_score, Global.quiz_nb_answers];
	#
	var ratio: float = 0.0;
	if Global.quiz_nb_answers > 0:
		ratio = Global.quiz_score / float(Global.quiz_nb_answers);
	#
	if ratio >= 1.0:
		%Label_Commentaire.text = tr("Score parfait, Bravo !");
	elif Global.quiz_nb_answers == 0:
		%Label_Commentaire.text = tr("Aucune question n'a été répondue.");
	elif ratio >= 0.8:
		%Label_Commentaire.text = tr("Presque à la perfection, encore un tout petit effort !");
	elif ratio >= 0.6:
		%Label_Commentaire.text = tr("Un bon score, on continue comme ça !");
	elif ratio >= 0.5:
		%Label_Commentaire.text = tr("Plus de la moitié, allez, courage !");
	elif ratio >= 0.3:
		%Label_Commentaire.text = tr("Mauvais score, il faut travailler !");
	else:
		%Label_Commentaire.text = tr("Très mauvais score, il faut commencer à travailler !");
	#
	var parent: VBoxContainer = %Label_Commentaire.get_parent();
	var hint: Label = Lib.make_hint_label(tr("Practice again to improve your mastery; perfect answers earn a bonus in course exercises."));
	parent.add_child(hint);
	parent.move_child(hint, %Label_Commentaire.get_index() + 1);

#
func _on_bt_quit_quiz_pressed():
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");

#
func _on_bt_redo_quiz_pressed():
	if Global.quiz_type == Global.QUIZ_TYPE_CARTES:
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_cartes.tscn");
	elif Global.quiz_type == Global.QUIZ_TYPE_INPUT:
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_ecrire.tscn");
