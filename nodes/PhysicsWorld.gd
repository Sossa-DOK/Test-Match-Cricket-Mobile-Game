extends Node
class_name PhysicsWorld

# Thin Node wrapper around the pure-physics classes so the editor can
# host them in a scene. Still no rendering — visuals come later.

const Ball := preload("res://physics/Ball.gd")
const SpringBowler := preload("res://physics/SpringBowler.gd")
const Bat := preload("res://physics/Bat.gd")

signal ball_launched(pos: Vector3, vel: Vector3)
signal ball_bounced(pos: Vector3)
signal ball_hit(pos: Vector3, vel: Vector3)
signal ball_dead(pos: Vector3)

var ball: Ball
var bowler: SpringBowler
var bat: Bat
var _live := false
var _prev_z := 0.0

func _ready() -> void:
    bowler = SpringBowler.new()
    bat = Bat.new()
    ball = Ball.new()
    set_physics_process(true)

# --- input surface (call from UI later) -------------------------------
func set_charge(c: float) -> void: bowler.set_charge(c)
func set_aim(yaw: float) -> void: bowler.yaw = yaw
func set_spin(s: float) -> void: bowler.side_spin = s
func set_lever(a: float) -> void: bat.set_lever(a)

func bowl() -> void:
    var l := bowler.release()
    ball.launch(l.position, l.velocity, l.spin)
    _live = true
    _prev_z = ball.pos.z
    ball_launched.emit(ball.pos, ball.vel)

func swing() -> void:
    bat.trigger()

# --- per-frame --------------------------------------------------------
func _physics_process(delta: float) -> void:
    if not _live:
        return
    ball.step(delta)
    if _prev_z > ball.radius + 0.001 and ball.pos.z <= ball.radius + 0.001:
        ball_bounced.emit(ball.pos)
    _prev_z = ball.pos.z
    if bat.step(delta, ball):
        ball_hit.emit(ball.pos, ball.vel)
    if ball.pos.x > 25.0 or ball.pos.x < -5.0 or absf(ball.pos.y) > 15.0:
        _live = false
        ball_dead.emit(ball.pos)
