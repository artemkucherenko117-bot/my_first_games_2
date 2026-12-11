class_name GDScriptPractice
extends Node2D

## Практическое задание по GDScript 2.0 (Godot 4).
## Строгая статическая типизация применена ко всем переменным,
## массивам, параметрам и возвращаемым значениям функций.

# ---------------------------------------------------------------------------
# Глобальные (для скрипта) переменные для Задачи 5
# ---------------------------------------------------------------------------
var current_level: int = 1
var max_level: int = 5
var current_xp: int = 0
var xp_to_next_level: int = 100


func _ready() -> void:
	print("========== ЗАПУСК ПРАКТИЧЕСКИХ ЗАДАЧ ==========")
	task_1_knight_defense()
	task_2_inventory_check()
	task_3_stamina_status()
	task_4_gold_multiplier()
	task_5_level_up()
	print("========== ВСЕ ЗАДАЧИ ВЫПОЛНЕНЫ ==========")


# ---------------------------------------------------------------------------
# Задача 1. «Калькулятор защиты рыцаря»
# ---------------------------------------------------------------------------
func task_1_knight_defense() -> void:
	print("\n--- Задача 1: Калькулятор защиты рыцаря ---")

	var base_health: int = 100
	var armor: int = 25
	var incoming_damage: int = 39

	# Из полученного урона вычитается половина брони (целочисленно),
	# затем остаток урона отнимается от базового здоровья.
	var armor_absorbed: int = int(armor / 2.0)
	var final_damage: int = incoming_damage - armor_absorbed
	var final_health: int = base_health - final_damage

	print("Базовое здоровье: ", base_health)
	print("Броня: ", armor, " (поглощено урона: ", armor_absorbed, ")")
	print("Входящий урон: ", incoming_damage, " (итоговый урон: ", final_damage, ")")
	print("Итоговое здоровье рыцаря: ", final_health)


# ---------------------------------------------------------------------------
# Задача 2. «Проверка инвентаря героя»
# ---------------------------------------------------------------------------
func task_2_inventory_check() -> void:
	print("\n--- Задача 2: Проверка инвентаря героя ---")

	var inventory: Array[String] = [
		"Зелье маны",
		"Свиток огня",
		"Ржавый ключ",
		"Золотое яблоко",
	]

	for index: int in range(inventory.size()):
		print(index + 1, ". ", inventory[index])


# ---------------------------------------------------------------------------
# Задача 3. «Статус выносливости»
# ---------------------------------------------------------------------------
func task_3_stamina_status() -> void:
	print("\n--- Задача 3: Статус выносливости ---")

	var stamina: int = 15
	print("Текущая выносливость: ", stamina)

	if stamina > 70:
		print("Герой полон сил и может совершить супер-рывок!")
	elif stamina >= 20:
		print("Герой может бежать с обычной скоростью.")
	else:
		print("Герой истощен! Бег невозможен.")


# ---------------------------------------------------------------------------
# Задача 4. «Множитель золота»
# ---------------------------------------------------------------------------
func calculate_reward(base_gold: int, multiplier: float) -> int:
	return int(round(base_gold * multiplier))


func task_4_gold_multiplier() -> void:
	print("\n--- Задача 4: Множитель золота ---")

	var gold_1: int = calculate_reward(100, 1.0)
	var gold_2: int = calculate_reward(100, 1.5)
	var gold_3: int = calculate_reward(250, 0.75)
	var gold_4: int = calculate_reward(37, 2.4)

	print("100 золота x 1.0  = ", gold_1)
	print("100 золота x 1.5  = ", gold_2)
	print("250 золота x 0.75 = ", gold_3)
	print("37 золота  x 2.4  = ", gold_4)


# ---------------------------------------------------------------------------
# Задача 5. «Прокачка уровней опыта»
# ---------------------------------------------------------------------------
func add_experience(earned_xp: int) -> void:
	print("Получено опыта: ", earned_xp, " (уровень ", current_level, ", опыт ",
			current_xp, "/", xp_to_next_level, ")")
	current_xp += earned_xp

	while current_xp >= xp_to_next_level and current_level < max_level:
		current_xp -= xp_to_next_level
		current_level += 1
		xp_to_next_level = int(xp_to_next_level * 1.5)
		print("  >> ПОВЫШЕНИЕ УРОВНЯ! Новый уровень: ", current_level,
				" | остаток опыта: ", current_xp,
				" | следующий уровень требует: ", xp_to_next_level)

	if current_level >= max_level:
		print("  Достигнут максимальный уровень (", max_level, "). Опыт: ", current_xp)
	else:
		print("  Текущий уровень: ", current_level, " | опыт: ", current_xp, "/",
				xp_to_next_level)


func task_5_level_up() -> void:
	print("\n--- Задача 5: Прокачка уровней опыта ---")

	add_experience(60)
	add_experience(80)
	add_experience(250)
	add_experience(500)
	add_experience(1000)
