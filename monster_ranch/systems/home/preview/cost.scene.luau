-- What a house costs our own code while it grows, frame by frame, by part of the game. Prints, no pictures to look at.
-- python tools/shot.py home/cost --strip 1
return function(s)
	local Set = require("./Set")
	local slot
	local set = Set.new(s, {}, function(h, p)
		slot = h:System("Home"):Add(p, "toon/cottage", 0, 0, 0)
	end, 10)
	local h, p = set.h, set.p
	local Big = h:System("Big")
	local Rules = require(game:GetService("ReplicatedStorage").Systems.Home.Rules)
	for _, reason in { "friend", "toon", "jelly", "clay", "plush", "foil" } do
		Big:Grant(p, reason)
	end
	set.real:Size(1)
	set:Go(0, 34)
	s:Step(2, 1 / 8)
	set:Settle()
	local spent, wrapped = {}, {}
	local function wrap(name: string, of: any, method: string)
		local old = of[method]
		wrapped[name] = true
		of[method] = function(...)
			local began = os.clock()
			local answer = table.pack(old(...))
			spent[name] = (spent[name] or 0) + os.clock() - began
			return table.unpack(answer, 1, answer.n)
		end
	end
	local yard = set.home:Yard()
	wrap("yard", yard, "Step")
	for name, extra in yard.extras do
		if extra.Step then
			wrap("  " .. name, extra, "Step")
		end
	end
	local systems = game:GetService("Players").LocalPlayer.PlayerScripts:FindFirstChild("Systems")
	local land = systems and systems:FindFirstChild("Land")
	for _, module in if land then land:GetChildren() else {} do
		local ok, class = pcall(require, module)
		if ok and type(class) == "table" and type(class.Step) == "function" then
			wrap("land " .. module.Name, class, "Step")
		end
	end
	local key = Rules.key(p.UserId, slot)
	for size = 0, 3 do
		if size > 0 then
			print("set", size, Big:SetSize(p, key, size))
			h:Advance(0.3)
		end
		table.clear(spent)
		local list = {}
		for _ = 1, 24 do
			local began = os.clock()
			s:Step(1 / 15, 1 / 15)
			table.insert(list, (os.clock() - began) * 1000)
		end
		table.sort(list)
		print(string.format("size %d: median %.1f ms, worst %.1f ms", size, list[12], list[24]))
		local rows = {}
		for name, seconds in spent do
			table.insert(rows, { name = name, ms = seconds / 24 * 1000 })
		end
		table.sort(rows, function(a, b)
			return a.ms > b.ms
		end)
		for index = 1, math.min(9, #rows) do
			print(string.format("   %-18s %.2f ms", rows[index].name, rows[index].ms))
		end
	end
	set:Shot("a hill")
end
