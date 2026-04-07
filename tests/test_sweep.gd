extends SceneTree

# Sweep harness: bowls a grid of (charge, yaw) deliveries with no batter
# and logs first-bounce point + ball position when crossing the batter's
# crease (x = 8.0). Useful for tuning ranges before any UI exists.
#
# Run: godot4 --headless --script tests/test_sweep.gd

const Ball := preload("res://physics/Ball.gd")
const SpringBowler := preload("res://physics/SpringBowler.gd")

const CREASE_X := 8.0

func _init() -> void:
    var charges := [0.3, 0.5, 0.7, 0.9, 1.0]
    var yaws := [-0.06, -0.03, 0.0, 0.03, 0.06]
    var spins := [-8.0, 0.0, 8.0]

    print("charge,yaw,spin,bounce_x,bounce_y,crease_y,crease_z,crease_speed")
    for c in charges:
        for y in yaws:
            for s in spins:
                _bowl(c, y, s)
    quit()

func _bowl(charge: float, yaw: float, side_spin: float) -> void:
    var bowler := SpringBowler.new()
    bowler.set_charge(charge)
    bowler.yaw = yaw
    bowler.side_spin = side_spin

    var ball := Ball.new()
    var l := bowler.release()
    ball.launch(l.position, l.velocity, l.spin)

    var dt := 1.0 / 240.0
    var t := 0.0
    var bounce := Vector3.INF
    var prev_z := ball.pos.z
    var crease_log := Vector3.INF
    var crease_speed := 0.0
    var prev_x := ball.pos.x

    while t < 4.0:
        ball.step(dt)
        if bounce == Vector3.INF and prev_z > ball.radius + 0.001 and ball.pos.z <= ball.radius + 0.001:
            bounce = ball.pos
        if crease_log == Vector3.INF and prev_x < CREASE_X and ball.pos.x >= CREASE_X:
            crease_log = ball.pos
            crease_speed = ball.vel.length()
            break
        prev_z = ball.pos.z
        prev_x = ball.pos.x
        t += dt
        if ball.pos.x > 25.0:
            break

    print("%.2f,%.3f,%.1f,%.2f,%.2f,%.2f,%.2f,%.1f" % [
        charge, yaw, side_spin,
        bounce.x if bounce != Vector3.INF else NAN,
        bounce.y if bounce != Vector3.INF else NAN,
        crease_log.y if crease_log != Vector3.INF else NAN,
        crease_log.z if crease_log != Vector3.INF else NAN,
        crease_speed,
    ])
