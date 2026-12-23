-- A child with a phone, for the specs of the first minute: somebody who joins on the real server and the real client.
return function(t)
	local Ranch = t.Content("Ranch")
	local Vector2 = t.Roblox.Vector2
	local PHONE = Vector2.new(568, 320)
	local SYSTEMS = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "opening" }

	local Child = { PHONE = PHONE, Ranch = Ranch }

	-- more: ids of systems beside those of the first minute
	function Child.server(more: { string }?): (any, any)
		local systems = table.clone(SYSTEMS)
		for _, id in more or {} do
			table.insert(systems, id)
		end
		local h = t.TestKernel.new({ systems = systems, startTime = 86400 * 20000 + 3600 })
		return h, h:Join()
	end

	-- The throw without its show: the server alone, so that a spec can begin with the egg.
	function Child.throw(h, p)
		local next_ = h:Client(p).session.Flight.next
		local launch = h:Call(p, "Opening.Throw", { id = next_.id })
		h:Advance(launch.last + 0.1)
		local plan = h:Call(p, "Seesaw.Taps", { id = launch.id, taps = { 999 } }).flight
		local Pilot = require("../../flight/tests/Pilot")(t)
		Pilot.play(h, p, plan, { thumb = Pilot.NEW, seed = 5 })
	end

	-- options = { h, p, save = "home", network, touch, viewport, cover }
	function Child.join(options: any?)
		options = options or {}
		local h = options.h or t.TestKernel.new({ systems = SYSTEMS, startTime = 86400 * 20000 + 3600 })
		local p = options.p or h:Join()
		if options.save == "home" then
			Child.throw(h, p)
		end
		local c = t.ClientHarness.new(h, p, {
			clients = options.clients or { "pets", "eggs", "flight", "seesaw", "opening" },
			viewport = options.viewport or PHONE,
			network = options.network,
			cover = options.cover,
			touch = options.touch,
		})
		c:Advance(0.2)
		local me = { h = h, p = p, c = c, log = {}, clock = 0 }
		local opening = c.kernel:Get("Opening")

		function me.phase(): string
			return (opening:_now())
		end
		-- Waits until the step is `name`; `each` runs every frame. Seconds it took.
		function me.until_(name: string, most: number, each: ((number) -> ())?): number
			local from = me.clock
			while me.phase() ~= name do
				if me.clock - from > most then
					error(string.format("after %.1f s still in %s, not in %s", most, me.phase(), name), 2)
				end
				me.wait(1 / 20)
				if each then
					each(me.clock - from)
				end
			end
			me.log[name] = me.clock
			return me.clock - from
		end
		function me.wait(seconds: number)
			c:Advance(seconds, 1 / 20)
			me.clock += seconds
		end
		function me.thumb(): boolean
			local gui = c.playerGui:FindFirstChild("GhostThumb")
			return gui ~= nil and gui.Enabled
		end
		function me.buttons(): { string }
			local names = {}
			for _, button in c:Buttons(c.playerGui.Hud) do
				table.insert(names, button.Name)
			end
			table.sort(names)
			return names
		end
		-- LOOK=1: what happened when, for whoever tunes the minute.
		function me.note(who: string)
			local process = require("@lune/process")
			if not process.env.LOOK then
				return
			end
			local list = {}
			for name, at in me.log do
				table.insert(list, { name = name, at = at })
			end
			table.sort(list, function(a, b)
				return a.at < b.at
			end)
			local out = {}
			for _, row in list do
				table.insert(out, string.format("%s %.1f", row.name, row.at))
			end
			require("@lune/fs").writeFile(
				process.env.LOOK .. "/minute_" .. who .. ".txt",
				table.concat(out, ", ")
			)
		end
		function me.button(name: string): any
			for _, button in c:Buttons(c.playerGui) do
				if button.Name == name then
					return button
				end
			end
			error(name .. " is not there", 2)
		end
		function me.middle(name: string): any
			local gui = me.button(name)
			return gui.AbsolutePosition + gui.AbsoluteSize / 2
		end
		-- The seconds after the throw until the player is home with an egg: a thumb that drags along the line it sees.
		function me.hold(name: string, seconds: number)
			local finger = c:Finger(me.middle(name))
			me.wait(seconds)
			finger:Up()
			me.wait(1 / 30)
		end
		return me
	end

	return Child
end
