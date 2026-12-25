-- What is only seen in a moment is only there for it: the whole client at home, on a slow line, with the server's own kit. The
-- things of seven systems that nobody sees do not wait in memory; each moment says ahead that it comes, so nobody sees one of
-- them plain; and minutes later the room is free again.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local C, V = t.Roblox.CFrame.new, t.Roblox.Vector3.new
	local Laws, Ranch, Sky = t.Content("Laws"), t.Content("Ranch"), t.Content("Sky")
	local FRAME = 1 / 30
	local START = 1798891200 + 560 -- the clock on the plaza wakes while nobody does anything, at the end
	local PLOT = Sky.plot(1)
	-- Who has a part in one of the moments; everybody else only costs time here.
	local CLIENTS = {
		"pets",
		"worlds",
		"world_toon",
		"eggs",
		"flight",
		"seesaw",
		"ranch",
		"together",
		"rides",
		"band",
		"starbirth",
		"milestones",
		"hero_studio",
	}
	local HOME = { toon = true, flight = true, birth = true }
	-- Megabytes at home: what stands there. Before this rule it was all they have, for good: the second number.
	local MOST = {
		HeroStudio = { 0, 2.69 },
		Milestones = { 1.3, 1.95 },
		Together = { 1.6, 2.68 },
		Eggs = { 1, 2 },
		Starbirth = { 0.01, 3.96 },
		Band = { 1.85, 1.95 },
		Rides = { 0.65, 0.64 },
	}

	local function game()
		local h = t.TestKernel.new({
			systems = {
				"things",
				"pets",
				"worlds",
				"eggs",
				"flight",
				"seesaw",
				"ranch",
				"together",
				"rides",
				"band",
				"starbirth",
				"milestones",
				"decor",
				"hero_studio",
				"opening",
			},
			startTime = START,
		})
		local p = h:Join()
		-- A player of some weeks: nothing of the first minute runs, and Staticat may leave for the stars.
		local tons = { staticat = 100, budling = 80, inklet = 40 }
		for line, weight in tons do
			h:System("Pets"):Welcome(p, line)
			local pet = h:Section(p, "Pets").pets[line]
			pet.eaten = math.ceil(Laws.eatenFor(weight * 1000, pet.rank))
			pet.shown = Laws.form(weight * 1000)
		end
		h:Section(p, "Seesaw").places = 3
		h:Section(p, "HeroStudio").first = true
		local opening = h:Section(p, "Opening")
		opening.thrown, opening.done = true, true
		for _, path in { "Pets", "Seesaw", "HeroStudio", "Opening" } do
			h.kernel.State:Dirty(p, { "profile", path })
		end
		h:Call(p, "Pets.Team", { jump = { "budling", "staticat", "inklet" }, fly = {} })
		h:Advance(1)
		local c = t.ClientHarness.new(h, p, { noBoot = true, clients = CLIENTS })
		local server = require("../lib/ServerKit")(c, h, math.huge)
		for _ = 1, 60 do -- a server that has been there for a while
			c:Advance(1, FRAME)
			if server.Kit.Folder:GetAttribute("Done") then
				break
			end
		end
		c.character:PivotTo(PLOT * C(Ranch.PAD + V(0, 3, 0)))
		c.world.workspace.CurrentCamera.CFrame = PLOT * C(Ranch.PAD + V(0, 12, 20))
		c:Boot()
		c.network.lag = 0.25
		local w: any = { h = h, p = p, c = c, Kit = c.kernel.Core.World.Kit, plain = {}, most = 0 }
		w.Bake = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Craft.Bake)
		-- Megabytes of what a system has at home.
		function w.held(system: string): number
			local sum = 0
			for _, entry in w.Kit._entries do
				if entry.form and entry.system == system and HOME[entry.world] then
					sum += w.Bake.megabytes(entry.triangles)
				end
			end
			return sum
		end
		function w.has(name: string): boolean
			return w.Kit._entries[name].form ~= nil
		end
		-- Runs, and writes down what stands somewhere as a stand-in.
		function w.run(seconds: number, dt: number?, till: (() -> boolean)?)
			for _ = 1, seconds / (dt or FRAME) do
				c:Advance(dt or FRAME, dt or FRAME)
				w.most = math.max(w.most, w.Kit.Memory:Report().sample.tags.Kit)
				for thing, record in w.Kit._put do
					local entry = record.entry
					if
						MOST[entry.system]
						and not entry.form
						and thing:IsDescendantOf(c.world.workspace)
						and thing:GetPivot().Position.Y > -400
					then
						w.plain[entry.name] = (w.plain[entry.name] or 0) + 1
					end
				end
				if till and till() then
					return
				end
			end
		end
		function w.seen(): string
			local out = {}
			for name, frames in w.plain do
				table.insert(out, name .. ": " .. frames)
			end
			table.sort(out)
			table.clear(w.plain)
			return table.concat(out, ", ")
		end
		function w.go(at: any)
			c.character:PivotTo(at)
			c.world.workspace.CurrentCamera.CFrame = at * C(0, 9, 18)
		end
		function w.inside(fn: () -> any): any
			local out
			c.world:Run(function()
				out = fn()
			end)
			return out
		end
		function w.home()
			w.go(PLOT * C(Ranch.PAD + V(0, 3, 0)))
		end
		return w
	end

	local w: any
	describe("The kit, for a moment", function()
		it("at home only what stands there is here, and all of it before Ready says so", function()
			w = game()
			local ready
			w.c.world:Run(function()
				ready = w.Kit:Ready(nil, 20)
			end)
			w.run(20, FRAME, function()
				return ready ~= nil
			end)
			local plain = {}
			for _, record in w.Kit._put do
				if not record.entry.form and not record.entry.failed then
					table.insert(plain, record.entry.name)
				end
			end
			table.sort(plain)
			expect({ ready, table.concat(plain, ", ") }).toEqual({ true, "" })
			w.run(20)
			w.seen()
			local lines, now, before = {}, 0, 0
			for system, most in MOST do
				local held = w.held(system)
				now += held
				before += most[2]
				table.insert(lines, string.format("%s %.2f (%.2f)", system, held, most[2]))
				if held > most[1] then
					error(string.format("%s keeps %.2f MB at home, %.2f are enough", system, held, most[1]))
				end
			end
			table.sort(lines)
			local said =
				string.format("home: %.2f MB, before %.2f: %s", now, before, table.concat(lines, ", "))
			expect({ now < before - 9, said }).toEqual({ true, said })
		end)

		it("the studio opens with all of Gulp, and so does the stage on the plaza", function()
			local own = w.c.kernel:Get("HeroStudio")
			w.inside(function()
				own:Open()
			end)
			expect(own.Room.gulp.Late ~= nil).toBe(true) -- not here yet, and not to be seen
			w.run(1)
			expect(own.Room.gulp.Late).toBeNil()
			expect(w.held("HeroStudio") > 2).toBe(true)
			w.run(1)
			w.c:Close("HeroStudio.Studio")
			w.run(1)
			local Spots = t.Shared("HeroStudio", "Spots")
			w.go(Spots.STAGE * C(0, 3, Spots.SEEN + 30))
			w.run(1)
			expect(w.has("toon/show_round")).toBe(true)
			w.go(Spots.STAGE * C(0, 3, Spots.SEEN - 40))
			w.run(1)
			expect(w.seen()).toBe("")
			w.home()
		end)

		it("a medal falls when its cup is here", function()
			w.run(2)
			w.h:Section(w.p, "Milestones").count.wishes = 1
			w.h.kernel.Bus:Publish("Pets.Changed", w.p, { what = "fed" })
			local said = false -- the line is gone again after a few seconds
			for _ = 1, 24 do
				w.run(0.25)
				said = said or w.c:HasText("Wishes granted: 1")
			end
			expect(said).toBe(true)
			expect(w.seen()).toBe("")
		end)

		it("an egg: halves, cracks, paws", function()
			local Eggs = w.c.kernel:Get("Eggs")
			local at = PLOT * C(Ranch.PAD + V(-3.4, 2, 0))
			local egg = w.inside(function()
				return Eggs:New(1, 2)
			end)
			w.inside(function()
				egg:Place(at)
			end)
			w.inside(function()
				Eggs:Cell("candy", 5):Destroy() -- she flew through this weather
			end)
			w.run(1)
			for _, name in { "egg_crack3", "egg_top", "egg_cup", "egg_eye", "egg_paw_lit" } do
				expect({ name, w.has("toon/" .. name) }).toEqual({ name, true })
			end
			w.seen() -- the shell itself was put there without a word; in a flight it is asked for when that begins
			local shell =
				w.h:System("Eggs"):Draw(w.p, { nest = 1, size = 1, glow = 0, coat = "candy", counts = true })
			w.inside(function()
				Eggs:Land({ egg = egg, at = at, bullseye = false })(shell)
			end)
			w.run(40, FRAME, function()
				return Eggs.Show().Now == nil
			end)
			expect(Eggs.Show().Now).toBeNil()
			expect(w.seen()).toBe("")
		end)

		it("the farewell of a giant: egg, halves and her picture in the sky", function()
			w.run(5)
			local Starbirth = w.c.kernel:Get("Starbirth")
			expect(w.has("birth/staticat") or w.has("birth/egg")).toBe(false)
			expect(w.inside(function()
				return Starbirth:Go("staticat")
			end)).toBe(true)
			w.run(60, FRAME, function()
				return Starbirth.Debug().act == nil
			end)
			expect(Starbirth.Debug().act).toBeNil()
			expect(w.has("birth/staticat")).toBe(true)
			expect(w.seen()).toBe("")
			expect(w.h:System("Starbirth"):Births(w.p)).toBe(1)
		end)

		it("on the plaza: the stick, the notes, the balloon, the heart, the sign of the race", function()
			w.run(3)
			w.go(PLOT * C(t.Shared("Rides", "Spots").SIGN + V(0, 3, 0)))
			w.run(1)
			expect(w.has("toon/ride_flag")).toBe(true)
			w.go(t.Shared("Band", "Spots").STAGE * C(0, 3, 34))
			w.run(1)
			local band = w.c.kernel:Get("Band"):_parts()
			w.inside(function()
				band.show:Stick(true, 3)
				for _ = 1, 20 do
					band.notes:Pop(V(0, 10, 0))
				end
			end)
			expect(#band.notes.up).toBe(15)
			w.run(2)
			expect(#band.notes.up).toBe(0)
			w.go(t.Shared("Together", "Spots").PLAZA * C(0, 3, 10))
			w.run(1)
			expect(w.has("toon/plaza_balloon") and w.has("toon/plaza_heart")).toBe(true)
			expect(w.seen()).toBe("")
		end)

		it("minutes later the room is free again", function()
			w.home()
			local plaza, woke = w.c.kernel:Get("Together"):_parts().plaza, false
			expect({ plaza.awake, plaza.other }).toEqual({ false, nil })
			w.run(290, 0.5, function()
				if plaza.awake and not woke then
					woke = true
					expect(w.has("toon/great_clock_awake")).toBe(true) -- with a body
				end
				return false
			end)
			expect({ woke, plaza.awake, plaza.other }).toEqual({ true, false, nil })
			expect(w.seen()).toBe("")
			for system, most in MOST do
				local held = w.held(system)
				-- One more cup on the shelf, one picture in the sky.
				if held > most[1] + 0.25 then
					error(string.format("%s still has %.2f MB", system, held))
				end
			end
			expect(w.most <= 64).toBe(true)
			expect(w.Kit.Memory:Report().breaches).toBe(0)
			expect(w.c:Problems()).toEqual({})
		end)
	end)
end
