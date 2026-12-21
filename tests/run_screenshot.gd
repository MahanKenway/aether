extends SceneTree
func _init():
    var timer := Timer.new()
    root.add_child(timer)
    timer.wait_time = 0.5
    timer.one_shot = true
    timer.start()
    await timer.timeout
    var image := root.get_texture().get_image()
    image.save_png("C:/Users/IHC/Documents/aether/tests/screenshot_city.png")
    print("[Screenshot] Saved")
    quit()
