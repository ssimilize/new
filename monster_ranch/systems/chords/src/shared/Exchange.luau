--!strict
--[[
	Exchange: the exchange student (way 20). Five wild ones round a fire, one of them with a suitcase. They would like one of yours for a
	day, as large as their sign says: set it down at the fire. The one with the suitcase goes with you; after three things it has never done
	it unpacks. Yours is only on a visit: call it into your team and it is back.

		Exchange.sign(most, day) -> size           how large they need yours: a playmate, a pillow or a bridge
		Exchange.deed(topic, payload) -> name | nil      what somebody who comes along has done there
		Exchange.seat(row, n) -> x, z, r           the five round the fire, 1 = the guest

	Save      guest = false | { id = whom you lent, line, stuff, land, y = how high its fire was, back = is yours home again, did = { [deed] = true } }
	Global    camps[id] = { land, x, z, r, size, line, stuff, keys = { 5 }, by = { [userId as text] = one of his is there },
	                          lent = somebody has given his, and the guest is gone }
	          guests["u" .. userId] = { key, did = 0..3, at }
]]
local Exchange = {
	WAY = "exchange",
	THINGS = 3,
	FIRE = 15, -- so near to the fire it is set down
	STEADY = 2, -- seconds, then the two of them shake hands
	RING = 7.5, -- studs from the fire to the five
	ROOM = 12,
	STAYS = 40, -- seconds the camp is still there afterwards
	LOST = 220, -- studs: farther behind it takes the short way
	SEES = 90, -- so near it has to be to have seen what you do
	UNPACKS = 3.4,
	HIGH = 30, -- studs over its own fire: a view it has never had
	-- topic -> what it is called; a task counts as its kind
	TOPICS = {
		["Ring.Over"] = "ring",
		["Clouds.Made"] = "weather",
		["Clouds.Shower"] = "shower",
		["Leap.Landed"] = "leap",
		["Home.Placed"] = "build",
		["Home.Visited"] = "visit",
		["Work.Shown"] = "show",
		["Stowaway.Found"] = "bath",
		["Hills.Over"] = "hill",
		["Tasks.Done"] = "task",
	} :: { [string]: string },
}

function Exchange.sign(most: number, day: number): number
	return day % (math.min(2, most) + 1)
end

function Exchange.deed(topic: string, payload: any): string?
	local name = Exchange.TOPICS[topic]
	if name == "task" then
		return "task_" .. tostring(payload and payload.kind)
	end
	return name
end

function Exchange.seat(row: { x: number, z: number, r: number }, n: number): (number, number, number)
	local a = row.r + (n - 1) * 2 * math.pi / 5
	local x, z = row.x - math.sin(a) * Exchange.RING, row.z - math.cos(a) * Exchange.RING
	return x, z, math.atan2(-(row.x - x), -(row.z - z))
end

return Exchange
