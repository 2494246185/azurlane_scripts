local BlackSunSkinMagazinePage = class("BlackSunSkinMagazinePage", import("view.activity.CorePage.CoreActivityPage"))

BlackSunSkinMagazinePage.SHOW_AFTER_PAGE = 1
BlackSunSkinMagazinePage.SHOW_BEFORE_PAGE = 2
BlackSunSkinMagazinePage.DURATION_PARAMETER = 2000
BlackSunSkinMagazinePage.gotLenAfter = {
	755,
	158
}
BlackSunSkinMagazinePage.gotLenBefore = {
	535,
	120
}

function BlackSunSkinMagazinePage:OnInit()
	self.beforeItemList = self._tf:Find("AD/items_before")
	self.afterItemList = self._tf:Find("AD/items_after")
	self.countTf = self._tf:Find("AD/task/count")
	self.awardTf = self._tf:Find("AD/task/IconTpl")
	self.btnGroup = self._tf:Find("AD/btn_group")
	self.goAfter = self.btnGroup:Find("go_after")
	self.goBefore = self.btnGroup:Find("go_before")
	self.goBeforeMask = self.goBefore:Find("mask")
	self.notEnd = self.btnGroup:Find("not_end")
	self.notEndText = self.notEnd:Find("Text")
	self.ruleAfter = self._tf:Find("AD/task/rule1")
	self.ruleBefore = self._tf:Find("AD/task/rule2")
	self.pageIndexes = {}
	self.LTList = {}
end

function BlackSunSkinMagazinePage:OnDataSetting()
	self.taskProxy = getProxy(TaskProxy)

	self:RefreshData()
end

function BlackSunSkinMagazinePage:GetPageLink()
	return {
		self.activity:getConfig("config_client").sub_act_id
	}
end

function BlackSunSkinMagazinePage:GetTodayTimesByAct(arg_4_1)
	if arg_4_1 == nil or arg_4_1:isEnd() then
		return 0
	end

	local var_4_0 = pg.TimeMgr.GetInstance()
	local var_4_1 = var_4_0:GetServerTime()

	if var_4_1 < arg_4_1:getStartTime() then
		return 0
	end

	return (math.min((var_4_0:DiffDay(arg_4_1:getStartTime(), var_4_1) + 1) * arg_4_1:getConfig("config_id"), #arg_4_1:getConfig("config_data")))
end

function BlackSunSkinMagazinePage:GetUsedCount(arg_5_1)
	if arg_5_1 == nil then
		return 0
	end

	local var_5_0 = 0

	for iter_5_0, iter_5_1 in ipairs(arg_5_1:getConfig("config_data")) do
		if self.taskProxy:getFinishTaskById(iter_5_1) then
			var_5_0 = var_5_0 + 1
		end
	end

	return math.max(arg_5_1:getData1(), var_5_0)
end

function BlackSunSkinMagazinePage:GetAllUsed()
	return self:GetUsedCount(self.activity) + self:GetUsedCount(self.beforeActivity)
end

function BlackSunSkinMagazinePage:GetIndex(arg_7_1)
	local var_7_0 = arg_7_1:getConfig("config_data")
	local var_7_1 = #var_7_0

	for iter_7_0 = 1, #var_7_0 do
		if not self.taskProxy:getFinishTaskById(var_7_0[iter_7_0]) then
			var_7_1 = iter_7_0

			break
		end
	end

	return var_7_1
end

function BlackSunSkinMagazinePage:GetShowPage()
	if self.beforeActivity ~= nil then
		if not self.beforeActivity:isEnd() and pg.TimeMgr.GetInstance():GetServerTime() >= self.beforeActivity:getStartTime() and self:GetUsedCount(self.activity) >= #self.activity:getConfig("config_data") then
			return BlackSunSkinMagazinePage.SHOW_BEFORE_PAGE
		end
	end

	return BlackSunSkinMagazinePage.SHOW_AFTER_PAGE
end

function BlackSunSkinMagazinePage:RefreshData()
	local var_9_0 = getProxy(ActivityProxy)

	self.activity = var_9_0:getActivityById(self.activity.id) or self.activity
	self.beforeActivity = var_9_0:getActivityById(self.activity:getConfig("config_client").sub_act_id)

	local var_9_1 = self:GetShowPage()

	if self._availablePage ~= var_9_1 then
		self._availablePage = var_9_1
		self._showPage = var_9_1
	end

	self.afterRemainCnt = math.max(self:GetTodayTimesByAct(self.activity) - self:GetUsedCount(self.activity), 0)
	self.beforeRemainCnt = math.max(self:GetTodayTimesByAct(self.beforeActivity) - self:GetUsedCount(self.beforeActivity), 0)

	if self._showPage == BlackSunSkinMagazinePage.SHOW_BEFORE_PAGE then
		self.currentActivity = self.beforeActivity
		self.currentItemList = self.beforeItemList
		self.remainCnt = self.beforeRemainCnt
	elseif self._showPage == BlackSunSkinMagazinePage.SHOW_AFTER_PAGE then
		self.currentActivity = self.activity
		self.currentItemList = self.afterItemList
		self.remainCnt = self.afterRemainCnt
	end

	self._index = self.pageIndexes[self._showPage] or self:GetIndex(self.currentActivity)
	self.pageIndexes[self._showPage] = self._index
end

function BlackSunSkinMagazinePage:OnFirstFlush()
	onButton(self, self.goAfter, function()
		self:SwitchPage(BlackSunSkinMagazinePage.SHOW_AFTER_PAGE)
	end, SFX_PANEL)
	onButton(self, self.goBefore, function()
		self:SwitchPage(BlackSunSkinMagazinePage.SHOW_BEFORE_PAGE)
	end, SFX_PANEL)
	setText(self.notEndText, i18n("BlackSunSkinMagazinePage_tip"))
	setText(self.goBeforeMask:Find("Text"), i18n("BlackSunSkinMagazinePage_tip_readAll"))
	setText(self.awardTf:Find("get/tip/Text"), i18n("SkinMagazinePage2_tip"))
end

function BlackSunSkinMagazinePage:OnUpdateFlush()
	self:OnDataSetting()
	self:StopItemTweens()

	local var_13_0 = self.beforeActivity ~= nil and not self.beforeActivity:isEnd() and pg.TimeMgr.GetInstance():GetServerTime() >= self.beforeActivity:getStartTime()

	setActive(self.beforeItemList, self._showPage == BlackSunSkinMagazinePage.SHOW_BEFORE_PAGE)
	setActive(self.afterItemList, self._showPage == BlackSunSkinMagazinePage.SHOW_AFTER_PAGE)
	setActive(self.goAfter, self._showPage == BlackSunSkinMagazinePage.SHOW_BEFORE_PAGE)
	setActive(self.goBefore, self._showPage == BlackSunSkinMagazinePage.SHOW_AFTER_PAGE and var_13_0)
	setActive(self.goBeforeMask, self._availablePage == BlackSunSkinMagazinePage.SHOW_AFTER_PAGE)
	setActive(self.notEnd, self._showPage == BlackSunSkinMagazinePage.SHOW_AFTER_PAGE and not var_13_0)
	setActive(self.ruleBefore, self._showPage == BlackSunSkinMagazinePage.SHOW_BEFORE_PAGE)
	setActive(self.ruleAfter, self._showPage == BlackSunSkinMagazinePage.SHOW_AFTER_PAGE)
	self:UpdateItemList(self.currentActivity, self.currentItemList)
	self:UpdateDrop(self.currentActivity)

	if not self.playingStory then
		local var_13_1 = {}

		self:UpdateStories(self.activity, var_13_1)

		if self.beforeActivity ~= nil then
			self:UpdateStories(self.beforeActivity, var_13_1)
		end

		if #var_13_1 > 0 then
			self.playingStory = true

			pg.NewStoryMgr.GetInstance():SeriesPlay(var_13_1, function()
				self.playingStory = false
			end)
		end
	end
end

function BlackSunSkinMagazinePage:SwitchPage(arg_15_1)
	self:RefreshData()

	if arg_15_1 == BlackSunSkinMagazinePage.SHOW_BEFORE_PAGE and self._availablePage ~= BlackSunSkinMagazinePage.SHOW_BEFORE_PAGE then
		return
	end

	self._showPage = arg_15_1

	self:OnUpdateFlush()
end

function BlackSunSkinMagazinePage:UpdateDrop(arg_16_1)
	local var_16_0 = arg_16_1:getConfig("config_data")[self._index]
	local var_16_1 = var_16_0 and self.taskProxy:getTaskVO(var_16_0)

	setActive(self.awardTf, var_16_1 ~= nil)
	setText(self.countTf, self.remainCnt)

	if not var_16_1 then
		return
	end

	local var_16_2 = Drop.Create(var_16_1:getConfig("award_display")[1])

	updateDrop(self.awardTf, var_16_2)

	local var_16_3 = self.taskProxy:getFinishTaskById(var_16_0) ~= nil

	setActive(self.awardTf:Find("got"), var_16_3)
	setActive(self.awardTf:Find("get"), self.remainCnt > 0 and not var_16_3 and var_16_1:isFinish())
	onButton(self, self.awardTf:Find("get"), function()
		self:RefreshData()

		local var_17_0 = self.taskProxy:getTaskById(var_16_0)

		if self.currentActivity.id ~= arg_16_1.id or self.remainCnt <= 0 or not var_17_0 then
			self:OnUpdateFlush()

			return
		end

		self:emit(ActivityMediator.ON_TASK_SUBMIT, var_17_0, function(arg_18_0)
			if arg_18_0 then
				local var_18_0 = getProxy(ActivityProxy)
				local var_18_1 = var_18_0:getActivityById(arg_16_1.id)
				local var_18_2 = self:GetUsedCount(var_18_1)

				if var_18_1.data1 ~= var_18_2 then
					var_18_1.data1 = var_18_2

					var_18_0:updateActivity(var_18_1)
				end

				self:RefreshData()
			end
		end)
	end, SFX_CONFIRM)
	onButton(self, self.awardTf, function()
		self:emit(BaseUI.ON_DROP, var_16_2)
	end)
end

function BlackSunSkinMagazinePage:UpdateItemList(arg_20_1, arg_20_2, arg_20_3)
	local var_20_0 = arg_20_1:getConfig("config_data")
	local var_20_1

	if arg_20_2 == self.afterItemList then
		var_20_1 = BlackSunSkinMagazinePage.gotLenAfter or BlackSunSkinMagazinePage.gotLenBefore
	end

	for iter_20_0 = 1, arg_20_2.childCount do
		local var_20_2 = arg_20_2:GetChild(iter_20_0 - 1)
		local var_20_3 = var_20_0[iter_20_0]

		setActive(var_20_2, true)

		local var_20_4 = var_20_2:Find("expand")
		local var_20_5 = var_20_2:Find("close")
		local var_20_6 = var_20_2:GetComponent(typeof(LayoutElement))
		local var_20_7 = iter_20_0 == self._index
		local var_20_8 = var_20_6.preferredWidth
		local var_20_9

		if iter_20_0 == self._index then
			var_20_9 = var_20_4.rect.width or var_20_5.rect.width
		end

		local var_20_10 = var_20_7 and 0 or 1

		var_20_4:GetComponent(typeof(Image)).raycastTarget = var_20_7
		var_20_5:GetComponent(typeof(Image)).raycastTarget = not var_20_7

		if not var_20_4.gameObject.activeSelf then
			setImageAlpha(var_20_4, 0)
		end

		if not var_20_5.gameObject.activeSelf then
			setImageAlpha(var_20_5, 0)
		end

		setActive(var_20_4, true)
		setActive(var_20_5, true)

		if arg_20_3 and var_20_8 ~= var_20_9 then
			local var_20_11 = math.abs(var_20_9 - var_20_8) / BlackSunSkinMagazinePage.DURATION_PARAMETER

			table.insert(self.LTList, LeanTween.value(go(var_20_2), var_20_8, var_20_9, var_20_11):setEase(LeanTweenType.easeOutSine):setOnUpdate(System.Action_float(function(arg_21_0)
				var_20_6.preferredWidth = arg_21_0
			end)).uniqueId)
			setImageAlpha(var_20_5, var_20_10)
			table.insert(self.LTList, LeanTween.alpha(var_20_4, 1 - var_20_10, var_20_11):setEase(LeanTweenType.easeOutSine).uniqueId)
		else
			var_20_6.preferredWidth = var_20_9

			setImageAlpha(var_20_5, var_20_10)
			setImageAlpha(var_20_4, 1 - var_20_10)
		end

		local var_20_12 = var_20_2:Find("got")
		local var_20_13 = {}

		if var_20_7 then
			var_20_13.x = var_20_1[1] or var_20_1[2]
		end

		setSizeDelta(var_20_12, var_20_13)
		setActive(var_20_12, self.taskProxy:getFinishTaskById(var_20_3) ~= nil)
		onButton(self, var_20_2, function()
			self:SelectItem(iter_20_0)
		end, SFX_PANEL)
	end
end

function BlackSunSkinMagazinePage:SelectItem(arg_23_1)
	if self._index == arg_23_1 then
		return
	end

	self:StopItemTweens()

	self._index = arg_23_1
	self.pageIndexes[self._showPage] = arg_23_1

	self:UpdateItemList(self.currentActivity, self.currentItemList, true)
	self:UpdateDrop(self.currentActivity)
end

function BlackSunSkinMagazinePage:UpdateStories(arg_24_1, arg_24_2)
	local var_24_0 = arg_24_1:getConfig("config_client")
	local var_24_1 = pg.NewStoryMgr.GetInstance()

	local function var_24_2(arg_25_0)
		if type(arg_25_0) == "string" then
			arg_25_0 = {
				arg_25_0
			}
		end

		for iter_25_0, iter_25_1 in ipairs(arg_25_0 or {}) do
			if not var_24_1:IsPlayed(iter_25_1) and not table.contains(arg_24_2, iter_25_1) then
				table.insert(arg_24_2, iter_25_1)
			end
		end
	end

	local var_24_3 = arg_24_1:getConfig("config_data")
	local var_24_4 = #var_24_3 > 0 and self:GetUsedCount(arg_24_1) >= #var_24_3

	if arg_24_1.id == self.currentActivity.id or var_24_4 then
		var_24_2(var_24_0.first_story)
	end

	for iter_24_0, iter_24_1 in ipairs(var_24_3) do
		if self.taskProxy:getFinishTaskById(iter_24_1) and var_24_0.story then
			var_24_2(var_24_0.story[iter_24_0])
		end
	end

	if var_24_4 then
		var_24_2(var_24_0.end_story)
	end
end

function BlackSunSkinMagazinePage:StopItemTweens()
	for iter_26_0, iter_26_1 in ipairs(self.LTList) do
		LeanTween.cancel(iter_26_1)
	end

	self.LTList = {}
end

function BlackSunSkinMagazinePage:OnShowFlush()
	if self.activity then
		self:OnUpdateFlush()
	end
end

function BlackSunSkinMagazinePage:OnHideFlush()
	self:StopItemTweens()
end

function BlackSunSkinMagazinePage:OnDestroy()
	self:StopItemTweens()
end

return BlackSunSkinMagazinePage
