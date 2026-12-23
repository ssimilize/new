--[[
	Phone: a server with some players who may do everything together, and the phone of the first of them.
		local Phone = t.require("./Phone")(t)
		local h, players, c = Phone.world(4, Phone.QUARTER - 19, { localeId = "es-mx" }?)
		local follow = Phone.see(a, b)       phone a sees the body of player b; follow() after every move of b
		c:Click(Phone.button(c, "GreatJoin"))      by the name of the button      Phone.parts(c)
]]
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local Laws = t.Content("Laws")
	local Vector2 = t.Roblox.Vector2
	local Phone = { FRAME = 1 / 30, QUARTER = 1798891200 } -- 1 January 2027, 12:00 UTC
	local FRAME = Phone.FRAME
	local ALL = { "pets", "flight", "seesaw", "ranch", "together" }

	function Phone.world(count: number, start: number, options: any?)
		local h = t.TestKernel.new({
			systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "together" },
			startTime = start,
		})
		local players = {}
		for index = 1, count do
			local p = h:Join()
			players[index] = p
			h:System("Pets"):Welcome(p, "budling")
			h:Section(p, "Pets").pets.budling.eaten = Laws.eatenFor(200 * index)
			h:Section(p, "Worlds").open = 4
			h:Section(p, "Worlds").best = 420
			for _, path in { { "Pets", "pets" }, { "Worlds", "open" }, { "Worlds", "best" } } do
				h.kernel.State:Dirty(p, { "profile", path[1], path[2] })
			end
		end
		h:Advance(1)
		local all: any = options or {}
		all.clients = ALL
		all.viewport = Vector2.new(568, 320)
		local c = t.ClientHarness.new(h, players[1], all)
		c:Advance(1.5, FRAME)
		return h, players, c
	end

	-- In the game the physics shows everybody to everybody; here each phone has a world of its own.
	function Phone.see(a, b): () -> ()
		local figure = RobloxMock.newInstance(a.world, "Player")
		RobloxMock.rawSet(figure, "Name", b.player.Name)
		RobloxMock.rawSet(figure, "DisplayName", b.player.DisplayName or b.player.Name)
		RobloxMock.rawSet(figure, "UserId", b.player.UserId)
		RobloxMock.rawSet(figure, "Parent", a.localPlayer.Parent)
		local body = a.Instance.new("Model")
		body.Name = b.player.Name
		local root = a.Instance.new("Part")
		root.Name = "HumanoidRootPart"
		root.Anchored = true
		root.Parent = body
		local human = a.Instance.new("Humanoid")
		human.Parent = body
		body.PrimaryPart = root
		body.Parent = a.world.workspace
		RobloxMock.rawSet(figure, "Character", body)
		local function follow()
			root.CFrame = b.character.PrimaryPart.CFrame
			human.Sit = b.character:FindFirstChildOfClass("Humanoid").Sit
		end
		follow()
		return follow
	end

	function Phone.parts(c)
		local out
		c.world:Run(function()
			out = c.kernel:Get("Together"):_parts()
		end)
		return out
	end

	function Phone.button(c, name: string)
		for _, button in c:Buttons() do
			if button.Name == name then
				return button
			end
		end
		return nil
	end

	return Phone
end
