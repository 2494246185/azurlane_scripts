local CarRacingGameView = class("CarRacingGameView", import("..BaseMiniGameView"))
local var_0_1 = 91

function CarRacingGameView:getUIName()
	return "CarRacingGameUI"
end

function CarRacingGameView:initEvent()
	if not self.handle then
		self.handle = UpdateBeat:CreateListener(self.OnUpdate, self)

		UpdateBeat:AddListener(self.handle)
	end

	self:bind(CarRacingGameCarMgr.ALL_FINISH, function()
		self._gameVo:SetFinishTime()

		self.allFinish = true
	end)
	self:bind(CarRacingGameCarMgr.ALL_STOP, function()
		self.allStop = true

		if self.finishEndEffect == true then
			self:onGameOver()
		end
	end)
	self:bind(CarRacingGameScene.FINISH_END_EFFECT, function()
		self.finishEndEffect = true

		if self.allStop == true then
			self:onGameOver()
		end
	end)
	self:bind(CarRacingGamePopUI.COUNT_DOWN, function()
		self:gameStart()
	end)
	self:bind(CarRacingGamePopUI.PAUSE_GAME, function(arg_7_0, arg_7_1)
		if arg_7_1 then
			self:pauseGame()
		else
			self:resumeGame()
		end
	end)
	self:bind(CarRacingGamePopUI.LEAVE_GAME, function()
		self:closeView()
	end)
	self:bind(CarRacingGamePopUI.BACK_MENU, function()
		self:closeView()
	end)
	self:bind(CarRacingGameConst.ADD_TASK, function(arg_10_0, arg_10_1)
		self._taskQue:push(arg_10_1)
	end)
	self:bind(CarRacingGameConst.USE_TASK, function()
		self._taskQue:pop()
	end)
end

function CarRacingGameView:didEnter()
	self:initEvent()

	self._gameVo = CarRacingGameVo.New()

	self._gameVo:SetBestTime(CarRacingGameHelper.GetBestTime())

	self._taskQue = CrossRoadGameQue.New()
	self.menuUI = findTF(self._tf, "ui/menuUI")
	self._menuParent = self.menuUI.parent
	self._menuOverlaid = false
	self.gamingUI = findTF(self._tf, "ui/gamingUI")
	self.menuUIBg = findTF(self._tf, "ui/bg")

	setActive(findTF(self._tf, "tpl"), false)
	setActive(findTF(self._tf, "clickMask"), false)

	self.popUI = CarRacingGamePopUI.New(self._tf, self, self._gameVo)
	self.gameScene = CarRacingGameScene.New(self._tf, self, self._gameVo)
	self._bestTime = findTF(self.gamingUI, "top/time/best_time/Text")
	self._thisTime = findTF(self.gamingUI, "top/time/this_time/Text")
	self.head = findTF(self.gamingUI, "top/head")
	self.chatHead = findTF(self.head, "charater")
	self.chatText = findTF(self.head, "talk/Text")
	self.Camera_toggle = findTF(self.gamingUI, "top/Camera_toggle")
	self.CameraText = findTF(self.Camera_toggle, "bg/Text")
	self.allFinish = false
	self.allStop = false
	self.finishEndEffect = false

	self:InitMenu()
	self:showMenu()
end

function CarRacingGameView:InitMenu()
	onButton(self, findTF(self.menuUI, "ui/btnStart"), function()
		self:readyStart()
	end, SFX_CONFIRM)
	onButton(self, findTF(self.menuUI, "ui/btnBack"), function()
		self:HideMenu()
		self:closeView()
	end, SFX_CANCEL)
	onButton(self, findTF(self.menuUI, "ui/btnRule"), function()
		pg.MsgboxMgr.GetInstance():ShowMsgBox({
			type = MSGBOX_TYPE_HELP,
			helps = pg.gametip.carracing_minigame_help.tip
		})
	end, SFX_CANCEL)
	onButton(self, findTF(self.gamingUI, "back"), function()
		if self._state == "playing" then
			self.popUI:PopLeaveUI()
		end
	end, SFX_CANCEL)
	onButton(self, findTF(self.gamingUI, "pause"), function()
		if self._state == "playing" then
			self.popUI:PopPauseUI()
		end
	end, SFX_CONFIRM)
	setText(self.CameraText, i18n("CarRacingGame_Settlement_Time_Text"))
	onToggle(self, self.Camera_toggle, function(arg_19_0)
		local var_19_0 = CarRacingGameConst.SET_CAMERA_AUTO

		if PlayerPrefs.GetInt(CarRacingGameConst.SET_CAMERA_AUTO, 0) == 1 == arg_19_0 then
			return
		end

		self:SwitchKey(var_19_0, arg_19_0)
	end, SFX_CONFIRM)
end

function CarRacingGameView:showMenu()
	self._state = "menu"

	self.popUI:ClearUI()
	setActive(self.menuUI, true)
	setActive(self.menuUIBg, true)

	if not self._menuOverlaid then
		pg.UIMgr.GetInstance():BlurPanel(self.menuUI)

		self._menuOverlaid = true
	end

	setActive(self.gamingUI, false)

	if not PlayerPrefs.HasKey(CarRacingGameConst.FIRST_CLICK_GAME .. "_" .. getProxy(PlayerProxy):getRawData().id) then
		self:SwitchKey(CarRacingGameConst.FIRST_CLICK_GAME .. "_" .. getProxy(PlayerProxy):getRawData().id, true)
		pg.MsgboxMgr.GetInstance():ShowMsgBox({
			type = MSGBOX_TYPE_HELP,
			helps = pg.gametip.carracing_minigame_help.tip
		})
	end
end

function CarRacingGameView:HideMenu()
	if self._menuOverlaid then
		pg.UIMgr.GetInstance():UnOverlayPanel(self.menuUI, self._menuParent)

		self._menuOverlaid = false
	end

	if self.menuUI then
		setActive(self.menuUI, false)
	end

	if self.menuUIBg then
		setActive(self.menuUIBg, false)
	end
end

function CarRacingGameView:readyStart()
	if self._state ~= "menu" then
		return
	end

	self._gameVo:Prepare()

	self.allFinish = false
	self.allStop = false
	self.finishEndEffect = false

	self._gameVo:SetBestTime(CarRacingGameHelper.GetBestTime())

	self._state = "countdown"

	local var_22_0 = CarRacingGameConst.SET_CAMERA_AUTO

	if not PlayerPrefs.HasKey(CarRacingGameConst.SET_CAMERA_AUTO) then
		self:SwitchKey(var_22_0, true)
	end

	triggerToggle(self.Camera_toggle, PlayerPrefs.GetInt(var_22_0, 0) == 1)
	self:HideMenu()
	setActive(self.gamingUI, true)
	self.popUI:ReadyStart()
	self.gameScene:Prepare()
end

function CarRacingGameView:gameStart()
	if self._state ~= "countdown" then
		return
	end

	self._gameVo:SetPaused(false)
	self._gameVo:SetSettlement(false)

	self._state = "playing"
	self._hasPlayed = true
	self._playRecordSubmitted = false

	setActive(self.head, false)
	self:RefreshTime()
end

function CarRacingGameView:pauseGame()
	if self._state ~= "playing" then
		return
	end

	self._gameVo:SetPaused(true)

	self._state = "paused"
end

function CarRacingGameView:resumeGame()
	if self._state ~= "paused" then
		return
	end

	self._gameVo:SetPaused(false)

	self._state = "playing"
end

function CarRacingGameView:OnUpdate()
	self:gameStep()
end

function CarRacingGameView:gameStep()
	if self._state ~= "playing" then
		return
	end

	self.gameScene:Step()
	self:RefreshTime()
	self:RefreshHead()
end

function CarRacingGameView:RefreshTime()
	if self.allFinish then
		return
	end

	setText(self._bestTime, (CarRacingGameHelper.GetTimeHHMM(self._gameVo:GetBestTime())))
	setText(self._thisTime, (CarRacingGameHelper.GetTimeHHMM(self._gameVo:GetElapsedTime())))
end

function CarRacingGameView:RefreshHead()
	local var_29_0 = self._gameVo:GetElapsedTime()

	if var_29_0 < self._gameVo:GetTaskShowTime() then
		return
	end

	if self._taskQue:empty() then
		setActive(self.head, false)
	else
		setActive(self.head, true)

		local var_29_1 = pg.activity_event_racing_chat[self._taskQue:head()]

		setText(self.chatText, var_29_1.text)
		LoadImageSpriteAsync("qicon/" .. var_29_1.character, "", self.chatHead)
		self._taskQue:pop()
		self._gameVo:SetTaskShowTime(var_29_1.show_time / 1000 + var_29_0)
	end
end

function CarRacingGameView:SubmitPlayRecord()
	if not self._hasPlayed or self._playRecordSubmitted then
		return
	end

	self._playRecordSubmitted = true
	self._playRecordPending = self:GetMGHubData().count > 0

	self:SendSuccess(0)
end

function CarRacingGameView:closeView()
	if self._exitCommitted or self._state == "closed" then
		return
	end

	self._exitRequested = true
	self._state = "exiting"

	if self._gameVo then
		self._gameVo:SetPaused(true)
	end

	self:SubmitPlayRecord()

	if self._playRecordPending or self._exitCommitted then
		return
	end

	self._exitCommitted = true

	CarRacingGameView.super.closeView(self)
end

function CarRacingGameView:OnGetAwardDone(arg_32_1)
	if not self._playRecordPending then
		return
	end

	if arg_32_1.hubid ~= self:GetMGHubData().id or arg_32_1.cmd ~= MiniGameOPCommand.CMD_COMPLETE then
		return
	end

	self._playRecordPending = false

	if self._exitRequested then
		self:closeView()
	end
end

function CarRacingGameView:onGameOver()
	if self._state ~= "playing" and self._state ~= "paused" then
		return
	end

	self._gameVo:SetPaused(false)
	self._gameVo:SetSettlement(true)

	self._state = "settlement"

	getProxy(MiniGameProxy):UpdataHighScore(var_0_1, {
		CarRacingGameHelper.TimeToScore(self._gameVo:GetFinishTime()),
		1
	})
	self:SubmitPlayRecord()
	self._gameVo:SetBestTime(CarRacingGameHelper.GetBestTime())
	self:RefreshTime()
	self.popUI:PopSettlementUI(true)
	self.gameScene:Dispose()
end

function CarRacingGameView:OnApplicationPaused(arg_34_1)
	if arg_34_1 == false or self._state ~= "playing" then
		return
	end

	self.popUI:PopPauseUI()
end

function CarRacingGameView:onBackPressed()
	if self._exitRequested then
		return
	end

	if not self.popUI then
		return
	end

	if self.popUI:BackPressed() then
		return
	end

	if self._state == "playing" then
		self.popUI:PopLeaveUI()
	elseif self._state == "menu" then
		self:HideMenu()
		self:closeView()
	end
end

function CarRacingGameView:SwitchKey(arg_36_1, arg_36_2)
	PlayerPrefs.SetInt(arg_36_1, arg_36_2 and 1 or 0)
	PlayerPrefs.Save()
end

function CarRacingGameView:willExit()
	self:HideMenu()

	self._state = "closed"

	if self.handle then
		UpdateBeat:RemoveListener(self.handle)

		self.handle = nil
	end

	if self.gameScene then
		self.gameScene:Dispose()

		self.gameScene = nil
	end

	if self.popUI then
		self.popUI:Dispose()

		self.popUI = nil
	end

	if self._gameVo then
		self._gameVo:Clear()

		self._gameVo = nil
	end
end

return CarRacingGameView
