--[[
	A race through gates that each want a size (shared/Kinds/Race). One runs it alone or beside others; the server sees every gate
	by itself.

	open[task].now = { gates = { { x, z, size, turn } }, day, best = nil | { name, seconds } }       a new course every game day
	session.now.gate = the next one      session.now.rival = { line, stuff, tries }: she runs against it (way "race", shared/Kinds/Rival)
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Config = require(Shared.Config)
local Course = require(Shared.Kinds.Race)
local Rival = require(Shared.Kinds.Rival)
local Rules = require(Shared.Rules)

local Race = {}
Race.WRONG = 5 -- looks (a fifth of a second each) in the wrong body right in a gate: a bump
Race.FAR = 200 -- studs beside the line from the last gate to the next one: she does something else now

function Race.Open(shelf: any, place: any, seed: number): any
	return { gates = Course.make(seed, place), day = Rules.day(shelf.Now()) }
end

function Race.Begin(shelf: any, place: any, _now: any, player: any): any
	shelf.Join(player, place, { gate = 1, rival = shelf.Ways.Of(player, "race") })
	return {}
end

local function away(shelf: any, place: any, now: any, player: any, n: number): boolean
	local last, gate, at = now.gates[n - 1] or place, now.gates[n], shelf.Mount:Where(player)
	if not at then
		return true
	end
	local dx, dz = gate.x - last.x, gate.z - last.z -- two gates may lie more than 400 studs apart
	local share = ((at.x - last.x) * dx + (at.z - last.z) * dz) / math.max(1, dx * dx + dz * dz)
	share = math.clamp(share, 0, 1)
	return not shelf.Mount:Near(player, last.x + dx * share, last.z + dz * share, Race.FAR)
end

function Race.Tick(shelf: any, place: any, now: any)
	local anybody = false
	for player, this in shelf.In(place.id) do
		local gate = now.gates[this.gate]
		local took = shelf.Now() - this.at
		if shelf.Lost(player) then
			shelf.Free(player)
		elseif away(shelf, place, now, player, this.gate) then
			shelf.Free(player)
			shelf.Oops(player, place.id, "away")
		elseif shelf.Size(player) == gate.size and shelf.Mount:Near(player, gate.x, gate.z, Config.GATE) then
			if now.gates[this.gate + 1] then
				this.gate += 1
				shelf.Did(player)
				shelf.ShowMine(player)
				anybody = true
			else
				shelf.Free(player)
				if not now.best or took < now.best.seconds then
					now.best = { name = player.DisplayName, seconds = math.floor(took * 10 + 0.5) / 10 }
					shelf.Show(place.id)
				end
				shelf.Finish(player, place.id)
				if this.rival then
					if took < Rival.time(place, now.gates, this.rival.tries) then
						shelf.Ways.Give(player, "race", 1)
					else
						shelf.Ways.Slip(player, "race")
					end
				end
			end
		else
			anybody = true
			-- a head may be shaken once for a moment; whoever stays in the wrong body has bumped
			local wrong = shelf.Mount:Near(player, gate.x, gate.z, Config.GATE * 0.6)
			this.wrong = if wrong then (this.wrong or 0) + 1 else 0
			if this.wrong == Race.WRONG then
				shelf.Slip(player, place.id)
			end
		end
	end
	if not anybody and now.day ~= Rules.day(shelf.Now()) then
		shelf.Again(place.id)
	end
end

-- Well done: quicker than the first one who ever wanted to race her here.
function Race.Par(_shelf: any, place: any, now: any): number
	return Rival.time(place, now.gates, 0)
end

function Race.Hint(_shelf: any, _place: any, now: any, _player: any, this: any): any
	local gate = this and now.gates[this.gate]
	return gate and { x = gate.x, z = gate.z, size = gate.size }
end

return Race
