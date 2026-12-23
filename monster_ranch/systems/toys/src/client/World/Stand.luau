--[[
	Stand: an own pet as a model, with a hat on, and two arrows for another pet.
		Stand(ctx, { Line = Live.Value(line or false), Hat = function() -> id or nil, Size, Position, Tall, Zoom }) -> frame
		Stand.lines(ctx) -> the own pets, the heaviest first
	`Hat` is read live: another hat goes on, she is squeezed a little and looks proud.
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Live = require(replicated.Packages.Live)

local Hats = require(script.Parent.Hats)

local Stand = {}

function Stand.lines(ctx: any): { string }
	local list = {}
	for line, pet in ctx.Store:Get("profile.Pets.pets") or {} do
		if Lines.ById[line] then
			table.insert(list, { line = line, eaten = pet.eaten or 0 })
		end
	end
	table.sort(list, function(a, b)
		return if a.eaten == b.eaten then a.line < b.line else a.eaten > b.eaten
	end)
	local out = {}
	for index, one in list do
		out[index] = one.line
	end
	return out
end

local function portrait(ctx: any, props: any): any
	local line = props.Line()
	if not line then
		return nil
	end
	return Live.Untrack(function()
		local pet = (ctx.Store:Get("profile.Pets.pets") or {})[line]
		if not pet then
			return nil
		end
		local kg = Laws.kg(pet.eaten or 0, pet.rank)
		local frame, critter =
			ctx.Critters.Portrait(line, Laws.form(kg), { coat = pet.coat or nil, zoom = props.Zoom or 0.8 })
		frame.Name = "Model"
		local off: any = nil
		Live.Effect(function()
			local id = props.Hat()
			Live.Untrack(function()
				if off then
					off()
					off = nil
					critter:Squash(0.12)
				end
				if id then
					off = Hats.put(ctx, critter, id)
					critter:Do("proud")
				end
			end)
		end)
		Live.Scope(function()
			Live.Cleanup(function()
				if off then
					off()
				end
				frame:Destroy()
			end)
		end)
		return frame
	end)
end

local function new(_, ctx: any, props: any): any
	local UI = ctx.UI
	local function step(by: number)
		local list = Stand.lines(ctx)
		local index = table.find(list, props.Line()) or 1
		props.Line(list[(index - 1 + by) % #list + 1] or false)
		ctx.Stage.Sound:Play("page")
	end
	return UI.Make("Frame", {
		Name = "Stand",
		BackgroundTransparency = 1,
		Size = props.Size,
		Position = props.Position,
		Children = {
			UI.Make("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, props.Tall or 150),
				Children = function()
					return portrait(ctx, props)
				end,
			}),
			UI.Round({
				Name = "HatBack",
				Icon = "arrowLeft",
				Size = 46,
				Position = UDim2.new(0, 0, 1, -50),
				Do = function()
					step(-1)
				end,
			}),
			UI.Round({
				Name = "HatNext",
				Icon = "arrowRight",
				Size = 46,
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 1, -50),
				Do = function()
					step(1)
				end,
			}),
		},
	})
end

return setmetatable(Stand, { __call = new })
