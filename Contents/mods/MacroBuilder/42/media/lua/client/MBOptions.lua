MBOptions = MBOptions or ISBaseObject:derive("MBOptions")

MBOptions.api = PZAPI.ModOptions:create("MacroBuilder", "Macro Builder")

MBOptions.toggle_main_window = MBOptions.api:addKeyBind(
	"ToggleMainWindow",
	getText("UI_MacroBuilder_OptionsToggleMainWindow"),
	MBDefine.DefaultOpenMainWindow
)
MBOptions.toggle_action_window = MBOptions.api:addKeyBind(
	"ToggleActionWindow",
	getText("UI_MacroBuilder_OptionsToggleActionWindow"),
	MBDefine.DefaultOpenActionWindow
)
