extends Node
## Stockpiled consumables: scrap, components, food, water, medical.
## (Power lives in PowerGrid; it's capacity, not a stockpile.)
##
## Costs are dictionaries, e.g. {"scrap": 4, "components": 1}.
## spend() is all-or-nothing: if you can't afford every part, nothing is taken.


func get_amount(supply_id: String) -> int:
	return GameState.supplies.get(supply_id, 0)


## Negative amounts remove supplies, never going below zero.
func add(supply_id: String, amount: int) -> void:
	var before := get_amount(supply_id)
	var after := maxi(0, before + amount)
	GameState.supplies[supply_id] = after
	if after != before:
		EventBus.supply_changed.emit(supply_id, after, after - before)


func can_afford(cost: Dictionary) -> bool:
	for id in cost:
		if get_amount(id) < int(cost[id]):
			return false
	return true


func spend(cost: Dictionary) -> bool:
	if not can_afford(cost):
		return false
	for id in cost:
		add(id, -int(cost[id]))
	return true
