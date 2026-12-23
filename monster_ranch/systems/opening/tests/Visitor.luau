-- Somebody new, home with the first egg, in a game that has the hero studio: for the specs of "Who are you?" in the first minute.
return function(t)
	local Child = require("./Child")(t)
	local CLIENTS = { "pets", "eggs", "flight", "seesaw", "hero_studio", "opening" }
	local JUMP = 30 -- studs in one frame: more is a cut, and nobody may see it

	local Visitor = {}

	-- from: the visitor who left and comes back
	function Visitor.join(from: any?): any
		local h, p
		if from then
			h, p = from.h, from.h:Rejoin(from.p, 60)
		else
			h, p = Child.server({ "decor", "hero_studio" })
		end
		local me = Child.join({ h = h, p = p, save = if from then nil else "home", clients = CLIENTS })
		me.own = me.c.kernel:Get("HeroStudio")
		me.save = h:Section(p, "HeroStudio")
		me.cuts, me.seen = 0, 0 -- all cuts of the camera, and those that were not under the veil
		local camera = me.c.world.workspace.CurrentCamera
		local last = camera.CFrame.Position
		function me.watch()
			local now = camera.CFrame.Position
			if (now - last).Magnitude > JUMP then
				local veil = me.c.playerGui:FindFirstChild("Veil", true)
				me.cuts += 1
				me.seen += if veil and veil.BackgroundTransparency < 0.05 then 0 else 1
			end
			last = now
		end
		function me.see(seconds: number)
			for _ = 1, math.round(seconds * 20) do
				me.wait(1 / 20)
				me.watch()
			end
		end
		function me.click(name: string, seconds: number)
			me.c:Click(me.button(name))
			me.see(seconds)
		end
		-- Until the first question can be read.
		function me.asked()
			me.until_("who", 40)
			local waited = 0
			while not me.c:HasText("Who are you?") do
				assert(waited < 5, "nobody asked who they are")
				me.see(0.1)
				waited += 0.1
			end
			me.see(1.5)
		end
		return me
	end

	return Visitor
end
