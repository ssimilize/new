--[[
	Others: friends on their giants. Where she walks comes as Rides.Walked; she goes there on her own legs, and whoever
	rides her is set on her head on this phone, so nobody ever floats beside a head.

		local others = Others.new(world)
		others:Sync(riders)       from global.Rides.riders
		others:Walked(news)       others:Did(news)       others:Step(dt)
		others:Near(at) -> user?, mount?      a friend on a giant with a free seat beside me
		others:Mount(user)        others:Destroy()
]]

local replicated = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Laws = require(replicated.Content.Laws)
local Sky = require(replicated.Content.Sky)
local Config = require(replicated.Systems.Rides.Config)
local Rules = require(replicated.Systems.Rides.Rules)

local Mount = require(script.Parent.Mount)

local Others = {}
Others.__index = Others

local MOST = 4 -- bodies
local FAR = 280
local APART = 0.25 -- seconds between two new bodies: building one takes a moment of a frame
local AHEAD = 0.9 -- of the last step

function Others.new(world: any)
	return setmetatable({ world = world, rows = {}, held = {}, newIn = 0 }, Others)
end

local function rootOf(user: number): any
	local player = Players:GetPlayerByUserId(user)
	local character = player and player.Character
	return character and character.PrimaryPart, character and character:FindFirstChildOfClass("Humanoid")
end

function Others:Sync(riders: { [string]: any })
	local me = self.world.ctx.Player.UserId
	for who, row in self.rows do
		local now = riders[who]
		if not now or now.line ~= row.data.line then
			if row.mount then
				row.mount:Destroy()
			end
			self.rows[who] = nil
		end
	end
	for who, data in riders do
		local row = self.rows[who]
		if data.user ~= me then
			if not row then
				local at
				if data.x then
					at = CFrame.new(data.x / 10, 0, data.z / 10) * CFrame.Angles(0, data.r / 100, 0)
				else
					local root = rootOf(data.user)
					local from = root and root.Position or Sky.plot(1).Position
					at = CFrame.new(from.X, 0, from.Z)
				end
				row = { data = data, to = at, late = 0 }
				self.rows[who] = row
			end
			if row.mount and data.nap ~= row.mount.asleep then
				row.mount:Do(if data.nap then "nap" else "wake")
			end
			if row.mount and data.kg ~= row.data.kg then
				row.mount.Body:Grow(data.kg, 1)
			end
			row.data = data
		end
	end
end

function Others:Walked(news: any)
	local row = self.rows["u" .. news.user]
	if row then
		-- She is already a little further on when I hear of it.
		local before = row.to.Position
		row.to = CFrame.new(news.x / 10, 0, news.z / 10) * CFrame.Angles(0, news.r / 100, 0)
		row.still = news.still
		local gone = row.to.Position - before
		if not news.still and gone.Magnitude < 20 then
			row.to += gone * AHEAD
		end
	end
end

function Others:Did(news: any)
	local row = self.rows["u" .. news.user]
	if row and row.mount then
		row.mount:Do(news.kind, if news.kind == "hop" then row.way else nil)
	end
end

function Others:Mount(user: number): any
	local row = self.rows["u" .. user]
	return row and row.mount
end

function Others:Near(at: Vector3): (number?, any)
	local best, who, mount = math.huge, nil, nil
	for _, row in self.rows do
		if row.mount and not row.data.with then
			local far = (row.mount.Body.place.Position - at).Magnitude
			if far < row.mount.Body.height * 0.6 + 10 and far < best then
				best, who, mount = far, row.data.user, row.mount
			end
		end
	end
	return who, mount
end

-- Sets somebody else's body on a head, on this phone only.
function Others:Hold(user: number, at: CFrame)
	local root, human = rootOf(user)
	if not root or user == self.world.ctx.Player.UserId then
		return
	end
	local held = self.held[user]
	if not held or held.root ~= root then
		held = { root = root, was = root.Anchored }
		self.held[user] = held
		root.Anchored = true
	end
	if human then
		human.Sit = true
	end
	held.fresh = true
	root.CFrame = at
end

function Others:_release()
	for user, held in self.held do
		if held.fresh then
			held.fresh = false
		else
			self.held[user] = nil
			if held.root.Parent then
				held.root.Anchored = held.was
			end
		end
	end
end

function Others:Step(dt: number)
	local world = self.world
	local eye, count = world.feet(), 0
	self.newIn = math.max(0, self.newIn - dt)
	for _, row in self.rows do
		count += if row.mount then 1 else 0
	end
	for _, row in self.rows do
		local far = (row.to.Position - eye).Magnitude
		local mount = row.mount
		if not mount and far < FAR and count < MOST and self.newIn <= 0 then
			count += 1
			self.newIn = APART
			mount = Mount.new(world, {
				line = row.data.line,
				kg = row.data.kg,
				coat = row.data.coat,
				at = row.to,
			})
			row.mount = mount
			if row.data.nap then
				mount:Do("nap")
			end
		elseif mount and (far > FAR + 40 or mount.Body.gone) then
			mount:Destroy()
			row.mount, mount = nil, nil
		end
		if mount then
			local body = mount.Body
			local way = (row.to.Position - body.place.Position) * Vector3.new(1, 0, 1)
			local left = way.Magnitude
			row.way = if left > 0.5 then way.Unit else nil
			local tall = Laws.bodyStuds(row.data.kg)
			if left > 60 then
				body:Place(row.to)
			elseif left > (if row.still then 0.4 else 0.08 * tall) then
				-- A little faster than she walks there, so that she is never late for long.
				mount:Go(row.to.Position, math.min(left / (Config.WALK_EVERY * 1.3), Rules.speed(tall) * 1.8))
			else
				mount:Stand()
			end
			mount:Step(dt)
			local two = row.data.with
			local rider = world.rider
			self:Hold(row.data.user, rider:Seat(1, if two then 2 else 1, mount))
			if two then
				self:Hold(two.user, rider:Seat(2, 2, mount))
			end
		end
	end
	-- My own friend on my own giant.
	local mine = world.with()
	if mine and world.rider.Line and world.rider.Mount then
		self:Hold(mine.user, world.rider:Seat(2, 2, world.rider.Mount))
	end
	self:_release()
end

-- Every ridden pet there is, for the washing line.
function Others:Mounts(): { any }
	local out = {}
	for _, row in self.rows do
		if row.mount then
			table.insert(out, row.mount)
		end
	end
	if self.world.rider.Line and self.world.rider.Mount then
		table.insert(out, self.world.rider.Mount)
	end
	return out
end

function Others:Destroy()
	self:Sync({})
	self:_release()
	self:_release()
end

return Others
