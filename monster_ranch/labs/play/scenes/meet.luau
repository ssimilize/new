-- A wild one, from the first look to its first step towards her (wish of the lead for the first gate): on the lawn where every story begins three
-- Mochibuns graze. She stands still as a kitten; the big one lifts its head, thinks about it, comes, and bows. Its acts are told by the server
-- one after the other (Wild:Tell), so that the film is the same every time. One client; film from PlayRide1 on, the first look is PlayStep 1.
local thumb = require(script.Parent.thumb) :: any

local X, Z = 0, 60

return {
	seconds = 60,
	server = function(stage)
		thumb.start(stage, X, Z, 0)
		local function wild(method: string, ...: any): any
			local answer = stage.call("system", { system = "Wild", method = method, args = { ... } })
			return answer and answer[1]
		end
		local keys = {}
		for index, one in { { 1, 5, -20 }, { 0, -8, -24 }, { 0, 13, -26 } } do
			keys[index] = wild(
				"Spawn",
				{
					line = "mochibun",
					stuff = "ink",
					size = one[1],
					x = X + one[2],
					z = Z + one[3],
					life = 300,
				}
			)
			if keys[index] then
				wild("Tell", keys[index], "graze", 60)
			end
		end
		local seen = false
		script.Parent.Parent:WaitForChild("PlayReport").OnServerEvent:Connect(function(_, kind)
			seen = seen or kind == "meet"
		end)
		while not seen do
			task.wait(0.1)
		end
		local big = keys[1]
		for _, step in
			{
				{ "look", 2.2 },
				{ "tilt", 2.4 },
				{ "look", 1, X + 3, Z - 13 },
				{ "peek", 1.5 },
				{ "bow", 12, X + 1.5, Z - 7 },
			}
		do
			wild("Tell", big, step[1], step[2], step[3], step[4])
			task.wait(step[2] + (if step[3] then 1.6 else 0))
		end
	end,
	client = function(stage)
		if stage.index ~= 1 then
			return
		end
		local my = thumb.new(stage)
		my.size(0)
		my.stop(7) -- until the camera of the bus runs
		my.step("they graze")
		my.stop(2)
		script.Parent.Parent.PlayReport:FireServer("meet")
		my.step("it has seen her")
		my.stop(5)
		my.step("it comes")
		my.stop(11)
		my.step("over")
		my.stop(10) -- a film that is still running is lost when the play ends
		my.done()
	end,
}
