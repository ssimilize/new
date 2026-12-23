--[[
	Nothing in the way of the flyer, from all eight ranches: 22 studs around the way stay free of everything that stands, and
	in every frame of the flight of everything a moment moves. Hollow things (HOLES) are measured by their openings.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local dressed = require("./Dressed")(t)
	local PLACE, FREE = 3, 22

	-- What one flies through, and how wide it is open around its middle: { opening, how high the middle is over the pivot }.
	local HOLES = { ["comic/leaf"] = { 27, 0 } }
	local INTO: { [string]: boolean } = {} -- somebody flies into it on purpose
	-- The lid lies across the way: its hole is this wide, and its star is punched out in time (the second spec measures that).
	local LID, PLUG = 27, "comic/plug_"

	local function flight(Sky, slot: number, top: number)
		local plot = Sky.plot(slot)
		local C = t.Roblox.CFrame.new
		return Sky.way({
			from = (plot * C(20, 6, -34)).Position,
			to = (plot * C(38, 1, 2)).Position,
			top = top,
		})
	end
	-- Until body and moments of the place stand.
	local function stand(c, Stack)
		for _ = 1, 400 do
			c.world:Frame(1 / 60)
			local layers = Stack._rows[PLACE] and Stack._rows[PLACE].layers
			if layers and layers.moments and layers.moments.state == "full" and Stack:Ready(PLACE) then
				return
			end
		end
		error("the place was not built in 400 frames")
	end
	local function parts(thing): { any }
		if thing:IsA("BasePart") then
			return { thing }
		end
		local out = {}
		for _, one in thing:GetDescendants() do
			if one:IsA("BasePart") then
				table.insert(out, one)
			end
		end
		return out
	end
	-- From a spot to the box of a part.
	local function away(part, spot): number
		local p, half = part.CFrame:PointToObjectSpace(spot), part.Size / 2
		local dx = math.max(0, math.abs(p.X) - half.X)
		local dy = math.max(0, math.abs(p.Y) - half.Y)
		local dz = math.max(0, math.abs(p.Z) - half.Z)
		return math.sqrt(dx * dx + dy * dy + dz * dz)
	end

	describe("world_comic, the way", function()
		it("is free for 22 studs around, from every ranch", function()
			local c, Stack, Sky = dressed(PLACE)
			local bad = {}
			for slot = 1, 8 do
				local way = flight(Sky, slot, PLACE + 1.3 + slot * 0.013)
				Stack:Clear()
				Stack:On(way)
				Stack:Show(PLACE - 0.99, 0)
				stand(c, Stack)
				local spots = {}
				for at = way:Crossing(PLACE) + 0.1, way:Crossing(PLACE + 1) - 0.1, 0.05 do
					table.insert(spots, way:Up(at).Position)
				end
				local worst, who = math.huge, "nobody"
				for _, record in Stack._rows[PLACE].layers.body.things do
					local thing = record.instance
					if thing and string.sub(thing.Name, 1, #PLUG) == PLUG then
						continue
					end
					if thing and thing.Name == "comic/pane_open" then
						for _, spot in spots do
							local p = thing:GetPivot():PointToObjectSpace(spot)
							local off = math.sqrt(p.X ^ 2 + p.Z ^ 2)
							if math.abs(p.Y) < 9 and off < 65 and LID - off < worst then
								worst, who = LID - off, "the hole in the lid"
							end
						end
						continue
					end
					for _, part in if thing then parts(thing) else {} do
						local reach = part.Size.Magnitude / 2 + FREE + 20
						for _, spot in spots do
							if (spot - part.Position).Magnitude < reach then
								local far = away(part, spot)
								if far < worst then
									worst, who = far, thing.Name
								end
							end
						end
					end
				end
				if worst < FREE then
					table.insert(bad, string.format("ranch %d: %.0f studs (%s)", slot, worst, who))
				end
			end
			expect(table.concat(bad, "; ")).toBe("")
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		for _, down in { false, true } do
			it(
				"is free in every frame of the moments, on the way " .. (if down then "down" else "up"),
				function()
					local c, Stack, Sky = dressed(PLACE)
					local bad = {}
					for index, top in { PLACE + 0.97, PLACE + 2.4, 9 } do
						local way = flight(Sky, index * 2, top)
						Stack:Clear()
						if down then
							way:Rocket(top + 0.05)
						end
						Stack:On(way, down)
						Stack:Show(if down then PLACE - 0.05 else PLACE - 0.99, 0)
						stand(c, Stack)
						local from = if down then way:Falling(PLACE + 1) or 0 else way:Crossing(PLACE)
						local till = if down then way:Falling(PLACE) else way:Crossing(PLACE + 1) or way.Climb
						local worst, who, seen = math.huge, "nobody", 0
						local through = {}
						for at = from, till, 1 / 30 do
							Stack:Show(if down then way:DownZ(at) else way:UpZ(at), at)
							c.world:Frame(1 / 30)
							local here = (if down then way:Down(at) else way:Up(at)).Position
							local layer = Stack._rows[PLACE].layers.moments
							local lid = Stack._rows[PLACE].place.Data.lidPage
							for _, tile in if lid then lid.tiles else {} do
								local far = if tile.plug
									then (tile.plug:GetPivot().Position - here).Magnitude - 37
									else math.huge
								if far < worst then
									worst, who =
										far, string.format("the star of the lid at %.2f s", at - from)
								end
							end
							for _, record in if layer then layer.things else {} do
								local thing = record.instance
								if not thing or INTO[thing.Name] then
									continue
								end
								seen += 1
								local hole = HOLES[thing.Name]
								if hole then
									-- When the flyer is in the plane of it: how far from the middle of the opening?
									local scale = record.options.scale or 1
									local p = thing:GetPivot():PointToObjectSpace(here)
									if math.abs(p.Z) < 5 then
										local off = math.sqrt(p.X ^ 2 + (p.Y - hole[2] * scale) ^ 2)
										through[thing] = true
										local far = hole[1] * scale - off
										if far < worst then
											worst, who =
												far, string.format("%s at %.2f s", thing.Name, at - from)
										end
									end
									continue
								end
								for _, part in parts(thing) do
									-- The box of a barrel is larger than the barrel: a tenth of it is air.
									local far = away(part, here)
									if far < worst then
										local p = (if down then way:Down(at) else way:Up(at)):PointToObjectSpace(
											part.Position
										)
										worst, who =
											far,
											string.format(
												"%s at %.2f s, %.0f right, %.0f up, %.0f ahead",
												thing.Name,
												at - from,
												p.X,
												p.Y,
												-p.Z
											)
									end
								end
							end
						end
						expect(seen > 100).toBe(true)
						print(
							string.format(
								"%s, top %.1f: nearest %.0f studs (%s)",
								if down then "down" else "up",
								top,
								worst,
								who
							)
						)
						if worst < FREE then
							table.insert(bad, string.format("top %.1f: %.0f studs (%s)", top, worst, who))
						end
					end
					expect(table.concat(bad, "; ")).toBe("")
					expect(table.concat(c:Problems(), "; ")).toBe("")
				end
			)
		end
	end)
end
