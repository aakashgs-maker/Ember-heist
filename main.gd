extends Node2D
 
const SIZE := Vector2(1152, 648)
const TARGET := 10
 
var player := SIZE / 2
var speed := 300.0
var orbs: Array[Vector2] = []
var enemies: Array[Dictionary] = []
var score := 0
var state := "play"
var score_label: Label
var msg_label: Label
 
func _ready():
	randomize()
	score_label = Label.new()
	score_label.position = Vector2(16, 12)
	score_label.add_theme_font_size_override("font_size", 28)
	add_child(score_label)
	msg_label = Label.new()
	msg_label.position = Vector2(300, 270)
	msg_label.add_theme_font_size_override("font_size", 48)
	add_child(msg_label)
	reset_game()
 
func reset_game():
	score = 0
	state = "play"
	msg_label.text = ""
	player = SIZE / 2
	orbs.clear()
	enemies.clear()
	for i in TARGET:
		orbs.append(Vector2(randf_range(40, SIZE.x - 40), randf_range(40, SIZE.y - 40)))
	for i in 3:
		enemies.append({"pos": Vector2(randf_range(0, SIZE.x), 0.0), "speed": 110.0 + i * 25.0})
	update_ui()
 
func update_ui():
	score_label.text = "Orbs: %d / %d" % [score, TARGET]
 
func _process(delta):
	if state != "play":
		if Input.is_action_just_pressed("ui_accept"):
			reset_game()
		queue_redraw()
		return
 
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	player += dir * speed * delta
	player = player.clamp(Vector2(15, 15), SIZE - Vector2(15, 15))
 
	for o in orbs.duplicate():
		if player.distance_to(o) < 25:
			orbs.erase(o)
			score += 1
			update_ui()
 
	for e in enemies:
		e["pos"] += (player - e["pos"]).normalized() * e["speed"] * delta
		if player.distance_to(e["pos"]) < 28:
			state = "lose"
			msg_label.text = "GAME OVER\nPress Enter"
 
	if score >= TARGET and state == "play":
		state = "win"
		msg_label.text = "YOU WIN!\nPress Enter"
 
	queue_redraw()
 
func _draw():
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color(0.08, 0.09, 0.14))
	for o in orbs:
		draw_circle(o, 10, Color.GOLD)
	for e in enemies:
		draw_rect(Rect2(e["pos"] - Vector2(14, 14), Vector2(28, 28)), Color.CRIMSON)
	draw_rect(Rect2(player - Vector2(12, 12), Vector2(24, 24)), Color.CYAN)
