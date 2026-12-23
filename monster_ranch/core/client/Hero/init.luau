--!native
--[[
	Hero: the player's own character on the screen.

		local hero = Hero.New({ look, parent?, detail?, own? })
		hero:Place(cframe)          feet; looks along -Z
		hero:Pose(name, share?)     blends by itself
		hero:Step(dt)
		hero:Destroy()
]]

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Figure = require(ReplicatedStorage.Packages.Wear.Figure)
local Make = require(script.Make)

type Any = any

local Hero = {}
Hero.__index = Hero

function Hero.New(options: Any): Any
	local model = Instance.new("Model")
	model.Name = "Hero"
	local self = setmetatable({
		Model = model,
		Foot = Figure.FOOT,
		Height = Figure.HEIGHT,
		Joints = Figure.JOINTS,
		Index = Figure.INDEX,
		CFrames = Figure.rest(),
		_angles = {},
		_place = CFrame.new(),
		_parts = {},
		_cframes = {},
		_groups = {},
		_bones = {},
	}, Hero)
	local template = Make.get(options.look, function() end)
	self.Triangles, self.Pieces = template.triangles, template.pieces
	for i, group in template.groups do
		local part = template.parts[i]:Clone()
		self._parts[i], self._groups[i] = part, group
		local bones = {}
		for n, id in group.bones do
			bones[n] = { bone = part:FindFirstChild("b" .. id), id = id, at = group.at[n] }
		end
		self._bones[i] = bones
		part.Parent = model
	end
	model.Parent = options.parent or Workspace
	return self
end

function Hero:Angles(angles: Any)
	self._angles = angles
end

function Hero:Place(cframe: CFrame)
	self._place = cframe
	local out = self.CFrames
	Figure.solve(cframe * CFrame.new(0, self.Foot, 0), self._angles, out)
	for i, group in self._groups do
		local home = Figure.warp(out, CFrame.identity, Figure.INDEX[group.home])
		self._cframes[i] = home * CFrame.new(group.centre)
		local back = home:Inverse()
		for _, one in self._bones[i] do
			local own = Figure.warp(out, back, one.id)
			one.bone.Transform = CFrame.new(-one.at) * own * CFrame.new(one.at)
		end
	end
	Workspace:BulkMoveTo(self._parts, self._cframes, Enum.BulkMoveMode.FireCFrameChanged)
end

function Hero:Destroy()
	self.Model:Destroy()
end

return Hero
