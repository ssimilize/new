--[[
	Sign: a board on the way to the gate, before his face: what the next home step brings, as pictures, and below them what it takes, so far as it is there. No
	words, no page; he takes it himself as soon as all of it is there and she touches him (World/Place).
	Before that a touch at the board sends her to what is missing first (Home:Fetch).

		local sign = Sign.new(ctx, yard)      an Extra of my own yard
]]
local replicated = game:GetService("ReplicatedStorage")
local Live = require(replicated.Packages.Live)
local Lands = require(replicated.Content.Lands)
local Opening = require(replicated.Content.Opening)
local Config = require(replicated.Systems.Home.Config)
local Rules = require(replicated.Systems.Home.Rules)
local Errand = require(script.Parent.Parent.Errand)
local Sleeper = require(script.Parent.Sleeper)

local Sign = {}
Sign.__index = Sign

local DOTS = 36 -- on a stud
local WIDE, HIGH = 6.4, 4.6
local FAR = 90

function Sign.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, look = 0, thing = nil, stop = nil, plate = nil }, Sign)
end

local function colour(n: number): Color3
	return Color3.fromHex(string.format("%06x", n))
end

local INK, EMPTY = Color3.fromRGB(45, 32, 60), Color3.fromRGB(232, 222, 204)
local TALL = 44

-- A stripe of the stuff of one land, filled from below. says: nil = enough of it, a check; mark: this one is what is missing.
local function stripe(UI: any, row: any): any
	local children = {
		UI.Make("UICorner", { CornerRadius = UDim.new(0, 8) }),
		UI.Make("UIStroke", {
			Color = if row.mark then Color3.fromRGB(226, 60, 60) else INK,
			Thickness = if row.mark then 4 else 3,
		}),
		UI.Make("Frame", {
			BackgroundColor3 = row.tint,
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.fromScale(0, 1),
			Size = UDim2.fromScale(1, math.clamp(row.share, 0, 1)),
			Children = { UI.Make("UICorner", { CornerRadius = UDim.new(0, 8) }) },
		}),
	}
	if not row.says then
		table.insert(
			children,
			UI.Icon(
				"check",
				{ Size = 24, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) }
			)
		)
	elseif row.says ~= "" then
		table.insert(
			children,
			UI.Text({
				Text = row.says,
				Raw = true,
				Style = "head",
				On = "paper",
				Wrap = false,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(60, 28),
			})
		)
	end
	return UI.Make("Frame", {
		Name = if row.mark then "Short" else "Stripe",
		BackgroundColor3 = EMPTY,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(row.left, if row.mark then 82 else 86),
		Size = UDim2.fromOffset(row.wide, TALL),
		Children = children,
	})
end

local function word(UI: any, text: string, at: UDim2, wide: number, there: boolean): any
	return UI.Text({
		Text = text,
		Raw = true,
		Style = if there then "head" else "body",
		On = "paper",
		Align = "left",
		Wrap = false,
		Position = at,
		Size = UDim2.fromOffset(wide, 26),
	})
end

function Sign:_sheet(plate: any)
	local ctx, UI = self.ctx, self.ctx.UI
	local step, held, bag, star, laid =
		ctx:Use("profile.Home.step"),
		ctx:Use("session.Home.held"),
		ctx:Use("profile.Bag.stuff"),
		ctx:Use("profile.Bag.star"),
		ctx:Use("session.Home.stones")
	return UI.Mount(plate, function()
		return UI.Make("SurfaceGui", {
			Name = "HomeSign",
			Face = Enum.NormalId.Back,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			PixelsPerStud = DOTS,
			LightInfluence = 0.35,
			MaxDistance = FAR,
			Children = function()
				local to = (step() or 1) + 1
				local brings = Config.BRINGS[to]
				if not brings then
					return {}
				end
				local list, icons = {}, {}
				for _, one in brings do -- never more than what really comes with it today
					if type(one) == "string" then
						table.insert(icons, one)
					elseif Opening.open(one[2], ctx:Now(), { step = to }) then
						table.insert(icons, one[1])
					end
				end
				for index, icon in icons do
					local x = 0.5 + (index - (#icons + 1) / 2) * 0.36
					table.insert(
						list,
						UI.Icon(icon, {
							Size = 78,
							AnchorPoint = Vector2.new(0.5, 0),
							Position = UDim2.new(x, 0, 0, 4),
						})
					)
				end
				if held() then -- it waits for something she has not done yet: no sums before that
					table.insert(
						list,
						UI.Icon("lock", {
							Size = 58,
							AnchorPoint = Vector2.new(0.5, 1),
							Position = UDim2.new(0.5, 0, 1, -8),
						})
					)
					return list
				end
				local stars, each, kinds = Rules.share(to)
				local have = bag() or {}
				local rows = {}
				for _, land in Lands.List do
					table.insert(rows, { land = land.id, n = have[land.stuff] or 0 })
				end
				table.sort(rows, function(a, b)
					return if a.n ~= b.n then a.n > b.n else a.land < b.land
				end)
				-- One stripe of cloth for each open land, full when enough of it is there; the first short one is marked and says how many are missing.
				local spare = (laid() or 0) * Config.STONE -- the stones of her press lie down where something is missing
				local wide, marked = 214 / math.max(1, kinds), false
				for index = 1, kinds do
					local row = rows[index]
					local short = math.max(0, each - row.n)
					local filled = math.min(short, spare)
					short, spare = short - filled, spare - filled
					local tint = colour(Config.HUE[row.land])
					local mark = short > 0 and not marked
					marked = marked or mark
					table.insert(
						list,
						stripe(UI, {
							left = 8 + (index - 1) * wide,
							wide = wide - 5,
							tint = tint,
							share = if each > 0 then 1 - short / each else 1,
							mark = mark,
							says = if mark then tostring(short) elseif short > 0 then "" else nil,
						})
					)
				end
				local mine = (star() or {}).all or 0
				table.insert(list, UI.Icon("star", { Size = 28, Position = UDim2.new(0, 8, 1, -30) }))
				table.insert(
					list,
					word(
						UI,
						string.format("%d / %d", math.min(mine, stars), stars),
						UDim2.new(0, 42, 1, -30),
						150,
						mine >= stars
					)
				)
				return list
			end,
		})
	end)
end

function Sign:_frame(): CFrame
	local frame = self.yard:Frame(Sleeper.sign(Config.STEPS[self.yard.extras.place:_step()].edge))
	local Land = self.ctx:Get("Land")
	local y = if Land and not self.yard.walks then Land:Height(frame.X, frame.Z) else frame.Y
	return frame.Rotation + Vector3.new(frame.X, y, frame.Z)
end

function Sign:_put()
	local ctx, yard = self.ctx, self.yard
	self.thing = ctx.World.Kit:Put("toon/home_sign", self:_frame(), { parent = yard.folder })
	local plate = Instance.new("Part")
	plate.Name = "HomeSignPlate"
	plate.Size, plate.Transparency = Vector3.new(WIDE, HIGH, 0.05), 1
	plate.Anchored, plate.CanCollide, plate.CanTouch, plate.CanQuery, plate.CastShadow =
		true, false, false, false, false
	plate.Parent = yard.folder
	self.plate = plate
	self.stop = Live.Untrack(function()
		return self:_sheet(plate)
	end)
end

-- What the marked stripe stands for: { stars, stuff?, n? } and what is missing of it.
function Sign:_short(): any
	local ctx, to = self.ctx, self.yard.extras.place:_step() + 1
	if ctx.Store:Get("session.Home.held") or not Config.STEPS[to] then
		return nil
	end
	local stars, each, kinds = Rules.share(to)
	local have = ctx.Store:Get("profile.Bag.stuff") or {}
	local spare = (ctx.Store:Get("session.Home.stones") or 0) * Config.STONE
	local rows = {}
	for _, land in Lands.List do
		table.insert(rows, { land = land, n = have[land.stuff] or 0 })
	end
	table.sort(rows, function(a, b)
		return if a.n ~= b.n then a.n > b.n else a.land.id < b.land.id
	end)
	for index = 1, kinds do
		local row = rows[index]
		local short = math.max(0, each - row.n)
		local filled = math.min(short, spare)
		short, spare = short - filled, spare - filled
		if short > 0 then
			return {
				stars = stars,
				stuff = row.land.stuff,
				n = row.n + short,
				lack = { kind = "stuff", id = row.land.stuff },
			}
		end
	end
	local mine = (ctx.Store:Get("profile.Bag.star") or {}).all or 0
	return if mine < stars then { stars = stars, lack = { kind = "star", id = "all" } } else nil
end

function Sign:_offer(on: boolean)
	local short = if on then self:_short() else nil
	local icon = short and Errand.icon(short.lack)
	if icon == self.icon then
		return
	end
	self.icon = icon
	if self.offer then
		self.offer()
		self.offer = nil
	end
	local Hud = self.ctx:Get("Hud")
	if icon and Hud then
		local at = self:_frame().Position
		self.offer = Hud:Offer("home.sign", {
			icon = icon,
			at = function()
				return at + Vector3.new(0, 10, 0)
			end,
			x = at.X,
			z = at.Z,
			reach = 13,
			order = 1,
			fn = function()
				local now = self:_short()
				if now then
					self.ctx:Get("Home"):Fetch("step", now.stars, now.stuff, now.n)
				end
			end,
		})
	end
end

function Sign:_drop()
	self:_offer(false)
	if self.thing then
		self.stop()
		self.plate:Destroy()
		self.ctx.World.Kit:Drop(self.thing)
		self.thing, self.plate, self.stop = nil, nil, nil
	end
end

function Sign:Step(dt: number)
	self.look -= dt
	if self.look <= 0 then
		self.look = 0.3
		local yard = self.yard
		local place = yard.extras.place
		local me = yard.me()
		local want = me ~= nil
			and place ~= nil
			and place.pieces.eye ~= nil
			and Config.BRINGS[place:_step() + 1] ~= nil
			and ((yard.plot.Position - me) * Vector3.new(1, 0, 1)).Magnitude < FAR + 40
		if want and not self.thing then
			self:_put()
		elseif not want then
			self:_drop()
		end
		if self.thing then
			local at = self:_frame()
			self.thing:PivotTo(at)
			self.plate.CFrame = at * CFrame.new(0, 5, 0.42)
			self:_offer(not place.offer)
		end
	end
end

function Sign:Destroy()
	self:_drop()
end

return Sign
