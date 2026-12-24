local CoreStoryTemplatePage = class("CoreStoryTemplatePage", import("view.activity.CorePage.CoreActivityPage"))

function CoreStoryTemplatePage:OnInit()
	self.bg = self._tf:Find("bg_story")
	self.ad = self._tf:Find("AD")
	self.goBtn = self._tf:Find("AD/go_btn")
	self.scenario = CoreScenarioTemplatePage.New(self._tf)

	self.scenario:SetCoreStoryPage(self)

	self.currentBG = nil
end

function CoreStoryTemplatePage:OnFirstFlush()
	onButton(self, self.goBtn, function()
		self.scenario:Load()
		self.scenario:SetActivity(self.activity)
		self.scenario:UpdateStoryTask()
		self.scenario:ActionInvoke("UpdateView")
		self:ShowScenarioLayer(true)
	end, SFX_PANEL)
end

function CoreStoryTemplatePage:OnShowFlush()
	CoreStoryTemplatePage.super.OnShowFlush(self)

	if self.coreActivityUI.contextData.activeScenario then
		self.scenario.needFocusStory = true

		triggerButton(self.goBtn)
	end
end

function CoreStoryTemplatePage:SwitchBG(arg_5_1, arg_5_2, arg_5_3)
	if not arg_5_1 or #arg_5_1 <= 0 then
		existCall(arg_5_2)

		return
	elseif arg_5_3 then
		-- block empty
	elseif table.equal(self.currentBG, arg_5_1) then
		return
	end

	self.currentBG = arg_5_1

	SetActive(self.bg, true)
	self._loader:GetImageSprite("bg/" .. arg_5_1[1].BG, "", self.bg, false)
end

function CoreStoryTemplatePage:ShowScenarioLayer(arg_6_1)
	if arg_6_1 then
		self.scenario:ActionInvoke("Show")
		self.coreActivityUI:ActiveScenarioLayer(true)
		SetActive(self.ad, false)
		SetActive(self.bg, true)
	else
		self.scenario:Hide()
		self.coreActivityUI:ActiveScenarioLayer(false)
		SetActive(self.ad, true)
		SetActive(self.bg, false)
	end
end

function CoreStoryTemplatePage:IsShowingPopWindow()
	return self.scenario:isShowing()
end

function CoreStoryTemplatePage:ClosePopWindow()
	self.scenario:Hide()
	self:ShowScenarioLayer(false)
end

return CoreStoryTemplatePage
