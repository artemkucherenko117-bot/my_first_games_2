class_name TrainingDummy
extends CharacterBody2D

const GRAVITY: float = 980.0

@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var knockback_component: KnockbackComponent = $KnockbackComponent
@onready var contact_hitbox: Hitbox = $ContactHitbox
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar: HealthBar = $HealthBar
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var destroyed: bool = false


func _ready() -> void:
	add_to_group("training_dummies")
	hurtbox.health_component = health_component
	hurtbox.knockback_component = knockback_component
	knockback_component.configure(self, hurtbox)
	health_bar.bind_health_component(health_component)
	health_component.max_health = 3
	health_component.invulnerability_duration = 0.25
	health_component.health_changed.connect(_on_health_changed)
	health_component.died.connect(_on_died)
	hurtbox.hit_received.connect(_on_hit_received)
	animated_sprite.animation_finished.connect(_on_animation_finished)
	animated_sprite.play(&"idle")
	contact_hitbox.collision_mask = 2
	contact_hitbox.knockback_force = 220.0
	contact_hitbox.knockback_upward = -150.0


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	if not knockback_component.is_knocked_back:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
	move_and_slide()


func _on_health_changed(_current: int, _max_hp: int) -> void:
	if not destroyed and health_component.current_health < health_component.max_health and animated_sprite.animation != &"hurt":
		animated_sprite.play(&"hurt")


func _on_hit_received(_damage: int, _knockback: Vector2) -> void:
	if not destroyed and animated_sprite.animation != &"hurt":
		animated_sprite.play(&"hurt")


func _on_died() -> void:
	if destroyed:
		return
	destroyed = true
	hurtbox.set_deferred("monitoring", false)
	contact_hitbox.disable_hitbox()
	collision_shape.set_deferred("disabled", true)
	health_bar.hide()
	animated_sprite.play(&"destroy")


func _on_animation_finished() -> void:
	if destroyed:
		queue_free()
	elif animated_sprite.animation == &"hurt":
		animated_sprite.play(&"idle")
