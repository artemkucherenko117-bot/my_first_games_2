extends Node

func test_coin_scene_has_pickup_animation() -> void:
	var coin_scene: PackedScene = load("res://scenes/objects/coin.tscn") as PackedScene
	assert(coin_scene != null)
	var coin: Coin = coin_scene.instantiate() as Coin
	assert(coin != null)
	var sprite: AnimatedSprite2D = coin.get_node("AnimatedSprite2D") as AnimatedSprite2D
	assert(sprite.sprite_frames.has_animation(&"pickup"))
	coin.free()

func test_chest_scene_has_open_animation() -> void:
	var chest_scene: PackedScene = load("res://scenes/objects/chest.tscn") as PackedScene
	assert(chest_scene != null)
	var chest: Chest = chest_scene.instantiate() as Chest
	assert(chest != null)
	var sprite: AnimatedSprite2D = chest.get_node("AnimatedSprite2D") as AnimatedSprite2D
	assert(sprite.sprite_frames.has_animation(&"open"))
	chest.free()

func test_door_blocker_starts_enabled() -> void:
	var door_scene: PackedScene = load("res://scenes/objects/door.tscn") as PackedScene
	assert(door_scene != null)
	var door: InteractiveDoor = door_scene.instantiate() as InteractiveDoor
	assert(door != null)
	var blocker: CollisionShape2D = door.get_node("ClosedBlocker/CollisionShape2D") as CollisionShape2D
	assert(not blocker.disabled)
	door.free()

func test_world_contains_required_interactives() -> void:
	var world_scene: PackedScene = load("res://scenes/world.tscn") as PackedScene
	assert(world_scene != null)
	var world: World = world_scene.instantiate() as World
	assert(world != null)
	assert(world.get_node_or_null("CoinStart") is Coin)
	assert(world.get_node_or_null("HiddenChest") is Chest)
	assert(world.get_node_or_null("House/Door") is InteractiveDoor)
	assert(world.get_node_or_null("AcidPoolPit") is AcidPool)
	assert(world.get_node_or_null("DamageZoneStart") is DamageZone)
	assert(world.get_node_or_null("DamageZoneBridge") is DamageZone)
	assert(world.get_node_or_null("DamageZoneRight") is DamageZone)
	assert(world.get_node_or_null("Player/WalletComponent") is WalletComponent)
	assert(world.get_node_or_null("Player/HealthComponent") is HealthComponent)
	assert(world.get_node_or_null("HUD/MarginContainer/TopBar/HealthBox/HealthBar") is HealthBar)
	assert(world.get_node_or_null("HUD/MarginContainer/TopBar/CoinBox/CoinLabel") is CoinLabel)
	assert(world.coins == 0)
	world.free()

func test_world_camera_and_parallax_configuration() -> void:
	var world_scene: PackedScene = load("res://scenes/world.tscn") as PackedScene
	var world: World = world_scene.instantiate() as World
	add_child(world)
	await get_tree().process_frame
	var camera: GameCamera = world.get_node("Camera") as GameCamera
	assert(camera.follow_target == world.get_node("Player"))
	assert(camera.process_callback == Camera2D.CAMERA2D_PROCESS_PHYSICS)
	assert(camera.position_smoothing_enabled)
	var scales: Array[float] = []
	for layer_name: String in ["StarsLayer", "CloudsLayer", "FarMountainsLayer", "NearHillsLayer"]:
		var layer: Parallax2D = world.get_node("Parallax/" + layer_name) as Parallax2D
		var sprite: Sprite2D = layer.get_child(0) as Sprite2D
		assert(sprite.texture != null)
		assert(not sprite.centered)
		assert(is_equal_approx(layer.repeat_size.x, sprite.texture.get_size().x))
		scales.append(layer.scroll_scale.x)
	assert(scales[0] < scales[1] and scales[1] < scales[2] and scales[2] < scales[3])
	assert((world.get_node("Parallax/CloudsLayer") as Parallax2D).autoscroll.x > 0.0)
	world.queue_free()
	await get_tree().process_frame

func test_coin_collection_increments_ui_counter() -> void:
	var world_scene: PackedScene = load("res://scenes/world.tscn") as PackedScene
	var world: World = world_scene.instantiate() as World
	add_child(world)
	await get_tree().process_frame
	var coin: Coin = world.get_node("CoinStart") as Coin
	assert(world.coins == 0)
	assert((world.get_node("HUD/MarginContainer/TopBar/CoinBox/CoinLabel") as CoinLabel).text == "0")
	world._on_coin_collected()
	assert(world.coins == 1)
	assert((world.get_node("HUD/MarginContainer/TopBar/CoinBox/CoinLabel") as CoinLabel).text == "1")
	world._on_coin_collected()
	assert(world.coins == 2)
	assert((world.get_node("HUD/MarginContainer/TopBar/CoinBox/CoinLabel") as CoinLabel).text == "2")
	world.queue_free()
	await get_tree().process_frame
