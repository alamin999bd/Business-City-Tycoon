extends Node3D

var ui_layer: CanvasLayer
var money_label: Label
var income_label: Label
var level_label: Label
var employee_label: Label
var status_label: Label
var building_nodes: Array[Node3D] = []
var autosave_elapsed: float = 0.0

const BUSINESS_DATA := {
	"Shop": {"cost": 2500.0, "income": 18.0, "color": Color(0.25, 0.72, 0.48)},
	"Office": {"cost": 6500.0, "income": 55.0, "color": Color(0.28, 0.55, 0.88)},
	"Hotel": {"cost": 14000.0, "income": 125.0, "color": Color(0.75, 0.48, 0.82)},
	"Factory": {"cost": 22000.0, "income": 210.0, "color": Color(0.83, 0.58, 0.28)}
}

func _ready() -> void:
	_setup_world()
	_setup_ui()
	GameState.economy_changed.connect(_refresh_ui)
	_refresh_city()
	_refresh_ui()
	set_process(true)

func _process(delta: float) -> void:
	GameState.money += GameState.total_income_per_second * delta
	autosave_elapsed += delta
	if autosave_elapsed >= 10.0:
		autosave_elapsed = 0.0
		GameState.save_game()
	if Engine.get_process_frames() % 30 == 0:
		_refresh_ui()

func _setup_world() -> void:
	var camera := Camera3D.new()
	camera.position = Vector3(18, 22, 18)
	camera.rotation_degrees = Vector3(-42, 45, 0)
	camera.current = true
	add_child(camera)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -35, 0)
	light.light_energy = 1.15
	add_child(light)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	ground.mesh = plane
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.20, 0.34, 0.27)
	ground.material_override = ground_material
	add_child(ground)
	_create_roads()

func _create_roads() -> void:
	for i in range(-6, 7):
		_add_box(Vector3(float(i) * 2.0, 0.025, 0), Vector3(1.92, 0.05, 0.55), Color(0.22, 0.24, 0.27))
		_add_box(Vector3(0, 0.026, float(i) * 2.0), Vector3(0.55, 0.05, 1.92), Color(0.22, 0.24, 0.27))

func _add_box(pos: Vector3, dimensions: Vector3, tint: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	mesh_instance.material_override = material
	add_child(mesh_instance)
	return mesh_instance

func _refresh_city() -> void:
	for node in building_nodes:
		node.queue_free()
	building_nodes.clear()
	for i in range(GameState.businesses.size()):
		var item: Dictionary = GameState.businesses[i]
		var x := -5.0 + float(i % 5) * 2.5
		var z := -5.0 + float(i / 5) * 2.5
		var kind := str(item.get("kind", "Shop"))
		var tint: Color = BUSINESS_DATA.get(kind, BUSINESS_DATA["Shop"])["color"]
		var height := 0.8 + float(item.get("level", 1)) * 0.35
		var building := _add_box(Vector3(x, height / 2.0, z), Vector3(1.25, height, 1.25), tint)
		building_nodes.append(building)

func _setup_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.size = Vector2(360, 132)
	ui_layer.add_child(panel)
	var info := VBoxContainer.new()
	panel.add_child(info)
	money_label = Label.new()
	income_label = Label.new()
	level_label = Label.new()
	employee_label = Label.new()
	for label in [money_label, income_label, level_label, employee_label]:
		label.add_theme_font_size_override("font_size", 20)
		info.add_child(label)
	var buttons := HBoxContainer.new()
	buttons.position = Vector2(18, 570)
	buttons.add_theme_constant_override("separation", 10)
	ui_layer.add_child(buttons)
	for kind in BUSINESS_DATA.keys():
		var button := Button.new()
		button.text = "Build " + kind
		button.custom_minimum_size = Vector2(145, 58)
		button.pressed.connect(_on_build_pressed.bind(kind))
		buttons.add_child(button)
	var staff_button := Button.new()
	staff_button.text = "Hire Employee"
	staff_button.position = Vector2(650, 570)
	staff_button.custom_minimum_size = Vector2(190, 58)
	staff_button.pressed.connect(_on_hire_pressed)
	ui_layer.add_child(staff_button)
	var upgrade_button := Button.new()
	upgrade_button.text = "Upgrade Last"
	upgrade_button.position = Vector2(850, 570)
	upgrade_button.custom_minimum_size = Vector2(170, 58)
	upgrade_button.pressed.connect(_on_upgrade_pressed)
	ui_layer.add_child(upgrade_button)
	status_label = Label.new()
	status_label.position = Vector2(400, 30)
	status_label.add_theme_font_size_override("font_size", 22)
	ui_layer.add_child(status_label)

func _on_build_pressed(kind: String) -> void:
	var data: Dictionary = BUSINESS_DATA[kind]
	if GameState.build_business(kind, float(data["cost"]), float(data["income"])):
		status_label.text = kind + " built!"
		_refresh_city()
	else:
		status_label.text = "Not enough money"
	_refresh_ui()

func _on_hire_pressed() -> void:
	status_label.text = "Employee hired!" if GameState.hire_employee() else "Not enough money"
	_refresh_ui()

func _on_upgrade_pressed() -> void:
	var ok := GameState.upgrade_business(GameState.businesses.size() - 1)
	status_label.text = "Business upgraded!" if ok else "Build a business / save more money"
	_refresh_city()
	_refresh_ui()

func _refresh_ui() -> void:
	if not is_instance_valid(money_label):
		return
	money_label.text = "Money: $" + str(int(GameState.money))
	income_label.text = "Net income: $" + str(snappedf(GameState.total_income_per_second, 0.1)) + " / sec"
	level_label.text = "Level: " + str(GameState.level) + "   City: " + str(GameState.current_city)
	employee_label.text = "Employees: " + str(GameState.employees)
