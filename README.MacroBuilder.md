[quote]This is a quick release before chrismas, so don't hesitate to report bugs and suggestion in the discussion thread and i'll try to fix those on my way back[/quote]

MacroBuilder is a Project Zomboid Build 42 mod for recording, editing, saving, and replaying sequences of player actions. It uses PLib to record timed actions, serialize their arguments, rebuild them later, and validate whether they can still be executed.

The mod is intended to automate actions that the game already exposes through its timed-action system. It does not add cheats or bypass the normal game rules by design.

[h2]Features[/h2]

[list]
[*]Record player timed actions and add them to a macro.
[*]Create, rename, delete, reorder, and select macros.
[*]Edit supported action arguments through the action editor.
[*]Reorder recorded actions before saving or running them.
[*]Add special Wait and Repeat actions.
[*]Run a macro once, loop it, or continue with another macro.
[*]Import and export macro collections.
[*]Display unsupported recorded actions distinctly in the action list.
[/list]

[h2]Requirements[/h2]

[list]
[*]Project Zomboid Build 42.
[*]PLib, required by the mod (require=PixLib).
[/list]

[h2]Using MacroBuilder[/h2]

[h3]Creating a macro[/h3]

[olist]
[*]Open the MacroBuilder main window (default key ']').
[*]Add a unique name in the input box on the left, and click Add.
[*]Record actions in game. click on Record (or open it with the default key '[')
[*]Click on the red stop button
[*]Select actions and add them to the macro's action list, or add all recorded actions.
[*]Reorder, edit, or remove actions as needed.
[*]Save the action list.
[/olist]

The action window can also be used to queue and execute a selected action independently of a saved macro.

[h3]Editing actions[/h3]

Select an action and open the action editor. The available fields depend on the action and its serializers in PLib. The editor does not support editing every possible action shape. In particular, the current UI rejects editing a Special action and reports that only a single action is supported.

Some action arguments refer to game objects, inventory containers, vehicles, or world coordinates. Those references are reconstructed when the macro runs; an object may no longer be available when replayed.

[h3]Special actions[/h3]

[list]
[*][b]Wait[/b]: waits for a positive whole number of in-game minutes.
[*][b]Repeat[/b]: repeats the preceding action. The repeat count must be a positive whole number. A repeat cannot be the first action, and a repeat cannot directly repeat another repeat action.
[/list]

[h3]Execution modes[/h3]

A macro stores a setting named mode:

[list]
[*][b]Once[/b]: execute the macro once.
[*][b]Loop[/b]: restart the same action sequence after it finishes.
[*][b]Macro[/b]: after the current macro finishes, load the macro selected by modeArg and execute it.
[/list]

The mode selection UI stores these settings on the selected macro. Execution can stop when an action cannot be rebuilt or fails a PLib execution predicate.

[h2]Supported actions[/h2]

PLib currently registers [b]83 vanilla timed-action types[/b] in PTimedActionId. This is the execution/reconstruction registry, not a promise that every action has a fully descriptive display formatter or an editable UI.

The registered actions cover these areas:

[list]
[*][b]Weapons and equipment[/b]: firearm reload/unload, magazine load/unload, magazine insertion/ejection, racking, equipping and unequipping.
[*][b]Inventory and items[/b]: inventory transfer, grabbing items, wearing clothing, dropping items, fluid transfer/emptying, drinking, reading books, and taking water.
[*][b]Movement and world interaction[/b]: walking/pathfinding, getting up, moving and manipulating movable objects, opening/closing doors and windows, smashing windows, barricading, cleaning blood, destroying objects, and building.
[*][b]Crafting and skills[/b]: handcrafting, recipe research, fitness actions, resting, washing the player/clothing, and wringing clothing.
[*][b]Hotbar and devices[/b]: attaching/detaching hotbar items, toggling lights, radio actions, device media/battery actions, and dispenser bottles.
[*][b]Generators and fuel[/b]: generator interaction, plugging, activation, adding fuel, campfire/BBQ fuel, taking fuel, and gasoline operations.
[*][b]Vehicles[/b]: entering/exiting, doors and locks, engine start/stop, horn, hotwiring, mechanics UI, vehicle parts, engine work, tires, refuelling, washing, burnt-vehicle removal, and trailers.
[*][b]Special actions[/b]: Wait and Repeat are MacroBuilder control actions, not vanilla timed actions.
[/list]

For the exact registered list and argument definitions, see PTimedActionId.lua.

[h2]Known limitations[/h2]

[list]
[*]A recorded action can become unavailable if its target item, container, vehicle, world object, or location changes or disappears.
[*]Some game actions enqueue several vanilla timed actions internally. Removing individual recorded steps can make a sequence invalid; PLib predicates are used to reject several known invalid states before rebuilding an action.
[*]Vehicle interactions may require a key, a particular player position, or a valid vehicle part. The corresponding checks are implemented in PLib where registered.
[*]Walk-to actions cannot target an unloaded area. The vanilla walk-to speed limit still applies.
[*]When a movable object is picked up and placed, the game may create a new world object with a different identity. Replay therefore uses the serialized object data and matching logic rather than assuming the original runtime object identity remains valid.
[*]Corpse identities can change when the game recreates a corpse. PLib's corpse serializer uses a mod-data UUID to help identify the intended corpse.
[*]A missing action definition or unavailable serialized argument can prevent a macro from continuing.
[*]The action editor does not expose every registered action argument, and special actions are not editable through the single-action editor.
[*]Macro import/export currently uses PLib's Lua data encoding. Import files should be treated as trusted input; this format is not a security boundary.
[/list]

[h2]Storage and import/export[/h2]

WIP

[h2]Development notes[/h2]

[list]
[*]MacroBuilder-specific behavior belongs in the MacroBuilder mod.
[*]Timed-action capture, serialization, reconstruction, predicates, and action display are provided by PLib.
[*]Keep the execution registry (PTimedActionId) and the display registry (PActionDisplay) conceptually separate. A generic display does not mean an action is unsupported.
[*]When adding a timed action, define its constructor arguments and serializers, add execution predicates where required, and test recording, saving, loading, reconstruction, and replay.
[*]Test both ordinary execution and failure paths: missing items, inaccessible containers, unloaded squares, missing vehicle parts, and changed world objects.
[/list]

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
[*] Some translation
[*] This file
[/list]

What AI made, i test it heavily and tweaks it a bit to turn his work to my convinience

Workshop ID: 3860302783
Mod ID: MacroBuilder
