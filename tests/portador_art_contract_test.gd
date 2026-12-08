extends SceneTree

var failures := 0

func check(ok: bool, why: String) -> void:
	if not ok:
		failures += 1
		push_error("[PortadorArtContract] " + why)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var manifest := PortadorArtContract.read_contract()
	check(not manifest.is_empty(), "Manifest must be readable")
	if manifest.is_empty():
		quit(1)
		return
	var errors := PortadorArtContract.validate_contract(manifest)
	check(errors.is_empty(), "Technical contract must validate: " + str(errors))
	var sheets: Array = manifest["sheets"]
	for data in sheets:
		var path := str(data["path"])
		check(ResourceLoader.exists(path), "Atlas exists: " + path)
		if not ResourceLoader.exists(path):
			continue
		var atlas := load(path) as Texture2D
		check(atlas != null, "Texture loads: " + path)
		if atlas == null:
			continue
		var expected := Vector2i(int(data["sheet_width"]), int(data["sheet_height"]))
		check(Vector2i(atlas.get_size()) == expected, "Atlas dimensions match: " + path)
		var image := atlas.get_image()
		check(image != null, "Atlas image can be inspected: " + path)
		if image != null:
			check(image.detect_alpha() != Image.ALPHA_NONE, "Atlas has alpha: " + path)

	# An invalid art contract is explicitly rejected.
	var bad := manifest.duplicate(true)
	bad["source_model_id"] = "FAKE_APPROVED"
	check(not PortadorArtContract.validate_contract(bad).is_empty(), "No fake approval")
	var wrong := manifest.duplicate(true)
	wrong["sheets"][0]["frame_width"] = 447
	check(not PortadorArtContract.validate_contract(wrong).is_empty(), "Wrong cell dimensions rejected")

	# Explicitly document the known unfinished clips; never claim final animation.
	var coverage: Array = manifest["animation_coverage"]
	var complete_count := 0
	var unfinished_count := 0
	for entry in coverage:
		if entry["status"] == "complete":
			complete_count += 1
		else:
			unfinished_count += 1
	check(unfinished_count > 0, "Legacy art remains in review until replaced")
	print("[PortadorArtContract] legacy atlas metadata and dimensions verified; %d states not complete" % unfinished_count)
	quit(1 if failures > 0 else 0)
