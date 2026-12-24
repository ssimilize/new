--[[
	Tasks, server: a STUB. One to four minutes and a size they want: mouse holes, wrong-size problems, races, herds. Every function is there and answers with nothing; the lane that owns
	Tasks fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Save      done = { [task] = day }
	Session   now = false | { task, at }
	Global    open = { [task] = { kind, land, x, z, till } }
	Hears     Big.Sized, Land.Woken

	API
	  Tasks:Open(land) -> { any }
	      rows of open, with their id
	  Tasks:Finish(player, task) -> boolean
	      the server saw it solved: a size, a power, a place
]]

local Tasks = {
	Name = "Tasks",
	Dependencies = { "Big", "Mount", "Land", "Bag", "Story", "Friends" },
	Profile = {
		Version = 1,
		Default = function()
			return { done = {} }
		end,
	},
}

function Tasks:Open(_land: string): { any }
	return {}
end

function Tasks:Finish(_player: any, _task: string): boolean
	return false
end

function Tasks.Init(_ctx) end

return Tasks
