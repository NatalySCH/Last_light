extends Node3D

@export var cycle: DirectionalLight3D

@onready var day: AudioStreamPlayer = $Day
@onready var night: AudioStreamPlayer = $Night

var _blend: Tween


func _ready() -> void:
    var emitters: Array[Node] = [day, night]
    emitters.append_array($River.get_children())
    for player in emitters:
        var loop := player.stream as AudioStreamWAV
        loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
        loop.loop_end = roundi(loop.get_length() * loop.mix_rate)
        player.play(randf_range(0.0, loop.get_length()))
    if cycle:
        cycle.phase_changed.connect(_fade_to)


func _fade_to(daytime: bool) -> void:
    if _blend:
        _blend.kill()
    _blend = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
    _blend.tween_property(day, "volume_linear", db_to_linear(-16.0) if daytime else 0.0, 5.0)
    _blend.tween_property(night, "volume_linear", 0.0 if daytime else db_to_linear(-16.0), 5.0)
