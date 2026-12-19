class_name CoinLabel
extends Label

var wallet: WalletComponent


func _ready() -> void:
	if is_instance_valid(wallet):
		bind_wallet(wallet)


func bind_wallet(new_wallet: WalletComponent) -> void:
	if is_instance_valid(wallet) and wallet.coins_changed.is_connected(_on_coins_changed):
		wallet.coins_changed.disconnect(_on_coins_changed)
	wallet = new_wallet
	if is_instance_valid(wallet):
		wallet.coins_changed.connect(_on_coins_changed)
		_on_coins_changed(wallet.coins)


func _on_coins_changed(new_amount: int) -> void:
	text = str(new_amount)
