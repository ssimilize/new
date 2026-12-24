-- How large a packet of an unreliable remote may be, and how many get lost: 60 of each size, 20 a second, with the frame as buffer.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SIZES = { 400, 800, 896, 912, 950, 990, 1000, 1010, 1100 }
local EACH = 60

return {
	seconds = 40,
	server = function()
		local remote = Instance.new("UnreliableRemoteEvent")
		remote.Name = "PlayWire"
		remote.Parent = ReplicatedStorage
		task.wait(3)
		for i = 1, EACH do
			for _, size in SIZES do
				local data = buffer.create(size)
				buffer.writeu16(data, 0, size)
				buffer.writeu16(data, 2, i)
				-- Noise: what is all zero might be packed smaller on the way.
				for at = 4, size - 1 do
					buffer.writeu8(data, at, math.random(0, 255))
				end
				pcall(remote.FireAllClients, remote, data)
			end
			task.wait(0.05)
		end
	end,
	client = function(stage)
		local remote = ReplicatedStorage:WaitForChild("PlayWire", 20) :: any
		local got, last, late = {}, {}, 0
		remote.OnClientEvent:Connect(function(data)
			local size, i = buffer.readu16(data, 0), buffer.readu16(data, 2)
			got[size] = (got[size] or 0) + 1
			late += if i < (last[size] or 0) then 1 else 0
			last[size] = i
		end)
		task.wait(stage.seconds - 5)
		for _, size in SIZES do
			stage.note(string.format("%d bytes", size), string.format("%d of %d", got[size] or 0, EACH))
		end
		stage.note("out of order", late)
	end,
}
