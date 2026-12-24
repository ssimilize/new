--[[
	What a running test of labs/play measures, on both sides. Scenes: scenes/<name>.luau, how to use it all: README.md.

		Play.Frames() -> stop() -> { fps, ms, p95, worst, over33 }     every drawn frame from now on
		Play.Memory() -> { total, heap, tags = { [tag] = MB } }         tags from 4 MB, of the whole program; heap = Lua of this side
]]

local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local Play = {}

function Play.Frames()
	local list = {}
	local link = RunService.RenderStepped:Connect(function(dt)
		table.insert(list, dt * 1000)
	end)
	return function()
		link:Disconnect()
		if #list == 0 then
			return { fps = 0 }
		end
		local sum, over = 0, 0
		for _, ms in list do
			sum += ms
			over += if ms > 33.4 then 1 else 0
		end
		table.sort(list)
		return {
			fps = math.floor(#list / sum * 10000 + 0.5) / 10,
			ms = list[math.ceil(#list / 2)],
			p95 = list[math.ceil(#list * 0.95)],
			worst = list[#list],
			over33 = over,
		}
	end
end

function Play.Memory()
	local memory = { total = Stats:GetTotalMemoryUsageMb(), heap = gcinfo() / 1024, tags = {} }
	for _, tag in Enum.DeveloperMemoryTag:GetEnumItems() do
		local fine, mb = pcall(Stats.GetMemoryUsageMbForTag, Stats, tag)
		if fine and mb >= 4 then
			memory.tags[tag.Name] = math.floor(mb + 0.5)
		end
	end
	return memory
end

return Play
