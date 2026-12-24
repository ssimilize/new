--[[
	Photo, server: way 28. On the picture she has just taken stands somebody who was not there. Whoever takes the same picture again, with the
	same bodies in the same places, finds it beside her. The picture itself never leaves the phone: only who stood where is compared.

	Save      pictures = { [land] = n }
	          photo = false | { land, x, z, r, hour, size, others = { { x, z, size } }, line, stuff, known, tries, right }      the first picture
	Session   photo = { comes = false | { line, stuff } }        the next picture will have somebody on it: the phone puts it there in time
	Told      miss { right }                it stands nearer or further away (0..3)
	          beside { line, stuff, x, z, r }        there it is
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Odd.Config)
local Rules = require(ReplicatedStorage.Systems.Odd.Rules)

local WAY = "photo"
local PHOTO = Config.PHOTO

local Photo = {}
Photo.__index = Photo

function Photo.new(shelf: any): any
	local self = setmetatable({ shelf = shelf, last = {}, begun = {}, frames = {} }, Photo) :: any
	shelf.ctx.Net:Handle("Snap", function(player)
		return self:_snap(player)
	end)
	return self
end

-- How the world stands around her. The photo screen itself holds her, so nobody asks whether she is busy with that.
function Photo:_scene(player: any): any
	local shelf = self.shelf
	local at, lead = shelf.Mount:Where(player), shelf.Mount:Lead(player)
	local busy = shelf.Mount:Busy(player)
	if not at or not lead or busy and busy ~= "photo" or shelf.Mount:Behind(player) then
		return nil
	end
	local others = {}
	for _, out in shelf.Friends:Out(player) do
		if out.key ~= lead and (out.x - at.x) ^ 2 + (out.z - at.z) ^ 2 < PHOTO.around ^ 2 then
			table.insert(others, { x = out.x, z = out.z, size = out.size })
		end
	end
	return {
		land = shelf.Land:At(at.x, at.z),
		x = at.x,
		z = at.z,
		r = at.r or 0,
		hour = shelf.Land:Hour(),
		size = shelf.Big:Size(lead),
		others = others,
	}
end

function Photo:_comes(player: any, land: string): any
	local shelf = self.shelf
	local save = shelf.ctx:Section(player)
	if save.photo or not shelf.Wild:Ready(player, WAY) then
		return nil
	end
	local n = (save.pictures[land] or 0) + 1
	if self.begun[player] or n >= PHOTO.third or shelf.Open(player, WAY) then
		return shelf.Who(player, WAY, land)
	end
	return nil
end

-- What the phone has to know before the shutter clicks.
function Photo:_tell(player: any)
	local shelf = self.shelf
	local session, at = shelf.ctx:Session(player), shelf.Mount:Where(player)
	if not session or not shelf.ctx:Section(player) then
		return
	end
	local who = at and self:_comes(player, shelf.Land:At(at.x, at.z))
	local now = if who then who.line .. " " .. who.stuff else ""
	if session.photo and self.last[player] == now then
		return
	end
	self.last[player] = now
	session.photo = { comes = if who then { line = who.line, stuff = who.stuff } else false }
	shelf.ctx:DirtySession(player, "photo")
end

function Photo:Begin(player: any): boolean
	if self.shelf.ctx:Section(player).photo then
		return false
	end
	self.begun[player] = true
	self:_tell(player)
	return true
end

function Photo:Now(player: any): any
	return self.shelf.ctx:Section(player).photo or nil
end

function Photo:Step(now: number)
	if now >= (self.next or 0) then
		self.next = now + 1
		for _, player in self.shelf.ctx:Players() do
			self:_tell(player)
		end
	end
end

-- Its cap hangs over the place of the first picture; as long as there is none, over a place with a view.
function Photo:Where(player: any, land: string?): any
	local shelf = self.shelf
	local old, at = shelf.ctx:Section(player).photo, shelf.Mount:Where(player)
	local place = old
	if not place and at then
		if not self.frames[player] then
			local x, z = shelf.Spot(at.x, at.z, 60, 140, 8)
			self.frames[player] = if x then { x = x, z = z } else nil
		end
		place = self.frames[player]
	end
	return if place and (not land or shelf.Land:At(place.x, place.z) == land)
		then { x = place.x, z = place.z }
		else nil
end

-- ─── The shutter ─────────────────────────────────────────────────────────────────────

function Photo:_snap(player: any): any
	local shelf = self.shelf
	local ctx = shelf.ctx
	local save, scene = ctx:Section(player), self:_scene(player)
	if not scene then
		ctx:Fail("Nobody is there.")
	end
	local old = save.photo
	if not old then
		local who = self:_comes(player, scene.land)
		save.pictures[scene.land] = math.min((save.pictures[scene.land] or 0) + 1, PHOTO.third)
		ctx:Dirty(player, "pictures", scene.land)
		if not who then
			self:_tell(player)
			return { stranger = false }
		end
		self.begun[player], self.frames[player] = nil, nil
		scene.line, scene.stuff, scene.known = who.line, who.stuff, who.known == true
		scene.tries, scene.right = 0, 0
		save.photo = scene
		ctx:Dirty(player, "photo")
		self:_tell(player)
		return { stranger = true }
	end
	if old.land ~= scene.land then
		return { stranger = false } -- another land, another picture
	end
	local right, all = Rules.photo(old, scene)
	if not all then
		old.tries, old.right = math.min(old.tries + 1, 99), right
		ctx:Dirty(player, "photo")
		ctx.Net:Fire(player, "Told", { way = WAY, what = "miss", right = right })
		return { stranger = true }
	end
	save.photo = false
	ctx:Dirty(player, "photo")
	local who = {
		line = old.line,
		stuff = old.stuff,
		known = shelf.Friends:Wish(player, { old.line }, old.land) == nil,
	}
	for _, other in shelf.Mount:Within(scene.x, scene.z, PHOTO.around) do
		local hers = if other == player then who else shelf.Who(other, WAY, scene.land)
		if other == player or shelf.Wild:Ready(other, WAY) and shelf.Body(other) then
			ctx.Net:Fire(other, "Told", {
				way = WAY,
				what = "beside",
				line = hers.line,
				stuff = hers.stuff,
				x = scene.x,
				z = scene.z,
				r = scene.r,
				size = scene.size,
			})
			shelf.Give(other, WAY, hers, Config.EGG, PHOTO.comes)
		end
	end
	self:_tell(player)
	return { stranger = true }
end

function Photo:Gone(player: any)
	self.last[player], self.begun[player], self.frames[player] = nil, nil, nil
end

return Photo
