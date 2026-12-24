--[[
	What a running test of labs/play measures, on both sides. Scenes: scenes/<name>.luau, how to use it all: README.md.

		Play.Frames() -> stop() -> { fps, ms, p95, worst, over33 }     every drawn frame from now on
		Play.Memory() -> { total, heap, tags = { [tag] = MB } }         tags from 4 MB, of the whole program; heap = Lua of this side
		Play.Hour(10)                                                   the day of the game begins at this hour
		Play.Problems() -> { "3 x warning" }                            every warning and error of this side once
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

-- The day begins at this hour for everybody, however late the clock of the game is; from then on it runs as always.
function Play.Hour(hour: number)
	local systems = game:GetService("ReplicatedStorage"):FindFirstChild("Systems")
	local land = systems and systems:FindFirstChild("Land")
	local found = land and land:FindFirstChild("Ground")
	if not found then
		return -- the old game
	end
	local Ground = (require :: any)(found)
	local real, shift = Ground.Hour, nil
	function Ground.Hour(now: number): number
		shift = shift or hour - real(now)
		return (real(now) + shift) % 24
	end
end

-- What went wrong on this side: each warning and error once, with how often it came.
function Play.Problems(): { string }
	local count, order = {}, {}
	for _, line in game:GetService("LogService"):GetLogHistory() do
		local kind = line.messageType
		if kind == Enum.MessageType.MessageWarning or kind == Enum.MessageType.MessageError then
			local text = string.sub(line.message, 1, 300)
			if not count[text] then
				count[text] = 0
				table.insert(order, text)
			end
			count[text] += 1
		end
	end
	local out = {}
	for i = 1, math.min(#order, 25) do
		out[i] = count[order[i]] .. " x " .. order[i]
	end
	return out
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
