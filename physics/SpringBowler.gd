class_name SpringBowler
extends RefCounted

# Spring-loaded bowler. Player pulls back the spring (charge 0..1),
# picks an aim angle (yaw, radians, 0 = straight down pitch) and a
# release elevation, then triggers release. Output is an initial
# velocity + spin handed to a Ball.

const MAX_SPRING_SPEED := 38.0    # m/s at full charge (~136 km/h, arcade)
const MIN_SPRING_SPEED := 8.0     # m/s at zero charge (lob)
const RELEASE_HEIGHT := 2.1       # metres

var charge := 0.0                 # 0..1
var yaw := 0.0                    # radians, + = leg side
var elevation := 0.06             # radians above horizontal
var side_spin := 0.0              # rad/s, + = leg cut
var release_x := 0.0              # bowler's crease

func set_charge(c: float) -> void:
    charge = clampf(c, 0.0, 1.0)

func release() -> Dictionary:
    var speed: float = lerpf(MIN_SPRING_SPEED, MAX_SPRING_SPEED, charge)
    var horiz := speed * cos(elevation)
    var vz := speed * sin(elevation)
    var vx := horiz * cos(yaw)
    var vy := horiz * sin(yaw)
    return {
        "position": Vector3(release_x, 0.0, RELEASE_HEIGHT),
        "velocity": Vector3(vx, vy, vz),
        "spin": Vector3(0.0, 0.0, side_spin),
    }
