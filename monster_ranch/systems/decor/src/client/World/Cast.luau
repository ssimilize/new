--[[
	Cast: pets who came to play. They stay the herd's: borrowed for some seconds and given back, at once when the seesaw
	calls or a finger wants her. A giant lives behind the fence, so she leaps back over it before the herd has her again.

		local cast = Cast.new(ctx)
		cast:Near(position, studs, most, giants?) -> { line }     at home and free, the nearest first
		cast:Take(line, seconds, over?) -> guest | nil            a Guest (World/Guest) with .Line, .Till and .Give()
		cast:Bodies() -> { line = body }                          all pets at home, for looking at them
		cast:Step(dt)      cast:Count()      cast:Clear()         Clear gives everybody back in this very frame
]]

local Ranch = require(game:GetService("ReplicatedStorage").Content.Ranch)
local Guest = require(game:GetService("ReplicatedStorage").Systems.Decor.World.Guest)

local Cast = {}
Cast.__index = Cast

local HOME_SECONDS = 1.1

function Cast.new(ctx: any, stage: any)
	return setmetatable({ ctx = ctx, stage = stage, guests = {}, leaving = {}, time = 0 }, Cast)
end

function Cast:Bodies(): { [string]: any }
	local Pets = self.ctx:Get("Pets")
	local out = {}
	for line in Pets and self.ctx.Store:Get("profile.Pets.pets") or {} do
		local body = Pets:Body(line)
		if body and body.place and not body.gone then
			out[line] = body
		end
	end
	return out
end

function Cast:Near(at: Vector3, studs: number, most: number, giants: boolean?): { string }
	local found = {}
	for line, body in self:Bodies() do
		local big = body.height >= Ranch.GIANT
		if not self.guests[line] and not self.leaving[line] and big == (giants == true) then
			local far = ((body.place.Position - at) * Vector3.new(1, 0, 1)).Magnitude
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

function Cast:Take(line: string, seconds: number, over: (() -> ())?): any
	local Pets = self.ctx:Get("Pets")
	if self.guests[line] or self.leaving[line] or not Pets then
		return nil
	end
	local body = Pets:Borrow(line, "decor")
	if not body then
		return nil
	end
	local guest = Guest.pet(self.stage, body)
	guest.Line, guest.Till, guest.over = line, self.time + seconds, over
	guest.home = body.place
	self.guests[line] = guest
	-- A tap means her card, whatever she is doing with us.
	guest.untouch = self.ctx.UI.Touch({
		Name = "Player_" .. line,
		At = body.hit,
		Size = function()
			return body.height * 1.05
		end,
		Order = 1,
		Far = 300,
		Near = 10,
		Icon = "paw",
		Do = function()
			self:_give(line, false)
			self.ctx.Router:Open("Pets.PetCard", { line = line })
		end,
	})
	function guest.Give()
		self:_give(line, false)
	end
	return guest
end

function Cast:_back(line: string)
	self.leaving[line] = nil
	local Pets = self.ctx:Get("Pets")
	if Pets then
		Pets:GiveBack(line)
	end
end

function Cast:_give(line: string, now: boolean)
	local guest = self.guests[line]
	if not guest then
		return
	end
	self.guests[line] = nil
	guest.untouch()
	guest:Free()
	guest.gone = true
	if guest.over then
		guest.over()
	end
	local body = guest.Body
	if body.gone then
		return
	end
	body:Stop()
	if body.height >= Ranch.GIANT and (body.place.Position - guest.home.Position).Magnitude > 4 then
		if now then
			body:Place(guest.home)
		else
			self.leaving[line] = self.time + HOME_SECONDS + 0.4
			body:Face(guest.home.Position)
			body:Do("jump", {
				to = guest.home.Position,
				height = math.max(14, body.height * 0.7),
				seconds = HOME_SECONDS,
			})
			return
		end
	end
	self:_back(line)
end

function Cast:Count(): number
	local count = 0
	for _ in self.guests do
		count += 1
	end
	return count
end

function Cast:Step(dt: number)
	self.time += dt
	for line, guest in self.guests do
		if guest.Body.gone or self.time >= guest.Till then
			self:_give(line, false)
			break -- one a frame is enough, and the list has changed
		end
	end
	for line, at in self.leaving do
		if self.time >= at then
			self:_back(line)
			break
		end
	end
end

function Cast:Clear()
	for line in table.clone(self.guests) do
		self:_give(line, true)
	end
	for line in table.clone(self.leaving) do
		self:_back(line)
	end
end

return Cast
