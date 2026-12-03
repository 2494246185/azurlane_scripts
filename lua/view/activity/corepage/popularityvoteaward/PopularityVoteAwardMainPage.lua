local PopularityVoteAwardMainPage = class("PopularityVoteAwardMainPage", import("view.activity.CorePage.CoreActivityPage"))
local var_0_1 = 164
local var_0_2 = 1073
local var_0_3 = 2000
local var_0_4 = Vector3(0.52, 0.52, 1)
local var_0_5 = Vector3(0.42, 0.42, 1)
local var_0_6 = Vector2(85, 80)
local var_0_7 = Vector2(88, 74)
local var_0_8 = 0.1

function PopularityVoteAwardMainPage:OnInit()
	self.items = self._tf:Find("main/display")
	self.ptAwardTr = self._tf:Find("main/task/item")
	self.ptAwardGotTr = cloneTplTo(self.items:GetChild(0):Find("item/got"), self.ptAwardTr, "got")
	self.taskOrPtTip = self._tf:Find("main/task/tip")
	self.taskPanel = PopularityVoteAwardMainTaskPanel.New(self._tf.parent.parent, self.event)

	onButton(self, self._tf:Find("main/task"), function()
		self.taskPanel:ExecuteAction("Show", self.activity)
	end, SFX_CANCEL)
end

function PopularityVoteAwardMainPage:OnDataSetting()
	self.taskProxy = getProxy(TaskProxy)
	self.taskList = self.activity:getConfig("config_data")
	self.totalCnt = #self.taskList
end

function PopularityVoteAwardMainPage:GetPageLink()
	return {
		self.activity:getConfig("config_client").pt_act
	}
end

function PopularityVoteAwardMainPage:OnFirstFlush()
	self.index = self.totalCnt
	self.itemPivotOffsets = {}

	for iter_5_0 = 1, self.totalCnt do
		local var_5_0 = self.taskProxy:getTaskVO(self.taskList[iter_5_0]) or self.taskProxy:getFinishTaskById(self.taskList[iter_5_0])

		if var_5_0 and not var_5_0:isReceive() then
			self.index = iter_5_0

			break
		end
	end

	for iter_5_1 = 1, self.items.childCount do
		local var_5_1 = self.items:GetChild(iter_5_1 - 1)

		onButton(self, var_5_1, function()
			self:SelectPage(iter_5_1)
		end, SFX_PANEL)
		self:UpdateTaskAwardState(var_5_1, iter_5_1)

		local var_5_2 = var_5_1:Find("item")
		local var_5_3 = Vector2((0.5 - var_5_2.pivot.x) * var_5_2.rect.width * var_5_2.localScale.x, (0.5 - var_5_2.pivot.y) * var_5_2.rect.height * var_5_2.localScale.y)

		var_5_2.pivot = Vector2(0.5, 0.5)
		self.itemPivotOffsets[iter_5_1] = var_5_3

		self:UpdateItemDisplay(iter_5_1, false)
		onButton(self, var_5_2, function()
			local var_7_0 = self.taskProxy:getTaskVO(self.taskList[self.index])

			if var_7_0:isReceive() or not var_7_0:isFinish() then
				return
			end

			self:emit(ActivityMediator.ON_TASK_SUBMIT, var_7_0)
		end, SFX_CONFIRM)
	end

	setText(self._tf:Find("main/Text"), i18n("PopularityVoteAwardMainPage_desc"))
end

function PopularityVoteAwardMainPage:SelectPage(arg_8_1)
	if self.index == arg_8_1 then
		return
	end

	self.index = arg_8_1

	self:ClearTweens()

	self.LTList = {}

	for iter_8_0 = 1, self.items.childCount do
		self:UpdateItemDisplay(iter_8_0, true)
	end

	self:UpdateTaskAwardState(self.items:GetChild(arg_8_1 - 1), arg_8_1)
end

function PopularityVoteAwardMainPage:OnUpdateFlush()
	local var_9_0 = getProxy(ActivityProxy):RawGetActivityById(self.activity:getConfig("config_client").pt_act)
	local var_9_1 = ActivityPtData.New(var_9_0)

	self:UpdatePtAward(var_9_1)
	self:UpdateTaskOrPtTip()

	if self.taskPanel:isShowing() then
		self.taskPanel.ptAct = var_9_0
		self.taskPanel.ptData = var_9_1

		self.taskPanel:UpdatePtList()
	end

	for iter_9_0 = 1, self.items.childCount do
		self:UpdateTaskAwardState(self.items:GetChild(iter_9_0 - 1), iter_9_0)
	end
end

function PopularityVoteAwardMainPage:UpdatePtAward(arg_10_1)
	local var_10_0

	for iter_10_0 in ipairs(arg_10_1.targets) do
		if not arg_10_1:IsGotLevelAward(iter_10_0) then
			var_10_0 = iter_10_0

			break
		end
	end

	if arg_10_1.dropList[var_10_0 or #arg_10_1.targets] then
		updateDrop(self.ptAwardTr, Drop.Create(arg_10_1.dropList[var_10_0 or #arg_10_1.targets]))
	end

	setActive(self.ptAwardGotTr, var_10_0 == nil)
end

function PopularityVoteAwardMainPage:UpdateTaskOrPtTip()
	local var_11_0 = self.activity:getConfig("config_client")
	local var_11_1 = getProxy(ActivityProxy)
	local var_11_2 = var_11_1:RawGetActivityById(var_11_0.pt_act)
	local var_11_3 = var_11_1:RawGetActivityById(var_11_0.task_act)

	SetActive(self.taskOrPtTip, var_11_2 and var_11_2:readyToAchieve() or var_11_3 and var_11_3:readyToAchieve() or false)
end

function PopularityVoteAwardMainPage:UpdateItemDisplay(arg_12_1, arg_12_2)
	local var_12_0 = self.items:GetChild(arg_12_1 - 1)
	local var_12_1 = var_12_0:GetComponent(typeof(LayoutElement))
	local var_12_2 = arg_12_1 == self.index
	local var_12_3 = var_12_1.preferredWidth
	local var_12_4

	if arg_12_1 == self.index then
		var_12_4 = var_0_2 or var_0_1

		if arg_12_2 and var_12_3 == var_12_4 then
			return
		end
	end

	local var_12_5 = var_12_0:Find("item")
	local var_12_6 = var_12_0:Find("Image")
	local var_12_7 = var_12_0:Find("main")
	local var_12_8 = var_12_2 and 0 or 1
	local var_12_9 = var_12_2 and 1 or 0
	local var_12_10

	if var_12_2 then
		var_12_10 = var_0_4 or var_0_5

		local var_12_11

		if var_12_2 then
			var_12_11 = var_0_6

			local var_12_12

			if not var_0_6 then
				var_12_11 = var_0_7
				var_12_12 = {
					x = var_12_11.x + self.itemPivotOffsets[arg_12_1].x
				}
			end
		end
	end

	var_12_12.y = var_12_11.y + self.itemPivotOffsets[arg_12_1].y

	if not arg_12_2 then
		var_12_1.preferredWidth = var_12_4

		setImageAlpha(var_12_6, var_12_8)
		setImageAlpha(var_12_7, var_12_9)

		var_12_5.localScale = var_12_10

		setAnchoredPosition(var_12_5, var_12_12)

		return
	end

	local var_12_13 = math.abs(var_12_4 - var_12_3) / var_0_3
	local var_12_14 = var_12_5.anchoredPosition

	table.insert(self.LTList, LeanTween.scale(go(var_12_5), var_12_10, math.min(var_12_13, var_0_8)):setEase(LeanTweenType.easeOutSine).uniqueId)
	table.insert(self.LTList, LeanTween.value(go(var_12_0), var_12_3, var_12_4, var_12_13):setEase(LeanTweenType.easeOutSine):setOnUpdate(System.Action_float(function(arg_13_0)
		var_12_1.preferredWidth = arg_13_0

		setAnchoredPosition(var_12_5, {
			x = var_12_14.x + (var_12_12.x - var_12_14.x) * ((arg_13_0 - var_12_3) / (var_12_4 - var_12_3)),
			y = var_12_14.y + (var_12_12.y - var_12_14.y) * ((arg_13_0 - var_12_3) / (var_12_4 - var_12_3))
		})
	end)).uniqueId)
	table.insert(self.LTList, LeanTween.alpha(var_12_6, var_12_8, var_12_13):setEase(LeanTweenType.easeOutSine).uniqueId)
	table.insert(self.LTList, LeanTween.alpha(var_12_7, var_12_9, var_12_13).uniqueId)
end

function PopularityVoteAwardMainPage:UpdateTaskAwardState(arg_14_1, arg_14_2)
	local var_14_0 = arg_14_1:Find("item")
	local var_14_1 = self.taskProxy:getTaskVO(self.taskList[arg_14_2])
	local var_14_2 = {}

	var_14_2.type, var_14_2.id, var_14_2.count = unpack(var_14_1:getConfig("award_display")[1])

	updateDrop(var_14_0, {})

	local var_14_3 = var_14_1:isReceive()

	setActive(var_14_0:Find("got"), var_14_3)
	setActive(var_14_0:Find("red"), not var_14_3)
end

function PopularityVoteAwardMainPage:ClearTweens()
	for iter_15_0, iter_15_1 in ipairs(self.LTList or {}) do
		LeanTween.cancel(iter_15_1)
	end
end

function PopularityVoteAwardMainPage:IsShowingPopWindow()
	return self.taskPanel:isShowing()
end

function PopularityVoteAwardMainPage:ClosePopWindow()
	self.taskPanel:Hide()
end

function PopularityVoteAwardMainPage:OnDestroy()
	if self.taskPanel then
		if self.taskPanel:isShowing() then
			self.taskPanel:Hide()
		end

		self.taskPanel:Destroy()
	end

	self.taskPanel = nil

	self:ClearTweens()
end

return PopularityVoteAwardMainPage
