extends Node3D

var ui_layer: CanvasLayer
var money_label: Label
var income_label: Label
var level_label: Label
var employee_label: Label
var city_label: Label
var status_label: Label
var business_list: VBoxContainer
var catalog_panel: PanelContainer
var building_nodes: Array = []
var decoration_nodes: Array = []
var citizen_actors: Array = []
var traffic_actors: Array = []
var ambience_clock: float = 0.0
var autosave_elapsed: float = 0.0
var selected_business: int = -1
var selected_build_id: String = ""
var world_camera: Camera3D
var camera_target := Vector3.ZERO
var camera_distance: float = 28.0
var touch_start := Vector2.ZERO
var mouse_start := Vector2.ZERO
var touch_dragged: bool = false

func _ready() -> void:
	_setup_world()
	_setup_ui()
	GameState.economy_changed.connect(_refresh_ui)
	GameState.city_changed.connect(_refresh_city)
	GameState.language_changed.connect(_refresh_ui)
	_refresh_city()
	_refresh_ui()
	set_process(true)

func _process(delta: float) -> void:
	GameState.money += GameState.total_income_per_second * delta
	autosave_elapsed += delta
	if autosave_elapsed >= 10.0:
		autosave_elapsed = 0.0
		GameState.save_game()
	if Engine.get_process_frames() % 20 == 0:
		_refresh_ui()
	_update_city_ambience(delta)


func _setup_world() -> void:
	world_camera = Camera3D.new()
	world_camera.current = true
	add_child(world_camera)
	_update_camera()
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-52,-32,0)
	light.light_energy = 1.45
	add_child(light)
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72,0.82,0.94)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.environment = env
	add_child(environment)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(32,32)
	ground.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.34,0.57,0.34)
	mat.roughness = 1.0
	ground.material_override = mat
	add_child(ground)

	var floor_body := StaticBody3D.new()
	floor_body.position = Vector3(0,-0.1,0)
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(32,0.2,32)
	floor_shape.shape = floor_box
	floor_body.add_child(floor_shape)
	add_child(floor_body)

	# Broad paved avenues with raised sidewalks, rather than thin isolated road tiles.
	_add_box(Vector3(0,0.015,0),Vector3(32,0.10,2.0),Color(0.23,0.27,0.31))
	_add_box(Vector3(0,0.016,0),Vector3(2.0,0.105,32),Color(0.23,0.27,0.31))
	for side_offset in [-1.22,1.22]:
		_add_box(Vector3(0,0.07,side_offset),Vector3(32,0.12,0.36),Color(0.72,0.73,0.68))
		_add_box(Vector3(side_offset,0.071,0),Vector3(0.36,0.12,32),Color(0.72,0.73,0.68))
	# Dashed center lines and crosswalk markings.
	for lane in range(-14,15,3):
		_add_box(Vector3(float(lane),0.078,0),Vector3(1.25,0.025,0.075),Color(0.96,0.88,0.57))
		_add_box(Vector3(0,0.079,float(lane)),Vector3(0.075,0.025,1.25),Color(0.96,0.88,0.57))
	for stripe in range(-3,4):
		_add_box(Vector3(float(stripe)*0.24,0.09,1.52),Vector3(0.12,0.025,0.62),Color(0.96,0.96,0.91))
		_add_box(Vector3(1.52,0.09,float(stripe)*0.24),Vector3(0.62,0.025,0.12),Color(0.96,0.96,0.91))
	# Green pocket parks in the four city blocks.
	for park_x in [-7.0,7.0]:
		for park_z in [-7.0,7.0]:
			_add_box(Vector3(park_x,0.045,park_z),Vector3(4.2,0.08,4.2),Color(0.29,0.52,0.30))
	_create_city_decorations()
	_create_city_ambience()

func _create_city_decorations() -> void:
	for node in decoration_nodes:
		if is_instance_valid(node):
			node.queue_free()
	decoration_nodes.clear()
	# Trees around the outer city blocks.
	for z in [-13.0,-9.0,-5.0,5.0,9.0,13.0]:
		for x in [-13.0,13.0]:
			_create_tree(Vector3(x,0,z))
	for x in [-9.0,-5.0,5.0,9.0]:
		for z in [-13.0,13.0]:
			_create_tree(Vector3(x,0,z))
	# Lamps beside the main north-south and east-west roads.
	for i in range(-6,7,2):
		_create_street_light(Vector3(-1.35,0,float(i)*2.0))
		_create_street_light(Vector3(1.35,0,float(i)*2.0))
		_create_street_light(Vector3(float(i)*2.0,0,-1.35))
		_create_street_light(Vector3(float(i)*2.0,0,1.35))

func _create_tree(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	decoration_nodes.append(root)
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.10
	trunk_mesh.bottom_radius = 0.16
	trunk_mesh.height = 1.0
	trunk.mesh = trunk_mesh
	trunk.position.y = 0.5
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.34,0.20,0.12)
	trunk.material_override = bark
	root.add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 0.62
	crown_mesh.height = 1.25
	crown.mesh = crown_mesh
	crown.position.y = 1.35
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.16,0.43,0.22)
	crown.material_override = leaves
	root.add_child(crown)

func _create_street_light(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	decoration_nodes.append(root)
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.035
	pole_mesh.bottom_radius = 0.055
	pole_mesh.height = 2.0
	pole.mesh = pole_mesh
	pole.position.y = 1.0
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.16,0.18,0.20)
	pole.material_override = metal
	root.add_child(pole)
	var lamp := MeshInstance3D.new()
	var lamp_mesh := SphereMesh.new()
	lamp_mesh.radius = 0.16
	lamp_mesh.height = 0.22
	lamp.mesh = lamp_mesh
	lamp.position = Vector3(0,2.0,0)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0,0.88,0.55)
	glow.emission_enabled = true
	glow.emission = Color(1.0,0.72,0.30)
	glow.emission_energy_multiplier = 0.7
	lamp.material_override = glow
	root.add_child(lamp)



func _create_city_ambience() -> void:
	for actor in citizen_actors:
		if is_instance_valid(actor):
			actor.queue_free()
	citizen_actors.clear()
	for actor in traffic_actors:
		if is_instance_valid(actor):
			actor.queue_free()
	traffic_actors.clear()
	# Small low-poly pedestrians walk around the central blocks.
	var citizen_colors := [Color(0.92,0.46,0.30),Color(0.25,0.48,0.82),Color(0.91,0.76,0.30),Color(0.40,0.72,0.54),Color(0.68,0.46,0.78)]
	for i in range(10):
		var citizen := Node3D.new()
		add_child(citizen)
		var body := MeshInstance3D.new()
		var body_mesh := CapsuleMesh.new()
		body_mesh.radius = 0.13
		body_mesh.height = 0.62
		body.mesh = body_mesh
		body.position.y = 0.43
		var body_mat := StandardMaterial3D.new()
		body_mat.albedo_color = citizen_colors[i % citizen_colors.size()]
		body.material_override = body_mat
		citizen.add_child(body)
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.12
		head_mesh.height = 0.24
		head.mesh = head_mesh
		head.position.y = 0.86
		var skin := StandardMaterial3D.new()
		skin.albedo_color = Color(0.78,0.57,0.42)
		head.material_override = skin
		citizen.add_child(head)
		var lane := -1.0 if i % 2 == 0 else 1.0
		var axis := Vector3.FORWARD if i % 4 < 2 else Vector3.RIGHT
		var offset := float(i % 5) * 5.2 - 10.4
		if axis == Vector3.FORWARD:
			citizen.position = Vector3(lane * 1.58,0,offset)
		else:
			citizen.position = Vector3(offset,0,lane * 1.58)
		citizen_actors.append({"node":citizen,"axis":axis,"speed":(0.65 + float(i % 3)*0.16) * (1.0 if i % 2 == 0 else -1.0),"phase":float(i)})
	# A few compact cars circulate slowly along the two main avenues.
	var car_colors := [Color(0.88,0.28,0.22),Color(0.20,0.46,0.82),Color(0.92,0.88,0.72),Color(0.22,0.25,0.29)]
	for i in range(4):
		var car := Node3D.new()
		add_child(car)
		var along_z := i % 2 == 0
		var lane := -0.58 if i < 2 else 0.58
		var body_size := Vector3(0.62,0.30,1.08) if along_z else Vector3(1.08,0.30,0.62)
		_add_child_box(car,Vector3(0,0.30,0),body_size,car_colors[i])
		var cabin_size := Vector3(0.48,0.27,0.54) if along_z else Vector3(0.54,0.27,0.48)
		_add_child_box(car,Vector3(0,0.56,-0.05),cabin_size,Color(0.48,0.72,0.82))
		for side in [-1.0,1.0]:
			for end in [-1.0,1.0]:
				var wheel := MeshInstance3D.new()
				var wheel_mesh := CylinderMesh.new()
				wheel_mesh.top_radius = 0.105
				wheel_mesh.bottom_radius = 0.105
				wheel_mesh.height = 0.09
				wheel.mesh = wheel_mesh
				wheel.rotation_degrees.z = 90
				wheel.position = Vector3(side*0.32,0.16,end*0.34) if along_z else Vector3(end*0.34,0.16,side*0.32)
				var rubber := StandardMaterial3D.new()
				rubber.albedo_color = Color(0.08,0.09,0.10)
				wheel.material_override = rubber
				car.add_child(wheel)
		var axis := Vector3.FORWARD if along_z else Vector3.RIGHT
		if along_z:
			car.position = Vector3(lane,0,float(i)*7.0-10.5)
		else:
			car.position = Vector3(float(i)*4.5-6.75,0,lane)
		traffic_actors.append({"node":car,"axis":axis,"speed":(2.2 + float(i % 2)*0.45) * (1.0 if i % 2 == 0 else -1.0),"along_z":along_z})

func _update_city_ambience(delta: float) -> void:
	ambience_clock += delta
	for actor in citizen_actors:
		var node: Node3D = actor["node"]
		if not is_instance_valid(node):
			continue
		var axis: Vector3 = actor["axis"]
		node.position += axis * float(actor["speed"]) * delta
		if axis == Vector3.FORWARD:
			if node.position.z > 14.0:
				node.position.z = -14.0
			elif node.position.z < -14.0:
				node.position.z = 14.0
		else:
			if node.position.x > 14.0:
				node.position.x = -14.0
			elif node.position.x < -14.0:
				node.position.x = 14.0
		var body := node.get_child(0) as Node3D
		if is_instance_valid(body):
			body.position.y = 0.43 + sin(ambience_clock*7.0 + float(actor["phase"])) * 0.035
	for actor in traffic_actors:
		var node: Node3D = actor["node"]
		if not is_instance_valid(node):
			continue
		var axis: Vector3 = actor["axis"]
		node.position += axis * float(actor["speed"]) * delta
		if bool(actor["along_z"]):
			if node.position.z > 16.0:
				node.position.z = -16.0
			elif node.position.z < -16.0:
				node.position.z = 16.0
		else:
			if node.position.x > 16.0:
				node.position.x = -16.0
			elif node.position.x < -16.0:
				node.position.x = 16.0

func _create_building(pos: Vector3, height: float, tint: Color, building_level: int, business_id: String = "shop") -> Node3D:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	var base_color := tint.darkened(0.18)
	_add_child_box(root,Vector3(0,0.12,0),Vector3(1.58,0.24,1.58),Color(0.24,0.27,0.29))
	_add_child_box(root,Vector3(0,height/2.0+0.12,0),Vector3(1.38,height,1.38),tint)
	var roof_color := tint.darkened(0.30)
	_add_child_box(root,Vector3(0,height+0.20,0),Vector3(1.52,0.16,1.52),roof_color)
	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = Color(0.48,0.78,0.91)
	window_material.metallic = 0.12
	window_material.roughness = 0.18
	for floor_index in range(maxi(1,int(height/0.62))):
		var y := 0.42 + float(floor_index)*0.62
		if y < height:
			for side_index in range(2):
				var x := -0.34 + float(side_index)*0.68
				_add_child_box(root,Vector3(x,y,0.705),Vector3(0.25,0.30,0.035),Color(0.48,0.78,0.91))
				_add_child_box(root,Vector3(0.705,y,x),Vector3(0.035,0.30,0.25),Color(0.48,0.78,0.91))
	# A visible shopfront, entrance and business sign make each plot read as a real venue.
	var sign_color := Color(0.96,0.66,0.20)
	match business_id:
		"cafe", "restaurant", "hotel":
			sign_color = Color(0.91,0.36,0.24)
		"office", "bank", "university", "tech_campus":
			sign_color = Color(0.20,0.53,0.82)
		"hospital", "pharmacy":
			sign_color = Color(0.20,0.70,0.63)
		"farm", "supermarket":
			sign_color = Color(0.28,0.67,0.36)
	_add_child_box(root,Vector3(-0.30,0.48,0.714),Vector3(0.58,0.62,0.045),Color(0.20,0.34,0.42))
	_add_child_box(root,Vector3(0.34,0.53,0.72),Vector3(0.42,0.70,0.05),Color(0.68,0.86,0.91))
	_add_child_box(root,Vector3(0,height*0.72,0.76),Vector3(1.42,0.20,0.28),sign_color)
	_add_child_box(root,Vector3(0,height*0.72+0.16,0.76),Vector3(1.50,0.07,0.32),Color(0.96,0.91,0.76))
	if building_level >= 3:
		_add_child_box(root,Vector3(0,height+0.40,0),Vector3(0.62,0.24,0.62),roof_color.lightened(0.18))
	if building_level >= 5:
		_add_child_box(root,Vector3(0,height+0.57,0),Vector3(0.20,0.16,0.20),Color(0.92,0.79,0.36))
	return root

func _add_child_box(parent: Node3D, pos: Vector3, dimensions: Vector3, tint: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	node.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.82
	node.material_override = material
	parent.add_child(node)
	return node

func _update_camera() -> void:
	if not is_instance_valid(world_camera):
		return
	var offset := Vector3(1,0.82,1).normalized() * camera_distance
	world_camera.position = camera_target + offset
	world_camera.look_at(camera_target,Vector3.UP)

func _add_box(pos: Vector3, dimensions: Vector3, tint: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	node.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	node.material_override = material
	add_child(node)
	return node

func _refresh_city() -> void:
	for node in building_nodes:
		if is_instance_valid(node):
			node.queue_free()
	building_nodes.clear()
	var city_businesses := []
	for i in range(GameState.businesses.size()):
		var item: Dictionary = GameState.businesses[i]
		if int(item.get("city",0)) == GameState.current_city:
			city_businesses.append({"index":i,"data":item})
	for local_index in range(city_businesses.size()):
		var entry: Dictionary = city_businesses[local_index]
		var item: Dictionary = entry["data"]
		var data := GameState.get_business_data(str(item.get("id","shop")))
		var x := float(item.get("x",-6.0 + float(local_index % 6) * 2.4))
		var z := float(item.get("z",-5.0 + float(local_index / 6) * 2.7))
		var height := 0.9 + float(item.get("level",1))*0.32
		var tint: Color = data.get("color",Color(0.4,0.6,0.8))
		var building := _create_building(Vector3(x,0,z),height,tint,int(item.get("level",1)),str(item.get("id","shop")))
		building_nodes.append(building)
	_refresh_business_buttons()


func _setup_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	ui_layer.add_child(root)

	var top := PanelContainer.new()
	top.name = "TopHud"
	top.anchor_left = 0.025
	top.anchor_top = 0.015
	top.anchor_right = 0.975
	top.offset_bottom = 116
	top.add_theme_stylebox_override("panel", _make_panel_style(Color(0.035,0.09,0.15,0.94), Color(0.20,0.58,0.78,0.9), 18))
	root.add_child(top)
	var stats := VBoxContainer.new()
	stats.add_theme_constant_override("separation", 3)
	top.add_child(stats)
	var headline := HBoxContainer.new()
	headline.add_theme_constant_override("separation", 14)
	stats.add_child(headline)
	money_label = Label.new()
	income_label = Label.new()
	for label in [money_label,income_label]:
		label.add_theme_font_size_override("font_size", 18)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		headline.add_child(label)
	var detail_row := HBoxContainer.new()
	detail_row.add_theme_constant_override("separation", 12)
	stats.add_child(detail_row)
	level_label = Label.new()
	employee_label = Label.new()
	city_label = Label.new()
	for label in [level_label,employee_label,city_label]:
		label.add_theme_font_size_override("font_size", 14)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		detail_row.add_child(label)

	catalog_panel = PanelContainer.new()
	catalog_panel.name = "BuildCatalog"
	catalog_panel.anchor_left = 0.025
	catalog_panel.anchor_top = 0.16
	catalog_panel.anchor_right = 0.68
	catalog_panel.anchor_bottom = 0.73
	catalog_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.035,0.08,0.13,0.97), Color(0.18,0.52,0.72,0.9), 16))
	root.add_child(catalog_panel)
	catalog_panel.visible = false
	var side_col := VBoxContainer.new()
	side_col.add_theme_constant_override("separation", 7)
	catalog_panel.add_child(side_col)
	var title := Label.new()
	title.text = GameState.get_text("CHOOSE A BUSINESS","ব্যবসা নির্বাচন করুন")
	title.add_theme_font_size_override("font_size", 19)
	side_col.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_col.add_child(scroll)
	business_list = VBoxContainer.new()
	business_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(business_list)

	var dock := PanelContainer.new()
	dock.name = "ActionDock"
	dock.anchor_left = 0.025
	dock.anchor_right = 0.975
	dock.anchor_top = 0.755
	dock.anchor_bottom = 0.985
	dock.add_theme_stylebox_override("panel", _make_panel_style(Color(0.035,0.075,0.12,0.96), Color(0.16,0.43,0.62,0.9), 18))
	root.add_child(dock)
	var actions := GridContainer.new()
	actions.columns = 4
	actions.add_theme_constant_override("h_separation", 6)
	actions.add_theme_constant_override("v_separation", 6)
	dock.add_child(actions)
	_add_action_button(actions,"Build business","🏗 Build",_toggle_build_catalog)
	_add_action_button(actions,"Upgrade selected","⬆ Upgrade",_on_upgrade_pressed)
	_add_action_button(actions,"Hire employee","👤 Hire",_on_hire_pressed)
	_add_action_button(actions,"Assign staff","📋 Assign",_on_assign_pressed)
	_add_action_button(actions,"Staff roster","👥 Staff",_on_staff_roster_pressed)
	_add_action_button(actions,"Train employee","🎓 Train",_on_train_pressed)
	_add_action_button(actions,"Promote employee","⭐ Promote",_on_promote_pressed)
	_add_action_button(actions,"Change employee role","🔁 Role",_on_change_role_pressed)
	_add_action_button(actions,"Dismiss employee","🗑 Dismiss",_on_dismiss_employee_pressed)
	_add_action_button(actions,"City overview","🌆 Cities",_on_city_overview_pressed)
	_add_action_button(actions,"Unlock next city","🔓 Unlock",_on_city_pressed)
	_add_action_button(actions,"Change language","বাংলা / EN",_on_language_pressed)
	_add_action_button(actions,"Select business","Select Biz",_on_select_business_pressed)
	_add_action_button(actions,"Previous city","Prev City",_on_previous_city_pressed)

	status_label = Label.new()
	status_label.anchor_left = 0.04
	status_label.anchor_top = 0.135
	status_label.anchor_right = 0.96
	status_label.offset_bottom = 34
	status_label.add_theme_font_size_override("font_size", 14)
	status_label.add_theme_color_override("font_color", Color(1.0,0.94,0.72))
	root.add_child(status_label)
	_refresh_business_buttons()

func _make_panel_style(fill: Color, border_color: Color, corner: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border_color
	style.set_border_width_all(2)
	style.set_corner_radius_all(corner)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	return style


func _add_action_button(parent: Container, accessible_name: String, caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.name = accessible_name.replace(" ","")
	button.text = caption
	button.custom_minimum_size = Vector2(70,44)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 13)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.10,0.27,0.39,0.98)
	normal.border_color = Color(0.24,0.63,0.78,0.95)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(10)
	normal.content_margin_left = 3
	normal.content_margin_right = 3
	button.add_theme_stylebox_override("normal",normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.14,0.38,0.52,1.0)
	button.add_theme_stylebox_override("hover",hover)
	button.pressed.connect(callback)
	parent.add_child(button)

func _toggle_build_catalog() -> void:
	if is_instance_valid(catalog_panel):
		catalog_panel.visible = not catalog_panel.visible

func _refresh_business_buttons() -> void:
	if not is_instance_valid(business_list):
		return
	for child in business_list.get_children():
		child.queue_free()
	for data in GameState.BUSINESS_CATALOG:
		var button := Button.new()
		var name := GameState.get_text(str(data["en"]),str(data["bn"]))
		button.text = name + "  |  $" + str(int(data["cost"]))
		button.custom_minimum_size = Vector2(260,48)
		button.pressed.connect(_on_build_pressed.bind(str(data["id"])))
		business_list.add_child(button)

func _on_build_pressed(id: String) -> void:
	selected_build_id = id
	var data := GameState.get_business_data(id)
	status_label.text = GameState.get_text("Selected ","নির্বাচিত: ") + GameState.get_text(str(data["en"]),str(data["bn"])) + GameState.get_text(" — tap an empty place to build"," — জায়গায় ট্যাপ করে তৈরি করুন")

func _on_upgrade_pressed() -> void:
	if selected_business < 0:
		for i in range(GameState.businesses.size()-1,-1,-1):
			if int(GameState.businesses[i].get("city",0)) == GameState.current_city:
				selected_business = i
				break
	var ok := GameState.upgrade_business(selected_business)
	status_label.text = GameState.get_text("Upgrade complete","আপগ্রেড সম্পন্ন") if ok else GameState.get_text("Select a business / need more money","ব্যবসা নির্বাচন করুন / টাকা কম")
	_refresh_city()
	_refresh_ui()

func _on_hire_pressed() -> void:
	var ok := GameState.hire_employee()
	status_label.text = GameState.get_text("Employee hired","কর্মচারী নিয়োগ হয়েছে") if ok else GameState.get_text("Not enough money","পর্যাপ্ত টাকা নেই")
	_refresh_ui()

func _on_assign_pressed() -> void:
	if GameState.employees.is_empty() or GameState.businesses.is_empty():
		status_label.text = GameState.get_text("Hire staff and build a business first","আগে কর্মচারী নিয়োগ ও ব্যবসা তৈরি করুন")
		return
	GameState.selected_employee = posmod(GameState.selected_employee,GameState.employees.size())
	var target := selected_business
	if target < 0 or target >= GameState.businesses.size() or int(GameState.businesses[target].get("city",0)) != GameState.current_city:
		target = -1
		for i in range(GameState.businesses.size()-1,-1,-1):
			if int(GameState.businesses[i].get("city",0)) == GameState.current_city:
				target = i
				break
	if target < 0:
		status_label.text = GameState.get_text("Build a business in this city first","এই শহরে আগে ব্যবসা তৈরি করুন")
	elif GameState.assign_employee(GameState.selected_employee,target):
		var capacity := GameState.get_business_staff_capacity(target)
		var staff_now := int(GameState.businesses[target].get("staff",0))
		status_label.text = GameState.get_text("Employee assigned • Staff ","কর্মী দায়িত্ব পেয়েছে • কর্মী ") + str(staff_now) + "/" + str(capacity)
		GameState.selected_employee = (GameState.selected_employee+1)%GameState.employees.size()
	else:
		var selected_emp: Dictionary = GameState.employees[GameState.selected_employee]
		var manager_exists := false
		if str(selected_emp.get("role","Worker")) == "Manager":
			for other_index in range(GameState.employees.size()):
				if other_index == GameState.selected_employee:
					continue
				var other: Dictionary = GameState.employees[other_index]
				if int(other.get("business",-1)) == target and str(other.get("role","Worker")) == "Manager":
					manager_exists = true
					break
		if manager_exists:
			status_label.text = GameState.get_text("This business already has a Manager","এই ব্যবসায় ইতিমধ্যে একজন Manager আছেন")
		elif int(GameState.businesses[target].get("staff",0)) >= GameState.get_business_staff_capacity(target):
			status_label.text = GameState.get_text("Staff capacity reached • Upgrade the business","কর্মী ধারণক্ষমতা পূর্ণ • ব্যবসা Upgrade করুন")
		else:
			status_label.text = GameState.get_text("Employee is already assigned here","কর্মচারী ইতিমধ্যে এখানে দায়িত্বে আছেন")
	_refresh_ui()

func _on_train_pressed() -> void:
	if GameState.employees.is_empty():
		status_label.text = GameState.get_text("Hire an employee first","আগে কর্মচারী নিয়োগ করুন")
		return
	var index := posmod(GameState.selected_employee,GameState.employees.size())
	status_label.text = GameState.get_text("Training complete","প্রশিক্ষণ সম্পন্ন") if GameState.train_employee(index) else GameState.get_text("Not enough money","পর্যাপ্ত টাকা নেই")
	_refresh_ui()

func _on_promote_pressed() -> void:
	if GameState.employees.is_empty():
		status_label.text = GameState.get_text("Hire an employee first","আগে কর্মচারী নিয়োগ করুন")
		return
	var index := posmod(GameState.selected_employee,GameState.employees.size())
	status_label.text = GameState.get_text("Employee promoted","কর্মচারীর পদোন্নতি হয়েছে") if GameState.promote_employee(index) else GameState.get_text("Not enough money","পর্যাপ্ত টাকা নেই")
	_refresh_ui()

func _on_change_role_pressed() -> void:
	if GameState.employees.is_empty():
		status_label.text = GameState.get_text("Hire an employee first","আগে কর্মচারী নিয়োগ করুন")
		return
	var index := posmod(GameState.selected_employee,GameState.employees.size())
	var emp: Dictionary = GameState.employees[index]
	var employee_level := int(emp.get("level",1))
	var available_roles: Array[String] = ["Worker"]
	if employee_level >= 2:
		available_roles.append("Senior Worker")
	if employee_level >= 3:
		available_roles.append("Supervisor")
	if employee_level >= 5:
		available_roles.append("Manager")
	var current_role := str(emp.get("role","Worker"))
	var current_index := available_roles.find(current_role)
	var next_role := available_roles[(current_index + 1) % available_roles.size()]
	var ok := GameState.change_employee_role(index,next_role)
	if ok:
		status_label.text = GameState.get_text("Role changed to ","পদ পরিবর্তন হয়েছে: ") + next_role
	else:
		status_label.text = GameState.get_text("Not enough money or role unavailable","টাকা কম অথবা এই পদ এখনো পাওয়া যায়নি")
	_refresh_ui()

func _on_dismiss_employee_pressed() -> void:
	if GameState.employees.is_empty():
		status_label.text = GameState.get_text("No employee to dismiss","বরখাস্ত করার মতো কর্মচারী নেই")
		return
	var index := clampi(GameState.selected_employee,0,GameState.employees.size()-1)
	var employee_name := str(GameState.employees[index].get("name","Employee"))
	if GameState.fire_employee(index):
		status_label.text = GameState.get_text("Dismissed: ","বরখাস্ত করা হয়েছে: ") + employee_name
	else:
		status_label.text = GameState.get_text("Could not dismiss employee","কর্মচারী বরখাস্ত করা যায়নি")
	_refresh_ui()

func _on_city_pressed() -> void:
	var ok := GameState.unlock_next_city()
	status_label.text = GameState.get_text("New city unlocked!","নতুন শহর আনলক হয়েছে!") if ok else GameState.get_text("Reach required level and save enough money","প্রয়োজনীয় Level ও টাকা অর্জন করুন")
	_refresh_ui()

func _on_select_business_pressed() -> void:
	var owned: Array[int] = []
	for i in range(GameState.businesses.size()):
		if int(GameState.businesses[i].get("city",0)) == GameState.current_city:
			owned.append(i)
	if owned.is_empty():
		status_label.text = GameState.get_text("Build a business first","আগে ব্যবসা তৈরি করুন")
		return
	var current_position := owned.find(selected_business)
	selected_business = owned[(current_position + 1) % owned.size()]
	var item: Dictionary = GameState.businesses[selected_business]
	var data := GameState.get_business_data(str(item.get("id","shop")))
	status_label.text = GameState.get_text("Selected: ","নির্বাচিত: ") + GameState.get_text(str(data.get("en","Business")),str(data.get("bn","ব্যবসা")))

func _on_next_employee_pressed() -> void:
	if GameState.employees.is_empty():
		status_label.text = GameState.get_text("No employees","কোনো কর্মচারী নেই")
		return
	GameState.selected_employee = (GameState.selected_employee + 1) % GameState.employees.size()
	var emp: Dictionary = GameState.employees[GameState.selected_employee]
	status_label.text = str(emp.get("name","Employee")) + " | " + _get_employee_role_text(str(emp.get("role","Worker"))) + " | Lv " + str(emp.get("level",1)) + " | Skill " + str(emp.get("skill",1))

func _on_fire_employee_pressed() -> void:
	if GameState.employees.is_empty():
		status_label.text = GameState.get_text("No employees to dismiss","বরখাস্ত করার কর্মচারী নেই")
		return
	var index := mini(GameState.selected_employee,GameState.employees.size()-1)
	GameState.fire_employee(index)
	GameState.selected_employee = mini(index, maxi(0,GameState.employees.size()-1))
	status_label.text = GameState.get_text("Employee dismissed","কর্মচারী বরখাস্ত হয়েছে")
	_refresh_ui()

func _on_previous_city_pressed() -> void:
	if GameState.current_city <= 0:
		status_label.text = GameState.get_text("This is your first city","এটাই প্রথম শহর")
		return
	GameState.switch_city(GameState.current_city-1)
	selected_business = -1
	_refresh_city()
	_refresh_ui()

func _on_language_pressed() -> void:
	GameState.language = "bn" if GameState.language == "en" else "en"
	GameState.save_game()
	GameState.language_changed.emit()
	_refresh_business_buttons()
	_refresh_ui()


func _refresh_ui() -> void:
	if not is_instance_valid(money_label):
		return
	money_label.text = "💰 " + GameState.get_text("$","$") + _format_cash(GameState.money)
	var chain_units := GameState.get_supply_chain_units(GameState.current_city)
	var chain_text := ""
	if chain_units > 0:
		chain_text = GameState.get_text("  • Supply ","  • সরবরাহ ") + str(chain_units) + " (+" + str(chain_units * 8) + "%)"
	income_label.text = "↗ " + _format_cash(GameState.total_income_per_second) + "/s" + chain_text
	level_label.text = "⭐ Lv " + str(GameState.level) + "  XP " + str(int(GameState.experience))
	employee_label.text = "👥 " + str(GameState.employees.size())
	var city: Dictionary = GameState.CITIES[GameState.current_city]
	city_label.text = "🌆 " + GameState.get_text(str(city["name_en"]),str(city["name_bn"]))

func _format_cash(value: float) -> String:
	if value >= 1000000000.0:
		return str(snappedf(value/1000000000.0,0.1)) + "B"
	if value >= 1000000.0:
		return str(snappedf(value/1000000.0,0.1)) + "M"
	if value >= 10000.0:
		return str(snappedf(value/1000.0,0.1)) + "K"
	return str(int(value))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_start = event.position
			touch_dragged = false
		elif not touch_dragged:
			_try_place_at(event.position)
	elif event is InputEventScreenDrag:
		if event.position.distance_to(touch_start) > 8.0:
			touch_dragged = true
			_pan_camera(event.relative)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				mouse_start = event.position
				touch_dragged = false
			elif not touch_dragged:
				_try_place_at(event.position)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_camera(-2.0)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_camera(2.0)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if event.position.distance_to(mouse_start) > 8.0:
			touch_dragged = true
			_pan_camera(event.relative)
	elif event is InputEventMagnifyGesture:
		camera_distance = clampf(camera_distance / event.factor,12.0,42.0)
		_update_camera()

func _pan_camera(relative: Vector2) -> void:
	if not is_instance_valid(world_camera):
		return
	var right := world_camera.global_transform.basis.x
	var forward := -world_camera.global_transform.basis.z
	right.y = 0.0
	forward.y = 0.0
	right = right.normalized()
	forward = forward.normalized()
	camera_target += (-right*relative.x + forward*relative.y) * 0.035
	camera_target.x = clampf(camera_target.x,-12.0,12.0)
	camera_target.z = clampf(camera_target.z,-12.0,12.0)
	_update_camera()

func _zoom_camera(amount: float) -> void:
	camera_distance = clampf(camera_distance+amount,12.0,42.0)
	_update_camera()

func _try_place_at(screen_position: Vector2) -> void:
	if selected_build_id.is_empty():
		return
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var origin := camera.project_ray_origin(screen_position)
	var direction := camera.project_ray_normal(screen_position)
	var query := PhysicsRayQueryParameters3D.create(origin,origin + direction * 200.0)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var point: Vector3 = hit["position"]
	var place := Vector2(snappedf(point.x,1.5),snappedf(point.z,1.5))
	if GameState.build_business(selected_build_id,place):
		status_label.text = GameState.get_text("Business built at selected location","নির্বাচিত স্থানে ব্যবসা তৈরি হয়েছে")
		selected_business = GameState.businesses.size()-1
		selected_build_id = ""
		_refresh_city()
		_refresh_ui()
	else:
		status_label.text = GameState.get_text("Invalid plot or not enough money","জায়গাটি ব্যবহারযোগ্য নয় অথবা টাকা কম")

func _on_city_overview_pressed() -> void:
	var popup := PopupPanel.new()
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation",8)
	popup.add_child(list)
	var heading := Label.new()
	heading.text = GameState.get_text("CITY OVERVIEW","শহরের তালিকা")
	list.add_child(heading)
	for city_index in range(GameState.CITIES.size()):
		var city: Dictionary = GameState.CITIES[city_index]
		var unlocked := city_index <= GameState.highest_unlocked_city
		var city_name := GameState.get_text(str(city["name_en"]),str(city["name_bn"]))
		var state_text := GameState.get_text("Unlocked","আনলক") if unlocked else GameState.get_text("Locked","বন্ধ")
		var city_button := Button.new()
		city_button.text = city_name + " — " + state_text
		city_button.disabled = not unlocked
		city_button.custom_minimum_size = Vector2(280,44)
		city_button.pressed.connect(_on_city_overview_select.bind(city_index,popup))
		list.add_child(city_button)
	ui_layer.add_child(popup)
	popup.popup_centered(Vector2i(330,380))

func _on_city_overview_select(city_index: int, popup: PopupPanel) -> void:
	if GameState.switch_city(city_index):
		selected_business = -1
		_refresh_city()
		_refresh_ui()
		status_label.text = GameState.get_text("City changed","শহর পরিবর্তন হয়েছে")
	popup.queue_free()

func _on_staff_roster_pressed() -> void:
	var popup := PopupPanel.new()
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation",8)
	popup.add_child(panel)
	var heading := Label.new()
	heading.text = GameState.get_text("EMPLOYEE ROSTER","কর্মচারী তালিকা")
	panel.add_child(heading)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(380,360)
	panel.add_child(scroll)
	var roster := VBoxContainer.new()
	roster.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(roster)
	if GameState.employees.is_empty():
		var empty_label := Label.new()
		empty_label.text = GameState.get_text("No employees hired yet","এখনো কোনো কর্মচারী নিয়োগ করা হয়নি")
		roster.add_child(empty_label)
	else:
		for employee_index in range(GameState.employees.size()):
			var emp: Dictionary = GameState.employees[employee_index]
			var assigned_text := GameState.get_text("Unassigned","দায়িত্ব নেই")
			var business_index := int(emp.get("business",-1))
			if business_index >= 0 and business_index < GameState.businesses.size():
				var business: Dictionary = GameState.businesses[business_index]
				var business_data := GameState.get_business_data(str(business.get("id","")))
				assigned_text = GameState.get_text(str(business_data.get("en","Business")),str(business_data.get("bn","ব্যবসা")))
			var details := str(emp.get("name","Employee")) + " | " + _get_employee_role_text(str(emp.get("role","Worker"))) + " | Lv " + str(emp.get("level",1)) + " | Skill " + str(emp.get("skill",1)) + " | Perf " + str(emp.get("performance",50)) + "% | $" + str(snappedf(float(emp.get("salary",0.0)),0.1)) + "/s | " + assigned_text
			var employee_button := Button.new()
			employee_button.text = details
			employee_button.custom_minimum_size = Vector2(360,54)
			employee_button.pressed.connect(_on_staff_roster_select.bind(employee_index,popup))
			roster.add_child(employee_button)
	ui_layer.add_child(popup)
	popup.popup_centered(Vector2i(430,480))

func _on_staff_roster_select(employee_index: int, popup: PopupPanel) -> void:
	if employee_index >= 0 and employee_index < GameState.employees.size():
		GameState.selected_employee = employee_index
		var emp: Dictionary = GameState.employees[employee_index]
		status_label.text = str(emp.get("name","Employee")) + " | " + _get_employee_role_text(str(emp.get("role","Worker"))) + " | Lv " + str(emp.get("level",1)) + " | Skill " + str(emp.get("skill",1))
	popup.queue_free()

func _get_employee_role_text(role: String) -> String:
	match role:
		"Senior Worker":
			return GameState.get_text("Senior Worker","জ্যেষ্ঠ কর্মী")
		"Supervisor":
			return GameState.get_text("Supervisor","তত্ত্বাবধায়ক")
		"Manager":
			return GameState.get_text("Manager","ব্যবস্থাপক")
		_:
			return GameState.get_text("Worker","কর্মী")
