extends SceneTree

func _initialize() -> void:
	var state_script = load("res://scripts/game_state.gd")
	assert(state_script != null, "GameState script must load")
	var state = state_script.new()
	state.businesses = [
		{"id":"shop","city":0,"level":1,"income":18.0,"staff":0,"x":3.0,"z":3.0},
		{"id":"cafe","city":0,"level":1,"income":29.0,"staff":0,"x":6.0,"z":3.0}
	]
	state.employees = [
		{"name":"Worker A","level":1,"skill":1,"salary":8.0,"business":-1,"role":"Worker","performance":50},
		{"name":"Manager A","level":5,"skill":1,"salary":20.0,"business":-1,"role":"Manager","performance":50},
		{"name":"Manager B","level":5,"skill":1,"salary":20.0,"business":-1,"role":"Manager"},
		{"name":"Worker B","level":1,"skill":1,"salary":8.0,"business":-1,"role":"Worker"},
		{"name":"Worker C","level":1,"skill":1,"salary":8.0,"business":-1,"role":"Worker"}
	]
	assert(state.get_business_staff_capacity(0) == 3, "Level 1 business should support 3 staff")
	assert(int(state.employees[0].get("performance",50)) == 50, "Employee default performance should be 50")
	assert(state.assign_employee(0, 0), "First employee assignment should succeed")
	assert(not state.assign_employee(0, 0), "Duplicate assignment to the same business must fail")
	assert(state.assign_employee(1, 0), "First Manager assignment should succeed")
	assert(not state.assign_employee(2, 0), "A business must reject a second Manager")
	assert(state.assign_employee(3, 0), "Business should accept staff up to capacity")
	assert(not state.assign_employee(4, 0), "Business must reject staff above capacity")
	assert(int(state.businesses[0]["staff"]) == 3, "Staff count must remain consistent")
	state.businesses[0]["level"] = 2
	assert(state.get_business_staff_capacity(0) == 4, "Upgrading should increase staff capacity")
	assert(state.assign_employee(4, 0), "Upgraded business should accept one more employee")
	assert(int(state.businesses[0]["staff"]) == 4, "Upgraded staff count must be consistent")
	assert(state.hire_employee(), "Hiring should succeed with sufficient starting money")
	var new_employee_index: int = state.employees.size() - 1
	assert(int(state.employees[new_employee_index].get("performance", -1)) == 50, "New hires must start at 50% performance")
	assert(state.train_employee(new_employee_index), "Training should succeed with sufficient money")
	assert(int(state.employees[new_employee_index]["performance"]) == 55, "Training should add 5 performance points")
	assert(state.promote_employee(new_employee_index), "Promotion should succeed with sufficient money")
	assert(int(state.employees[new_employee_index]["performance"]) == 58, "Promotion should add 3 performance points")
	print("PASS: staff capacity, manager uniqueness, upgrade capacity, hiring baseline, training and promotion performance")
	quit(0)
