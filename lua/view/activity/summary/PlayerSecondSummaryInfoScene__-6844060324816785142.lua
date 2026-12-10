local PlayerSecondSummaryInfoScene = class("PlayerSecondSummaryInfoScene", import("...base.BaseUI"))

function PlayerSecondSummaryInfoScene:getUIName()
	return "PlayerSecondSummaryUI"
end

function PlayerSecondSummaryInfoScene:loaderInfo()
	return "summary", AutoLoader
end

function PlayerSecondSummaryInfoScene:setActivity(arg_3_1)
	self.activityVO = arg_3_1
end

function PlayerSecondSummaryInfoScene:setPlayer(arg_4_1)
	self.palyerVO = arg_4_1
end

function PlayerSecondSummaryInfoScene:setSummaryInfo(arg_5_1)
	self.summaryInfoVO = arg_5_1
end

function PlayerSecondSummaryInfoScene:init()
	self.backBtn = self._tf:Find("bg/back_btn")
	self.pageContainer = self._tf:Find("bg/main/pages")
	self.pageFootContainer = self._tf:Find("bg/main/foots")

	GetOrAddComponent(self.pageFootContainer, typeof(CanvasGroup))
	setCanvasGroupAlpha(self.pageFootContainer, 0)
end

function PlayerSecondSummaryInfoScene:didEnter()
	if self.summaryInfoVO then
		self:initSummaryInfo()
	else
		self:emit(PlayerSummaryInfoMediator.GET_PLAYER_SUMMARY_INFO)
	end

	onButton(self, self.backBtn, function()
		if self:inAnim() then
			return
		end

		self:closeView()
	end, SFX_CANCEL)
end

function PlayerSecondSummaryInfoScene:inAnim()
	return self.inAniming or self.currPage and self.pages[self.currPage]:inAnim()
end

function PlayerSecondSummaryInfoScene:initSummaryInfo()
	self.loadingPage = SecondSummaryPage1.New(self.pageContainer:Find("page1"))

	self.loadingPage:Init(self.summaryInfoVO)

	self.pages = {}

	local function var_10_0(arg_11_0, arg_11_1, arg_11_2)
		setActive(arg_11_0, false)

		local var_11_0 = arg_11_1.New(arg_11_0)

		table.insert(self.pages, var_11_0)
		var_11_0:Init(arg_11_2)
	end

	var_10_0(self.pageContainer:Find("page2"), SecondSummaryPage2, self.summaryInfoVO)
	var_10_0(self.pageContainer:Find("page3"), SecondSummaryPage3, self.summaryInfoVO)
	var_10_0(self.pageContainer:Find("page6"), SecondSummaryPage6, self.summaryInfoVO)

	local var_10_1 = self.pageContainer:Find("page4")

	setActive(var_10_1, false)

	for iter_10_0 = 1, (#self.summaryInfoVO.medalList > 0 or nil) and math.floor((#self.summaryInfoVO.medalList - 1) / SecondSummaryPage4.PerPageCount) + 1 do
		var_10_0(cloneTplTo(var_10_1, self.pageContainer, "page4_1_" .. iter_10_0), SecondSummaryPage4, setmetatable({
			pageType = SecondSummaryPage4.PageTypeFurniture,
			samePage = iter_10_0,
			activityVO = self.activityVO
		}, {
			__index = self.summaryInfoVO
		}))
	end

	for iter_10_1 = 1, (#self.summaryInfoVO.iconFrameList > 0 or nil) and math.floor((#self.summaryInfoVO.iconFrameList - 1) / SecondSummaryPage4.PerPageCount) + 1 do
		var_10_0(cloneTplTo(var_10_1, self.pageContainer, "page4_2_" .. iter_10_1), SecondSummaryPage4, setmetatable({
			pageType = SecondSummaryPage4.PageTypeIconFrame,
			samePage = iter_10_1,
			activityVO = self.activityVO
		}, {
			__index = self.summaryInfoVO
		}))
	end

	var_10_0(self.pageContainer:Find("page5"), SecondSummaryPage5, self.summaryInfoVO)
	onButton(self, self.pageContainer:Find("page5/share"), function()
		pg.ShareMgr.GetInstance():Share(pg.ShareMgr.TypeSecondSummary)
	end, SFX_CONFIRM)
	seriesAsync({
		function(arg_13_0)
			self.inAniming = true

			self.loadingPage:Show(arg_13_0)
		end,
		function(arg_14_0)
			self.inAniming = false

			self.loadingPage:Hide()
			arg_14_0()
		end
	}, function()
		self:registerDrag()
		self:registerFootEvent(1)
	end)
end

function PlayerSecondSummaryInfoScene:registerFootEvent(arg_16_1)
	local var_16_0 = UIItemList.New(self.pageFootContainer, self.pageFootContainer:Find("dot"))

	var_16_0:make(function(arg_17_0, arg_17_1, arg_17_2)
		local var_17_0 = arg_17_1 + 1

		if arg_17_0 == UIItemList.EventUpdate then
			onToggle(self, arg_17_2, function(arg_18_0)
				if arg_18_0 then
					self.pages[var_17_0]:Show()

					self.currPage = var_17_0
				else
					self.pages[var_17_0]:Hide()
				end
			end)
		end
	end)
	var_16_0:align(#self.pages)
	setCanvasGroupAlpha(self.pageFootContainer, 1)
	triggerToggle(self.pageFootContainer:GetChild(arg_16_1 - 1), true)
end

function PlayerSecondSummaryInfoScene:registerDrag()
	self:addVerticalDrag(self._tf:Find("bg"), function()
		self:updatePageFoot(self.currPage - 1)
	end, function()
		self:updatePageFoot(self.currPage + 1)
	end)
end

function PlayerSecondSummaryInfoScene:updatePageFoot(arg_22_1)
	if self:inAnim() or not self.pages[arg_22_1] then
		return
	end

	triggerToggle(self.pageFootContainer:GetChild(arg_22_1 - 1), true)
end

function PlayerSecondSummaryInfoScene:addVerticalDrag(arg_23_1, arg_23_2, arg_23_3)
	local var_23_0 = GetOrAddComponent(arg_23_1, "EventTriggerListener")
	local var_23_1
	local var_23_2 = 0
	local var_23_3 = 50

	var_23_0:AddBeginDragFunc(function(arg_24_0, arg_24_1)
		var_23_2 = 0
		var_23_1 = arg_24_1.position
	end)
	var_23_0:AddDragFunc(function(arg_25_0, arg_25_1)
		var_23_2 = arg_25_1.position.x - var_23_1.x
	end)
	var_23_0:AddDragEndFunc(function(arg_26_0, arg_26_1)
		if var_23_2 < -var_23_3 then
			if arg_23_3 then
				arg_23_3()
			end
		elseif var_23_2 > var_23_3 and arg_23_2 then
			arg_23_2()
		end
	end)
end

function PlayerSecondSummaryInfoScene:willExit()
	for iter_27_0, iter_27_1 in pairs(self.pages) do
		iter_27_1:Dispose()
	end

	self.pages = nil
	self.currPage = nil
end

return PlayerSecondSummaryInfoScene
