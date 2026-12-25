--[[
	Stays: something she does for as long as the world gives her a reason, on every screen by itself: to sing on a cushion, to hold her hands
	to a fire. What she does just now comes first, a wave or a laugh; then she joins in again. Whoever has something else to do is not cut off.

		local stays = Stays.new(system, word)        a word of the door that goes on until "stop"; its scenes begin with the same letters
		stays:Want(now)                              now = { [user] = options of the word }; options.n = which of its scenes
]]

local Stays = {}
Stays.__index = Stays

function Stays.new(system: any, word: string): any
	return setmetatable({ system = system, word = word, has = {} :: { [number]: any } }, Stays)
end

function Stays:_does(walker: any): boolean
	local deed = walker.Hero:Deeds() or walker._gesture
	return deed ~= nil and string.sub(deed, 1, #self.word) == self.word
end

function Stays:Want(now: { [number]: any })
	local system, has = self.system, self.has
	for user, how in now do
		local walker = system:Of(user)
		if not walker then
			continue
		end
		local does = self:_does(walker)
		if does and has[user] and has[user].n == how.n then
			continue
		elseif does or not walker.Hero:Deeds() and not walker:Shows() then
			has[user] = if system:Do(self.word, how, user) then how else nil
		end
	end
	for user in has do
		if not now[user] then
			has[user] = nil
			local walker = system:Of(user)
			if walker and self:_does(walker) then
				system:Do("stop", nil, user)
			end
		end
	end
end

return Stays
