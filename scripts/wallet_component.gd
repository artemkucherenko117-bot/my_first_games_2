class_name WalletComponent
extends Node

signal coins_changed(new_amount: int)

var coins: int = 0


func add_coins(amount: int = 1) -> void:
	if amount <= 0:
		return
	coins += amount
	coins_changed.emit(coins)
