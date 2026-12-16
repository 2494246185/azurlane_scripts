local CarRacingGameItemMgr = class("CarRacingGameItemMgr")

CarRacingGameItemMgr.HIT_ITEM = "CarRacingGameItemMgr:HIT_ITEM"

local var_0_1 = 2

function CarRacingGameItemMgr:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self._data = arg_1_2
	self._event = arg_1_3
	self.roads = arg_1_2:GetRoadList()
	self.items = arg_1_2:GetItemList()
	self._grids = {}
	self._itemRoads = {}
	self._hitTimes = {}
	self._reloadTimes = {}
	self._nextKinds = {}
	self._weights = {}

	for iter_1_0, iter_1_1 in ipairs(CarRacingGameConst.OBSTACLE_CONFIG) do
		table.insert(self._weights, {
			iter_1_0,
			iter_1_1.obstacle_weight
		})
	end
end

function CarRacingGameItemMgr:Prepare()
	self:Clear()

	for iter_2_0, iter_2_1 in ipairs(self.roads) do
		self._grids[iter_2_0] = {
			count = math.floor(iter_2_1.target / CarRacingGameConst.ITEM_SIZE),
			occupied = {}
		}

		for iter_2_2, iter_2_3 in ipairs(CarRacingGameConst.CAR_CONFIG[iter_2_0].obstacle_coordinate) do
			if iter_2_3[1] ~= nil then
				self:MakeItem(iter_2_0, iter_2_3[1], CarRacingGameHelper.GetGridIndex(iter_2_3[2], CarRacingGameConst.ITEM_SIZE))
			end
		end

		self:ScheduleReload(iter_2_0)
	end
end

function CarRacingGameItemMgr:ScheduleReload(arg_3_1, arg_3_2)
	local var_3_0 = CarRacingGameHelper.WeightRandom(self._weights)

	self._nextKinds[arg_3_1] = var_3_0
	self._reloadTimes[arg_3_1] = CarRacingGameHelper.RandomRange(arg_3_2 or CarRacingGameConst.OBSTACLE_CONFIG[var_3_0].obstacle_reload)
end

function CarRacingGameItemMgr:CanSpawnAt(arg_4_1, arg_4_2)
	local var_4_0

	if arg_4_2 < 1 or arg_4_2 >= self._grids[arg_4_1].count or self._grids[arg_4_1].occupied[arg_4_2] then
		do return false end

		var_4_0 = CarRacingGameHelper.GetGridPosition(arg_4_2, CarRacingGameConst.ITEM_SIZE) - self.roads[arg_4_1]:GetCarItemDistance()
	end

	return var_4_0 >= var_0_1 * CarRacingGameConst.ITEM_SIZE
end

function CarRacingGameItemMgr:GetEmptyGrid(arg_5_1)
	local var_5_0 = {}

	for iter_5_0 = 1, self._grids[arg_5_1].count - 1 do
		if self:CanSpawnAt(arg_5_1, iter_5_0) then
			table.insert(var_5_0, iter_5_0)
		end
	end

	if #var_5_0 == 0 then
		return
	end

	return var_5_0[math.random(1, #var_5_0)]
end

function CarRacingGameItemMgr:MakeItem(arg_6_1, arg_6_2, arg_6_3)
	if self.roads[arg_6_1].car:IsFinished() or #self.items[arg_6_1] >= CarRacingGameConst.CAR_CONFIG[arg_6_1].obstacle_num_max then
		return
	end

	if not self:CanSpawnAt(arg_6_1, arg_6_3) then
		return
	end

	local var_6_0 = CarRacingGameItem.New(arg_6_2, self._data, function(arg_7_0)
		self:RecycleItem(arg_7_0)
	end)

	var_6_0:SetParent(self.roads[arg_6_1]:GetItemTF())
	var_6_0:SetPosition((CarRacingGameHelper.GetGridPosition(arg_6_3, CarRacingGameConst.ITEM_SIZE)))

	self._grids[arg_6_1].occupied[arg_6_3] = var_6_0
	self._itemRoads[var_6_0] = arg_6_1

	self._data:AddItemList(arg_6_1, var_6_0)

	return var_6_0
end

function CarRacingGameItemMgr:RecycleItem(arg_8_1)
	if not self._itemRoads[arg_8_1] then
		return
	end

	self._grids[self._itemRoads[arg_8_1]].occupied[CarRacingGameHelper.GetGridIndex(arg_8_1:GetDistance(), CarRacingGameConst.ITEM_SIZE)] = nil
	self._itemRoads[arg_8_1] = nil
	self._hitTimes[arg_8_1] = nil

	self._data:AddClearItemCnt()
	self._data:RemoveItem(self._itemRoads[arg_8_1], arg_8_1)
	self:ScheduleReload(self._itemRoads[arg_8_1], arg_8_1:getConfig("obstacle_reload"))
	arg_8_1:Dispose()
end

function CarRacingGameItemMgr:CheckCollision(arg_9_1)
	local var_9_0 = self._data:GetCollisionItem(self.roads[arg_9_1].car)

	if not var_9_0 then
		return
	end

	var_9_0:SetState(CarRacingGameItem.State.hit)

	self._hitTimes[var_9_0] = math.max(var_9_0:GetStopTime(), 0)

	self._event(CarRacingGameItemMgr.HIT_ITEM, {
		car = self.roads[arg_9_1].car,
		item = var_9_0
	})

	if self._hitTimes[var_9_0] == 0 then
		self:RecycleItem(var_9_0)
	end
end

function CarRacingGameItemMgr:TryReloadItem(arg_10_1)
	if CarRacingGameConst.CAR_CONFIG[arg_10_1].obstacle_num_max <= #self.items[arg_10_1] or self._reloadTimes[arg_10_1] > 0 then
		return
	end

	local var_10_0 = self:GetEmptyGrid(arg_10_1)

	if not var_10_0 then
		return
	end

	if self:MakeItem(arg_10_1, self._nextKinds[arg_10_1], var_10_0) then
		self:ScheduleReload(arg_10_1)
	end
end

function CarRacingGameItemMgr:Step(arg_11_1)
	if arg_11_1 <= 0 then
		return
	end

	for iter_11_0, iter_11_1 in ipairs(self.roads) do
		local var_11_0 = iter_11_1.car:IsFinished()

		if not var_11_0 then
			self._reloadTimes[iter_11_0] = math.max(self._reloadTimes[iter_11_0] - arg_11_1, 0)
		end

		local var_11_1 = self.items[iter_11_0]

		for iter_11_2 = #self.items[iter_11_0], 1, -1 do
			if var_11_0 then
				self:RecycleItem(var_11_1[iter_11_2])
			elseif self._hitTimes[var_11_1[iter_11_2]] then
				self._hitTimes[var_11_1[iter_11_2]] = self._hitTimes[var_11_1[iter_11_2]] - arg_11_1

				if self._hitTimes[var_11_1[iter_11_2]] <= 0 then
					self:RecycleItem(var_11_1[iter_11_2])
				end
			end
		end

		if not var_11_0 then
			self:CheckCollision(iter_11_0)
			self:TryReloadItem(iter_11_0)
		end
	end
end

function CarRacingGameItemMgr:Clear()
	for iter_12_0, iter_12_1 in ipairs(self.items) do
		for iter_12_2 = #iter_12_1, 1, -1 do
			self._data:RemoveItem(iter_12_0, iter_12_1[iter_12_2])
			iter_12_1[iter_12_2]:Dispose()
		end
	end

	self._grids = {}
	self._itemRoads = {}
	self._hitTimes = {}
	self._reloadTimes = {}
	self._nextKinds = {}
end

function CarRacingGameItemMgr:Dispose()
	if self._disposed then
		return
	end

	self:Clear()

	self._disposed = true
	self.roads = nil
	self.items = nil
	self._data = nil
	self._event = nil
end

return CarRacingGameItemMgr
