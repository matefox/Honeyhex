class_name Board
extends RefCounted
## Oyun mantığı (görselden bağımsız). Bir yerleştirmenin sonucunu olay listesi olarak üretir.

const CLEAR_AT := 10

var locks: Dictionary = {}    # Vector2i -> int (0 = açık, >0 = kilitli sayaç)
var stacks: Dictionary = {}   # Vector2i -> Array[int] (0. eleman en alt)
var cleared := 0


func setup(cells: Array[Vector2i]) -> void:
	locks.clear()
	stacks.clear()
	for c in cells:
		locks[c] = 0
		stacks[c] = []


func clone() -> Board:
	var b := Board.new()
	b.locks = locks.duplicate()
	for k in stacks.keys():
		b.stacks[k] = stacks[k].duplicate()
	b.cleared = cleared
	return b


func is_cell(c: Vector2i) -> bool:
	return locks.has(c)


func is_open(c: Vector2i) -> bool:
	return locks.has(c) and int(locks[c]) == 0


func has_tiles(c: Vector2i) -> bool:
	return stacks.has(c) and not stacks[c].is_empty()


func is_empty_cell(c: Vector2i) -> bool:
	return is_open(c) and stacks[c].is_empty()


func empty_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for c in locks.keys():
		if is_empty_cell(c):
			out.append(c)
	return out


func top(c: Vector2i) -> int:
	return int(stacks[c][-1])


func run_len(c: Vector2i) -> int:
	var s: Array = stacks[c]
	if s.is_empty():
		return 0
	var col: int = s[-1]
	var n := 0
	for i in range(s.size() - 1, -1, -1):
		if int(s[i]) == col:
			n += 1
		else:
			break
	return n


## Yığını yerleştir ve zincirleme akışları çöz. Olay listesi döner.
func place(c: Vector2i, stack: Array) -> Array:
	stacks[c] = stack.duplicate()
	return resolve(c)


func resolve(start: Vector2i) -> Array:
	var events: Array = []
	var queue: Array[Vector2i] = [start]
	var guard := 0
	while not queue.is_empty() and guard < 600:
		guard += 1
		var c: Vector2i = queue.pop_front()
		if not has_tiles(c):
			continue
		var col := top(c)
		var group: Array[Vector2i] = []
		for nb in Hex.neighbors(c):
			if has_tiles(nb) and top(nb) == col:
				group.append(nb)
		if group.is_empty():
			if _try_clear(c, events):
				queue.push_back(c)
				for nb in Hex.neighbors(c):
					if has_tiles(nb) and not queue.has(nb):
						queue.push_back(nb)
			continue
		var target := _best_target(c, group)
		if target == c:
			for nb in group:
				_move(nb, c, events)
				if not queue.has(nb):
					queue.push_back(nb)
			queue.push_front(c)
		else:
			_move(c, target, events)
			if not queue.has(c):
				queue.push_back(c)
			queue.push_front(target)
	return events


func _best_target(c: Vector2i, group: Array[Vector2i]) -> Vector2i:
	var best := c
	var best_score: int = run_len(c) * 1000 + stacks[c].size() * 10 + 5
	for g in group:
		var sc: int = run_len(g) * 1000 + stacks[g].size() * 10
		if sc > best_score:
			best = g
			best_score = sc
	return best


func _move(from: Vector2i, to: Vector2i, events: Array) -> void:
	var n := run_len(from)
	var col := top(from)
	for i in n:
		stacks[to].append(stacks[from].pop_back())
	events.append({"t": "move", "from": from, "to": to, "n": n, "color": col})


func _try_clear(c: Vector2i, events: Array) -> bool:
	var n := run_len(c)
	if n < CLEAR_AT:
		return false
	var col := top(c)
	for i in n:
		stacks[c].pop_back()
	cleared += n
	events.append({"t": "clear", "at": c, "n": n, "color": col})
	for nb in Hex.neighbors(c):
		if locks.has(nb) and int(locks[nb]) > 0:
			locks[nb] = int(locks[nb]) - 1
			events.append({"t": "unlock", "at": nb, "left": locks[nb]})
	return true


# ---------- Yeni yığın üretimi ----------

## params: colors (Array[int]), min_tiles, max_tiles, max_runs, help (0..1)
func gen_stack(rng: RandomNumberGenerator, p: Dictionary) -> Array:
	var colors: Array = p["colors"]
	var n_tiles := rng.randi_range(int(p["min_tiles"]), int(p["max_tiles"]))
	var n_runs := rng.randi_range(1, mini(int(p["max_runs"]), n_tiles))
	# tahtadaki üst renkler (yardım için)
	var tops: Array = []
	for c in stacks.keys():
		if has_tiles(c):
			tops.append(top(c))
	var picked: Array = []
	for r in n_runs:
		var col: int
		var tries := 0
		while true:
			if r == n_runs - 1 and not tops.is_empty() and rng.randf() < float(p["help"]):
				col = int(tops[rng.randi() % tops.size()])
			else:
				col = int(colors[rng.randi() % colors.size()])
			tries += 1
			if picked.is_empty() or col != picked[-1] or tries > 8:
				break
		picked.append(col)
	# dilimleri parçalara böl
	var sizes: Array = []
	for r in n_runs:
		sizes.append(1)
	for i in n_tiles - n_runs:
		sizes[rng.randi() % n_runs] += 1
	var out: Array = []
	for r in n_runs:
		for i in sizes[r]:
			out.append(picked[r])
	return out


# ---------- Güçlendiriciler ----------

## Çekiç: yığını tamamen kaldırır (hedefe sayılmaz)
func hammer(c: Vector2i) -> int:
	var n: int = stacks[c].size()
	stacks[c] = []
	return n


## Takas: iki yığının yerini değiştirir, sonra ikisi için akışları çözer
func swap(a: Vector2i, b: Vector2i) -> Array:
	var tmp: Array = stacks[a]
	stacks[a] = stacks[b]
	stacks[b] = tmp
	var events := resolve(a)
	events.append_array(resolve(b))
	return events


## Renk bombası: bu renk hangi yığının tepesindeyse patlar (hedefe sayılır)
func bomb(col: int) -> Array:
	var events: Array = []
	var touched: Array[Vector2i] = []
	for c in stacks.keys():
		if has_tiles(c) and top(c) == col:
			var n := run_len(c)
			for i in n:
				stacks[c].pop_back()
			cleared += n
			events.append({"t": "clear", "at": c, "n": n, "color": col})
			for nb in Hex.neighbors(c):
				if locks.has(nb) and int(locks[nb]) > 0:
					locks[nb] = int(locks[nb]) - 1
					events.append({"t": "unlock", "at": nb, "left": locks[nb]})
			touched.append(c)
	for c in touched:
		if has_tiles(c):
			events.append_array(resolve(c))
	return events
