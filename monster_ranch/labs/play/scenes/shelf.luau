-- What there is to do, really played (lane games): one thumb goes from place to place and does what Tasks:Hint says, with the real client
-- around it: the turnip for two, through under the dog, three homes of mice, the pancake sumo, the herd, the hat, then Plush and Jelly.
-- One client, 280 seconds. PlayPart is the id of the place; the report says for each: solved after so many seconds, or what stood in the way.
-- `PlayOnly` on workspace = "big_turnip,drain" plays only these.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local thumb = require(script.Parent.thumb) :: any

local LIST = {
	"big_turnip",
	"under_the_dog",
	"grass_hole",
	"drain",
	"big_pan",
	"goose_crossing",
	"bonnet_den",
	"posy_root",
	"zip",
	"drop_post",
	"under_candy",
}
local MOST = 40 -- seconds for one
local ASKED =
	{ bridge = true, copy = true, cork = true, hole = true, lookout = true, race = true, seek = true }

local function list(): { any }
	local Rules = require(ReplicatedStorage.Systems.Tasks.Rules) :: any
	local only, byId, out = workspace:GetAttribute("PlayOnly"), {}, {}
	for _, place in Rules.places() do
		byId[place.id] = place
	end
	for _, id in if only then string.split(only, ",") else LIST do
		table.insert(out, byId[id])
	end
	return out
end

return {
	seconds = 290,
	server = function(stage)
		local player = stage.players[1]
		local function system(name: string, method: string, ...: any): any
			local answer = stage.call("system", { system = name, method = method, args = { ... } })
			return answer and answer[1]
		end
		local places = list()
		thumb.start(stage, places[1].x, places[1].z + 40, 0)
		local pal = system(
			"Friends",
			"Join",
			player,
			{ line = "budling", stuff = "ink", way = "giveBack", start = 1 }
		)
		task.wait(4)
		for n, place in places do
			system("Caps", "Wake", player, place.kind)
			system("Mount", "Give", player, "task")
			system("Mount", "Put", player, place.x, 40, place.z + 34, "lab", 0)
			workspace:SetAttribute("PlayTask", n .. " " .. place.id)
			task.wait(2.5)
			local began, set = os.clock(), nil
			while os.clock() - began < MOST do
				local solved = false
				for _, row in system("Tasks", "Open", place.land) or {} do
					solved = solved or row.id == place.id and row.till ~= false
				end
				if solved then
					break
				end
				local hint = system("Tasks", "Hint", player, place.id) or {}
				if hint.set and pal then
					local at = system("Mount", "Where", player)
					local spot = hint.x .. " " .. hint.z
					if set ~= spot and (at.x - hint.x) ^ 2 + (at.z - hint.z) ^ 2 < 25 then
						set = spot
						stage.call(
							"call",
							{ userId = player.UserId, action = "Friends.Set", payload = { id = pal } }
						)
						system("Big", "SetSize", player, system("Friends", "Key", player, pal), hint.size)
					end
					hint.size = 0
				end
				workspace:SetAttribute("PlayHint", HttpService:JSONEncode(hint))
				task.wait(0.15)
			end
			local took = os.clock() - began
			stage.note(
				place.id,
				if took < MOST then string.format("solved after %.0f s", took) else "not solved"
			)
			workspace:SetAttribute("PlayHint", "{}")
			task.wait(4) -- everybody is glad
			stage.call("call", { userId = player.UserId, action = "Tasks.Leave" })
			stage.call("call", { userId = player.UserId, action = "Friends.Whistle", payload = {} })
		end
		workspace:SetAttribute("PlayTask", "end")
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		local player = game:GetService("Players").LocalPlayer
		local doing, id, asked, acted = nil, nil, 0, 0
		while true do
			local now = workspace:GetAttribute("PlayTask")
			if now == "end" then
				break
			elseif now ~= doing then
				doing, id, asked = now, string.match(now or "", "%d+ (.+)"), os.clock() + 1.5
				if id then
					my.step(id)
				end
			end
			local hint = HttpService:JSONDecode(workspace:GetAttribute("PlayHint") or "{}")
			local time, at = os.clock(), my.place()
			local place = id and my.system("Tasks", "View", id)
			if
				place
				and place.place
				and ASKED[place.place.kind]
				and time > asked
				and not my.system("Tasks", "Now")
			then
				asked = time + 3
				my.system("Tasks", "Ask", id)
			end
			if hint.key and my.system("Big", "Size", hint.key) ~= hint.to then
				my.system("Big", "Wish", hint.key, hint.to)
			end
			if hint.size and my.system("Mount", "Size") ~= hint.size then
				my.size(hint.size)
			end
			if hint.what and time > acted then
				acted = time + 0.4
				stage.call(
					"request",
					{ action = "Tasks.Act", payload = { task = id, what = hint.what, n = hint.n } }
				)
			end
			local way = if hint.x then Vector3.new(hint.x - at.X, 0, hint.z - at.Z) else Vector3.zero
			player:Move(
				if way.Magnitude > math.min(hint.near or 1.5, 3) then way.Unit else Vector3.zero,
				false
			)
			RunService.RenderStepped:Wait()
		end
		my.done()
	end,
}
