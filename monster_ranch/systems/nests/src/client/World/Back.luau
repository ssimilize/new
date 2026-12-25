--[[
	Back: an egg on somebody's back, in a knitted cloth. It looks at whoever walks behind.

		local back = Back.new(ctx, user, { line, coat, land, stage, cap })
		back:Show(row)        the server says it has changed
		back:Wish(kind | "ask" | false)     what it wants to see, as a picture above it; "ask": it would like to be stroked
		back:Tell()           shows the picture once more
		back:Step(dt)         back.Egg = the egg (Egg.luau)
		back:Away() -> egg, cframe, k       takes the egg out of the cloth, for whoever has plans for it
		back:Destroy()
]]

local Egg = require(script.Parent.Egg)
local Me = require(script.Parent.Me)
local Puppet = require(script.Parent.Puppet)

type Any = any

local Back = {}
Back.__index = Back

Back.K = 0.44 -- of an egg of 4 studs, on a hero of size 1
local SEAT = CFrame.new(0, 0.42, 1.12) * CFrame.Angles(0.1, 0, 0) -- from her waist; she looks to -z
local AFAR = 140 -- studs from the camera: there it goes along, and that is all
local HIGH, SEEN = 26, 600 -- the sky that somebody else's egg wishes for stands as high as a house and is read from a hill

-- What a wish looks like. No words: a picture, and the song in three sizes.
local SHOWS: { [string]: { any } } = {
	place = { { "heart", 30 } },
	wet = { { "drop", 32 } },
	hole = { { "moon", 32 } },
	head = { { "paw", 40 } },
	song = { { "note", 16 }, { "note", 22 }, { "note", 30 } },
	ring = { { "trophy", 32 } },
	egg = { { "egg", 24 }, { "egg", 24 } },
	ask = { { "hand", 30 } },
}
local SKIES: { [string]: string } = {
	thunder = "bolt",
	frost = "snow",
	golden = "star",
	shadow = "cloud",
	ember = "flame",
	prism = "gem",
} -- the others are called like their picture
local TELLS, AGAIN = 6, 45 -- seconds it shows the picture, and until it does so again

function Back.new(ctx: Any, user: number, row: Any): Any
	local folder = Instance.new("Folder")
	folder.Name = "NestStraps"
	folder.Parent = workspace
	local self: Any = setmetatable({
		_ctx = ctx,
		_user = user,
		_folder = folder,
		_bands = Puppet.new(ctx, folder),
		_place = nil,
		_sway = Vector3.zero,
		Line = row.line,
		Egg = Egg.new(ctx, { line = row.line, coat = row.coat, sling = true }),
	}, Back)
	self._bands:Set("bands", "nest/straps", { rigid = true })
	self:Show(row)
	return self
end

function Back:Show(row: Any)
	self.Egg:Coat(row.coat)
	self.Egg:Cap(row.cap)
	self.Egg:Look(row.land, row.stage)
	if self._user ~= self._ctx.Player.UserId then
		self:Wish(if row.sky then "sky" else false, row.sky)
	end
end

function Back:_hide()
	if self._bubble then
		self._bubble()
		self._bubble = nil
	end
end

function Back:Tell()
	local coat = self._coat
	local shows = if self._wish == "sky" then { { SKIES[coat] or coat, 36 } } else SHOWS[self._wish]
	local tall = self._wish == "sky" and self._user ~= self._ctx.Player.UserId
	self._until, self._again, self._tall = if tall then math.huge else TELLS, AGAIN, tall
	if not shows or self._bubble or not self.Egg then
		return
	end
	local UI = self._ctx.UI
	local host = self.Egg.Host
	self._bubble = UI.Mount(nil, function()
		local pictures = {}
		for index, one in shows do
			table.insert(pictures, UI.Icon(one[1], { Size = one[2], LayoutOrder = index }))
		end
		return UI.Bubble({
			At = host,
			Up = if tall then HIGH else 1.5,
			Far = if tall then SEEN else nil,
			Size = Vector2.new(if #shows == 1 then 56 else 38 * #shows, 50),
			Children = {
				UI.Row({ Gap = 4, Size = UDim2.fromScale(1, 1), Align = "center", Children = pictures }),
			},
		})
	end)
end

function Back:Wish(kind: any, coat: any)
	if kind == self._wish and coat == self._coat then
		return
	end
	self._wish, self._coat, self._tall = kind, coat, false
	self:_hide()
	if kind then
		self:Tell()
		if kind ~= "ask" then
			self._ctx.Stage.Sound:Play("asks", { at = self.Egg.Host, pitch = 1.5, volume = 0.7 })
			self.Egg:Hop(0.6)
		end
	end
end

function Back:Step(dt: number)
	local ctx = self._ctx
	if self._wish then
		self._until -= dt
		self._again -= dt
		if self._until <= 0 then
			self:_hide()
		end
		if self._again <= 0 then
			self:Tell()
		end
	end
	local hero = Me.hero(ctx, self._user)
	local base, k
	if hero then
		base, k = hero:At("waist"), Me.scale(hero)
	else
		local feet = Me.feet(ctx, self._user)
		if not feet then
			return
		end
		base, k = feet * CFrame.new(0, 2.1, 0), 1
	end
	local camera = workspace.CurrentCamera
	local at = base * (SEAT.Rotation + SEAT.Position * k)
	if camera and not self._tall and (camera.CFrame.Position - base.Position).Magnitude > AFAR then
		self._place, self._sway = nil, Vector3.zero
		self.Egg:Place(at, Back.K * k)
		self._bands:Draw(base, 1, 1, k)
		return
	end
	-- It is heavy: it comes a little later than she does.
	local last = self._place
	if last and dt > 0 then
		local moved = at:VectorToObjectSpace((at.Position - last) / dt)
		if moved.Magnitude < 400 then
			local goal = Vector3.new(
				math.clamp(moved.X * 0.004, -0.2, 0.2),
				0,
				math.clamp(moved.Y * 0.012, -0.25, 0.25)
			)
			self._sway = self._sway:Lerp(goal, 1 - math.exp(-dt * 7))
			if moved.Y < -14 then
				self._fell = true
			elseif self._fell and moved.Y > -2 then
				self._fell = nil
				self.Egg:Squash(-3) -- she has landed, and so has it
			end
		end
	end
	self._place = at.Position
	self.Egg:Step(dt)
	self.Egg:Place(at * CFrame.Angles(self._sway.Z, 0, self._sway.X), Back.K * k)
	self._bands:Draw(base, 1, 1, k)
end

function Back:Away(): (Any, CFrame, number)
	local egg = self.Egg
	self:_hide()
	self.Egg = nil
	self:Destroy()
	return egg, egg._base, egg._k
end

function Back:Destroy()
	self:_hide()
	if self.Egg then
		self.Egg:Destroy()
		self.Egg = nil
	end
	self._bands:Destroy()
	self._folder:Destroy()
end

return Back
