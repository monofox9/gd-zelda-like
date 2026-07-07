extends CharacterBody2D
class_name Player

signal health_changed(current: int, max: int)

@export var speed: float = 100.0
@export var max_health: int = 6  # whole hearts, your call

@onready var sword_hitbox: Area2D = $SwordHitbox
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurtbox: Area2D = $Hurtbox

var facing := Vector2.DOWN
var attacking := false
var current_health: int

func _ready() -> void:
	current_health = max_health
	sword_hitbox.monitoring = false

	sword_hitbox.area_entered.connect(_on_sword_hitbox_area_entered)
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)

	add_to_group("player")

func _physics_process(_delta: float) -> void:
	if not attacking:
		_handle_movement()
	else:
		velocity = Vector2.ZERO

	move_and_slide()

	if Input.is_action_just_pressed("attack") and not attacking:
		_start_attack()

func _handle_movement() -> void:
	var input_dir := Vector2.ZERO
	input_dir.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_dir.y = Input.get_action_strength("move_down") - Input.get_action_strength("move_up")

	if input_dir.length() > 0:
		input_dir = input_dir.normalized()
		facing = input_dir
		#_play_walk_animation(input_dir)
		pass #remove me once animations are setup
	else:
		#_play_idle_animation()
		pass #remove me once animations are setup

	velocity = input_dir * speed

func _play_walk_animation(dir: Vector2) -> void:
	if abs(dir.x) > abs(dir.y):
		sprite.play("walk_right" if dir.x > 0 else "walk_left")
	else:
		sprite.play("walk_down" if dir.y > 0 else "walk_up")

func _play_idle_animation() -> void:
	if abs(facing.x) > abs(facing.y):
		sprite.play("idle_right" if facing.x > 0 else "idle_left")
	else:
		sprite.play("idle_down" if facing.y > 0 else "idle_up")

func _start_attack() -> void:
	attacking = true

	# Position the sword hitbox in front of the player based on facing direction
	sword_hitbox.position = facing * 12.0  # tweak offset to taste
	sword_hitbox.monitoring = true

	sprite.play("attack_" + _facing_name())

	# Wait for the animation length (or connect to sprite's animation_finished signal)
	await get_tree().create_timer(0.3).timeout

	sword_hitbox.monitoring = false
	attacking = false

func _facing_name() -> String:
	if abs(facing.x) > abs(facing.y):
		return "right" if facing.x > 0 else "left"
	return "down" if facing.y > 0 else "up"

func _on_sword_hitbox_area_entered(area: Area2D) -> void:
	if area is Hitbox:
		var target = area.get_owner()
		if target and target.has_method("take_damage"):
			target.take_damage(1)

func _on_hurtbox_area_entered(area: Area2D) -> void:
	if area is Hitbox:
		take_damage(area.damage)

func take_damage(amount: int) -> void:
	current_health = clampi(current_health - amount, 0, max_health)
	health_changed.emit(current_health, max_health)
	# Optional: flash sprite, brief invincibility, knockback
	if current_health <= 0:
		_die()

func _die() -> void:
	print("Player died")
	get_tree().reload_current_scene()
