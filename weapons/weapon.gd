extends Node2D
class_name Weapon


signal weapon_fired(new_ammo_count, magazine_count)
signal sent_status


@export var bullet :PackedScene
@export var weapon_index : int

@export var max_ammo: int = 10
@export var magazine: int = 5
@export_range(0,100) var accuracy: int = 100
@export var fire_rate: float
@export var damage : float
@export var bullet_count: int = 1
@export var spread_angle: float = 0.0

var team: int = -1
var current_ammo: int = max_ammo : set = set_current_ammo
var reloading: bool = false

var weapon_id


@onready var endof_gun: Marker2D = $EndofGun
@onready var attack_cooldown: Timer = $AttackCooldown
@onready var animation_player: AnimationPlayer = $AnimationPlayer2
@onready var muzzle_flash: Sprite2D = $muzzleFlash
@onready var gun_direction: Marker2D = $GunDirection
@onready var switch_weapon_sfx: AudioStreamPlayer2D = $SwitchWeaponSFX


func _ready() -> void:
	attack_cooldown.wait_time = fire_rate
	muzzle_flash.hide()
	current_ammo = max_ammo


func initialize(team: int):
	self.team = team


@rpc("any_peer", "call_local")
func start_reload():
	if !reloading and magazine > 0:
		emit_signal("sent_status","RELOADING...")
		reloading = true
		animation_player.speed_scale = 0.5
		animation_player.play("reload")
		$ReloadSFX.play()
		await animation_player.animation_finished
		_stop_reload()


func _stop_reload():
	if reloading:
		reloading = false
		magazine -= max_ammo
		current_ammo = 0
		current_ammo = max_ammo
		muzzle_flash.hide()
		emit_signal("sent_status","")


func set_current_ammo(new_ammo: int):
	var actual_ammo = clamp(new_ammo, 0, max_ammo)
	if actual_ammo != current_ammo:
		current_ammo = actual_ammo
	
		#if current_ammo == 0:
			#emit_signal("weapon_out_of_ammo")
		
		emit_signal("weapon_fired", current_ammo, magazine)


@rpc("any_peer", "call_local")
func shoot(name):
	if current_ammo != 0 and attack_cooldown.is_stopped() and Bullet != null and !reloading:
		for i in bullet_count:
			var bullet_instance = bullet.instantiate()
			var accuracy_spread = (100-accuracy)/500.0
			var accuracy_x = randf_range(-accuracy_spread,accuracy_spread)
			var accuracy_y = randf_range(-accuracy_spread,accuracy_spread)
			var target_position = gun_direction.global_position
			var direction = (target_position - global_position).normalized() + Vector2(accuracy_x,accuracy_y)
			
			if bullet_count > 1:
				var spread_x = randf_range(-spread_angle,spread_angle)
				var spread_y = randf_range(-spread_angle,spread_angle)
				direction += Vector2(spread_x,spread_y)
			
			bullet_instance.damage = damage
			GlobalSignals.emit_signal("bullet_fired", bullet_instance, name, endof_gun.global_position, direction)
		
		attack_cooldown.start()
		animation_player.play("muzzle_flash")
		$ShootSFX.play()
		$MuzzleParticles.emitting = true
		set_current_ammo(current_ammo - 1)
