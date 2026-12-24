-- The server of a test of labs/play: tells the clients which scene, waits for their reports, ends the test with everything in one table.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local StudioTestService = game:GetService("StudioTestService")

local fine, args = pcall(function()
	return StudioTestService:GetTestArgs()
end)
if not fine or type(args) ~= "table" or not args.play then
	return -- somebody plays by hand
end
local lab = ReplicatedStorage:WaitForChild("PlayLab")
local Play = require(lab.Play)
local scene = require(lab.Scenes:WaitForChild(args.play)) :: any
workspace:SetAttribute("PlayHour", args.hour or scene.hour or 10) -- a film is at ten in the morning
workspace:SetAttribute("PlayFilm", scene.film == true)
workspace:SetAttribute("Quality", args.quality or scene.quality or 3) -- a film shows what a good PC shows, however slow this one is today
workspace:SetAttribute("QualityStays", true)
Play.Hour(workspace:GetAttribute("PlayHour"))

local bridge = ServerStorage:WaitForChild("QABridge") :: BindableFunction
local function call(command: string, more: any?): any
	local answer = bridge:Invoke(command, more or {})
	if not answer.ok then
		error("[play] " .. command .. ": " .. tostring(answer.err), 2)
	end
	return answer.result
end

local reports, ready = {}, {}
local remote = Instance.new("RemoteEvent")
remote.Name = "PlayReport"
remote.OnServerEvent:Connect(function(player, kind, text)
	if kind == "ready" then
		ready[player.Name] = text
	elseif kind == "report" then
		reports[player.Name] = HttpService:JSONDecode(text)
	end
end)
remote.Parent = lab

local clients, seconds = args.clients or 1, args.seconds or scene.seconds or 30
local function count(list): number
	local n = 0
	for _ in list do
		n += 1
	end
	return n
end
local function wait(limit: number, done: () -> boolean): boolean
	local till = os.clock() + limit
	while os.clock() < till and not done() do
		task.wait(0.1)
	end
	return done()
end

local all = wait(args.patience or 120, function()
	return count(ready) >= clients
end)
call("traffic", { start = true })
if scene.server then
	task.spawn(scene.server, { call = call, players = Players:GetPlayers(), seconds = seconds })
end
workspace:SetAttribute("PlayFor", seconds)
workspace:SetAttribute("PlayScene", args.play) -- go
wait(seconds + 20, function()
	return count(reports) >= clients
end)
local result = {
	scene = args.play,
	seconds = seconds,
	everybody = all and count(reports) >= clients,
	joined = ready,
	clients = reports,
	server = { traffic = call("traffic"), memory = Play.Memory(), problems = Play.Problems() },
}
StudioTestService:EndTest(HttpService:JSONEncode(result))
