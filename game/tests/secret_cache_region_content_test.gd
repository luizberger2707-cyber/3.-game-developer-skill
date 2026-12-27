extends SceneTree

const DESERT := preload("res://scenes/regions/bone_desert.tscn")
const FROZEN := preload("res://scenes/regions/frozen_mountains.tscn")
const OCEAN := preload("res://scenes/regions/lost_ocean.tscn")

func _initialize() -> void:
	var expected := [
		{"scene": DESERT, "node": "BuriedFossilCache", "id": "bone_desert_buried_fossil", "reward": 30, "item": "sandglass_fossil"},
		{"scene": FROZEN, "node": "GlacierStarCache", "id": "frozen_mountains_glacier_star", "reward": 35, "item": "glacier_star"},
		{"scene": OCEAN, "node": "DrownedPearlCache", "id": "lost_ocean_drowned_pearl", "reward": 40, "item": "drowned_pearl"}
	]
	var seen_ids: Array[String] = ["emerald_forest_hidden_seed"]
	for entry: Dictionary in expected:
		var region: Node = entry["scene"].instantiate()
		var cache := region.get_node_or_null(str(entry["node"]))
		assert(cache is SecretCache, "Each expanded region must contain its configured secret cache.")
		assert(str(cache.get("secret_id")) == str(entry["id"]), "Each regional cache must use its unique persistent ID.")
		assert(not seen_ids.has(str(entry["id"])), "Secret cache IDs must be globally unique.")
		seen_ids.append(str(entry["id"]))
		assert(int(cache.get("currency_reward")) == int(entry["reward"]), "Each regional cache must award its configured fragment amount.")
		assert(str(cache.get("item_id")) == str(entry["item"]), "Each regional cache must award its region-specific relic.")
		region.free()
	print("PASS: Desert, Frozen Mountains and Lost Ocean each contain a unique, configured secret cache.")
	quit(0)
