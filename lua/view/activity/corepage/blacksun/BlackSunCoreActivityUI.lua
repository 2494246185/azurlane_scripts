local BlackSunCoreActivityUI = class("BlackSunCoreActivityUI", import("view.activity.CorePage.CoreActivityMainScene"))

function BlackSunCoreActivityUI:getUIName()
	return "BlackSunCoreActivityUI"
end

BlackSunCoreActivityUI.optionsPath = {
	"adapt/TopPage/top/btn_home"
}

function BlackSunCoreActivityUI:init(...)
	self.topPage = self._tf:Find("adapt/TopPage")
	self.btnBack = self.topPage:Find("top/btn_back")
	self.btnSkin = self._tf:Find("adapt/btn_skin")
	self.btnDown = self._tf:Find("adapt/btnDown")
	self.btnUp = self._tf:Find("adapt/btnUp")
	self.windowList = {}
	self.pageContainer = self._tf:Find("page_list")
	self.awardWindow = AwardWindow.New(self._tf, self.event)
	self.chargeTipWindow = ChargeTipWindow.New(self._tf, self.event)

	setText(self._tf:Find("adapt/TopPage/top/deco/Text"), i18n("HelenaCoreActivity_title"))
	setText(self._tf:Find("adapt/TopPage/top/deco/Text/Text_1"), i18n("HelenaCoreActivity_title2"))

	local var_2_0

	self.tabRect = self._tf:Find("adapt/tabRect")
	self.tabs = self._tf:Find("adapt/tabRect/content")
	self.tabTpl = self.tabs:GetChild(0)
	self.tabsList = UIItemList.New(self.tabs, self.tabTpl)

	self.tabsList:make(function(arg_3_0, arg_3_1, arg_3_2)
		if arg_3_0 == UIItemList.EventUpdate then
			local var_3_0 = self.activities[arg_3_1 + 1]

			if not self.activities[arg_3_1 + 1] or self.activities[arg_3_1 + 1]:isEnd() then
				setActive(arg_3_2, false)
			elseif not self.pageDic[self.activities[arg_3_1 + 1].id] then
				warning(string.format("without page in act:", self.activities[arg_3_1 + 1].id))
			else
				self:OnToggleName(arg_3_2, self.activities[arg_3_1 + 1])

				if self.pageDic[self.activities[arg_3_1 + 1].id] ~= nil then
					local var_3_1 = self.activities[arg_3_1 + 1]:readyToAchieve()

					if self:IsImageTgName() and self:ShowTipRelyTabPic() then
						setActive(arg_3_2:Find("on/imgName/tip"), var_3_1)
						setActive(arg_3_2:Find("off/imgName/tip"), var_3_1)
					else
						setActive(arg_3_2:Find("tip"), var_3_1)
					end

					onToggle(self, arg_3_2, function(arg_4_0)
						if arg_4_0 then
							if var_2_0 ~= var_3_0.id then
								self:selectActivity(var_3_0)
							end

							var_2_0 = var_3_0.id
						end

						setActive(arg_3_2:Find("off"), not arg_4_0)
						setActive(arg_3_2:Find("on"), arg_4_0)
					end, SFX_PANEL)
				end
			end
		end
	end)

	self.switchCount = 0
	self.tabsOriginPos = self.tabs.localPosition
	self.tabScrollRect = self.tabRect:GetComponent(typeof(ScrollRect))
end

function BlackSunCoreActivityUI:didEnter()
	if self.btnDown then
		onButton(self, self.btnDown, function()
			self:ScrollTabs(1)
		end, SFX_PANEL)
	end

	if self.btnUp then
		onButton(self, self.btnUp, function()
			self:ScrollTabs(-1)
		end, SFX_PANEL)
	end

	if self.tabScrollRect then
		onScroll(self, self.tabRect, function()
			self:updateTabBtn()
		end)
	end

	BlackSunCoreActivityUI.super.didEnter(self)
end

function BlackSunCoreActivityUI:willExit()
	LeanTween.cancel(go(self.tabs))

	if BlackSunCoreActivityUI.super.willExit then
		BlackSunCoreActivityUI.super.willExit(self)
	end
end

function BlackSunCoreActivityUI:IsImageTgName()
	return true
end

function BlackSunCoreActivityUI:ActiveScenarioLayer(arg_11_1)
	self.contextData.activeScenario = arg_11_1
end

function BlackSunCoreActivityUI:setActivities(arg_12_1)
	self.activities = underscore.filter(arg_12_1 or {}, function(arg_13_0)
		return not arg_13_0:isEnd()
	end)
	self.shareData = self.shareData or ActivityShareData.New()
	self.pageDic = self.pageDic or {}

	for iter_12_0, iter_12_1 in ipairs(self.activities) do
		self:instanceActivityPage(iter_12_1)
	end

	table.sort(self.activities, CompareFuncs({
		function(arg_14_0)
			return arg_14_0:getShowPriority()
		end,
		function(arg_15_0)
			return -arg_15_0.id
		end
	}))
	self:flushTabs()
end

function BlackSunCoreActivityUI:verifyTabs(arg_16_1)
	local var_16_0 = self:getActivityIndex(arg_16_1) or self:getActivityIndex(self:GetActiveActivity()) or 1

	if var_16_0 > self.tabs.childCount then
		return
	end

	self:ScrollTabToVisible(var_16_0)
	triggerToggle(self.tabs:GetChild(var_16_0 - 1), true)
end

function BlackSunCoreActivityUI:ScrollTabToVisible(arg_17_1)
	local var_17_0 = self:GetTabLayoutGroup()
	local var_17_1 = self:GetTabStep()
	local var_17_2 = ((self.tabScrollRect or nil) and (self.tabScrollRect.viewport or self.tabRect)).rect.height
	local var_17_3 = self:GetScrollOffset()
	local var_17_4

	if var_17_0.padding.top + (arg_17_1 - 1) * var_17_1 < var_17_3 then
		var_17_4 = (arg_17_1 - 1) * var_17_1
	elseif var_17_0.padding.top + (arg_17_1 - 1) * var_17_1 + var_17_1 - var_17_0.spacing > var_17_3 + var_17_2 then
		var_17_4 = var_17_0.padding.top + (arg_17_1 - 1) * var_17_1 + var_17_1 - var_17_0.spacing - var_17_2
	end

	if var_17_4 then
		self:ScrollToOffset(var_17_4, false)
	end
end

function BlackSunCoreActivityUI:flushTabs()
	self.tabsList:align((self:GetActiveTabCount()))
	self:ScrollToOffset(self:GetScrollOffset(), false)
end

function BlackSunCoreActivityUI:GetMaxShowTabCount()
	if not self.maxShowTabCount then
		local var_19_0 = self:GetTabLayoutGroup()

		self.maxShowTabCount = math.max(1, math.floor((((self.tabScrollRect or nil) and (self.tabScrollRect.viewport or self.tabRect)).rect.height - var_19_0.padding.top + var_19_0.spacing) / self:GetTabStep()))
	end

	return self.maxShowTabCount
end

function BlackSunCoreActivityUI:GetActiveTabCount()
	return table.getCount(self.activities or {})
end

function BlackSunCoreActivityUI:GetTabLayoutGroup()
	return self.tabs:GetComponent(typeof(UnityEngine.UI.HorizontalOrVerticalLayoutGroup))
end

function BlackSunCoreActivityUI:GetTabStep()
	return self.tabTpl:GetComponent("LayoutElement").preferredHeight + self:GetTabLayoutGroup().spacing
end

function BlackSunCoreActivityUI:GetScrollOffset()
	return self.tabs.localPosition.y - self.tabsOriginPos.y
end

function BlackSunCoreActivityUI:GetMaxScrollOffset()
	local var_24_0 = self:GetActiveTabCount()

	if self.tabScrollRect then
		local var_24_1 = self:GetTabLayoutGroup()

		return math.max(0, math.max(0, var_24_0 * self:GetTabStep() - var_24_1.spacing) + var_24_1.padding.top + var_24_1.padding.bottom - (self.tabScrollRect.viewport or self.tabRect).rect.height)
	else
		return (math.max(1, var_24_0 - self:GetMaxShowTabCount() + 1) - 1) * self:GetTabStep()
	end
end

function BlackSunCoreActivityUI:ScrollTabs(arg_25_1)
	local var_25_0 = self:GetTabStep()
	local var_25_1 = self:GetScrollOffset()

	self:ScrollToOffset(arg_25_1 > 0 and (math.ceil((var_25_1 + 1) / var_25_0) + 1) * var_25_0 or (math.ceil((var_25_1 - 1) / var_25_0) - 1) * var_25_0, true)
end

function BlackSunCoreActivityUI:ScrollToOffset(arg_26_1, arg_26_2)
	arg_26_1 = math.clamp(arg_26_1, 0, self:GetMaxScrollOffset())

	if self.tabScrollRect then
		self.tabScrollRect:StopMovement()
	end

	local var_26_0 = go(self.tabs)

	LeanTween.cancel(var_26_0)

	if arg_26_2 then
		LeanTween.moveLocalY(var_26_0, self.tabsOriginPos.y + arg_26_1, 0.2):setEase(LeanTweenType.easeOutQuad):setOnComplete(System.Action(function()
			self:updateTabBtn()
		end))
	else
		self.tabs.localPosition = Vector3(self.tabs.localPosition.x, self.tabsOriginPos.y + arg_26_1, self.tabs.localPosition.z)
	end

	self:updateTabBtn()
end

function BlackSunCoreActivityUI:updateTabBtn()
	local var_28_0 = self:GetScrollOffset()
	local var_28_1 = self:GetMaxScrollOffset()

	setActive(self.btnUp, 1 < var_28_0)
	setActive(self.btnDown, var_28_0 < var_28_1 - 1)
end

function BlackSunCoreActivityUI:ShowTipRelyTabPic()
	return true
end

return BlackSunCoreActivityUI
