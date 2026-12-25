-- The lantern at the gate in the real client, from the press to the morning, for somebody alone (studio_night_1, t 500, 1900, 2730, 2770).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("../../odd/tests/Phone")
	local RobloxMock = require("../../../scripts/runtime/RobloxMock")
	local FRAME = 1 / 30

	-- She stands before her lantern; hours.now is what her clock shows.
	local function boot(worker: boolean?)
		local r = Phone.boot(t, { more = { "home", "work" } })
		local h, c, p = r.h, r.c, r.p
		local x, z = r:Ranch()
		local Home, save = h:System("Home"), h:Section(p, "Work")
		save.first, save.soon = false, false
		if worker then
			if not Home:Find(p, "work_garden") then
				Home:Add(p, "work_garden", 14, 0)
			end
			local id = h:System("Friends")
				:Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
			save.places.garden = { id = id, size = 0, since = 1, work = 0 }
		end
		local hours = { now = 12 }
		local Land = c.kernel:Get("Land")
		Land.Hour = function()
			return hours.now
		end
		r:Go(x, z)
		h:Advance(21)
		c:Advance(1.5, FRAME)
		local evening = c.kernel:Get("Home"):Yard().extras.work_evening
		local at = evening.at.Position
		r:Go(at.X + 3, at.Z + 3)
		c:Advance(2, FRAME)
		return r, evening, hours
	end

	local function offered(r): number
		local n = 0
		for _, gui in r.c.playerGui:GetDescendants() do
			if gui.Name == "Offer" and gui:IsA("GuiButton") and r.c:IsShown(gui) then
				n += 1
			end
		end
		return n
	end

	-- What one reads now, for a message that says why.
	local function reads(r, line: string): string
		return if r.c:HasText(line) then line else "not shown: " .. table.concat(r.c:Texts(), " | ")
	end

	local function push(r, x: number, z: number)
		local human = r.c.character:FindFirstChildOfClass("Humanoid")
		RobloxMock.rawSet(human, "MoveDirection", t.Roblox.Vector3.new(x, 0, z))
	end

	describe("The lantern at the gate, alone", function()
		it(
			"offers nothing by day; at night one press lays both down, says so and how long, and one press gets her up",
			function()
				local r, evening, hours = boot()
				local c, Mount = r.c, r.c.kernel:Get("Mount")
				expect({ evening.offer == nil, offered(r) }).toEqual({ true, 0 })
				expect(next(evening.crew.rows)).toBeNil() -- nobody works here

				hours.now = 21.6
				c:Advance(1, FRAME)
				expect({ evening.offer ~= nil, offered(r) }).toEqual({ true, 1 })
				r:Offer()
				c:Advance(1.5, FRAME)
				expect({ evening.On, Mount:Busy() }).toEqual({ true, "evening" })
				expect(reads(r, "Sleep until morning.")).toBe("Sleep until morning.")
				expect(offered(r)).toBe(0)
				local critter = Mount:Body()
				expect(critter:Doing()).toBe("sleep")
				-- she lies beside it, not on it and not in it (no heroes in this harness: what Mount is told)
				local far = (evening.carry.hero.Position - critter.place.Position).Magnitude
				expect({ evening.carry.pose, far > 1, far < 14 }).toEqual({ "nap", true, true })

				-- Within ten seconds she knows how long, and that she may go.
				c:Advance(4, FRAME)
				local line = "The night lasts 8 more min. Get up any time."
				expect(reads(r, line)).toBe(line)
				expect(c:Button("Who works tonight?")).toBeNil()
				c:Click(c:Button("Get up"))
				c:Advance(1.5, FRAME)
				expect({ evening.On, Mount:Busy() == nil, Mount:Body():Doing() ~= "sleep" }).toEqual({
					false,
					true,
					true,
				})
				expect({ c:Button("Get up") == nil, offered(r) }).toEqual({ true, 1 })
				expect(r:Wrong()).toEqual({})
			end
		)

		it("she wakes by herself when it is light", function()
			local r, evening, hours = boot()
			local c = r.c
			hours.now = 5.4
			c:Advance(1, FRAME)
			r:Offer()
			c:Advance(6, FRAME)
			expect(evening.On).toBe(true)
			hours.now = 5.7
			c:Advance(1, FRAME)
			expect(evening.On).toBe(false)
			expect(reads(r, "Good morning.")).toBe("Good morning.")
			c:Advance(1, FRAME)
			expect({ c.kernel:Get("Mount"):Busy() == nil, evening.offer == nil }).toEqual({ true, true })
			expect(r:Wrong()).toEqual({})
		end)

		it("a stick still held from walking there does not wake her, a new push does", function()
			local r, evening, hours = boot()
			local c = r.c
			hours.now = 22
			c:Advance(1, FRAME)
			push(r, 0, 1)
			c.world:Run(function()
				evening:Lie()
			end)
			c:Advance(1.5, FRAME)
			expect(evening.On).toBe(true)
			push(r, 0, 0)
			c:Advance(0.5, FRAME)
			push(r, 1, 0)
			c:Advance(0.2, FRAME)
			expect(evening.On).toBe(false)
			push(r, 0, 0)
			expect(r:Wrong()).toEqual({})
		end)

		it(
			"her friend lies down at every size, never larger than a horse there, and has its own size again after",
			function()
				local r, evening, hours = boot()
				local c = r.c
				local Big, Mount = t.Content("Big"), c.kernel:Get("Mount")
				hours.now = 22
				c:Advance(1, FRAME)
				for size = 0, 3 do
					r:Size(size, r.p)
					c:Advance(2, FRAME)
					c.world:Run(function()
						evening:Lie()
					end)
					c:Advance(1.5, FRAME)
					local critter = Mount:Body()
					local tall, own = critter.height, Big.SIZES[size + 1].studs
					expect({ size, evening.On, critter:Doing(), evening.carry.studs }).toEqual({
						size,
						true,
						"sleep",
						math.min(own, Big.SIZES[2].studs),
					})
					c.world:Run(function()
						evening:Close()
					end)
					c:Advance(1.5, FRAME)
					if size >= 2 then
						expect(Mount:Body().height > tall * 2).toBe(true)
					end
				end
				expect(r:Wrong()).toEqual({})
			end
		)

		it(
			"what the evening brings still reaches her: a word and a question, and an answer leaves her in bed",
			function()
				local r, evening, hours = boot()
				local c = r.c
				hours.now = 22
				c:Advance(1, FRAME)
				c.world:Run(function()
					evening:Lie()
				end)
				c:Advance(1.5, FRAME)
				local UI, answer = c.kernel.Core.UI, nil
				c.world:Run(function()
					UI.Toast({ Text = "Somebody is coming already.", Icon = "moon" })
				end)
				c.world:Run(function()
					answer = UI.Ask({
						Title = "Tonight, here, together?",
						Text = "Good morning.",
						Choices = { { id = "yes", text = "Ring the bell" }, { id = "no", text = "Not now" } },
					})
				end)
				c:Advance(1.5, FRAME)
				expect(reads(r, "Somebody is coming already.")).toBe("Somebody is coming already.")
				expect({ evening.On, c:Button("Not now") ~= nil }).toEqual({ true, true })
				c:Click(c:Button("Not now"))
				c:Advance(1, FRAME)
				expect({ answer, evening.On, c:Button("Get up") ~= nil }).toEqual({ "no", true, true })
				expect(r:Wrong()).toEqual({})
			end
		)

		it(
			"whoever has a worker finds the ranch from above behind a second button, and a line that names the lamps",
			function()
				local r, evening, hours = boot(true)
				local c = r.c
				hours.now = 21
				c:Advance(1, FRAME)
				r:Offer()
				c:Advance(1.5, FRAME)
				expect({ evening.On, evening.Above == true }).toEqual({ true, false })
				c:Click(c:Button("Who works tonight?"))
				c:Advance(1.5, FRAME)
				expect(evening.Above).toBe(true)
				local line = "Slide a friend up. Your lamps make it bigger."
				expect(reads(r, line)).toBe(line)
				-- the moon: back to sleep
				c:Click(c.playerGui:FindFirstChild("WorkGoodNight", true))
				c:Advance(1.5, FRAME)
				expect({ evening.On, evening.Above }).toEqual({ true, false })
				c:Click(c:Button("Who works tonight?"))
				c:Advance(1, FRAME)
				c:Click(c:Button("Get up")) -- one press from there as well
				c:Advance(1, FRAME)
				expect({ evening.On, c.kernel:Get("Mount"):Busy() == nil }).toEqual({ false, true })
				expect(r:Wrong()).toEqual({})
			end
		)
	end)
end
