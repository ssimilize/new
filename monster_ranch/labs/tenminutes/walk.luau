-- Ten minutes on the ground, as notes only: how much music, how many different phrases, how often each comes back.
--   lune run labs/tenminutes/walk [body] [seconds between two things that begin]
-- And of each land: can one hum it? Notes, range, steps, how much of the rhythm returns.
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(".")
local Music, Land, Songs =
	Loader.get("ClientCore.Stage.Music"),
	Loader.get("ClientCore.Stage.Land"),
	Loader.get("ClientCore.Stage.Songs")
local body, stir = tonumber(process.args[1]) or 1, tonumber(process.args[2]) or 45

local function percent(x: number): string
	return string.format("%3d %%", math.round(x * 100))
end
for _, id in { "toon", "plush", "jelly" } do
	for _, page in { "theme", "hook", "home" } do
		local song = Music.compile(Songs[id]).pages[page]
		local all, bars, rhythms, different = {}, 0, {}, 0
		for _, bar in song.tune do
			local word, places = "", {}
			for place in bar do
				table.insert(places, place)
			end
			table.sort(places)
			for _, place in places do
				table.insert(all, bar[place][1])
				word ..= place .. " "
			end
			if word ~= "" then
				bars += 1
				if not rhythms[word] then
					rhythms[word] = true
					different += 1
				end
			end
		end
		local low, high, steps, leaps = 127, 0, 0, 0
		for index, midi in all do
			low, high = math.min(low, midi), math.max(high, midi)
			local far = if index > 1 then math.abs(midi - all[index - 1]) else 99
			steps += if far <= 4 then 1 else 0
			leaps += if far > 7 and index > 1 then 1 else 0
		end
		print(
			string.format(
				"%-6s %-6s %2d bars %2d notes, range %2d, steps and thirds %s, leaps over a fifth %d, rhythm returns %s",
				id,
				page,
				#song.tune,
				#all,
				high - low,
				percent(steps / (#all - 1)),
				leaps,
				percent(1 - different / bars)
			)
		)
	end
	for _, night in { false, true } do
		local land = Land.new(Music.new(Songs), id)
		land:Set({ body = body, night = night })
		local phrases, order, now, sounding, seen = {}, {}, nil, 0, {}
		local home = 0
		for step = 0, 4800 - 1 do
			if step % math.round(stir * 8) == 0 and step > 0 then
				land:Stir()
			end
			local notes = land:Step(step)
			if land.Playing then
				sounding += 1
				if not now then
					now = {}
				end
				for _, note in notes do
					if note.part == "tune" then
						table.insert(now, note.instrument .. note.midi .. "@" .. #now)
					end
				end
			elseif now then
				local word = table.concat(now, " ")
				phrases[word] = (phrases[word] or 0) + 1
				if not seen[word] then
					home += 1
					seen[word] = string.char(64 + home)
				end
				table.insert(order, seen[word])
				now = nil
			end
		end
		print(
			string.format(
				"       %-5s ten minutes: music %s of the time, %d phrases, %d different: %s",
				if night then "night" else "day",
				percent(sounding / 4800),
				#order,
				home,
				table.concat(order, " ")
			)
		)
	end
end
