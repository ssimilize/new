--[[
	Lanterns: the ring of eight on the square of a land, two bowls in the middle: the small one with three lights, the great one with
	eight. A paw on one, and a lantern is lit for me; each ring won lets its flame grow. Over it: who plays, and what is next.

		local ring = Lanterns.new(ctx, land, x, z)         ring:Row(cup | nil)        a row of global.Folk.cups
		ring:Turn(n | nil, near)       the rule of the week: its picture hangs on every post, and whoever stands near reads it in one line
		ring:Bowl(3 | 8) -> Vector3       ring:Step(dt)     ring:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Folk.Config).CUP
local Turns = require(ReplicatedStorage.Systems.Folk.Turns)

local Face = require(script.Parent.Face)
local Me = require(script.Parent.Me)
local Thing = require(script.Parent.Thing)

type Any = any

local Lanterns = {}
Lanterns.__index = Lanterns

local LINE = 26 -- points of a row on the board: a face one can know
local WIDE = 220 -- points: the board without its rim
local HEAD, SHOWS = 106, 36 -- points for the rule over the names, as long as the others are awaited; so many of them for its picture
local BODIES = { 17, 23, 29, 35 } -- points: from the kitten to the hill
local HANGS, SIGN = 3.3, 1.05 -- the picture of the rule on a post: how high, how large
local WICK = 5.6 -- studs from the foot of a lantern to its flame
local BOWLS = { [3] = -5, [8] = 5 }
-- What a sash is for, as a picture.
local SASHES = { cup = "trophy", quick = "bolt", long = "clock", dance = "note", brave = "heart" }

function Lanterns.new(ctx: Any, land: string, x: number, z: number): Any
	local folder = Instance.new("Folder")
	folder.Name = "Folk_lanterns"
	folder.Parent = workspace
	local Kit = ctx.World.Kit
	local self = setmetatable({
		Land = land,
		Middle = Vector3.new(x, Me.floor(ctx, x, z), z),
		_ctx = ctx,
		_folder = folder,
		_posts = {},
		_hooks = {},
		_signs = {},
		_bowls = {},
		_row = nil,
		_time = 0,
	}, Lanterns) :: Any
	for index = 1, Config.MOST do
		local a = (index - 0.5) / Config.MOST * math.pi * 2
		local px, pz = x + math.cos(a) * Config.RING, z + math.sin(a) * Config.RING
		local at = CFrame.new(px, Me.floor(ctx, px, pz), pz) * CFrame.Angles(0, -a, 0)
		Kit:Put("folk/lantern", at, { parent = folder, shadow = true, scale = 1.25 })
		local flame = Thing.new(Kit, "folk/flame", folder)
		self._hooks[index] = at
		self._posts[index] = { at = at * CFrame.new(0, WICK * 1.25, 0), flame = flame, k = 0, want = 0 }
	end
	-- The lights in the bowls shine on the square when it is dark, warmer with every lantern that burns.
	local glow = Instance.new("Part")
	glow.Name = "Glow"
	glow.Anchored, glow.CanCollide, glow.CanQuery, glow.CanTouch = true, false, false, false
	glow.Transparency, glow.Size, glow.Position = 1, Vector3.one, self.Middle + Vector3.new(0, 5, 0)
	glow.Parent = folder
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = Color3.fromRGB(255, 205, 128), 44, 0
	light.Parent = glow
	self._light = light
	for lights, side in BOWLS do
		local at = CFrame.new(x + side, Me.floor(ctx, x + side, z), z)
		local bowl = Thing.new(Kit, "folk/bowl_" .. lights, folder, { shadow = true })
		self._bowls[lights] = { at = at, thing = bowl, x = 0, v = 0 }
	end
	return self
end

function Lanterns:Bowl(lights: number): Vector3
	return self._bowls[lights].at.Position + Vector3.new(0, 2, 0)
end

-- My paw is in it.
function Lanterns:Press(lights: number)
	self._bowls[lights].v -= 5
	self._ctx.Stage.Sound:Play("ding", { at = self:Bowl(lights) })
end

local function order(row: Any): { Any }
	local list = {}
	for key, one in row.who do
		table.insert(list, { key = key, one = one })
	end
	table.sort(list, function(a, b)
		return if a.one.wins == b.one.wins then a.key < b.key else a.one.wins > b.one.wins
	end)
	return list
end

-- The rule of the week: acted out by the silhouettes of whom she rides, for whoever does not read, and in one line.
function Lanterns:_rule(order: number): Any
	local UI, turn = self._ctx.UI, Turns.List[self._turn]
	local Hud = self._ctx:Get("Hud")
	local lead = Hud and Hud.Lead and Hud:Lead()
	local shows = {}
	for index, what in turn.shows do
		local size = tonumber(string.sub(what, 1, 1))
		shows[index] = if not size
			then UI.Icon(what, { Size = if what == "arrowRight" then 16 else 26, LayoutOrder = index })
			elseif Hud and Hud.Kit then Hud.Kit.Outline({
				Line = lead and lead.line or "staticat",
				Form = size,
				Size = BODIES[size],
				State = if string.sub(what, 2) == "-" then "no" else "now",
				LayoutOrder = index,
			})
			else UI.Icon("paw", { Size = BODIES[size], LayoutOrder = index })
	end
	return UI.Column({
		LayoutOrder = order,
		Gap = 2,
		Size = UDim2.fromOffset(WIDE, HEAD - 4),
		Children = {
			UI.Row({
				Name = "Rule",
				LayoutOrder = 1,
				Gap = 4,
				Align = "center",
				Size = UDim2.fromOffset(WIDE, SHOWS),
				Children = shows,
			}),
			UI.Text({
				LayoutOrder = 2,
				Text = turn.says,
				Style = "body",
				Size = UDim2.fromOffset(WIDE, HEAD - SHOWS - 6),
				Wrap = true,
				On = "dark",
			}),
		},
	})
end

function Lanterns:Turn(n: number?, near: boolean)
	local row = self._row
	n = if row then row.law or nil else n -- a cup keeps the rule under which it was opened
	if n ~= self._turn then
		self._turn, self._sign = n, false
		for _, sign in self._signs do
			self._ctx.World.Kit:Drop(sign)
		end
		self._signs = {}
		for index, hook in if n then self._hooks else {} do
			-- By turns to the outside and to the middle, so that it is read from everywhere.
			local side = if index % 2 == 0 then 1 else -1
			self._signs[index] = self._ctx.World.Kit:Put(
				Turns.patch(n :: number),
				hook * CFrame.new(side * 0.42, HANGS, 0) * CFrame.Angles(0, side * math.pi / 2, 0),
				{ parent = self._folder, scale = SIGN }
			)
		end
	end
	local says = near and n ~= nil and row == nil
	if says and not self._says then
		self._says = self._ctx.UI.Mount(nil, function()
			return self._ctx.UI.Bubble({
				At = self.Middle + Vector3.new(0, 7, 0),
				Up = 1,
				Size = Vector2.new(WIDE + 24, HEAD + 14),
				Children = { self:_rule(1) },
			})
		end)
	elseif self._says and not says then
		self._says()
		self._says = nil
	end
end

-- Written anew when something changes: a few times in a round.
function Lanterns:_board(row: Any)
	local ctx = self._ctx
	local UI = ctx.UI
	local mine = "u" .. ctx.Player.UserId
	local rows = order(row)
	return UI.Mount(nil, function()
		local lines = {}
		local rule = row.phase == "gather" and self._turn ~= nil
		if rule then
			table.insert(lines, self:_rule(0))
		end
		for index, one in rows do
			local who = one.one
			local cells = {
				UI.Icon(if who.sash then SASHES[who.sash] else "paw", {
					Size = 19,
					LayoutOrder = 1,
					Shadow = who.out,
				}),
				UI.Text({
					LayoutOrder = 3,
					Raw = one.key ~= mine,
					Text = if one.key == mine then "You" else who.name, -- "" of another player: her face says it
					Style = if one.key == mine then "head" else "body",
					Size = UDim2.fromOffset(if who.user then WIDE - 60 - LINE - 5 else WIDE - 60, 20),
					Align = "left",
					On = "dark",
				}),
				UI.Text({
					LayoutOrder = 4,
					Raw = true,
					Size = UDim2.fromOffset(28, 20),
					Text = tostring(who.wins),
					Style = "head",
					On = "dark",
				}),
			}
			if who.user then
				table.insert(cells, Face.of(ctx, who.user, { Size = LINE - 1, LayoutOrder = 2 }))
			end
			table.insert(
				lines,
				UI.Row({
					LayoutOrder = index,
					Gap = 6,
					Size = UDim2.fromOffset(WIDE, LINE - 1),
					Children = cells,
				})
			)
		end
		return UI.Bubble({
			At = self.Middle + Vector3.new(0, 9, 0),
			Up = 1,
			Size = Vector2.new(WIDE + 24, 26 + #rows * LINE + (if rule then HEAD else 0)),
			Children = {
				UI.Column({
					Gap = 1,
					Position = UDim2.fromOffset(0, 6),
					Size = UDim2.new(1, 0, 1, -6),
					Children = lines,
				}),
			},
		})
	end)
end

function Lanterns:Row(row: any)
	row = row or nil
	local ctx, was = self._ctx, self._row
	if row == was and row == nil then
		return
	end
	self._row = row
	local lit = 0
	if row then
		for index, one in order(row) do
			lit = index
			if self._posts[index] then
				-- One flame each, larger with every ring won.
				self._posts[index].want = if one.one.out then 0.35 else 1 + one.one.wins * 0.22
			end
		end
	end
	for index = lit + 1, #self._posts do
		self._posts[index].want = 0
	end
	local sign = nil
	if row then
		sign = tostring(row.phase == "gather") .. tostring(row.law)
		for _, one in order(row) do
			sign ..= one.key .. one.one.wins .. tostring(one.one.sash) .. tostring(one.one.out)
		end
	end
	if sign ~= self._sign then
		self._sign = sign
		if self._stop then
			self._stop()
			self._stop = nil
		end
		if row then
			self._stop = self:_board(row)
		end
	end
	local phase = row and row.phase
	if phase ~= self._phase then
		self._phase = phase
		if phase == "play" then
			ctx.Stage.Sound:Play("bell", { at = self.Middle })
		elseif phase == "over" then
			ctx.Stage.Sound:Play("fanfare", { at = self.Middle })
			ctx.Stage.Fx:Burst("confetti", self.Middle + Vector3.new(0, 8, 0), { size = 2.5 })
		end
	end
end

function Lanterns:Step(dt: number)
	self._time += dt
	local t = self._time
	local row = self._row
	-- While others are awaited the lanterns that are still dark blink one after the other: there is room.
	local wait = row and row.phase == "gather"
	local burn = 0
	for index, post in self._posts do
		burn += post.k
		local want = post.want
		if want == 0 and wait and math.floor(t * 4) % #self._posts == index - 1 then
			want = 0.45
		end
		post.k += (want - post.k) * (1 - math.exp(-dt * 8))
		local k = post.k * 1.5
		local tall = 1 + 0.13 * math.sin(t * 9 + index * 2) + 0.06 * math.sin(t * 23 + index)
		post.flame:Show(k > 0.04)
		if k > 0.04 then
			post.flame:At(post.at, k, Vector3.new(1, tall, 1))
		end
	end
	self._light.Brightness = Me.dark(self._ctx) * (0.8 + 0.16 * burn)
	local step = math.min(dt, 1 / 30)
	for lights, bowl in self._bowls do
		bowl.v += (-bowl.x * 210 - bowl.v * 11) * step
		bowl.x += bowl.v * step
		local mine = row and row.cup == lights
		local breath = if mine then 0.04 * math.sin(t * 5) else 0
		bowl.thing:At(
			bowl.at,
			1.3,
			Vector3.new(1 - (bowl.x + breath) * 0.4, 1 + bowl.x + breath, 1 - (bowl.x + breath) * 0.4)
		)
	end
end

function Lanterns:Destroy()
	if self._says then
		self._says()
	end
	for _, sign in self._signs do
		self._ctx.World.Kit:Drop(sign)
	end
	if self._stop then
		self._stop()
	end
	for _, post in self._posts do
		post.flame:Destroy()
	end
	for _, bowl in self._bowls do
		bowl.thing:Destroy()
	end
	self._folder:Destroy()
end

return Lanterns
