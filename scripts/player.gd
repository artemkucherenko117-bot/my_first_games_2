class_name Player
extends CharacterBody2D

## Практическое задание №2 по GDScript 2.0 (Godot 4).
## Игрок с анимациями (AnimatedSprite2D) и простой машиной состояний (State Machine).
## Строгая статическая типизация применена ко всем переменным, параметрам и возвратам.

# ---------------------------------------------------------------------------
# Состояния героя
# ---------------------------------------------------------------------------
enum State { IDLE, RUN, JUMP, FALL }

# ---------------------------------------------------------------------------
# Настройки движения
# ---------------------------------------------------------------------------
const SPEED: float = 220.0          # Горизонтальная скорость, px/сек
const JUMP_VELOCITY: float = -600.0 # Сила прыжка (отрицательная — вверх), px/сек (~183 px высоты)
const DEFAULT_GRAVITY: float = 980.0

## Гравитация берётся из настроек проекта (Project Settings -> Physics -> 2D),
## а если она там не задана — используется DEFAULT_GRAVITY.
var gravity: float = float(ProjectSettings.get_setting("physics/2d/default_gravity", DEFAULT_GRAVITY))

# ---------------------------------------------------------------------------
# Текущее состояние героя
# ---------------------------------------------------------------------------
var current_state: State = State.IDLE
var movement_enabled: bool = true

# ---------------------------------------------------------------------------
# Ссылки на дочерние узлы
# ---------------------------------------------------------------------------
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var wallet: WalletComponent = $WalletComponent
@onready var health: HealthComponent = $HealthComponent

@onready var collision_shape: CollisionShape2D = $CollisionShape2D


# ---------------------------------------------------------------------------
# Главный физический цикл
# ---------------------------------------------------------------------------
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
	handle_jump()

	var direction: float = Input.get_axis("move_left", "move_right")
	handle_movement(direction)

	move_and_slide()

	handle_flip(direction)
	update_state(direction)
	play_animation()


# ---------------------------------------------------------------------------
# Гравитация: действует только когда герой не на полу
# ---------------------------------------------------------------------------
func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta


# ---------------------------------------------------------------------------
# Прыжок: только при нажатии кнопки и только с пола
# ---------------------------------------------------------------------------
func handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY


# ---------------------------------------------------------------------------
# Горизонтальное движение: direction лежит в диапазоне [-1.0, 1.0]
# ---------------------------------------------------------------------------
func handle_movement(direction: float) -> void:
	velocity.x = direction * SPEED


# ---------------------------------------------------------------------------
# Разворот спрайта (и смещения коллизии) по направлению движения
# ---------------------------------------------------------------------------
func handle_flip(direction: float) -> void:
	if direction == 0.0:
		return

	var facing_right: bool = direction > 0.0
	animated_sprite.flip_h = not facing_right

	# Если CollisionShape2D смещён от центра узла, зеркалим его смещение по X,
	# чтобы коллизия всегда совпадала с видимой частью спрайта.
	collision_shape.position.x = absf(collision_shape.position.x) * (1.0 if facing_right else -1.0)


# ---------------------------------------------------------------------------
# Определение текущего состояния
# ---------------------------------------------------------------------------
func update_state(direction: float) -> void:
	if not is_on_floor():
		# В воздухе: поднимаемся (velocity.y < 0) — прыжок, иначе — падение.
		current_state = State.JUMP if velocity.y < 0.0 else State.FALL
	else:
		# На полу: движемся — бег, стоим — покой.
		current_state = State.RUN if direction != 0.0 else State.IDLE


# ---------------------------------------------------------------------------
# Запуск анимации, соответствующей текущему состоянию
# ---------------------------------------------------------------------------
func play_animation() -> void:
	match current_state:
		State.IDLE:
			animated_sprite.play("idle")
		State.RUN:
			animated_sprite.play("run")
		State.JUMP:
			animated_sprite.play("jump")
		State.FALL:
			animated_sprite.play("fall")
