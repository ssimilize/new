--[[
	Spots: the next place on the ramp and the next seat on the plank, as an empty glowing nest with its price. Only what the
	player may already have is shown. The tag breathes when the jar can pay. Tapped, or walked onto: bought.

		local spots = Spots.new(ctx, stage)      stage = { plank, plot, signs, offers = Live, jar = Live, best = Live, buy = fn(offer) }
		spots:Step(dt)      spots:Bang(offer)    spots:Destroy()
	An offer: { what = "place" | "seat", n, stars }
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ranch = require(ReplicatedStorage.Content.Ranch)
local Live = require(ReplicatedStorage.Packages.Live)
local Text = require(ReplicatedStorage.Packages.Text)

local LOOK = 0.2 -- seconds between looks at where the player stands
local ICONS = { place = "paw", seat = "feather" }

-- What a live value holds now, without listening to it.
local function peek(live: any): any
	return Live.Untrack(function()
		return live()
	end)
end

local Spots = {}
Spots.__index = Spots

function Spots.new(ctx: any, stage: any)
	local self = setmetatable({ ctx = ctx, stage = stage, rows = {}, wait = 0 }, Spots)
	local _, stop = Live.Scope(function()
		for _, what in { "place", "seat" } do
			local offer = Live.Map(function()
				return stage.offers()[what]
			end)
			local key = Live.Map(function()
				local now = offer()
				return if now then now.n else 0
			end)
			local pays = Live.Map(function()
				local now = offer()
				return now ~= nil and stage.jar() >= now.stars
			end)
			Live.Effect(function()
				if key() > 0 then
					self:_put(what, peek(offer), pays)
				end
			end)
		end
		return nil
	end)
	self.stop = stop
	return self
end

function Spots:_at(what: string): CFrame
	local plank = self.stage.plank
	if what == "seat" then
		return plank:At(0.52)
	end
	local foot = self.stage.plot:PointToObjectSpace(plank:Foot())
	return self.stage.plot * CFrame.new(foot.X + 4, 0.05, Ranch.SEESAW.Z + 5.5 + 2 * plank:Scale())
end

-- Runs inside an effect: everything here goes when the offer changes.
function Spots:_put(what: string, offer: any, pays: () -> boolean)
	local ctx, UI = self.ctx, self.ctx.UI
	local Kit = ctx.World.Kit
	local scale = if what == "seat" then 0.62 else 1
	local thing = Kit:Put("toon/spot", self:_at(what), { scale = scale, parent = self.stage.plank.folder })
	local row =
		{ what = what, offer = offer, thing = thing, scale = scale, pays = pays, armed = false, t = 0 }
	self.rows[what] = row
	local anchor = Instance.new("Part")
	anchor.Name = "Price"
	anchor.Anchored = true
	anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = false, false, false
	anchor.Transparency = 1
	anchor.Size = Vector3.one * 0.1
	anchor.CFrame = self:_at(what)
	anchor.Parent = self.stage.plank.folder
	row.anchor = anchor
	Live.Cleanup(function()
		self.rows[what] = nil
		Kit:Drop(thing)
		anchor:Destroy()
	end)
	UI.Touch({
		At = anchor,
		Size = 5 * scale,
		Order = 1,
		Far = 110,
		Name = "Buy_" .. what,
		Icon = "star",
		Do = function()
			self:_want(row)
		end,
	})
	-- The tag is made anew when the jar can pay: only then it breathes. From afar it is only its picture.
	local wide = self.stage.signs:Add(anchor)
	Live.Effect(function()
		if UI.Hud.Current() ~= "ranch" then
			return
		end
		local can = pays()
		local breathes = can and self.stage.best() == what
		if not wide() then
			self.stage.signs:Round(anchor, ICONS[what], {
				Up = 3.4 * scale + 0.6,
				Kind = if can then "main" else "dark",
				Wants = breathes,
				Far = if can then 110 else 55,
			})
			return
		end
		UI.Bubble({
			At = anchor,
			Up = 3.4 * scale + 0.6,
			Kind = if can then "main" else "dark",
			Wants = breathes,
			Far = if can then 110 else 55,
			Size = Vector2.new(124, 44),
			Children = {
				UI.Icon(ICONS[what], { Size = 26, Position = UDim2.fromOffset(8, 9) }),
				UI.Icon("star", { Size = 20, Position = UDim2.fromOffset(38, 12) }),
				UI.Text({
					Text = Text.stars(offer.stars),
					Raw = true,
					Style = "head",
					On = if can then "main" else "dark",
					Align = "left",
					Position = UDim2.fromOffset(60, 6),
					Size = UDim2.fromOffset(60, 32),
				}),
			},
		})
	end)
end

function Spots:_want(row: any)
	if row.bought then
		return
	end
	if not peek(row.pays) then
		-- Not yet. The nest gives way under the finger and shows what is missing by staying empty.
		row.press = 1
		self.ctx.Stage.Sound:Play("squeak", { at = row.anchor.Position })
		return
	end
	row.bought = true
	self.stage.buy(row.offer)
end

-- The new place is there: light, stars, a thump that all small ones feel.
function Spots:Bang(offer: any)
	local row = self.rows[offer.what]
	local Stage = self.ctx.Stage
	local at = if row then row.anchor.Position else self:_at(offer.what).Position
	Stage.Sound:Play("unlock", { at = at })
	Stage.Fx:Burst("fever", at + Vector3.yAxis, { size = 1.3 })
	Stage.Fx:Burst("confetti", at, { size = 1.4 })
	Stage.Fx:Wave(at, { size = 1.2 })
	Stage.Camera:Kick({ fov = 5 })
	Stage.Buzz("heavy")
	Stage.Band:Hit("crash")
	self.stage.plank:Jolt(0.9)
	self.ctx.Critters.Thump(at, 0.7)
	for _, critter in self.ctx.Critters.Near(at, 30) do
		if not critter:Doing() then
			critter:Do("cheer", { seconds = 1 })
		end
	end
	if row then
		row.gone = true
	end
end

-- The server said no after all: the nest is back as if nothing had been.
function Spots:Back(offer: any)
	local row = self.rows[offer.what]
	if row then
		row.gone, row.bought, row.armed = nil, nil, false
	end
end

function Spots:Step(dt: number)
	self.wait -= dt
	local look = self.wait <= 0
	if look then
		self.wait = LOOK
	end
	for what, row in self.rows do
		row.t += dt
		row.press = math.max(0, (row.press or 0) - dt * 4)
		local at = self:_at(what)
		local sink = if row.gone then 6 else 0
		local bob = 0.08 * math.sin(row.t * math.pi) - 0.25 * math.sin(row.press * math.pi) - sink
		row.thing:PivotTo(at * CFrame.new(0, bob, 0))
		if look then
			row.anchor.CFrame = at * CFrame.new(0, 1 - sink, 0)
			self:_stand(row, at.Position)
		end
	end
end

-- Walked onto. Who stands on it when it appears has to leave it first: nobody buys by accident.
function Spots:_stand(row: any, at: Vector3)
	local character = self.ctx.Player.Character
	local root = character and character.PrimaryPart
	if not root or self.ctx.UI.Hud.Current() ~= "ranch" then
		return
	end
	local way = root.Position - at
	local near = Vector3.new(way.X, 0, way.Z).Magnitude < 2.6 and math.abs(way.Y) < 7
	if not near then
		row.armed = true
	elseif row.armed and peek(row.pays) then
		row.armed = false
		self:_want(row)
	end
end

function Spots:Destroy()
	self.stop()
end

return Spots
