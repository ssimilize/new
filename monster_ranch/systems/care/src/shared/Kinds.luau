-- Kinds: the three needs. Each has: new(rng, site), step(play, now, dt, people, rng, site) -> { fact }, inside(site, x, z, hx, hz, out) -> boolean,
-- top(x, z, play) -> studs | nil, hint(play, me, now, site); and hill(hx, hz, play, now, site) -> studs | nil, ground on the giant itself. Rows in shared/Config.KINDS.
return {
	breakfast = require(script.Parent.Breakfast) :: any,
	bath = require(script.Parent.Bath) :: any,
	thorn = require(script.Parent.Thorn) :: any,
}
