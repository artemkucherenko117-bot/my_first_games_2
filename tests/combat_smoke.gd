extends SceneTree



func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	var scene: PackedScene = load("res://scenes/world.tscn") as PackedScene
	var world: Node2D = scene.instantiate() as Node2D
	root.add_child(world)
	await process_frame
	var player: Player = world.get_node("Player") as Player
	var dummy: TrainingDummy = world.get_node("TrainingDummyA") as TrainingDummy
	assert(player.health.current_health == 3)
	assert(dummy.health_component.current_health == 3)
	assert(player.hurtbox.health_component == player.health)
	assert(dummy.hurtbox.health_component == dummy.health_component)
	assert(player.knockback_component.body == player)
	assert(dummy.knockback_component.body == dummy)
	var applied: bool = dummy.hurtbox.receive_hit(1, Vector2(100.0, -80.0))
	assert(applied and dummy.health_component.current_health == 2)
	assert(dummy.knockback_component.is_knocked_back)
	assert(not dummy.hurtbox.receive_hit(1, Vector2.ZERO))
	assert(player.hurtbox.receive_hit(1, Vector2(-80.0, -40.0)))
	assert(player.health.current_health == 2 and player.knockback_component.is_knocked_back)
	assert(not InputMap.action_get_events("attack").is_empty())
	print("combat smoke passed")
	world.queue_free()
	await process_frame
	quit()
