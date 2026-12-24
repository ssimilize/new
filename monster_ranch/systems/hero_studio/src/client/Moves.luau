--[[
	Moves: she dances where she stands. A tap on the own hero opens a strip at the lower edge: what she holds (she uses it), her
	dances, her poses, her awakening, a camera and the way into the studio. A tap shows it, everybody around sees it; the same one again, or walking
	on, ends it. A tap on somebody else's hero says hello, or joins in when that one dances: dances may be borrowed for that.

	In the open world the strip lies in the tray of systems/hud, 190 wide, and only while it is open. There she rides nearly always:
	her arms, back and head do the dance, her legs go on riding. The tap on herself belongs to the wheel of feelings (systems/hero),
	and its middle calls Toggle.

		local moves = Moves.new(ctx)
		moves:Start(wild)          once, when all systems are there
		moves.Open                 Live: is the strip there?
		moves:Toggle()             opens or closes it, on foot and on a monster
		moves:Show(path)           "dance/paws", "pose/star", "awakening/..", or "none"
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)
local shared = ReplicatedStorage.Systems.HeroStudio
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)

local Cloth = require(script.Parent.Cloth)

local WIDTH, CELL = 330, 50
local KINDS = { { "dance", "note" }, { "pose", "pose" } }
local TRAY = 190 -- what the lower middle of a phone has between two thumbs
local STAYS = 14 -- seconds the strip stays when nobody touches it

-- What it says now, without listening to it.
local function peek(live: any): any
	return Live.Untrack(function()
		return live()
	end)
end

local Moves = {}
Moves.__index = Moves

function Moves.new(ctx: any): any
	local self: any = setmetatable({
		ctx = ctx,
		Open = Live.Value(false),
		Kind = Live.Value("dance"),
		Now = Live.Value("none"),
		Said = Live.Value(nil :: any),
		left = 0,
		touches = {},
	}, Moves)
	ctx:OnStep(function(dt)
		self:_step(dt)
	end, { name = "Moves", hz = 6 })
	return self
end

function Moves:Start(wild: boolean)
	self.wild = wild
	if not wild then
		self.ctx.Bin:Add(self:_strip())
	end
end

function Moves:_open(on: boolean)
	if peek(self.Open) == on then
		return
	end
	self.Open(on)
	if self.tray then
		self.tray()
		self.tray = nil
	end
	local Hud = self.wild and self.ctx:Get("Hud")
	if on and Hud then
		self.tray = Hud:Put("tray", function()
			return self:_tray()
		end, {
			Back = function()
				self:_open(false)
			end,
		})
	end
end

function Moves:Show(path: string)
	local ctx = self.ctx
	local heroes = ctx:Get("Hero")
	if path == peek(self.Now) then
		path = "none"
	end
	if not heroes or not heroes:Move(path) then
		return
	end
	local row = Rows.ById[path]
	local uses = row ~= nil and (row.slot == "hand" or row.slot == "friend") -- done as soon as it is begun, and as often as one likes
	self.Now(if uses then "none" else path)
	self.left = STAYS
	self.Said(row and row.name or nil)
	ctx.Stage.Sound:Play(if uses then row.sound or "pop" elseif row then "pop" else "tap")
	if row and row.slot == "awakening" then
		self:_open(false)
	end
	task.spawn(function()
		local fine, answer = ctx.Net:Request("Move", { path = path })
		if not fine and type(answer) == "string" and answer ~= "TooFast" then
			Cloth(ctx).Toast({ Text = answer, Icon = "hanger", Kind = "info" })
		end
	end)
end

-- Hers, what she has put on first.
function Moves:_mine(): () -> { any }
	local save = self.ctx:Use("profile.HeroStudio")
	return function()
		local now, kind = save(), self.Kind()
		local out = {}
		if not now then
			return out
		end
		local worn = Rules.look(now).wear
		for _, row in Rows.Slot[kind] do
			if Rules.owns(now, row.path) then
				table.insert(out, if worn[kind] == row.id then 1 else #out + 1, row)
			end
		end
		local special = worn.awakening and Rows.ById["awakening/" .. worn.awakening]
		if special and kind == "pose" then
			table.insert(out, 1, special)
		end
		for _, slot in { "friend", "hand" } do
			local thing = worn[slot] and Rows.ById[slot .. "/" .. worn[slot]]
			if thing then
				table.insert(out, 1, thing)
			end
		end
		return out
	end
end

-- In the open world: two rows of cloth between the thumbs. Above, dances or poses; below, hers, to pull to the side.
function Moves:_tray(): any
	local UI = Cloth(self.ctx)
	return UI.Make("Frame", {
		Name = "Moves",
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(TRAY, 100),
		Children = {
			UI.Tabs({
				Name = "Kinds",
				Tabs = { { id = "dance", text = "Dances" }, { id = "pose", text = "Poses" } },
				Value = self.Kind,
				Wide = TRAY,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
			}),
			UI.List({
				Name = "List",
				Items = self:_mine(),
				Key = function(row)
					return row.path
				end,
				Across = true,
				Cell = Vector2.new(CELL, 50),
				Position = UDim2.fromOffset(0, 50),
				Size = UDim2.fromOffset(TRAY, 50),
				Build = function(_, path)
					local row = Rows.ById[path]
					return UI.Round({
						Name = "Move_" .. row.slot .. "_" .. row.id,
						Icon = if row.slot == "awakening" then "bolt" else row.icon,
						Size = 44,
						Kind = function()
							return if self.Now() == path then "main" else "soft"
						end,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Do = function()
							self:Show(path)
						end,
					})
				end,
			}),
		},
	})
end

function Moves:_strip(): any
	local ctx, UI = self.ctx, self.ctx.UI
	return UI.Hud:Add({
		id = "hero_moves",
		slot = "bottom",
		order = 3,
		modes = { "ranch" },
		build = function()
			local list = self:_mine()
			return UI.Make("Frame", {
				Name = "Moves",
				BackgroundTransparency = 1,
				Size = function()
					return if self.Open() then UDim2.fromOffset(WIDTH, 84) else UDim2.fromOffset(0, 0)
				end,
				Visible = self.Open,
				Children = function()
					if not self.Open() then
						return nil
					end
					local kinds = {}
					for i, kind in KINDS do
						kinds[i] = UI.Round({
							Name = "Moves_" .. kind[1],
							Icon = kind[2],
							Size = 40,
							Kind = function()
								return if self.Kind() == kind[1] then "good" else "plain"
							end,
							Position = UDim2.fromOffset((i - 1) * 44 + 4, 34),
							Do = function()
								self.left = STAYS
								self.Kind(kind[1])
								ctx.Stage.Sound:Play("page")
							end,
						})
					end
					return {
						UI.Text({
							Text = function()
								return self.Said() or "Dance with me!"
							end,
							Style = "body",
							On = "sky",
							Position = UDim2.fromOffset(0, 0),
							Size = UDim2.new(1, 0, 0, 22),
						}),
						UI.Card({
							Name = "Strip",
							Kind = "dark",
							Pad = 0,
							Position = UDim2.fromOffset(0, 26),
							Size = UDim2.fromOffset(WIDTH, 58),
							Children = {
								kinds,
								UI.List({
									Name = "List",
									Items = list,
									Key = function(row)
										return row.path
									end,
									Across = true,
									Cell = Vector2.new(CELL, 50),
									Position = UDim2.fromOffset(96, 4),
									Size = UDim2.new(1, -144, 1, -8),
									Build = function(_, path)
										local row = Rows.ById[path]
										return UI.Round({
											Name = "Move_" .. row.slot .. "_" .. row.id,
											Icon = if row.slot == "awakening" then "bolt" else row.icon,
											Size = 44,
											Kind = function()
												return if self.Now() == path
													then "main"
													elseif
														row.slot == "awakening"
														or row.slot == "hand"
														or row.slot == "friend"
													then "good"
													else "soft"
											end,
											AnchorPoint = Vector2.new(0.5, 0.5),
											Position = UDim2.fromScale(0.5, 0.5),
											Do = function()
												self:Show(path)
											end,
										})
									end,
								}),
								UI.Round({
									Name = "MovesPhoto",
									Icon = "camera",
									Size = 40,
									Kind = "soft",
									AnchorPoint = Vector2.new(1, 0),
									Position = UDim2.new(1, -5, 0, 9),
									Do = function()
										self.Open(false)
										ctx:Get("HeroStudio"):Photo()
									end,
								}),
							},
						}),
					}
				end,
			})
		end,
	})
end

function Moves:Toggle()
	local open = not peek(self.Open)
	self:_open(open)
	self.left = STAYS
	self.Said(nil)
	self.ctx.Stage.Sound:Play(if open then "open" else "close")
	local mine = self.ctx:Get("Hero"):Of()
	if open and mine then
		mine.Mind:React("yes")
	end
end

-- Somebody else: hello, or the same dance beside each other.
function Moves:_meet(walker: any)
	local dance = walker:Dancing()
	if dance then
		if peek(self.Now) ~= "dance/" .. dance then
			self:Show("dance/" .. dance)
		end
	else
		self:Show("pose/wave")
	end
	local mine = self.ctx:Get("Hero"):Of()
	if mine then
		mine.Mind:Notice(function()
			return if walker.Hero._gone then nil else walker.Hero:Head().Position
		end, 3, 0.8)
	end
end

function Moves:_step(dt: number)
	local ctx = self.ctx
	local heroes = ctx:Get("Hero")
	if not heroes then
		return
	end
	local mine = heroes:Of()
	-- Whoever walks on has done with it.
	local now = peek(self.Now)
	if now ~= "none" and (not mine or not mine:Shows()) then
		self.Now("none")
		if string.sub(now, 1, 6) == "dance/" then
			task.spawn(function()
				ctx.Net:Request("Move", { path = "none" })
			end)
		end
	end
	if peek(self.Open) then
		self.left -= if self.wild or peek(self.Now) == "none" then dt else 0
		local stays = mine and (self.wild or mine.Doing == "stand" or mine:Shows())
		if not stays or self.left <= 0 then
			self:_open(false)
		end
	end
	for walker, stop in self.touches do
		if walker.Hero._gone then
			self.touches[walker] = nil
			stop()
		end
	end
	for _, walker in heroes:All() do
		local own = walker == mine
		if not self.touches[walker] and not (own and self.wild) then
			self.touches[walker] = ctx.UI.Touch({
				Name = if own then "Hero_me" else "Hero_other",
				At = function()
					return if walker.Hero._gone or not walker.Hero:Ready()
						then nil
						else walker.Hero:Middle().Position
				end,
				Size = 3.6,
				Order = -1,
				Far = 60,
				On = function()
					return walker:Standing() or self.wild and walker:Riding()
				end,
				Do = function()
					if own then
						self:Toggle()
					else
						self:_meet(walker)
					end
				end,
			})
		end
	end
end

return Moves
