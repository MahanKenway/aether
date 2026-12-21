extends RefCounted
## Planner works on primitive arrays, so fixtures need no EnemyData/assets.
static func plan(costs: PackedInt32Array, ranged: PackedByteArray, budget: int, slots: int, rng: RandomNumberGenerator) -> PackedInt32Array:
	var chosen := PackedInt32Array()
	var melee_count := 0
	var ranged_count := 0
	var remaining := maxi(0, budget)
	while chosen.size() < mini(8, maxi(0, slots)):
		var want_ranged := (ranged_count + 1) * 3 <= melee_count
		var candidates := PackedInt32Array()
		for i in costs.size():
			if maxi(1, costs[i]) <= remaining and bool(ranged[i]) == want_ranged:
				candidates.append(i)
		if candidates.is_empty() and want_ranged:
			for i in costs.size():
				if maxi(1, costs[i]) <= remaining and ranged[i] == 0:
					candidates.append(i)
		if candidates.is_empty():
			break
		var index := candidates[rng.randi_range(0, candidates.size() - 1)]
		chosen.append(index)
		remaining -= maxi(1, costs[index])
		if ranged[index] != 0:
			ranged_count += 1
		else:
			melee_count += 1
	return chosen
