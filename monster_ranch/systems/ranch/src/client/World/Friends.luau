--[[
	Friends: pets of the herd that play along for a while. They stay the herd's: everybody is borrowed for some seconds and
	given back, at once when the seesaw calls, a finger wants her or the thing they played with is gone. Who belongs to the
	team is never asked, so a jump never waits.

		local friends = Friends.new(ctx)
		friends:Near(position, studs, most, tall?) -> { line }      who is at home and near, the nearest first
		friends:Take(line, seconds, over?) -> { body, line, Give() } or nil        over() when she goes, however it ends
		friends:Free(line)      gives her back      friends:Step(dt)       friends:Clear()
]]

local Friends = {}
Friends.__index = Friends

function Friends.new(ctx: any)
	return setmetatable({ ctx = ctx, guests = {}, time = 0 }, Friends)
end

local function team(pets: any, line: string): boolean
	local now = pets:Team()
	return table.find(now.jump, line) ~= nil or table.find(now.fly, line) ~= nil
end

function Friends:Near(at: Vector3, studs: number, most: number, tall: number?): { string }
	local Pets = self.ctx:Get("Pets")
	local found = {}
	for line in Pets and self.ctx.Store:Get("profile.Pets.pets") or {} do
		local body = not self.guests[line] and Pets:Body(line)
		if body and body.place and body.height <= (tall or 14) and not team(Pets, line) then
			local far = (body.place.Position - at).Magnitude
			if far < studs then
				table.insert(found, { line = line, far = far })
			end
		end
	end
	table.sort(found, function(a, b)
		return if a.far == b.far then a.line < b.line else a.far < b.far
	end)
	local lines = {}
	for index = 1, math.min(most, #found) do
		lines[index] = found[index].line
	end
	return lines
end

function Friends:Take(line: string, seconds: number, over: (() -> ())?): any
	local Pets = self.ctx:Get("Pets")
	local body = Pets and not self.guests[line] and not team(Pets, line) and Pets:Borrow(line, "ranch")
	if not body then
		return nil
	end
	local guest: any = { body = body, line = line, till = self.time + seconds, over = over }
	self.guests[line] = guest
	-- A tap means her card, whatever she is doing with us.
	guest.stop = self.ctx.UI.Touch({
		Name = "Guest_" .. line,
		At = body.hit,
		Size = function()
			return body.height * 1.05
		end,
		Order = 1,
		Far = 300,
		Near = 10,
		Icon = "paw",
		Do = function()
			self:Free(line)
			self.ctx.Router:Open("Pets.PetCard", { line = line })
		end,
	})
	function guest.Give()
		self:Free(line)
	end
	return guest
end

function Friends:Free(line: string)
	local guest = self.guests[line]
	if not guest then
		return
	end
	self.guests[line] = nil
	guest.stop()
	guest.gone = true
	if guest.over then
		guest.over()
	end
	local Pets = self.ctx:Get("Pets")
	if Pets and not guest.body.gone then
		guest.body:Stop()
		Pets:GiveBack(line)
	end
end

function Friends:Step(dt: number)
	self.time += dt
	for line, guest in self.guests do
		if guest.body.gone or self.time >= guest.till then
			self:Free(line)
			return -- one a frame is enough, and the list has changed
		end
	end
end

function Friends:Clear()
	for line in table.clone(self.guests) do
		self:Free(line)
	end
end

return Friends
