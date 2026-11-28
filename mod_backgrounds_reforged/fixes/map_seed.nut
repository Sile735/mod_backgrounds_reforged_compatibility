// Fix: More Backgrounds and Events (XBE) changes the world map of a given campaign seed.
//
// Why: the game seeds the random number generator with the campaign seed once and then builds the whole map in one
// pass (world_state.startNewCampaign -> worldmap.fill). Every settlement is created inside that pass. XBE wraps the
// create() of southern city states (hackflows/world/settlements.nut) and rolls Math.rand(1, 100) there, for a 35%
// chance to add the Folk Hero background to the city's recruits. That extra roll shifts the random sequence, so
// everything generated after the first city state (other settlements, locations, roads, names) comes out different
// than without the mod.
//
// Fix: XBE only installs its create() wrapper for settlement types with a non-empty list in
// ::XBE.Data.SettlementDrafts (made editable for other mods on purpose), and it does so when the class is loaded,
// which happens after all mods' queue functions have run. So we:
//   1. take XBE's city state backgrounds and empty its list -> XBE installs no wrapper, no roll during map generation;
//   2. add the same backgrounds to every city state's draft list in create() - no randomness involved;
//   3. roll the 35% Folk Hero chance the first time the city's recruits are generated (updateRoster), which happens
//      at runtime, long after the map exists. Like XBE's version it is rolled once per city per game session
//      (draft lists are rebuilt on every load, they are not saved).
// Recruit pools are therefore the same as with XBE alone; only the moment of the Folk Hero roll moves.
if (!("XBE" in ::getroottable()) || !("SettlementDrafts" in ::XBE.Data) || !("city_state" in ::XBE.Data.SettlementDrafts))
	return;

local drafts = ::XBE.Data.SettlementDrafts;
local cityStateBackgrounds = drafts.city_state;
drafts.city_state = [];

::modBR.FolkHeroChance <- 35;	// same chance as XBE

::modBR.HooksMod.hook("scripts/entity/world/settlements/city_state", function(q) {
	q.m.BR_IsFolkHeroRolled <- false;

	q.create = @(__original) { function create()
	{
		__original();
		this.m.DraftList.extend(cityStateBackgrounds);
	}}.create;

	q.updateRoster = @(__original) { function updateRoster( _force = false )
	{
		if (!this.m.BR_IsFolkHeroRolled)
		{
			this.m.BR_IsFolkHeroRolled = true;
			if (::Math.rand(1, 100) <= ::modBR.FolkHeroChance)
				this.m.DraftList.push("hackflows/folk_hero_background");
		}
		return __original(_force);
	}}.updateRoster;
});
