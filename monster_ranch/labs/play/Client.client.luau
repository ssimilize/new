-- One client of a test of labs/play: says when it could move, plays its part of the scene, reports what that cost.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")

local lab = ReplicatedStorage:WaitForChild("PlayLab")
local remote = lab:WaitForChild("PlayReport", 20)
if not remote then
	return -- somebody plays by hand
end
local Play = require(lab.Play)
Play.Hour(workspace:GetAttribute("PlayHour") or 10)
local player = Players.LocalPlayer
local times: any = { script = time() }

local bridge = player:WaitForChild("PlayerScripts"):WaitForChild("QABridge", 60) :: BindableFunction
local function call(command: string, more: any?): any
	local answer = bridge:Invoke(command, more or {})
	if not answer.ok then
		warn("[play] " .. command .. ": " .. tostring(answer.err))
	end
	return answer.result
end
times.kernel = time()
while not player.Character do
	task.wait()
end
times.character = time()
while not ReplicatedFirst:GetAttribute("Ready") do
	task.wait()
end
times.ready = time()
remote:FireServer("ready", string.format("%.1f s", times.ready))
if not workspace:GetAttribute("PlayFilm") then -- every scene but that of minute one begins behind it
	task.wait(0.5)
	call("skip")
end

while not workspace:GetAttribute("PlayScene") do
	task.wait()
end
local seconds = workspace:GetAttribute("PlayFor") :: number
local scene = require(lab.Scenes:WaitForChild(workspace:GetAttribute("PlayScene"))) :: any
local names = {}
for _, one in Players:GetPlayers() do
	table.insert(names, one.Name)
end
table.sort(names)
local index = table.find(names, player.Name) or 1
local stop, received, samples = Play.Frames(), 0, 0
local notes = {}
local worked, why = true, nil
task.spawn(function()
	worked, why = xpcall(scene.client or function() end, debug.traceback, {
		call = call,
		index = index,
		seconds = seconds,
		note = function(name: string, value: any)
			notes[name] = value
		end,
	})
end)
-- Blind seconds: the picture shows nothing (design/wild/CAMERA.md). Four looks a second, from the moment the scene begins.
local blind = { seconds = 0, by = {}, at = {} }
task.spawn(function()
	local began = os.clock()
	while true do
		task.wait(0.25)
		local found = call("blind")
		if found and found[1] then
			local name = tostring(found[2]) .. ": " .. found[1]
			blind.seconds += 0.25
			blind.by[name] = (blind.by[name] or 0) + 0.25
			blind.at[name] = blind.at[name] or string.format("%.1f s", os.clock() - began)
		end
	end
end)
local till = os.clock() + seconds
while os.clock() < till do
	task.wait(1)
	received += Stats.DataReceiveKbps
	samples += 1
end
local costs = call("costs") or {}
for _, row in costs do
	row.perSecond = row.averageMs * (row.hz or 60)
end
table.sort(costs, function(a, b)
	return a.perSecond > b.perSecond
end)
local first = {}
for i = 1, math.min(#costs, 16) do
	first[i] = costs[i]
end
remote:FireServer(
	"report",
	HttpService:JSONEncode({
		index = index,
		times = times,
		frames = stop(),
		memory = Play.Memory(),
		kbps = received / math.max(samples, 1),
		costs = first,
		long = call("long"),
		critters = call("bodies"),
		weights = call("weights"),
		notes = notes,
		blind = blind,
		problems = Play.Problems(),
		err = if worked then nil else why,
	})
)
