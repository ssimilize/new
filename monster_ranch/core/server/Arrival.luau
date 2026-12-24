--[[
	Arrival: in the open world nobody gets a character before there is ground under her. The place has CharacterAutoLoads off
	(scripts/lib/layout); a character comes when the player's save is here and systems/land says that the ground around the start
	carries, at the place where systems/mount has her, and again after she has fallen out of the world.

		Arrival.Start(kernel)       once, before kernel:Start (boot/server)

	Without these two systems, or when the land takes longer than PATIENCE, she comes to the middle of the world anyway.
]]

local Arrival = {}

local PATIENCE = 15 -- seconds
local AGAIN = 1 -- seconds after a fall

function Arrival.Start(kernel: any)
	local function carried(): boolean
		local land = kernel:_systemApi("Land")
		return not land or not land.Ready or land:Ready()
	end

	local function place(player: any): CFrame
		local mount, land = kernel:_systemApi("Mount"), kernel:_systemApi("Land")
		local at = mount and mount.Where and mount:Where(player)
		if at then
			return CFrame.new(at.x, at.y, at.z) * CFrame.Angles(0, at.r or 0, 0)
		end
		return CFrame.new(0, if land and land.Height then land:Height(0, 0) else 0, 0)
	end

	local function arrive(player: any)
		for _ = 1, PATIENCE * 10 do
			if carried() then
				break
			end
			kernel.Adapters.Wait(0.1)
		end
		if kernel:IsReady(player) then
			kernel.Adapters.Players.Arrive(player, place(player), function()
				kernel.Adapters.Wait(AGAIN)
				if kernel:IsReady(player) then
					arrive(player)
				end
			end)
		end
	end

	kernel.Bus:Subscribe("Kernel.PlayerReady", function(player)
		kernel.Adapters.Spawn(arrive, player)
	end)
end

return Arrival
