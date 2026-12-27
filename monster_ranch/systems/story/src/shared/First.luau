--[[
	First: the beginning in words, one line at a time. Somebody who has never played must know at every moment what to do next: how one gets
	a monster, how it grows, where the hideout is. So until this path is walked nothing else calls her (Pull, Guide), and one line on the
	glass says the one thing that comes now (client/Path). After it the game opens and says no more what to do.

		First.on(seen) -> boolean           the path is not walked yet
		First.row(state) -> row | nil       what to say now: { id, text, icon, n? }; text = what the kit says, a string or { text, value }
		    state = { seen, team = how many walk with her, Mama too, pour = false | "calm" | "grows" | "asks" .. (client/Pour), who = the name of
		    the new friend, still = { [id] = true }? steps she has just been told are done }
		First.STEPS                         the steps of Config.STEPS that belong to it, in their order
]]

local First = {}

First.STEPS = { "horse", "bridge", "friend", "hideout", "place", "team" }
First.TEAM = 3 -- Big Mama and two of her own

local ROWS: { [string]: any } = {
	horse = { text = "Tap the horse: you grow", icon = "sun" },
	bridge = { text = "Catch your first monster", icon = "fight" },
	friend = { text = "Catch your first monster", icon = "fight" },
	hideout = { text = "Go to your hideout", icon = "home" },
	place = { text = "Build something: it is free", icon = "hammer" },
}

function First.on(seen: { [string]: boolean }): boolean
	return seen.mama == true and not (seen.team or seen.hill or seen.eye)
end

function First.row(state: any): any
	local seen = state.seen
	if not First.on(seen) then
		return nil
	end
	local phase = state.pour
	if phase == "asks" then
		return {
			id = "pour",
			text = { "Tap %s: it gets your light and grows", state.who or "" },
			icon = "sun",
		}
	elseif phase then
		return { id = "light", text = "New friends bring you light", icon = "sun" }
	end
	for _, id in First.STEPS do
		if seen[id] then
			continue
		elseif id == "team" then
			local n = math.max(1, First.TEAM - (state.team or 1))
			return {
				id = id,
				n = n,
				text = if n == 1 then "Catch 1 more monster" else { "Catch %d more monsters", n },
				icon = "paw",
			}
		end
		local row = ROWS[id]
		return { id = id, text = row.text, icon = row.icon }
	end
	return nil
end

return First
