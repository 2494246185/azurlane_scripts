local FireworkFactoryView = class("FireworkFactoryView", import("..BaseMiniGameView"))
local var_0_1 = Mathf

function FireworkFactoryView:getUIName()
	return "FireworkFactoryUI"
end

function FireworkFactoryView:preload(arg_2_1)
	self._loader:StoreBundle("ui/fireworkfactoryui_atlas", arg_2_1)
end

local var_0_2 = 50
local var_0_3 = {
	{
		color = "FFD26FFF",
		name = "na"
	},
	{
		color = "DE89ECFF",
		name = "k"
	},
	{
		color = "8F77DFFF",
		name = "rb"
	},
	{
		color = "70ad9f",
		name = "zn"
	},
	{
		color = "FF7069FF",
		name = "ca"
	},
	{
		color = "7faf6e",
		name = "cu"
	}
}
local var_0_4 = {
	"s",
	"a",
	"b",
	"c"
}

function FireworkFactoryView:TransformColor()
	return Color.New(tonumber(string.sub(self, 1, 2), 16) / 255, tonumber(string.sub(self, 3, 4), 16) / 255, tonumber(string.sub(self, 5, 6), 16) / 255)
end

function FireworkFactoryView:init()
	self.top = self._tf:Find("top")
	self.plate = self._tf:Find("plate")
	self.storage = self._tf:Find("storage")
	self.dispenseView = self._tf:Find("top/dispenseView")

	setActive(self.dispenseView, false)

	self.resultWindow = self._tf:Find("top/resultwindow")

	setActive(self.resultWindow, false)

	self.btn_back = self.top:Find("noAdaptPanel/back")
	self.btn_help = self.top:Find("noAdaptPanel/title/help")
	self.timesText = self.top:Find("times/text")
	self.ballPlate = self.plate:Find("ball_plate")
	self.plateRings = {}

	for iter_4_0 = 1, 3 do
		table.insert(self.plateRings, self.ballPlate:GetChild(iter_4_0))
	end

	self.btn_load = self.plate:Find("btn_load")
	self.ballSelectPanel = self.plate:Find("panel/layout")
	self.ballSelects = CustomIndexLayer.Clone2Full(self.ballSelectPanel, 3)
	self.ballSelectStatus = {
		0,
		0,
		0
	}
	self.lastSelectedBall = nil
	self.ballStoragePanel = self.storage:Find("house/layout")
	self.ballStorages = CustomIndexLayer.Clone2Full(self.ballStoragePanel, 6)
	self.screen_mask = self._tf:Find("mask")
	self.btn_next = self._tf:Find("Button")
	self.btn_next_text = self.btn_next:Find("Image")
	self.desc_dispense = self.dispenseView:Find("intro/Scroll View/Viewport/text")

	setText(self.desc_dispense, i18n("help_firework_produce"))

	self.btn_dispenseBG = self.dispenseView:Find("bg")
	self.btn_hammer = self.dispenseView:Find("container/Button")
	self.btn_hammer_text = self.btn_hammer:Find("text")
	self.slider_powder = self.dispenseView:Find("container/Slider/Fill Area"):GetComponent(typeof(Slider))
	self.slider_progress = self.dispenseView:Find("progress/Slider"):GetComponent(typeof(Slider))
	self.slider_progress_bg = self.dispenseView:Find("progress/Slider/Background/progressdi")
	self.slider_bubble = self.dispenseView:Find("container/Slider/Fill Area/Fill/handler/bubble")
	self.slider_bubble_text = self.slider_bubble:Find("text")
	self.progress_width = self.dispenseView:Find("progress/Slider/Handle Slide Area").rect.width
	self.progress_sub_mark_1 = self.dispenseView:Find("progress/Slider/Handle Slide Area/submark1")
	self.progress_sub_mark_2 = self.dispenseView:Find("progress/Slider/Handle Slide Area/submark2")
	self.progress_dis = {}

	for iter_4_1 = 0, self.slider_progress_bg.childCount - 1 do
		table.insert(self.progress_dis, self.slider_progress_bg:GetChild(iter_4_1))
	end

	self.result_digits = {}

	self._loader:GetPrefab("ui/light01", "", true, function(arg_5_0)
		tf(arg_5_0):SetParent(self.dispenseView, false)
		arg_5_0:SetActive(false)

		self.effect_light = arg_5_0
	end)

	self.result_bg = self.resultWindow:Find("bg")
	self.result_desc = self.resultWindow:Find("window/Text")

	setText(self.result_desc, i18n("result_firework_produce"))

	self.btn_result_confirm = self.resultWindow:Find("window/button")
	self.result_pingjia = self.resultWindow:Find("window/pingjia"):GetComponent("Image")
	self.flagStart = false
	self.flagDispense = false
	self.progressDispense = 0
end

function FireworkFactoryView:SetSprite(arg_6_1, arg_6_2)
	self:SetImageSprite(arg_6_1:GetComponent("Image"), arg_6_2)
end

function FireworkFactoryView:SetImageSprite(arg_7_1, arg_7_2)
	local var_7_0 = tf(arg_7_1)

	self._loader:RemoveInst(var_7_0)
	self._loader:RegisterInst(var_7_0, self._loader:GetAsset("ui/fireworkfactoryui_atlas", arg_7_2, typeof(Sprite), false, function(arg_8_0)
		arg_7_1.sprite = arg_8_0
	end))
end

function FireworkFactoryView:didEnter()
	onButton(self, self.btn_back, function()
		if self.flagDispense then
			self:ExitDispenseView()
		elseif self:CheckpowderDispensed() and self.flagStart then
			pg.MsgboxMgr.GetInstance():ShowMsgBox({
				content = i18n("tips_firework_exit"),
				onYes = function()
					self:emit(FireworkFactoryView.ON_BACK_PRESSED)
				end
			})
		else
			self:emit(FireworkFactoryView.ON_BACK)
		end
	end)
	onButton(self, self.btn_dispenseBG, function()
		self:ExitDispenseView()
	end)
	onButton(self, self.btn_help, function()
		pg.MsgboxMgr.GetInstance():ShowMsgBox({
			type = MSGBOX_TYPE_HELP,
			helps = pg.gametip.help_xinnian2022_firework.tip
		})
	end)
	onButton(self, self.btn_next, function()
		if not self.flagStart then
			self.flagStart = true

			self:UpdateNextBtn()
		elseif self:CheckballLoaded() then
			self:EnterDispenseView()
		end
	end)
	onButton(self, self.btn_hammer, function()
		if self.progressDispense == 0 then
			self:ResetHammerAnim()
			self:FindNextPowderProgress()
			self:UpdateContainer()
		elseif self.progressDispense == 1 then
			self.result_digits[1] = self.slider_powder.value * 100

			self:FindandStopProgress()
			self:UpdateContainer()
		elseif self.progressDispense == 2 then
			self.result_digits[2] = self.slider_powder.value * 100

			self:FindandStopProgress()
			self:UpdateContainer()
		elseif self.progressDispense == 3 then
			self.result_digits[3] = self.slider_powder.value * 100

			self:FindandStopProgress()
			self:UpdateContainer()
		end
	end)
	onButton(self, self.btn_result_confirm, function()
		self:ShowResult()
	end)
	onButton(self, self.result_bg, function()
		self:ShowResult()
	end)

	for iter_9_0 = 1, #self.ballStorages do
		self:UpdateBall(self.ballStorages[iter_9_0], iter_9_0)
		onButton(self, self.ballStorages[iter_9_0]:Find("mask"), function()
			if not self.lastSelectedBall or self.lastSelectedBall <= 0 then
				return
			end

			self.ballSelectStatus[self.lastSelectedBall] = iter_9_0

			self:UpdateRing(self.lastSelectedBall, iter_9_0)
			self:UpdateBall(self.ballSelects[self.lastSelectedBall]:Find("ball"), iter_9_0)
			self:UdpateSelectedBall(self.lastSelectedBall + 1)
			self:UpdateNextBtn()
		end)
	end

	for iter_9_1 = 1, #self.ballSelects do
		self:UpdateBall(self.ballSelects[iter_9_1]:Find("ball"), 0)
		self:UpdateRing(iter_9_1, 0)
		onButton(self, self.ballSelects[iter_9_1]:Find("mask"), function()
			self.ballSelectStatus[iter_9_1] = 0

			self:UpdateBall(self.ballSelects[iter_9_1]:Find("ball"), 0)
			self:UpdateRing(iter_9_1, 0)
			self:UdpateSelectedBall(iter_9_1)
			self:UpdateNextBtn()
		end)
	end

	self:ResetView()
	pg.UIMgr.GetInstance():OverlayPanel(self.top)

	local var_9_0 = self:GetMGData():GetSimpleValue("score_reference")
	local var_9_1 = {}

	var_9_1[1] = 0

	for iter_9_2, iter_9_3 in ipairs(var_9_0) do
		var_9_1[#var_9_0 - iter_9_2 + 2] = iter_9_3[1]
		var_9_1[#var_9_0 + iter_9_2 + 1] = iter_9_3[2]
	end

	var_9_1[#var_9_1] = 300

	for iter_9_4 = 1, #var_9_1 - 1 do
		self.progress_dis[iter_9_4].anchorMin = Vector2(var_9_1[iter_9_4] / 300, 0)
		self.progress_dis[iter_9_4].anchorMax = Vector2(var_9_1[iter_9_4 + 1] / 300, 1)
		self.progress_dis[iter_9_4].sizeDelta = Vector2.zero
	end
end

function FireworkFactoryView:UpdateNextBtn()
	if not self.flagStart then
		local var_20_1 = self:GetMGData():GetRuntimeData("elements")

		self:SetSprite(self.btn_next_text, (var_20_1 and #var_20_1 > 3 and var_20_1[4] == SummerFeastScene.GetCurrentDay() or nil) and "dispense_retry")
	else
		self:SetSprite(self.btn_next_text, "dispense_confirm")
	end

	setActive(self.screen_mask, not self.flagStart)
	setButtonEnabled(self.btn_next, not self.flagStart or self:CheckballLoaded())
end

function FireworkFactoryView:UpdateDispenseBtn()
	local var_21_0 = self:CheckpowderDispensed()

	self:SetImageSprite(self.btn_load_img, var_21_0 and "btn_loadcompleted" or "btn_load")
	self:SetSprite(self.btn_load_text, var_21_0 and "load_completed" or "load_ready")
	setButtonEnabled(self.btn_load, not var_21_0)
end

local var_0_5 = {
	"start",
	"first_time",
	"second_time",
	"third_time",
	"finish_time"
}

function FireworkFactoryView:FindandStopProgress()
	self:StopHammerAnim()
	setButtonEnabled(self.btn_hammer, false)
	setButtonEnabled(self.btn_dispenseBG, false)
	setText(self.slider_bubble_text, math.ceil(self.result_digits[#self.result_digits]) .. "%")
	setActive(self.slider_bubble, true)
	setActive(self.effect_light, true)

	self.progressDispense = #self.result_digits >= 3 and 4 or 0

	local var_22_0 = 0

	for iter_22_0 = 1, 3 do
		if self.result_digits[iter_22_0] then
			var_22_0 = var_22_0 + self.result_digits[iter_22_0]
		end
	end

	local var_22_1 = 0

	for iter_22_1 = 1, #self.result_digits - 1 do
		if self.result_digits[iter_22_1] then
			var_22_1 = var_22_1 + self.result_digits[iter_22_1]

			if iter_22_1 == 1 then
				setActive(self.progress_sub_mark_1, true)

				self.progress_sub_mark_1.anchoredPosition = Vector2(self.progress_width * var_22_1 / 300, 27)
			elseif iter_22_1 == 2 then
				setActive(self.progress_sub_mark_2, true)

				self.progress_sub_mark_2.anchoredPosition = Vector2(self.progress_width * var_22_1 / 300, 27)
			end
		end
	end

	local var_22_2 = self.slider_bubble.transform.position
	local var_22_3 = self.slider_progress.transform.position
	local var_22_4 = self.slider_progress.value

	self.progressAnim = LeanTween.value(self.slider_progress.gameObject, 0, 1, 1.5):setEase(LeanTweenType.linear):setOnUpdate(System.Action_float(function(arg_23_0)
		self.slider_progress.value = var_0_1.Lerp(var_22_4, var_22_0 / 300, arg_23_0)

		if self.effect_light then
			self.effect_light.transform.position = Vector3.Lerp(var_22_2, var_22_3, arg_23_0 * 3) - Vector3(0, 0, 2)

			if arg_23_0 * 3 > 1 then
				setActive(self.effect_light, false)
			end
		end
	end)):setOnComplete(System.Action(function()
		setButtonEnabled(self.btn_hammer, true)
		setButtonEnabled(self.btn_dispenseBG, true)

		if self.progressDispense > 3 then
			self:FindNextPowderProgress()
		end
	end))
end

function FireworkFactoryView:FindNextPowderProgress()
	self.progressDispense = #self.result_digits + 1

	if self.progressDispense > 3 then
		self:StopHammerAnim()
		setButtonEnabled(self.btn_hammer, false)
		self:ShowResultWindow()
	end
end

function FireworkFactoryView:ShowResultWindow()
	if #self.result_digits < 3 then
		return
	end

	setActive(self.resultWindow, true)

	local var_26_0 = 0

	for iter_26_0 = 1, 3 do
		var_26_0 = var_26_0 + self.result_digits[iter_26_0]
	end

	local var_26_1 = 4

	for iter_26_1, iter_26_2 in ipairs((self:GetMGData():GetSimpleValue("score_reference"))) do
		if var_26_0 >= iter_26_2[1] and var_26_0 <= iter_26_2[2] then
			var_26_1 = iter_26_1

			break
		end
	end

	if var_26_1 <= 0 then
		return
	end

	self:SetImageSprite(self.result_pingjia, var_0_4[var_26_1])
end

function FireworkFactoryView:ShowResult()
	if self:GetMGHubData().count <= 0 then
		self:AfterResult()
	else
		self:GetReward()
	end

	setActive(self.resultWindow, false)
end

function FireworkFactoryView:OnGetAwardDone(arg_28_1)
	local var_28_0 = self:GetMGHubData()

	if arg_28_1.cmd == MiniGameOPCommand.CMD_COMPLETE and var_28_0.ultimate == 0 and var_28_0.usedtime >= var_28_0:getConfig("reward_need") then
		pg.m02:sendNotification(GAME.SEND_MINI_GAME_OP, {
			hubid = var_28_0.id,
			cmd = MiniGameOPCommand.CMD_ULTIMATE,
			args1 = {}
		})
	elseif arg_28_1.cmd == MiniGameOPCommand.CMD_ULTIMATE then
		self:AfterResult()
	else
		self:AfterResult()
	end
end

function FireworkFactoryView:AfterResult()
	local var_29_0 = Clone(self.ballSelectStatus)

	table.insert(var_29_0, (SummerFeastScene.GetCurrentDay()))
	self:StoreDataToServer(var_29_0)
	onNextTick(function()
		self:emit(FireworkFactoryView.ON_BACK)
	end)
end

function FireworkFactoryView:reset()
	self:ExitDispenseView()

	self.flagStart = false
	self.flagDispense = false
	self.progressDispense = 0
	self.result_digits = {}

	self:ResetView()
	self:UpdateNextBtn()
end

function FireworkFactoryView:GetReward()
	if #self.result_digits < 3 then
		return
	end

	local var_32_0 = self:GetMGData():GetSimpleValue("score_reference")
	local var_32_1 = 0

	for iter_32_0 = 1, 3 do
		var_32_1 = var_32_1 + self.result_digits[iter_32_0]
	end

	local var_32_2 = 4

	for iter_32_1, iter_32_2 in ipairs(var_32_0) do
		if var_32_1 >= iter_32_2[1] and var_32_1 <= iter_32_2[2] then
			var_32_2 = iter_32_1

			break
		end
	end

	if var_32_2 <= 0 then
		return
	end

	self:SendSuccess(var_32_2)
end

function FireworkFactoryView:ResetHammerAnim()
	if self.hammerAnim then
		self:StopHammerAnim()
	end

	setActive(self.slider_bubble, false)

	self.hammerAnim = LeanTween.value(self.slider_powder.gameObject, 0, 1, (self:GetMGData():GetSimpleValue("roundTime") or var_0_2) / 100 * 2):setEase(LeanTweenType.linear):setLoopPingPong():setOnUpdate(System.Action_float(function(arg_34_0)
		self.slider_powder.value = arg_34_0
	end))
end

function FireworkFactoryView:StopHammerAnim()
	if not self.hammerAnim then
		return
	end

	LeanTween.cancel(self.hammerAnim.uniqueId)

	self.hammerAnim = nil
end

function FireworkFactoryView:UpdateContainer()
	self:SetSprite(self.btn_hammer_text, var_0_5[self.progressDispense + 1])

	local var_36_0 = 0

	for iter_36_0 = 1, 3 do
		if self.result_digits[iter_36_0] then
			var_36_0 = var_36_0 + self.result_digits[iter_36_0]
		end
	end

	self.slider_progress.value = var_36_0 / 300
end

function FireworkFactoryView:StopProgressAnim()
	if not self.progressAnim then
		return
	end

	LeanTween.cancel(self.progressAnim.uniqueId)

	self.progressAnim = nil
end

function FireworkFactoryView:CheckballLoaded()
	return _.all(self.ballSelectStatus, function(arg_39_0)
		return arg_39_0 > 0
	end)
end

function FireworkFactoryView:CheckpowderDispensed()
	return #self.result_digits >= 3
end

function FireworkFactoryView:UpdateBall(arg_41_1, arg_41_2)
	setActive(arg_41_1, arg_41_2 > 0)

	if arg_41_2 <= 0 then
		return
	end

	arg_41_1:GetComponent("Image").color = self.TransformColor(var_0_3[arg_41_2].color)

	self:SetSprite(arg_41_1:Find("symbol"), var_0_3[arg_41_2].name)
end

function FireworkFactoryView:UpdateRing(arg_42_1, arg_42_2)
	if arg_42_1 <= 0 or arg_42_1 > 3 then
		return
	end

	local var_42_0 = self.plateRings[arg_42_1]

	setActive(self.plateRings[arg_42_1], arg_42_2 > 0)

	if arg_42_2 <= 0 then
		return
	end

	var_42_0:GetComponent("Image").color = self.TransformColor(var_0_3[arg_42_2].color)
end

function FireworkFactoryView:ResetView()
	_.each(self.plateRings, function(arg_44_0)
		setActive(arg_44_0, false)
	end)
	_.each(self.ballSelects, function(arg_45_0)
		setActive(arg_45_0:Find("ball"), false)
		setActive(arg_45_0:Find("selected"), false)
	end)
	setText(self.timesText, self:GetMGHubData().count)

	local var_43_0 = self:GetMGData():GetRuntimeData("elements")

	if var_43_0 and #var_43_0 > 3 and var_43_0[4] == SummerFeastScene.GetCurrentDay() then
		for iter_43_0 = 1, 3 do
			self.ballSelectStatus[iter_43_0] = var_43_0[iter_43_0]

			if var_43_0[iter_43_0] > 0 then
				self:UpdateRing(iter_43_0, var_43_0[iter_43_0])
				self:UpdateBall(self.ballSelects[iter_43_0]:Find("ball"), var_43_0[iter_43_0])
			end
		end
	end

	self:UdpateSelectedBall(1)
	self:UpdateNextBtn()
	setActive(self.slider_bubble, false)
	setActive(self.progress_sub_mark_1, false)
	setActive(self.progress_sub_mark_2, false)
end

function FireworkFactoryView:UdpateSelectedBall(arg_46_1)
	if arg_46_1 <= 0 or arg_46_1 > 3 then
		return
	end

	if self.lastSelectedBall then
		if self.lastSelectedBall == arg_46_1 then
			return
		end

		setActive(self.ballSelects[self.lastSelectedBall]:Find("selected"), false)
	end

	setActive(self.ballSelects[arg_46_1]:Find("selected"), true)

	self.lastSelectedBall = arg_46_1
end

function FireworkFactoryView:EnterDispenseView()
	setActive(self.dispenseView, true)

	self.flagDispense = true
	self.progressDispense = #self.result_digits >= 3 and 4 or 0

	self:UpdateContainer()

	self.slider_powder.value = 0
end

function FireworkFactoryView:ExitDispenseView()
	if not self.flagDispense then
		return
	end

	self:UpdateNextBtn()
	self:StopHammerAnim()
	self:StopProgressAnim()

	self.progressDispense = 0

	setActive(self.dispenseView, false)
	setButtonEnabled(self.btn_hammer, true)
	setText(self.timesText, self:GetMGHubData().count)
	setActive(self.slider_bubble, false)

	if self.effect_light then
		setActive(self.effect_light, false)
	end

	self.flagDispense = false
end

function FireworkFactoryView:willExit()
	self:ExitDispenseView()
	pg.UIMgr.GetInstance():UnOverlayPanel(self.top, self._tf)

	if self.OPTimer then
		self.OPTimer:Stop()

		self.OPTimer = nil
	end
end

return FireworkFactoryView
