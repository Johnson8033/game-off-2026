class_name EndingScreen
extends Control

@export var title_label: Label
@export var result_label: Label
@export var restart_button: Button
@export var main_menu_button: Button


func _ready() -> void:
	restart_button.pressed.connect(_on_restart_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)


func configure(game_state: GameState) -> void:
	var good := game_state.count_good_shifts()
	var bad := game_state.count_bad_shifts()
	var unknown := game_state.shift_history.size() - good - bad

	if unknown > 0:
		title_label.text = "All Shifts Completed"
		title_label.add_theme_color_override("font_color", Color("#704B2B"))
	elif good > bad:
		title_label.text = "Successful Run!"
		title_label.add_theme_color_override("font_color", Color("#27755D"))
	elif good == bad:
		title_label.text = "Mixed Results"
		title_label.add_theme_color_override("font_color", Color("#A85A13"))
	else:
		title_label.text = "A Difficult Week"
		title_label.add_theme_color_override("font_color", Color("#B54D35"))

	result_label.text = (
		"All %d shifts completed.\n\nGood shifts: %d\nBad shifts: %d"
		% [game_state.shift_history.size(), good, bad]
	)

	if unknown > 0:
		result_label.text += "\nUnscored shifts: %d" % unknown


func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()


func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://scenes/main_menu.tscn"
	)
