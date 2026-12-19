class_name HealthBar
extends TextureProgressBar

var health_component: HealthComponent

var health_tween: Tween


func _ready() -> void:
	if is_instance_valid(health_component):
		bind_health_component(health_component)


func bind_health_component(new_health_component: HealthComponent) -> void:
	if is_instance_valid(health_component) and health_component.health_changed.is_connected(_on_health_changed):
		health_component.health_changed.disconnect(_on_health_changed)
	health_component = new_health_component
	if not is_instance_valid(health_component):
		return
	max_value = health_component.max_health
	value = float(health_component.current_health)
	health_component.health_changed.connect(_on_health_changed)


func _on_health_changed(current: int, max_hp: int) -> void:
	max_value = max_hp
	if health_tween != null and health_tween.is_running():
		health_tween.kill()
	health_tween = create_tween()
	health_tween.set_trans(Tween.TRANS_SINE)
	health_tween.set_ease(Tween.EASE_OUT)
	health_tween.tween_property(self, "value", float(current), 0.24)
