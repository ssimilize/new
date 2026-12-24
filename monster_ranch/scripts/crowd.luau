--[[
	A full server of the open world, headless: twenty players walk, run, change sizes and visit each other, and the server says
	what it sends and how long it works, by system.
		lune run scripts/crowd                         20 players, 60 seconds
		lune run scripts/crowd -- --players 20 --seconds 60 --seed 1
		lune run scripts/crowd -- --apart 1            everybody alone in another corner (0 = all on one meadow, default half and half)
		lune run scripts/crowd -- --out previews/reports/crowd.md

	Bytes are about what the engine packs, without its own overhead of a packet. Milliseconds are this PC's, without native code:
	compare systems with each other and with yesterday, not with a frame of the real server.
]]

local fs = require("@lune/fs")
local process = require("@lune/process")

local Layout = require("./lib/layout")
local Loader = require("./runtime/Loader")
local TestKernel = require("./runtime/TestKernel")

local clock = os.clock
local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
Loader.init(ROOT)
local warnings: { [string]: number } = {}
Loader.setGlobal("warn", function(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = tostring((select(i, ...)))
	end
	local text = string.sub(string.gsub(table.concat(parts, " "), "\n.*", ""), 1, 200)
	warnings[text] = (warnings[text] or 0) + 1
end)
Loader.setGlobal("print", function() end)

local options: any = { players = 20, seconds = 60, seed = 1, apart = 0.5 }
local index = if process.args[1] == "--" then 2 else 1
while process.args[index] do
	local name = string.match(process.args[index], "^%-%-(%w+)$")
	assert(name, "unknown argument " .. process.args[index])
	options[name] = tonumber(process.args[index + 1]) or process.args[index + 1]
	index += 2
end

local FRAME = 1 / 20
local lines = {}
local function say(text: string, ...)
	table.insert(lines, string.format(text, ...))
end

local ok, err = xpcall(function()
	Loader.get("Content.Release").choose("wild")
	local Release = Loader.get("Content.Release")
	local Big = Loader.get("Content.Big")
	local rng = Loader.get("Packages.Rng").new(options.seed)
	local ids = {}
	for _, system in Layout.systems(ROOT) do
		if system.server and not Release.Off[system.name] then
			table.insert(ids, system.id)
		end
	end
	Loader.get("Core.Traffic").Timer = clock
	local began = clock()
	local h = TestKernel.new({ systems = ids, mayFail = true, startTime = 86400 * 20000 + 17 * 3600 })
	for _, name in h.names do
		if h.kernel:SystemState(name) ~= "ready" then
			say("**%s did not start: %s**", name, tostring(h.kernel._systems[name].error))
		end
	end
	local started = clock() - began
	local mount = h:System("Mount")

	-- Half of them on one meadow, the others each somewhere else.
	local bodies = {}
	began = clock()
	for i = 1, options.players do
		local player = h:Join()
		local alone = i > options.players * (1 - options.apart)
		local x, z = rng:Next() * 160 - 80, rng:Next() * 160 - 20
		if alone then
			x, z = (rng:Next() - 0.5) * 3400, (rng:Next() - 0.5) * 3400
		end
		if mount then
			mount:Put(player, x, 0, z, "crowd")
		end
		table.insert(bodies, { player = player, x = x, z = z, r = 0, next = 0, turn = 0, size = 0 })
	end
	local joined = (clock() - began) / options.players
	h:Advance(2)
	local held = {}
	for _, body in bodies do -- a first film, a tale: they are let go, this is a normal minute
		local why = mount and mount:Busy(body.player)
		if why then
			held[why] = (held[why] or 0) + 1
			mount:Give(body.player, why)
		end
		local here = mount and mount:Where(body.player)
		if here then
			body.x, body.z = here.x, here.z
		end
	end

	h.kernel.Traffic:Start()
	began = clock()
	local slowest, refused = 0, {}
	local function ask(body, action: string, args)
		local answer = h:Invoke(body.player, action, args)
		if not answer.ok then
			local key = action .. ": " .. tostring(answer.err)
			refused[key] = (refused[key] or 0) + 1
		end
	end
	for frame = 1, options.seconds / FRAME do
		for i, body in bodies do
			if (frame + i) % 4 == 0 then -- five times a second
				if frame * FRAME >= body.next then
					body.next = frame * FRAME + 4 + rng:Next() * 8
					body.turn = (rng:Next() - 0.5) * 1.2
					body.still = rng:Next() < 0.25
					local size = rng:Int(0, 2)
					if mount and mount:Lead(body.player) then
						ask(body, "Big.Size", { key = mount:Lead(body.player), size = size })
						local system = h:System("Big")
						body.size = if system then system:Size(mount:Lead(body.player)) else 0
					end
				end
				if not body.still and mount and not mount:Busy(body.player) then
					body.r += body.turn * 0.2
					local way = Big.SIZES[body.size + 1].speed * 0.19
					body.x = math.clamp(body.x - math.sin(body.r) * way, -1900, 1900)
					body.z = math.clamp(body.z - math.cos(body.r) * way, -1900, 1900)
					ask(body, "Mount.Walk", { x = body.x, y = 0, z = body.z, r = body.r % 6 })
				end
			end
		end
		local step = clock()
		h.adapters.advance(FRAME)
		h:Step()
		slowest = math.max(slowest, clock() - step)
		if frame % 100 == 0 then
			h:Advance(0) -- the clients hear it, and the log goes
		end
	end
	local spent = clock() - began
	local report = h.kernel.Traffic:Report()

	local each = report.total / report.seconds / options.players
	say(
		"%d players, %d seconds: **%.1f KB/s to each player**, %.0f KB/s from the server. Server start %.1f s, a join %.0f ms, longest step %.0f ms, all of it %.0f s.",
		options.players,
		options.seconds,
		each / 1024,
		report.total / report.seconds / 1024,
		started,
		joined * 1000,
		slowest * 1000,
		spent
	)
	say("\n| What is sent | Kind | A second | Bytes each | B/s a player |\n|---|---|---|---|---|")
	for i, row in report.rows do
		if i <= 20 then
			say(
				"| %s | %s | %.1f | %.0f | %.0f |",
				row.name,
				row.kind,
				row.count / report.seconds,
				row.bytes / row.count,
				row.perSecond / options.players
			)
		end
	end
	say("\n| Who works | ms a second | Longest ms | Calls a second |\n|---|---|---|---|")
	for i, row in report.work do
		if i <= 24 then
			say("| %s | %.2f | %.2f | %.1f |", row.name, row.ms, row.peak, row.calls / report.seconds)
		end
	end
	for why, count in held do
		say("\n%d players were held at the start: %s", count, why)
	end
	for key, count in refused do
		say("\nrefused %d times: %s", count, key)
	end
	for text, count in warnings do
		say("\n%d times: %s", count, text)
	end
end, function(problem)
	return debug.traceback(tostring(problem), 2)
end)
if not ok then
	print(err)
	process.exit(1)
end
local text = table.concat(lines, "\n") .. "\n"
if options.out then
	fs.writeFile(options.out, text)
end
print(text)
process.exit(0)
