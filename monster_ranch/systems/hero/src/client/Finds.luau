--[[
	Finds: her eyes are quicker than the player's. A wild one that peeps out, waves, hides its face or looks up at the sky: she sees it
	first, and whoever looks at her finds it too. One in a look of a great weather she points at. Never the same one twice in a while,
	never what is behind her, and never in a fight.

		Finds.start(ctx, system) -> step()      twice a second
]]

local Finds = {}

local REACH = 55 -- studs, from the back of a kitten
local HIGH = 1.4 -- times the height of her monster: so much further from up there
local AGAIN = 50 -- seconds until the same one is worth it again
local REST = 7 -- seconds between two of them
local POINTS = 120 -- seconds between two at which she points
local AHEAD = 0.15 -- cosine: a little to the side still counts
local TALL = 0.72 -- of its height: its face

-- What a wild one does (Herd.ACTS), and how much it is worth. A bow has its own cue.
local WORTH: { [string]: number } = {
	peek = 1,
	shy = 1,
	wave = 1,
	wow = 0.9,
	beg = 0.9,
	awe = 0.8,
	scared = 0.8,
	tumble = 0.8,
	trick1 = 0.7,
	trick2 = 0.7,
	trick3 = 0.7,
	tilt = 0.6,
	boop = 0.6,
	sneeze = 0.6,
	dance = 0.5,
}
local COAT = 1.2 -- one in a look of a great weather, whatever it does

function Finds.start(ctx: any, system: any): () -> ()
	local seen: { [string]: number } = {}
	local rest, points = 0, 0

	local function best(place: CFrame, reach: number, now: number): any
		local found, most = nil, 0
		for _, row in ctx:Get("Wild"):Near(place.Position, reach) do
			local worth = math.max(WORTH[row.act] or 0, if row.coat then COAT else 0)
			if worth == 0 or row.act == "held" or (seen[row.key] or -AGAIN) + AGAIN > now then
				continue
			end
			local way = (Vector3.new(row.x, row.y, row.z) - place.Position) * Vector3.new(1, 0, 1)
			local far = way.Magnitude
			if far > 1 and way.Unit:Dot(place.LookVector) < AHEAD then
				continue
			end
			worth *= 1.3 - far / reach
			if worth > most then
				found, most = row, worth
			end
		end
		return found
	end

	return function()
		local now = os.clock()
		local Wild, Mount, mine = ctx:Get("Wild"), ctx:Get("Mount"), system:Of()
		if now < rest or not Wild or not Wild.Near or not mine or not mine.Hero:Ready() then
			return
		elseif Mount and Mount.Busy and Mount:Busy() or mine:Shows() or mine.Mind.watch then
			return
		end
		local critter = Mount and Mount.Body and Mount:Body()
		local row = best(mine.Hero:Feet(), REACH + HIGH * (critter and critter.height or 0), now)
		if not row then
			return
		end
		for key, at in seen do
			if at + AGAIN < now then
				seen[key] = nil
			end
		end
		seen[row.key], rest = now, now + REST
		mine.Mind:Notice(function()
			local at = Wild:At(row.key)
			return at and at.Position + Vector3.new(0, (row.studs or 2) * TALL, 0)
		end, 2.4, 0.6)
		if row.coat and now > points then
			points = now + POINTS
			mine.Mind:React("there")
		end
	end
end

return Finds
