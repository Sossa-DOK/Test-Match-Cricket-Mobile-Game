class_name Bat
extends RefCounted

# Lever + trigger bat. Lever sets the rest angle (shot direction).
# Trigger fires a swing: bat rotates through an arc with angular
# velocity for SWING_DURATION seconds. While swinging, we test for
# contact with the ball and apply an impulse.

const LENGTH := 0.95              # metres (handle to toe)
const SWING_DURATION := 0.18      # seconds
const SWING_ARC := 2.4            # radians swept
const BAT_MASS := 1.2             # kg (effective)
const BALL_MASS := 0.16           # kg
const RESTITUTION := 0.78         # arcade-bouncy bat face
const HIT_RADIUS := 0.06          # contact tolerance (m)

var pivot := Vector3(8.0, 0.0, 0.9)   # batter's crease, hip height
var lever_angle := 0.0                 # rest angle of bat (radians, 0 = straight)
var swinging := false
var swing_t := 0.0
var current_angle := 0.0
var angular_vel := 0.0

func set_lever(a: float) -> void:
    lever_angle = a
    if not swinging:
        current_angle = a

func trigger() -> void:
    if swinging:
        return
    swinging = true
    swing_t = 0.0
    current_angle = lever_angle - SWING_ARC * 0.5
    angular_vel = SWING_ARC / SWING_DURATION

func _tip_position() -> Vector3:
    return pivot + Vector3(-cos(current_angle) * LENGTH,
                            sin(current_angle) * LENGTH,
                            0.0)

func _tip_velocity() -> Vector3:
    # d/dt of tip position
    return Vector3(sin(current_angle) * LENGTH * angular_vel,
                   cos(current_angle) * LENGTH * angular_vel,
                   0.0)

func step(dt: float, ball: Ball) -> bool:
    if not swinging:
        return false
    swing_t += dt
    current_angle += angular_vel * dt
    # Contact test along the bat segment (handle -> tip)
    var contact := _segment_ball_contact(ball)
    var hit := false
    if contact.hit:
        _apply_impulse(ball, contact.point)
        hit = true
    if swing_t >= SWING_DURATION:
        swinging = false
        current_angle = lever_angle
        angular_vel = 0.0
    return hit

func _segment_ball_contact(ball: Ball) -> Dictionary:
    var a := pivot
    var b := _tip_position()
    var ab := b - a
    var t := clampf((ball.pos - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
    var closest := a + ab * t
    var d := ball.pos - closest
    if d.length() <= ball.radius + HIT_RADIUS:
        return {"hit": true, "point": closest, "t": t}
    return {"hit": false}

func _apply_impulse(ball: Ball, contact_point: Vector3) -> void:
    # Velocity of bat at contact (scaled by where along the bat we hit)
    var bat_v := _tip_velocity()
    var rel := ball.vel - bat_v
    # Face normal: perpendicular to bat, in the swing direction
    var normal := Vector3(sin(current_angle), cos(current_angle), 0.0).normalized()
    var vn := rel.dot(normal)
    if vn >= 0.0:
        return  # ball moving away from bat face; ignore
    var j := -(1.0 + RESTITUTION) * vn / (1.0 / BALL_MASS + 1.0 / BAT_MASS)
    var impulse := normal * j
    ball.vel += impulse / BALL_MASS
    # Add a little loft so arcade shots get airborne
    ball.vel.z += 2.5
    # Kill spin on solid contact
    ball.spin *= 0.2
