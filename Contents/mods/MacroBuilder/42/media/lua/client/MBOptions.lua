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

MBOptions.theme = MBOptions.api:addComboBox(
	"Theme",
	getText("UI_MacroBuilder_Theme")
)
for i, theme in ipairs(PTheme.List) do
	MBOptions.theme:addItem("UI_PLib_Theme" .. theme.id, i == 1)
end
MBOptions.theme.onChangeApply = function(_, selected)
	PTheme.apply(selected)
end

MBOptions.opacity = MBOptions.api:addSlider(
	"Opacity",
	getText("UI_MacroBuilder_Opacity"),
	0, 100, 5, MBDefine.DefaultOpacity
)
MBOptions.opacity.onChangeApply = function(_, value)
	PTheme.setOpacity(value)
end

function MBOptions.set(option, value)
	option:setValue(value)
	option:onChangeApply(value)
	PZAPI.ModOptions:save()
end
