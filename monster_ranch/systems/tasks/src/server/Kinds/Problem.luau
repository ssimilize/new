--[[
	Something is in the wrong size (rows PROBLEMS in shared/Config, rules in shared/Rules): it looks at what stands there and says
	when it is right. Nobody begins it. Any body counts, so there is always more than one answer.

	open[task].now = { shares = { 0..1 } }     how far each of its points is: what the thing itself shows
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Config = require(Shared.Config)
local Rules = require(Shared.Rules)

local Problem = {}
local held: { [string]: number } = {} -- [task] = seconds for which it has been right

function Problem.Open(_shelf: any, place: any, _seed: number): any
	held[place.id] = nil
	local shares = {}
	for index in Config.PROBLEMS[place.problem].points do
		shares[index] = 0
	end
	return { shares = shares }
end

local function around(shelf: any, place: any): ({ any }, { any })
	local Big, Mount, Friends = shelf.Big, shelf.Mount, shelf.Friends
	local bodies, here = {}, Mount:Within(place.x, place.z, Config.PAYS)
	local function add(key: string, x: number, z: number, wild: boolean?)
		table.insert(
			bodies,
			{ key = key, x = x - place.x, z = z - place.z, size = Big:Size(key), wild = wild }
		)
	end
	for _, player in here do
		local at, key = Mount:Where(player), Mount:Lead(player)
		if at and key then
			add(key, at.x, at.z)
		end
		for _, row in if Friends.Out then Friends:Out(player) else {} do
			add(row.key, row.x, row.z)
		end
	end
	-- A thing of the land counts as soon as somebody has made it another size: what always stood there has not helped.
	for _, thing in shelf.Land:Things(place.x, place.z, Config.NEAR + 20) do
		if Big:Size(thing.key) ~= thing.natural then
			add(thing.key, thing.x, thing.z)
		end
	end
	for _, row in if shelf.Wild then shelf.Wild:Near(place.x, place.z, Config.NEAR + 20) else {} do
		add(row.key, row.x, row.z, true)
	end
	return bodies, here
end

function Problem.Tick(shelf: any, place: any, now: any, seconds: number)
	local bodies, here = around(shelf, place)
	local problem = Config.PROBLEMS[place.problem]
	local right, shares = Rules.state(problem, bodies, shelf.Casts(place))
	for index, share in shares do
		if now.shares[index] ~= share then
			now.shares = shares
			shelf.Show(place.id)
			break
		end
	end
	if not right then
		held[place.id] = nil
		return
	end
	held[place.id] = (held[place.id] or 0) + seconds
	if held[place.id] >= problem.hold then
		held[place.id] = nil
		shelf.Solve(place.id, here)
	end
end

function Problem.Hint(_shelf: any, place: any, _now: any, _player: any): any
	local problem = Config.PROBLEMS[place.problem]
	local point = problem.points[1]
	return { x = place.x + point.x, z = place.z + point.z, size = point.size or point.least or point.most }
end

return Problem
