extends SceneTree

# Headless tuning harness. Run with:
#   godot4 --headless --script tests/test_physics.gd
# Bowls a delivery, drives the bat, prints trajectory + outcome.

const Ball := preload("res://physics/Ball.gd")
const SpringBowler := preload("res://physics/SpringBowler.gd")
const Bat := preload("res://physics/Bat.gd")

func _init() -> void:
    var bowler := SpringBowler.new()
    bowler.set_charge(0.85)
    bowler.yaw = 0.02
    bowler.side_spin = 6.0

    var ball := Ball.new()
    var launch := bowler.release()
    ball.launch(launch.position, launch.velocity, launch.spin)

    var bat := Bat.new()
    bat.set_lever(0.1)

    var dt := 1.0 / 240.0
    var t := 0.0
    var triggered := false
    var hit := false

    while ball.alive and t < 3.0:
        # Trigger swing when ball is ~0.6 m from the batter
        if not triggered and (bat.pivot.x - ball.pos.x) < 0.6:
            bat.trigger()
            triggered = true
        ball.step(dt)
        if bat.step(dt, ball):
            hit = true
            print("HIT  t=%.3f  pos=%s  vel=%s" % [t, ball.pos, ball.vel])
        if int(t * 240) % 24 == 0:
            print("t=%.2f  pos=%s  vel=%s" % [t, ball.pos, ball.vel])
        t += dt
        # End conditions
        if ball.pos.x > 25.0 or ball.pos.x < -5.0:
            break

    print("---")
    print("triggered=%s hit=%s final=%s" % [triggered, hit, ball.pos])
    quit()
