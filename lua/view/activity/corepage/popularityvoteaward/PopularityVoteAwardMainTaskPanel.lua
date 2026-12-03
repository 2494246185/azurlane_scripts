local PopularityVoteAwardMainTaskPanel = class("PopularityVoteAwardMainTaskPanel", import("view.base.BaseSubView"))
local var_0_1 = Vector2(23.7, 0)
local var_0_2 = Color.NewHex("#4172FF")
local var_0_3 = Color.NewHex("#5C83AC")

function PopularityVoteAwardMainTaskPanel:getUIName()
	return "PopularityVoteAwardTaskPanel"
end

function PopularityVoteAwardMainTaskPanel:OnLoaded()
	self.uiTaskList = UIItemList.New(self._tf:Find("frame/scrollrect/content"), self._tf:Find("frame/scrollrect/content/tpl"))
	self.uiPtList = UIItemList.New(self._tf:Find("frame/award"), self._tf:Find("frame/award/1"))
	self.ptItemPositions = {}

	self.uiPtList:each(function(arg_3_0, arg_3_1)
		self.ptItemPositions[arg_3_0 + 1] = getAnchoredPosition(arg_3_1)
	end)

	self.ptProgressText = self._tf:Find("frame/Text/Text")
	self.getAllPtBtn = self._tf:Find("frame/get_all")

	setText(self._tf:Find("frame/Text/label"), i18n("PopularityVoteAwardMainTaskPanel_pt_progress"))
end

function PopularityVoteAwardMainTaskPanel:OnInit()
	onButton(self, self._tf, function()
		self:Hide()
	end, SFX_CANCEL)
	onButton(self, self._tf:Find("frame/title/close"), function()
		self:Hide()
	end, SFX_CANCEL)
	onButton(self, self.getAllPtBtn, function()
		local var_7_0 = self:GetCanGetTaskList()

		if not self.ptData:AnyAwardCanGet() and #var_7_0 == 0 then
			pg.TipsMgr.GetInstance():ShowTips(i18n("main_mailMediator_notingToTake"))

			return
		end

		local function var_7_1()
			self.ptData:Update(getProxy(ActivityProxy):RawGetActivityById(self.ptData:GetId()))

			if self.ptData:AnyAwardCanGet() then
				self:emit(ActivityMediator.EVENT_PT_OPERATION, {
					cmd = 4,
					activity_id = self.ptData:GetId(),
					arg1 = self.ptData:GetCurrTarget()
				})
			end
		end

		if #var_7_0 > 0 then
			self:emit(PopularityVoteAwardMainTaskMediator.ON_TASK_SUBMIT_ONESTEP, self.taskAct.id, var_7_0, function(arg_9_0)
				if arg_9_0 then
					var_7_1()
				end
			end)
		else
			var_7_1()
		end
	end, SFX_CONFIRM)
end

function PopularityVoteAwardMainTaskPanel:Show(arg_10_1)
	PopularityVoteAwardMainTaskPanel.super.Show(self)
	pg.m02:registerMediator(PopularityVoteAwardMainTaskMediator.New(self))

	self.ptAct = getProxy(ActivityProxy):RawGetActivityById(arg_10_1:getConfig("config_client").pt_act)
	self.taskAct = getProxy(ActivityProxy):RawGetActivityById(arg_10_1:getConfig("config_client").task_act)

	assert(self.ptAct and self.taskAct, "PopularityVoteAwardMainTaskPanel:Show ptAct or taskAct is nil")

	self.ptData = ActivityPtData.New(self.ptAct)

	self:UpdateTaskList()
	self:UpdatePtList()
end

function PopularityVoteAwardMainTaskPanel:Hide()
	PopularityVoteAwardMainTaskPanel.super.Hide(self)
	pg.m02:removeMediator(PopularityVoteAwardMainTaskMediator.__cname)
end

function PopularityVoteAwardMainTaskPanel:UpdatePtList()
	self.uiPtList:make(function(arg_13_0, arg_13_1, arg_13_2)
		if arg_13_0 == UIItemList.EventUpdate then
			self:UpdatePtItem(arg_13_2, arg_13_1 + 1)
		end
	end)
	self.uiPtList:align(#self.ptData.targets)
	setText(self.ptProgressText, "<color=#4172ff>" .. self.ptData.count .. "</color><color=#6e6e70>/" .. self.ptData.targets[#self.ptData.targets] .. "</color>")
	self:UpdateGetAllBtn()
end

function PopularityVoteAwardMainTaskPanel:UpdateGetAllBtn()
	setGray(self.getAllPtBtn, not self.ptData:AnyAwardCanGet() and #self:GetCanGetTaskList() == 0)
end

function PopularityVoteAwardMainTaskPanel:GetCanGetTaskList()
	local var_15_0 = {}
	local var_15_1 = getProxy(TaskProxy)

	for iter_15_0, iter_15_1 in ipairs(self.taskAct:getConfig("config_data")) do
		local var_15_2 = var_15_1:getTaskById(iter_15_1)

		if var_15_2 and var_15_2:isFinish() and not var_15_2:isReceive() then
			var_15_0[#var_15_0 + 1] = iter_15_1
		end
	end

	return var_15_0
end

function PopularityVoteAwardMainTaskPanel:UpdatePtItem(arg_16_1, arg_16_2)
	local var_16_0 = arg_16_1:Find("item")
	local var_16_1 = arg_16_1:Find("got")
	local var_16_2 = arg_16_1:Find("lock")
	local var_16_3 = arg_16_1:Find("Text")
	local var_16_4 = arg_16_1:Find("sel")
	local var_16_5 = self.ptData.targets[arg_16_2]
	local var_16_6 = Drop.Create(self.ptData.dropList[arg_16_2])
	local var_16_7 = self.ptData:GetDroptItemState(arg_16_2)
	local var_16_8 = var_16_7 == ActivityPtData.STATE_CAN_GET
	local var_16_9 = self.ptItemPositions[arg_16_2] or self.ptItemPositions[1]

	setAnchoredPosition(arg_16_1, (var_16_8 or nil) and (var_16_9 + var_0_1 or var_16_9))
	updateDrop(var_16_0, var_16_6)
	setText(var_16_3, var_16_5)
	setTextColor(var_16_3, (var_16_8 or nil) and (var_0_2 or var_0_3))
	setActive(var_16_1, var_16_7 == ActivityPtData.STATE_GOT)
	setActive(var_16_2, var_16_7 == ActivityPtData.STATE_LOCK)
	setActive(var_16_4, var_16_8)
	onButton(self, var_16_0, function()
		if self.ptData:GetDroptItemState(arg_16_2) == ActivityPtData.STATE_CAN_GET then
			self:emit(ActivityMediator.EVENT_PT_OPERATION, {
				cmd = 1,
				activity_id = self.ptData:GetId(),
				arg1 = var_16_5
			})
		else
			self:emit(BaseUI.ON_DROP, var_16_6)
		end
	end, SFX_PANEL)
end

function PopularityVoteAwardMainTaskPanel:UpdateTaskList()
	local var_18_0 = {}
	local var_18_1 = getProxy(TaskProxy)

	for iter_18_0, iter_18_1 in ipairs(self.taskAct:getConfig("config_data")) do
		local var_18_2 = var_18_1:getTaskById(iter_18_1) or var_18_1:getFinishTaskById(iter_18_1)

		if var_18_2 then
			var_18_0[#var_18_0 + 1] = var_18_2
		end
	end

	self.uiTaskList:make(function(arg_19_0, arg_19_1, arg_19_2)
		if arg_19_0 == UIItemList.EventUpdate then
			self:UpdateTaskItem(arg_19_2, var_18_0[arg_19_1 + 1])
		end
	end)
	self.uiTaskList:align(#var_18_0)
	self:UpdateGetAllBtn()
end

function PopularityVoteAwardMainTaskPanel:UpdateTaskItem(arg_20_1, arg_20_2)
	setText(arg_20_1:Find("Text"), arg_20_2:getConfig("desc"))

	local var_20_0 = Drop.Create(arg_20_2:getConfig("award_display")[1])

	updateDrop(arg_20_1:Find("item"), var_20_0)

	local var_20_1 = arg_20_2:isReceive()
	local var_20_2 = arg_20_2:isFinish()

	setActive(arg_20_1:Find("got"), var_20_1)
	setActive(arg_20_1:Find("got"), var_20_1)
	setActive(arg_20_1:Find("finish"), var_20_1)
	setActive(arg_20_1:Find("get"), var_20_2 and not var_20_1)
	setActive(arg_20_1:Find("go"), not var_20_2)
	setFillAmount(arg_20_1:Find("progress/Image"), arg_20_2:getProgress() / arg_20_2:getConfig("target_num"))
	setText(arg_20_1:Find("progress/Text"), arg_20_2:getProgress() .. "/" .. arg_20_2:getConfig("target_num"))
	onButton(self, arg_20_1:Find("go"), function()
		self:emit(ActivityMediator.ON_TASK_GO, arg_20_2)
	end, SFX_PANEL)
	onButton(self, arg_20_1:Find("get"), function()
		self:emit(ActivityMediator.ON_TASK_SUBMIT, arg_20_2)
	end, SFX_PANEL)
	onButton(self, arg_20_1:Find("item"), function()
		self:emit(BaseUI.ON_DROP, var_20_0)
	end, SFX_PANEL)
end

function PopularityVoteAwardMainTaskPanel:OnDestroy()
	if self:isShowing() then
		self:Hide()
	end
end

return PopularityVoteAwardMainTaskPanel
