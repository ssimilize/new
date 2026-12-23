-- Eggs, the phone: the forecast on the ranch.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Weather, Config = t.Shared("Eggs", "Weather"), t.Shared("Eggs", "Config")
	local nest = require("./Nest")(t)

	local function fine(w)
		expect(table.concat(w.c:Problems(), "\n")).toBe("")
	end
	local function open(h, p, place: number)
		h:Section(p, "Worlds").open = place
		h.kernel.State:Dirty(p, { "profile", "Worlds", "open" })
	end
	local function start(place: number)
		return nest.start({
			clients = { "eggs" },
			before = function(h, p)
				open(h, p, place)
			end,
		})
	end
	local function board(w)
		return w.c.world.workspace:FindFirstChild("Forecast")
	end
	-- The clouds that stand on the springs.
	local function clouds(w)
		local list = {}
		for index = 1, 3 do
			list[index] = w.Eggs.Forecast()._puppet.layers["cloud" .. index].name
		end
		return list
	end
	local function wanted(w, ahead: number)
		local list = {}
		local sky = Weather.forecast(w.c.kernel:Now(), 3)[ahead + 1].sky
		for place = 1, 9 do
			if sky[place] then
				table.insert(list, "toon/cloud_" .. sky[place])
			end
		end
		return list
	end

	describe("Eggs client, the forecast", function()
		it("comes with the first weather", function()
			local w = start(2)
			expect(board(w)).toBe(nil)
			open(w.h, w.p, 3)
			w.h.kernel.State:FlushAll()
			w.c:Advance(0.5)
			expect(board(w) ~= nil).toBe(true)
			fine(w)
		end)

		it("shows the sky of the clock, and the next one when it turns", function()
			local w = start(9)
			w.c:Advance(0.6)
			expect(clouds(w)).toEqual(wanted(w, 0))
			w.c:Advance(Config.SLOT, 0.5)
			expect(clouds(w)).toEqual(wanted(w, 0))
			fine(w)
		end)

		it("the sun turns it ahead, three skies and round, or back by itself", function()
			local w = start(9)
			w.c:Advance(0.6)
			local show = w.Eggs.Forecast()
			for step = 1, 4 do
				show:Ahead()
				w.c:Advance(0.2)
				expect(clouds(w)).toEqual(wanted(w, step % 4))
			end
			show:Ahead()
			w.c:Advance(7)
			expect(clouds(w)).toEqual(wanted(w, 0))
			for index = 1, 3 do
				show:Poke(index)
			end
			w.c:Advance(3, 1 / 30)
			for _, spring in show._springs do
				expect(math.abs(spring.long) < 0.05 and math.abs(spring.lean) < 0.05).toBe(true)
			end
			fine(w)
		end)

		it("large pictures from the pad, everything from close by", function()
			local w = start(9)
			local plot = nest.Plot
			local camera = w.c.world.workspace.CurrentCamera
			local at = plot * t.Roblox.CFrame.new(33, 5, 19)
			local function faces(far: number): (boolean, boolean)
				camera.CFrame = at * t.Roblox.CFrame.new(0, 0, -far)
				w.c:Advance(0.7)
				return board(w):FindFirstChild("Field3", true) ~= nil,
					board(w):FindFirstChild("Next3", true) ~= nil
			end
			expect({ faces(30) }).toEqual({ true, false })
			expect({ faces(12) }).toEqual({ false, true })
			expect({ faces(18.5) }).toEqual({ false, true }) -- it does not flicker at the border
			expect({ faces(26) }).toEqual({ true, false })
			fine(w)
		end)

		it("an hour of weather leaves nothing", function()
			local w = start(9)
			w.c:Advance(1)
			local before = #board(w):GetDescendants()
			for _ = 1, 12 do
				w.Eggs.Forecast():Ahead()
				w.c:Advance(Config.SLOT, 2)
			end
			-- A cloud has one piece or two, so the number is not the same, but it does not grow.
			expect(#board(w):GetDescendants() <= before + 6).toBe(true)
			w.Eggs.Forecast():Destroy()
			expect(board(w)).toBe(nil)
		end)
	end)
end
