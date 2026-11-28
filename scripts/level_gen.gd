class_name LevelGen
## Bölümleri kodla üretir: tahta şekli, renk sayısı, hedef, kilitler, başlangıç yığınları.
## Zorluk "testere dişi" gibi ilerler: her 5. bölüm zor, her 10. bölüm çok zor.

const WORLD_SIZE := 15


static func world_of(n: int) -> int:
	return int((n - 1) / WORLD_SIZE) % 4 + 1


static func get_level(n: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = n * 7919 + 13
	var hard := n % 5 == 0 and n > 4
	var super_hard := n % 10 == 0
	var tier := 2 if super_hard else (1 if hard else 0)

	# --- tahta şekli ---
	var cells: Array[Vector2i] = []
	var shape := 0
	if n <= 3:
		shape = 0
	elif n <= 7:
		shape = 1
	else:
		shape = 2 + (rng.randi() % 4)
		if tier > 0 and shape == 5:
			shape = 3
	if tier > 0 and n >= 10:
		shape = 4 if n < 60 else 3
	elif tier == 2:
		shape = 1
	for c in Hex.hexagon(3):
		var d := Hex.dist(c, Vector2i.ZERO)
		var keep := false
		match shape:
			0: keep = d <= 2
			1: keep = d <= 2 or (d == 3 and _is_corner(c))
			2: keep = d <= 2 or (d == 3 and not _is_corner(c) and (c.x + c.y * 2) % 3 != 0)
			3: keep = not _is_corner(c)
			4: keep = absi(c.y) <= 2
			5: keep = true
		if keep:
			cells.append(c)

	# --- renkler ---
	var ncol := 3
	if n >= 3: ncol = 4
	if n >= 6: ncol = 5
	if n >= 11: ncol = 6
	if n >= 21: ncol = 7
	if n >= 999: ncol = 8
	if tier > 0 and n >= 5:
		ncol = mini(ncol + 1, 7)
	var palette: Array = []
	var order: Array = range(Pal.TILE.size())
	for i in order.size():
		var j := rng.randi() % order.size()
		var tmp = order[i]
		order[i] = order[j]
		order[j] = tmp
	for i in ncol:
		palette.append(order[i])

	# --- hedef: 1. bölüm 10 dilim, sonra yavaş yavaş artar ---
	var goal := 10 + (n - 1) * 4
	if n > 30:
		goal = 126 + (n - 30) * 3
	if n > 60:
		goal = mini(216 + (n - 60), 240)
	if tier == 1:
		goal = int(goal * 1.2)
	elif tier == 2:
		goal = int(goal * 1.35)
	goal = int(round(goal / 5.0) * 5)

	# --- yığın ayarları ---
	var max_tiles := clampi(3 + n / 4, 4, 7)
	var min_tiles := 2 if n < 12 else 3
	var max_runs := 1 if n <= 1 else (2 if n < 10 else 3)
	var help := clampf(0.75 - n * 0.012, 0.3, 0.75) - tier * 0.2 - (0.15 if tier > 0 and n >= 15 else 0.0)

	# --- kilitli petekler ---
	var locked: Dictionary = {}
	if n >= 6:
		var nlock := 1 + int(n > 12) + int(n > 22) + tier
		var outer: Array = []
		for c in cells:
			if Hex.dist(c, Vector2i.ZERO) >= 2:
				outer.append(c)
		for i in nlock:
			if outer.is_empty():
				break
			var c: Vector2i = outer.pop_at(rng.randi() % outer.size())
			locked[c] = rng.randi_range(1, 2 + tier)

	# --- başlangıç yığınları ---
	var prefill: Dictionary = {}
	if n >= 3:
		var np := mini(2 + n / 3, int(cells.size() * 0.3)) + tier * 2 + (1 if tier > 0 and n >= 15 else 0)
		var free: Array = []
		for c in cells:
			if not locked.has(c):
				free.append(c)
		var tmp_board := Board.new()
		tmp_board.setup(cells)
		var p := {"colors": palette, "min_tiles": 2, "max_tiles": mini(5, max_tiles), "max_runs": 2, "help": 0.0}
		for i in np:
			if free.is_empty():
				break
			var c: Vector2i = free.pop_at(rng.randi() % free.size())
			prefill[c] = tmp_board.gen_stack(rng, p)

	# --- tahta kasalar (3. bölgeden itibaren, 3 vuruşta kırılır) ---
	var crates: Dictionary = {}
	if n >= 31:
		var ncr := 1 + int(n > 40)
		var cand: Array = []
		for c in cells:
			if not locked.has(c) and not prefill.has(c) and Hex.dist(c, Vector2i.ZERO) >= 1:
				cand.append(c)
		for i in ncr:
			if cand.is_empty():
				break
			var c: Vector2i = cand.pop_at(rng.randi() % cand.size())
			crates[c] = 3

	# --- yapışkan bal (2. bölgeden itibaren, başlangıç yığınlarında) ---
	var sticky: Array = []
	if n >= 16 and not prefill.is_empty():
		var nst := mini(1 + int(n > 25) + int(tier == 1), prefill.size())
		var keys: Array = prefill.keys()
		for i in nst:
			sticky.append(keys.pop_at(rng.randi() % keys.size()))

	# --- renk hedefi (bazı bölümlerde: sadece bir rengi patlat) ---
	var goal_color := -1
	if n >= 21 and n % 4 == 1 and tier == 0:
		goal_color = int(palette[rng.randi() % palette.size()])
		goal = maxi(15, int(round(goal * 0.18 / 5.0) * 5))

	var par := int(ceil(goal / minf(2.4 + n * 0.045, 4.0)))
	if goal_color >= 0:
		par = int(ceil(par * 2.6))
	return {
		"n": n, "cells": cells, "colors": palette, "goal": goal, "tier": tier,
		"locked": locked, "prefill": prefill, "par": par, "crates": crates, "sticky": sticky,
		"goal_color": goal_color, "endless": false,
		"stack": {"colors": palette, "min_tiles": min_tiles, "max_tiles": max_tiles,
			"max_runs": max_runs, "help": help},
	}


static func _is_corner(c: Vector2i) -> bool:
	return Hex.dist(c, Vector2i.ZERO) == 3 and (c.x == 0 or c.y == 0 or c.x + c.y == 0)


## Sonsuz mod: skor arttıkça zorlaşır
static func endless(score: int) -> Dictionary:
	var cells: Array[Vector2i] = []
	for c in Hex.hexagon(3):
		if not _is_corner(c):
			cells.append(c)
	var ncol := clampi(4 + score / 700, 4, 7)
	var palette: Array = []
	for i in ncol:
		palette.append(i)
	return {
		"n": 0, "cells": cells, "colors": palette, "goal": 0, "tier": 0,
		"locked": {}, "prefill": {}, "par": 0, "crates": {}, "sticky": [], "goal_color": -1, "endless": true,
		"stack": {"colors": palette, "min_tiles": 2 + mini(score / 1500, 2), "max_tiles": clampi(4 + score / 900, 4, 7),
			"max_runs": clampi(2 + score / 1200, 2, 3), "help": clampf(0.65 - score / 6000.0, 0.15, 0.65)},
	}
