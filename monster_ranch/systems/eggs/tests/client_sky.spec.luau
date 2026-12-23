-- Eggs, the phone: the nest cards at the top and the weather beside the way down.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local CFrame = t.Roblox.CFrame
	local Coats, Lines = t.Content("Coats"), t.Content("Lines")
	local Rules, Weather = t.Shared("Eggs", "Rules"), t.Shared("Eggs", "Weather")
	local nest = require("./Nest")(t)

	local function fine(w)
		expect(table.concat(w.c:Problems(), "\n")).toBe("")
	end
	local function cards(w, size: number, picked: { number })
		local UI = w.c.kernel.Core.UI
		local made = {}
		local stop = UI.Mount(w.c.playerGui.Hud.Layer, function()
			for index = 1, 9 do
				made[index] = w.Eggs:Card({
					Nest = index,
					Size = size,
					Best = function()
						return index == 4
					end,
					Do = function()
						table.insert(picked, index)
					end,
				})
			end
			return UI.Make("Frame", { Children = made })
		end)
		w.c:Advance(1.5)
		return made, stop
	end

	describe("Eggs client, nests and weather", function()
		it("a card says the odds the server draws with, and who is missing", function()
			local w = nest.start({ lines = { "staticat", "inklet" }, clients = { "eggs" } })
			local picked = {}
			local before = #w.c.playerGui:GetDescendants()
			local made, stop = cards(w, 7, picked)
			local odds = Rules.odds(Rules.size(7), 0)
			for rarity = 1, 4 do
				local cell = made[1]:FindFirstChild("Rarity" .. rarity, true)
				local text = cell:FindFirstChild("Odds", true).Text
				expect(tonumber((string.gsub(text, "%%", "")))).toBe(odds[rarity])
				local dark = cell:FindFirstChild("Portrait").ImageColor3.R < 0.5
				local line = Rules.line(1, rarity)
				expect({ line, dark }).toEqual({ line, line ~= "staticat" and line ~= "inklet" })
				expect(Lines.ById[line].rarity).toBe(rarity)
			end
			w.c:Click(made[2])
			expect(picked).toEqual({ 2 })
			stop()
			expect(#w.c.playerGui:GetDescendants()).toBe(before)
			fine(w)
		end)

		it("the weather on a card is the one the server gives", function()
			local w = nest.start({
				clients = { "eggs" },
				before = function(h, p)
					h:Section(p, "Worlds").open = 9
					h.kernel.State:Dirty(p, { "profile", "Worlds", "open" })
				end,
			})
			local made, stop = cards(w, 9, {})
			local seen = 0
			for index = 1, 9 do
				local coat = w.h:System("Eggs"):Weather(w.p, index)
				seen += if coat then 1 else 0
				expect({ index, made[index]:FindFirstChild("Weather", true) ~= nil }).toEqual({
					index,
					coat ~= nil,
				})
			end
			expect(seen).toBe(3)
			stop()
			fine(w)
		end)

		it("ten clouds fill, rush into the egg and leave nothing", function()
			local w = nest.start({ clients = { "eggs" } })
			w.c:Advance(4)
			local function standing(): number
				local count = 0
				for _, one in w.c.world.workspace:GetChildren() do
					count += if one.Name == "Cell" then 1 else 0
				end
				return count
			end
			for _, coat in Coats.List do
				local cell = w.Eggs:Cell(coat.id, 5)
				expect(standing()).toBe(1)
				for step = 1, 60 do
					cell:Place(CFrame.new(0, 200 - step, 0))
					cell:Fill(if step == 20 then 0 else step / 45)
					w.c:Advance(1 / 30, 1 / 30)
				end
				cell:Destroy()
				cell:Destroy()
				expect(standing()).toBe(0)
			end
			fine(w)
		end)

		it("says when the weather turns", function()
			local w = nest.start({ clients = { "eggs" } })
			local told = {}
			w.c.kernel:_cue("Eggs.WeatherChanged"):Connect(function(sky)
				table.insert(told, sky)
			end)
			w.c:Advance(310, 0.5)
			expect(#told >= 1).toBe(true)
			local now = Weather.sky(w.c.kernel:Now())
			for place, coat in told[#told] do
				expect(now[place]).toBe(coat)
			end
			fine(w)
		end)
	end)
end
