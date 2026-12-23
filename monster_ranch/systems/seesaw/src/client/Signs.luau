--[[
	Signs: of all signs around the seesaw only one speaks: the nearest to the player. The others are one round picture, so
	they never lie over each other, on a small phone least of all.

		local signs = Signs.new(ctx)
		local wide = signs:Add(part)      a live boolean: this one is the nearest. Inside a scope; it leaves with it
		signs:Round(part, icon, props)    a bubble that is only a picture; props as for UI.Bubble
		signs:Step(dt)
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Live = require(ReplicatedStorage.Packages.Live)

local LOOK = 0.2 -- seconds between looks at where the player stands
local REACH = 42 -- further away nobody reads: then all of them are round
local LEAD = 3 -- so much nearer another one has to be, or they flicker

local Signs = {}
Signs.__index = Signs

function Signs.new(ctx: any): any
	return setmetatable({ ctx = ctx, rows = {}, wait = 0 }, Signs)
end

function Signs:Add(part: any): () -> boolean
	local row = { part = part, wide = Live.Value(false) }
	table.insert(self.rows, row)
	self.wait = 0
	Live.Cleanup(function()
		table.remove(self.rows, table.find(self.rows, row))
	end)
	return row.wide
end

function Signs:Round(part: any, icon: string, props: any?): any
	local all = {
		At = part,
		Size = Vector2.new(46, 44),
		Children = self.ctx.UI.Icon(icon, {
			Size = 30,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
		}),
	}
	for key, value in props or {} do
		all[key] = value
	end
	return self.ctx.UI.Bubble(all)
end

function Signs:Step(dt: number)
	self.wait -= dt
	if self.wait > 0 then
		return
	end
	self.wait = LOOK
	local character = self.ctx.Player.Character
	local root = character and character.PrimaryPart
	local best, least
	if root then
		local me = root.Position
		for _, row in self.rows do
			local way = row.part.Position - me
			local far = math.sqrt(way.X * way.X + way.Z * way.Z)
			if row == self.now then
				far -= LEAD
			end
			if far < REACH and (not least or far < least) then
				best, least = row, far
			end
		end
	end
	if best ~= self.now then
		self.now = best
		for _, row in self.rows do
			row.wide(row == best)
		end
	end
end

return Signs
