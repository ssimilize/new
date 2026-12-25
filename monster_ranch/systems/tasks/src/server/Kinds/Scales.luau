--[[
	Honest scales, server. The things are bodies of the ledger ("p"); whoever stands on the right half weighs too, whoever stands on the
	left half weighs against it, and so does a body of glass that somebody has left there under a prism sky.

	open[task].now = { seed, want, right, keys = { key }, bird = false, shy = nil | { line, stuff }, turn = 1 | 2 }
	    shy: somebody sits there for whom one is near that the way "plank" is open to (Ways); as big as plan.big[turn]
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Bodies = require(script.Parent.Parent.Bodies)
local Config = require(Shared.Config)
local Fit = require(Shared.Fit)
local Plan = require(Shared.Kinds.Scales)

local Scales = {}

local held: { [string]: number } = {} -- [task] = seconds it has been level

function Scales.Open(shelf: any, place: any, seed: number): any
	local whom = shelf.Ways and shelf.Ways.Here(place, "plank", Config.LOOK)
	local shy = whom and shelf.Ways.Of(whom, "plank")
	local plan = Plan.make(seed, shy ~= nil)
	local now = { seed = seed, want = plan.want, right = 0, keys = {}, bird = false, turn = 1 } :: any
	now.shy = shy and { line = shy.line, stuff = shy.stuff } or nil
	held[place.id] = 0
	for n, row in plan.things do
		local x, z = Fit.out(place, 6 + n * 9, 0)
		now.keys[n] = shelf.Piece(place, n, function()
			return { natural = row.natural, cap = 2, owner = false, may = true, x = x, z = z }
		end)
	end
	now.right = Plan.weigh({ plan.things[1].natural, plan.things[2].natural, plan.things[3].natural })
	return now
end

function Scales.Close(shelf: any, _place: any, now: any)
	for _, key in now.keys do
		shelf.DropPiece(key)
	end
end

function Scales.Things(now: any): { string }
	return now.keys
end

-- What lies on the left, without those who stand there.
local function load(plan: any, now: any): number
	return if now.shy then Big.cost(plan.big[now.turn]) else plan.want + (if now.bird then 1 else 0)
end

-- Nobody is there any more for whom it sat there.
function Scales.Idle(shelf: any, place: any, now: any)
	if now.shy then
		shelf.Again(place.id)
	end
end

function Scales.Tick(shelf: any, place: any, now: any, seconds: number)
	local plan, sizes = Plan.make(now.seed, now.shy ~= nil), {}
	for n, key in now.keys do
		sizes[n] = shelf.Big:Size(key)
	end
	local right, left = Plan.weigh(sizes), load(plan, now)
	local near = shelf.Mount:Within(place.x, place.z, 90)
	if not now.shy and #near == 0 and shelf.Ways.Here(place, "plank", Config.LOOK) then
		shelf.Again(place.id) -- before she sees it: somebody shy has climbed up
		return
	end
	local function stands(wx: number, wz: number, size: number): boolean
		local x, z = Fit.into(place, wx, wz)
		local on = math.abs(z) < 7 and math.abs(x) > 4 and math.abs(x) < Plan.LONG
		if on and x > 0 then
			right += Big.cost(size)
		elseif on then
			left += Big.cost(size)
		end
		return on
	end
	for _, player in near do
		local at = shelf.Mount:Where(player)
		stands(at.x, at.z, shelf.Size(player))
	end
	local clear = {}
	for _, glass in shelf.Glass(place.x, place.z, 90) do
		if stands(glass.x, glass.z, glass.size) then
			table.insert(clear, { glass = glass })
		end
	end
	if right ~= now.right or left ~= now.want then
		now.right, now.want = right, left
		held[place.id] = 0
		shelf.Show(place.id)
		for _, player in if right > left then near else {} do
			shelf.Slip(player, place.id) -- it has tipped over to the other side
		end
	elseif right == left and right > 0 then
		held[place.id] += seconds
		if held[place.id] >= (if now.shy then Plan.TRUST else Plan.HOLD) then
			held[place.id] = 0
			Bodies.thank(shelf, clear)
			if now.shy and now.turn == 1 then
				now.turn = 2
				shelf.Show(place.id)
				return
			end
			if plan.bird and not now.bird then
				now.bird = true
				shelf.Show(place.id)
			else
				shelf.Solve(place.id, near)
				for _, player in if now.shy then near else {} do
					shelf.Ways.Give(player, "plank", 1)
				end
			end
		end
	end
end

-- The sum with the fewest slides.
function Scales.Hint(shelf: any, place: any, now: any, _player: any): any
	local plan = Plan.make(now.seed, now.shy ~= nil)
	local want, best, fewest = load(plan, now), nil :: any, 9
	for a = 0, 2 do
		for b = 0, 2 do
			for c = 0, 2 do
				local sizes, slides = { a, b, c }, 0
				for n, key in now.keys do
					slides += if shelf.Big:Size(key) ~= sizes[n] then 1 else 0
				end
				if Plan.weigh(sizes) == want and slides < fewest then
					best, fewest = sizes, slides
				end
			end
		end
	end
	local x, z = Fit.out(place, 0, 24)
	local hint = { x = x, z = z } :: any
	-- first what gives lights back
	for pass = 1, 2 do
		for n, key in now.keys do
			local size = shelf.Big:Size(key)
			if not hint.key and size ~= best[n] and (pass == 2 or size > best[n]) then
				hint.key, hint.to = key, best[n]
			end
		end
	end
	return hint
end

return Scales
