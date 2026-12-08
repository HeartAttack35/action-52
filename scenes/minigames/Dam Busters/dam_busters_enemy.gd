class_name DamBustersEnemy
extends CharacterBody2D

@export var speed: float = 72.0
@export var player_ref: NodePath = NodePath("")
@export var projectile_scene: PackedScene

@onready var _attack_timer: Timer = $AttackTimer

var _player: Node2D
var _defeated: bool = false


func _ready() -> void:
	add_to_group("enemies")
	if player_ref != NodePath(""):
		_player = get_node_or_null(player_ref) as Node2D
	_attack_timer.timeout.connect(_fire_at_player)


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_player) or _defeated:
		return
	velocity = (_player.global_position - global_position).normalized() * speed
	move_and_slide()


func take_hit() -> void:
	if _defeated:
		return
	_defeated = true
	GameManager.add_score(10)
	queue_free()


func _fire_at_player() -> void:
	if not is_instance_valid(_player) or projectile_scene == null or _defeated:
		return
	var direction := (_player.global_position - global_position).normalized()
	var projectile := projectile_scene.instantiate() as StrawberryProjectile
	projectile.team = StrawberryProjectile.Team.ENEMY
	projectile.direction = direction
	projectile.global_position = global_position + direction * 18.0
	get_parent().add_child(projectile)


func _on_contact_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("players"):
		var game := get_tree().get_first_node_in_group("dam_busters")
		if game != null and game.has_method("damage_player"):
			game.call("damage_player")
