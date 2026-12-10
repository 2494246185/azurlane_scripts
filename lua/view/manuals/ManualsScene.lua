local ManualsScene = class("ManualsScene", import("..base.BaseUI"))

ManualsScene.PAGE = {
	SUMMARY = "summary",
	GUIDE = "guide"
}

function ManualsScene:getUIName()
	return "ManualsUI"
end

function ManualsScene:getResource()
	local var_2_0 = {
		"ui/refluxui_atlas"
	}

	table.insertto(var_2_0, ManualsScene.super.getResource(self))

	return var_2_0
end

function ManualsScene:init()
	setText(self.uiRemindText, i18n("manuals_dont_remind_today"))

	self.pages = {
		[ManualsScene.PAGE.SUMMARY] = RefluxSummaryView.New(self.uiPageContainer, self.event, self.contextData),
		[ManualsScene.PAGE.GUIDE] = RefluxGuideView.New(self.uiPageContainer, self.event, self.contextData)
	}

	eachChild(self.uiToggleContainer, function(arg_4_0)
		onToggle(self, arg_4_0, function(arg_5_0)
			if arg_5_0 then
				self:SwitchPage((tostring(arg_4_0.name)))
			end
		end, SFX_PANEL)
	end)
end

function ManualsScene:didEnter()
	self:OverlayPanel(self._tf)
	onButton(self, self.uiBackBtn, function()
		self:onBackPressed()
	end, SFX_CANCEL)
	onToggle(self, self.uiRemindToggle, function(arg_8_0)
		getProxy(RefluxProxy):SetStopRemind(arg_8_0)
	end)
	triggerToggle(self.uiRemindToggle, getProxy(RefluxProxy):GetStopRemind())
	triggerToggle(self.uiToggleContainer:Find(self.contextData.curPageName or tostring(ManualsScene.PAGE.SUMMARY)), true)
end

function ManualsScene:SwitchPage(arg_9_1)
	self.contextData.curPageName = arg_9_1

	for iter_9_0, iter_9_1 in pairs(self.pages) do
		if iter_9_0 == self.contextData.curPageName then
			iter_9_1:ExecuteAction("Show")
		else
			iter_9_1:ExecuteAction("Hide")
		end
	end
end

function ManualsScene:willExit()
	for iter_10_0, iter_10_1 in pairs(self.pages) do
		iter_10_1:Destroy()

		iter_10_1 = nil
	end

	self:UnOverlayPanel(self._tf, self._parentTf)
end

return ManualsScene
