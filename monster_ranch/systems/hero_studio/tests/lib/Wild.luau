-- The studio in the open world on a phone, for the specs of the client: start({ known?, clients?, viewport?, localeId?, stubs? }) -> world
return function(t)
	local Vector2 = t.Roblox.Vector2
	local FRAME = 1 / 15

	local function start(options)
		local o = options or {}
		local h = t.TestKernel.new({ systems = { "bag", "hero_studio" }, stubs = o.stubs })
		local p = h:Join()
		if o.known then
			h:Call(p, "HeroStudio.Save", { outfit = 1, code = h:System("HeroStudio"):Code(p) })
		end
		h:Advance(1)
		local c = t.ClientHarness.new(h, p, {
			clients = o.clients or { "bag", "hud", "hero_studio" },
			viewport = o.viewport or Vector2.new(568, 320),
			touch = true,
			localeId = o.localeId,
		})
		c:Advance(1, FRAME)
		local w = { h = h, p = p, c = c, own = c.kernel:Get("HeroStudio") }
		function w.find(name)
			return c.playerGui:FindFirstChild(name, true)
		end
		function w.click(name, seconds)
			c:Click(assert(w.find(name), "there is no " .. name))
			c:Advance(seconds or 0.4, FRAME)
		end
		return w
	end
	return start
end
