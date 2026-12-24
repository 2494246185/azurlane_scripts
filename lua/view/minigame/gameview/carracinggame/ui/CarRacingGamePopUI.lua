local CarRacingGamePopUI = class("CarRacingGamePopUI")

CarRacingGamePopUI.COUNT_DOWN = "CarRacingGamePopUI:COUNT_DOWN"
CarRacingGamePopUI.PAUSE_GAME = "CarRacingGamePopUI:PAUSE_GAME"
CarRacingGamePopUI.LEAVE_GAME = "CarRacingGamePopUI:LEAVE_GAME"
CarRacingGamePopUI.BACK_MENU = "CarRacingGamePopUI:BACK_MENU"

function CarRacingGamePopUI:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self._event = arg_1_2
	self._panels = {}
	self._gameVo = arg_1_3
	self.countUI = self:CreatePopup(arg_1_1, "CountUI")
	self.pauseUI = self:CreatePopup(arg_1_1, "PauseUI")
	self.leaveUI = self:CreatePopup(arg_1_1, "LeaveUI")
	self.settlementUI = self:CreatePopup(arg_1_1, "SettleMentUI")

	self.countUI:SetEndEvent(function()
		self:ClearUI()
		self._event:emit(CarRacingGamePopUI.COUNT_DOWN)
	end)
	self.pauseUI:SetTFText("ad/desc", i18n("CarRacingGame_Pause_Text"))
	self.pauseUI:BindButton("ad/btnConfirm", function()
		self:ResumeGame()
	end)
	self.leaveUI:SetTFText("ad/desc", i18n("CarRacingGame_Leave_Text"))
	self.leaveUI:BindButton("ad/btnConfirm", function()
		self:ClearUI()
		self._event:emit(CarRacingGamePopUI.LEAVE_GAME)
	end, SFX_CANCEL)
	self.leaveUI:BindButton("ad/btnCancel", function()
		self:ResumeGame()
	end, SFX_CANCEL)
	self.settlementUI:BindButton("ad/btnOver", function()
		self:ClearUI()
		self._event:emit(CarRacingGamePopUI.BACK_MENU)
	end)
end

function CarRacingGamePopUI:CreatePopup(arg_7_1, arg_7_2)
	local var_7_0 = CarRacingGamePopup.New(findTF(arg_7_1, "pop/" .. arg_7_2), self._event)

	table.insert(self._panels, var_7_0)

	return var_7_0
end

function CarRacingGamePopUI:ShowPopup(arg_8_1, arg_8_2)
	if arg_8_2 == false then
		arg_8_1:Show(false)

		return
	end

	self:ClearUI()
	arg_8_1:Show(true)
end

function CarRacingGamePopUI:ReadyStart()
	self:PopCountUI(true)
end

function CarRacingGamePopUI:PopCountUI(arg_10_1)
	self:ShowPopup(self.countUI, arg_10_1)
end

function CarRacingGamePopUI:PopPauseUI()
	self:ShowPopup(self.pauseUI, true)
	self._event:emit(CarRacingGamePopUI.PAUSE_GAME, true)
end

function CarRacingGamePopUI:PopLeaveUI()
	self:ShowPopup(self.leaveUI, true)
	self._event:emit(CarRacingGamePopUI.PAUSE_GAME, true)
end

function CarRacingGamePopUI:PopSettlementUI(arg_13_1)
	self.settlementUI:SetTFText("ad/this_time/Text", i18n("CarRacingGame_Settlement_This_Text") .. CarRacingGameHelper.GetTimeHHMM(self._gameVo:GetFinishTime()))
	self.settlementUI:SetTFText("ad/best_time/Text", i18n("CarRacingGame_Settlement_best_Text") .. CarRacingGameHelper.GetTimeHHMM(self._gameVo:GetBestTime()))
	self:ShowPopup(self.settlementUI, arg_13_1)
end

function CarRacingGamePopUI:ResumeGame()
	self:ClearUI()
	self._event:emit(CarRacingGamePopUI.PAUSE_GAME, false)
end

function CarRacingGamePopUI:BackPressed()
	if self.pauseUI:IsShowing() or self.leaveUI:IsShowing() then
		self:ResumeGame()

		return true
	end

	return self.countUI:IsShowing() or self.settlementUI:IsShowing()
end

function CarRacingGamePopUI:ClearUI()
	for iter_16_0, iter_16_1 in ipairs(self._panels) do
		iter_16_1:Show(false)
	end
end

function CarRacingGamePopUI:Dispose()
	for iter_17_0, iter_17_1 in ipairs(self._panels) do
		iter_17_1:Dispose()
	end

	self._panels = {}
	self._event = nil
end

return CarRacingGamePopUI
