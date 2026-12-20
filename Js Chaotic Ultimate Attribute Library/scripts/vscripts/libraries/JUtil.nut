/*====CHAOTICULTIMATEJ UTILIB!====//
//MADE WITHOUT AI BECAUSE AI DOES//
//NOTHING GOOD AND IS VERY EVIL!!//
//	THIS CODE IS DOCUMENTED TO	 //
//	TEACH HUMANS! NOT CLANKERS!	 //
//=-===========================-=*/

/*	Models!	*/

// Edited sentry model from SquidEevee
const MINI_SENTRY_MODEL = "models/buildables/sentry1_mini_4team.mdl"
const MINI_SENTRY_MODEL_BUILDINGANIM = "models/buildables/sentry1_mini_4team_heavy.mdl"
const SENTRY_BLUEPRINT = "models/buildables/sentry1_blueprint.mdl"

// Mini Dispenser model (rip, Neodos)
const MINI_DISPENSER_MODEL = "models/buildables/dispenser_mini_light.mdl"
const MINI_DISPENSER_MODEL_BUILDINGANIM = "models/buildables/dispenser_mini.mdl"
const MINI_DISPENSER_BLUEPRINT = "models/buildables/mini_dispenser_blueprint.mdl"

// Precaches for both beforehand so we don't cause any server hitches with SetModelSimple (yes, it precaches on demand, but i am just worried about it causing lag :p)
PrecacheModel(MINI_SENTRY_MODEL)
PrecacheModel(MINI_SENTRY_MODEL_BUILDINGANIM)

PrecacheModel(MINI_DISPENSER_MODEL)
PrecacheModel(MINI_DISPENSER_MODEL_BUILDINGANIM)
PrecacheModel(MINI_DISPENSER_BLUEPRINT)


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

//HUGE utility table! For all scripts to be able to call as long as this loads first!
::JUtil <- {
	// this is the function that actually fixes the mini sentry
	// it's based on SquidEevee's mini sentry fix which is based on mrglaster's too many building script
	function fix_mini_sentry( sentry )
	{
		if ( !sentry ) return
		
		// Create Script scope for the sentry and invent a function to insert into the sentry's "brain" here
		sentry.ValidateScriptScope()
		local scope = sentry.GetScriptScope() // i think this means the function will run as "Self" and not "Buliding"
		scope.ThinkAboutSkin <- function() // probably the most cursed function name I will ever write in my life
		{
			if ( !self.IsValid() ) return null // am i real (bots frequently tend to build and det sentries for seemingly no good reason so we need to do this so the log doesnt flood when we play with bots who happen to have this attrib)
			local level = NetProps.GetPropInt(self, "m_iUpgradeLevel") // construction level
			local pb = NetProps.GetPropFloat(self, "m_flPercentageConstructed") // percent built
			local team = self.GetTeam()
			
			switch (team)
			{
				case 2:		EntFireByHandle(self, "skin", "4", 0, self, self); break	//RED
				case 3:		EntFireByHandle(self, "skin", "5", 0, self, self); break	//BLU
				case 4:		EntFireByHandle(self, "skin", "6", 0, self, self); break	//GRN
				case 5:		EntFireByHandle(self, "skin", "7", 0, self, self); break	//YLW
				default:	EntFireByHandle(self, "skin", "0", 0, self, self); break	//theres no GRY skin but if there was I'd use it
			}
			
			if ( pb < 1.0 )
			{
				// "will ya' at least look like yer buildin'" -- Engineer
				if ( self.GetModelName() != MINI_SENTRY_MODEL_BUILDINGANIM )
				{
					self.SetModel(MINI_SENTRY_MODEL_BUILDINGANIM)
					self.SetSequence(self.LookupSequence("build"))
				}
			}
			else
			{
				self.SetModel(MINI_SENTRY_MODEL)
				return null
			}
			
			return 0.0 // this does probably mean the sentry is constantly thinking about skin... horrifying
		}
		AddThinkToEnt( sentry, "ThinkAboutSkin" )
	}

	// was going to do some complicated bullshit but minifying it is fine too
	function disable_building_upgrade( building )
	{
		if ( building != null && building.IsValid() )
			NetProps.SetPropBool( building, "m_bMiniBuilding", true )
		else
			printl( "invalid building" )
	}

	function apply_mini_dispenser( dispenser )
	{
		if ( !dispenser ) return
		disable_building_upgrade( dispenser ) // disable upgrades on ourself since we don't have any other models
		// Do basically the same thing as fix_mini_sentry
		
		dispenser.ValidateScriptScope()
		local scope = dispenser.GetScriptScope() // we run the function as "self" now because this snippet now is basically injected into the dispenser's "brain"
		scope.MinifyDispenser <- function() // much less cursed than "think about skin" lmao
		{
			if ( !self.IsValid() ) return null // am i real (see the same comment on the mini sentry fix)
			local level = NetProps.GetPropInt(self, "m_iUpgradeLevel") // construction level
			local pb = NetProps.GetPropFloat(self, "m_flPercentageConstructed") // percent built
			local builder = NetProps.GetPropEntity(self, "m_hBuilder")
			//local team = self.GetTeam() // this probably isn't needed since the mini dispenser is an entirely new model with the skins in the same order as normal
			
			/*switch (team)
			{
				case 2:		EntFireByHandle(self, "skin", "0", 0, self, self); break	//RED
				case 3:		EntFireByHandle(self, "skin", "1", 0, self, self); break	//BLU
				case 4:		EntFireByHandle(self, "skin", "2", 0, self, self); break	//GRN
				case 5:		EntFireByHandle(self, "skin", "3", 0, self, self); break	//YLW
				default:	EntFireByHandle(self, "skin", "0", 0, self, self); break	//theres no GRY skin but if there was I'd use it
			}
			*/
			//printl("checking for if engi still has mini dispenser attrib")
			// This should only check for the attrib if the builder is alive
			if ( builder && builder.IsAlive() && GetWearableAttribute( builder, "vscript builds mini dispenser", 0 ) == 0 )
			{
				self.AcceptInput("RemoveHealth", self.GetHealth().tostring(), null, null) // "KILL YOURSELF"
				return 0.0
			}
			//printl("check passed")
			if ( pb < 1.0 )
			{
				//printl("playing buildanim for dispenser")
				// "will ya' at least look like yer buildin'" -- Engineer
				if ( self.GetModelName() != MINI_DISPENSER_MODEL_BUILDINGANIM )
				{
					self.SetModel(MINI_DISPENSER_MODEL_BUILDINGANIM)
					self.SetSequence(self.LookupSequence("build"))
				}
			}
			else
			{
				self.SetMaxHealth(100)
				self.SetModel(MINI_DISPENSER_MODEL)
				return null
			}
			
			return 0.0
		}
		AddThinkToEnt( dispenser, "MinifyDispenser" )
	}

	function custom_building_model( building, buildtype ) //okay yeah now i see why i didn't do it like this
	{
		if ( !building ) return
		building.ValidateScriptScope()
		local scope = building.GetScriptScope()
		if ( buildtype == OBJ_SENTRY )
		{
			scope.CustomBuildingModel <- function()
			{
				if ( !self.IsValid() ) return null
				local level = NetProps.GetPropInt(self, "m_iUpgradeLevel")
				local pb = NetProps.GetPropFloat(self, "m_flPercentageConstructed")
				local builder = NetProps.GetPropEntity(self, "m_hBuilder")
				local buildingmodel = GetWearableAttribute( builder, "vscript replace sentry model", "" )
				if ( builder && builder.IsAlive() && GetWearableAttribute( builder, "vscript replace sentry model", "" ) == null )
				{
					self.AcceptInput("RemoveHealth", self.GetHealth().tostring(), null, null)
					return 0.0
				}
				if ( pb < 1.0 )
				{
					if ( self.GetModelName() != buildingmodel )
					{
						self.SetModelSimple(buildingmodel)
						self.SetSequence(self.LookupSequence("build"))
					}
				}
				else
				{
					self.SetModelSimple(buildingmodel)
					return null
				}
			}
		}
		if ( buildtype == OBJ_DISPENSER )
		{
			scope.CustomBuildingModel <- function()
			{
				if ( !self.IsValid() ) return null
				local level = NetProps.GetPropInt(self, "m_iUpgradeLevel")
				local pb = NetProps.GetPropFloat(self, "m_flPercentageConstructed")
				local builder = NetProps.GetPropEntity(self, "m_hBuilder")
				local buildingmodel = GetWearableAttribute( builder, "vscript replace dispenser model", "" )
				if ( builder && builder.IsAlive() && GetWearableAttribute( builder, "vscript replace dispenser model", "" ) == null )
				{
					self.AcceptInput("RemoveHealth", self.GetHealth().tostring(), null, null)
					return 0.0
				}
				if ( pb < 1.0 )
				{
					if ( self.GetModelName() != buildingmodel )
					{
						self.SetModelSimple(buildingmodel)
						self.SetSequence(self.LookupSequence("build"))
					}
				}
				else
				{
					self.SetModelSimple(buildingmodel)
					return null
				}
			}
		}
		AddThinkToEnt( building, "CustomBuilding" )
	}

	// im just going to make this it's own function so it's not bloating code that needs it
	function get_workable_maxarmor( classidx, defaultval )
	{
		local armor = 0
		if ( classidx == 0 )
		{
			printl("messed up classidx on get_workable_maxarmor")
			return defaultval
		}
		switch( classidx )
		{
			case Constants.ETFClass.TF_CLASS_SCOUT:			armor = ARM_SCOUT; break
			case Constants.ETFClass.TF_CLASS_SOLDIER:		armor = ARM_SOLDIER; break
			case Constants.ETFClass.TF_CLASS_PYRO:			armor = ARM_PYRO; break
			
			case Constants.ETFClass.TF_CLASS_DEMOMAN:		armor = ARM_DEMOMAN; break
			case Constants.ETFClass.TF_CLASS_HEAVYWEAPONS:	armor = ARM_HEAVY; break
			case Constants.ETFClass.TF_CLASS_ENGINEER:		armor = ARM_ENGINEER; break
			
			case Constants.ETFClass.TF_CLASS_MEDIC:			armor = ARM_MEDIC; break
			case Constants.ETFClass.TF_CLASS_SNIPER:		armor = ARM_SNIPER; break
			case Constants.ETFClass.TF_CLASS_SPY:			armor = ARM_SPY; break
			
			case Constants.ETFClass.TF_CLASS_CIVILIAN:		armor = ARM_CIV; break
			/* // for if the above stops working for whatever reason
			case 1:		armor = ARM_SCOUT; break
			case 2:		armor = ARM_SNIPER; break
			case 3:		armor = ARM_SOLDIER; break
			
			case 4:		armor = ARM_DEMOMAN; break
			case 5:		armor = ARM_MEDIC; break
			case 6:		armor = ARM_HEAVY; break
			
			case 7:		armor = ARM_PYRO; break
			case 8:		armor = ARM_SPY; break
			case 9:		armor = ARM_ENGINEER; break
			
			case 10:	armor = ARM_CIV; break
			*/
			default:	armor = defaultval; break
		}
		return armor
	}

	function simpleequip( player, schemaname )
	{
		// maybe need to check some things beforehand... also, I have nothing to do with the lag caused here. it's an issue with how TF2 does things and the Classified team said they can't do anything about it right now...
		player.GenerateAndWearItem( schemaname ) // oh good they just have this as a thing now that's great
	}

	function print_weapons( player )
	{
		local count = 0
		for (local i = 0; i < 8; i++)
		{
			local held_weapon = NetProps.GetPropEntityArray(player, "m_hMyWeapons", i)
			
			if (held_weapon == null)
			{ continue }
			local weaponname = held_weapon.GetClassname()
			printl("weapon found " + weaponname + " at " + i )
		}
		for (local wearable = player.FirstMoveChild(); wearable != null; wearable = wearable.NextMovePeer())
		{
			if (wearable.GetClassname() != "tf_wearable")
			{ continue }
			count++
		}
		printl("and found " + count + " wearables")
	}

	// Below are excerpts from other scripts written by other people, and may or may not be used with permission.

	// Get Wearable Attribute Function, credits go to "IAmTheOneWhoStoleYourClock :)"
	// Their GitHub account: https://github.com/IAmTheOneWhoStoleYourClock
	// I think their GB username is the same or similar

	function GetWearableAttribute(player, attribname, basenum)
	{
		if ( typeof(basenum) == is_INT || typeof(basenum) == is_flt )
		{
			if ( basenum != 0 ) // not clock here, but since we mult by basenum, 0 breaks it because anything * 0 = 0 which unfortunately sorta means we gotta invert the way the normal "activeweapon.GetAttribute()" works, 
			{
				local returnvalue = basenum
				for (local i = 0; i < 8; i++)
				{
					local held_weapon = NetProps.GetPropEntityArray(player, "m_hMyWeapons", i)
					if (held_weapon == null)
						continue
					returnvalue *= held_weapon.GetAttribute(attribname, 1)
				}
				for (local wearable = player.FirstMoveChild(); wearable != null; wearable = wearable.NextMovePeer())
				{
					if (wearable.GetClassname() != "tf_wearable")
						continue
					returnvalue *= wearable.GetAttribute(attribname, 1)
				}
				returnvalue *= player.GetCustomAttribute(attribname, 1)
				return returnvalue
			}
			else if ( basenum == 0 ) // or we could do this which basically treats it as additive, it's an edited copy of the code above, edited by me (J) to, well, handle additive attribs lol not sure why this wasn't in the original snippet i pulled from but whatever lol
			{
				local returnvalue = basenum
				for (local i = 0; i < 8; i++)
				{
					local held_weapon = NetProps.GetPropEntityArray(player, "m_hMyWeapons", i)
					if (held_weapon == null)
						continue
					returnvalue += held_weapon.GetAttribute(attribname, 0)
				}
				for (local wearable = player.FirstMoveChild(); wearable != null; wearable = wearable.NextMovePeer())
				{
					if (wearable.GetClassname() != "tf_wearable")
						continue
					returnvalue += wearable.GetAttribute(attribname, 0)
				}
				returnvalue += player.GetCustomAttribute(attribname, 0)
				return returnvalue
			}
		}
		else if ( basenum == "" ) // this is the above but specifically for string attribs i hope
		{
			local returnvalue = basenum
			for (local i = 0; i < 8; i++)
			{
				local held_weapon = NetProps.GetPropEntityArray(player, "m_hMyWeapons", i)
				if (held_weapon == null)
					continue
				returnvalue += held_weapon.GetAttributeString(attribname, "")
			}
			for (local wearable = player.FirstMoveChild(); wearable != null; wearable = wearable.NextMovePeer())
			{
				if (wearable.GetClassname() != "tf_wearable")
					continue
				returnvalue += wearable.GetAttributeString(attribname, "")
			}
			//returnvalue += player.GetCustomAttribute(attribname, 0) // it's not a number so there's no math involved
			if (returnvalue == "") return null // throw back null if we don't get anything
			return returnvalue
		}
	}
	// -- End of snippet --

	// Huge thanks to whoever on tf2maps wrote this.
	function GetReserveAmmo(player, weapon)
	{
		return NetProps.GetPropInt(player, "m_iAmmo.00" + weapon.GetPrimaryAmmoType());
	}

	function SetReserveAmmo(player, weapon, amount) // modified by me to automatically try the player's active weapon
	{
		if (weapon != null)
		{
			NetProps.SetPropInt(player, "m_iAmmo.00" + weapon.GetPrimaryAmmoType(), amount);
		}
		else
		{
			local active_weapon = player.GetActiveWeapon()
			NetProps.SetPropInt(player, "m_iAmmo.00" + active_weapon.GetPrimaryAmmoType(), amount);
		}
	}
	// -- End of snippet --
}

JUtilDebug <- {
	function PrintEntityInfo(ent) {
		local dir = ent.GetForwardVector()
		local ename = ent.GetClassname()
		local evel = ent.GetAbsVelocity()
		printl(ename+" | " +dir+" | " +evel)
	}
}

if (VScriptDebug) {
	Hooks.Add(this, "OnEntitySpawned", function(entity)
	{
		JUtilDebug.PrintEntityInfo(entity)
	}, "JUtil_DebugEntitySpawn" );
}
