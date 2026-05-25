extends Area2D
class_name CapturableBase

signal base_captured(new_team)


@onready var team: Team = $Team
@onready var capture_timer: Timer = $CaptureTimer
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D


@export var neutral_color = Color(1, 1, 1)
@export var player_color = Color(0.443, 0.718, 0.451)
@export var enemy_color = Color(0.88, 0.541, 0.404)

var player_unit_count: int = 0
var enemy_unit_count: int = 0
var team_to_capture: int = Team.TeamName.NEUTRAL


func get_random_position_within_capture_radius() -> Vector2:
	var size = collision_shape_2d.shape.size
	var top_left = collision_shape_2d.global_position - (size / 2)
	
	var x = randf_range(top_left.x, top_left.x + size.x)
	var y = randf_range(top_left.y, top_left.y + size.y)
	
	return Vector2(x, y)



func _on_body_entered(body: Node2D) -> void:
	if body.has_method("get_team"):
		var body_team = body.get_team()
		if body_team == Team.TeamName.ENEMY:
			enemy_unit_count += 1
		elif body_team == Team.TeamName.PLAYER:
			player_unit_count += 1
			
		check_whether_base_can_be_captured()
		


func _on_body_exited(body: Node2D) -> void:
	if body.has_method("get_team"):
		var body_team = body.get_team()
		if body_team == Team.TeamName.ENEMY:
			enemy_unit_count -= 1
		elif body_team == Team.TeamName.PLAYER:
			player_unit_count -= 1
			
		check_whether_base_can_be_captured()
		


func check_whether_base_can_be_captured():
	
	var majority_team = get_team_with_majority()
	if majority_team == Team.TeamName.NEUTRAL:
		return
	elif majority_team == team.team:
		team_to_capture = Team.TeamName.NEUTRAL
		print("timer stop")
		capture_timer.stop()
	else:
		team_to_capture = majority_team
		capture_timer.start()
	
	
func get_team_with_majority() -> int:
	if enemy_unit_count == player_unit_count:
		return Team.TeamName.NEUTRAL
		
	
	elif enemy_unit_count > player_unit_count:
		return Team.TeamName.ENEMY
	
	else:
		return Team.TeamName.PLAYER


func set_team(new_team: int):
	team.team = new_team
	emit_signal("base_captured", new_team)
	match new_team:
		Team.TeamName.NEUTRAL:
			sprite_2d.modulate = neutral_color
			return
		Team.TeamName.PLAYER:
			sprite_2d.modulate = player_color
			print("p")
			return
		Team.TeamName.ENEMY:
			sprite_2d.modulate = enemy_color
			print("e")
			return


func _on_capture_timer_timeout() -> void:
	set_team(team_to_capture)
