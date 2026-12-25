-- Rain: the rules of what comes out of the rain cloud. The numbers: Config.RAIN.
local Rain = {}

function Rain.on(till: number?, now: number): boolean
	return till ~= nil and now < till
end

-- Of all her monsters those who are not walking with her: who lies at home.
function Rain.home(list: { string }, team: { string }): { string }
	local out = {}
	for _, id in list do
		if not table.find(team, id) then
			table.insert(out, id)
		end
	end
	return out
end

--[[
	The hidden ways within reach of a spot (global.Tasks.open: { [task] = { x, z, till?, kind? } }): a resting one is not there.
	The pinwheel turns toward the nearest of them, the dew drop lets every one wobble.
]]
function Rain.ways(open: { [string]: any }, x: number, z: number, reach: number): { any }
	local list = {}
	for id, way in open do
		local far = math.sqrt((way.x - x) ^ 2 + (way.z - z) ^ 2)
		if not way.till and far <= reach then
			table.insert(list, { id = id, x = way.x, z = way.z, kind = way.kind, far = far })
		end
	end
	table.sort(list, function(a, b)
		return if a.far ~= b.far then a.far < b.far else a.id < b.id
	end)
	return list
end

return Rain
