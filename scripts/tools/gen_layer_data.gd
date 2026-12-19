extends SceneTree


## Практическое задание №3: генератор данных слоёв для world.tscn.
## Запускается один раз из редактора (или через execute_script), пишет
## res://scripts/tools/layer_strings.txt со строками base64 для вставки в сцену.
## Формат записи тайла (12 байт, little-endian):
##   int16 x | int32 y | uint8 source | uint16 atlas_x | uint16 atlas_y | uint8 alternative
## Террейн выбирается по маске соседей (бит0 верх, бит1 право, бит2 низ, бит3 лево).

var channels: Dictionary = {}


func _initialize() -> void:
	channels = {0: {}, 1: {}, 2: {}}

	_build_world()
	_build_background()
	_build_foreground()

	var lines: PackedStringArray = PackedStringArray()
	for ch: int in [0, 1, 2]:
		var data: PackedByteArray = _encode(ch)
		lines.append("CH%d cells=%d bytes=%d" % [ch, (channels[ch] as Dictionary).size(), data.size()])
		lines.append("CH%d=%s" % [ch, Marshalls.raw_to_base64(data)])

	var f: FileAccess = FileAccess.open("res://scripts/tools/layer_strings.txt", FileAccess.WRITE)
	if f == null:
		print("ОШИБКА записи файла")
		quit()
		return
	for ln: String in lines:
		f.store_line(ln)
	f.close()
	print("layer_strings.txt записан: ", lines.size(), " строк")
	quit()


func _cell(ch: int, x: int, y: int, ax: int, ay: int) -> void:
	var d: Dictionary = channels[ch]
	d[Vector2i(x, y)] = Vector2i(ax, ay)


func _terr(x: int, y: int) -> void:
	_cell(1, x, y, 0, 0)


func _mask_at(x: int, y: int) -> int:
	var m: int = 0
	var d: Dictionary = channels[1]
	if d.has(Vector2i(x, y - 1)):
		m |= 1
	if d.has(Vector2i(x + 1, y)):
		m |= 2
	if d.has(Vector2i(x, y + 1)):
		m |= 4
	if d.has(Vector2i(x - 1, y)):
		m |= 8
	return m


func _build_world() -> void:
	# Левая земля: x -2..21, y 15..20
	for x: int in range(-2, 22):
		for y: int in range(15, 21):
			_terr(x, y)
	# Правая земля I: x 26..48
	for x: int in range(26, 49):
		for y: int in range(15, 21):
			_terr(x, y)
	# Правая земля II: x 60..66
	for x: int in range(60, 67):
		for y: int in range(15, 21):
			_terr(x, y)
	# Возвышенность: x 30..43, y 12..14 (верх y=12)
	for x: int in range(30, 44):
		for y: int in range(12, 15):
			_terr(x, y)
	# Холм слева: x 6..11, y 14
	for x: int in range(6, 12):
		_terr(x, 14)
	# Скала: x 52..59, y 10..14 (верх y=10)
	for x: int in range(52, 60):
		for y: int in range(10, 15):
			_terr(x, y)
	# Поддон под водой y=19..20 (пруд 22..25, речка 49..51) — без просветов неба
	for x: int in range(22, 26):
		_terr(x, 19)
		_terr(x, 20)
	for x: int in range(49, 52):
		_terr(x, 19)
		_terr(x, 20)

	# Пруд: песок дно y=18, вода y=15..17
	for x: int in range(22, 26):
		_cell(1, x, 18, 12, 1)
		for y: int in range(15, 18):
			_cell(1, x, y, 8, 1)
	# Речка: песок дно y=18, вода y=15..17
	for x: int in range(49, 52):
		_cell(1, x, 18, 12, 1)
		for y: int in range(15, 18):
			_cell(1, x, y, 8, 1)

	# Мостики OneWay (16,0): над прудом y=13; над речкой y=13 и y=11
	for x: int in range(22, 26):
		_cell(1, x, 13, 16, 0)
	for x: int in range(49, 52):
		_cell(1, x, 13, 16, 0)
		_cell(1, x, 11, 16, 0)

	# Террейн по маске соседей
	var d: Dictionary = channels[1]
	var keys: Array = d.keys()
	for k: Variant in keys:
		var p: Vector2i = k
		if (d[p] as Vector2i) == Vector2i(0, 0):
			d[p] = Vector2i(_mask_at(p.x, p.y), 0)


func _build_background() -> void:
	# Деревья (20,0) — колонны стволов над землёй на уровне y=12
	for cx: int in [2, 9, 15, 33, 41, 56]:
		_cell(0, cx, 12, 20, 0)
	# Кусты с ягодами (28,1)
	for cx: int in [5, 13, 19, 38, 46, 62]:
		_cell(0, cx, 13, 28, 1)
	# Камни (24,0) у земли
	for cx: int in [4, 17]:
		_cell(0, cx, 14, 24, 0)
	# Каменные колонны (16,1): колоннада на участке 2
	for cx: int in [28, 36, 44, 57]:
		for y: int in range(12, 15):
			_cell(0, cx, y, 16, 1)
	# Стена-забор за скалой (17,1): x 52..59, y 8..9
	for x: int in range(52, 60):
		_cell(0, x, 8, 17, 1)
		_cell(0, x, 9, 17, 1)
	# Камень на стене (25,0)
	_cell(0, 55, 8, 25, 0)


func _build_foreground() -> void:
	# Холмики травы (0,1) на земле
	for hx: int in [0, 10, 20, 30, 44, 63]:
		_cell(2, hx, 14, 0, 1)
	# Цветочные кустики (24,1)
	for hx: int in [3, 16, 27, 47, 61]:
		_cell(2, hx, 14, 24, 1)
	# Камни (4,1) у берегов
	for hx: int in [21, 26, 48, 52]:
		_cell(2, hx, 14, 4, 1)
	# Лианы сверху (28,0)/(20,1) над прудом и речкой
	for x: int in range(22, 26):
		_cell(2, x, 8, 28, 0)
		_cell(2, x, 9, 20, 1)
	for x: int in range(49, 52):
		_cell(2, x, 7, 28, 0)
		_cell(2, x, 8, 20, 1)


func _encode(ch: int) -> PackedByteArray:
	# Нативный формат Godot 4: 2-байтный префикс формата (0), записи по 12 байт:
	# int16 x | int16 y | u8 source | u8 0 | u16 atlas_x | u16 atlas_y | u16 alternative
	var d: Dictionary = channels[ch]
	var keys: Array = d.keys()
	keys.sort()
	var out: PackedByteArray = PackedByteArray()
	out.append(0)
	out.append(0)
	for k: Variant in keys:
		var p: Vector2i = k
		var a: Vector2i = d[p]
		out.append(p.x & 0xFF)
		out.append((p.x >> 8) & 0xFF)
		out.append(p.y & 0xFF)
		out.append((p.y >> 8) & 0xFF)
		out.append(0)
		out.append(0)
		out.append(a.x & 0xFF)
		out.append((a.x >> 8) & 0xFF)
		out.append(a.y & 0xFF)
		out.append((a.y >> 8) & 0xFF)
		out.append(0)
		out.append(0)
	return out
