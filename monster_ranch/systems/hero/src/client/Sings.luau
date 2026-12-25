--[[
	Sings: on the stage of the missing note (systems/chords) three sit down on three cushions, and everybody sings as high as his monster
	is small. Whoever sits on one sings along with it, on every screen: high up on her toes for a kitten, a hand on her heart for a horse,
	deep from the belly for a house and a hill.
	Warms: whoever stands before the fire of a camp (systems/folk) for a moment holds her hands to it.
	Totters: whose monster holds a size it has not lived for (Big.Dizzy) balances on it with her arms out until it is over, and breathes out.
	Nobody has to ask for any of them (Stays).

		Sings.start(ctx, system) -> step(dt)
]]

local Stays = require(script.Parent.Stays)

local Sings = {}

local EVERY = 0.2 -- seconds
local HEIGHT = { 3, 2, 1, 1 } -- by the size of the monster + 1: which of the three songs (packages/Wear/Life)
local NEAR, FAR = 3.5, 11 -- studs from the middle of a fire
local FACES = 0.5 -- cosine: she looks at it
local AFTER = 2.5 -- seconds she has stood there
local FLAT = Vector3.new(1, 0, 1)

function Sings.start(ctx: any, system: any): (number) -> ()
	local sings, warms = Stays.new(system, "sing"), Stays.new(system, "warm")
	local totters, faint = Stays.new(system, "totter"), {} :: { [number]: boolean }
	ctx.Cue:Subscribe("Big.Dizzy", function(key: string, left: number | false)
		local user = tonumber(string.match(key, "^m_(%d+)_"))
		if not user then
			return
		end
		local was = faint[user]
		faint[user] = if left then true else nil
		local walker = was and not left and system:Of(user)
		if walker and walker:Riding() then
			walker.Mind:React("phew")
		end
	end)
	local function sways(): { [number]: any }
		local now = {}
		for user in faint do
			local walker = system:Of(user)
			if walker and walker:Riding() then
				now[user] = {}
			end
		end
		return now
	end
	local stood: { [number]: number } = {}
	local wait = 0

	local function songs(): { [number]: any }
		local now = {}
		for _, row in ctx.Store:Get("global.Chords.notes") or {} do
			if row.phase ~= "sits" and row.phase ~= "comes" then
				for n = 1, 3 do
					local hand = row.on[n]
					if hand and hand.user then
						now[hand.user] = { n = HEIGHT[hand.size + 1] or 2 }
					end
				end
			end
		end
		return now
	end

	local function before(place: CFrame): boolean
		for _, camp in ctx.Store:Get("global.Folk.camps") or {} do
			local way = (Vector3.new(camp.x, 0, camp.z) - place.Position) * FLAT
			local far = way.Magnitude
			if far > NEAR and far < FAR and way.Unit:Dot(place.LookVector) > FACES then
				return true
			end
		end
		return false
	end
	local function fires(): { [number]: any }
		local now, still = {}, {}
		for _, walker in system:All() do
			local user = walker.User
			if user and walker.Hero:Ready() and walker:Rests() and before(walker.Hero:Feet()) then
				still[user] = (stood[user] or 0) + EVERY
				if still[user] > AFTER then
					now[user] = {}
				end
			end
		end
		stood = still
		return now
	end

	return function(dt: number)
		wait -= dt
		if wait <= 0 then
			wait = EVERY
			sings:Want(songs())
			warms:Want(fires())
			totters:Want(sways())
		end
	end
end

return Sings
