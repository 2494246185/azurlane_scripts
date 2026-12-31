local CarRacingGameBossMgr = class("CarRacingGameBossMgr")

CarRacingGameBossMgr.State = CarRacingGameConst.BOSS_STATE
CarRacingGameBossMgr.CATCH_CAR = "CarRacingGameBossMgr:CATCH_CAR"
CarRacingGameBossMgr.Action = {
	[CarRacingGameBossMgr.State.running] = "running",
	[CarRacingGameBossMgr.State.catch] = "catch",
	[CarRacingGameBossMgr.State.standing] = "standing"
}

function CarRacingGameBossMgr:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self.road = arg_1_2:GetRoadTF()
	self.data = arg_1_2
	self.scene = arg_1_1
	self._event = arg_1_3
	self._tf, self.startTf = arg_1_2:GetBossTplAndPos()
	self.kill_line = arg_1_2:GetBossKilLine()
	self.config = CarRacingGameConst.KILLER_CONFIG
	self.spineTF = self._tf:Find("spine")
	self.cameraTF = self._tf:Find("kill")
	self.spineAnimUI = GetComponent(self.spineTF, "SpineAnimUI")
	self.cameraAnimUI = GetComponent(self.cameraTF, "SpineAnimUI")
	self.speedX = self.config.killer_speed
	self.stopCarTime = self.config.killer_drag
	self.stopSelfTime = self.config.killer_reborn
	self.startMoveTime = self.config.killer_start
	self.impactLine = self.config.killer_line_long
	self.walkTask = false
	self.walktaskId = pg.activity_event_racing_chat.get_id_list_by_type[1][1]
	self.catchtaskId = pg.activity_event_racing_chat.get_id_list_by_type[4][1]
end

function CarRacingGameBossMgr:Prepare()
	self:Clear()
	setParent(self._tf, self.road)
	setParent(self.kill_line, self.road)
	setAnchoredPosition(self._tf, self.startTf.anchoredPosition)
	setAnchoredPosition(self.kill_line, self.startTf.anchoredPosition)
	self.kill_line:SetSiblingIndex(0)
	self._tf:SetSiblingIndex(1)

	self.state = CarRacingGameBossMgr.State.running

	self:SetAction(CarRacingGameBossMgr.Action[CarRacingGameBossMgr.State.running], 0, true)

	self.walkTask = false
end

function CarRacingGameBossMgr:Step(arg_3_1)
	if self._disposed or not self.state or arg_3_1 <= 0 then
		return
	end

	if self.time < self.startMoveTime then
		self.time = self.time + arg_3_1

		return
	end

	local var_3_0 = self._tf.localPosition.x + self.impactLine
	local var_3_1 = self.data:GetNearCar()

	if self.data:GetEndPosX() <= self._tf.localPosition.x + self.impactLine or var_3_1:IsFinished() then
		self:SetAction(CarRacingGameBossMgr.Action[CarRacingGameBossMgr.State.standing], 0, true)

		return
	end

	setAnchoredPosition(self.kill_line, {
		x = var_3_0,
		y = self.kill_line.localPosition.y
	})

	if self.state == CarRacingGameBossMgr.State.catch then
		if self.catchCar:GetState() == CarRacingGameCar.State.catch then
			return
		end

		self.catchCar = nil
		self.waitTime = self.stopSelfTime
		self.state = CarRacingGameBossMgr.State.standing

		self:SetAction(CarRacingGameBossMgr.Action[CarRacingGameBossMgr.State.standing], 0, true)

		return
	end

	if self.state == CarRacingGameBossMgr.State.standing then
		self.waitTime = self.waitTime - arg_3_1

		if self.waitTime <= 0 then
			self.state = CarRacingGameBossMgr.State.running

			self:SetAction(CarRacingGameBossMgr.Action[CarRacingGameBossMgr.State.running], 0, true)
		end

		return
	end

	if var_3_1:GetState() == CarRacingGameCar.State.catch then
		return
	end

	self:Move(var_3_1, arg_3_1)

	if math.abs(self.data:GetCarPosx(var_3_1) - self._tf.localPosition.x) > self.impactLine then
		return
	end

	if self._event(CarRacingGameBossMgr.CATCH_CAR, {
		car = var_3_1,
		duration = self.stopCarTime
	}) then
		self.catchCar = var_3_1
		self.state = CarRacingGameBossMgr.State.catch

		self:SetAction(CarRacingGameBossMgr.Action[CarRacingGameBossMgr.State.catch], 0, true)
		self._event(CarRacingGameConst.SEND_TASK_ID, {
			id = self.catchtaskId
		})
	else
		self.waitTime = self.stopSelfTime
		self.state = CarRacingGameBossMgr.State.standing

		self:SetAction(CarRacingGameBossMgr.Action[CarRacingGameBossMgr.State.standing], 0, false)
	end
end

function CarRacingGameBossMgr:Move(arg_4_1, arg_4_2)
	local var_4_0 = self._tf.localPosition
	local var_4_1 = self.data:GetCarPosx(arg_4_1) - self._tf.localPosition.x
	local var_4_2 = self.data:GetCarPosY(arg_4_1) - self._tf.localPosition.y
	local var_4_3 = math.abs(var_4_1)
	local var_4_4 = math.max(self.speedX, 0) * arg_4_2
	local var_4_5

	if var_4_3 > 0 then
		var_4_5 = math.min(var_4_4 / var_4_3, 1)
	elseif math.abs(var_4_2) > 0 then
		var_4_5 = math.min(var_4_4 / math.abs(var_4_2), 1)
	else
		return
	end

	if self.walkTask == false and var_4_0.x - self.startTf.localPosition.x > CarRacingGameConst.KILLLER_MOVE_TALK_DISTANCE then
		self.walkTask = true

		self._event(CarRacingGameConst.SEND_TASK_ID, {
			id = self.walktaskId
		})
	end

	setAnchoredPosition(self._tf, {
		x = var_4_0.x + var_4_1 * var_4_5,
		y = var_4_0.y + var_4_2 * var_4_5
	})
end

function CarRacingGameBossMgr:SetAction(arg_5_1, arg_5_2, arg_5_3)
	arg_5_2 = arg_5_2 or 0
	arg_5_3 = arg_5_3 ~= false

	if self.playingAction == arg_5_1 and self.playingLoop == arg_5_3 and arg_5_3 then
		return
	end

	self.playingAction = arg_5_1
	self.playingLoop = arg_5_3

	if arg_5_1 == "catch" then
		self.cameraAnimUI:SetAction("flash", 0)
	else
		self.cameraAnimUI:SetAction("normal", 0)
	end

	local var_5_0 = self.spineAnimUI:GetAnimationState()

	if not var_5_0 then
		self.spineAnimUI:Start()

		var_5_0 = self.spineAnimUI:GetAnimationState()
	end

	var_5_0:SetAnimation(arg_5_2, arg_5_1, arg_5_3)
end

function CarRacingGameBossMgr:Clear()
	self.state = nil
	self.time = 0
	self.waitTime = 0
	self.catchCar = nil
	self.playingAction = nil
	self.playingLoop = nil
end

function CarRacingGameBossMgr:Dispose()
	if self._disposed then
		return
	end

	self:Clear()

	self._event = nil
	self.data = nil
	self.scene = nil
	self._disposed = true
end

return CarRacingGameBossMgr
