--[[
	Laws, server: whoever is in a land under a rainbow or in prism light (shared/Laws). The row of a glass body goes to everybody once; when its
	ten seconds are over everybody knows that by himself, and the row is taken out.

		Laws.new(env) -> laws      env = { ctx, Big, Mount, Land, Clouds }
		laws:Look(now)             twice a second
		laws:Sized(player, what)   her lead has another size: what = { key, size, was }
		laws:Near(x, z, reach) -> { glass }      glass = row of Global.glass, with .player and .key
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lands = require(ReplicatedStorage.Content.Lands)
local Rules = require(ReplicatedStorage.Systems.Clouds.Laws)

type Any = any

local Laws = {}
Laws.__index = Laws

function Laws.new(env: Any): Any
	local self = setmetatable({ env = env, bathed = {} :: { [Any]: string } }, Laws)
	env.ctx:Global().glass = {}
	return self
end

function Laws._coat(self: Any, x: number, z: number): string
	local Land = self.env.Land
	return if Land.WeatherAt then Land:WeatherAt(x, z) else Land:Weather(Lands.at(x, z))
end

-- A bath of the land keeps its own stuff, whatever the sky says; mount sees to it.
function Laws._bath(self: Any, at: Any): boolean
	local Land = self.env.Land
	for _, bath in if Land.Spots then Land:Spots(Lands.at(at.x, at.z), "bath") or {} else {} do
		if (bath.x - at.x) ^ 2 + (bath.z - at.z) ^ 2 < (bath.r or 14) ^ 2 then
			return true
		end
	end
	return false
end

-- She is in the water: wet with what this water is today, as long as she stays in it.
function Laws._wash(self: Any, player: Any, at: Any)
	local env = self.env
	local deep = env.Land:Water(at.x, at.z)
	if deep - env.Land:Floor(at.x, at.z) < Rules.WET or at.y > deep - Rules.WET / 2 or self:_bath(at) then
		self.bathed[player] = nil
		return
	end
	local stuff = self.bathed[player]
	if not stuff then
		local rain = env.ctx:Global().rain[Lands.at(at.x, at.z)]
		local spell = if rain then rain.at else env.Land:Hour()
		stuff = Rules.bath(at.x, at.z, spell, env.Mount:Stuff(player))
		self.bathed[player] = stuff
	end
	if env.Mount:Dip(player, stuff) then
		env.Clouds:Use(player, "rainbow")
	end
end

function Laws.Look(self: Any, now: number)
	local env = self.env
	local glasses = env.ctx:Global().glass
	for id, glass in glasses do
		if now >= glass.till then
			glasses[id] = nil
			env.ctx:DirtyGlobal("glass", id)
		end
	end
	for _, player in env.ctx:Players() do
		local at = env.Mount:Where(player)
		if at then
			local coat = self:_coat(at.x, at.z)
			if coat == "rainbow" and env.Mount.Dip and not env.Mount:Busy(player) then
				self:_wash(player, at)
			else
				self.bathed[player] = nil
			end
			for _, glass in glasses do
				if Rules.on(glass, at.x, at.y, at.z) then -- it carries somebody
					local owner = env.ctx:PlayerByUserId(glass.user)
					if owner then
						env.Clouds:Use(owner, "prism")
					end
				end
			end
		else
			self.bathed[player] = nil
		end
	end
end

function Laws.Sized(self: Any, player: Any, what: Any)
	local env = self.env
	local at = player and env.Mount:Where(player)
	if
		not at
		or what.key ~= env.Mount:Lead(player)
		or env.Mount:Busy(player)
		or self:_coat(at.x, at.z) ~= "prism"
	then
		return
	end
	local id = "u" .. player.UserId
	-- one for each: a new one takes the place of the last
	env.ctx:Global().glass[id] = {
		x = at.x,
		y = at.y,
		z = at.z,
		r = at.r or 0,
		size = what.was,
		till = env.ctx:Exact() + Rules.GLASS,
		user = player.UserId,
	}
	env.ctx:DirtyGlobal("glass", id)
end

function Laws.Near(self: Any, x: number, z: number, reach: number): { Any }
	local list, now = {}, self.env.ctx:Exact()
	for id, glass in self.env.ctx:Global().glass do
		if now < glass.till and (glass.x - x) ^ 2 + (glass.z - z) ^ 2 <= reach * reach then
			local row = table.clone(glass)
			row.key, row.player = "glass_" .. id, self.env.ctx:PlayerByUserId(glass.user)
			table.insert(list, row)
		end
	end
	return list
end

return Laws
