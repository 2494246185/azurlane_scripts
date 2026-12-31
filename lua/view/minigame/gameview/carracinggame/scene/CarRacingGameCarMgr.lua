local CarRacingGameCarMgr = class("CarRacingGameCarMgr")

CarRacingGameCarMgr.ALL_FINISH = "CarRacingGameCarMgr:ALL_FINISH"
CarRacingGameCarMgr.ALL_STOP = "CarRacingGameCarMgr:ALL_STOP"
CarRacingGameCarMgr.State = CarRacingGameConst.CAR_CONDITION
CarRacingGameCarMgr.Action = {
	[CarRacingGameCarMgr.State.normal] = "normal",
	[CarRacingGameCarMgr.State.speedup] = "burst_ex",
	[CarRacingGameCarMgr.State.breakdown] = "stall_ex",
	[CarRacingGameCarMgr.State.stop] = "speed_stop",
	[CarRacingGameCarMgr.State.accelerate] = "speed_up",
	[CarRacingGameCarMgr.State.goline] = "normal",
	[CarRacingGameCarMgr.State.finish] = "normal"
}

function CarRacingGameCarMgr:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self._sceneMaskTF = arg_1_1
	self._data = arg_1_2
	self._event = arg_1_3
	self._cars = {}
	self._timers = {}
	self._clicked = {}

	self:Init()
end

function CarRacingGameCarMgr:Init()
	local var_2_0 = self._data:GetCarTplList()

	self.roads = self._data:GetRoadList()

	for iter_2_0, iter_2_1 in ipairs(self.roads) do
		setParent(var_2_0[iter_2_0], iter_2_1:GetRoadTF())

		local var_2_1 = CarRacingGameCar.New(var_2_0[iter_2_0], iter_2_0, self._data, function(arg_3_0)
			self:OnCarClick(arg_3_0)
		end, iter_2_1:GetCarStartPos())

		self._cars[iter_2_0] = var_2_1

		iter_2_1:SetRoadCar(var_2_1)
	end

	self._data:SetCarList(self._cars)
end

function CarRacingGameCarMgr:RandomState(arg_4_1)
	return CarRacingGameHelper.WeightRandom(arg_4_1:getConfig("car_condition_weight"))
end

function CarRacingGameCarMgr:RandomInterval(arg_5_1)
	return CarRacingGameHelper.ConfigRandom(arg_5_1, arg_5_1:GetDistance() >= arg_5_1:getConfig("car_length_progress") and "car_interval_time_ex" or "car_interval_time")
end

function CarRacingGameCarMgr:SetCarState(arg_6_1, arg_6_2, arg_6_3)
	local var_6_0 = arg_6_1:GetID()

	arg_6_1:SetState(arg_6_2)

	self._timers[var_6_0] = math.max(arg_6_3, 0)
	self._clicked[var_6_0] = false

	arg_6_1:SetNeedClickTime((arg_6_2 == CarRacingGameCarMgr.State.breakdown or arg_6_2 == CarRacingGameCarMgr.State.speedup or nil) and (self._timers[var_6_0] or 0))
end

function CarRacingGameCarMgr:Prepare()
	self._finishNotified = false
	self._stopNotified = false
	self._finishedCount = 0
	self._stoppedCount = 0
	self._timers = {}
	self._clicked = {}

	for iter_7_0, iter_7_1 in ipairs(self._cars) do
		local var_7_0 = self.roads[iter_7_0]
		local var_7_1 = CarRacingGameHelper.ConfigRandom(iter_7_1, "car_condition_start")
		local var_7_2 = iter_7_1:getConfig("car_condition")
		local var_7_3 = var_7_2 == CarRacingGameCarMgr.State.normal and var_7_1 or iter_7_1:getConfig("car_condition_last")

		iter_7_1:SetParent(self.roads[iter_7_0]:GetRoadTF())
		iter_7_1:SetSartPos(var_7_0:GetCarStartPos())
		iter_7_1:Prepare()
		var_7_0:SetDistance()
		iter_7_1:SetFirstClickTime(var_7_1)
		iter_7_1:SetAction(CarRacingGameCarMgr.Action[var_7_2], 0, var_7_2 == CarRacingGameCarMgr.State.normal)
		self:SetCarState(iter_7_1, var_7_2, var_7_3)
	end
end

function CarRacingGameCarMgr:OnCarClick(arg_8_1)
	local var_8_0 = arg_8_1:GetID()
	local var_8_1 = arg_8_1:GetState()

	if self._clicked[var_8_0] then
		return
	end

	if var_8_1 ~= CarRacingGameCarMgr.State.breakdown and var_8_1 ~= CarRacingGameCarMgr.State.speedup then
		return
	end

	self._clicked[var_8_0] = true

	arg_8_1:HideConditionUI()
	self:OnTimer(arg_8_1)
end

function CarRacingGameCarMgr:SetWalk(arg_9_1)
	self:SetCarState(arg_9_1, CarRacingGameCarMgr.State.normal, self:RandomInterval(arg_9_1))
	arg_9_1:SetAction(CarRacingGameCarMgr.Action[CarRacingGameCarMgr.State.normal], 0, true)
end

function CarRacingGameCarMgr:StopCar(arg_10_1, arg_10_2, arg_10_3)
	if not self._cars[arg_10_1] or self._cars[arg_10_1]:IsFinished() or self._cars[arg_10_1]:IsGoLine() or self._cars[arg_10_1]:GetState() == CarRacingGameCarMgr.State.stop or self._cars[arg_10_1]:GetState() == CarRacingGameCarMgr.State.catch then
		return false
	end

	self._cars[arg_10_1]:SetAction(arg_10_3 or CarRacingGameCarMgr.Action[CarRacingGameCarMgr.State.stop], 0, false)
	self:SetCarState(self._cars[arg_10_1], CarRacingGameCarMgr.State.stop, arg_10_2 or self._cars[arg_10_1]:getConfig("car_speed_stop"))
	self._cars[arg_10_1]:AddStopCnt()

	if self._cars[arg_10_1]:GetStopCnt() == 3 then
		self:CheckTask(self._cars[arg_10_1], 3)
	end

	return true
end

function CarRacingGameCarMgr:CheckTask(arg_11_1, arg_11_2)
	for iter_11_0, iter_11_1 in ipairs(pg.activity_event_racing_chat.get_id_list_by_type[arg_11_2]) do
		if tonumber(pg.activity_event_racing_chat[iter_11_1].param) == arg_11_1:GetID() then
			self._event(CarRacingGameConst.SEND_TASK_ID, {
				id = iter_11_1
			})
		end
	end
end

function CarRacingGameCarMgr:CatchCar(arg_12_1, arg_12_2)
	if not arg_12_1 or self._cars[arg_12_1:GetID()] ~= arg_12_1 or arg_12_1:IsFinished() or arg_12_1:GetState() == CarRacingGameCarMgr.State.catch or arg_12_1:IsGoLine() then
		return false
	end

	arg_12_1:SetAction(CarRacingGameCarMgr.Action[CarRacingGameCarMgr.State.stop], 0, false)
	self:SetCarState(arg_12_1, CarRacingGameCarMgr.State.catch, arg_12_2)

	return true
end

function CarRacingGameCarMgr:OnTimer(arg_13_1)
	local var_13_0 = arg_13_1:GetState()
	local var_13_1 = arg_13_1:GetID()

	if var_13_0 == CarRacingGameCarMgr.State.normal then
		local var_13_2 = self:RandomState(arg_13_1)

		if var_13_2 == CarRacingGameCarMgr.State.normal then
			self:SetWalk(arg_13_1)
		else
			arg_13_1:SetAction(CarRacingGameCarMgr.Action[var_13_2], 0, false)
			self:SetCarState(arg_13_1, var_13_2, arg_13_1:getConfig("car_condition_last"))
		end
	elseif var_13_0 == CarRacingGameCarMgr.State.breakdown then
		if self._clicked[var_13_1] then
			self:SetWalk(arg_13_1)
		else
			self:StopCar(var_13_1)
		end
	elseif var_13_0 == CarRacingGameCarMgr.State.speedup then
		if self._clicked[var_13_1] then
			self:StopCar(var_13_1)
		else
			arg_13_1:SetAction(CarRacingGameCarMgr.Action[CarRacingGameCarMgr.State.accelerate], 0, false)
			self._data:AddSpeedUpCnt()
			self:SetCarState(arg_13_1, CarRacingGameCarMgr.State.accelerate, CarRacingGameConst.CAR_SPEED_UP_TIME)
		end
	elseif var_13_0 == CarRacingGameCarMgr.State.stop or var_13_0 == CarRacingGameCarMgr.State.accelerate or var_13_0 == CarRacingGameCarMgr.State.catch then
		self:SetWalk(arg_13_1)
	end
end

function CarRacingGameCarMgr:MoveCar(arg_14_1, arg_14_2)
	if arg_14_1:IsFinished() then
		return
	end

	local var_14_0 = self.roads[arg_14_1:GetID()]
	local var_14_1 = self._data:GetStopPosX()

	arg_14_1:SetPosition(arg_14_1:GetDistance() + math.min(math.max(arg_14_2, 0), math.max(var_14_1 - var_14_0:GetCarWeiBuDistance(), 0)))
	var_14_0:SetDistance()

	local var_14_2 = var_14_0:GetCarWeiBuDistance()

	if not arg_14_1:IsGoLine() and var_14_2 >= self._data:GetEndPosX() then
		arg_14_1:SetAction(CarRacingGameCarMgr.Action[CarRacingGameCarMgr.State.goline], 0, true)
		self:SetCarState(arg_14_1, CarRacingGameCarMgr.State.goline, 0)

		self._finishedCount = self._finishedCount + 1
	end

	if arg_14_1:IsGoLine() and var_14_1 <= var_14_2 then
		arg_14_1:SetAction(CarRacingGameCarMgr.Action[CarRacingGameCarMgr.State.finish], 0, true)
		self:SetCarState(arg_14_1, CarRacingGameCarMgr.State.finish, 0)

		self._stoppedCount = self._stoppedCount + 1
	end
end

function CarRacingGameCarMgr:StepCar(arg_15_1, arg_15_2)
	local var_15_0 = arg_15_1:GetID()

	while arg_15_2 > 0 and not arg_15_1:IsFinished() do
		if arg_15_1:IsGoLine() then
			self:MoveCar(arg_15_1, arg_15_1:GetSpeed() * arg_15_2)

			return
		end

		local var_15_1 = math.min(arg_15_2, self._timers[var_15_0])

		arg_15_2 = arg_15_2 - var_15_1
		self._timers[var_15_0] = self._timers[var_15_0] - var_15_1

		self:MoveCar(arg_15_1, arg_15_1:GetSpeed() * var_15_1)

		if arg_15_1:IsFinished() then
			return
		end

		local var_15_2 = arg_15_1:GetState()

		if var_15_2 == CarRacingGameCarMgr.State.breakdown or var_15_2 == CarRacingGameCarMgr.State.speedup then
			arg_15_1:SetNeedClickTime(self._timers[var_15_0])
		end

		if self._timers[var_15_0] <= 0 then
			self:OnTimer(arg_15_1)
		end
	end
end

function CarRacingGameCarMgr:Step(arg_16_1)
	if arg_16_1 <= 0 then
		return
	end

	for iter_16_0, iter_16_1 in ipairs(self._cars) do
		self:StepCar(iter_16_1, arg_16_1)
	end

	if not self._finishNotified and self._finishedCount == #self._cars then
		self._finishNotified = true

		self._event(CarRacingGameCarMgr.ALL_FINISH)
	end

	if not self._stopNotified and self._stoppedCount == #self._cars then
		self._stopNotified = true

		self._event(CarRacingGameCarMgr.ALL_STOP)
	end

	if self._disposed then
		return
	end
end

function CarRacingGameCarMgr:Clear()
	self._timers = {}
	self._clicked = {}
	self._finishedCount = 0
	self._stoppedCount = 0
	self._finishNotified = false
	self._stopNotified = false

	for iter_17_0, iter_17_1 in ipairs(self._cars) do
		iter_17_1:Clear()
		iter_17_1:SetNeedClickTime(0)
	end
end

function CarRacingGameCarMgr:Dispose()
	if self._disposed then
		return
	end

	self:Clear()

	for iter_18_0, iter_18_1 in ipairs(self._cars) do
		iter_18_1:Dispose()
		self.roads[iter_18_0]:SetRoadCar(nil)
	end

	self._cars = {}

	self._data:SetCarList(self._cars)

	self.roads = nil
	self._data = nil
	self._event = nil
	self._disposed = true
end

return CarRacingGameCarMgr
