[quote]This is a quick release before chrismas, so don't hesitate to report bugs and suggestion in the discussion thread and i'll try to fix those on my way back[/quote]

MacroBuilder lets you record what your character does, save it as a macro, and replay it whenever you want.

It only automates actions the game already lets you do. By design, it does not add cheats or bypass the normal game rules: before replaying an action, it checks that it is still possible.

[h2]Features[/h2]

[list]
[*]Record your actions and add them to a macro.
[*]Create, rename, duplicate, delete, and reorder macros.
[*]Reorder, edit, or remove the actions of a macro.
[*]Add special actions: Wait, Repeat, and Path Find.
[*]Run a macro once, loop it, or continue with another macro.
[*]Recorded actions that are not supported are shown differently in the list.
[*]Choose a color theme and the opacity of the windows.
[*]The main window and the action window remember their position and size.
[/list]

[h2]Requirements[/h2]

[list]
[*]Project Zomboid Build 42.
[*]PLib (Mod ID: PixLib).
[/list]

[h2]Using MacroBuilder[/h2]

[h3]Creating a macro[/h3]

[olist]
[*]Open the main window (default key ']').
[*]Type a unique name in the box on the left (3 to 50 characters), and click Add in the list below.
[*]Select your macro, then click Record to open the action window (default key '[').
[*]Click the round button at the top right of the action window to start recording, do your actions in game, then click it again to stop.
[*]Add the selected action to the macro, or add all of them.
[*]Reorder, edit, or remove actions as needed.
[*]Click Save, then the play button.
[/olist]

Both keys can be changed in the game's mod options.

[h3]Editing actions[/h3]

Select an action and click Edit action. What you can change depends on the action. Special actions and grouped actions cannot be edited: remove them and add them again.

[h3]Special actions[/h3]

Click Special in the main window to add one:

[list]
[*][b]Wait[/b]: waits for a number of in-game minutes.
[*][b]Repeat[/b]: runs the previous action several times. The number is the total, including the first time. It cannot be the first action, and cannot repeat another Repeat.
[*][b]Path Find[/b]: walks to an x,y,z position, even far away. Past the loaded area, your character walks in a straight line, so an obstacle there can stop the macro.
[/list]

[h3]Running modes[/h3]

[list]
[*][b]Once[/b]: runs the macro once.
[*][b]Loop[/b]: starts the macro again when it finishes.
[*][b]Macro[/b]: runs another macro when this one finishes.
[/list]

A macro stops when one of its actions is no longer possible, and a message tells you why.

[h3]Settings[/h3]

Click the gear icon at the top right of the main window to:

[list]
[*]Choose a theme: Green, Black, Red, Orange, Yellow, Blue, Purple, or Pink.
[*]Change the opacity of the windows.
[*]Reset the position and size of the main window or the action window.
[*]Export or import your macros.
[/list]

[h2]Supported actions[/h2]

[b]85 types of game actions[/b] can be recorded and replayed:

[list]
[*][b]Weapons and equipment[/b]: firearm reload/unload, magazine load/unload, magazine insertion/ejection, racking, equipping and unequipping.
[*][b]Inventory and items[/b]: inventory transfer, grabbing items, wearing clothing, dropping items, fluid transfer/emptying, drinking, reading books, and taking water.
[*][b]Movement and world interaction[/b]: walking/pathfinding, getting up, moving and manipulating movable objects, opening/closing doors and windows, smashing windows, barricading, cleaning blood, destroying objects, and building.
[*][b]Crafting and skills[/b]: handcrafting, recipe research, fitness actions, resting, washing the player/clothing, and wringing clothing.
[*][b]Hotbar and devices[/b]: attaching/detaching hotbar items, toggling lights, light bulbs, radio actions, device media/battery actions, stoves, plugging/unplugging, and dispenser bottles.
[*][b]Generators and fuel[/b]: generator interaction, plugging, activation, adding fuel, campfire/BBQ fuel, taking fuel, and gasoline operations.
[*][b]Vehicles[/b]: entering/exiting, doors and locks, engine start/stop, horn, hotwiring, mechanics UI, vehicle parts, engine work, tires, refuelling, washing, burnt-vehicle removal, and trailers.
[/list]

[h2]Known limitations[/h2]

[list]
[*]An action can no longer be replayed if its item, container, vehicle, object, or location has changed or disappeared.
[*]The game sometimes splits one action into several steps. Removing one of these steps can make the macro fail.
[*]Vehicle actions may need a key, the right seat or position, or a specific part.
[*]Recorded walk-to actions cannot reach an area that is not loaded. Use Path Find for long distances.
[*]Moved furniture and corpses can be recreated by the game. MacroBuilder tries to find the right one again, but it may not always succeed.
[/list]

[h2]Storage and import/export[/h2]

Macros are stored in your save. The theme and opacity are shared by all your saves.

To copy your macros to another save, or share them:

[olist]
[*]Click Export in the settings. This writes Zomboid/mod_storage/macrobuilder/MacroBuilder_macros.lua, and replaces the previous export.
[*]To use a file from someone else, put it in that folder with the same name.
[*]In the other save, click Import. This replaces all the macros of that save.
[/olist]

Only saved macros are exported. If the file is not valid, your macros are not changed.

The file is read as data and never run as code, but an imported macro can still drop or destroy your items: check its actions before running it.

[h2]Reporting issues[/h2]

When reporting an issue, include:

[list]
[*]The action name and the steps needed to reproduce it.
[*]Whether it happens while recording, editing, saving, loading, or replaying.
[*]Relevant Project Zomboid and mod versions.
[*]The expected behavior and the actual behavior.
[*]Relevant PLib/MacroBuilder log output.
[/list]

Not tested on multiplayer, but should work, review on that greatly appreciated

Safe to add/remove mid-game

[h2]Note on AI usage[/h2]

[quote]this part is not writen by AI[/quote]

Everything was made by me, except for:

[list]
[*] client/MBStorage, MBStorage:exportMacros(filename) and MBStorage:importMacros(filename)
[*] client/UI/SettingsWindow
[*] client/UI/MainWindow, the gear button
[*] client/MBOptions, the theme and opacity options
[*] Some translation
[*] This file
[/list]

What AI made, i test it heavily and tweaks it a bit to turn his work to my convinience
