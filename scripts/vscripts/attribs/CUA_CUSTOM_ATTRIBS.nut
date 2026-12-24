/*====CUA VSCRIPT ATTRIBUTES!====//
//MADE WITHOUT AI BECAUSE AI DOES//
//NOTHING GOOD AND IS VERY EVIL!!//
//	THIS CODE IS DOCUMENTED TO	 //
//	TEACH HUMANS! NOT CLANKERS!	 //
//=-===========================-=*/

// Setup for other attribs
const cua_attrib_ver = "r1" // put it all the way up here so I remember to update it every time
/*- - - - - - - - - - - - - - -
oh yeah,
b means beta, 
a means alpha, 
rc means release candidate
r means release
br means beta release. stable enough to technically be a release but with a new thing or two that may or may not be broken
- - - - - - - - - - - - - - -*/

::debugmode <- false

::MaxPlayers <- MaxClients().tointeger()

const DMG_CUSTOM_HONORBOUND = 20

// maybe should make this more like the mapspawn vscript loader but idk
//I don't think it'd be intuitive to go through an array like that and some models are already precached i think

const MINI_SENTRY_MODEL = "models/buildables/sentry1_mini_4team.mdl"
const MINI_SENTRY_MODEL_BUILDINGANIM = "models/buildables/sentry1_mini_4team_heavy.mdl"
const SENTRY_BLUEPRINT = "models/buildables/sentry1_blueprint.mdl"

const MINI_DISPENSER_MODEL = "models/buildables/dispenser_mini_light.mdl"
const MINI_DISPENSER_MODEL_BUILDINGANIM = "models/buildables/dispenser_mini.mdl"
const MINI_DISPENSER_BLUEPRINT = "models/buildables/mini_dispenser_blueprint.mdl"

// These should all be precached by JUtil

/*	TF2C constants	*/

// Building IDX
const OBJ_DISPENSER	= 0
const OBJ_TELEPORTER = 1
const OBJ_SENTRY	= 2
const OBJ_SAPPER	= 3
const OBJ_JUMPPAD	= 4

// Armor vals
const ARM_SCOUT		= 40
const ARM_SOLDIER	= 65
const ARM_PYRO		= 60

const ARM_DEMOMAN	= 60
const ARM_HEAVY		= 100
const ARM_ENGINEER	= 40

const ARM_MEDIC		= 50
const ARM_SNIPER	= 40
const ARM_SPY		= 40

const ARM_CIV	= 70

/*	Other constants	*/
// for use with typeof(myInteger)
const is_INT = "integer"
const is_STR = "string"
const is_flt = "float"

// End of setup

// Big table
::CUA_CustomAttributes <- {
	// when a player heals
	function OnGameEvent_player_healed(params)
	{
		if (params.patient == params.healer) // if we heal ourselves
		{
			// get ourselves
			local player = GetPlayerFromUserID(params.patient)
			
			local activeweapon = player.GetActiveWeapon()
			
			//====Medic "Disable" Self-Healing on active====//
			if ( activeweapon.GetAttribute("medic no heal", 0) == 1 )
			{
				if (player.GetPlayerClass() == Constants.ETFClass.TF_CLASS_MEDIC)
				{
					// unheal... basically
					player.SetHealth(player.GetHealth() - params.amount) // also, this doesn't apply damage force or viewpunch
				}
			}
			//====Medic "Disable" Self-Healing on wearer====//
			if ( JUtil.GetWearableAttribute( player, "medic no heal WEARABLE", 0) == 1 )
			{
				if (player.GetPlayerClass() == Constants.ETFClass.TF_CLASS_MEDIC)
				{
					// unheal... basically
					player.SetHealth(player.GetHealth() - params.amount)
				}
			}
		}
		if (params.patient != params.healer) // if it's not from us
		{
			local healer = GetPlayerFromUserID(params.healer)
			local patient = GetPlayerFromUserID(params.patient)
			
			if ( !patient || !patient.IsAlive() )
			{
			// bail if there literally isn't a patient (shouldn't happen)
				return;
			}
			if ( !healer || !healer.IsAlive() )
			{
			// bail if there literally isn't an healer (also shouldn't happen, except for maybe the rejuv)
				return;
			}
			
			local weapon = healer.GetActiveWeapon()
			local patient_weapon = patient.GetActiveWeapon()
			
			if ( !weapon.IsValid() )
			{
			// Bail if the weapon is invalid (can probably happen?)
				return;
			}
			
			if ( weapon.GetAttribute("medic healing is ammo", 0) == 1 )
			{
				SetReserveAmmo( patient, activeweapon, 20 )
			}
		}
	}
	// When the player gets "their items" from "their" "inventory"
	function OnGameEvent_post_inventory_application(params)
	{
		local player = GetPlayerFromUserID(params.userid)
		
		// does the player's weapon make them spawn with armor (!!MAY BE OBSOLETE IN FUTURE UPDATES!! ALSO SOMETIMES DOESNT WORK!!)
	
		if ( JUtil.GetWearableAttribute( player, "vscript start with armor", 0 ) != 0 ) // treat as additive here
		{
			local armor_set_percent = JUtil.GetWearableAttribute( player, "vscript start with armor", 1 ) // treat as percentage here
			local currentarmor = player.GetArmor()
			local playerclass = player.GetPlayerClass()
			local maxarmor = JUtil.get_workable_maxarmor( playerclass, 0 )
			local newarmor = armor_set_percent * maxarmor
			//printl("player has " + currentarmor )
			if ( maxarmor <= 0 /* || newarmor < currentarmor */ ) // Armor might be disabled in certain maps that dont have armor pickups so we have to improvise i guess??
			{
				//printl( "got bad maxarmor: " + maxarmor + " | newarmor value: " + newarmor + " | player classint: " + playerclass )
				return
			}
			else if ( newarmor > currentarmor ) { player.SetArmor( newarmor ) }
		}
		if ( JUtil.GetWearableAttribute( player, "vscript builds mini dispenser", 0 ) != 0 )
		{ // I should make this not/less hardcoded, and these aren't really close to what a lot of people want from a mini-dispenser from what I can tell, but to be fair the mini-sentry isn't that much different from the normal sentry anyway so i think this is tame
			player.AddCustomAttribute("engineer dispenser build rate multiplier", 4, -1) // same speed as mini sentry?
			player.AddCustomAttribute("engy dispenser radius increased", 1.5, -1)
			player.AddCustomAttribute("mult dispenser rate", 1.5, -1)
			player.AddCustomAttribute("mod dispenser cost", 0.5, -1)
		}
		// I can't think of a simpler or nicer way to do this...
		if ( JUtil.GetWearableAttribute( player, "vscript linked item", "" ) != null )
		{
			local linkeditemname = JUtil.GetWearableAttribute( player, "vscript linked item", "" )
			//printl( "vscript returned linked item with string attrib value " + linkeditemname )
			JUtil.simpleequip( player, linkeditemname )
		}
		if ( JUtil.GetWearableAttribute( player, "vscript linked item extra1", "" ) != null )
		{
			local linkeditemname = JUtil.GetWearableAttribute( player, "vscript linked extra1", "" )
			//printl( "vscript returned linked item1 with string attrib value " + linkeditemname )
			JUtil.simpleequip( player, linkeditemname )
		}
		if ( JUtil.GetWearableAttribute( player, "vscript linked item extra2", "" ) != null )
		{
			local linkeditemname = JUtil.GetWearableAttribute( player, "vscript linked extra2", "" )
			//printl( "vscript returned linked item2 with string attrib value " + linkeditemname )
			JUtil.simpleequip( player, linkeditemname )
		}
	}
	
	function OnGameEvent_player_shoot( event ) // when a player fires
	{
		local player = GetPlayerFromUserID(event.userid)
		
		local activeweapon = player.GetActiveWeapon()
		
		//====Infinite reserve ammo====//
		if ( activeweapon.GetAttribute("ammo infinite", 0) == 1 )
		{
			// Just set the reserve ammo to 255 whenever we shoot. Should be more than enough for us to reload :civtrol:
			JUtil.SetReserveAmmo( player, activeweapon, 255 )
		}
		//====Infinite clip====//
		if ( activeweapon.GetAttribute("ammo infinite", 0) == 2 )
		{
			// Get the clip size of our current weapon
			local MaxAmmo = activeweapon.GetMaxClip1()
			// Set the clip to the max size
			activeweapon.SetClip1(MaxAmmo)
		}
	}
	
	// when a player is harmed
	function OnGameEvent_player_hurt( event )
	{
		local player = GetPlayerFromUserID( event.userid )
		local attacker = GetPlayerFromUserID( event.attacker )
		
		if ( !player || !player.IsAlive() )
		{
		// bail if there literally isn't a victim (shouldn't happen) OR if they're already dead
			return;
		}
		
		if ( !attacker || !attacker.IsAlive() )
		{
		// bail if there literally isn't an attacker (also shouldn't happen; should return the same as player) OR if the attacker is dead (can happen from stuff like fire damage or bleed which we usually don't care about)
			return;
		}
		
		if ( player == attacker )
		{
		// Bail if it's damage from ourselves because of Honorbound
			return;
		}
		
		local VictimWeapon = player.GetActiveWeapon()
		local AttackerWeapon = attacker.GetActiveWeapon()
		
		//====Honorbound1hit insta kill====//
		// (maybe i should move this to work with base honorbound or do some other weapon group insta kill shenanigans but that'll likely come later)
		if ( AttackerWeapon.GetAttribute( "honorbound1hit", 0 ) == 1  && VictimWeapon.GetAttribute( "honorbound1hit", 0 ) == 1 ) // Check if the weapons even share the attribute
		{
			player.TakeDamageCustom( attacker, attacker, AttackerWeapon, Vector(), Vector(), player.GetMaxHealth() + 150, DMG_SLASH, DMG_CUSTOM_HONORBOUND)
		}
	}
	
	// when a building is built
	function OnGameEvent_player_builtobject( event )
	{
		local owner = GetPlayerFromUserID( event.userid )
		local buildtype = event.object
		// get the building
		local building = EntIndexToHScript( event.index )
		if ( !building || !building.IsValid() || !owner ) return

		local buildingteam = building.GetTeam()
		local ownerteam = owner.GetTeam() // maybe redundant but you never know

		if ( owner.GetPlayerClass() != Constants.ETFClass.TF_CLASS_ENGINEER )
		{
			// bail if not engie
			//printl("backed out because not engineer")
			return
		}
		
		if ( ownerteam != buildingteam )
		{
			printl("backed out because wrong team (how?????)"); // this one is funny, I'm keeping it in lmao
			return;
		}
		
		// moving this bullshit to another function because of how it has to work this way and how annoying it is to deal with.
		//this has the added benefit of making this easier to expand i think
		if ( JUtil.GetWearableAttribute( owner, "vscript builds mini sentry", 0 ) != 0 && buildtype == OBJ_SENTRY )
		{
			//printl("builtobject pulled in because mini sentry attrib")
			JUtil.fix_mini_sentry( building )
		}
		if ( JUtil.GetWearableAttribute( owner, "vscript builds mini dispenser", 0 ) != 0 && buildtype == OBJ_DISPENSER )
		{
			building.SetMaxHealth(200) // auto building acts weird for some reason...
			//disable_building_upgrade( building ) // this is now inside the apply mini dispenser function
			JUtil.apply_mini_dispenser( building )
		}
	}
	
	// When the sentry becomes active and/is is done building
	// i wish there was something like this for the other buildings but whatever i guess... this is probably unneccessary anyway
	function OnGameEvent_sentry_on_go_active( event )
	{
		local building = EntIndexToHScript( event.index )
		if ( !building || !building.IsValid() ) return
		local buildtype = NetProps.GetPropInt( building, "m_iObjectType" )

		local owner = NetProps.GetPropEntity( building, "m_hBuilder" )
		if ( !owner ) return

		local buildingteam = building.GetTeam()
		
		if ( owner.GetPlayerClass() != Constants.ETFClass.TF_CLASS_ENGINEER )
		{
			// bail if not engie
			//printl("backed out because not engineer")
			return
		}

		if ( JUtil.GetWearableAttribute( owner, "vscript builds mini sentry", 0 ) != 0 && buildtype == OBJ_SENTRY )
		{
			//printl("on go active pulled in because mini sentry attrib")
			JUtil.fix_mini_sentry( building )
		}
	}
	
	// When a player picks up their sentry
	function OnGameEvent_player_carryobject( event )
	{
		local building = EntIndexToHScript( event.index )
		local buildtype = NetProps.GetPropInt( building, "m_iObjectType" )
		if (!building || !building.IsValid()) return
		local ismini = NetProps.GetPropBool( building, "m_bMiniBuilding" )
		//if the building is a sentry gun
		if (buildtype == OBJ_SENTRY)
		{
			//create a new script scope for the sentry
			building.ValidateScriptScope()
			local scope = building.GetScriptScope()
			if ( ismini ) // the game already does this so we do this so we're not wasting procesing for no reason
			{
				//null the existing building model scope
				scope.ThinkAboutSkin <- function() { return 0.0 }
				//restore default blueprint model
				building.SetModel(SENTRY_BLUEPRINT)
			}
			return
		}
		// if it's a dispenser
		if (buildtype == OBJ_DISPENSER)
		{
			//printl("picked up dispenser")
			building.ValidateScriptScope()
			local scope = building.GetScriptScope()
			if ( ismini )
			{
				//null the existing building model scope
				//scope.MinifyDispenser <- function() { return 0.0 } // null the scope
				scope.MinifyDispenser <- function() { self.SetModel(MINI_DISPENSER_BLUEPRINT); return 0.0 } // replace the existing scope with setting the model to the blueprint
				//swap to mini dispenser blueprint
				//building.SetModel(MINI_DISPENSER_BLUEPRINT)
			}
			return
		}
	}
	
	function CUA_ProjectileCheck(ent)
	{
		//get the owner
		//check the attribute
		//get eye angle
		//or firing pos
		//math stuff probably
		//apply velocity
		local ename = ent.GetClassname()
		if (ename.find("sentry") > 0) return // i don't remember the full projectile class name but the sentry rocket throws an exception for some reason
		
		if (ename.find("_projectile_arrow") > 0) { // arrows are weird and reset their velocity for some reason when spawned... no idea why Valve made them do this but whatever
			ent.SetContextThink("ApplyProjectileSpeed", ApplyProjectileSpeed, 0.02)
		}
		else {
			local weapon = NetProps.GetPropEntity(ent, "m_hLauncher")
			if (!weapon) return
			local forcevel = weapon.GetAttribute("vscript projectile force speed", 0)
			if (!forcevel) return
			ent.ApplyAbsVelocityImpulse(ent.GetForwardVector() * forcevel)
		}
		//printl(ename+" | " +dir+" | " +evel)
	}
	/*
	function ApplyProjectileSpeed(ent)
	{
		local ename = ent.GetClassname()
		if (ename == null) {return} // this should not happen
		local dir = ent.GetForwardVector()
		local weapon = NetProps.GetPropEntity( ent, "m_hLauncher" )
		if (weapon == null) {return}
		local forcevel = weapon.GetAttribute("vscript projectile force speed", 0)

		if (ename == "tf_projectile_arrow" || ename == "tf2c_projectile_arrow") {
			ent.ApplyAbsVelocityImpulse(dir*forcevel)
		}
	}
	*/
	function ApplyProjectileSpeed(ent)
	{
		local weapon = NetProps.GetPropEntity(ent, "m_hLauncher")
		if (!weapon) return
		local forcevel = weapon.GetAttribute("vscript projectile force speed", 0)
		if (!forcevel) return
		ent.ApplyAbsVelocityImpulse(ent.GetForwardVector() * forcevel)
	}
	//====More Attributes to stuff into here====//
}

__CollectGameEventCallbacks(CUA_CustomAttributes)

Hooks.Add(this, "OnEntitySpawned", function(entity)
{
	CUA_CustomAttributes.CUA_ProjectileCheck(entity)
}, "CUA_EntitySpawn" );

// i've only just now realized that cua is one letter off from lua and that's really funny. Timestamp September 17th, 2026, 12:34:56 PM EST
// I should throw timestamps in here every now and then just for shits and giggles
function print_cua_version()
{
	printl("J's Chaotic Ultimate Attribute Library Version :" + cua_attrib_ver)
}

// this one isn't an excerpt, it just runs after we're done making all of our functions.
//Note i'm not a squirrel expert, so this may be a completely wrong understanding of when/why this actually runs lol
// print the version of this script we're running (I would like this to wait until after mapspawn is done printing scripts but i don't know how to do that)
print_cua_version()
