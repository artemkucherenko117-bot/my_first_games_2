class_name World
extends Node2D

@onready var coin_label: Label = $UI/CoinCounter

var coins: int = 0


func _ready() -> void:
	coin_label.add_theme_font_size_override("font_size", 30)
	coin_label.add_theme_color_override("font_color", Color(1.0, 0.91, 0.64, 1.0))
	coin_label.add_theme_color_override("font_outline_color", Color(0.12, 0.08, 0.18, 1.0))
	coin_label.add_theme_constant_override("outline_size", 5)
	for child: Node in get_children():
		if child is Coin:
			var coin: Coin = child as Coin
			coin.collected_coin.connect(_on_coin_collected)
	_update_coin_label()


func _on_coin_collected() -> void:
	coins += 1
	_update_coin_label()


func _update_coin_label() -> void:
	coin_label.text = "Coins: " + str(coins)
