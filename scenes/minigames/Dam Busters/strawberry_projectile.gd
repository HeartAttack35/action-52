class_name StrawberryProjectile
extends TopDownProjectile

enum Team { PLAYER, ENEMY }

@export var team: Team = Team.PLAYER

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	super._ready()
	if team == Team.ENEMY:
		_sprite.modulate = Color("#d787d4")


func _on_body_entered(body: Node) -> void:
	if team == Team.PLAYER and body.is_in_group("enemies") and body.has_method("take_hit"):
		body.call("take_hit")
	elif team == Team.ENEMY and body.is_in_group("players"):
		_damage_player()
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	if team == Team.PLAYER and area.is_in_group("enemies"):
		var enemy := area.get_parent()
		if enemy.has_method("take_hit"):
			enemy.call("take_hit")
		queue_free()


func _damage_player() -> void:
	var game := get_tree().get_first_node_in_group("dam_busters")
	if game != null and game.has_method("damage_player"):
		game.call("damage_player")
