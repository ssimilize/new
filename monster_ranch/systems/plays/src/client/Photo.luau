--[[
	Photo: the picture at the end. Everybody comes together round the thing that was played with, the best on top of it, and all of them cheer.
	Each phone puts its own player on the same place, so everybody sees the same picture.
		local photo = Photo.new(view, row)      photo:Step(dt, now, row)      photo:Close()
		photo.top                               where the best stands: the game puts its thing under it
]]
local Photo = {}
Photo.__index = Photo

local HIGH = 5.4 -- studs of what the best stands on

local function order(row: any): { string }
	local keys = {}
	for key in row.who do
		table.insert(keys, key)
	end
	table.sort(keys, function(a, b)
		local x, y = row.who[a].points, row.who[b].points
		return if x == y then a < b else x > y
	end)
	return keys
end

function Photo.new(view: any, row: any): any
	local at = view.at
	local face = CFrame.new(at.x, at.y, at.z) * CFrame.Angles(0, at.turn, 0) -- +z looks to the camera
	local self =
		setmetatable({ view = view, ctx = view.ctx, face = face, places = {}, age = 0, up = HIGH }, Photo)
	local list = order(row)
	local rest = #list - 1
	for i, key in list do
		if i == 1 then
			self.places[key] = face * CFrame.new(0, HIGH, 0) * CFrame.Angles(0, math.pi, 0)
			self.best = key
		else
			-- in a bow at its feet, the better ones nearer to the middle, a second row when there are many
			local n = i - 2
			local back = if n >= 7 then 1 else 0
			local inRow = if back == 1 then rest - 7 else math.min(rest, 7)
			local k = if back == 1 then n - 7 else n
			local side = if k % 2 == 0 then 1 else -1
			local slot = (k // 2 + 1) * side
			if inRow % 2 == 1 then -- one of them right in the middle
				slot = if k == 0 then 0 else ((k + 1) // 2) * side
			else
				slot -= side * 0.5
			end
			local x = slot * 3.1
			local z = 5.6 - math.abs(slot) * 0.75 + back * 2.6
			self.places[key] = face * CFrame.new(x, 0, z) * CFrame.Angles(0, math.pi + x * 0.06, 0)
		end
	end
	local my = view.my
	self.mine = self.places[my]
	if self.mine then
		self.taken = view.Mount:Take("plays", function()
			self.taken = false
		end)
		view.eye:Film(function()
			local t = math.min(self.age / 5, 1)
			local far = 22 - 4 * t * (2 - t)
			local from = face * Vector3.new(3.5 - 3.5 * t, 6.5, far)
			local to = face * Vector3.new(0, 4.1, 0)
			return self.ctx.Stage.Camera.look(from, to), 50, to
		end)
	end
	return self
end

function Photo:Step(dt: number, _now: number, row: any)
	local before = self.age
	self.age += dt
	local view, Stage = self.view, self.ctx.Stage
	local jump = math.min(self.age / 0.55, 1)
	for key, place in self.places do
		if not row.who[key] then
			continue
		end
		-- hop, hop: not all at the same time
		local beat = self.age * 1.9 + #key * 0.37 + (string.byte(key, #key) or 0) * 0.13
		local hop = if self.age < 0.8
			then 0
			else math.max(math.sin(beat * math.pi), 0) ^ 0.8 * (if key == self.best then 1.5 else 0.7)
		local at = place + Vector3.new(0, hop + (1 - jump) * 4 * jump * 3, 0)
		if key == view.my then
			if self.taken then
				local body = view.Mount:Body()
				view.Mount:Carry({
					body = at,
					hero = if body then at * body:Local("back") else at,
					pose = "ride",
					studs = 2,
					speed = 0,
				})
			end
		elseif not row.who[key].user then
			view.cast:Hold(key, at)
		end
	end
	if before < 0.55 and self.age >= 0.55 then
		Stage.Sound:Play("fanfare", { volume = 0.8 })
		for _, one in view.cast.all do
			one.critter:Mood("happy")
			one.critter:Do("cheer")
		end
		local mine = self.mine and view.Mount:Body()
		if mine then
			mine:Mood("happy")
			mine:Do("cheer")
		end
	end
	if before < 1.1 and self.age >= 1.1 then
		Stage.Fx:Burst("confetti", self.face * Vector3.new(-7, 9, 3), { size = 5 })
		Stage.Fx:Burst("confetti", self.face * Vector3.new(7, 9, 3), { size = 5 })
		Stage.Sound:Play("cheer", { at = self.face.Position })
	end
	if self.mine and before < 3.4 and self.age >= 3.4 then -- click
		Stage.Fx:Flash(Color3.new(1, 1, 1), 0.35, 0.7)
		Stage.Sound:Play("perfect")
	end
end

function Photo:Close()
	for key in self.places do
		self.view.cast:Hold(key, nil)
	end
	if self.mine then
		self.view.eye:Film(nil)
		if self.taken then
			self.view.Mount:Give("plays")
			self.view.Mount:Fling(26)
		end
	end
end

Photo.HIGH = HIGH
return Photo
