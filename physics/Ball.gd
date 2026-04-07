class_name Ball
extends RefCounted

# Top-down 2.5D ball: x = down-pitch (toward batter), y = across-pitch,
# z = height above pitch. Physics is hand-rolled (engine-agnostic) so we
# can run it headless and tune for arcade feel.

const GRAVITY := 9.8                  # m/s^2 on z axis
const AIR_DRAG := 0.05                # linear drag coefficient (arcade)
const PITCH_FRICTION := 0.55          # horizontal velocity retained on bounce
const RESTITUTION := 0.55             # vertical bounce energy retained
const MAGNUS := 0.18                  # how strongly spin curves the ball
const MIN_BOUNCE_VZ := 0.4            # below this, ball is considered rolling

var pos := Vector3.ZERO               # metres
var vel := Vector3.ZERO               # m/s
var spin := Vector3.ZERO              # rad/s; z = side-spin, y = top/back-spin
var radius := 0.036
var alive := true

func launch(position: Vector3, velocity: Vector3, spin_vec: Vector3) -> void:
    pos = position
    vel = velocity
    spin = spin_vec
    alive = true

func step(dt: float) -> void:
    if not alive:
        return
    # Gravity
    vel.z -= GRAVITY * dt
    # Air drag (arcade: linear, not quadratic)
    vel -= vel * AIR_DRAG * dt
    # Magnus-style sideways force from side-spin while airborne
    if pos.z > radius:
        var side_force := MAGNUS * spin.z
        vel.y += side_force * dt
    # Integrate
    pos += vel * dt
    # Ground / bounce
    if pos.z <= radius:
        pos.z = radius
        if vel.z < 0.0:
            # Spin influences post-bounce direction (arcade leg/off cut)
            var cut := spin.z * 0.04
            vel.y += cut
            vel.x *= PITCH_FRICTION
            vel.y *= PITCH_FRICTION
            if absf(vel.z) > MIN_BOUNCE_VZ:
                vel.z = -vel.z * RESTITUTION
            else:
                vel.z = 0.0
            # Spin decays on contact
            spin *= 0.6
