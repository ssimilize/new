-- A phone in a land whose story has ended, and the rope that hangs there: Stays(t)(row, also) -> me { phone, c, things, go, at, swings }.
return function(t)
	local expect = t.expect
	local Phone = require("./Phone")
	local RobloxMock = require("../../../scripts/runtime/RobloxMock")
	local FRAME = 1 / 30

	return function(row: any, also: any): any
		local phone = Phone.start(t, { x = row.x, z = row.z + 6, also = also })
		local c = phone.c
		local me = { phone = phone, c = c }
		function me.things(name: string): number
			local n = 0
			for _, thing in c.globals.workspace.Story:GetDescendants() do
				n += if thing.Name == name and thing.Parent:IsA("Folder") then 1 else 0
			end
			return n
		end
		function me.go(x: number, z: number)
			phone:Go(x, z)
			c:Advance(1, FRAME)
		end
		function me.at(): any
			return phone.mount:Place().Position
		end
		-- On the rope, pumping with it, and off with jump at the way up.
		function me.swings()
			me.go(row.x, row.z)
			if phone.mount:Size() ~= 1 then
				phone:Be(1)
				c:Advance(1.5, FRAME)
			end
			local character = phone.p.Character or c.globals.game:GetService("Players").LocalPlayer.Character
			local human = character:FindFirstChildOfClass("Humanoid")
			phone:Tap()
			c:Advance(1, FRAME)
			local low = me.at().Y
			local high = low
			local last = me.at()
			for _ = 1, 9 / FRAME do
				local at = me.at()
				local way = at - last
				last = at
				local flat = t.Roblox.Vector3.new(way.X, 0, way.Z)
				RobloxMock.rawSet(
					human,
					"MoveDirection",
					if flat.Magnitude > 0.05 then flat.Unit else t.Roblox.Vector3.new(1, 0, 0)
				)
				c:Advance(FRAME, FRAME)
				high = math.max(high, me.at().Y)
			end
			RobloxMock.rawSet(human, "MoveDirection", t.Roblox.Vector3.zero)
			expect(high > low + 22).toBe(true) -- she swings, and nobody has put her back
			local up = phone:Until(6, function()
				local before = last
				last = me.at()
				return last.Y > before.Y + 0.6
			end)
			expect(up).toBeTruthy()
			local off = me.at()
			RobloxMock.fire(c.world.game:GetService("UserInputService"), "JumpRequest")
			c:Advance(2.5, FRAME)
			local far = me.at() - off
			expect(math.sqrt(far.X ^ 2 + far.Z ^ 2) > 30).toBe(true) -- she flew
			expect(c:Problems()).toEqual({})
		end
		return me
	end
end
