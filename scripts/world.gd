class_name World
extends Node2D

@onready var player: Player = $Player
@onready var coin_label: CoinLabel = $HUD/MarginContainer/TopBar/CoinBox/CoinLabel
@onready var game_camera: GameCamera = $Camera
@onready var intro_camera: IntroCamera = $IntroPath
@onready var camera_room: CameraRoom = $CameraRoom
@onready var hud_scene: CanvasLayer = $HUD
@onready var damage_zones: Array[Area2D] = [$DamageZoneStart, $DamageZoneBridge, $DamageZoneRight]

var coins: int = 0


func _ready() -> void:
	game_camera.follow_target = player
	intro_camera.player = player
	camera_room.camera_target = camera_room.get_node("CameraTarget") as Marker2D
	var health_bar: HealthBar = hud_scene.get_node("MarginContainer/TopBar/HealthBox/HealthBar") as HealthBar
	health_bar.bind_health_component(player.health)
	coin_label.bind_wallet(player.wallet)
	player.wallet.coins_changed.connect(_on_wallet_coins_changed)
	for damage_zone: Area2D in damage_zones:
		damage_zone.collision_layer = 0
		damage_zone.collision_mask = 2
		var zone_hitbox: Hitbox = damage_zone as Hitbox
		if is_instance_valid(zone_hitbox):
			zone_hitbox.knockback_force = 220.0
			zone_hitbox.knockback_upward = -150.0
	for dummy: TrainingDummy in get_tree().get_nodes_in_group("training_dummies"):
		dummy.contact_hitbox.collision_mask = 2
	intro_camera.curve = Curve2D.new()
	intro_camera.curve.add_point(Vector2(1800.0, 340.0))
	intro_camera.curve.add_point(Vector2(1024.0, 190.0))
	intro_camera.curve.add_point(player.global_position)
	intro_camera.start_flyby()
	_update_coin_label()


func _on_wallet_coins_changed(new_amount: int) -> void:
	coins = new_amount
	_update_coin_label()


func _on_coin_collected() -> void:
	if player.wallet.coins == coins:
		player.wallet.add_coins(1)
	else:
		_update_coin_label()


func _update_coin_label() -> void:
	coin_label.text = str(player.wallet.coins)
