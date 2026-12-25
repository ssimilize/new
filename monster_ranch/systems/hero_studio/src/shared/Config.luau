--!strict
-- Numbers of the hero studio that are neither a piece nor a colour.
return {
	LOOKS = 8, -- outfits one can keep
	SPARK = 3, -- pieces of a set that give its glitter
	UNDO = 30,
	GULP = { x = 25, z = -8, r = 7 }, -- where Gulp stands at home, in the frame of the ranch, until home's Config has a GULP
	NEAR = 20, -- hearts one may still lack for a piece that counts as near
	-- Parcels. The first ones by throws, so that five are found within the first hour; then so many a day. A day one does not
	-- play is not lost: up to KEEP of them wait.
	FIRST = { 2, 5, 10, 17, 26 },
	DAILY = 2,
	KEEP = 6,
	WHOLE = 10, -- the piece that makes a set whole waits for this many parcels, if others can fly: the first whole set is an event
	RING = 3, -- the ring of a flight the parcel is tied to
	BAG = 12, -- unopened ones; more do not hang in the sky until some are opened
	-- The stage on the plaza, seconds
	SHOW = 40, -- so long one stands there when others wait
	SHOW_MOST = 300, -- and so long when nobody does
	SHINE = 20, -- between two awakenings
	-- Who first came more than `after` seconds ago is told of a new piece at the earliest `quiet` seconds after joining
	AWAY = { after = 6 * 3600, quiet = 125 },
	THROWS = { jump = true, great = true, mama = true, along = true }, -- flights that carry parcels
}
