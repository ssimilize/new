--[[
	LostBaby: way 22 (design/wild/WAYS.md). Somebody tiny calls and hugs every rock that is big enough. Be a hill: it takes you for its
	mother and follows whoever is a hill and near, a player or a friend she has set down. When it sees nobody big for a while it sits
	down and waves until somebody is. Its herd stands a good walk away; there everybody who was its hill takes one home.

		LostBaby.new({ ctx, Wild, Big, Land, Mount, Friends }) -> way
		way:Look(now)      every few seconds: is there somebody for whom one should be lost?
		way:Step(now)      twice a second
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Config = require(ReplicatedStorage.Systems.Wild.Config)

local LostBaby = {}
LostBaby.__index = LostBaby

local WAY = "lostBaby"
local LINES = { "mossbun", "floelet", "tempestray" }
local LIGHTS = 8 -- that is a hill
local LATE = 10 * 3600 -- seconds of play: then it comes to her even without them, Big Mama may borrow
local LIFE = 1200
local SIGHT = 130 -- studs: so far it sees a hill
local HOME = 70 -- studs from its herd its hill has brought it home
local BEHIND = 70 -- studs more it may be behind a hill: it keeps three quarters of her height away
local LOST = 5 -- seconds without a hill, then it sits down
local HUG = 60 -- studs: rocks that far away are worth a hug

local sin, cos = math.sin, math.cos

function LostBaby.new(env): any
	return setmetatable({ env = env, runs = {} }, LostBaby)
end

local function free(self, x: number, z: number, land: string): boolean
	local env = self.env
	local home = Lands.ById[land]
	local most = Lands.SIDE / 2 - 60
	if math.abs(x - home.x) > most or math.abs(z - home.z) > most then
		return false
	end
	local y = env.Land:Height(x, z)
	return y > 1
		and math.abs(env.Land:Height(x + 6, z) - y) < 4
		and math.abs(env.Land:Height(x, z + 6) - y) < 4
		and #env.Mount:Within(x, z, Config.SEEN[1] + 10) == 0
end

-- A place `far` studs from x, z where nobody looks, or nothing.
local function spot(self, x: number, z: number, far: number, land: string): (number?, number)
	local rng = self.env.ctx.Rng
	for _ = 1, 12 do
		local a, d = rng:Next() * 2 * math.pi, far * (1 + 0.25 * rng:Next())
		if free(self, x + sin(a) * d, z + cos(a) * d, land) then
			return x + sin(a) * d, z + cos(a) * d
		end
	end
	return nil, 0
end

-- One is lost near this player. Also for specs: x, z of the baby and of its mother may be given.
function LostBaby:Begin(player: any, at: any?): string?
	local env = self.env
	local here = env.Mount:Where(player)
	local wish = env.Friends:Wish(player, LINES, here.land)
	if not wish then
		return nil
	end
	local x, z = spot(self, here.x, here.z, Config.SEEN[1] + 25, here.land)
	local mx, mz
	if x then
		mx, mz = spot(self, x, z, 330, here.land)
	end
	if at then
		x, z, mx, mz = at.x, at.z, at.mx, at.mz
	end
	if not x or not mx then
		return nil
	end
	local herd = env.Wild:Herd({
		line = wish.line,
		stuff = wish.stuff,
		x = mx,
		z = mz,
		r = 22,
		n = { 2, 2, 1, 0 },
		life = LIFE + 60,
	})
	local key = env.Wild:Spawn({
		line = wish.line,
		stuff = wish.stuff,
		size = 0,
		x = x,
		z = z,
		way = WAY,
		life = LIFE,
	})
	if key then
		self.runs[key] = {
			line = wish.line,
			land = here.land,
			x = mx,
			z = mz,
			mother = herd[#herd],
			by = {},
			seen = env.ctx:Exact(),
			till = 0,
			hugged = {},
		}
	end
	return key
end

function LostBaby:Look()
	local env = self.env
	for _, player in env.ctx:Players() do
		local here = env.Mount:Where(player)
		if here and env.Wild:Ready(player, WAY) then
			local open = env.Big:Pool(player) >= LIGHTS or env.Wild:Played(player) > LATE
			local taken = false
			for _, run in self.runs do
				taken = taken or run.land == here.land
			end
			if open and not taken then
				self:Begin(player)
			end
		end
	end
end

-- The hill it runs after, the one it has or else the nearest: its body, whom to follow, where it stands, and whose it is.
local function hill(self, run, baby): (string?, any, any, any)
	local env = self.env
	local best, who, place, whose, most = nil, nil, nil, nil, SIGHT
	for _, player in env.Mount:Within(baby.x, baby.z, SIGHT) do
		local lead = env.Mount:Lead(player)
		if lead and env.Big:Size(lead) == 3 then
			local at = env.Mount:Where(player)
			local far = math.sqrt((at.x - baby.x) ^ 2 + (at.z - baby.z) ^ 2)
				* (if run.after == lead then 0.6 else 1)
			if far < most then
				best, who, place, whose, most = lead, player, at, player, far
			end
		end
	end
	for _, body in env.Friends:By(baby.x, baby.z, SIGHT) do
		local user = env.Friends:Of(body)
		local owner = user and env.ctx:PlayerByUserId(user)
		if owner and env.Big:Size(body) == 3 then
			for _, row in env.Friends:Out(owner) do
				if row.key == body then
					local far = math.sqrt((row.x - baby.x) ^ 2 + (row.z - baby.z) ^ 2)
						* (if run.after == body then 0.6 else 1)
					if far < most then
						best, who, place, whose, most =
							body, { x = row.x, z = row.z, size = 3 }, row, owner, far
					end
				end
			end
		end
	end
	return best, who, place, whose
end

-- Nobody there: rocks are big too.
local function hug(self, key: string, run, baby, now: number)
	if now < run.till then
		return
	end
	local rock, most = nil, HUG
	for _, thing in self.env.Land:Things(baby.x, baby.z, HUG) do
		local far = math.sqrt((thing.x - baby.x) ^ 2 + (thing.z - baby.z) ^ 2)
		if (thing.r or 0) > 1.4 and far < most and not run.hugged[thing.key] then
			rock, most = thing, far
		end
	end
	if rock then
		run.hugged[rock.key] = true
		local r = rock.r + 1.6
		local dx, dz = baby.x - rock.x, baby.z - rock.z
		local d = math.max(0.1, math.sqrt(dx * dx + dz * dz))
		self.env.Wild:Tell(key, "boop", 4, rock.x + dx / d * r, rock.z + dz / d * r)
		run.till = now + 5 + most / 4
	else
		table.clear(run.hugged)
		self.env.Wild:Tell(key, "call", 4)
		run.till = now + 4
	end
end

local function found(self, key: string, run)
	local env = self.env
	self.runs[key] = nil
	env.Wild:Tell(run.mother, "cheer", 5)
	env.Wild:Remove(key, "joined")
	local lines = { run.line }
	for _, line in LINES do
		if line ~= run.line then
			table.insert(lines, line)
		end
	end
	for user in run.by do
		local player = env.ctx:PlayerByUserId(user)
		if player and env.Wild:Ready(player, WAY) then
			local wish = env.Friends:Wish(player, lines, run.land)
			env.Wild:Rest(player, WAY) -- before Give: when her ranch is full, that opens the way again
			env.Wild:Give(player, WAY, wish or { line = run.line, known = true }, 0)
		end
	end
end

function LostBaby:Step(now: number)
	local env = self.env
	for key, run in self.runs do
		local baby = env.Wild:Get(key)
		if not baby then
			self.runs[key] = nil
			continue
		end
		local body, who, place, whose = hill(self, run, baby)
		if body then
			run.seen, run.sits = now, false
			if run.after ~= body or now > run.again then
				run.after, run.again = body, now + 20
				env.Wild:Follow(key, who, 40)
			end
			run.by[whose.UserId] = true
			if
				(place.x - run.x) ^ 2 + (place.z - run.z) ^ 2 < HOME * HOME
				and (baby.x - run.x) ^ 2 + (baby.z - run.z) ^ 2 < (HOME + BEHIND) ^ 2
			then
				found(self, key, run)
			end
		elseif next(run.by) == nil then
			hug(self, key, run, baby, now)
		elseif now > run.seen + LOST and not run.sits then
			run.sits, run.after = true, nil
			env.Wild:Tell(key, "wave", 600)
		end
	end
end

return LostBaby
