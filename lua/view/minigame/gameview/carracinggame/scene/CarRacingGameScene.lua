local CarRacingGameScene = class("CarRacingGameScene")

CarRacingGameScene.FINISH_END_EFFECT = "CarRacingGameScene:finish end effect"

function CarRacingGameScene:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self._TF = arg_1_1
	self._event = arg_1_2
	self._gameVo = arg_1_3
	self._sceneMask = arg_1_1:Find("sceneMask")
	self._tpl = arg_1_1:Find("tpl")

	function self._eventCallback(arg_2_0, arg_2_1, arg_2_2)
		return self:onEventHandle(arg_2_0, arg_2_1, arg_2_2)
	end

	self._gameRunningData = CarRacingGameRunningData.New(self._tpl, self._sceneMask, arg_1_3)
	self._carMgr = CarRacingGameCarMgr.New(self._sceneMask, self._gameRunningData, self._eventCallback)
	self._itemMgr = CarRacingGameItemMgr.New(self._sceneMask, self._gameRunningData, self._eventCallback)
	self._bossMgr = CarRacingGameBossMgr.New(self._sceneMask, self._gameRunningData, self._eventCallback)
	self._cameraMgr = CarRacingGameCameraMgr.New(self._sceneMask, self._gameRunningData, self._eventCallback)
	self.effect = self._sceneMask:Find("sceneContainer/sceneBg_end/vx_caidai")
	self._finishParticles = self.effect:GetComponentsInChildren(typeof(ParticleSystem), true):ToTable()

	for iter_1_0, iter_1_1 in ipairs(self._finishParticles) do
		iter_1_1.main.loop = false
	end

	self:ResetFinishEffect()

	self.seepdTaskid = pg.activity_event_racing_chat.get_id_list_by_type[2][1]
	self.clearTaskid = pg.activity_event_racing_chat.get_id_list_by_type[6][1]
	self.speedTaskFinish = false
	self.clearTaskFinish = false

	self:ShowContainer(false)
end

function CarRacingGameScene:onEventHandle(arg_3_1, arg_3_2, arg_3_3)
	if arg_3_1 == CarRacingGameCarMgr.ALL_FINISH then
		self._event:emit(arg_3_1, arg_3_2, arg_3_3)

		if not self._disposed then
			self:PlayFinishEffect()
		end
	elseif arg_3_1 == CarRacingGameBossMgr.CATCH_CAR then
		return self._carMgr:CatchCar(arg_3_2.car, arg_3_2.duration)
	elseif arg_3_1 == CarRacingGameItemMgr.HIT_ITEM then
		self._carMgr:StopCar(arg_3_2.car:GetID(), arg_3_2.item:GetStopTime(), arg_3_2.item:GetCarHitAction())
		self._carMgr:CheckTask(arg_3_2.car, 5)
	elseif arg_3_1 == CarRacingGameConst.SEND_TASK_ID then
		self._event:emit(CarRacingGameConst.ADD_TASK, arg_3_2.id)
	elseif arg_3_1 == CarRacingGameCarMgr.ALL_STOP then
		self._event:emit(arg_3_1, arg_3_2, arg_3_3)
	end
end

function CarRacingGameScene:ResetFinishEffect()
	self._finishEffectStarted = false
	self._finishEffectPlaying = false

	for iter_4_0, iter_4_1 in ipairs(self._finishParticles) do
		iter_4_1:Stop(false)
		iter_4_1:Clear(false)
	end

	setActive(self.effect, false)
end

function CarRacingGameScene:PlayFinishEffect()
	if self._finishEffectStarted then
		return
	end

	self._finishEffectStarted = true
	self._finishEffectPlaying = true

	setActive(self.effect, true)

	for iter_5_0, iter_5_1 in ipairs(self._finishParticles) do
		iter_5_1:Clear(false)
		iter_5_1:Play(false)
	end
end

function CarRacingGameScene:CheckFinishEffect()
	if not self._finishEffectPlaying then
		return
	end

	for iter_6_0, iter_6_1 in ipairs(self._finishParticles) do
		if iter_6_1:IsAlive(true) then
			return
		end
	end

	self._finishEffectPlaying = false

	setActive(self.effect, false)
	self._event:emit(CarRacingGameScene.FINISH_END_EFFECT)
end

function CarRacingGameScene:Prepare()
	self:ResetFinishEffect()
	self._carMgr:Prepare()
	self._itemMgr:Prepare()
	self._bossMgr:Prepare()
	self._cameraMgr:Prepare()

	self.speedTaskFinish = false
	self.clearTaskFinish = false

	self:ShowContainer(true)
end

function CarRacingGameScene:Step()
	self._gameVo:Step(Time.deltaTime)
	self._carMgr:Step(Time.deltaTime)

	if self._disposed then
		return
	end

	self._itemMgr:Step(Time.deltaTime)
	self._bossMgr:Step(Time.deltaTime)
	self._cameraMgr:Step()
	self:CheckTask()
	self:CheckFinishEffect()
end

function CarRacingGameScene:CheckTask()
	if self.speedTaskFinish == false and self._gameRunningData:GetSpeedUpCnt() >= pg.activity_event_racing_chat[self.seepdTaskid].param then
		self.speedTaskFinish = true

		self._event:emit(CarRacingGameConst.ADD_TASK, self.seepdTaskid)
	end

	if self.clearTaskFinish == false and self._gameRunningData:GetClearItemCnt() >= pg.activity_event_racing_chat[self.clearTaskid].param then
		self.clearTaskFinish = true

		self._event:emit(CarRacingGameConst.ADD_TASK, self.clearTaskid)
	end
end

function CarRacingGameScene:Clear()
	self:ResetFinishEffect()
	self._bossMgr:Clear()
	self._itemMgr:Clear()
	self._carMgr:Clear()
	self._gameRunningData:Clear()
end

function CarRacingGameScene:Dispose()
	if self._disposed then
		return
	end

	self:ResetFinishEffect()
	self._bossMgr:Dispose()
	self._itemMgr:Dispose()
	self._carMgr:Dispose()
	self._gameRunningData:Dispose()

	self._disposed = true
end

function CarRacingGameScene:ShowContainer(arg_12_1)
	setActive(self._sceneMask, arg_12_1)
end

return CarRacingGameScene
