local HelenaPTPage = class("HelenaPTPage", import("view.activity.CorePage.CoreActivityPage"))

function HelenaPTPage:OnInit()
	self.bg = self._tf:Find("AD")
	self.task_bg = self.bg:Find("task_bg")
	self.slider = self.task_bg:Find("slider")
	self.step = self.task_bg:Find("step")
	self.progres = self.task_bg:Find("progres")
	self.displayBtn = self.task_bg:Find("display_btn")
	self.awardTF = self.task_bg:Find("award")
	self.battleBtn = self.task_bg:Find("battle_btn")
	self.getBtn = self.task_bg:Find("get_btn")
	self.gotBtn = self.task_bg:Find("got_btn")
	self.skinBtn = self.bg:Find("skinbtn")
	self.scenario = HelenaScenarioPage.New(self._tf, self.event)

	self.scenario:SetCoreStoryPage(self)
	self.scenario:RegisterView(self.coreActivityUI)

	self.currentBG = nil

	setText(self.task_bg:Find("Text"), i18n("Outpost_20250904_Progress"))
	setText(self.task_bg:Find("display_btn/Text"), i18n("other_world_temple_award"))
end

function HelenaPTPage:OnDataSetting()
	if self.ptData then
		self.ptData:Update(self.activity)
	else
		self.ptData = ActivityPtData.New(self.activity)
	end
end

function HelenaPTPage:OnShowFlush()
	HelenaPTPage.super.OnShowFlush(self)

	if self.contextData.activeScenario then
		triggerButton(self.skinBtn)
	end
end

function HelenaPTPage:OnFirstFlush()
	onButton(self, self.displayBtn, function()
		self:emit(ActivityMediator.SHOW_AWARD_WINDOW, PtAwardWindow, {
			blur = true,
			type = self.ptData.type,
			dropList = self.ptData.dropList,
			targets = self.ptData.targets,
			level = self.ptData.level,
			count = self.ptData.count,
			resDrop = self.ptData:GetRes(),
			unlockStamps = self.ptData:GetDayUnlockStamps()
		})
	end, SFX_PANEL)
	onButton(self, self.battleBtn, function()
		self:emit(ActivityMediator.SPECIAL_BATTLE_OPERA)
	end, SFX_PANEL)
	onButton(self, self.getBtn, function()
		self:GetAllAward()
	end, SFX_PANEL)
	self:OnAddUI()
	self:OnUpdateFlush()
end

function HelenaPTPage:OnAddUI()
	onButton(self, self.skinBtn, function()
		self.scenario:Load()
		self.scenario:SetActivity(self.activity)
		self.scenario:UpdateStoryTask()
		self.scenario:ActionInvoke("UpdateView")
		self:ShowScenarioLayer(true)
	end, SFX_PANEL)
	setActive(self.skinBtn:Find("red"), self.scenario:IsShowRed(self.activity))
end

function HelenaPTPage:SwitchBG(arg_10_1, arg_10_2, arg_10_3)
	if not arg_10_1 or #arg_10_1 <= 0 then
		existCall(arg_10_2)

		return
	elseif arg_10_3 then
		-- block empty
	elseif table.equal(self.currentBG, arg_10_1) then
		return
	end

	self.currentBG = arg_10_1

	SetActive(self.bg, true)
	self._loader:GetImageSprite("bg/" .. arg_10_1[1].BG, "", self.bg, false)
end

function HelenaPTPage:ShowScenarioLayer(arg_11_1)
	if arg_11_1 then
		self.coreActivityUI:ActiveScenarioLayer(true)
		self.scenario:ActionInvoke("Show")
	else
		self.scenario:Hide()
		setActive(self.skinBtn:Find("red"), self.scenario:IsShowRed(self.activity))
		self.coreActivityUI:ActiveScenarioLayer(false)
	end
end

function HelenaPTPage:IsShowingPopWindow()
	return self.scenario:isShowing()
end

function HelenaPTPage:ClosePopWindow()
	self.scenario:Hide()
	self:ShowScenarioLayer(false)
end

function HelenaPTPage:GetAllAward()
	local var_14_0 = {}
	local var_14_1 = self.ptData:GetAward()
	local var_14_2 = getProxy(PlayerProxy):getRawData()
	local var_14_3, var_14_4 = Task.StaticJudgeOverflow(var_14_2.gold, var_14_2.oil, LOCK_UR_SHIP and 0 or getProxy(BagProxy):GetLimitCntById(pg.gameset.urpt_chapter_max.description[1]), true, true, {
		{
			var_14_1.type,
			var_14_1.id,
			var_14_1.count
		}
	})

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
		local var_16_0, var_16_1 = self.ptData:GetResProgress()

		self:emit(ActivityMediator.EVENT_PT_OPERATION, {
			cmd = 1,
			activity_id = self.ptData:GetId(),
			arg1 = var_16_1
		})
	end)
end

function HelenaPTPage:OnUpdateFlush()
	local var_17_0, var_17_1, var_17_2 = self.ptData:GetLevelProgress()

	if self.step then
		setText(self.step, var_17_0 .. "/" .. var_17_1)
	end

	local var_17_3 = self.activity:getConfig("config_client").story

	if checkExist(var_17_3, {
		var_17_0
	}, {
		1
	}) then
		pg.NewStoryMgr.GetInstance():Play(var_17_3[var_17_0][1])
	end

	local var_17_4, var_17_5, var_17_6 = self.ptData:GetResProgress()

	if var_17_5 < var_17_4 then
		var_17_4 = var_17_5
	end

	setText(self.progres, setColorStr(var_17_4, "#3f93d4") .. setColorStr("/" .. var_17_5, "#747c88"))
	setSlider(self.slider, 0, 1, var_17_6)

	local var_17_7 = self.ptData:CanGetAward()
	local var_17_8 = self.ptData:CanGetNextAward()

	setActive(self.battleBtn, self.ptData:CanGetMorePt() and not var_17_7 and var_17_8)
	setActive(self.getBtn, var_17_7)
	setActive(self.gotBtn, not var_17_8)

	local var_17_9 = self.ptData:GetAward()

	updateDrop(self.awardTF, var_17_9)
	onButton(self, self.awardTF, function()
		self:emit(BaseUI.ON_DROP, var_17_9)
	end, SFX_PANEL)
end

function HelenaPTPage:OnDestroy()
	if self.scenario:isShowing() then
		self.scenario:Hide()
	end

	self.scenario:Destroy()
end

function HelenaPTPage:GetWorldPtData(arg_20_1)
	if arg_20_1 <= pg.TimeMgr.GetInstance():GetServerTime() - (ActivityMainScene.Data2Time or 0) then
		ActivityMainScene.Data2Time = pg.TimeMgr.GetInstance():GetServerTime()

		self:emit(ActivityMediator.EVENT_PT_OPERATION, {
			cmd = 2,
			activity_id = self.ptData:GetId()
		})
	end
end

return HelenaPTPage
