extends CharacterBody3D

const SPEED = 2.5
const GRAVITY = 9.8
const ATTACK_RANGE = 1.5
const ATTACK_DAMAGE = 10
const ATTACK_COOLDOWN = 1.0

@onready var growl: AudioStreamPlayer3D = $Growl
@onready var attack_sound: AudioStreamPlayer3D = $AttackSound

var health = 100
var player: CharacterBody3D
var attack_timer := 0.0
var _growl_timer := 0.0
var _route_timer := 0.0
var _route := PackedVector3Array()
var _waypoint := 0


func _ready() -> void:
    player = get_tree().get_first_node_in_group("player") as CharacterBody3D
    add_to_group("zombies")
    _growl_timer = randf_range(0.65, 4.0)
    _route_timer = randf_range(0.0, 0.24)


func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= GRAVITY * delta
    velocity.x = 0.0
    velocity.z = 0.0

    if is_instance_valid(player) and not player.is_dead:
        var distance := global_position.distance_to(player.global_position)
        _growl_timer = maxf(0.0, _growl_timer - delta)
        attack_timer = maxf(0.0, attack_timer - delta)
        if distance < 17.0 and distance > ATTACK_RANGE and _growl_timer <= 0.0:
            growl.pitch_scale = randf_range(0.82, 1.13)
            growl.play()
            _growl_timer = randf_range(4.5, 9.0)
        if distance <= ATTACK_RANGE and _can_reach_player():
            if attack_timer <= 0.0:
                attack_timer = ATTACK_COOLDOWN
                growl.stop()
                attack_sound.pitch_scale = randf_range(0.9, 1.12)
                attack_sound.play()
                player.take_damage(ATTACK_DAMAGE)
        else:
            var direction := _pursuit_direction(delta)
            velocity.x = direction.x * SPEED
            velocity.z = direction.z * SPEED
            if direction.length_squared() > 0.01:
                look_at(global_position + direction)
    move_and_slide()


func _can_reach_player() -> bool:
    var chest := Vector3.UP * 0.88
    var query := PhysicsRayQueryParameters3D.create(global_position + chest, player.global_position + chest, 1, [get_rid()])
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    return hit.is_empty() or hit.collider == player


func _pursuit_direction(delta: float) -> Vector3:
    _route_timer -= delta
    if _route_timer <= 0.0:
        _route_timer = randf_range(0.52, 0.72)
        var map := get_world_3d().navigation_map
        if NavigationServer3D.map_get_iteration_id(map) > 0:
            _route = NavigationServer3D.map_get_path(map, global_position, player.global_position, true)
            _waypoint = 0
    var target := player.global_position
    while _waypoint < _route.size():
        target = _route[_waypoint]
        var distance := Vector2(target.x - global_position.x, target.z - global_position.z).length()
        if distance > 0.3:
            break
        _waypoint += 1
    if _waypoint >= _route.size():
        target = player.global_position
    var direction := target - global_position
    direction.y = 0.0
    return direction.normalized()


func take_damage(damage: int) -> void:
    health -= damage
    if health <= 0:
        queue_free()
