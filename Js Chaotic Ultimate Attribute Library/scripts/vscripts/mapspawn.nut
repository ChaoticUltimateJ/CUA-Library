/*
THIS IS BASICALLY CUSTOM_ITEMS_GAME.txt BUT FOR VScript
To add a script to here, simply add your script path to the end of the list
*/

//Note: .nut is automatically appended
//I also do not know if this is case sensitive, but worst case scenario just assume it is.
// Folder is relative to custom/<modname>/scripts/vscripts

// This script loads on Mapspawn, meaning it's run by the map I believe. Either way it's automatically run by the game.
//Please make uniquely named tables!
local scriptsincluded=["libraries/JUtil", "attribs/CUA_CUSTOM_ATTRIBS"]

Entities.EnableEntityListening() // This allows certain attributes (anything saying "vscript projectile") to function. It is safe to comment this out if you do not intend to use these attributes,
//but they may be required by other scripts using this loader, and is run by default because of this
::VScriptDebug <- false //This is just a global var for other scripts to use to make debugging easier and provides nothing on it's own. JUtil has an entity debugger though

// DO NOT MODIFY ANY OF THE CODE BELOW UNLESS YOU GENUINELY KNOW WHAT YOU'RE DOING. I'M SORRY BUT I WILL NOT HELP YOU IF YOU MESS UP ANYTHING HERE.
// (yes, the script loader is just 10 lines, crazy right?)
if ( IsServer() )
{
	printl("Attrib VScript is loading!");
	foreach ( idx, path in scriptsincluded )
	{
		// So we know all the scripts that get loaded even if they don't shit an exception
		printl("Attempting to add " + path + " | Script number " + idx );
		try { IncludeScript(path, getroottable()); } catch (exception) { printl("failed on " + path + " | " + exception + " | Script number " + idx ); }
	}
	printl("Finished loading scripts!")
}