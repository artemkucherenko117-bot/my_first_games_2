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
	assert(world.coins == 0)
	assert((world.get_node("UI/CoinCounter") as Label).text == "Coins: 0")
	world.free()

func test_coin_collection_increments_ui_counter() -> void:
	var world_scene: PackedScene = load("res://scenes/world.tscn") as PackedScene
	var world: World = world_scene.instantiate() as World
	add_child(world)
	await get_tree().process_frame
	var coin: Coin = world.get_node("CoinStart") as Coin
	assert(world.coins == 0)
	assert((world.get_node("UI/CoinCounter") as Label).text == "Coins: 0")
	coin.collected_coin.emit()
	assert(world.coins == 1)
	assert((world.get_node("UI/CoinCounter") as Label).text == "Coins: 1")
	coin.collected_coin.emit()
	assert(world.coins == 2)
	assert((world.get_node("UI/CoinCounter") as Label).text == "Coins: 2")
	world.queue_free()
	await get_tree().process_frame
