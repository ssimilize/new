--[[
	Friends, server: a STUB. The monsters a player owns, and what each of them can hold. Every function is there and answers with nothing; the lane that owns
	Friends fills them in. Rules, cheats, budget: design/wild/CONTRACTS.md. Messages: shared/Contract.luau.

	Save      monsters = { [m<n>] = { line, stuff, coat = false | id, hat = false | id, name = "", way, at, start = 0..3, memories = { [kind] = true } } },
	          next, team = { id }, trust = { [line] = hearts }, book = { [line .. "_" .. stuff] = true }

	API
	  Friends:Join(player, new) -> string?
	      { line, stuff, coat?, way, start? } -> id. start = what it can hold from the first day: a wild one its size, a hatched one 0, Big Mama 3
	  Friends:Get(player, id) -> any
	      its row in monsters
	  Friends:List(player) -> { string }
	      ids
	  Friends:Team(player) -> { string }
	      one to three ids, the first is the lead
	  Friends:Lead(player) -> string?
	      id
	  Friends:Key(player, id) -> string
	      body key m_<user>_<n>
	  Friends:Of(key) -> (number?, string?)
	      user id, id
	  Friends:Holds(player, id) -> number
	      0 to 3: content/Big.holds(memories, start)
	  Friends:Remember(player, kind, id) -> number
	      without id the whole team; each kind (content/Memories) once for each monster -> how many it has
	  Friends:Trust(player, line, hearts) -> (number, boolean)
	      -> hearts, full
	  Friends:Knows(player, line) -> boolean
	      the family trusts her fully
]]

local Friends = {
	Name = "Friends",
	Dependencies = { "Big" },
	Profile = {
		Version = 1,
		Default = function()
			return { monsters = {}, next = 1, team = {}, trust = {}, book = {} }
		end,
	},
}

function Friends:Join(_player: any, _new: any): string?
	return nil
end

function Friends:Get(_player: any, _id: string): any
	return nil
end

function Friends:List(_player: any): { string }
	return {}
end

function Friends:Team(_player: any): { string }
	return {}
end

function Friends:Lead(_player: any): string?
	return nil
end

function Friends:Key(_player: any, _id: string): string
	return ""
end

function Friends:Of(_key: string): (number?, string?)
	return nil, nil
end

function Friends:Holds(_player: any, _id: string): number
	return 0
end

function Friends:Remember(_player: any, _kind: string, _id: string?): number
	return 0
end

function Friends:Trust(_player: any, _line: string, _hearts: number): (number, boolean)
	return 0, false
end

function Friends:Knows(_player: any, _line: string): boolean
	return false
end

function Friends.Init(_ctx) end

return Friends
