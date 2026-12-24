-- A phone at Whale Bay: Shore(t)(told) -> me { phone, c, go, count, whale, at }; told = the sea is back.
return function(t)
	local Phone = require("./Phone")
	local C = t.Shared("Story", "Config").JELLY
	local Belly = t.Shared("Story", "Belly")
	local V = t.Roblox.Vector3.new
	local FRAME = 1 / 30

	return function(told: boolean): any
		local phone = Phone.start(t, { also = { "jelly" } })
		if told then
			phone.h:System("Story"):Turn(phone.p, "jelly", 1)
			phone.c:Advance(6, FRAME) -- the sea comes back
		end
		local c = phone.c
		local me = { phone = phone, c = c, jelly = c.kernel:Get("Jelly") }
		function me.go(x: number, z: number)
			phone:Go(x, z)
			c:Advance(1.2, FRAME)
		end
		function me.count(...: string): string
			local shelf = c.globals.workspace:FindFirstChild("Story"):FindFirstChild("Bay")
			local out = {}
			for i, name in { ... } do
				out[i] = 0
				for _, thing in shelf:GetChildren() do
					out[i] += if thing.Name == "jelly/" .. name then 1 else 0
				end
			end
			return table.concat(out, " ")
		end
		function me.whale(): any
			return Belly.at(c.kernel:Now(), V(C.BAY.x, 0, C.BAY.z))
		end
		function me.at(): any
			return phone.mount:Place().Position
		end
		return me
	end
end
