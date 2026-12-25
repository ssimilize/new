--[[
	Reel, server: what was done in the meadows today, and at six o'clock the film of it (shared/Film). One moment for each player and act, the
	newest; it lives as long as the server. The film itself is a time and a list of scenes in global.Toon.film: every phone runs it by its clock.

	  Reel.new(ctx, size, tell) -> reel      reel:Add(player, what, more?)      reel:Look(now)      once a second
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Lands = require(ReplicatedStorage.Content.Lands)
local Film = require(ReplicatedStorage.Systems.Toon.Film)

local MOST = 40

local Reel = {}
Reel.__index = Reel

function Reel.new(ctx: any, size: (any) -> number)
	local self = setmetatable({
		ctx = ctx,
		size = size,
		moments = {},
		began = -math.huge,
		seen = {}, -- [player] = true: was there in time
	}, Reel)
	ctx.Bus:Subscribe("Land.Touched", function(player, fact)
		if string.match(fact.recipe, "^toon/") then
			self:Add(player, "touched", { prop = fact.recipe })
		end
	end)
	ctx.Bus:Subscribe("Mount.Nosed", function(player)
		local at = ctx:GetSystem("Mount"):Where(player)
		if at and at.land == "toon" then
			self:Add(player, "nosed")
		end
	end)
	return self
end

function Reel:Add(player: any, what: string, more: any?)
	local Friends = self.ctx:GetSystem("Friends")
	local id = Friends:Lead(player)
	local monster = id and Friends:Get(player, id)
	if not monster then
		return -- on her own feet: no monster, no star
	end
	for i, one in self.moments do
		if one.user == player.UserId and one.what == what then
			table.remove(self.moments, i)
			break
		end
	end
	local moment = {
		what = what,
		user = player.UserId,
		name = player.DisplayName,
		line = monster.line,
		stuff = monster.stuff,
		coat = monster.coat or nil,
		size = self.size(player),
	}
	for key, value in more or {} do
		moment[key] = value
	end
	table.insert(self.moments, moment)
	if #self.moments > MOST then
		table.remove(self.moments, 1)
	end
end

function Reel:Look(now: number)
	local ctx = self.ctx
	local state = ctx:Global()
	local Mount, film = ctx:GetSystem("Mount"), state.film
	if film then
		local left = film.at + Film.long(film) - now
		if left > 0 then
			if now < film.at + Film.LEADER + Film.SCENE then -- whoever comes during the first scene has not missed much
				for _, player in Mount:Within(Film.AT.x, Film.AT.z, Film.SEES) do
					self.seen[player] = true
				end
			end
			return
		end
		local today = Calendar.day(ctx:Now())
		for _, player in Mount:Within(Film.AT.x, Film.AT.z, Film.SEES) do
			local save = ctx:Section(player)
			if save and self.seen[player] then
				local stars = 0
				if save.film ~= today then
					save.film = today
					ctx:Dirty(player, "film")
					stars = ctx:GetSystem("Bag"):Add(player, "star", "all", Film.STARS, "film")
				end
				ctx.Bus:Publish("Watched", player, { stars = stars })
			end
		end
		state.film, self.seen, self.moments = nil, {}, {}
		ctx:DirtyGlobal("film")
		return
	end
	local hour = ctx:GetSystem("Land"):Hour()
	if hour >= Film.HOUR and hour < Film.HOUR + 0.2 and now - self.began > Lands.DAY / 2 then
		self.began = now
		state.film = { at = now + 2, scenes = Film.program(self.moments) }
		ctx:DirtyGlobal("film")
	end
end

return Reel
