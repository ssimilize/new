--!native
--[[
	Play: every cast that is to be seen now: shows, answers of the things, sounds, names of the wonders. It knows nothing of the server, so
	that a scene can film it on a bare field.

		local play = Play.new({ kit, stage, say = fn(text) -> text, height = fn(x, z) -> studs, hills = fn(land) -> { Vector3 },
			thing = fn(key) -> { recipe, x, z, size } | nil, root = fn(key) -> instance | nil,
			spot = fn(key) -> x, z, high | nil                 for keys that are no things of the land })
		play:Show(told, own?) -> cast        own = by this player: louder, never dropped
		play:Till(id, seconds)               it hangs so long from now
		play:Drop(cast)      play:Find(id) -> cast      play:Step(dt)      play:Count()      play:Clear()
		play:Room() -> boolean               one more pushes nobody out
]]

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Hear = require(ReplicatedStorage.Systems.Powers.Hear)
local Meetings = require(ReplicatedStorage.Systems.Powers.Meetings)
local Answers = require(script.Parent.Answers)
local Cast = require(script.Parent.Cast)
local Hand = require(script.Parent.Hand)
local Shows = require(script.Parent.Shows)
local Wonders = require(script.Parent.Wonders)

local MOST = 6

local Play = {}
Play.__index = Play

function Play.new(options: any): any
	local stage = options.stage
	local hand = Hand.new({ kit = options.kit, fx = stage.Fx, parent = options.parent })
	local self = setmetatable({
		stage = stage,
		hand = hand,
		say = options.say,
		thing = options.thing,
		list = {},
	}, Play)
	self.answers = Answers.new({
		hand = hand,
		stage = stage,
		kit = options.kit,
		thing = options.thing,
		root = options.root,
	})
	self.world = {
		hand = hand,
		stage = stage,
		height = options.height,
		hills = options.hills or function()
			return {}
		end,
		eye = function()
			return Workspace.CurrentCamera.CFrame.Position
		end,
		gaze = function()
			return Workspace.CurrentCamera.CFrame.LookVector
		end,
		spot = function(key)
			local row = options.thing(key)
			if row then
				return row.x, row.z, Big.SIZES[row.size + 1].studs
			end
			if options.spot then
				return options.spot(key)
			end
			return nil
		end,
	}
	return self
end

function Play:_wake(cast: any)
	local told = cast.told
	for _, hit in cast.hits do
		local row = self.thing(hit.key)
		if row then
			self.answers:Wake(hit.key, told.power, {
				after = Shows.when(told.size, hit.share) - cast.t,
				awake = told.awake,
				mine = told.size,
				theirs = row.size,
				colour = cast.colour,
				to = cast.from,
			})
		end
	end
end

function Play:Show(told: any, own: boolean?): any
	if #self.list >= MOST then -- the oldest that is not hers, and that only hangs
		for index, other in self.list do
			if not other.own then
				table.remove(self.list, index)
				other:Stop()
				break
			end
		end
	end
	local cast = Cast.new(self.world, told)
	cast.own = own == true
	table.insert(self.list, cast)
	if not told.ago then
		self:_wake(cast)
		if not told.quiet then
			self.stage.Sound:Play("power." .. told.power, {
				body = told.size,
				at = cast.from,
				volume = if cast.own then 1 else 0.7,
			})
		end
		if told.meet and Meetings.ById[told.meet] then
			for _, word in (if told.quiet then nil else Hear.of(told.meet, told.size)) or {} do
				self.stage.Sound:Play(word.name, {
					at = cast.from,
					delay = word.delay,
					pitch = word.pitch,
					volume = if cast.own then 0.8 else 0.5,
				})
			end
			self.stage.Fx:Pop(
				self.say(Meetings.ById[told.meet].name),
				cast.from + Vector3.new(0, cast.high * 0.5 + Wonders.size(told.size) * 3.4, 0), -- over its picture
				{ colour = cast.colour, size = 1 + told.size * 0.4, life = 2 }
			)
		end
	end
	return cast
end

-- The server's word to a cast that was shown at the touch. What it says otherwise wakes now.
function Play:Adopt(cast: any, told: any)
	local had = {}
	for _, hit in cast.hits do
		had[hit.key] = true
	end
	cast:Adopt(told)
	local all = cast.hits
	cast.hits = {}
	for _, hit in all do
		if not had[hit.key] then
			table.insert(cast.hits, hit)
		end
	end
	self:_wake(cast)
	cast.hits = all
end

function Play:Find(id: number): any
	for _, cast in self.list do
		if cast.id == id then
			return cast
		end
	end
	return nil
end

function Play:Till(id: number, seconds: number)
	local cast = self:Find(id)
	if cast and math.abs(cast.last - cast.t - seconds) > 0.5 then
		cast.last = cast.t + seconds
	end
end

function Play:Drop(cast: any)
	local index = table.find(self.list, cast)
	if index then
		table.remove(self.list, index)
		cast:Stop()
	end
end

function Play:Step(dt: number)
	local list = self.list
	for index = #list, 1, -1 do
		if not list[index]:Step(dt) then
			table.remove(list, index)
		end
	end
	self.answers:Step(dt, self.world.eye())
	self.hand:Step(dt)
end

function Play:Count(): number
	return #self.list
end

function Play:Room(): boolean
	return #self.list < MOST
end

function Play:Clear()
	for _, cast in self.list do
		cast:Stop()
	end
	table.clear(self.list)
	self.answers:Clear()
	self.hand:Clear()
end

return Play
