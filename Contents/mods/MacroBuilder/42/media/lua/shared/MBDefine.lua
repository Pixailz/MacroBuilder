MBDefine = MBDefine or ISBaseObject:derive("MBDefine")

--[[ Metadata ]]--
MBDefine.Version = getModInfoByID("MacroBuilder"):getModVersion()
-- MBDefine.Debug = 2
if MBDefine == nil and PDefine.Debug then
    MBDefine.Debug = 1
end

--[[ Action Queue ]]--
MBDefine.MaxTransferBatchSize = 20

--[[ Default Keybind ]]--
MBDefine.DefaultOpenMainWindow = Keyboard.KEY_RBRACKET
MBDefine.DefaultOpenActionWindow = Keyboard.KEY_LBRACKET

--[[ Size ]]--
MBDefine.Margin = PDefine.Margin
MBDefine.Padding = PDefine.Padding
MBDefine.ItemHeight = PDefine.ItemHeight

--[[ Main Window ]]--
MBDefine.MainWidth = 800
MBDefine.MainHeight = 500
MBDefine.MainLeftPanelSize = 175

--[[ Action Window ]]--
MBDefine.ActionWidth = 300
MBDefine.ActionHeight = 600

--[[ Edit Action Window ]]--
MBDefine.EditActionWidth = 300
MBDefine.EditActionHeight = 200

--[[ Selection Mode Window ]]--
MBDefine.RunningModeWidth = MBDefine.EditActionWidth
MBDefine.RunningModeHeight = MBDefine.EditActionHeight

--[[ Settings Window ]]--
MBDefine.SettingsWidth = 300

--[[ Color ]]--
MBDefine.DefaultOpacity = 70
MBDefine.PrimaryColor1 = PDefine.PrimaryColor1
MBDefine.PrimaryColor2 = PDefine.PrimaryColor2
MBDefine.PrimaryColor3 = PDefine.PrimaryColor3
MBDefine.PrimaryColor4 = PDefine.PrimaryColor4
MBDefine.BackgroundColor = PDefine.BackgroundColor

-- MBDefine.PrimaryColor1 = PColor.Orange400
-- MBDefine.PrimaryColor2 = PColor.Orange500
-- MBDefine.PrimaryColor3 = PColor.Orange600
-- MBDefine.PrimaryColor4 = PColor.Orange700
-- MBDefine.BackgroundColor = PColor.Black:toTable(0.5)
