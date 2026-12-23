--[[
	Guide: a pet shows the way. She runs there, sits down beside it, looks at the player and waves now and then; over her a
	bubble with a picture. Never in the way: she is given back the moment a launch begins or somebody needs her.

		local guide = Guide.new(ctx, { line, at = Vector3, towards = Vector3?, icon = "feather"?, tap = fn? })   nil: she is busy
		guide:Step(dt)    guide.Sits      seconds she has sat there
		guide:Destroy()   she goes back to her day
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)

local WHO = "Opening"
local WAVE = 3.4 -- seconds between two waves

local Guide = {}
Guide.__index = Guide

function Guide.new(ctx: any, options: any): any
	local Pets = ctx:Get("Pets")
	local body = Pets and Pets:Borrow(options.line, WHO)
	if not body then
		return nil
	end
	local self = setmetatable({ ctx = ctx, options = options, body = body, Sits = 0, wave = 1 }, Guide) :: any
	body:Mood("happy")
	body:WalkTo(options.at, { speed = 16 }):Then(function(walk)
		if not walk.Cut and not self.gone and not body.gone then
			self:_arrive()
		end
	end)
	return self
end

function Guide:_player(): any
	local character = self.ctx.Player.Character
	return character and character.PrimaryPart
end

function Guide:_arrive()
	local ctx, body, options = self.ctx, self.body, self.options
	local UI = ctx.UI
	self.there = true
	local player = self:_player()
	body:Face(player)
	body:LookAt(player)
	body:Do("sit")
	ctx.Stage.Sound:Play("squeak", { at = body.place.Position, volume = 0.7 })
	local _, stop = Live.Scope(function()
		if options.icon then
			UI.Bubble({
				At = body:Anchor("head"),
				Up = 1.4 + body.height * 0.25,
				Size = Vector2.new(64, 60),
				Children = {
					UI.Icon(options.icon, {
						Size = 44,
						Position = UDim2.fromScale(0.5, 0.5),
						AnchorPoint = Vector2.new(0.5, 0.5),
					}),
				},
			})
		end
		if options.tap then
			UI.Touch({
				Name = "Guide",
				At = function()
					return body.place.Position + Vector3.new(0, body.height * 0.8, 0)
				end,
				Size = math.max(5, body.height * 1.6),
				Order = 2,
				Near = 30,
				Icon = options.icon,
				Do = options.tap,
				Press = function(on)
					if on then
						body:Squash(0.12)
					end
				end,
			})
		end
		return nil
	end)
	self.stop = stop
end

function Guide:Step(dt: number)
	if self.gone or not self.there then
		return
	end
	self.Sits += dt
	self.wave -= dt
	if self.wave <= 0 then
		self.wave = WAVE
		self.turn = not self.turn
		-- Now at the thing, now at the player: that is how a dog asks for a door.
		self.body:LookAt(if self.turn and self.options.towards then self.options.towards else self:_player())
		self.body:Do("wave")
	end
end

function Guide:Destroy()
	if self.gone then
		return
	end
	self.gone = true
	if self.stop then
		self.stop()
	end
	local Pets = self.ctx:Get("Pets")
	if Pets then
		Pets:GiveBack(self.options.line)
	end
end

return Guide
