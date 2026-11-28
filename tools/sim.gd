extends SceneTree
## Zorluk testi: açgözlü bir bot her bölümü birkaç kez oynar.

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var from := 1
	var to := 30
	var runs := 12
	for a in args:
		if a.begins_with("--from="): from = int(a.substr(7))
		if a.begins_with("--to="): to = int(a.substr(5))
		if a.begins_with("--runs="): runs = int(a.substr(7))
	for n in range(from, to + 1):
		var lv := LevelGen.get_level(n)
		var wins := 0
		var moves_sum := 0
		var near := 0
		for r in runs:
			var res := play(lv, r)
			if res[0]:
				wins += 1
				moves_sum += res[1]
			elif res[2] >= 0.75:
				near += 1
		print("L%02d gc=%d st=%d cr=%d tier=%d cells=%d col=%d goal=%d par=%d  win=%d/%d  avgMoves=%s  nearMiss=%d" % [
			n, lv["goal_color"], lv["sticky"].size(), lv["crates"].size(), lv["tier"], lv["cells"].size(), lv["colors"].size(), lv["goal"], lv["par"], wins, runs,
			str(moves_sum / max(wins, 1)), near])
	quit()

func play(lv: Dictionary, seed: int) -> Array:
	var b := Board.new()
	b.setup(lv["cells"])
	for c in lv["locked"].keys(): b.locks[c] = lv["locked"][c]
	for c in lv["prefill"].keys(): b.stacks[c] = lv["prefill"][c].duplicate()
	for c in lv["crates"].keys():
		b.locks[c] = lv["crates"][c]
		b.lock_kind[c] = "crate"
	for c in lv["sticky"]: b.sticky[c] = true
	var gc: int = lv["goal_color"]
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * 31 + 7
	var tray: Array = []
	var moves := 0
	while moves < 400:
		if tray.is_empty():
			for i in 3: tray.append(b.gen_stack(rng, lv["stack"]))
		var empties := b.empty_cells()
		if empties.is_empty():
			return [false, moves, float(b.progress(gc)) / lv["goal"]]
		var best_s := -1e9
		var best_i := 0
		var best_c := empties[0]
		for i in tray.size():
			for c in empties:
				var t := b.clone()
				t.place(c, tray[i])
				var sc := (t.cleared - b.cleared) * 2.0 + (t.progress(gc) - b.progress(gc)) * 4.0 + t.empty_cells().size() * 1.0 + rng.randf() * 0.5
				# bitişik aynı renkleri ödüllendir
				for nb in Hex.neighbors(c):
					if t.has_tiles(nb) and t.has_tiles(c) and t.top(nb) == t.top(c): sc += 0.3
				if sc > best_s:
					best_s = sc; best_i = i; best_c = c
		b.place(best_c, tray[best_i])
		tray.remove_at(best_i)
		moves += 1
		if b.progress(gc) >= lv["goal"]:
			return [true, moves, 1.0]
	return [false, moves, float(b.progress(gc)) / lv["goal"]]
