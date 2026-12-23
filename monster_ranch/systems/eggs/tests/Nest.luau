-- The ranch of the client specs: a player with pets, and eggs that land the way a flight lands them.
return function(t)
	local Vector2, Vector3, CFrame = t.Roblox.Vector2, t.Roblox.Vector3, t.Roblox.CFrame
	local Ranch = t.Content("Ranch")
	local plot = t.Content("Sky").plot(1)
	local Nest = { Plot = plot, Cradle = (plot * CFrame.new(Ranch.CRADLE)).Position }

	-- options: lines (already at home), clients, network, localeId, viewport, before(h, p)
	function Nest.start(options: any?)
		local o = options or {}
		local h = t.TestKernel.new({ systems = { "pets", "worlds", "eggs" } })
		local p = h:Join()
		for _, line in o.lines or {} do
			h:System("Pets"):Welcome(p, line, false)
		end
		if o.before then
			o.before(h, p)
		end
		h.kernel.State:FlushAll()
		local c = t.ClientHarness.new(h, p, {
			clients = o.clients or { "eggs", "pets" },
			viewport = o.viewport or Vector2.new(568, 320),
			network = o.network,
			localeId = o.localeId,
			touch = o.touch,
		})
		c:Advance(0.3)
		c.character:PivotTo(plot * CFrame.new(Ranch.PAD + Vector3.new(0, 3, 0)))
		local cues = {}
		for _, name in { "Wobbling", "Cracked", "Hatched", "HatchOver" } do
			c.kernel:_cue("Eggs." .. name):Connect(function(what)
				table.insert(cues, { name, what })
			end)
		end
		-- Whims come by chance and take their time: only their own spec wants them.
		local Eggs = c.kernel:Get("Eggs")
		if Eggs.Show() then
			Eggs.Show().Whim = false
		end
		return { h = h, p = p, c = c, cues = cues, Eggs = Eggs }
	end

	-- The server draws until this kind comes out: { new, rarity }; the shell is then in the save.
	function Nest.draw(w: any, kind: any?): any
		local k = kind or {}
		local shell
		for _ = 1, 4000 do
			shell = w.h:System("Eggs"):Draw(w.p, {
				nest = k.nest or 1,
				size = k.size or 1,
				glow = 0,
				coat = k.coat or false,
				counts = true,
			})
			if (k.new == nil or shell.new == k.new) and (not k.rarity or shell.rarity == k.rarity) then
				return shell
			end
		end
		error("no such egg came out")
	end

	function Nest.land(w: any, bullseye: boolean?): (any) -> ()
		local egg = w.Eggs:New(1, 2)
		local at = plot * CFrame.new(Ranch.PAD + Vector3.new(-3.4, 2, 0))
		egg:Place(at)
		return w.Eggs:Land({ egg = egg, at = at, bullseye = bullseye == true })
	end

	function Nest.show(w: any): any
		return w.Eggs.Show().Now
	end

	-- Until the show is in this state (nil: over). Returns the seconds it took.
	function Nest.till(w: any, state: string?, most: number?): number
		local seconds = 0
		while seconds < (most or 30) do
			local show = Nest.show(w)
			if (show and show.state) == state then
				return seconds
			end
			w.c:Advance(1 / 20, 1 / 20)
			seconds += 1 / 20
		end
		error(string.format("never came to %s", tostring(state)))
	end

	function Nest.tap(w: any)
		w.c:Finger(Vector2.new(250, 150)):Up()
		w.c:Advance(0.1)
	end

	function Nest.count(w: any, name: string): number
		local count = 0
		for _, cue in w.cues do
			count += if cue[1] == name then 1 else 0
		end
		return count
	end

	function Nest.saved(w: any): any
		return w.h:Section(w.p, "Eggs").shell
	end

	return Nest
end
