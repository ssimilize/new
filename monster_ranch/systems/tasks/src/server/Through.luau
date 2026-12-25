--[[
	Through: the mouse holes that lead through (shared/Kinds/Through), the server's half; Kinds/Hole gives such a place to it.

	open[task].now = { seed, lost = { recipe, scale, x, z }, tickled = time }     tickled: since then all rolls stand open for a while
	session now    = { step = hollows she has reached, one after the other, found = true }
	A shut fold is drawn and pushed on her own screen; here counts that she was in every hollow, in their order. Nobody jumps to the end.
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Fit = require(Shared.Fit)
local Hole = require(Shared.Kinds.Hole)
local Plan = require(Shared.Kinds.Through)

local Through = {}

function Through.Open(seed: number): any
	return { seed = seed, lost = Plan.lost(seed), tickled = 0 }
end

-- out(player, done) -> paid: brings her up again, there or here
function Through.Tick(shelf: any, place: any, now: any, under: number, out: (any, boolean) -> boolean?)
	local frame, time, left = Hole.frame(place), shelf.Now(), false
	for player, this in shelf.In(place.id) do
		local at = shelf.Mount:Where(player)
		local size = shelf.Size(player)
		if at and at.y < under / 2 then
			local x, z = Fit.into(frame, at.x, at.z)
			this.step = this.step or 0
			local fold = Plan.FOLDS[this.step + 1]
			if fold and z > fold[2] - 1 and z < fold[2] + 12 then
				this.step += 1
				shelf.Did(player)
			end
			local lost = now.lost
			if not this.found and (x - lost.x) ^ 2 + (z - lost.z) ^ 2 < Plan.NEAR ^ 2 then
				this.found = true
				shelf.Did(player)
				shelf.ShowMine(player)
			end
			if size == 1 and time - now.tickled > Plan.AGAIN then
				now.tickled = time
				shelf.Show(place.id)
			end
			if size > 1 then
				-- as big as a house in there: up again where she came from
				shelf.Oops(player, place.id, "stuck")
				out(player, false)
				left = true
			elseif this.step == #Plan.FOLDS and z > Plan.END then
				if out(player, true) and this.found then -- once a game day, like the stars
					shelf.Treat(player, place.land, 1, place.kind)
				end
				left = true
			end
		end
		if
			shelf.In(place.id)[player]
			and (shelf.Lost(player) or at and at.y > under / 2 and time - this.at > 1)
		then
			out(player, false)
			left = true
		end
	end
	if left and next(shelf.In(place.id)) == nil then
		shelf.Again(place.id)
	end
end

-- In the hollow, until the next one is free.
function Through.Hint(shelf: any, place: any, now: any, _player: any, this: any?): any
	if not this then
		return { x = place.x, z = place.z, size = 0 }
	end
	local step, time = this.step or 0, shelf.Now()
	local tickled = time - now.tickled < Plan.TICKLE - Plan.RUN
	local ahead = if step == #Plan.FOLDS
		then Plan.END + 2
		else Plan.hollow(if tickled or Plan.clear(place.through, step + 1, time) then step + 1 else step)
	local x, z = Fit.out(Hole.frame(place), 0, ahead)
	return { x = x, z = z, size = 0 }
end

return Through
