extends Node
signal economy_changed
signal city_changed

const SAVE_PATH := "user://business_city_save.json"
var money: float = 25000.0
var level: int = 1
var experience: float = 0.0
var total_income_per_second: float = 0.0
var employees: int = 2
var salary_per_employee: float = 12.0
var current_city: int = 1
var last_saved_unix: int = 0
var businesses: Array[Dictionary] = []

func _ready() -> void:
	load_game()
	_recalculate_income()
	var elapsed := maxi(0, int(Time.get_unix_time_from_system()) - last_saved_unix)
	if last_saved_unix > 0 and elapsed > 0:
		money += total_income_per_second * float(mini(elapsed, 43200))
	economy_changed.emit()

func build_business(kind: String, cost: float, income: float) -> bool:
	if money < cost:
		return false
	money -= cost
	businesses.append({"kind": kind, "level": 1, "income": income})
	experience += 20.0
	_check_level()
	_recalculate_income()
	save_game()
	economy_changed.emit()
	return true

func upgrade_business(index: int) -> bool:
	if index < 0 or index >= businesses.size():
		return false
	var item: Dictionary = businesses[index]
	var cost: float = 500.0 * pow(1.65, float(item["level"])) * float(index + 1)
	if money < cost:
		return false
	money -= cost
	item["level"] = int(item["level"]) + 1
	item["income"] = float(item["income"]) * 1.55
	businesses[index] = item
	experience += 15.0
	_check_level()
	_recalculate_income()
	save_game()
	economy_changed.emit()
	return true

func hire_employee() -> bool:
	var cost := 350.0 * pow(1.35, float(employees - 2))
	if money < cost:
		return false
	money -= cost
	employees += 1
	_recalculate_income()
	save_game()
	economy_changed.emit()
	return true

func _recalculate_income() -> void:
	var gross := 0.0
	for item in businesses:
		gross += float(item.get("income", 0.0))
	total_income_per_second = maxf(0.0, gross - employees * salary_per_employee)

func _check_level() -> void:
	while experience >= level * 100.0:
		experience -= level * 100.0
		level += 1

func save_game() -> void:
	last_saved_unix = int(Time.get_unix_time_from_system())
	var data := {
		"money": money, "level": level, "experience": experience,
		"employees": employees, "current_city": current_city,
		"last_saved_unix": last_saved_unix, "businesses": businesses
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	money = float(parsed.get("money", money))
	level = int(parsed.get("level", level))
	experience = float(parsed.get("experience", experience))
	employees = int(parsed.get("employees", employees))
	current_city = int(parsed.get("current_city", current_city))
	last_saved_unix = int(parsed.get("last_saved_unix", 0))
	var saved_businesses: Variant = parsed.get("businesses", [])
	if typeof(saved_businesses) == TYPE_ARRAY:
		businesses.clear()
		for item in saved_businesses:
			if typeof(item) == TYPE_DICTIONARY:
				businesses.append(item)
	_recalculate_income()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		save_game()
