class_name IntroCamera
extends Path2D

@export var fly_time: float = 3.5
var player: Player

@onready var path_follow: PathFollow2D = $PathFollow2D


func start_flyby() -> void:
	if not is_instance_valid(player) or curve == null or curve.get_baked_length() <= 0.0:
		return
	player.set_movement_enabled(false)
	path_follow.progress_ratio = 0.0
	var game_camera: GameCamera = get_node("../Camera") as GameCamera
	game_camera.enabled = false
	GameCamera.lock_to_node(path_follow, 100.0)
	game_camera.force_update_scroll()
	GameCamera.lock_to_node(path_follow, 100.0)
	var tween: Tween = create_tween()
	tween.tween_property(path_follow, "progress_ratio", 1.0, fly_time)
	await tween.finished
	GameCamera.unlock_node(3.0)
	game_camera.enabled = true
	game_camera.force_update_scroll()
	if is_instance_valid(player):
		player.set_movement_enabled(true)
