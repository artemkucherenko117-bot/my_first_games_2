class_name StarTwinkle
extends Sprite2D

## Лёгкое мерцание звёзд: прозрачность слоя плавно колеблется по синусоиде,
## поэтому звёзды «дышат» на фоне закатного неба.

@export var min_alpha: float = 0.35
@export var twinkle_speed: float = 1.7

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta * twinkle_speed
	modulate.a = min_alpha + (1.0 - min_alpha) * (0.5 + 0.5 * sin(_time))
