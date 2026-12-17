local CarRacingGameCar = class("CarRacingGameCar")

CarRacingGameCar.State = CarRacingGameConst.CAR_CONDITION

function CarRacingGameCar:Ctor(arg_1_1, arg_1_2, arg_1_3, arg_1_4, arg_1_5)
	self.id = arg_1_2
	self.tf = arg_1_1
	self.runningData = arg_1_3
	self.car_arrow = arg_1_1:Find("car_arrow")
	self.goBtn = self.car_arrow:Find("go")
	self.fixBtn = self.car_arrow:Find("fix")
	self.spineTF = self.tf:Find("spine")
	self.spineAnimUI = GetComponent(self.spineTF, "SpineAnimUI")
	self.playingAction = nil
	self.lunzi = self.tf:Find("lunzi")
	self.weibu = self.tf:Find("weibu")
	self._buttons = {
		self.goBtn,
		self.fixBtn
	}
	self._onClick = arg_1_4
	self.config = CarRacingGameConst.CAR_CONFIG[arg_1_2]
	self.speed = self.config.car_speed_normal
	self.upSpeed = self.config.car_speed_up

	for iter_1_0, iter_1_1 in ipairs(self._buttons) do
		onButton(nil, iter_1_1, function()
			if self._onClick then
				self:_onClick()
			end
		end, SFX_CONFIRM)
	end

	self.firstClickTime = 0
	self.NeedClickTime = 0
	self.state = nil
	self.lunziDis = nil
	self.stopCnt = 0

	self:SetSartPos(arg_1_5 or arg_1_1.anchoredPosition)
end

function CarRacingGameCar:GetPosX()
	return self.tf.localPosition.x
end

function CarRacingGameCar:GetPosY()
	return self.tf.localPosition.y
end

function CarRacingGameCar:GetWeiBuPos()
	return self.weibu.localPosition
end

function CarRacingGameCar:Prepare()
	self:SetPosition(0)

	self.firstClickTime = 0
	self.NeedClickTime = 0
	self.lunziDis = self.lunzi.localPosition.x
	self.stopCnt = 0

	setActive(self.tf, true)
end

function CarRacingGameCar:SetFirstClickTime(arg_7_1)
	self.firstClickTime = arg_7_1
end

function CarRacingGameCar:GetFirstClickTime()
	return self.firstClickTime
end

function CarRacingGameCar:SetNeedClickTime(arg_9_1)
	self.NeedClickTime = arg_9_1
end

function CarRacingGameCar:GetNeedClickTime()
	return self.NeedClickTime
end

function CarRacingGameCar:AddStopCnt()
	self.stopCnt = self.stopCnt + 1
end

function CarRacingGameCar:GetStopCnt()
	return self.stopCnt
end

function CarRacingGameCar:GetLunZiDis()
	return self.lunziDis
end

function CarRacingGameCar:getConfig(arg_14_1)
	return self.config[arg_14_1]
end

function CarRacingGameCar:SetParent(arg_15_1)
	setParent(self.tf, arg_15_1)
end

function CarRacingGameCar:SetState(arg_16_1)
	self.state = arg_16_1

	self:RefreshStateUI()
end

function CarRacingGameCar:RefreshStateUI()
	setActive(self.fixBtn, self.state == CarRacingGameCar.State.breakdown)
	setActive(self.goBtn, self.state == CarRacingGameCar.State.speedup)
end

function CarRacingGameCar:HideConditionUI()
	setActive(self.fixBtn, false)
	setActive(self.goBtn, false)
end

function CarRacingGameCar:SetPosition(arg_19_1)
	self.distance = arg_19_1

	setAnchoredPosition(self.tf, {
		x = arg_19_1 + self.startPos.x,
		y = self.startPos.y
	})
end

function CarRacingGameCar:SetSartPos(arg_20_1)
	self.startPos = {
		x = arg_20_1.x,
		y = arg_20_1.y
	}
end

function CarRacingGameCar:GetID()
	return self.id
end

function CarRacingGameCar:GetState()
	return self.state
end

function CarRacingGameCar:GetDistance()
	return self.distance
end

function CarRacingGameCar:GetPosition()
	return self.tf.anchoredPosition
end

function CarRacingGameCar:SetAction(arg_25_1, arg_25_2, arg_25_3)
	arg_25_2 = arg_25_2 or 0
	arg_25_3 = arg_25_3 ~= false

	if self.playingAction == arg_25_1 and self.playingLoop == arg_25_3 and arg_25_3 then
		return
	end

	self.playingAction = arg_25_1
	self.playingLoop = arg_25_3

	local var_25_0 = self.spineAnimUI:GetAnimationState()

	if not var_25_0 then
		self.spineAnimUI:Start()

		var_25_0 = self.spineAnimUI:GetAnimationState()
	end

	var_25_0:SetAnimation(arg_25_2, arg_25_1, arg_25_3)
end

function CarRacingGameCar:GetSpeed()
	if self.state == CarRacingGameCar.State.accelerate then
		return self.upSpeed
	end

	if self.state == CarRacingGameCar.State.normal or self.state == CarRacingGameCar.State.speedup or self.state == CarRacingGameCar.State.breakdown or self.state == CarRacingGameCar.State.goline then
		return self.speed
	end

	return 0
end

function CarRacingGameCar:IsGoLine()
	return self.state == CarRacingGameCar.State.goline
end

function CarRacingGameCar:IsFinished()
	return self.state == CarRacingGameCar.State.finish
end

function CarRacingGameCar:Clear()
	self.stopCnt = 0

	self:SetPosition(0)
	self:SetState(CarRacingGameCar.State.normal)
	setActive(self.tf, false)
end

function CarRacingGameCar:Dispose()
	if self._disposed then
		return
	end

	self:Clear()

	for iter_30_0, iter_30_1 in ipairs(self._buttons) do
		removeOnButton(iter_30_1)
	end

	self._buttons = {}
	self._onClick = nil
	self.runningData = nil
	self._disposed = true
end

return CarRacingGameCar
