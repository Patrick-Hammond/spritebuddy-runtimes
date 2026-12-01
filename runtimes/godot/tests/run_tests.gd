extends SceneTree
## Runs the SpriteBuddy addon's tests headless:
##   godot --headless --path godot -s tests/run_tests.gd
## Exits with 1 if any check fails. Checks every fixture against its golden table.

var failures := 0
var checks := 0


func _initialize() -> void:
	var fixtures := ProjectSettings.globalize_path("res://").path_join("../../schema/fixtures").simplify_path()
	var dir := DirAccess.open(fixtures)
	if dir == null:
		_fail("can't open %s" % fixtures)
	else:
		for fixture_name in dir.get_files():
			if fixture_name.ends_with(".anims.json"):
				_check_fixture(fixtures, fixture_name)
	_check_errors()
	_check_sprite_frames(fixtures)
	_check_frame_event_signal(fixtures)
	_check_normals(fixtures)
	# Scenes only get _ready once the main loop runs.
	await process_frame
	_check_example()
	await _check_candle_example()
	await _check_sounds_example()
	print("%d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)


func _fail(message: String) -> void:
	failures += 1
	printerr("FAIL: " + message)


func _expect(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		_fail(message)


func _check_fixture(dir: String, fixture: String) -> void:
	var file := SpriteBuddyFile.parse_text(FileAccess.get_file_as_string(dir.path_join(fixture)))
	_expect(file != null, "%s parses" % fixture)
	if file == null:
		return
	var expected: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(fixture.replace(".anims.json", ".expected.json"))))
	for table in expected.animations:
		var animation := file.find_animation(table.animation)
		_expect(not animation.is_empty(), "%s has %s" % [fixture, table.animation])
		for check in table.checks:
			var at := SpriteBuddyFile.frame_at(animation, float(check.time))
			var where := "%s %s t=%d" % [fixture, table.animation, int(check.time)]
			_expect(at.index == int(check.index) and at.done == check.done, "%s: frame %s, expected %d %s" % [where, at, int(check.index), check.done])
			if at.index < 0:
				continue
			var parts := file.parts_of(animation.frames[at.index])
			_expect(parts.size() == check.parts.size(), "%s: %d parts, expected %d" % [where, parts.size(), check.parts.size()])
			for i in mini(parts.size(), check.parts.size()):
				var got: Dictionary = parts[i]
				var want: Dictionary = check.parts[i]
				var same: bool = got.frame.name == want.frame \
					and is_equal_approx(got.position.x, float(want.x)) \
					and is_equal_approx(got.position.y, float(want.y)) \
					and is_equal_approx(got.opacity, float(want.get("opacity", 1.0))) \
					and got.flip_x == want.get("flipX", false) \
					and got.flip_y == want.get("flipY", false)
				_expect(same, "%s part %d: got %s %s, expected %s" % [where, i, got.frame.name, got.position, want])
		for tick in table.get("events", []):
			var fired := SpriteBuddyFile.events_between(animation, float(tick.from), float(tick.to))
			var got := []
			for event in fired:
				got.append([event.name, event.index])
			var want := []
			for pair in tick.fired:
				want.append([pair[0], int(pair[1])])
			_expect(got == want, "%s %s events (%d, %d]: got %s, expected %s" % [fixture, table.animation, int(tick.from), int(tick.to), got, want])


func _check_errors() -> void:
	var file := SpriteBuddyFile.new()
	var base := {
		"format": "spritebuddy-animations", "version": 3, "image": "a.png", "size": [64, 32],
		"frames": [{ "name": "a", "rect": [0, 0, 16, 32] }],
	}
	_expect(file.read(base) == "", "a minimal file reads")
	_expect(file.frames[0].pivot == Vector2(8, 32), "pivot defaults to bottom centre")
	var cases := [
		[{ "version": 4 }, "version: version 4 is newer"],
		[{ "version": 2 }, "version: version 2 files need"],
		[{ "format": "x" }, "format: not a SpriteBuddy"],
		[{ "size": [64] }, "size: expected 2 numbers"],
		[{ "frames": [{ "name": "a", "rect": [60, 0, 16, 4] }] }, "frames[0].rect: lies outside the sheet"],
		[{ "frames": [{ "name": "a", "rect": [0, 0, 0, 4] }] }, "frames[0].rect[2]: expected a whole number ≥ 1"],
		[{ "animations": [{ "name": "w", "frames": [3] }] }, "animations[0].frames[0]: no frame 3; the file has 1"],
		[{ "animations": [{ "name": "w", "loop": "bounce", "frames": [] }] }, "animations[0].loop"],
		[{ "animations": [{ "name": "w", "frames": [{ "frame": 0, "layers": [{ "frame": 0, "opacity": 2 }] }] }] }, "animations[0].frames[0].layers[0].opacity"],
		[{ "animations": [{ "name": "w", "frames": [] }, { "name": "w", "frames": [] }] }, "animations[1].name: duplicate"],
		[{ "animations": [{ "name": "w", "frames": [{ "frame": 0, "events": "hit" }] }] }, "animations[0].frames[0].events: expected a list"],
		[{ "animations": [{ "name": "w", "frames": [{ "frame": 0, "events": ["hit", ""] }] }] }, "animations[0].frames[0].events[1]: expected a non-empty string"],
		[{ "normals": "" }, "normals: expected a non-empty string"],
		[{ "normals": 3 }, "normals: expected a non-empty string"],
	]
	for c in cases:
		var data := base.duplicate(true)
		data.merge(c[0], true)
		var error := SpriteBuddyFile.new().read(data)
		_expect(error.begins_with(c[1]), "error for %s: got \"%s\", expected \"%s…\"" % [c[0], error, c[1]])


func _check_sprite_frames(dir: String) -> void:
	var file := SpriteBuddyFile.parse_text(FileAccess.get_file_as_string(dir.path_join("loops.anims.json")))
	file.texture = PlaceholderTexture2D.new()
	var frames := file.to_sprite_frames()
	_expect(frames.get_frame_count(&"bounce") == 6, "ping-pong is unrolled into 6 frames")
	_expect(frames.get_animation_loop(&"attack") == false, "once doesn't loop")
	_expect(is_equal_approx(frames.get_frame_duration(&"attack", 2), 300.0), "frame durations are ms at 1000 fps")


## A file with a normal map draws through a CanvasTexture, unless use_normals is off.
func _check_normals(dir: String) -> void:
	var file := SpriteBuddyFile.parse_text(FileAccess.get_file_as_string(dir.path_join("normals.anims.json")))
	_expect(file.normals == "knight_n.png", "the normal map's name is read")
	var plain := SpriteBuddyFile.parse_text(FileAccess.get_file_as_string(dir.path_join("basic.anims.json")))
	_expect(plain.normals == "", "a file without a normal map has none")
	var normal_map := PlaceholderTexture2D.new()
	file.set_normal_texture(normal_map)
	_expect(file.canvas_texture == null, "no CanvasTexture before the sheet is loaded")
	file.texture = PlaceholderTexture2D.new()
	file.set_normal_texture(normal_map)
	_expect(file.canvas_texture != null and file.canvas_texture.diffuse_texture == file.texture and file.canvas_texture.normal_texture == normal_map, "the CanvasTexture pairs the sheet with its normal map")
	var sprite := SpriteBuddySprite2D.new()
	sprite.set_file(file)
	_expect(sprite.sheet_texture() == file.canvas_texture, "the sprite draws with the normal map")
	sprite.use_normals = false
	_expect(sprite.sheet_texture() == file.texture, "use_normals off draws the plain sheet")
	file.set_normal_texture(null)
	sprite.use_normals = true
	_expect(sprite.sheet_texture() == file.texture, "clearing the normal map draws the plain sheet")
	sprite.free()


## SpriteBuddySprite2D emits frame_event after frame_changed and before animation_finished.
func _check_frame_event_signal(dir: String) -> void:
	var file := SpriteBuddyFile.parse_text(FileAccess.get_file_as_string(dir.path_join("events.anims.json")))
	var sprite := SpriteBuddySprite2D.new()
	sprite.set_file(file)
	var log: Array[String] = []
	sprite.frame_changed.connect(func(index: int) -> void: log.append("frame %d" % index))
	sprite.frame_event.connect(func(event_name: StringName, index: int) -> void: log.append("%s %d" % [event_name, index]))
	sprite.animation_finished.connect(func(animation_name: String) -> void: log.append("done " + animation_name))
	sprite.play("swing")
	_expect(log == ["frame 0", "windup 0"], "play fires the first frame's events, got %s" % [log])
	log.clear()
	sprite.advance(500.0)
	_expect(log == ["frame 2", "hit 1", "shake 1", "done swing"], "a long tick fires skipped frames' events, got %s" % [log])
	log.clear()
	sprite.play("walk")
	log.clear()
	for i in 6:
		sprite.advance(40.0)
	_expect(log == ["frame 1", "frame 2", "step 2", "frame 0", "step 0"], "walk steps on frames 2 and 0, got %s" % [log])
	sprite.free()


## The example scene loads, shows its three slimes, and a hop goes back to each one's own
## animation when it ends.
func _check_example() -> void:
	var scene: PackedScene = load("res://examples/slime_demo.tscn")
	_expect(scene != null, "the example scene loads")
	if scene == null:
		return
	var demo := scene.instantiate()
	root.add_child(demo)
	var slimes: Array = demo.call("_slimes")
	_expect(slimes.size() == 3, "the example has 3 slimes, got %d" % slimes.size())
	var homes := ["idle", "idle", "party"]
	for i in mini(slimes.size(), homes.size()):
		var slime: SpriteBuddySprite2D = slimes[i]
		_expect(slime.playing and slime.animation == homes[i], "%s plays %s, got %s" % [slime.name, homes[i], slime.animation])
		slime.play("hop")
		slime.advance(10000.0)
		_expect(slime.playing and slime.animation == homes[i], "%s goes back to %s after a hop, got %s" % [slime.name, homes[i], slime.animation])
	demo.queue_free()


## The lighting example: the slime is drawn with its normal map so the candle's light lights it,
## the candle isn't, and the arrow keys walk the slime.
func _check_candle_example() -> void:
	var scene: PackedScene = load("res://examples/candle_demo.tscn")
	_expect(scene != null, "the candle scene loads")
	if scene == null:
		return
	var demo := scene.instantiate()
	root.add_child(demo)
	await process_frame
	var slime: SpriteBuddySprite2D = demo.get_node("World/Slime")
	var candle: SpriteBuddySprite2D = demo.get_node("World/Candle")
	_expect(slime.sheet_texture() is CanvasTexture, "the slime is drawn with its normal map")
	_expect(not (candle.sheet_texture() is CanvasTexture), "the candle is drawn unlit")
	_expect(candle.playing and candle.animation == "candle", "the candle burns, got %s" % candle.animation)
	_expect(demo.get_node("Light") is PointLight2D, "the candle has a point light")
	_expect(String(demo.status.text).contains("lighting the slime from the right"), "status: %s" % demo.status.text)
	var start := slime.position.x
	Input.action_press("ui_right")
	for i in 10:
		await process_frame
	_expect(slime.position.x > start and slime.animation == "walk", "right walks the slime right, got x %.1f %s" % [slime.position.x, slime.animation])
	Input.action_release("ui_right")
	await process_frame
	await process_frame
	_expect(slime.animation == "idle", "letting go idles, got %s" % slime.animation)
	demo.queue_free()


## The sounds example: the hop's frame events play the sound of the same name, in order, and
## the slime breathes again after.
func _check_sounds_example() -> void:
	var scene: PackedScene = load("res://examples/sounds_demo.tscn")
	_expect(scene != null, "the sounds scene loads")
	if scene == null:
		return
	var demo := scene.instantiate()
	root.add_child(demo)
	await process_frame
	for sound_name in ["jump", "land"]:
		var player := demo.get_node_or_null("Sounds/" + sound_name) as AudioStreamPlayer
		_expect(player != null and player.stream is AudioStreamWAV, "the %s sound is a WAV" % sound_name)
	var slime: SpriteBuddySprite2D = demo.get_node("Slime")
	demo.call("hop")
	slime.advance(150.0)
	_expect(demo.heard == ["jump"], "taking off plays jump, got %s" % [demo.heard])
	_expect((demo.get_node("Sounds/jump") as AudioStreamPlayer).playing, "the jump sound is playing")
	slime.advance(10000.0)
	_expect(demo.heard == ["jump", "land"], "landing plays land, got %s" % [demo.heard])
	_expect(slime.animation == "idle", "the slime idles after the hop, got %s" % slime.animation)
	_expect(String(demo.status.text) == "♪ land", "status: %s" % demo.status.text)
	# Stopped, and given a moment, so the audio server lets go of the sounds before the test quits.
	for player in demo.get_node("Sounds").get_children():
		player.stop()
	await create_timer(0.2).timeout
	demo.queue_free()
	await process_frame
