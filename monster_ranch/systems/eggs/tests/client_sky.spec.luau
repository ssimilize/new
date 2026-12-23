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

		it("one single pet at home: her card, her shell and the book leave out the twin", function()
			local w = nest.start({ lines = { "staticat" }, clients = { "eggs" } })
			local want = Rules.odds(1, 0, nil, 1)
			expect(want[1]).toBe(0)
			local function card(place: number, odds: any)
				local made, stop = cards(w, 1, {})
				for rarity = 1, 4 do
					local text =
						made[place]:FindFirstChild("Rarity" .. rarity, true):FindFirstChild("Odds", true).Text
					expect(tonumber((string.gsub(text, "%%", "")))).toBe(odds[rarity])
				end
				stop()
			end
			card(1, want)
			card(2, Rules.odds(1, 0))
			local egg = w.Eggs:New(1, 1)
			egg:Odds(2)
			expect(egg.Egg._bands[1].to).toBe(0)
			expect(egg.Egg._bands[1].part.Transparency).toBe(1)
			-- The next one moves in: this egg was drawn before that, so its bands stay as they are.
			local function find(name: string): any
				return w.c.playerGui:FindFirstChild(name, true)
			end
			local function book(): (any, any)
				w.c.kernel.Router:Open("Eggs.Book", { place = 10 })
				w.c:Advance(0.6)
				local second, common = find("Second"), find("Odds1_1").Text
				local text = second and second.Text
				w.c.kernel.Router:Close()
				w.c:Advance(0.5)
				return text, common
			end
			local text, common = book()
			expect(string.find(text, "Staticat", 1, true) ~= nil).toBe(true)
			expect(common).toBe("0%")
			w.h:System("Pets"):Welcome(w.p, "budling")
			w.h.kernel.State:FlushAll()
			w.c:Advance(0.3)
			egg:Odds(3)
			expect(egg.Egg._bands[1].to).toBe(0)
			egg:Destroy()
			card(1, Rules.odds(1, 0))
			text, common = book()
			expect(text).toBe(nil)
			expect(common).toBe("72%")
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
