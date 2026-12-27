MBActionWindow = MBActionWindow or PCollapsableWindow:derive("MBActionWindow")

function MBActionWindow:new(player)
    local o = PCollapsableWindow.new(self,
		PDefine.ScreenWidth - (MBDefine.ActionWidth + 50),
		50,
        MBDefine.ActionWidth, MBDefine.ActionHeight
    )
    o.player = player
    o.title = getText(
        "UI_MacroBuilder_ActionWindowTitle", MBDefine.Version
    )
    o.resizable = true

    o.minimumWidth = MBDefine.ActionWidth - 1
    o.minimumHeight = MBDefine.ActionHeight - 1

    o.backgroundColor = MBDefine.BackgroundColor
    o.borderColor = MBDefine.PrimaryColor1

    return o
end

function MBActionWindow:_open()
	PCollapsableWindow._open(self)
end

function MBActionWindow:initialise()
    self.MainPanel = ISPanel:new(0, 0, 0, 0)
    if MBDefine.Debug then
        self.MainPanel.backgroundColor = PColor.Red:toTable()
    end
    self:addChild(self.MainPanel)

    self.Header = ISLabel:new(
        0, 0, MBDefine.ItemHeight, "",
        1, 1, 1, 1, UIFont.Small, true
    )
    self.MainPanel:addChild(self.Header)

    self.RecordButton = ISButton:new(
        0, 0, MBDefine.ItemHeight, MBDefine.ItemHeight, ""
    )
    self.RecordButton.isBorderVisible = false
    MB.setButtonStatus(self.RecordButton, "stop")
    self.RecordButton:setOnClick(
        MBActionWindow.OnClickActionRecordButton
    )
    self.MainPanel:addChild(self.RecordButton)

    self.ActionList = PReorderableScrollingListBox:new()
    self.ActionList:setFont("Small", 3)
    self.ActionList.drawBorder = true
    self.ActionList.borderColor = MBDefine.PrimaryColor2
    self.ActionList.selectionColor = MBDefine.PrimaryColor4
    self.ActionList:setOnMouseDoubleClick(
        self, MBActionWindow.OnDoubleClickActionList
    )
    self.MainPanel:addChild(self.ActionList)

    self.action_queue = PActionQueue:new(
        self.player,
        self.ActionList,
        function(macro_id)
            return self:loadMacro(macro_id)
        end
    )

    self.ActionFunctionPanel = ISPanel:new(0, 0, 0, 0)
    if MBDefine.Debug then
        self.ActionFunctionPanel.backgroundColor = PColor.Emerald:toTable()
    end
    self.MainPanel:addChild(self.ActionFunctionPanel)

    self.ActionFunctionClear = ISButton:new(
        0, 0, MBDefine.ItemHeight, MBDefine.ItemHeight,
        getText("UI_MacroBuilder_Clear")
    )
    self.ActionFunctionClear.borderColor = MBDefine.PrimaryColor3
    self.ActionFunctionClear:setOnClick(
        MBActionWindow.OnClickActionClear
    )
    self.ActionFunctionPanel:addChild(self.ActionFunctionClear)

    self.ActionFunctionAddSelected = ISButton:new(
        0, 0, MBDefine.ItemHeight, MBDefine.ItemHeight,
        getText("UI_MacroBuilder_AddSelected")
    )
    self.ActionFunctionAddSelected.borderColor = MBDefine.PrimaryColor3
    self.ActionFunctionAddSelected:setOnClick(
        MBActionWindow.OnClickActionAddSelected
    )
    self.ActionFunctionPanel:addChild(self.ActionFunctionAddSelected)

    self.ActionFunctionAddAll = ISButton:new(
        0, 0, MBDefine.ItemHeight, MBDefine.ItemHeight,
        getText("UI_MacroBuilder_AddAll")
    )
    self.ActionFunctionAddAll.borderColor = MBDefine.PrimaryColor3
    self.ActionFunctionAddAll:setOnClick(
        MBActionWindow.OnClickActionAddAll
    )
    self.ActionFunctionPanel:addChild(self.ActionFunctionAddAll)

    self.MainPanel:setX(MBDefine.Margin)
    self.MainPanel:setY(MBDefine.Margin + self:titleBarHeight())

	-- + 10 cause label suck
    self.Header:setX(MBDefine.Padding + 10)
    self.Header:setY(MBDefine.Padding)
    self.RecordButton:setY(MBDefine.Padding)

    self.ActionList:setX(MBDefine.Padding)
    self.ActionList:setY(MBDefine.ItemHeight + MBDefine.Padding * 2)
    self.ActionList:setCanReorder(MBActionWindow.canReorderActionList)
    self.ActionList:setOnReorder(MBActionWindow.onReorderActionList)

    self.ActionFunctionPanel:setX(MBDefine.Padding)
    self.ActionFunctionPanel:setHeight(
        MBDefine.ItemHeight + MBDefine.Padding * 2
    )
    self.ActionFunctionClear:setX(MBDefine.Padding)
    self.ActionFunctionClear:setY(MBDefine.Padding)
    self.ActionFunctionClear:setHeight(MBDefine.ItemHeight)
    self.ActionFunctionAddSelected:setY(MBDefine.Padding)
    self.ActionFunctionAddSelected:setHeight(MBDefine.ItemHeight)
    self.ActionFunctionAddAll:setY(MBDefine.Padding)
    self.ActionFunctionAddAll:setHeight(MBDefine.ItemHeight)
    self:resizeWindow()
    PCollapsableWindow.initialise(self)
end

function MBActionWindow:onResize()
    ISUIElement.onResize(self)
    self:resizeWindow()
end

function MBActionWindow:resizeWindow()
    self.MainPanel:setWidth(self.width - MBDefine.Margin * 2)
    self.MainPanel:setHeight(
        self.height - self.MainPanel.y - self:resizeWidgetHeight() - MBDefine.Margin
    )

    self.RecordButton:setX(
        self.MainPanel.width - self.RecordButton.width - MBDefine.Padding
    )

    self.ActionList:setWidth(self.MainPanel.width - MBDefine.Padding * 2)

    self.ActionFunctionPanel:setY(
        self.MainPanel.height - self.ActionFunctionPanel.height - MBDefine.Padding
    )
    self.ActionFunctionPanel:setWidth(self.MainPanel.width - MBDefine.Padding * 2)
    self.ActionList:setHeight(
        self.ActionFunctionPanel.y - self.ActionList.y
    )

    local buttonWidth =
        (self.ActionFunctionPanel.width - MBDefine.Padding * 4) / 3
    self.ActionFunctionClear:setWidth(buttonWidth)
    self.ActionFunctionAddSelected:setX(
        self.ActionFunctionClear.x + buttonWidth + MBDefine.Padding
    )
    self.ActionFunctionAddSelected:setWidth(buttonWidth)
    self.ActionFunctionAddAll:setX(
        self.ActionFunctionAddSelected.x
            + buttonWidth + MBDefine.Padding
    )
    self.ActionFunctionAddAll:setWidth(buttonWidth)
end

function MBActionWindow:close()
    self:_close()
    MB.setButtonStatus(MB.MainWindow.MacroActionPlayButton, "play")
    MB.MainWindow:_open()
end
