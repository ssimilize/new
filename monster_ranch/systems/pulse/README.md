# Pulse

Tells Roblox's analytics where players stop. Server only, listens to bus topics, changes nothing in the game.
What is told stands in `content/Pulse.luau`; the switch is `On` there. In Studio nothing is ever sent.

| Question after the first week | Where to look in Creator Hub > Analytics |
|---|---|
| At which step of the first evening do people leave | Funnel (onboarding, 16 steps); Custom `Step` (true count per step), `Stopped` (first step still missing) |
| What somebody did, where, how big, before leaving | Custom `Leave`: minutes step, activity, "land size" |
| Which activities and ways to a monster are used | Custom `Play` (group, which, land), `Friend` (way, land) |
| What comes back | Custom `Back` (days played, hours away; value = days), `First` (first activity on that day) |
| Where stars come from and go | Economy, currency `stars`: sources by reason; sinks only as `spent` |

The funnel counts a later step as if the earlier ones were done too (Roblox does that); `Step` does not.

Limits (read 25 Dec 2026):
- 120 + 20 * CCU AnalyticsService calls a minute, 100 custom event names, 10 funnels of 100 steps, 3 custom fields,
  8 000 field combinations, 20 transaction types, 100 item SKUs:
  https://create.roblox.com/docs/production/analytics/event-types#event-tracking-limitations
- Currencies: that page says 10, the API reference says 5:
  https://create.roblox.com/docs/reference/engine/classes/AnalyticsService
- Field keys must be `CustomField01` to `CustomField03`, anything else is ignored:
  https://create.roblox.com/docs/production/analytics/custom-fields
- Nothing is sent from Studio or from the client:
  https://create.roblox.com/docs/production/analytics/custom-events

Pulse takes at most 60 + 10 per player calls in any 60 seconds, about half of the limit. Equal events wait and become
one call with their sum as value; when too much waits, stars go first, then `Play`.
