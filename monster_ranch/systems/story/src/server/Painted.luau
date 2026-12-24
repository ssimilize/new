--[[
	Painted: what Baron Most did in the Painted Forest, put right by one player (design/wild/lands/painted.md 6). He took the Big out of the
	fox's brush; autumn is still a pencil drawing, and the lion sleeps in it. She paints him herself: wet from the orange pan, each part
	with a line as wide as it wants. The mane as a house, six whiskers as a horse, two eyes as a kitten. (The page says paws and tail; in
	the land there is only his head.) Then he wakes up, sneezes, and eight lights are carried to the brush.

		The story of the land: done.mane, .line1 to .line6, .eye1, .eye2; 1 = he is painted and has sneezed; 2 = the brush is whole.
		Paint dries: after Config.PAINTED.WET seconds she has to go to the pan once more. What is done stays done.

		local painted = Painted.new(shelf)          shelf = { ctx, Story, Big, Mount, Purse }
		painted:Do(player, id) -> boolean           eye1, eye2, snuff (takes the lights), brush (pours them)
		painted:Step(player, now)                   twice a second: the way she has come since is what she has painted
	Event Paint { wet = seconds, down = { [cell of the mane] = true } }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Rules = require(ReplicatedStorage.Systems.Story.Rules)

local LAND = "painted"
local SNUFF, BRUSH = "s_snuff", "s_brush"
local C = Config.PAINTED
local JUMP = 130 -- studs in half a second: more than that is no ride

local Painted = {}
Painted.__index = Painted

function Painted.new(shelf: any): any
	local self = setmetatable({ shelf = shelf, players = {} }, Painted) :: any
	local function may(player: any): boolean
		return shelf.Story:Land(player, LAND).step == 1
	end
	shelf.Purse:Add(SNUFF, { x = C.CHIN.x, z = C.CHIN.z, natural = 3, may = may })
	shelf.Purse:Add(BRUSH, { x = C.BRUSH.x, z = C.BRUSH.z, natural = 0, may = may })
	shelf.ctx.Bus:Subscribe("Big.Sized", function(player, what)
		if player and what.key == BRUSH and what.size == 3 and may(player) then
			shelf.Story:Turn(player, LAND, 2)
			shelf.Purse:Keep(player, SNUFF, BRUSH)
		end
	end)
	return self
end

function Painted:_size(player: any): number
	local key = self.shelf.Mount:Lead(player)
	return if key then self.shelf.Big:Size(key) else 0
end

function Painted:_tell(player: any, row: any, now: number)
	local down = {}
	for cell in row.mane do
		down[tostring(cell)] = true
	end
	self.shelf.ctx.Net:Fire(player, "Paint", { wet = math.max(0, row.wet - now), down = down })
end

-- What wants to be painted next: the mane, then the whiskers, then the eyes.
function Painted:_part(done: { [string]: boolean }): string
	if not done.mane then
		return "mane"
	end
	for n in C.LINES do
		if not done["line" .. n] then
			return "lines"
		end
	end
	return "eyes"
end

function Painted:Do(player: any, id: string): boolean
	local shelf = self.shelf
	local Story, Mount = shelf.Story, shelf.Mount
	local land, row = Story:Land(player, LAND), self.players[player]
	local eye = C.EYES[id]
	if eye then
		if
			land.step > 0
			or land.done[id]
			or self:_part(land.done) ~= "eyes"
			or not row
			or row.wet <= shelf.ctx:Exact()
			or self:_size(player) ~= 0
			or not Mount:Near(player, eye.x, eye.z, eye.r)
		then
			return false
		end
		Story:Turn(player, LAND, 0, id)
		local done = Story:Land(player, LAND).done
		if done.eye1 and done.eye2 then
			Story:Turn(player, LAND, 1)
		end
		return true
	elseif id == "snuff" then
		return land.step == 1
			and Mount:Near(player, C.CHIN.x, C.CHIN.z, C.CHIN.r)
			and shelf.Big:SetSize(player, SNUFF, 0, true) == true
	elseif id == "brush" then
		return land.step == 1
			and Mount:Near(player, C.BRUSH.x, C.BRUSH.z, C.BRUSH.r)
			and shelf.Purse:Pour(player, BRUSH)
	end
	return false
end

function Painted:_paints(player: any, row: any, from: any, to: any): boolean
	local Story, size = self.shelf.Story, self:_size(player)
	local done = Story:Land(player, LAND).done
	local part = self:_part(done)
	if part == "mane" and size == 2 then
		local new = Rules.sweep(C.RING, from, to, row.mane)
		local count = 0
		for _ in row.mane do
			count += 1
		end
		if count >= C.RING.enough then
			row.mane = {}
			Story:Turn(player, LAND, 0, "mane")
		end
		return new
	elseif part == "lines" and size == 1 then
		for n, line in C.LINES do
			if not done["line" .. n] then
				-- In at one end, out at the other, whichever way she comes.
				for side, at in line do
					if Rules.passes(from, to, at, C.REACH) then
						row.ends[n .. " " .. side] = row.now
					end
				end
				local a, b = row.ends[n .. " 1"], row.ends[n .. " 2"]
				if a and b and math.abs(a - b) <= C.QUICK then
					Story:Turn(player, LAND, 0, "line" .. n)
				end
			end
		end
	end
	return false
end

function Painted:Step(player: any, now: number)
	local shelf = self.shelf
	local at = shelf.Mount:Where(player)
	if
		not at
		or at.land ~= LAND
		or not shelf.Story:Did(player, "mama")
		or shelf.Story:Land(player, LAND).step > 0
	then
		self.players[player] = nil
		return
	end
	local row = self.players[player]
	if not row then
		row = { wet = 0, mane = {}, ends = {} }
		self.players[player] = row
	end
	row.now = now
	local from, was = row.at, row.wet > now
	row.at = { x = at.x, z = at.z }
	local changed = false
	if (at.x - C.PAN.x) ^ 2 + (at.z - C.PAN.z) ^ 2 <= C.PAN.r ^ 2 then
		changed = row.wet < now + C.WET - 5
		row.wet = now + C.WET
	end
	if was and from and (at.x - from.x) ^ 2 + (at.z - from.z) ^ 2 <= JUMP ^ 2 then
		changed = self:_paints(player, row, from, row.at) or changed
	end
	if changed then
		self:_tell(player, row, now)
	end
end

function Painted:Gone(player: any)
	self.players[player] = nil
end

return Painted
