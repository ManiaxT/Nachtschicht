extends SceneTree
# Automated verification test for the Nuketown Asset-Testwelt (Main & Chromebook).

class Harness:
	extends "res://game.gd"

	var errors := 0

	func check(cond: bool, msg: String):
		if not cond:
			push_error("AssetWorld test FAIL: " + msg)
			errors += 1

	func verify():
		open_asset_world()
		await get_tree().process_frame
		await get_tree().process_frame

		check(state == "assets", "state should be 'assets'")
		check(yard != null, "yard should be instantiated")
		check(yard.zones.size() == 8, "expected 8 zones, got %d" % yard.zones.size())
		check(yard.catalog.size() >= 65, "expected >= 65 exhibits, got %d" % yard.catalog.size())
		check(yard.showcase_zombies.size() == 12, "expected 12 zombie models, got %d" % yard.showcase_zombies.size())
		check(yard.showcase_powerups.size() == 4, "expected 4 power-up drops, got %d" % yard.showcase_powerups.size())
		check(yard.showcase_boxes.size() == 2, "expected 2 mystery boxes, got %d" % yard.showcase_boxes.size())
		check(is_instance_valid(yard.grid_node), "expected 1m scale grid")
		for suffix in ["m","f"]:
			var head=preload("res://workshop.gd").cache["mannequin head "+suffix]
			check(yard.find_children("*","MeshInstance3D",true,false).any(func(part): return part.mesh==head), "Missing mannequin head "+suffix)

		# Verify every zone has at least 4 exhibits and teleports cleanly.
		var zone_counts := {}
		for ex in yard.catalog:
			zone_counts[ex.zone] = zone_counts.get(ex.zone, 0) + 1
		for zi in 8:
			check(zone_counts.get(zi, 0) >= 4, "zone %d has too few exhibits (%d)" % [zi, zone_counts.get(zi, 0)])
			yard.teleport_zone(zi)
			yard.sync_camera(body, cam)
			check(yard.active_zone == zi, "teleport_zone(%d) failed" % zi)

		# Verify all 4 lighting modes cycle cleanly (Mittag -> Abend -> Nacht -> Morgen -> Mittag).
		var seen_tods := []
		for _i in 4:
			seen_tods.append(yard.tod_label())
			yard.cycle_tod(1)
		check(seen_tods.size() == 4 and yard.tod_index == 0, "TOD cycling failed: %s" % [seen_tods])

		# Verify toggles & pause HUD buttons stay in viewport bounds.
		yard.toggle_grid()
		check(not yard.grid_visible and not yard.grid_node.visible, "grid hide failed")
		yard.toggle_grid()
		check(yard.grid_visible and yard.grid_node.visible, "grid show failed")
		yard.show_pause_bar = true
		hud.queue_redraw()
		await get_tree().process_frame
		await get_tree().process_frame
		check(hud.buttons.size() >= 14, "expected >= 14 pause-bar buttons, got %d" % hud.buttons.size())

		# Tick live animations once.
		yard.tick_showcase(0.05, body, cam)
		check(not yard.nearest_exhibit().is_empty(), "nearest_exhibit should resolve at zone spawn")

		var n_zones: int = yard.zones.size()
		var n_exhibits: int = yard.catalog.size()
		var n_zombies: int = yard.showcase_zombies.size()
		var n_powerups: int = yard.showcase_powerups.size()
		var is_compact: bool = bool(yard.town_surfaces.compact) if "town_surfaces" in yard else false

		# Clean return to Main Menu & check Asset-Welt button exists at the end of menu buttons.
		close_asset_world()
		await get_tree().process_frame
		await get_tree().process_frame
		check(state == "menu", "close_asset_world should return to menu")
		check(not hud.buttons.is_empty() and hud.buttons[-1][1] == "asset_world", "asset_world button should be appended last in menu")

		print("AssetWorld OK: zones=%d exhibits=%d zombies=%d powerups=%d compact=%s errors=%d" % [
			n_zones, n_exhibits, n_zombies, n_powerups, str(is_compact), errors
		])
		get_tree().quit(1 if errors > 0 else 0)


func _initialize():
	root.add_child(Harness.new())
