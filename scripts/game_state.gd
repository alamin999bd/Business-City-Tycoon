extends Node

signal economy_changed
signal city_changed
signal language_changed

const SAVE_PATH := "user://business_city_save.json"
const CITIES := [
	{"name_en":"Greenfield","name_bn":"গ্রিনফিল্ড","unlock_level":1,"cost":0},
	{"name_en":"Metro Bay","name_bn":"মেট্রো বে","unlock_level":4,"cost":25000},
	{"name_en":"Sunrise Coast","name_bn":"সানরাইজ কোস্ট","unlock_level":8,"cost":150000},
	{"name_en":"Silver Valley","name_bn":"সিলভার ভ্যালি","unlock_level":13,"cost":750000},
	{"name_en":"Grand Capital","name_bn":"গ্র্যান্ড ক্যাপিটাল","unlock_level":20,"cost":4000000}
]
const BUSINESS_CATALOG := [
	{"id":"shop","en":"Shop","bn":"দোকান","cost":2500.0,"income":18.0,"color":Color(0.25,0.72,0.48)},
	{"id":"cafe","en":"Cafe","bn":"ক্যাফে","cost":4000.0,"income":29.0,"color":Color(0.72,0.42,0.28)},
	{"id":"office","en":"Office","bn":"অফিস","cost":6500.0,"income":55.0,"color":Color(0.28,0.55,0.88)},
	{"id":"restaurant","en":"Restaurant","bn":"রেস্টুরেন্ট","cost":9000.0,"income":76.0,"color":Color(0.88,0.42,0.25)},
	{"id":"hotel","en":"Hotel","bn":"হোটেল","cost":14000.0,"income":125.0,"color":Color(0.75,0.48,0.82)},
	{"id":"factory","en":"Factory","bn":"কারখানা","cost":22000.0,"income":210.0,"color":Color(0.83,0.58,0.28)},
	{"id":"mall","en":"Shopping Mall","bn":"শপিং মল","cost":50000.0,"income":460.0,"color":Color(0.32,0.68,0.78)},
	{"id":"bank","en":"Bank","bn":"ব্যাংক","cost":90000.0,"income":820.0,"color":Color(0.78,0.72,0.32)},
	{"id":"school","en":"School","bn":"স্কুল","cost":130000.0,"income":1100.0,"color":Color(0.36,0.68,0.42)},
	{"id":"hospital","en":"Hospital","bn":"হাসপাতাল","cost":220000.0,"income":1850.0,"color":Color(0.82,0.38,0.42)},
	{"id":"cinema","en":"Cinema","bn":"সিনেমা হল","cost":350000.0,"income":2900.0,"color":Color(0.58,0.42,0.78)},
	{"id":"logistics","en":"Logistics Hub","bn":"লজিস্টিকস হাব","cost":600000.0,"income":5100.0,"color":Color(0.48,0.55,0.62)},
	{"id":"supermarket","en":"Supermarket","bn":"সুপারমার্কেট","cost":18000.0,"income":165.0,"color":Color(0.38,0.72,0.48)},
	{"id":"pharmacy","en":"Pharmacy","bn":"ফার্মেসি","cost":24000.0,"income":220.0,"color":Color(0.35,0.72,0.68)},
	{"id":"gas_station","en":"Gas Station","bn":"পেট্রোল পাম্প","cost":32000.0,"income":285.0,"color":Color(0.82,0.68,0.28)},
	{"id":"car_dealer","en":"Car Dealership","bn":"গাড়ির শোরুম","cost":85000.0,"income":760.0,"color":Color(0.32,0.52,0.78)},
	{"id":"stadium","en":"Stadium","bn":"স্টেডিয়াম","cost":420000.0,"income":3500.0,"color":Color(0.25,0.62,0.38)},
	{"id":"amusement_park","en":"Amusement Park","bn":"বিনোদন পার্ক","cost":780000.0,"income":6500.0,"color":Color(0.82,0.42,0.62)},
	{"id":"power_plant","en":"Power Plant","bn":"বিদ্যুৎ কেন্দ্র","cost":950000.0,"income":8200.0,"color":Color(0.72,0.62,0.30)},
	{"id":"farm","en":"Farm","bn":"খামার","cost":28000.0,"income":245.0,"color":Color(0.42,0.68,0.30)},
	{"id":"university","en":"University","bn":"বিশ্ববিদ্যালয়","cost":560000.0,"income":4700.0,"color":Color(0.34,0.48,0.76)},
	{"id":"tech_campus","en":"Tech Campus","bn":"প্রযুক্তি ক্যাম্পাস","cost":1250000.0,"income":10800.0,"color":Color(0.30,0.62,0.82)},
	{"id":"apartment","en":"Apartment Complex","bn":"আবাসিক ভবন","cost":160000.0,"income":1350.0,"color":Color(0.62,0.66,0.72)},
	{"id":"airport","en":"Airport","bn":"বিমানবন্দর","cost":2500000.0,"income":22000.0,"color":Color(0.48,0.58,0.68)}
]

var money: float = 25000.0
var level: int = 1
var experience: float = 0.0
var total_income_per_second: float = 0.0
var current_city: int = 0
var highest_unlocked_city: int = 0
var language: String = "en"
var last_saved_unix: int = 0
var businesses: Array = []
var employees: Array = []
var offline_earnings: float = 0.0
var selected_employee: int = 0

func _ready() -> void:
	load_game()
	_recalculate_income()
	var now := int(Time.get_unix_time_from_system())
	var elapsed := maxi(0, now - last_saved_unix)
	if last_saved_unix > 0 and elapsed > 0:
		offline_earnings = total_income_per_second * float(mini(elapsed, 43200))
		money += offline_earnings
	last_saved_unix = now
	save_game()
	economy_changed.emit()

func get_text(en: String, bn: String) -> String:
	return bn if language == "bn" else en

func get_business_data(id: String) -> Dictionary:
	for item in BUSINESS_CATALOG:
		if str(item["id"]) == id:
			return item
	return {}

func build_business(id: String, world_position: Vector2 = Vector2.ZERO) -> bool:
	var data := get_business_data(id)
	var placement := world_position
	if placement == Vector2.ZERO:
		placement = _find_first_free_plot()
	if data.is_empty() or not _is_valid_build_position(placement):
		return false
	var cost := float(data["cost"]) * pow(1.22, float(_count_businesses_of_type(id)))
	if money < cost:
		return false
	money -= cost
	businesses.append({"id":id,"city":current_city,"level":1,"income":float(data["income"]),"staff":0,"x":placement.x,"z":placement.y})
	experience += 25.0
	_check_level()
	_recalculate_income()
	save_game()
	economy_changed.emit()
	return true

func upgrade_business(index: int) -> bool:
	if index < 0 or index >= businesses.size():
		return false
	var item: Dictionary = businesses[index]
	var cost := 500.0 * pow(1.65, float(item["level"])) * float(index + 1)
	if money < cost:
		return false
	money -= cost
	item["level"] = int(item["level"]) + 1
	item["income"] = float(item["income"]) * 1.55
	businesses[index] = item
	experience += 20.0
	_check_level()
	_recalculate_income()
	save_game()
	economy_changed.emit()
	return true

func hire_employee() -> bool:
	var cost := 500.0 * pow(1.32, float(employees.size()))
	if money < cost:
		return false
	money -= cost
	employees.append({"name":"Employee " + str(employees.size()+1),"level":1,"skill":1,"salary":8.0,"business":-1,"role":"Worker","training":0,"performance":50})
	_recalculate_income()
	save_game()
	economy_changed.emit()
	return true

func get_business_staff_capacity(business_index: int) -> int:
	if business_index < 0 or business_index >= businesses.size():
		return 0
	var item: Dictionary = businesses[business_index]
	return mini(12, 2 + int(item.get("level", 1)))

func assign_employee(employee_index: int, business_index: int) -> bool:
	if employee_index < 0 or employee_index >= employees.size():
		return false
	if business_index < 0 or business_index >= businesses.size():
		return false
	var emp: Dictionary = employees[employee_index]
	var old_business := int(emp.get("business", -1))
	if old_business == business_index:
		return false
	var target: Dictionary = businesses[business_index]
	var target_staff := int(target.get("staff", 0))
	if target_staff >= get_business_staff_capacity(business_index):
		return false
	# A business can have only one Manager. Other qualified staff can still be assigned.
	if str(emp.get("role", "Worker")) == "Manager":
		for other_index in range(employees.size()):
			if other_index == employee_index:
				continue
			var other: Dictionary = employees[other_index]
			if int(other.get("business", -1)) == business_index and str(other.get("role", "Worker")) == "Manager":
				return false
	if old_business >= 0 and old_business < businesses.size():
		businesses[old_business]["staff"] = maxi(0, int(businesses[old_business].get("staff", 0)) - 1)
	emp["business"] = business_index
	employees[employee_index] = emp
	businesses[business_index]["staff"] = int(businesses[business_index].get("staff", 0)) + 1
	_recalculate_income()
	save_game()
	economy_changed.emit()
	return true

func train_employee(index: int) -> bool:
	if index < 0 or index >= employees.size():
		return false
	var emp: Dictionary = employees[index]
	var cost := 300.0 * pow(1.5,float(emp.get("skill",1)))
	if money < cost:
		return false
	money -= cost
	emp["skill"] = int(emp.get("skill",1))+1
	emp["performance"] = mini(100,int(emp.get("performance",50))+5)
	employees[index] = emp
	_recalculate_income()
	save_game()
	economy_changed.emit()
	return true

func change_employee_role(index: int, new_role: String) -> bool:
	if index < 0 or index >= employees.size():
		return false
	var emp: Dictionary = employees[index]
	var employee_level := int(emp.get("level",1))
	var role_levels := {"Worker":1,"Senior Worker":2,"Supervisor":3,"Manager":5}
	if not role_levels.has(new_role) or employee_level < int(role_levels[new_role]):
		return false
	var current_role := str(emp.get("role","Worker"))
	if current_role == new_role:
		return false
	var role_rank := int(role_levels[new_role])
	var cost := 450.0 * float(role_rank) * pow(1.12,float(employee_level-1))
	if money < cost:
		return false
	money -= cost
	emp["role"] = new_role
	employees[index] = emp
	_recalculate_income()
	save_game()
	economy_changed.emit()
	return true

func promote_employee(index: int) -> bool:
	if index < 0 or index >= employees.size():
		return false
	var emp: Dictionary = employees[index]
	var cost := 1000.0 * pow(1.8,float(emp.get("level",1)))
	if money < cost:
		return false
	money -= cost
	emp["level"] = int(emp.get("level",1))+1
	emp["performance"] = mini(100,int(emp.get("performance",50))+3)
	emp["salary"] = float(emp.get("salary",8.0))*1.4
	var promoted_level := int(emp.get("level",1))
	if promoted_level >= 5:
		emp["role"] = "Manager"
	elif promoted_level >= 3:
		emp["role"] = "Supervisor"
	else:
		emp["role"] = "Senior Worker"
	employees[index] = emp
	_recalculate_income()
	save_game()
	economy_changed.emit()
	return true

func unlock_next_city() -> bool:
	var next_city := highest_unlocked_city + 1
	if next_city >= CITIES.size():
		return false
	var city: Dictionary = CITIES[next_city]
	if level < int(city["unlock_level"]) or money < float(city["cost"]):
		return false
	money -= float(city["cost"])
	highest_unlocked_city = next_city
	current_city = next_city
	city_changed.emit()
	save_game()
	economy_changed.emit()
	return true

func switch_city(city_index: int) -> bool:
	if city_index < 0 or city_index >= CITIES.size():
		return false
	if city_index > highest_unlocked_city:
		return false
	current_city = city_index
	city_changed.emit()
	save_game()
	return true

func fire_employee(index: int) -> bool:
	if index < 0 or index >= employees.size():
		return false
	var emp: Dictionary = employees[index]
	var assigned := int(emp.get("business",-1))
	if assigned >= 0 and assigned < businesses.size():
		businesses[assigned]["staff"] = maxi(0,int(businesses[assigned].get("staff",0))-1)
	employees.remove_at(index)
	if employees.is_empty():
		selected_employee = 0
	else:
		if selected_employee > index:
			selected_employee -= 1
		selected_employee = clampi(selected_employee,0,employees.size()-1)
	_recalculate_income()
	save_game()
	economy_changed.emit()
	return true

func _find_first_free_plot() -> Vector2:
	for z in range(-12,13,3):
		for x in range(-12,13,3):
			var candidate := Vector2(float(x),float(z))
			if _is_valid_build_position(candidate):
				return candidate
	return Vector2.ZERO

func _is_valid_build_position(pos: Vector2) -> bool:
	if absf(pos.x) > 14.0 or absf(pos.y) > 14.0:
		return false
	# Keep the central road corridors clear.
	if absf(pos.x) < 1.0 or absf(pos.y) < 1.0:
		return false
	for item in businesses:
		if int(item.get("city",0)) != current_city:
			continue
		var existing := Vector2(float(item.get("x",999.0)),float(item.get("z",999.0)))
		if existing.distance_to(pos) < 1.8:
			return false
	return true

func _count_businesses_of_type(id: String) -> int:
	var count := 0
	for item in businesses:
		if str(item.get("id","")) == id and int(item.get("city",0)) == current_city:
			count += 1
	return count

func _recalculate_income() -> void:
	var gross := 0.0
	for business_index in range(businesses.size()):
		var item: Dictionary = businesses[business_index]
		var staff_count := int(item.get("staff",0))
		var skill_total := 0.0
		for emp in employees:
			if int(emp.get("business",-1)) == business_index:
				skill_total += float(emp.get("skill",1)) * (0.75 + float(emp.get("performance",50)) / 200.0)
		var staff_bonus := 1.0 + float(staff_count) * 0.08 + skill_total * 0.015
		var management_bonus := 0.0
		for emp in employees:
			if int(emp.get("business",-1)) == business_index:
				if str(emp.get("role","Worker")) == "Supervisor":
					management_bonus += 0.05
				elif str(emp.get("role","Worker")) == "Manager":
					management_bonus += 0.12
		var supply_chain_units := get_supply_chain_units(int(item.get("city",0)))
		var supply_chain_bonus := minf(0.40,float(supply_chain_units) * 0.08)
		gross += float(item.get("income",0.0)) * (staff_bonus + management_bonus) * (1.0 + supply_chain_bonus)
	var salaries := 0.0
	for emp in employees:
		salaries += float(emp.get("salary",8.0))
	total_income_per_second = maxf(0.0,gross-salaries)

func _check_level() -> void:
	while experience >= float(level * 100):
		experience -= float(level * 100)
		level += 1

func save_game() -> void:
	last_saved_unix = int(Time.get_unix_time_from_system())
	var data := {"money":money,"level":level,"experience":experience,"current_city":current_city,"highest_unlocked_city":highest_unlocked_city,"language":language,"last_saved_unix":last_saved_unix,"businesses":businesses,"employees":employees}
	var file := FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH,FileAccess.READ)
	if not file:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	money = float(parsed.get("money",money))
	level = int(parsed.get("level",level))
	experience = float(parsed.get("experience",experience))
	current_city = clampi(int(parsed.get("current_city",current_city)),0,CITIES.size()-1)
	highest_unlocked_city = clampi(int(parsed.get("highest_unlocked_city",current_city)),current_city,CITIES.size()-1)
	language = str(parsed.get("language",language))
	last_saved_unix = int(parsed.get("last_saved_unix",0))
	if typeof(parsed.get("businesses",[])) == TYPE_ARRAY:
		businesses = parsed.get("businesses",[])
	if typeof(parsed.get("employees",[])) == TYPE_ARRAY:
		employees = parsed.get("employees",[])
	_normalize_loaded_game_data()

func _normalize_loaded_game_data() -> void:
	var clean_businesses: Array = []
	for raw_business in businesses:
		if typeof(raw_business) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = raw_business
		if get_business_data(str(item.get("id",""))).is_empty():
			continue
		item["level"] = maxi(1,int(item.get("level",1)))
		item["income"] = maxf(0.0,float(item.get("income",0.0)))
		item["city"] = clampi(int(item.get("city",0)),0,CITIES.size()-1)
		item["staff"] = 0
		clean_businesses.append(item)
	businesses = clean_businesses

	var clean_employees: Array = []
	for raw_employee in employees:
		if typeof(raw_employee) != TYPE_DICTIONARY:
			continue
		var emp: Dictionary = raw_employee
		var assigned := int(emp.get("business",-1))
		if assigned < 0 or assigned >= businesses.size():
			assigned = -1
		emp["business"] = assigned
		emp["level"] = maxi(1,int(emp.get("level",1)))
		emp["skill"] = maxi(1,int(emp.get("skill",1)))
		emp["salary"] = maxf(0.0,float(emp.get("salary",8.0)))
		emp["performance"] = clampi(int(emp.get("performance",50)),0,100)
		if not ["Worker","Senior Worker","Supervisor","Manager"].has(str(emp.get("role","Worker"))):
			emp["role"] = "Worker"
		clean_employees.append(emp)
	employees = clean_employees

	for emp in employees:
		var assigned := int(emp.get("business",-1))
		if assigned >= 0 and assigned < businesses.size():
			businesses[assigned]["staff"] = int(businesses[assigned].get("staff",0)) + 1
	selected_employee = 0 if employees.is_empty() else clampi(selected_employee,0,employees.size()-1)

func get_supply_chain_units(city_index: int) -> int:
	var farms := 0
	var factories := 0
	var supermarkets := 0
	for item in businesses:
		if int(item.get("city",0)) != city_index:
			continue
		match str(item.get("id","")):
			"farm":
				farms += 1
			"factory":
				factories += 1
			"supermarket":
				supermarkets += 1
	return mini(farms,mini(factories,supermarkets))
