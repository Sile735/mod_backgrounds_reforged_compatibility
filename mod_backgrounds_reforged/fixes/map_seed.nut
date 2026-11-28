// Fix: More Backgrounds and Events (XBE) changes the world map of a given campaign seed.
//
// Why: the game seeds the random number generator with the campaign seed once and then builds the whole map in one
// pass (world_state.startNewCampaign -> worldmap.fill). Every settlement is created inside that pass. XBE wraps the
// create() of southern city states (hackflows/world/settlements.nut) and calls Math.rand(1, 100) there, for a 35%
// chance to add the Folk Hero background to the city's recruits. That extra call shifts the random sequence, so
// everything generated after the first city state (other settlements, locations, roads, names) comes out different
// than without the mod. It is XBE's only random call during map generation.
//
// Fix, in two layers so that it works whatever the load timing is:
//   1. XBE installs its create() wrapper only for settlement types whose list in ::XBE.Data.SettlementDrafts is not
//      empty, and the wrapper keeps a reference to that list. We copy the city state list and empty the original
//      in place: if XBE installs its wrapper later, it installs none; if it already did, the wrapper adds nothing.
//   2. Safety net for the case where XBE's wrapper is already installed: while a city state is created, its
//      Math.rand(1, 100) call is answered with 100 ("no Folk Hero") WITHOUT touching the random generator.
//      Vanilla's own create() only calls Math.rand() without arguments, so it is never affected
//      (the same temporary ::Math.rand swap Reforged uses in faction_manager.createNobleHouses).
// Then, without any randomness during map generation:
//   - every city state gets XBE's extra backgrounds in create();
//   - the 35% Folk Hero chance is rolled the first time the city's recruits are generated (updateRoster), at runtime,
//     long after the map exists. Like XBE's version it is rolled once per city per game session (draft lists are
//     rebuilt on every load, they are not saved).
// Recruit pools are therefore the same as with XBE alone; only the moment of the Folk Hero roll moves.
if (!("XBE" in ::getroottable()) || !("SettlementDrafts" in ::XBE.Data) || !("city_state" in ::XBE.Data.SettlementDrafts))
	return;

local cityStateBackgrounds = clone ::XBE.Data.SettlementDrafts.city_state;
::XBE.Data.SettlementDrafts.city_state.clear();	// in place: XBE's wrapper (if any) holds this same array

::modBR.FolkHeroChance <- 35;	// same chance as XBE
::modBR.IsXBERollIntercepted <- false;

::modBR.HooksMod.hook("scripts/entity/world/settlements/city_state", function(q) {
	q.m.BR_IsFolkHeroRolled <- false;

	q.create = @(__original) { function create()
	{
		// Layer 2: answer XBE's Math.rand(1, 100) without using the random generator; everything else passes through
		local rand = ::Math.rand;
		::Math.rand = function( ... )
		{
			if (vargv.len() == 2 && vargv[0] == 1 && vargv[1] == 100)
			{
				if (!::modBR.IsXBERollIntercepted)
				{
					::modBR.IsXBERollIntercepted = true;
					::logInfo("mod_backgrounds_reforged: intercepted XBE's city state roll (map seed fix, layer 2)");
				}
				return 100;
			}
			// Math.rand() and Math.rand(min, max) are the only forms the game uses
			return vargv.len() == 0 ? rand() : rand(vargv[0], vargv[1]);
		}

		try
		{
			__original();
		}
		catch (error)
		{
			::Math.rand = rand;
			throw error;
		}
		::Math.rand = rand;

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
