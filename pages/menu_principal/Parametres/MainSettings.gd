extends Control


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_bt_retour_pressed():
	
	# Don't save and go back directly to the main menu
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");


func _on_bt_save_pressed():
	
	# TODO: Save
	
	# Then go back to main menu
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");
