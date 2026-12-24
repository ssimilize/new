--[[
	Herd crossing, server: moves the herd by the rule of shared/Kinds/Herd. Everybody's body counts, friends who were set down are a fence.

	open[task].now = { seed, x, z, r, mood, till }      told when it has gone a few studs or feels something else
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Plan = require(Shared.Kinds.Herd)

local Herd = {}

local TOLD = 3 -- studs
local FAR = 420 -- studs from its field: it finds its way back by itself
local told: { [string]: any } = {}

function Herd.Open(_shelf: any, place: any, seed: number): any
	told[place.id] = nil
	return { seed = seed, x = place.x, z = place.z, r = 0, mood = "graze", till = 0 }
end

local function around(shelf: any, now: any): { any }
	local bodies = {}
	for _, player in shelf.Mount:Within(now.x, now.z, 200) do
		local at = shelf.Mount:Where(player)
		table.insert(bodies, { x = at.x, z = at.z, size = shelf.Size(player) })
		for _, row in if shelf.Friends.Out then shelf.Friends:Out(player) else {} do
			if not row.behind then
				table.insert(bodies, { x = row.x, z = row.z, size = shelf.Big:Size(row.key) })
			end
		end
	end
	return bodies
end

function Herd.Tick(shelf: any, place: any, now: any, seconds: number)
	local plan = Plan.make(now.seed, place)
	local was = now.mood
	local left = seconds
	while left > 0 do -- a slow server must not make it jump
		local dt = math.min(left, 0.2)
		Plan.step(plan, now, around(shelf, now), shelf.Now(), dt)
		left -= dt
	end
	if now.mood == "flee" and was ~= "flee" then
		for _, player in shelf.Mount:Within(now.x, now.z, 130) do
			shelf.Slip(player, place.id)
		end
	end
	local last = told[place.id]
	if was ~= now.mood or not last or (last.x - now.x) ^ 2 + (last.z - now.z) ^ 2 > TOLD ^ 2 then
		told[place.id] = { x = now.x, z = now.z }
		shelf.Move(place.id, now.x, now.z)
	end
	if Plan.home(plan, now) then
		local helpers = shelf.Mount:Within(now.x, now.z, 130)
		for _, player in helpers do
			shelf.Ways.Turn(player, "herd", now.x, now.z, plan.size)
		end
		shelf.Solve(place.id, helpers)
	elseif (now.x - place.x) ^ 2 + (now.z - place.z) ^ 2 > FAR ^ 2 then
		shelf.Again(place.id)
	end
end

-- Goes ahead of it as somebody one size bigger, never too far.
function Herd.Hint(shelf: any, place: any, now: any, player: any): any
	local plan = Plan.make(now.seed, place)
	local at = shelf.Mount:Where(player)
	local dx, dz = plan.pen.x - now.x, plan.pen.z - now.z
	local far = math.max(1, math.sqrt(dx * dx + dz * dz))
	local lead = math.min(far + 6, Plan.SEE[plan.size + 1] * 0.7)
	local hint = { x = now.x + dx / far * lead, z = now.z + dz / far * lead, size = plan.size + 1 }
	return if at then hint else nil
end

return Herd
