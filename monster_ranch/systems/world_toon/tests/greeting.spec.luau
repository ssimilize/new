--[[
	The meadow greets whoever falls towards it: from high up its small things are away, near the ground they are all where
	they belong, and they came one after the other.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PACK, PLACE = "world_toon", 1

	describe(PACK .. ", coming home", function()
		it("springs up around whoever falls, first what is near", function()
			local h = t.TestKernel.new({ systems = {} })
			local c = t.ClientHarness.new(h, h:Join(), { clients = { PACK } })
			local Stack = c.kernel.Core.World.Stack
			local Sky = c:require(c.world.game:GetService("ReplicatedStorage").Content.Sky)
			local C = t.Roblox.CFrame
			local plot = Sky.plot(1)
			local way = Sky.way({
				from = (plot * C.new(20, 6, -34)).Position,
				to = (plot * C.new(38, 1, 2)).Position,
				top = PLACE + 0.9,
			})
			way:Rocket(PLACE + 0.9)
			Stack:On(way, true)
			local function away(): (number, number)
				local gone, all = 0, 0
				for _, one in Stack._rows[PLACE].place.Data.small or {} do
					all += 1
					gone += if one.thing:GetPivot().Position.Magnitude > 9000 then 1 else 0
				end
				return gone, all
			end
			local counts = {}
			for at = 0, way.Dive, 1 / 10 do
				local cframe = way:Down(at)
				c.world.workspace.CurrentCamera.CFrame = cframe
				Stack:Show(way:DownZ(at), at)
				for _ = 1, 6 do
					c.world:Frame(1 / 60)
				end
				local gone, all = away()
				table.insert(counts, { y = cframe.Position.Y, gone = gone, all = all })
			end
			local steps, last, high = 0, nil, nil
			for _, one in counts do
				if one.all > 0 and one.y > 400 then
					high = one
				end
				if last and one.gone < last then
					steps += 1
				end
				last = one.gone
			end
			expect(high.all > 40).toBe(true)
			expect(high.gone).toBe(high.all)
			expect(steps > 3).toBe(true) -- not all at once
			expect(last).toBe(0)
			expect(table.concat(c:Problems(), "; ")).toBe("")
		end)
	end)
end
