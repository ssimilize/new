--[[
	Photo, client: way 28. When the shutter is pressed and the picture is to have a stranger, he steps in behind her for the blink of an eye, so
	he is on the picture and nowhere else. A print on a stick then stands where it was taken; after some wrong ones there is chalk in the grass.

	Store     profile.Odd.photo, session.Odd.photo        Told   miss, beside (src/server/Photo.luau)
	Hears     Hud.Photo: the picture is taken. That it is about to be taken nobody says yet, so the button that vanishes says it (_pressed).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Config = require(ReplicatedStorage.Systems.Odd.Config)
local Rules = require(ReplicatedStorage.Systems.Odd.Rules)

local PHOTO = Config.PHOTO
local V3, UP = Vector3.new, Vector3.yAxis
local SCREEN = "Hud.Photo"
local SEEN = 300
local SMALL = { 0.42, 0.62, 0.88, 1.2 } -- the small ones before the print, by size

local Photo = {}
Photo.__index = Photo

function Photo.new(shelf: any): any
	local self =
		setmetatable({ shelf = shelf, old = false, comes = false, cap = false, time = 0 }, Photo) :: any
	local ctx = shelf.ctx
	ctx.Store:Watch("profile.Odd.photo", function(now)
		self.old = now or false
		self:_clear()
	end)
	ctx.Store:Watch("session.Odd.photo", function(now)
		self.comes = now and now.comes or false
	end)
	ctx.Store:Watch("profile.Caps.up", function(up)
		self.cap = if up and up.id == "photo" then { x = up.x, z = up.z } else false
		self:_clear()
	end)
	ctx.Cue:Subscribe("Hud.Photo", function()
		if not self.guest then
			self:_steps() -- nobody saw the button go: better late than never
		end
		if self.guest then
			self.guest.left = 0.5
		end
		task.spawn(function()
			ctx.Net:Request("Snap", {})
		end)
	end)
	return self
end

-- ─── On the picture ──────────────────────────────────────────────────────────────────

function Photo:_scene(): any
	local Mount, ctx = self.shelf.Mount(), self.shelf.ctx
	local at, lead, BigNow = Mount:Place().Position, Mount:Lead(), ctx:Get("Big")
	local others = {}
	for key, row in ctx.Store:Get("global.Friends.out") or {} do
		if key ~= lead and string.find(key, "m_" .. ctx.Player.UserId .. "_", 1, true) == 1 then
			table.insert(others, { x = row.x, z = row.z, size = BigNow:Size(key) })
		end
	end
	return { x = at.X, z = at.Z, size = Mount:Size(), hour = self.shelf.Land():Hour(), others = others }
end

-- Whom the next picture shows, and how far behind her; nil: nobody.
function Photo:_who(): (any, number)
	local old = self.old
	if not old then
		return self.comes or nil, PHOTO.stands[1]
	end
	local at = self.shelf.Mount():Place().Position
	if self.shelf.Land():At(at.X, at.Z) ~= old.land then
		return nil, 0
	end
	local right, all = Rules.photo(old, self:_scene())
	return old, if all then 0 else PHOTO.stands[math.clamp(right, 1, #PHOTO.stands)]
end

function Photo:_steps()
	local who, away = self:_who()
	local shelf = self.shelf
	local mine = shelf.Mount():Body()
	if not who or not mine then
		return
	end
	local tall = math.clamp(mine.height * 0.8, 3, 40)
	local eye = workspace.CurrentCamera.CFrame
	local me = mine.place.Position
	local look = V3(eye.LookVector.X, 0, eye.LookVector.Z)
	look = if look.Magnitude > 0.05 then look.Unit else -Vector3.zAxis
	local right = look:Cross(UP)
	-- Beside her in the frame, however far behind: the further, the more to the side it may be.
	local far = (V3(me.X, 0, me.Z) - V3(eye.X, 0, eye.Z)).Magnitude
	local side = math.min(mine.height * 0.75 + tall * 0.45 + away * 0.3, (far + away) * 0.58)
	local at = me + look * away + right * side
	at = V3(at.X, math.max(shelf.Land():Floor(at.X, at.Z), 0), at.Z)
	local guest = shelf.Guest({ line = who.line, stuff = who.stuff, tall = tall, own = true })
	local face = V3(eye.X - at.X, 0, eye.Z - at.Z)
	self.guest = {
		it = guest,
		at = CFrame.lookAlong(at, if face.Magnitude > 0.1 then face.Unit else -look),
		tall = tall,
		left = 3,
	}
	guest:Place(self.guest.at)
	guest:Do("wave")
end

function Photo:_gone()
	local guest = self.guest
	if guest then
		self.guest = nil
		guest.it:Destroy()
	end
end

-- The shutter button leaves a moment before the picture is taken.
function Photo:_pressed(): boolean
	local Router = self.shelf.ctx.Router
	if not Router:IsOpen(SCREEN) then
		self.button = false
		return false
	end
	local gui = self.shelf.ctx.Player:FindFirstChild("PlayerGui")
	local root = gui and gui:FindFirstChild("Photo", true)
	local there = root ~= nil and root:FindFirstChild("Shutter", true) ~= nil
	local pressed = self.button and not there and root ~= nil and root:FindFirstChild("Print", true) == nil
	self.button = there
	return pressed == true
end

-- ─── The print in the grass ──────────────────────────────────────────────────────────

function Photo:_clear()
	local stand = self.stand
	if stand then
		self.stand = nil
		stand.print:Destroy()
		for _, small in stand.small do
			small:Destroy()
		end
		for _, ring in stand.rings do
			ring.thing:Destroy()
		end
		for _, stop in stand.stops do
			stop()
		end
	end
	self:_finger(nil)
end

function Photo:_build(): any
	local shelf, old = self.shelf, self.old
	local ctx, Land, Hud = shelf.ctx, shelf.Land(), shelf.Hud()
	local at = old or self.cap
	local tall = if old then Big.SIZES[old.size + 1].studs else 4
	local turn = if old then old.r or 0 else 0
	local out = 3 + tall * 0.55
	local x, z = at.x + math.cos(turn) * out, at.z - math.sin(turn) * out
	local ground = math.max(Land:Floor(x, z), 0)
	local night = old and (old.hour < 6 or old.hour >= 19)
	local stand: any = {
		at = V3(x, ground, z),
		big = math.clamp(tall / 8, 1, 3.2),
		print = shelf.Thing(
			if not old then "odd/photo_blank" elseif night then "odd/photo_moon" else "odd/photo"
		),
		small = {},
		rings = {},
		stops = {},
	}
	local mine = shelf.Mount():Body()
	if old and mine then
		local a = shelf.Guest({
			line = mine.line,
			stuff = mine.stuff,
			tall = SMALL[old.size + 1] * stand.big,
			detail = "far",
		})
		local b = shelf.Guest({ line = old.line, stuff = old.stuff, tall = 0.5 * stand.big, detail = "far" })
		stand.small = { a, b }
	end
	if old and old.tries >= PHOTO.outlines then
		local places = { { x = old.x, z = old.z, size = old.size } }
		for _, other in old.others do
			table.insert(places, other)
		end
		for _, place in places do
			table.insert(stand.rings, {
				thing = shelf.Thing("odd/ring"),
				x = place.x,
				z = place.z,
				wide = Big.SIZES[place.size + 1].studs * 0.42 + 0.6,
			})
		end
	end
	if Hud then
		table.insert(
			stand.stops,
			Hud:Offer("oddPhoto", {
				icon = "camera",
				x = at.x,
				z = at.z,
				y = ground,
				up = 5,
				reach = 16 + tall / 2,
				order = 3,
				fn = function()
					ctx.Router:Open(SCREEN)
				end,
			})
		)
		if old then
			table.insert(
				stand.stops,
				Hud:Mark("oddPhoto", { icon = "camera", x = x, z = z, y = ground, up = 6, order = 2 })
			)
		end
	end
	return stand
end

function Photo:_finger(size: number?)
	local Hud = self.shelf.Hud()
	if self.finger and self.finger.size ~= size then
		self.finger.stop()
		self.finger = nil
	end
	if size and not self.finger and Hud then
		self.finger = { size = size, stop = Hud:Finger("tap", size, 0) }
	end
end

function Photo:_stands()
	local stand, shelf = self.stand, self.shelf
	local me = shelf.Mount():Place().Position
	local way = V3(me.X - stand.at.X, 0, me.Z - stand.at.Z)
	local face = if way.Magnitude > 0.5 then way.Unit else Vector3.zAxis
	local frame = CFrame.lookAlong(stand.at, -face) * CFrame.Angles(0, 0, 0.05 * math.sin(self.time * 1.6))
	stand.print:At(frame, stand.big)
	for n, small in stand.small do
		-- They stand on the lower edge of the print, as on a shelf.
		small:Place(
			frame
				* CFrame.new((if n == 1 then -0.3 else 0.5) * stand.big, 1.36 * stand.big, 0.3 * stand.big)
				* CFrame.Angles(0, math.pi, 0)
		)
	end
	local Land = shelf.Land()
	for _, ring in stand.rings do
		ring.thing:At(
			CFrame.new(ring.x, math.max(Land:Floor(ring.x, ring.z), 0) + 0.12, ring.z)
				* CFrame.Angles(0, self.time * 0.25, 0),
			ring.wide
		)
	end
	local old = self.old
	local close = old and V3(old.x - me.X, 0, old.z - me.Z).Magnitude < 24
	self:_finger(
		if close and old.tries >= PHOTO.outlines and shelf.Mount():Size() ~= old.size then old.size else nil
	)
end

function Photo:Step(dt: number)
	self.time += dt
	if self:_pressed() and not self.guest then
		self:_steps()
	end
	local guest = self.guest
	if guest then
		guest.left -= dt
		guest.it:Place(guest.at)
		if guest.left <= 0 then
			local at = guest.at.Position + UP * guest.tall / 2
			self:_gone()
			if not self.won then
				self.shelf.ctx.Stage.Fx:Burst("poof", at, { size = 0.6 + guest.tall * 0.08 })
				self.shelf.Sound("giggle", at, { pitch = 1.3 })
			end
			self.won = nil
		end
	end
	local at = self.old or self.cap
	if not at then
		return
	end
	local me = self.shelf.Mount():Place().Position
	local near = V3(at.x - me.X, 0, at.z - me.Z).Magnitude < SEEN
	if near and not self.stand and self.shelf.Mount():Body() then
		self.stand = self:_build()
	elseif not near and self.stand then
		self:_clear()
	end
	if self.stand then
		self:_stands()
	end
end

function Photo:Told(news: any)
	local shelf = self.shelf
	if news.what == "miss" then
		shelf.Sound("asks", shelf.Mount():Place().Position, { pitch = 1.1 })
	elseif news.what == "beside" then
		local guest = self.guest
		if not guest then
			local tall = math.clamp(Big.SIZES[news.size + 1].studs * 0.8, 3, 40)
			local out = 2 + Big.SIZES[news.size + 1].studs * 0.6 + tall * 0.4
			local x, z = news.x - math.cos(news.r) * out, news.z + math.sin(news.r) * out
			local it = shelf.Guest({ line = news.line, stuff = news.stuff, tall = tall, own = true })
			guest = {
				it = it,
				tall = tall,
				at = CFrame.new(x, math.max(shelf.Land():Floor(x, z), 0), z) * CFrame.Angles(0, news.r, 0),
			}
			self.guest = guest
		end
		guest.left, self.won = PHOTO.comes, true
		local head = guest.at.Position + UP * guest.tall
		guest.it:Do("jump")
		shelf.Sound("surprised", head)
		shelf.ctx.Stage.Fx:Burst("stars", head, { size = 0.6 + guest.tall * 0.06 })
	end
end

function Photo:Destroy()
	self:_gone()
	self:_clear()
end

return Photo
