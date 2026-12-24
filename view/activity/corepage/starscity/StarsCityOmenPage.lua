local StarsCityOmenPage = class("StarsCityOmenPage", import("view.activity.CorePage.CoreLoginTemplatePage"))

function StarsCityOmenPage:OnInit()
	self.bg = self._tf:Find("bg")
	self.dayTF = self.bg:Find("total_progress/day")
	self.maxDayTF = self.bg:Find("total_progress/max_day")
	self.item = self.bg:Find("item")
	self.items = self.bg:Find("items")
	self.uilist = UIItemList.New(self.items, self.item)
	self.btnDetail = self.bg:Find("btn_detail")
	self.txtDetail = self.btnDetail:Find("detail")
	self.ruleTxt = self.bg:Find("rule_get")
	self.btnStory = self.bg:Find("btn_story")
	self.redPoint = self.btnStory:Find("red")
	self.scenario = self:GetOutPostScenarioPage().New(self._tf, self.event)

	self.scenario:SetCoreStoryPage(self)
	self.scenario:RegisterView(self.coreActivityUI)

	self.taskWindow = StarsCityOmenTaskWindow.New(self._tf, self.event)

	setActive(self.item, false)

	self.progressLabel = self.bg:Find("total_progress/label")

	setText(self.progressLabel, i18n("Outpost_20250904_Progress"))
	setText(self.txtDetail, i18n("Outpost_20260514_Detail"))
	setText(self.ruleTxt, i18n("Outpost_20260806_rule"))
end

function StarsCityOmenPage:GetOutPostScenarioPage()
	return OutPostScenarioPage_260806
end

function StarsCityOmenPage:OnDataSetting()
	self.nday = 0
	self.taskProxy = getProxy(TaskProxy)
	self.taskGroup = self.activity:getConfig("config_client").unlock_task

	return updateActivityTaskStatus(self.activity)
end

function StarsCityOmenPage:OnFirstFlush()
	StarsCityOmenPage.super.OnFirstFlush(self)
	setActive(self.maxTF, #self.taskGroup)
	onButton(self, self.btnDetail, function()
		self.taskWindow:ExecuteAction("Show", self.activity)
	end, SFX_PANEL)
	onButton(self, self.btnStory, function()
		if self.scenario then
			self.scenario:Load()
			self.scenario:SetActivity(self.activity)
			self.scenario:UpdateStoryTask()
			self.scenario:ActionInvoke("UpdateView")
			self:ShowScenarioLayer(true)
			PlayerPrefs.SetInt(Activity.GetPlayerActivyIDKey(self.activity.id), 1)
			PlayerPrefs.Save()
			self:refreshStoryPoint()
		end
	end, SFX_PANEL)
end

function StarsCityOmenPage:ShowScenarioLayer(arg_7_1)
	if arg_7_1 then
		self.coreActivityUI:ActiveScenarioLayer(true)

		if self.scenario then
			self.scenario:ActionInvoke("Show")
		end
	else
		if self.scenario then
			self.scenario:Hide()
		end

		self.coreActivityUI:ActiveScenarioLayer(false)
	end
end

function StarsCityOmenPage:IsShowingPopWindow()
	if self.scenario then
		return self.scenario:isShowing()
	end
end

function StarsCityOmenPage:ClosePopWindow()
	if self.scenario then
		self.scenario:Hide()
		self:ShowScenarioLayer(false)
	end
end

function StarsCityOmenPage:OnUpdateFlush()
	self.nday = self:getTaskIdx(self.activity)

	self:PlayStory()
	self:refreshStoryPoint()

	if self.dayTF then
		setText(self.dayTF, "DAY " .. self.nday)
		setText(self.maxDayTF, "/" .. #self.taskGroup)
	end

	self.uilist:align(#self.taskGroup[self.nday])

	if self.taskWindow:isShowing() then
		self.taskWindow:ExecuteAction("Show", self.activity)
	end
end

function StarsCityOmenPage:UpdateTask(arg_11_1, arg_11_2)
	local var_11_0 = arg_11_2:Find("item")
	local var_11_1 = self.taskProxy:getTaskById(self.taskGroup[self.nday][arg_11_1 + 1]) or self.taskProxy:getFinishTaskById(self.taskGroup[self.nday][arg_11_1 + 1])

	assert(var_11_1, "without this task by id: " .. self.taskGroup[self.nday][arg_11_1 + 1])

	local var_11_2 = Drop.Create(var_11_1:getConfig("award_display")[1])

	updateDrop(var_11_0, var_11_2)
	onButton(self, var_11_0, function()
		self:emit(BaseUI.ON_DROP, var_11_2)
	end, SFX_PANEL)

	local var_11_3 = var_11_1:getProgress()
	local var_11_4 = var_11_1:getConfig("target_num")

	setScrollText(arg_11_2:Find("mask/description"), var_11_1:getConfig("desc"))

	local var_11_5, var_11_6 = self:GetProgressColor()

	setText(arg_11_2:Find("progressText"), (var_11_5 and setColorStr(var_11_3, var_11_5) or var_11_3) .. (var_11_6 and setColorStr("/" .. var_11_4, var_11_6) or "/" .. var_11_4))
	setSlider(arg_11_2:Find("progress"), 0, var_11_4, var_11_3)

	local var_11_8 = arg_11_2:Find("go_btn")
	local var_11_9 = arg_11_2:Find("get_btn")
	local var_11_10 = arg_11_2:Find("got_btn")

	self:SetBtnLocal(arg_11_2)

	local var_11_11 = var_11_1:getTaskStatus()

	setActive(var_11_8, var_11_11 == 0)
	setActive(var_11_9, var_11_11 == 1)
	setActive(var_11_10, var_11_11 == 2)
	onButton(self, var_11_8, function()
		self:emit(ActivityMediator.ON_TASK_GO, var_11_1)
	end, SFX_PANEL)
	onButton(self, var_11_9, function()
		local var_14_0 = {}
		local var_14_1 = var_11_1:getConfig("award_display")
		local var_14_2 = getProxy(PlayerProxy):getRawData()
		local var_14_3, var_14_4 = Task.StaticJudgeOverflow(var_14_2.gold, var_14_2.oil, LOCK_UR_SHIP and 0 or getProxy(BagProxy):GetLimitCntById(pg.gameset.urpt_chapter_max.description[1]), true, true, var_14_1)

		if var_14_3 then
			table.insert(var_14_0, function(arg_15_0)
				pg.MsgboxMgr.GetInstance():ShowMsgBox({
					type = MSGBOX_TYPE_ITEM_BOX,
					content = i18n("award_max_warning"),
					items = var_14_4,
					onYes = arg_15_0
				})
			end)
		end

		seriesAsync(var_14_0, function()
			self:emit(ActivityMediator.ON_TASK_SUBMIT, var_11_1)
		end)
	end, SFX_PANEL)
end

function StarsCityOmenPage:getTaskIdx(arg_17_1)
	local var_17_0 = 1
	local var_17_1 = math.min(arg_17_1:getNDay(), #self.taskGroup)

	for iter_17_0 = 1, var_17_1 do
		if not true then
			break
		end

		var_17_0 = iter_17_0

		if iter_17_0 < var_17_1 then
			for iter_17_1, iter_17_2 in ipairs(self.taskGroup[iter_17_0]) do
				if not self:isTaskFinished(iter_17_2) then
					break
				end
			end
		end
	end

	return math.min(var_17_0, #self.taskGroup)
end

function StarsCityOmenPage:isTaskFinished(arg_18_1)
	self.taskProxy = self.taskProxy or getProxy(TaskProxy)

	local var_18_0 = self.taskProxy:getTaskById(arg_18_1) or self.taskProxy:getFinishTaskById(arg_18_1)

	return var_18_0 and var_18_0:getTaskStatus() == 2
end

function StarsCityOmenPage:refreshStoryPoint()
	setActive(self.redPoint, PlayerPrefs.GetInt(Activity.GetPlayerActivyIDKey(self.activity.id), 0) == 0)
end

function StarsCityOmenPage:GetProgressColor()
	return "#FFFFFF", "#C3C3C3"
end

function StarsCityOmenPage:SetBtnLocal(arg_21_1)
	setText(arg_21_1:Find("get_btn"):Find("Text"), i18n("LiquorFloorTaskUI_get"))
	setText(arg_21_1:Find("go_btn"):Find("Text"), i18n("LiquorFloorTaskUI_go"))
	setText(arg_21_1:Find("got_btn"):Find("Text"), i18n("LiquorFloorTaskUI_got"))
end

function StarsCityOmenPage:OnHideFlush()
	if self.taskWindow:isShowing() then
		self.taskWindow:Hide()
	end
end

function StarsCityOmenPage:OnDestroy()
	if self.taskWindow then
		self.taskWindow:Hide()
		self.taskWindow:Destroy()

		self.taskWindow = nil
	end

	if self.scenario then
		if self.scenario:isShowing() then
			self.scenario:Hide()
		end

		self.scenario:Destroy()
	end
end

return StarsCityOmenPage
