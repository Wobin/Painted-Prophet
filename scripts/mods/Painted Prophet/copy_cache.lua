return function(mod, data, env)
	local pcall = pcall
	local tostring = tostring
	local type = type
	local table_concat = table.concat

	local Mods = rawget(_G, "Mods")
	local lua = env or (Mods and Mods.lua) or {}
	local io_lib, os_lib, ffi = lua.io, lua.os, lua.ffi
	local clock = type(os_lib) == "table" and type(os_lib.clock) == "function" and os_lib.clock or nil

	local PACK = "payload/copies/copies.pack"
	local LOCAL_FOLDER = "payload/copies/cache/"
	local GAME_FOLDERS = { "\\Fatshark\\Darktide\\", "\\Fatshark\\MicrosoftStore\\Darktide\\" }
	local MARKER = "complete"
	local CHUNK = 262144
	local FRAME_SECONDS = 0.004
	local FRAME_BYTES = 1048576
	local FRAME_STEPS = 48

	local cache = { clock = clock }
	local _status = "idle"
	local _reason
	local _place
	local _places = {}
	local _try = 1
	local _job
	local _entries = {}
	local _wanted = {}

	-- Entries

	local function add_entry(name, size)
		_entries[#_entries + 1] = { name = name, size = size }
		_wanted[name] = true
	end

	add_entry(data.stock .. "-" .. data.key .. ".host", data.host_size)

	for i = 1, #data.streams do
		add_entry(data.streams[i], data.sizes[i])
	end

	-- Places

	local function mod_root()
		if env and env.root then
			return env.root
		end

		local folder = mod.get_internal_data and mod:get_internal_data("load_order_name") or mod:get_name()

		return "../mods/" .. folder .. "/"
	end

	local ROOT = mod_root()

	local function user_folder()
		if env and env.user_folder ~= nil then
			return env.user_folder or nil
		end

		local base = type(os_lib) == "table" and type(os_lib.getenv) == "function" and os_lib.getenv("APPDATA")

		return type(base) == "string" and base:find("^%a:\\") ~= nil and base or nil
	end

	local function list_places()
		local base = user_folder()

		if base then
			for i = 1, #GAME_FOLDERS do
				local own = base .. GAME_FOLDERS[i] .. mod:get_name()

				_places[#_places + 1] = { dir = own .. "\\", file = own .. "\\", folders = { own } }
			end
		end

		_places[#_places + 1] = { dir = ROOT .. LOCAL_FOLDER, file = LOCAL_FOLDER, folders = { ROOT .. LOCAL_FOLDER } }
	end

	list_places()

	-- Files

	local function make_folders(place)
		if not ffi then
			return
		end

		pcall(ffi.cdef, "int CreateDirectoryA(const char* name, void* security);")

		local found, create = pcall(function() return ffi.C.CreateDirectoryA end)

		if not found then
			return
		end

		for i = 1, #place.folders do
			create(place.folders[i], nil)
		end
	end

	local function read_marker(place)
		local file = io_lib.open(place.dir .. MARKER, "rb")

		if not file then
			return nil
		end

		local text = file:read("*a") or ""

		file:close()

		local marker = { key = text:match("\nkey=(%x+)\n$"), names = {} }

		for name in text:gmatch("([^\n]+)\n") do
			if name:sub(1, 4) ~= "key=" then
				marker.names[name] = true
			end
		end

		return marker
	end

	local function exists(path)
		local file = io_lib.open(path, "rb")

		if file then
			file:close()
		end

		return file ~= nil
	end

	local function write_marker(place)
		local names = {}

		for i = 1, #_entries do
			names[i] = _entries[i].name
		end

		local file, err = io_lib.open(place.dir .. MARKER, "wb")

		if not file then
			return nil, err
		end

		local ok, write_err = file:write(table_concat(names, "\n"), "\nkey=", data.key, "\n")
		local closed, close_err = file:close()

		if not ok or not closed then
			return nil, write_err or close_err
		end

		return true
	end

	-- Unpack job

	local function close_job(job)
		if job.out then
			job.out:close()
		end

		if job.pack then
			job.pack:close()
		end

		job.out, job.pack = nil, nil
	end

	local function open_job(place)
		make_folders(place)

		local marker = read_marker(place)
		local old = marker and marker.key and marker.names or {}

		os_lib.remove(place.dir .. MARKER)

		local probe, probe_err = io_lib.open(place.dir .. MARKER .. ".tmp", "wb")

		if not probe then
			return nil, "cannot write to " .. place.dir .. ": " .. tostring(probe_err)
		end

		probe:close()
		os_lib.remove(place.dir .. MARKER .. ".tmp")

		local pack, err = io_lib.open(ROOT .. PACK, "rb")

		if not pack then
			return nil, "cannot open " .. PACK .. ": " .. tostring(err)
		end

		local stale = {}

		for name in pairs(old) do
			if not _wanted[name] then
				stale[#stale + 1] = name
			end
		end

		return { place = place, pack = pack, index = 0, old = old, stale = stale, pruned = 0, written = 0, left = 0 }
	end

	local function next_entry(job)
		job.index = job.index + 1

		local entry = _entries[job.index]

		if not entry then
			if job.pack:read(1) ~= nil then
				return nil, PACK .. " is longer than its list"
			end

			job.pack:close()
			job.pack = nil

			return 0
		end

		if job.old[entry.name] then
			if not job.pack:seek("cur", entry.size) then
				return nil, "cannot read " .. PACK
			end

			return 0
		end

		local out, err = io_lib.open(job.place.dir .. entry.name, "wb")

		if not out then
			return nil, "cannot write " .. entry.name .. ": " .. tostring(err)
		end

		job.out = out
		job.left = entry.size
		job.written = job.written + 1

		return 0
	end

	local function copy_chunk(job)
		local size = job.left < CHUNK and job.left or CHUNK

		if size > 0 then
			local bytes = job.pack:read(size)

			if not bytes or #bytes ~= size then
				return nil, PACK .. " is shorter than its list"
			end

			local ok, err = job.out:write(bytes)

			if not ok then
				return nil, "cannot write " .. _entries[job.index].name .. ": " .. tostring(err)
			end

			job.left = job.left - size
		end

		if job.left == 0 then
			local closed, err = job.out:close()

			job.out = nil

			if not closed then
				return nil, "cannot write " .. _entries[job.index].name .. ": " .. tostring(err)
			end
		end

		return size
	end

	local function advance(job)
		if job.out then
			return copy_chunk(job)
		elseif job.pack then
			return next_entry(job)
		end

		job.pruned = job.pruned + 1

		local name = job.stale[job.pruned]

		if name then
			os_lib.remove(job.place.dir .. name)

			return 0
		end

		local ok, err = write_marker(job.place)

		if not ok then
			return nil, "cannot write " .. MARKER .. ": " .. tostring(err)
		end

		job.done = true

		return 0
	end

	local function fail(reason)
		if _job then
			close_job(_job)
		end

		mod:info("effect copies: %s", reason)

		_job = nil
		_reason = reason
		_try = _try + 1

		if not _places[_try] then
			_status = "failed"
		end
	end

	local function run(job)
		local started = clock and clock()
		local bytes, steps = 0, 0

		while not job.done do
			local moved, err = advance(job)

			if not moved then
				return fail(err)
			end

			bytes = bytes + moved
			steps = steps + 1

			if bytes >= FRAME_BYTES or steps >= FRAME_STEPS or (started and clock() - started >= FRAME_SECONDS) then
				return
			end
		end

		_job = nil
		_place = job.place
		_status = "ready"

		mod:info("effect copies: %d of %d files written to %s", job.written, #_entries, job.place.dir)
	end

	-- Interface

	function cache.begin()
		if not io_lib or not os_lib then
			_status = "failed"
			_reason = "file access is unavailable"

			mod:info("effect copies: %s", _reason)

			return _status
		end

		for i = 1, #_places do
			local place = _places[i]
			local marker = read_marker(place)

			if marker and marker.key == data.key and exists(place.dir .. _entries[1].name) then
				_place = place
				_status = "ready"

				return _status
			end
		end

		_status = "unpacking"

		return _status
	end

	function cache.step()
		if _status ~= "unpacking" then
			return _status
		end

		if not _job then
			local job, err = open_job(_places[_try])

			if not job then
				fail(err)

				return _status
			end

			_job = job
		end

		run(_job)

		return _status
	end

	function cache.path(name)
		return _place.file .. name
	end

	function cache.invalidate()
		if _place and os_lib then
			os_lib.remove(_place.dir .. MARKER)
		end
	end

	function cache.status()
		return _status
	end

	function cache.reason()
		return _reason
	end

	function cache.where()
		return _place and _place.dir or nil
	end

	function cache.release()
		if _job then
			close_job(_job)

			_job = nil
		end
	end

	return cache
end
