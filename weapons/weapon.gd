extends Node2D
class_name Weapon


signal weapon_fired(new_ammo_count)
signal weapon_out_of_ammo


@export var Bullet :PackedScene
@export var max_ammo: int = 10
@export var semi_auto: bool = true


var team: int = -1
var current_ammo: int = max_ammo : set = set_current_ammo
var reloading: bool = false


@onready var endof_gun: Marker2D = $EndofGun
@onready var attack_cooldown: Timer = $AttackCooldown
@onready var animation_player: AnimationPlayer = $AnimationPlayer2
@onready var muzzle_flash: Sprite2D = $muzzleFlash
@onready var gun_direction: Marker2D = $GunDirection
@onready var switch_weapon_sfx: AudioStreamPlayer2D = $SwitchWeaponSFX


func _ready() -> void:
	muzzle_flash.hide()
	current_ammo = max_ammo


func initialize(team: int):
	self.team = team


@rpc("any_peer", "call_local")
func start_reload():
	reloading = true
	animation_player.play("reload")
	$ReloadSFX.play()


func _stop_reload():
	reloading = false
	current_ammo = max_ammo
	muzzle_flash.hide()


func set_current_ammo(new_ammo: int):
	var actual_ammo = clamp(new_ammo, 0, max_ammo)
	if actual_ammo != current_ammo:
		current_ammo = actual_ammo
		if current_ammo == 0:
			emit_signal("weapon_out_of_ammo")
		
		emit_signal("weapon_fired", current_ammo)


@rpc("any_peer", "call_local")
func shoot(name):
	if current_ammo != 0 and attack_cooldown.is_stopped() and Bullet != null and !reloading:
		var bullet_instance = Bullet.instantiate()
		var target_position = gun_direction.global_position
		var direction = (target_position - global_position).normalized()
	
		#get_tree().current_scene.add_child(bullet_instance)
		GlobalSignals.emit_signal("bullet_fired", bullet_instance, name, endof_gun.global_position, direction)
		attack_cooldown.start()
		animation_player.play("muzzle_flash")
		$ShootSFX.play()
		$MuzzleParticles.emitting = true
		set_current_ammo(current_ammo - 1)
