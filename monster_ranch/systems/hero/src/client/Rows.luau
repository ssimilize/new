--[[
	Rows: One More, the scarf of whoever has won at several fires in a row (NUMBERS.md 21.3): as many hands long as her longest row, for
	everybody to see. The people of the fires count (global.Folk.rows), lane wear has knitted it (hero_wear/Build/OneMore), and
	core/client/Hero/Hang tells it what it lies on. Whoever stands beside a long one has its end round the neck.

		Rows.step(ctx, walkers)          twice a second
		Rows.hands(ctx, player) -> number
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rows = {}

local ROLL = "neck/onemore"
local FIRST = 2 -- hands: with one it is the roll and its short end
local FAR = 60 -- studs: from there on nobody counts hands; of a rider as many times that as her monster is large
local ROUND = 20 -- hands from which on it reaches round somebody else's neck (Build/Long)
local BESIDE = 7 -- studs

local OneMore: any = nil
local function piece(hands: number, others: boolean): any
	if OneMore == nil then
		local wear = ReplicatedStorage.Systems:FindFirstChild("HeroWear")
		local build = wear and wear:FindFirstChild("Build")
		local file = build and build:FindFirstChild("OneMore")
		OneMore = file and (require :: any)(file) or false
	end
	return OneMore and OneMore.of(hands, others) or nil
end

function Rows.hands(ctx: any, player: any): number
	return ctx.Store:Get("global.Folk.rows.u" .. player.UserId) or 0
end

function Rows.step(ctx: any, walkers: { [any]: any })
	for player, walker in walkers do
		local hero, own = walker.Hero, player == ctx.Player
		local look = hero._look
		local hands = if look
				and look.pieces
				and table.find(look.pieces, ROLL)
			then Rows.hands(ctx, player)
			else 0
		local how = walker:Carried()
		local large = if how and how.ride then math.max(1, how.ride.size * 2) else 1
		local far = walker:Away()
		if hands < FIRST or hero._show or not own and (not far or far > FAR * large) then
			walker:Hang(nil)
			continue
		end
		local beside = nil
		if hands >= ROUND and not how and hero:Ready() then
			local here = hero:Feet().Position
			for other, one in walkers do
				if other ~= player and one.Hero:Ready() and not one:Carried() then
					if (one.Hero:Feet().Position - here).Magnitude < BESIDE then
						beside = beside or {}
						table.insert(beside, one.Hero)
					end
				end
			end
		end
		walker:Hang(piece(hands, not own), beside)
	end
end

return Rows
