extends Node3D

const MAX_AMMO = 12
const MAX_RESERVE_AMMO = 60
const GRENADE_MODEL = preload("res://assets/blasters/GLB format/grenade-a.glb")
const BLASTER_AUDIO = [
    preload("res://assets/audio/blaster.wav"),
    preload("res://assets/audio/blaster_b.wav"),
]
const BURST_AUDIO = preload("res://assets/audio/grenade_burst.wav")

@onready var shoot_ray: RayCast3D = $ShootRay
@onready var models: Array[Node3D] = [$"blaster-m2", $BlasterB]
@onready var flash: Node3D = $MuzzleFlash
@onready var report: AudioStreamPlayer = $ShotAudio

@onready var player: CharacterBody3D = owner

var current_ammo = MAX_AMMO
var reserve_ammo = 36
var second_blaster_unlocked := false
var launcher_unlocked := false
var grenade_charges := 0
var grenade_mode := false

var _active := 0
var _magazines := [MAX_AMMO, MAX_AMMO]
var _rest: Array[Transform3D]
var _recoil: Tween
var _flash_time := 0.0


func _ready() -> void:
    for model in models:
        _rest.append(model.transform)


func _process(delta: float) -> void:
    if _flash_time > 0.0:
        _flash_time -= delta
        flash.visible = _flash_time > 0.0
        if flash.visible:
            _place_flash()


func _unhandled_input(event: InputEvent) -> void:
    if player.is_dead:
        return
    if event.is_action_pressed("shoot"):
        shoot()
    elif event.is_action_pressed("reload") and not grenade_mode:
        reload_weapon()
    elif event.is_action_pressed("switch_weapon"):
        switch_weapon()
    elif event.is_action_pressed("grenade_mode") and launcher_unlocked:
        grenade_mode = not grenade_mode


func shoot() -> void:
    if grenade_mode:
        if grenade_charges > 0:
            _launch_grenade()
        return
    if current_ammo <= 0:
        return
    current_ammo -= 1
    shoot_ray.force_raycast_update()
    if shoot_ray.is_colliding():
        var target = shoot_ray.get_collider()
        if target.has_method("take_damage"):
            target.take_damage(25)
    _play_shot()


func _play_shot() -> void:
    var model := models[_active]
    if _recoil:
        _recoil.kill()
    model.transform = _rest[_active]
    model.position.z += 0.09
    model.rotate_x(0.085)
    _recoil = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    _recoil.tween_property(model, "transform", _rest[_active], 0.18)
    _flash_time = 0.055
    _place_flash()
    flash.show()
    report.stream = BLASTER_AUDIO[_active]
    report.play()


func _place_flash() -> void:
    flash.global_position = models[_active].get_node("Muzzle").global_position


func switch_weapon() -> void:
    if not second_blaster_unlocked:
        return
    if _recoil:
        _recoil.kill()
    _flash_time = 0.0
    flash.hide()
    models[_active].hide()
    models[_active].transform = _rest[_active]
    _magazines[_active] = current_ammo
    _active = 1 - _active
    current_ammo = _magazines[_active]
    models[_active].show()
    grenade_mode = false


func weapon_name() -> String:
    return "Bláster M" if _active == 0 else "Bláster B"


func reload_weapon() -> void:
    var amount: int = mini(MAX_AMMO - current_ammo, reserve_ammo)
    current_ammo += amount
    reserve_ammo -= amount


func add_ammo(amount: int) -> int:
    var previous_reserve: int = reserve_ammo
    reserve_ammo = clampi(reserve_ammo + amount, 0, MAX_RESERVE_AMMO)
    return reserve_ammo - previous_reserve


func _launch_grenade() -> void:
    grenade_charges -= 1
    var origin := shoot_ray.global_position
    var direction := -shoot_ray.global_basis.z
    var end := origin + direction * 18.0
    shoot_ray.force_raycast_update()
    if shoot_ray.is_colliding() and origin.distance_to(shoot_ray.get_collision_point()) < 18.0:
        end = shoot_ray.get_collision_point() - direction * 0.1
    var world := get_tree().current_scene
    var projectile := GRENADE_MODEL.instantiate() as Node3D
    world.add_child(projectile)
    projectile.global_position = origin + direction * 0.7
    var start := projectile.global_position
    var tween := projectile.create_tween()
    tween.tween_method(func(progress: float):
        projectile.global_position = start.lerp(end, progress) + Vector3.UP * sin(progress * PI) * 1.3
        projectile.rotation.x = progress * TAU
    , 0.0, 1.0, 0.48)
    tween.tween_callback(_burst.bind(projectile))
    _play_shot()


func _burst(projectile: Node3D) -> void:
    var position_at_impact := projectile.global_position
    var sound := AudioStreamPlayer3D.new()
    sound.stream = BURST_AUDIO
    sound.max_distance = 28.0
    sound.volume_db = -3.0
    projectile.get_parent().add_child(sound)
    sound.global_position = position_at_impact
    sound.finished.connect(sound.queue_free)
    sound.play()
    var lamp := OmniLight3D.new()
    lamp.light_color = Color(1.0, 0.54, 0.18)
    lamp.light_energy = 4.0
    lamp.omni_range = 5.0
    sound.add_child(lamp)
    sound.create_tween().tween_property(lamp, "light_energy", 0.0, 0.22)
    for zombie in get_tree().get_nodes_in_group("zombies"):
        if zombie.global_position.distance_to(position_at_impact) <= 3.4:
            var query := PhysicsRayQueryParameters3D.create(position_at_impact, zombie.global_position + Vector3.UP * 0.9)
            var hit := get_world_3d().direct_space_state.intersect_ray(query)
            if hit.is_empty() or hit.collider == zombie:
                zombie.take_damage(100)
    projectile.queue_free()
