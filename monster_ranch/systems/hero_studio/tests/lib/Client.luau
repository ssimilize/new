-- The studio on a phone, for the specs of the client: start({ hearts?, owned?, bag?, viewport?, localeId? }) -> world
return function(t)
	local Vector2 = t.Roblox.Vector2
	local FRAME = 1 / 15
	local SERVER = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "hero_studio" }

	local function start(options: any?): any
		local o = options or {}
		local h = t.TestKernel.new({ systems = SERVER })
		local p = h:Join()
		h:System("Pets"):Welcome(p, "staticat")
		h:System("Pets"):AddHearts(p, "staticat", o.hearts or 0)
		for _, path in o.owned or {} do
			h:System("HeroStudio"):Give(p, path, "test")
		end
		if o.bag then
			h:Section(p, "HeroStudio").bag = table.clone(o.bag)
			h:Section(p, "HeroStudio").first = true
		end
		h:Advance(2)
		local c = t.ClientHarness.new(h, p, {
			clients = o.clients or { "pets", "hero_studio" },
			viewport = o.viewport or Vector2.new(568, 320),
			touch = true,
			localeId = o.localeId,
		})
		c:Advance(1, FRAME)
		local w = { h = h, p = p, c = c, Router = c.kernel.Router }
		w.own = c.kernel:Get("HeroStudio")
		w.save = h:Section(p, "HeroStudio")
		function w.find(name: string): any
			return c.playerGui:FindFirstChild(name, true)
		end
		function w.click(name: string, seconds: number?)
			local button = w.find(name)
			assert(button, "there is no " .. name)
			c:Click(button)
			c:Advance(seconds or 0.4, FRAME)
		end
		-- Pulls the line until this piece hangs in the picture.
		function w.pull(name: string)
			local line = w.find("Line")
			for at = 0, line.CanvasSize.X.Offset, 90 do
				if w.find(name) then
					return
				end
				line.CanvasPosition = Vector2.new(at, 0)
			end
		end
		return w
	end
	return start
end
