return function(mod, data, cache)
	local math_floor = math.floor
	local string_format = string.format

	local ENEMY_ASSETS = "content/characters/enemy/enemy_character_assets"
	local WHITE_BELOW = 0.2
	local REGISTER_SECONDS = 0.003
	local REGISTER_COUNT = 32
	local FILES = 1 + #data.streams

	local host = {}
	local _redirect
	local _handles = {}
	local _state = "off"
	local _usable = false
	local _quitting = false
	local _names = {}
	local _store
	local _next = 0
	local clock = cache.clock

	-- Package record

	local function store()
		_store = _store or mod:persistent_table("effect_copies")

		return _store
	end

	local function package_manager()
		local manager = Managers.package

		if manager and not rawget(manager, "__deleted") then
			return manager
		end

		return nil
	end

	local function level_world_exists()
		local worlds = Managers.world

		return worlds ~= nil and worlds:has_world("level_world") == true
	end

	-- Registration

	local function host_in_use(saved)
		if saved.registered then
			return false
		end

		local manager = package_manager()

		if manager and manager:has_loaded(data.package) then
			return true
		end

		local opens = _redirect.opens and _redirect.opens(data.stock)

		return type(opens) == "number" and opens > 0
	end

	local function register_file(i)
		if i == 1 then
			_handles[1] = _redirect.register(mod, { stock = data.stock, file = cache.path(data.stock .. "-" .. data.key .. ".host"), sha256 = data.sha256, late = true })
		else
			local stream = data.streams[i - 1]

			_handles[i] = _redirect.register(mod, { stock = "data/pc/" .. stream, file = cache.path(stream), virtual = true, late = true })
		end
	end

	function host.register(redirect)
		_redirect = redirect

		if not redirect then
			return
		end

		local saved = store()

		if host_in_use(saved) then
			_redirect = nil
			_state = "in use"

			return
		end

		local status = cache.begin()

		if status == "ready" then
			for i = 1, FILES do
				register_file(i)
			end

			saved.registered = true
			_state = "pending"
		elseif status == "unpacking" then
			_state = "unpacking"
		else
			_state = "unwritable"
		end
	end

	local function register_some()
		local started = clock and clock()
		local count = 0

		while _next <= FILES do
			register_file(_next)

			_next = _next + 1
			count = count + 1

			if _next <= FILES and (count >= REGISTER_COUNT or (started and clock() - started >= REGISTER_SECONDS)) then
				return
			end
		end

		store().registered = true
		_state = "pending"
	end

	local function prepare()
		if _next == 0 then
			local status = cache.step()

			if status == "failed" then
				_state = "unwritable"
			end

			if status ~= "ready" then
				return
			end

			_next = 1
		end

		if _redirect.ready() then
			register_some()
		end
	end

	local function intact(i)
		local expected = i == 1 and data.payload_sha256 or data.streams[i - 1]
		local hash = _handles[i].payload_hash

		return type(hash) == "string" and hash:sub(1, #expected) == expected
	end

	local function settle()
		if _state ~= "pending" or not _redirect.ready() then
			return
		end

		local result, failed, rebuild = "active", 0, false

		for i = 1, #_handles do
			local state = _redirect.state(_handles[i])

			if state == "pending" then
				return
			elseif state ~= "active" and state ~= "shared" then
				failed = failed + 1

				if i > 1 and state == "refused" then
					rebuild = true
					result = result == "active" and "damaged" or result
				else
					result = state
				end
			elseif not intact(i) then
				failed = failed + 1
				rebuild = true
				result = result == "active" and "damaged" or result
			end
		end

		_state = result

		if rebuild then
			cache.invalidate()
		end

		mod:info("effect copies: files %s, %d of %d usable", result, #_handles - failed, #_handles)
	end

	-- Load and release

	local function load_package(manager)
		local record = { loaded = false, key = data.key }

		store().record = record
		record.id = manager:load(data.package, "Painted Prophet", function()
			record.loaded = true
		end, true)
	end

	local function release()
		local saved = store()
		local record = saved.record
		local manager = package_manager()

		_usable = false
		saved.record = nil

		if record and record.id and manager then
			manager:release(record.id)
		end
	end

	local function can_load(manager)
		local game_mode = Managers.state and Managers.state.game_mode

		return game_mode ~= nil and game_mode:game_mode_name() ~= "hub" and manager:has_loaded(ENEMY_ASSETS)
	end

	local function resources_present()
		local missing = 0

		for type_name, names in pairs(data.needs) do
			for i = 1, #names do
				if not Application.can_get_resource(type_name, names[i]) then
					missing = missing + 1
				end
			end
		end

		if missing > 0 then
			_state = "incomplete"

			mod:info("effect copies: %d game resources they use are missing, so they stay off", missing)
		end

		return missing == 0
	end

	function host.update(in_level, wanted)
		if _state == "pending" then
			settle()
		elseif _state == "unpacking" then
			prepare()
		end

		local record = store().record

		if not in_level then
			if record and not level_world_exists() then
				release()
			end

			return
		end

		if not _redirect then
			return
		end

		if record then
			_usable = record.key == data.key
		elseif wanted and _state == "active" then
			local manager = package_manager()

			if manager and can_load(manager) and resources_present() then
				load_package(manager)

				_usable = true
			end
		end
	end

	-- Copies

	function host.copy_name(name, hue, saturation)
		local source = data.copies[name]

		if not source or not _usable then
			return nil
		end

		local record = store().record

		if not record or not record.loaded then
			return nil
		end

		local id = source.id

		if not source.baked then
			local copy = _names[id]

			if not copy then
				copy = data.copy_prefix .. id
				_names[id] = copy
			end

			return copy
		end

		local slot = saturation < WHITE_BELOW and data.hues or math_floor(hue * data.hues + 0.5) % data.hues
		local names = _names[id]

		if not names then
			names = {}
			_names[id] = names
		end

		local copy = names[slot]

		if not copy then
			copy = string_format("%s%s_%02d", data.copy_prefix, id, slot)
			names[slot] = copy
		end

		return copy
	end

	function host.leave_level()
		_usable = false

		if _quitting then
			release()
		end
	end

	function host.quit()
		_quitting = true
	end

	function host.release_now()
		cache.release()
		release()
	end

	-- Report

	function host.state()
		return _state
	end

	function host.status()
		local record = store().record

		if _state == "pending" then
			return "copies_checking"
		elseif _state == "unpacking" then
			return "copies_preparing"
		elseif _state ~= "active" then
			return "copies_off"
		end

		return record and record.loaded and "copies_loaded" or "copies_waiting"
	end

	function host.report()
		settle()

		local record = store().record
		local opens = _redirect and _redirect.opens and _redirect.opens(data.stock)

		return string_format("effect copies: files %s, package %s, opens=%s, folder %s", _state, record and (record.loaded and "loaded" or "loading") or "not loaded", tostring(opens), tostring(cache.where()))
	end

	return host
end
