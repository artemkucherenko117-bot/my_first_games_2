class_name Player
extends CharacterBody2D

enum State { IDLE, RUN, JUMP, FALL }

const SPEED: float = 220.0
const JUMP_VELOCITY: float = -600.0
const DEFAULT_GRAVITY: float = 980.0
const ATTACK_WINDUP: float = 0.08
const ATTACK_ACTIVE: float = 0.18
const ATTACK_COOLDOWN: float = 0.32

var gravity: float = float(ProjectSettings.get_setting("physics/2d/default_gravity", DEFAULT_GRAVITY))
var current_state: State = State.IDLE
var movement_enabled: bool = true
var facing_direction: float = 1.0
var attack_in_progress: bool = false
var attack_serial: int = 0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var wallet: WalletComponent = $WalletComponent
@onready var health: HealthComponent = $HealthComponent
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var knockback_component: KnockbackComponent = $KnockbackComponent
@onready var attack_hitbox: Hitbox = $AttackHitbox
@onready var slash_sprite: Sprite2D = $AttackHitbox/SlashSprite


func _ready() -> void:
	hurtbox.health_component = health
	hurtbox.knockback_component = knockback_component
	knockback_component.configure(self, hurtbox)
	health.died.connect(_on_died)
	hurtbox.hit_received.connect(_on_player_hit_received)


func set_movement_enabled(enabled: bool) -> void:
	movement_enabled = enabled
	if not enabled:
		velocity.x = 0.0


func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	if not movement_enabled:
		velocity.x = 0.0
		move_and_slide()
		update_state(0.0)
		play_animation()
		return
	if knockback_component.is_knocked_back:
		attack_serial += 1
		attack_in_progress = false
		attack_hitbox.disable_hitbox()
		slash_sprite.visible = false
		velocity.x = knockback_component.knockback_velocity.x
		move_and_slide()
		update_state(0.0)
		play_animation()
		return
	handle_jump()
	var direction: float = Input.get_axis("move_left", "move_right")
	handle_movement(direction)
	if not is_zero_approx(direction):
		facing_direction = signf(direction)
	handle_flip(direction)
	if Input.is_action_just_pressed("attack") and not attack_in_progress:
		_start_attack()
	move_and_slide()
	update_state(direction)
	play_animation()


func _start_attack() -> void:
	attack_in_progress = true
	attack_serial += 1
	var attack_id: int = attack_serial
	_attack_sequence(attack_id)


func _attack_sequence(attack_id: int) -> void:
	await get_tree().create_timer(ATTACK_WINDUP).timeout
	if attack_id != attack_serial or knockback_component.is_knocked_back:
		return
	attack_hitbox.scale.x = facing_direction
	attack_hitbox.collision_mask = 4
	attack_hitbox.hit_hurtboxes.clear()
	slash_sprite.visible = true
	attack_hitbox.enable_hitbox()
	await get_tree().create_timer(ATTACK_ACTIVE).timeout
	attack_hitbox.disable_hitbox()
	slash_sprite.visible = false
	if attack_id != attack_serial:
		return
	await get_tree().create_timer(ATTACK_COOLDOWN).timeout
	if attack_id == attack_serial:
		attack_in_progress = false


func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta


func handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY


func handle_movement(direction: float) -> void:
	velocity.x = direction * SPEED


func handle_flip(direction: float) -> void:
	if is_zero_approx(direction):
		return
	var facing_right: bool = direction > 0.0
	animated_sprite.flip_h = not facing_right
	collision_shape.position.x = absf(collision_shape.position.x) * (1.0 if facing_right else -1.0)
	attack_hitbox.position.x = absf(attack_hitbox.position.x) * (1.0 if facing_right else -1.0)


func update_state(direction: float) -> void:
	if not is_on_floor():
		current_state = State.JUMP if velocity.y < 0.0 else State.FALL
	else:
		current_state = State.RUN if not is_zero_approx(direction) else State.IDLE


func play_animation() -> void:
	if knockback_component.is_knocked_back:
		animated_sprite.modulate = Color(1.0, 0.5, 0.5, 1.0) if Engine.get_physics_frames() % 6 < 3 else Color.WHITE
	else:
		animated_sprite.modulate = Color.WHITE
	match current_state:
		State.IDLE:
			animated_sprite.play(&"idle")
		State.RUN:
			animated_sprite.play(&"run")
		State.JUMP:
			animated_sprite.play(&"jump")
		State.FALL:
			animated_sprite.play(&"fall")


func _on_player_hit_received(_damage: int, _knockback: Vector2) -> void:
	attack_serial += 1
	attack_in_progress = false
	attack_hitbox.disable_hitbox()
	slash_sprite.visible = false


func _on_died() -> void:
	get_tree().call_deferred("reload_current_scene")
