extends GdUnitTestSuite

const DAM_BUSTERS_SCENE = preload("res://scenes/minigames/Dam Busters/dam_busters.tscn")
const ENEMY_SCENE = preload("res://scenes/minigames/Dam Busters/dam_busters_enemy.tscn")
const PROJECTILE_SCENE = preload("res://scenes/minigames/Dam Busters/strawberry_projectile.tscn")


func before_test() -> void:
	GameManager.reset_stats()
	if not InputMap.has_action("shoot"):
		InputMap.add_action("shoot")


func test_scene_initializes_player_spawner_and_hud() -> void:
	var game = DAM_BUSTERS_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame

	assert_bool(game is DamBusters).is_true()
	assert_bool(game.get_node("TopDownPlayerBase").is_in_group("players")).is_true()
	assert_float(game.get_node("TopDownPlayerBase").speed).is_equal(190.0)
	assert_bool(game.get_node("TopDownPlayerBase").rotate_sprite_to_direction).is_false()
	assert_bool(game.get_node("DamageTimer").one_shot).is_true()
	assert_int(game.get_node("EnemySpawner").get_child_count()).is_equal(5)
	assert_str(game.get_node("HUD/ScoreLabel").text).is_equal("Puntos: 0")
	assert_str(game.get_node("HUD/LivesLabel").text).is_equal("Vidas: 3")

	game.queue_free()


func test_player_damage_emits_life_lost_and_respects_cooldown() -> void:
	var game = DAM_BUSTERS_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var lost_lives: Array[int] = []
	game.life_lost.connect(func(lives: int) -> void: lost_lives.append(lives))

	game.damage_player()
	game.damage_player()

	assert_int(GameManager.lives).is_equal(2)
	assert_int(lost_lives.size()).is_equal(1)
	assert_int(lost_lives[0]).is_equal(2)
	assert_str(game.get_node("HUD/LivesLabel").text).is_equal("Vidas: 2")

	game.queue_free()


func test_player_shoot_action_spawns_strawberry() -> void:
	var game = DAM_BUSTERS_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var player: TopDownController = game.get_node("TopDownPlayerBase")
	var shoot_event := InputEventAction.new()
	shoot_event.action = "shoot"
	shoot_event.pressed = true

	player._input(shoot_event)
	player._handle_shoot()

	var projectiles := get_tree().get_nodes_in_group("projectiles")
	assert_int(projectiles.size()).is_equal(1)
	assert_bool(projectiles[0] is StrawberryProjectile).is_true()

	game.queue_free()


func test_player_can_lose_more_lives_after_damage_cooldown() -> void:
	var game = DAM_BUSTERS_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var damage_timer: Timer = game.get_node("DamageTimer")

	game.damage_player()
	await damage_timer.timeout
	game.damage_player()

	assert_int(GameManager.lives).is_equal(1)

	game.queue_free()


func test_enemy_hit_awards_score_and_updates_hud() -> void:
	var game = DAM_BUSTERS_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var enemy = ENEMY_SCENE.instantiate()
	add_child(enemy)

	enemy.take_hit()

	assert_int(GameManager.score).is_equal(10)
	assert_str(game.get_node("HUD/ScoreLabel").text).is_equal("Puntos: 10")

	enemy.queue_free()
	game.queue_free()


func test_player_projectile_defeats_enemy() -> void:
	var game = DAM_BUSTERS_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var enemy = ENEMY_SCENE.instantiate()
	add_child(enemy)
	var projectile = PROJECTILE_SCENE.instantiate()
	add_child(projectile)

	projectile._on_body_entered(enemy)

	assert_int(GameManager.score).is_equal(10)

	projectile.queue_free()
	enemy.queue_free()
	game.queue_free()


func test_enemy_projectile_damages_player() -> void:
	var game = DAM_BUSTERS_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var projectile = PROJECTILE_SCENE.instantiate()
	projectile.team = StrawberryProjectile.Team.ENEMY
	add_child(projectile)

	projectile._on_body_entered(game.get_node("TopDownPlayerBase"))

	assert_int(GameManager.lives).is_equal(2)
	assert_str(game.get_node("HUD/LivesLabel").text).is_equal("Vidas: 2")

	projectile.queue_free()
	game.queue_free()


func test_enemy_projectile_collision_damages_player() -> void:
	var game = DAM_BUSTERS_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var player: CharacterBody2D = game.get_node("TopDownPlayerBase")
	var projectile = PROJECTILE_SCENE.instantiate()
	projectile.team = StrawberryProjectile.Team.ENEMY
	projectile.speed = 0.0
	projectile.position = player.position
	add_child(projectile)

	await get_tree().physics_frame
	await get_tree().physics_frame

	assert_int(GameManager.lives).is_equal(2)

	projectile.queue_free()
	game.queue_free()


func test_enemy_contact_collision_damages_player() -> void:
	var game = DAM_BUSTERS_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var player: CharacterBody2D = game.get_node("TopDownPlayerBase")
	var enemy = ENEMY_SCENE.instantiate()
	enemy.player_ref = NodePath("../TopDownPlayerBase")
	enemy.position = player.position
	add_child(enemy)

	await get_tree().physics_frame
	await get_tree().physics_frame

	assert_int(GameManager.lives).is_equal(2)

	enemy.queue_free()
	game.queue_free()


func test_spawned_enemy_projectile_collision_damages_player() -> void:
	var game = DAM_BUSTERS_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var player: CharacterBody2D = game.get_node("TopDownPlayerBase")
	var spawner: EnemySpawner = game.get_node("EnemySpawner")
	spawner._on_timer_timeout()
	await get_tree().process_frame
	var enemy: DamBustersEnemy = get_tree().get_first_node_in_group("enemies")
	enemy.global_position = player.global_position + Vector2(60.0, 0.0)
	enemy.speed = 0.0
	enemy._fire_at_player()

	for _frame in 8:
		await get_tree().physics_frame

	assert_bool(enemy._player == player).is_true()
	assert_int(GameManager.lives).is_equal(2)

	game.queue_free()


func test_zero_lives_emits_game_over_once() -> void:
	var game = DAM_BUSTERS_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var game_over_events: Array[bool] = []
	game.game_over.connect(func() -> void: game_over_events.append(true))

	game._on_lives_changed(0)
	game._on_lives_changed(0)

	assert_bool(game._game_over).is_true()
	assert_int(game_over_events.size()).is_equal(1)

	game.queue_free()
