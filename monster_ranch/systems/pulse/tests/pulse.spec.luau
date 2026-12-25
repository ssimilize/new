-- Pulse: what leaves the server for Roblox's analytics, how much of it, and what never does.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Rules = t.Content("Pulse"), t.Shared("Pulse", "Rules")
	local Lands, Big, Firsts = t.Content("Lands"), t.Content("Big"), t.Content("Firsts")
	local Story = t.Shared("Story", "Config")
	local Layout = require("../../../scripts/lib/layout")
	local fs = require("@lune/fs")

	local REAL = { "bag", "big", "land", "friends", "mount", "pulse" }

	local function boot(systems: { string }?, adapters: any?)
		local h = t.TestKernel.new({ systems = systems or { "pulse" }, adapters = adapters })
		return h
	end

	-- What has left the server, the kernel's own Session_Start aside.
	local function sent(h: any, kind: string?, name: string?): { any }
		local list = {}
		for _, one in h.adapters.log.analytics do
			if
				one.name ~= "Session_Start"
				and (not kind or one.kind == kind)
				and (not name or one.name == name)
			then
				table.insert(list, one)
			end
		end
		return list
	end

	local function say(h: any, player: any, topic: string, payload: any?)
		h.kernel.Bus:Publish(topic, player, payload)
	end

	local function fields(one: any): { string }
		return { one.fields.CustomField01, one.fields.CustomField02, one.fields.CustomField03 }
	end

	local function topics(): { string }
		local seen, list = {}, {}
		for _, rows in { Config.Rows, Config.Funnel } do
			for _, row in rows do
				if not seen[row.topic] then
					seen[row.topic] = true
					table.insert(list, row.topic)
				end
			end
		end
		table.sort(list)
		return list
	end

	-- A payload that satisfies every row and step, to walk through all of them.
	local function full(row: any): { [string]: any }
		local payload = {
			kind = "hole",
			land = "toon",
			way = "giveBack",
			power = "gust",
			id = "brick",
			size = 1,
			won = true,
			n = 5,
			why = "hill",
		}
		for key, value in row.when or {} do
			payload[key] = value
		end
		return payload
	end

	describe("the data", function()
		it("names only topics that somebody publishes, and only keys that publisher speaks of", function()
			local folders = {}
			for _, system in Layout.systems(t.Root) do
				folders[system.name] = system
			end
			local function source(dir: string): string
				local out = {}
				for _, entry in fs.readDir(dir) do
					local path = dir .. "/" .. entry
					if fs.isDir(path) then
						table.insert(out, source(path))
					elseif string.match(entry, "%.luau$") then
						table.insert(out, fs.readFile(path))
					end
				end
				return table.concat(out, "\n")
			end
			local kernel, read, missing = fs.readFile(t.Root .. "/core/server/Kernel.luau"), {}, {}
			local function check(row: any)
				local owner, name = string.match(row.topic, "^(%w+)%.(%w+)$")
				if owner == "Kernel" then
					expect(string.find(kernel, `Publish("{row.topic}"`, 1, true) ~= nil).toBe(true)
					return
				end
				local system = folders[owner]
				if not system or not system.server then
					table.insert(missing, row.topic)
					return
				end
				read[owner] = read[owner] or source(t.Root .. "/" .. system.server)
				if not string.match(read[owner], `Publish%(%s*"{name}"`) then
					table.insert(missing, row.topic)
				end
				local keys = {}
				for key in row.when or {} do
					table.insert(keys, key)
				end
				for _, spec in row.fields or {} do
					if not string.match(spec, "^[=@]") then
						table.insert(keys, (string.gsub(spec, "^#", "")))
					end
				end
				for _, key in keys do
					expect(Rules.PRIVATE[key]).toBeNil()
					if not string.match(read[owner], `%f[%w]{key}%f[%W]`) then
						table.insert(missing, row.topic .. " has no " .. key)
					end
				end
			end
			for _, row in Config.Rows do
				check(row)
			end
			for _, row in Config.Funnel do
				check(row)
			end
			expect(missing).toEqual({})
		end)

		it("has sixteen steps of the first evening, the story ones by their own names", function()
			expect(#Config.Funnel).toBe(16)
			local seen = {}
			for _, step in Config.Funnel do
				expect(seen[step.id]).toBeNil()
				seen[step.id] = true
				if step.topic == "Story.Step" then
					expect(Story.ById[step.when.step] ~= nil).toBe(true)
				end
			end
		end)

		it("stays inside what Roblox keeps: 100 event names, 3 fields, 8 000 combinations", function()
			local names = 1 -- Session_Start of the kernel
			for name in Config.Events do
				names += if name ~= "Funnel" and name ~= "Money" then 1 else 0
			end
			expect(names <= 100).toBe(true)
			local lands, sizes = #Lands.List, #Big.SIZES
			local doings, literals, keys = { quiet = true }, 0, {}
			for _, row in Config.Rows do
				if row.doing then
					doings[row.doing] = true
				end
				if row.event then
					expect(#row.fields <= 3).toBe(true)
				end
				if row.event == "Play" then
					local which = row.fields[2]
					if string.sub(which, 1, 1) == "=" then
						literals += 1
					else
						keys[row.topic] = which
					end
				end
			end
			local groups = 0
			for _ in doings do
				groups += 1
			end
			-- how many values a key of a payload can take
			local values = {
				["Ring.Over"] = 2,
				["Big.Sized"] = sizes,
				["Tasks.Done"] = 30,
				["Folk.Beaten"] = 2,
				["Odd.Found"] = 6,
				["Chords.Met"] = 6,
				["Powers.Cast"] = 16,
				["Caps.Woke"] = #Firsts.List,
			}
			local read = 0
			for topic in keys do
				expect(values[topic] ~= nil).toBe(true)
				read += values[topic]
			end
			local minutes, days = #Config.Minutes + 1, #Config.Days + 1
			local all = minutes * groups * (lands * sizes + 1) -- Leave
				+ (literals + read) * lands -- Play
				+ 15 * lands -- Friend
				+ #Config.Funnel * minutes -- Stopped
				+ #Config.Funnel -- Step
				+ groups * days -- First
				+ days * (#Config.Away + 1) -- Back
			expect(all <= 8000).toBe(true)
		end)
	end)

	describe("the rules", function()
		it("puts numbers into steps and lets only words into a field", function()
			local steps = Config.Minutes
			expect(Rules.span(steps, 0.2)).toBe("<1")
			expect(Rules.span(steps, 1)).toBe("1-3")
			expect(Rules.span(steps, 39.9)).toBe("20-40")
			expect(Rules.span(steps, 60)).toBe("60+")
			expect(Rules.span(steps, 900)).toBe("60+")
			expect(Rules.word("toon")).toBe("toon")
			expect(Rules.word(nil)).toBe("none")
			expect(Rules.word(false)).toBe("no")
			for _, bad in { "m_12_1", "123", "two words", "", string.rep("a", 40) } do
				expect(Rules.word(bad)).toBe("other")
			end
			expect(Rules.word(12)).toBe("other")
			expect(Rules.word("anna", { "Anna" })).toBe("other")
		end)

		it("gives so many calls in any sixty seconds and no more", function()
			local purse, taken = Rules.purse(), 0
			for tick = 0, 119 do
				for _ = 1, 3 do
					taken += if Rules.take(purse, tick, 50) then 1 else 0
				end
			end
			expect(taken).toBe(100)
		end)

		it("gathers equal ones and drops the least important when too much waits", function()
			local box = Rules.box()
			for _ = 1, 4 do
				Rules.put(box, { key = "a", rank = 4, due = 0, value = 1 }, 3)
			end
			Rules.put(box, { key = "b", rank = 5, due = 0, value = 1 }, 3)
			Rules.put(box, { rank = 1, due = 0, value = 1 }, 3)
			Rules.put(box, { key = "c", rank = 3, due = 0, value = 1 }, 3)
			expect(box.dropped).toBe(1)
			local ranks = {}
			for _, item in Rules.due(box, 0) do
				table.insert(ranks, item.rank)
			end
			expect(ranks).toEqual({ 1, 3, 4 })
			expect(Rules.due(box, 0)[3].value).toBe(4)
		end)
	end)

	describe("the first evening", function()
		it("reports every step once, in whatever order, also after leaving and coming back", function()
			local h = boot()
			local p = h:Join()
			local function walk(player: any)
				for i = #Config.Funnel, 2, -1 do
					local step = Config.Funnel[i]
					say(h, player, step.topic, full(step))
					say(h, player, step.topic, full(step))
				end
				h:Advance(6)
			end
			walk(p)
			local again = h:Rejoin(p, 3600)
			walk(again)
			local later = h:Rejoin(again, 3 * 86400)
			walk(later)
			local count = {}
			for _, one in sent(h, "onboarding") do
				count[one.step] = (count[one.step] or 0) + 1
				expect(one.name).toBe(Config.Funnel[one.step].id)
			end
			for i = 1, #Config.Funnel do
				expect(count[i]).toBe(1)
			end
			expect(#sent(h, "custom", "Step")).toBe(#Config.Funnel)
			expect(t.warnings).toEqual({})
		end)

		it("is brought by the story itself: she arrives and has ridden", function()
			local h = boot({ "bag", "big", "land", "friends", "mount", "story", "pulse" })
			h:Join()
			h:Advance(200)
			local names = {}
			for _, one in sent(h, "onboarding") do
				table.insert(names, one.name)
			end
			expect(names[1]).toBe("arrive")
			expect(names[2]).toBe("ride")
			expect(t.warnings).toEqual({})
		end)
	end)

	describe("leaving and coming back", function()
		it("says how long, what, where, how big, and what was still missing", function()
			local h = boot(REAL)
			local p = h:Join()
			h:Advance(200)
			say(h, p, "Tasks.Done", { kind = "hole", land = "toon" })
			h:Advance(10)
			h:Leave(p)
			local leave = sent(h, "custom", "Leave")[1]
			expect(leave.value).toBe(3)
			local f = fields(leave)
			expect(f[1]).toBe("3-5")
			expect(f[2]).toBe("task")
			local land, size = string.match(f[3], "^(%a+) (%a+)$")
			expect(Lands.ById[land] ~= nil).toBe(true)
			expect(size).toBe("kitten")
			expect(fields(sent(h, "custom", "Stopped")[1])).toEqual({ "ride", "3-5" })
			local play = sent(h, "custom", "Play")[1]
			expect(fields(play)).toEqual({ "task", "hole", "toon" })
			expect(t.warnings).toEqual({})
		end)

		it("calls it quiet after a minute of nothing", function()
			local h = boot()
			local p = h:Join()
			say(h, p, "Tasks.Done", { kind = "hole" })
			h:Advance(90)
			h:Leave(p)
			expect(fields(sent(h, "custom", "Leave")[1])).toEqual({ "1-3", "quiet", "none none" })
		end)

		it("counts real days and says what comes first on a later one", function()
			local h = boot()
			local p = h:Join()
			h:Advance(10)
			local same = h:Rejoin(p, 60)
			expect(#sent(h, "custom", "Back")).toBe(0)
			local day2 = h:Rejoin(same, 2 * 86400)
			say(h, day2, "Night.Rang", { night = 3 })
			say(h, day2, "Tasks.Done", { kind = "hole" })
			h:Advance(6)
			local back = sent(h, "custom", "Back")
			expect(#back).toBe(1)
			expect(back[1].value).toBe(2)
			expect(fields(back[1])).toEqual({ "2-3", "24-72" })
			local first = sent(h, "custom", "First")
			expect(#first).toBe(1)
			expect(fields(first[1])).toEqual({ "dream", "2-3" })
			expect(h:Section(day2, "Pulse").days).toBe(2)
		end)
	end)

	describe("with the whole game", function()
		it("takes nothing the game does by itself for something she did", function()
			local Release = t.Content("Release")
			local systems = {}
			for _, system in Layout.systems(t.Root) do
				if system.server and table.find(Release.Only.wild, system.name) then
					table.insert(systems, system.name)
				end
			end
			local h = boot(systems)
			local p = h:Join()
			h:Advance(200)
			local again = h:Rejoin(p, 2 * 86400)
			h:Advance(120)
			local did = {}
			for _, name in { "Play", "First", "Friend" } do
				for _, one in sent(h, "custom", name) do
					table.insert(did, name .. " " .. table.concat(fields(one), " "))
				end
			end
			expect(did).toEqual({})
			expect(h:Section(again, "Pulse").days).toBe(2)
		end)
	end)

	describe("stars", function()
		it("come in by their source, gathered, and what goes is one sink", function()
			local h = boot(REAL)
			local p = h:Join()
			local Bag = h:System("Bag")
			Bag:Add(p, "star", "all", 50, "hill")
			Bag:Add(p, "star", "all", 20, "hill")
			Bag:Take(p, "star", "all", 30, "toy")
			h:Advance(70)
			local came, went = {}, {}
			for _, one in sent(h, "economy") do
				table.insert(if one.isSource then came else went, one)
				expect(one.currency).toBe("stars")
				expect(one.balance).toBe(40)
			end
			expect(#came).toBe(1)
			expect(came[1].amount).toBe(70)
			expect(came[1].sku).toBe("hill")
			expect(#went).toBe(1)
			expect(went[1].amount).toBe(30)
			expect(went[1].sku).toBe("spent")
			expect(t.warnings).toEqual({})
		end)
	end)

	describe("the purse", function()
		it(
			"holds under twenty players who never stop, for ten minutes, and every leaving still gets out",
			function()
				local h = boot()
				local players = {}
				for i = 1, 20 do
					players[i] = h:Join()
				end
				local kinds = {}
				for a = 1, 6 do
					for b = 1, 6 do
						table.insert(kinds, string.sub("abcdef", a, a) .. string.sub("ghijkl", b, b))
					end
				end
				local made, per, lefts = #h.adapters.log.analytics, {}, 0
				for second = 1, 600 do
					for i, p in players do
						for k = 1, 3 do
							say(
								h,
								p,
								"Tasks.Done",
								{ kind = kinds[(second * 7 + i + k * 13) % #kinds + 1], land = "toon" }
							)
						end
						say(h, p, "Ring.Over", { won = second % 2 == 0 })
						say(h, p, "Friends.Joined", { way = "giveBack" })
						say(h, p, "Bag.Got", { kind = "star", n = 1, why = "ring" })
						say(h, p, "Story.Step", { step = "touch" })
					end
					if second % 30 == 0 then
						local i = second // 30
						players[i] = h:Rejoin(players[i], 0)
						lefts += 1
					end
					h:Advance(1)
					local now = #h.adapters.log.analytics
					per[second], made = now - made, now
				end
				local worst, window = 0, 0
				for second, n in per do
					window += n - (per[second - 60] or 0)
					worst = math.max(worst, window)
				end
				local mine = Config.Purse.base + Config.Purse.perPlayer * 20
				-- the window holds the kernel's two Session_Start as well
				expect(worst <= mine + 2).toBe(true)
				expect(worst > 100).toBe(true) -- it was pressed
				expect(worst <= 120 + 20 * 20).toBe(true)
				expect(#sent(h, "custom", "Leave")).toBe(lefts)
				local steps = {}
				for _, one in sent(h, "onboarding") do
					local key = one.player.UserId .. "/" .. one.step
					expect(steps[key]).toBeNil()
					steps[key] = true
				end
				expect(t.warnings).toEqual({})
			end
		)
	end)

	describe("what it never does", function()
		it("does not throw on a payload with missing or wrong fields, or with no player", function()
			local h = boot(REAL)
			local p = h:Join()
			for _, topic in topics() do
				if not string.match(topic, "^Kernel") then
					say(h, p, topic, nil)
					say(h, p, topic, {})
					say(h, p, topic, {
						kind = 5,
						land = {},
						size = "big",
						n = -1.5,
						why = {},
						won = 7,
						way = 12,
						step = false,
					})
					say(h, p, topic, { kind = "star", n = "many", size = 99 })
					say(h, nil, topic, {})
				end
			end
			h:Advance(70)
			h:Leave(p)
			say(h, p, "Tasks.Done", { kind = "hole" }) -- and one who has gone
			h:Advance(70)
			-- Other systems listen to some of these topics too and are not this spec's business.
			for _, warning in t.warnings do
				if
					string.find(warning, "[Pulse]", 1, true)
					or string.find(warning, "systems/pulse/src", 1, true)
				then
					error(warning)
				end
			end
		end)

		it("never sends a name, a user id, a body's key or free text", function()
			local h = boot(REAL)
			local p = h:Join(5551234, "Wilhelmine")
			for _, bad in { "Wilhelmine", 5551234, "m_5551234_1", "hello my friend", "u5551234" } do
				for _, topic in topics() do
					if not string.match(topic, "^Kernel") then
						say(h, p, topic, {
							kind = bad,
							way = bad,
							power = bad,
							id = bad,
							size = bad,
							won = bad,
							why = bad,
							land = bad,
							n = 1,
							user = bad,
							users = { bad },
							owner = bad,
							key = bad,
							name = bad,
							text = bad,
							step = "mama",
						})
						say(h, p, topic, { kind = "star", n = 1, why = bad })
					end
				end
			end
			h:Advance(130)
			h:Leave(p)
			local function clean(value: any)
				if type(value) == "string" then
					local low = string.lower(value)
					for _, bad in { "wilhelmine", "5551234", "m_", "hello" } do
						if string.find(low, bad, 1, true) then
							error("personal: " .. value)
						end
					end
				end
			end
			expect(#sent(h) > 20).toBe(true)
			for _, one in sent(h) do
				clean(one.name)
				clean(one.sku)
				clean(one.currency)
				clean(one.transactionType)
				for key, value in one.fields or {} do
					expect(string.match(key, "^CustomField0[123]$") ~= nil).toBe(true)
					clean(value)
				end
			end
		end)

		it("says nothing when switched off, and nothing in Studio", function()
			local function quiet(h: any)
				local p = h:Join()
				say(h, p, "Tasks.Done", { kind = "hole" })
				say(h, p, "Story.Step", { step = "mama" })
				h:Advance(70)
				h:Leave(p)
				expect(#sent(h)).toBe(0)
			end
			local studio = t.MockAdapters.new()
			studio.IsStudio = true
			quiet(boot(nil, studio))
			Config.On = false
			local ok, err = pcall(function()
				quiet(boot())
			end)
			Config.On = true
			if not ok then
				error(err)
			end
		end)
	end)
end
