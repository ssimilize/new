-- The shelves (packages/Shelf) in the real engine: what only Studio can say. Built with `python labs/play/play.py --shelves`; without that word a
-- place has none, and the report says so. One client, 60 seconds; run it a second time without, to compare `joining`.
--   shelved       folders with something on a shelf                    0: this place was built without
--   joining       MB of the phone's scripts and in all, 15 s after the start, nothing of a shelf wanted yet
--   first         seconds until one hat is there and required (one round trip and what it needs)
--   again         the same hat once more: 0
--   sky, line     one painter of the sky; all of one monster (Critters.Here)
--   crowd         seconds until 200 pieces of the wardrobe are there, asked for at once
--   unrequired    MB those 200 cost lying there; required: MB more once they have been read
--   place         a module that was sent stands in its old folder and the PlayerGui is empty again
--   gone          names the server took and could not find, or that did not come
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")

local function memory(): any
	local out = { all = Stats:GetTotalMemoryUsageMb() }
	for _, tag in { "LuaHeap", "Script", "Instances", "Signals" } do
		local ok, mb = pcall(function()
			return Stats:GetMemoryUsageMbForTag((Enum.DeveloperMemoryTag :: any)[tag])
		end)
		out[tag] = if ok then math.round(mb * 100) / 100 else nil
	end
	out.all = math.round(out.all * 10) / 10
	return out
end

local function took(fn: () -> any): (number, any)
	local began = os.clock()
	local got = fn()
	return math.round((os.clock() - began) * 1000) / 1000, got
end

return {
	seconds = 60,
	client = function(stage)
		local Shelf = require(ReplicatedStorage.Packages.Shelf) :: any
		local player = game:GetService("Players").LocalPlayer
		local scripts: any = player:WaitForChild("PlayerScripts")
		task.wait(15)
		local folders, waiting = 0, {}
		for _, root in { ReplicatedStorage, scripts } :: { any } do
			for _, folder in root:GetDescendants() do
				if folder:GetAttribute(Shelf.MARK) then
					folders += 1
					if string.find(folder:GetFullName(), "%.Wear%.") then
						for _, name in Shelf.names(folder) do
							if not folder:FindFirstChild(name) then
								table.insert(waiting, { folder, name })
							end
						end
					end
				end
			end
		end
		stage.note("shelved", folders)
		stage.note("joining", memory())
		if #waiting < 2 then
			return
		end
		local one = table.remove(waiting) :: any
		local first, module = took(function()
			return Shelf.load(one[1], one[2])
		end)
		stage.note("first", { seconds = first, came = module ~= nil, name = one[1].Name .. "/" .. one[2] })
		stage.note("again", (took(function()
			return Shelf.load(one[1], one[2])
		end)))
		stage.note("sky", (took(function()
			return Shelf.need(scripts.Core.Stage.Sky.Painters, "academy")
		end)))
		local Here = require(scripts.Core.Critters.Here) :: any
		stage.note("line", (took(function()
			local till = os.clock() + 12
			while not Here.of("yetikit") and os.clock() < till do
				task.wait()
			end
		end)))
		local before = memory()
		local count = math.min(200, #waiting)
		local seconds = took(function()
			for i = 1, count do
				Shelf.soon(waiting[i][1], { waiting[i][2] })
			end
			for i = 1, count do
				Shelf.need(waiting[i][1], waiting[i][2])
			end
		end)
		stage.note("crowd", { modules = count, seconds = seconds })
		task.wait(2)
		stage.note("unrequired", { before = before, after = memory() })
		local broken = {}
		for i = 1, count do
			local file = waiting[i][1]:FindFirstChild(waiting[i][2])
			local ok, problem = pcall(require, file)
			if not ok then
				table.insert(broken, waiting[i][2] .. ": " .. tostring(problem))
			end
			if i % 10 == 0 then
				task.wait()
			end
		end
		task.wait(1)
		stage.note("required", memory())
		local box: any = player.PlayerGui:FindFirstChild("Shelf")
		stage.note("place", {
			back = one[1]:FindFirstChild(one[2]) ~= nil,
			left = if box then #box:GetChildren() else -1,
		})
		stage.note("gone", broken)
	end,
}
