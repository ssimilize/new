-- The costumes of the tower on a client: who wears one, when it changes, and that nothing at all changes without one.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	-- One dream that is finished, `share` of the packs, and the day on which it is worn on the second floor.
	local function client(ids: { string }, more: any?)
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { set = "sky" })
		local Content = c.world.game:GetService("ReplicatedStorage").Content
		local Dreams, Laws = c:require(Content.Dreams), c:require(Content.Laws)
		local dream = Dreams.All[1]
		Dreams.List, Dreams.On = { dream }, true
		local Stack = c.kernel.Core.World.Stack
		local built = {}
		for _, id in ids do
			local pack = {
				Id = id,
				Floor = function(place)
					built[id .. " floor"] = place
					place:Put("toon/lolly", place:At(0, 0, 200))
				end,
				Build = function(place)
					built[id] = place
					for index = 1, 5 do
						place:Put("toon/lolly", place:At(index / 5, index * 0.38, 130))
					end
				end,
				Items = { star = id .. "/star", hazard = id .. "/hazard" },
			}
			for key, value in more or {} do
				pack.Items[key] = value
			end
			Stack:Add(pack)
		end
		local day = 20800
		while select(2, Dreams.of(day)) ~= 2 do
			day += 1
		end
		return c, Stack, dream, day, built, { Dreams = Dreams, Laws = Laws, Content = Content }
	end
	local function settle(c, seconds: number)
		for _ = 1, seconds * 30 do
			c.world:Frame(1 / 30)
		end
	end
	-- Every thing the tower has put up, by place, name and position.
	local function census(c): { string }
		local list = {}
		for _, folder in c.world.workspace.Stack:GetChildren() do
			for _, thing in folder:GetChildren() do
				local at = thing:GetPivot().Position
				table.insert(
					list,
					string.format("%s %s %.1f %.1f %.1f", folder.Name, thing.Name, at.X, at.Y, at.Z)
				)
			end
		end
		return list
	end
	-- What one census has and the other has not, in words.
	local function other(before: { string }, now: { string }): string
		local words, had = {}, {}
		for _, line in before do
			had[line] = (had[line] or 0) + 1
		end
		for _, line in now do
			had[line] = (had[line] or 0) - 1
		end
		for line, count in had do
			if count ~= 0 then
				table.insert(words, string.format("%s x %d", line, -count))
			end
		end
		table.sort(words)
		return table.concat(words, "; ")
	end

	describe("Dreams on the Stack", function()
		it("wears nothing before it is told, and exactly the same when dreams are switched off", function()
			local pictures = {}
			for index, how in { "never told", "switched off", "no day", "none finished" } do
				local c, Stack, _, day, _, more = client({ "toon", "jelly", "clay", "shrine" })
				if how == "switched off" then
					more.Dreams.On = false
					Stack:Wear(day, 3)
				elseif how == "no day" then
					Stack:Wear(nil, 3)
				elseif how == "none finished" then
					more.Dreams.List = {}
					Stack:Wear(day, 3)
				end
				Stack:Show(0.5)
				settle(c, 3)
				Stack:Show(1.5)
				settle(c, 3)
				for place = 1, 12 do
					expect(Stack:Look(place).id).toBe(more.Laws.look(place).id)
				end
				pictures[index] = census(c)
				expect(#pictures[index] > 5).toBe(true)
				expect(other(pictures[1], pictures[index])).toBe("")
			end
		end)

		it(
			"dresses the floor of the day and the highest one, with the pack's own floor, body and items",
			function()
				local c, Stack, dream, day, built = client({ "toon", "jelly", "clay", "plush", "shrine" })
				Stack:Wear(day, 4)
				local ids = {}
				for place = 1, 5 do
					ids[place] = Stack:Look(place).id
				end
				expect(ids).toEqual({ "toon", dream.id, "clay", dream.id, "foil" })
				Stack:Show(1.5)
				settle(c, 3)
				expect(built[dream.id].Place).toBe(2)
				expect(built[dream.id].Colours).toBe(dream.colours)
				expect(built.jelly == nil and built["jelly floor"] == nil).toBe(true)
				expect(Stack:Items(2).star).toBe(dream.id .. "/star")
				expect(Stack:Items(3).star).toBe("clay/star")
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end
		)

		it(
			"changes clothes at once when the day or the highest floor changes, and leaves nothing behind",
			function()
				local c, Stack, dream, day, built = client({ "toon", "jelly", "clay", "shrine" })
				Stack:Show(1.5)
				settle(c, 3)
				local before = census(c)
				expect(built.jelly.Place).toBe(2)
				for _ = 1, 5 do
					Stack:Wear(day, 2)
					settle(c, 3)
					expect(Stack._rows[2].place.World).toBe(dream)
					expect(Stack:Ready(2)).toBe(true)
					Stack:Wear(day, 1) -- nobody has been there: its own art
					settle(c, 3)
					expect(Stack._rows[2].place.World.id).toBe("jelly")
					expect(other(before, census(c))).toBe("")
				end
				-- The same again is no work at all.
				local plan = Stack._plan
				Stack:Wear(day, 1)
				expect(Stack._plan).toBe(plan)
				Stack:Clear()
				expect(c.world.workspace:FindFirstChild("Stack") == nil).toBe(true)
				expect(table.concat(c:Problems(), "; ")).toBe("")
			end
		)

		it("falls back to the floor's own art when the pack of the dream is not there", function()
			local c, Stack, _, day, built = client({ "toon", "jelly", "clay" })
			Stack:Wear(day, 3)
			Stack:Show(1.5)
			settle(c, 3)
			for place = 1, 4 do
				expect(Stack:Look(place).id).toBe(({ "toon", "jelly", "clay", "plush" })[place])
			end
			expect(built.jelly.Place).toBe(2)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)

		it("gives what gets in the way a costume that behaves like the floor underneath", function()
			local _, Stack, _, day = client({ "toon", "jelly", "clay", "shrine" }, {
				hazards = { wall = "shrine/drum" },
			})
			Stack:Wear(day, 3)
			expect(Stack:Items(2).hazard).toBe("shrine/drum") -- Jelly Lagoon throws back
			expect(Stack:Items(3).hazard).toBe("shrine/hazard") -- the highest: Clay Canyon, no costume of its own
			expect(Stack:Items(2).hazards == nil).toBe(true)
		end)
	end)

	describe("Dreams in the layers", function()
		it("have light, dust, a song and stickers, all borrowed until they bring their own", function()
			local c = client({ "toon" })
			local Core, Content = c.kernel.Core, c.world.game:GetService("ReplicatedStorage").Content
			local Dreams = c:require(Content.Dreams)
			for _, dream in Dreams.All do
				Core.UI.Skin(dream.id)
				Core.Stage.Light:Look(dream.id, 0)
				Core.Stage.Band:World(dream.id)
				Core.Stage.Light:Look(Core.Stage.Light.deep(dream.id, 3), 0)
				settle(c, 3) -- a second song waits for the next bar line
				local id = Core.Stage.Band:Where()
				expect(id == dream.id or id == dream.song).toBe(true)
				expect(Core.UI.Colours().text).toBe(dream.skin.text)
			end
			settle(c, 0.5)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
