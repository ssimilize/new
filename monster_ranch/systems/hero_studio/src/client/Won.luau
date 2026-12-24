--[[
	Won: something new to wear has come, from a Hill, a champion, a friend, a dream. A card with her own picture in it lies in the tray for
	a while; one tap, and she has it on, wherever she is. One after the other, and only when the tray is free and to be seen: in a
	fight or a film the card waits. Whoever leaves it lying finds the piece with a sparkle in the wardrobe.

		local won = Won.new(ctx, own)       own = the client module of HeroStudio
		won:Add({ path })
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local shared = ReplicatedStorage.Systems.HeroStudio
local Look = require(shared.Look)
local Rows = require(shared.Rows)
local Rules = require(shared.Rules)

local Cloth = require(script.Parent.Cloth)
local Photo = require(script.Parent.Photo)

local LIES = 9 -- seconds
local MOST = 3 -- cards that wait; of more only the last ones are shown
local WIDE, HIGH = 190, 82
local TELL = 0.25

local Won = {}
Won.__index = Won

function Won.new(ctx: any, own: any): any
	local self: any = setmetatable({ ctx = ctx, own = own, list = {}, clock = 0 }, Won)
	ctx:OnStep(function(dt: number)
		self:_step(dt)
	end, { name = "Won" })
	return self
end

function Won:Add(paths: { string })
	for _, path in paths do
		if Rows.ById[path] then
			table.insert(self.list, path)
		end
	end
	while #self.list > MOST do
		table.remove(self.list, 1)
	end
end

-- On, in its own colours, and everybody sees it.
function Won:_wear(path: string)
	local ctx = self.ctx
	local save, row = ctx.Store:Get("profile.HeroStudio"), Rows.ById[path]
	local look = Look.copy(Rules.look(save))
	look.wear[row.slot] = row.id
	if look.paint then
		look.paint[row.slot] = nil
	end
	self.own:Tried(path)
	self:_close()
	ctx.Stage.Sound:Play("unlock")
	ctx.Stage.Buzz("light")
	task.spawn(function()
		ctx.Net:Request("Save", { outfit = save.on, code = Look.code(look) })
	end)
end

function Won:_close()
	if self.away then
		self.away()
	end
	self.away = nil
end

function Won:_open(path: string)
	local ctx, row = self.ctx, Rows.ById[path]
	local UI = Cloth(ctx)
	local look = Rules.look(ctx.Store:Get("profile.HeroStudio"))
	self.left = LIES
	self.away = ctx:Get("Hud"):Put("tray", function()
		return UI.Card({
			Name = "Won",
			Pad = 0,
			Size = UDim2.fromOffset(WIDE, HIGH),
			Children = {
				UI.Make("Frame", {
					Name = "Wall",
					Position = UDim2.fromOffset(7, 7),
					Size = UDim2.fromOffset(62, HIGH - 14),
					BackgroundColor3 = Color3.fromRGB(158, 222, 206),
					ClipsDescendants = true,
					Children = {
						UI.Make("UICorner", { CornerRadius = UDim.new(0, 8) }),
						Photo.picture(UI, look, path),
					},
				}),
				UI.Text({
					Name = "What",
					Text = row.name,
					Style = "small",
					On = "paper",
					Align = "left",
					Position = UDim2.fromOffset(76, 5),
					Size = UDim2.fromOffset(WIDE - 82, 22),
					Wrap = false,
				}),
				UI.Button({
					Name = "PutOn",
					Text = "Put it on",
					Kind = "main",
					Width = WIDE - 84,
					Position = UDim2.fromOffset(76, 29),
					Do = function()
						self:_wear(path)
					end,
				}),
			},
		})
	end, {
		Back = function()
			self:_close()
		end,
	})
	ctx.Stage.Sound:Play("star")
end

function Won:_step(dt: number)
	if not self.away and #self.list == 0 then
		return
	end
	self.clock -= dt
	if self.clock > 0 then
		return
	end
	self.clock = TELL
	local ctx = self.ctx
	local Hud, save = ctx:Get("Hud"), ctx.Store:Get("profile.HeroStudio")
	if self.away then
		local gui = Hud:Find("tray")
		if not gui or gui.Name ~= "Won" then -- somebody else has the tray now
			self.away = nil
			return
		end
		-- Its time runs only while it can be seen.
		local at, screen = gui.AbsolutePosition, workspace.CurrentCamera.ViewportSize
		if at.Y < screen.Y then
			self.left -= TELL
		end
		if self.left <= 0 or self.own.Room then
			self:_close()
		end
	elseif Hud and save and save.first and self.own.Room == nil and not Hud:Find("tray") then
		local path = table.remove(self.list, 1)
		if Rules.owns(save, path) and Rules.look(save).wear[Rows.ById[path].slot] ~= Rows.ById[path].id then
			self:_open(path)
		end
	end
end

return Won
