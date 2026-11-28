class_name Board
extends RefCounted
## Oyun mantığı (görselden bağımsız). Bir yerleştirmenin sonucunu olay listesi olarak üretir.
## Engeller:
##  - locks: kapalı petek (mum mühür veya tahta kasa); yanında patlama oldukça sayaç azalır
##  - sticky: yapışkan bal; bu yığından dilim akmaz (ama gelebilir). Yanında/üstünde patlama olunca çözülür.

const CLEAR_AT := 10

var locks: Dictionary = {}       # Vector2i -> int (0 = açık, >0 = kapalı sayaç)
var lock_kind: Dictionary = {}   # Vector2i -> "seal" | "crate"
var sticky: Dictionary = {}      # Vector2i -> true
var stacks: Dictionary = {}      # Vector2i -> Array[int] (0. eleman en alt)
var cleared := 0
var cleared_by_color: Dictionary = {}   # renk -> sayı


func setup(cells: Array[Vector2i]) -> void:
	locks.clear()
	lock_kind.clear()
	sticky.clear()
	stacks.clear()
	cleared_by_color.clear()
	cleared = 0
	for c in cells:
		locks[c] = 0
		stacks[c] = []


func clone() -> Board:
	var b := Board.new()
	b.locks = locks.duplicate()
	b.lock_kind = lock_kind.duplicate()
	b.sticky = sticky.duplicate()
	for k in stacks.keys():
		b.stacks[k] = stacks[k].duplicate()
	b.cleared = cleared
	b.cleared_by_color = cleared_by_color.duplicate()
	return b


## Hedefe ilerleme: goal_color < 0 ise tüm dilimler, değilse sadece o renk
func progress(goal_color: int) -> int:
	if goal_color < 0:
		return cleared
	return int(cleared_by_color.get(goal_color, 0))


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
		# yapışkan yığınlar dilim veremez
		var givers: Array[Vector2i] = []
		for g in group:
			if not sticky.has(g):
				givers.append(g)
		var target := c
		if not sticky.has(c) and not group.is_empty():
			target = _best_target(c, group)
		var moved := false
		if target == c:
			for nb in givers:
				_move(nb, c, events)
				moved = true
				if not queue.has(nb):
					queue.push_back(nb)
			if moved:
				queue.push_front(c)
				continue
		else:
			_move(c, target, events)
			if not queue.has(c):
				queue.push_back(c)
			queue.push_front(target)
			continue
		# akış yok: patlama var mı?
		if _try_clear(c, events):
			queue.push_back(c)
			for nb in Hex.neighbors(c):
				if has_tiles(nb) and not queue.has(nb):
					queue.push_back(nb)
	return events


func _best_target(c: Vector2i, group: Array[Vector2i]) -> Vector2i:
	var best := c
	var best_score: int = run_len(c) * 1000 + stacks[c].size() * 10 + 5
	for g in group:
		var sc: int = run_len(g) * 1000 + stacks[g].size() * 10
		if sticky.has(g):
			sc += 500  # yapışkan yığın alıcı olmaya daha uygun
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


func _count_clear(col: int, n: int) -> void:
	cleared += n
	cleared_by_color[col] = int(cleared_by_color.get(col, 0)) + n


## Patlamanın çevresine etkisi: kapalı petekler ve yapışkan bal
func _hit_around(c: Vector2i, events: Array) -> void:
	if sticky.has(c):
		sticky.erase(c)
		events.append({"t": "unstick", "at": c})
	for nb in Hex.neighbors(c):
		if locks.has(nb) and int(locks[nb]) > 0:
			locks[nb] = int(locks[nb]) - 1
			events.append({"t": "unlock", "at": nb, "left": locks[nb]})
		if sticky.has(nb):
			sticky.erase(nb)
			events.append({"t": "unstick", "at": nb})


func _try_clear(c: Vector2i, events: Array) -> bool:
	var n := run_len(c)
	if n < CLEAR_AT:
		return false
	var col := top(c)
	for i in n:
		stacks[c].pop_back()
	_count_clear(col, n)
	events.append({"t": "clear", "at": c, "n": n, "color": col})
	_hit_around(c, events)
	return true


# ---------- Yeni yığın üretimi ----------

## params: colors (Array[int]), min_tiles, max_tiles, max_runs, help (0..1)
func gen_stack(rng: RandomNumberGenerator, p: Dictionary) -> Array:
	var colors: Array = p["colors"]
	var n_tiles := rng.randi_range(int(p["min_tiles"]), int(p["max_tiles"]))
	var n_runs := rng.randi_range(1, mini(int(p["max_runs"]), n_tiles))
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
	sticky.erase(c)
	return n


## Takas: iki yığının yerini değiştirir (yapışkanlık yığınla birlikte gider)
func swap(a: Vector2i, b: Vector2i) -> Array:
	var tmp: Array = stacks[a]
	stacks[a] = stacks[b]
	stacks[b] = tmp
	var sa := sticky.has(a)
	var sb := sticky.has(b)
	sticky.erase(a)
	sticky.erase(b)
	if sa:
		sticky[b] = true
	if sb:
		sticky[a] = true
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
			_count_clear(col, n)
			events.append({"t": "clear", "at": c, "n": n, "color": col})
			_hit_around(c, events)
			touched.append(c)
	for c in touched:
		if has_tiles(c):
			events.append_array(resolve(c))
	return events
