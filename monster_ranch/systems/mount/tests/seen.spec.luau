-- Whoever rides sees what she rides: after a fight, on foot, called, in another size (a child of eight had an invisible cat for four
-- minutes, 25 December 2026: lost, on foot, a tap on a size).
return function(t)
	local it, expect = t.it, t.expect
	local FRAME = 1 / 30

	local function game(): any
		local h = t.TestKernel.new({ systems = { "big", "land", "friends", "wild", "ring", "mount" } })
		local Big = h:System("Big")
		function Big:Pool()
			return 12
		end
		local p = h:Join()
		local c = t.ClientHarness.new(h, p)
		c:Advance(1)
		local g = { h = h, p = p, c = c, mine = c.kernel:Get("Mount"), ring = c.kernel:Get("Ring") }
		function g.run(seconds: number, dt: number?)
			c:Advance(seconds, dt or FRAME)
		end
		function g.tap(size: number)
			c.world:Run(function()
				c.kernel:Get("Big"):Tap(size)
			end)
			g.run(1)
		end
		function g.foot(on: boolean)
			c.world:Run(function()
				g.mine:Foot(on)
			end)
			g.run(1)
		end
		-- nil, or why nobody can see her
		function g.blind(): string?
			local critter = g.mine:Body()
			if not critter then
				return "no body"
			elseif not critter.model:IsDescendantOf(c.world.workspace) then
				return "out of the world, parent "
					.. tostring(critter.model.Parent)
					.. ", level "
					.. critter.level
			elseif critter.hidden then
				return "hidden"
			end
			local parts, best = 0, "no part"
			for _, part in critter.model:GetDescendants() do
				if part:IsA("BasePart") then
					parts += 1
					local far = (part.Position - critter.place.Position).Magnitude
					if
						part.Transparency < 1
						and part.LocalTransparencyModifier < 1
						and far < critter.height * 3 + 5
					then
						return nil
					end
					best = string.format(
						"clear %.1f, faded %.1f, %.0f studs off",
						part.Transparency,
						part.LocalTransparencyModifier,
						far
					)
				end
			end
			return parts .. " parts, none to be seen: " .. best
		end
		return g
	end

	-- She may be glass for a moment, while the eye goes through her. After four seconds at the latest one sees her, and it stays so.
	-- `said` tells the way there when somebody is not to be seen.
	local function sees(g, said: { string }, what: string)
		local why, waited = g.blind(), 0
		while why and waited < 4 do
			g.run(0.5)
			waited += 0.5
			why = g.blind()
		end
		g.run(0.5)
		why = why or g.blind()
		table.insert(said, what .. ": " .. (why or "seen after " .. waited))
		if why then
			error(table.concat(said, " | "))
		end
	end

	it("on foot, called, another size", function()
		local g, said = game(), {}
		for _, sizes in { { 2, 1 }, { 3, 0 } } do
			g.tap(sizes[1])
			g.foot(true)
			sees(g, said, "on foot beside a " .. sizes[1])
			g.tap(sizes[1])
			g.tap(sizes[2])
			for _ = 1, 7 do -- a hill that becomes a kitten has fifty studs to run
				if g.mine:Afoot() then
					g.run(1)
				end
			end
			sees(g, said, "called and tapped " .. sizes[2])
			expect(g.mine:Afoot()).toBe(false)
			expect(g.mine:Size()).toBe(sizes[2])
		end
		expect(g.c:Problems()).toEqual({})
	end)

	it("put away while she is not drawn at all, she is there again afterwards", function()
		local g, said = game(), {}
		local critter = g.mine:Body()
		g.c.world:Run(function()
			g.mine:Take("test")
			g.mine:Stand(t.Roblox.CFrame.new(0, 5, 0))
			critter:_level("off") -- too far from the eye, or the queue of bodies is full
			g.mine:Stand(nil)
			g.mine:Give("test")
		end)
		g.run(1)
		sees(g, said, "after")
	end)

	it("after a match", function()
		local g, said = game(), {}
		local at = g.h:System("Mount"):Where(g.p)
		local key = g.h:System("Wild"):Spawn({
			line = "budling",
			stuff = "ink",
			size = 2,
			x = at.x + 20,
			z = at.z,
			r = 0,
			life = 300,
		})
		g.tap(2)
		sees(g, said, "before")
		expect(g.h:System("Ring"):Start({ g.p }, {
			key = key,
			line = "budling",
			stuff = "ink",
			size = 2,
			kind = "wild",
			brain = "first",
			cup = 1,
		}) ~= nil).toBe(true)
		g.run(1, 0.1)
		expect(g.ring:Show() ~= nil).toBe(true)
		local seconds, last = 0, ""
		while seconds < 150 do
			local show = g.ring:Show()
			if not show then
				table.insert(said, "over after " .. seconds .. " s")
				break
			end
			last = string.format(
				"%s of clash %s, answer %s",
				show.phase,
				tostring(show.beat),
				tostring(show.answer ~= nil)
			)
			if show.phase == "wait" and not show.answer then
				g.c.world:Run(function()
					for size = 0, 3 do -- anything she may be; who wins does not matter here
						if show:May(size) then
							g.c.kernel:Get("Big"):Tap(size)
							break
						end
					end
				end)
			end
			g.run(0.5, 0.1)
			seconds += 0.5
		end
		if g.ring:Show() then
			error("the match goes on after 150 s: " .. last)
		end
		g.run(1)
		sees(g, said, "after it")
		g.foot(true)
		sees(g, said, "on foot")
		g.tap(2)
		sees(g, said, "called")
		g.tap(1)
		g.run(3)
		sees(g, said, "a horse")
		g.tap(0)
		g.run(1)
		sees(g, said, "a kitten")
	end)
end
