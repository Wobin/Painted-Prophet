local FAMILIES = {
	{ id = "nurgle", label = "Nurgle (green) effects", description = "The green ground effects of Rodin Karnak's fight: the dance rings and their splatter, the teeth indicator, the green projectile and its burst." },
	{ id = "warp", label = "Warp (red) effects", description = "The red effects of the fight: the moving walls, the barrier ring, the red projectile, its burst and impact clouds, and the force-push shockwave with its warning." },
}

local PARTS = {
	{ id = "rings", label = "Dance rings", description = "The four rings on the floor, their centre and the fire in the middle." },
	{ id = "splash", label = "Ring splash", description = "The splash that covers the unsafe rings." },
	{ id = "teeth", label = "Teeth indicator", description = "The spores and glow on the teeth, and their burst." },
	{ id = "green_projectile", label = "Green projectile", description = "The green projectile in flight, its burst and its impact." },
	{ id = "warning", label = "Shockwave warning", description = "The pulse on the staff and the marking on the floor." },
	{ id = "forcepush", label = "Force-push", description = "The shockwave itself." },
	{ id = "red_projectile", label = "Red projectile", description = "The red projectile in flight, its burst and its impact." },
	{ id = "walls", label = "Walls", description = "The smoke and lightning of the moving walls." },
	{ id = "barrier", label = "Barrier ring", description = "The smoke of the barrier ring. Its flames keep the game's colour." },
}

local localization = {
	mod_name = { en = "Painted Prophet" },
	mod_description = { en = "Recolours the Spillway boss fight: pick a colour or a rainbow for Rodin Karnak's green Nurgle ground effects and red warp effects." },
	copies_restart = { en = "Painted Prophet: the recoloured copies of the boss's effects cannot be used until the game restarts. Until then most effects keep the game's colours." },
	copies_unusable = { en = "Painted Prophet: this version does not match the current game files, so most effects keep the game's colours until Painted Prophet is updated." },
	copies_damaged = { en = "Painted Prophet: some of the mod's files are damaged or incomplete, so most effects keep the game's colours. They are rebuilt at the next game start. If this notice returns, reinstall Painted Prophet." },
	copies_unwritable = { en = "Painted Prophet: the recoloured copies could not be written to disk, so most effects keep the game's colours. The reason is in the console log." },
	copies_displaced = { en = "Painted Prophet: another mod replaces the same game file, so most effects keep the game's colours." },
	copies_preparing = { en = "Recoloured copies: being prepared. This takes a moment after the first launch of a new version." },
	copies_checking = { en = "Recoloured copies: still being checked." },
	copies_waiting = { en = "Recoloured copies: ready. They load in a mission when a part that uses them is coloured." },
	copies_loaded = { en = "Recoloured copies: loaded." },
	copies_off = { en = "Recoloured copies: not in use this session. The reason is in the console log." },
	check_counts = { en = "Boss effects seen: %d, coloured: %d. Details are in the console log." },
	game_format_changed = { en = "Painted Prophet: this game update changed the effect file format. Most effects keep the game's colours until Painted Prophet is updated." },
	game_format_unknown = { en = "Painted Prophet: could not read the game's effect file format. Most effects keep the game's colours this session." },
	base_options = { en = "Base options" },
	debug_logging = { en = "Debug logging" },
	debug_logging_description = { en = "Writes the /pp_check report to the console log at launch, and again after a mission in which the boss's effects appeared." },
	pp_check_description = { en = "Painted Prophet: show the setup state in chat and write the details to the console log." },
	mode_group = { en = "Same as group" },
	mode_stock = { en = "Base" },
	mode_custom = { en = "Set colour" },
	mode_rainbow = { en = "Rainbow" },
}

local function add_colour_texts(prefix)
	localization[prefix .. "colour"] = { en = "Set colour" }
	localization[prefix .. "brightness"] = { en = "Brightness (8 = normal)" }
	localization[prefix .. "brightness_description"] = { en = "Overall brightness. 8 matches the stock effect, 1 is the faintest, 15 the strongest." }
end

for i = 1, #FAMILIES do
	local family = FAMILIES[i]
	local prefix = family.id .. "_"

	localization[prefix .. "group"] = { en = family.label }
	localization[prefix .. "mode"] = { en = "Group colour" }
	localization[prefix .. "mode_description"] = { en = family.description .. "\n\nEvery part below set to Same as group uses this. Base leaves the game's colour." }
	add_colour_texts(prefix)
end

for i = 1, #PARTS do
	local part = PARTS[i]
	local prefix = part.id .. "_"

	localization[prefix .. "mode"] = { en = part.label }
	localization[prefix .. "mode_description"] = { en = part.description .. "\n\nSame as group uses the group colour above. Base leaves the game's colour." }
	add_colour_texts(prefix)
end

return localization
