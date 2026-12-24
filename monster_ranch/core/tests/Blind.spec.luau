-- No film of the open world shows nothing (design/wild/CAMERA.md): every written shot says who it is about, and minute one is flown
-- through the real land and counted. Other films do the same in their own specs with BlindHelp.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local fs = require("@lune/fs")

	-- These still have to say their subject; whoever does takes his line out. New ones may not come.
	local WAITS: { [string]: number } = {
		["chain/src/client/init.luau"] = 1,
		["hold/src/client/Lap.luau"] = 1,
		["home/src/client/World/Build.luau"] = 1,
		["home/src/client/World/Inside.luau"] = 1,
		["home/src/client/World/Wake.luau"] = 1,
		["hud/src/client/Screens/Photo.luau"] = 1,
		["leap/src/client/Flight.luau"] = 1,
		["nests/src/client/World/Hatch.luau"] = 1,
		["ring/src/client/Lens.luau"] = 1,
		["story/src/client/Eye.luau"] = 1,
		["story/src/client/Minute/init.luau"] = 1,
		["tasks/src/client/Kinds/Bridge.luau"] = 1,
		["tasks/src/client/Kinds/Cork.luau"] = 1,
		["tasks/src/client/Kinds/LookOut.luau"] = 1,
		["toon/src/client/Climb.luau"] = 1,
		["toon/src/client/Float.luau"] = 1,
		["toon/src/client/Shot.luau"] = 1,
		["work/src/client/Evening.luau"] = 1,
		["work/src/client/Morning.luau"] = 1,
		["work/src/client/Rounds.luau"] = 1,
	}

	describe("Every film of the open world", function()
		it("says who each of its pictures is about", function()
			local Layout = require("../../scripts/lib/layout")
			local Release = t.Content("Release")
			local silent, loud = {}, {}
			local function read(dir: string)
				for _, name in fs.readDir(dir) do
					local path = dir .. "/" .. name
					if fs.isDir(path) then
						read(path)
					elseif string.match(name, "%.luau$") then
						local text, from = fs.readFile(path), 1
						local short = string.match(path, "systems/(.+)$") or path
						while true do
							local _, open = string.find(text, "Camera:Take%(", from)
							if not open then
								break
							end
							local call = string.match(text, "%b()", open) or ""
							if not string.find(call, "subject%s*=") then
								silent[short] = (silent[short] or 0) + 1
							end
							from = open + 1
						end
					end
				end
			end
			for _, system in Layout.systems(t.Root) do
				local dir = t.Root .. "/" .. system.dir .. "/src/client"
				if table.find(Release.Only.wild, system.name) and fs.isDir(dir) then
					read(dir)
				end
			end
			for path, n in silent do
				if n > (WAITS[path] or 0) then
					table.insert(loud, path .. ": Camera:Take without subject")
				end
			end
			for path, n in WAITS do
				if n > (silent[path] or 0) then
					table.insert(loud, path .. ": says it now, take the line out of WAITS")
				end
			end
			table.sort(loud)
			expect(loud).toEqual({})
		end)

		it("minute one shows something in fifty-nine seconds of sixty", function()
			local Film = require("../../systems/story/tests/Film")(t)
			local w = Film.world()
			local eyes = require("./BlindHelp")(w.c)
			eyes.walls("toon")
			w.until_(nil, 90, function()
				eyes.look(Film.FRAME)
			end)
			expect(eyes.all > 30).toBe(true)
			eyes.good()
		end)
	end)
end
