extends GdUnitTestSuite

const SILVER_SWORD_SCENE: PackedScene = preload("res://scenes/minigames/Silver Sword/SilverSword.tscn")
const SWORD_PROJECTILE_SCENE: PackedScene = preload("res://scenes/minigames/Silver Sword/projectile.tscn")


func test_silver_sword_is_registered_with_menu_icon() -> void:
	var entry: Dictionary = MinigameRegistry.get_minigame("silver_sword")
	var icon_path: String = entry.get("icon", "")

	assert_str(entry.get("name")).is_equal("Silver Sword")
	assert_str(entry.get("scene")).is_equal("res://scenes/minigames/Silver Sword/SilverSword.tscn")
	assert_bool(ResourceLoader.exists(icon_path)).is_true()


func test_inherited_scene_initializes_player_spawner_and_hud() -> void:
	var game := SILVER_SWORD_SCENE.instantiate() as TopDownMinigame
	add_child(game)
	await get_tree().process_frame

	var viewport_size := game.get_viewport_rect().size
	var player: TopDownController = game.get_node("TopDownPlayerBase")
	var markers := 0
	for child in game.get_node("EnemySpawner").get_children():
		if child is Marker2D:
			markers += 1

	assert_vector(player.global_position).is_equal(viewport_size * 0.5)
	assert_bool(game.projectile_scene != null).is_true()
	assert_int(markers).is_equal(4)
	assert_str(game.get_node("HUD/ScoreLabel").text).is_equal("Puntos: %d" % GameManager.score)
	assert_str(game.get_node("HUD/LivesLabel").text).is_equal("Vidas: %d" % GameManager.lives)
	game.queue_free()


func test_player_stays_inside_visible_screen_bounds() -> void:
	var game := SILVER_SWORD_SCENE.instantiate() as TopDownMinigame
	add_child(game)
	await get_tree().process_frame

	var player: TopDownController = game.get_node("TopDownPlayerBase")
	var viewport_size := game.get_viewport_rect().size
	player.global_position = Vector2(-10.0, viewport_size.y + 10.0)
	player._clamp_to_viewport()

	assert_float(player.global_position.x).is_equal(16.0)
	assert_float(player.global_position.y).is_equal(viewport_size.y - 16.0)
	game.queue_free()


func test_projectile_sprite_points_in_travel_direction() -> void:
	var projectile := SWORD_PROJECTILE_SCENE.instantiate() as TopDownProjectile
	projectile.direction = Vector2.UP
	add_child(projectile)
	await get_tree().process_frame

	assert_float(projectile.rotation).is_equal_approx(-PI / 2.0, 0.0001)
	projectile.queue_free()
