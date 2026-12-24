-- How far every bone in the middle of a house or a hill goes to and fro while she runs and while she stands, in shares of her height:
-- where the hero may stand (labs/body/seat.py). Writes build/body/steady.json. lune run scripts/test -- labs/body/steady --limit 600
return function(t)
	t.describe("steady", function()
		t.it("measures", function()
			local fs, serde = require("@lune/fs"), require("@lune/serde")
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
			local Critters = c:require(c.core.Critters)
			Critters.Attach({
				Steps = c:require(c.core.Steps).new(),
				Prefs = { Quality = 3, Motion = true, Effects = true },
				Core = {},
				Player = c.localPlayer,
			})
			local CF, V3 = t.Roblox.CFrame.new, t.Roblox.Vector3.new
			c.world.workspace.CurrentCamera.CFrame = CF(0, 20, 60)
			local outlines = serde.decode("json", fs.readFile("build/body/outlines.json"))
			local out = {}
			local keys = {}
			for key in outlines do
				if string.match(key, "[34]$") then
					table.insert(keys, key)
				end
			end
			table.sort(keys)
			for _, key in keys do
				local form = tonumber(string.sub(key, -1)) :: number
				local tall = if form == 3 then 26 else 96
				local pet = Critters.New({
					line = string.sub(key, 1, -2),
					form = form,
					size = tall,
					still = true,
					detail = "full",
					own = true,
				})
				pet:Place(CF(0, 0, 0))
				c:Advance(0.2, 1 / 20)
				local marks = {}
				for bone, points in outlines[key].by do
					local top = points[1]
					for _, p in points do
						top = if p[2] > top[2] then p else top
					end
					if pet:Mark("steady_" .. bone, bone, V3(top[1], top[2], top[3]) / 1000) then
						marks[bone] = { low = nil, high = nil }
					end
				end
				local z = 0
				for i = 1, 160 do
					local speed = if i < 110 then 40 else 0
					z -= speed / 20
					pet:Place(CF(0, 0, z))
					pet:Drive(speed, 0)
					c:Advance(1 / 20, 1 / 20)
					if i > 12 then
						for bone, mark in marks do
							local at = pet:Local("steady_" .. bone).Position / pet.height
							mark.low = if mark.low then mark.low:Min(at) else at
							mark.high = if mark.high then mark.high:Max(at) else at
						end
					end
				end
				out[key] = {}
				for bone, mark in marks do
					local way = mark.high - mark.low
					out[key][bone] = math.floor(math.max(way.X, way.Y, way.Z) * 1000 + 0.5) / 1000
				end
				pet:Destroy()
			end
			fs.writeFile("build/body/steady.json", serde.encode("json", out))
		end)
	end)
end
