--[[
	Shows: whoever shows a monster its place at home (systems/work) does the work once with their own hands, the tool in them.
	Nobody has to ask for it. My own begins in the frame in which the place and the monster begin (`crew.hail`): the stroke of all
	three falls together. Of everybody else one hears when the server has said who stands there now (global.Work).

		Shows.start(ctx, system) -> step()      every frame
]]

local Shows = {}

function Shows.start(ctx: any, system: any): () -> ()
	local mine = "u" .. ctx.Player.UserId
	local knows: { [string]: { [string]: string } } = {} -- [yard][place] = who works there
	local hail: string? = nil

	local function hears(crews: any)
		local now = {}
		for yard, places in crews or {} do
			local before, at = knows[yard], {}
			now[yard] = at
			for place, row in places do
				at[place] = row.id
				-- A yard that has only just come into sight has no news, and mine has been shown already.
				if before and yard ~= mine and row.id and before[place] ~= row.id then
					system:Do("job", { id = place }, tonumber(string.sub(yard, 2)))
				end
			end
		end
		knows = now
	end
	hears(ctx.Store:Get("global.Work.crews"))
	ctx.Store:Watch("global.Work.crews", hears)

	return function()
		local Work = ctx:Get("Work")
		local crew = Work and Work:Crew()
		local place = crew and crew.hail or nil
		if place and place ~= hail then
			system:Do("job", { id = place })
		end
		hail = place
	end
end

return Shows
