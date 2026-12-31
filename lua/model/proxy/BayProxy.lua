local BayProxy = class("BayProxy", import(".NetProxy"))

BayProxy.SHIP_ADDED = "ship added"
BayProxy.SHIP_REMOVED = "ship removed"
BayProxy.SHIP_UPDATED = "ship updated"
BayProxy.ACTIVITY_NPC_UPDATED = "BayProxy ACTIVITY_NPC_UPDATED"
BayProxy.SHIP_EQUIPMENT_ADDED = "ship equipment added"
BayProxy.SHIP_EQUIPMENT_REMOVED = "ship equipment removed"

function BayProxy:register()
	self:on(12001, function(arg_2_0)
		self.data = {}
		self.activityNPCShipIds = {}
		self.metaShipIDList = {}
		self.equipCountDic = {}
		self.equipSkinCountDic = {}

		for iter_2_0, iter_2_1 in ipairs(arg_2_0.shiplist) do
			local var_2_0 = Ship.New(iter_2_1)

			var_2_0:display("loaded")

			self.shipHighestLevel = math.max(self.shipHighestLevel, var_2_0.level)

			if var_2_0:getConfigTable() then
				self.data[var_2_0.id] = var_2_0

				if var_2_0:isActivityNpc() then
					table.insert(self.activityNPCShipIds, var_2_0.id)
				elseif var_2_0:isMetaShip() and not table.contains(self.metaShipIDList, var_2_0.id) then
					table.insert(self.metaShipIDList, var_2_0.id)
				end

				BayProxy.recordShipLevelVertify(var_2_0)
				self:UpdateShipEquipAndSkinCount(var_2_0, true)
			else
				warning("不存在的角色: " .. var_2_0.id)
			end
		end

		self:ClearChangeSkinAsmr()
		pg.ShipFlagMgr.GetInstance():UpdateFlagShips("isActivityNpc")
	end)
	self:on(12031, function(arg_3_0)
		self.energyRecoverTime = arg_3_0.energy_auto_increase_time + Ship.ENERGY_RECOVER_TIME

		self:addEnergyListener(self.energyRecoverTime - pg.TimeMgr.GetInstance():GetServerTime())
	end)
	self:on(12010, function(arg_4_0)
		for iter_4_0, iter_4_1 in ipairs(arg_4_0.ship_list) do
			local var_4_0 = Ship.New(iter_4_1)

			var_4_0:display("loaded")

			self.shipHighestLevel = math.max(self.shipHighestLevel, var_4_0.level)

			if var_4_0:getConfigTable() then
				self.data[var_4_0.id] = var_4_0

				if var_4_0:isActivityNpc() then
					table.insert(self.activityNPCShipIds, var_4_0.id)
				elseif var_4_0:isMetaShip() and not table.contains(self.metaShipIDList, var_4_0.id) then
					table.insert(self.metaShipIDList, var_4_0.id)
				end

				BayProxy.recordShipLevelVertify(var_4_0)
				self:UpdateShipEquipAndSkinCount(var_4_0, true)
			else
				warning("不存在的角色: " .. var_4_0.id)
			end
		end

		pg.ShipFlagMgr.GetInstance():UpdateFlagShips("isActivityNpc")
	end)
	self:on(12042, function(arg_5_0)
		local var_5_0 = getProxy(PlayerProxy):getInited()
		local var_5_1 = 0

		self.newShipList = {}

		for iter_5_0, iter_5_1 in ipairs(arg_5_0.ship_list) do
			local var_5_2 = Ship.New(iter_5_1)

			if var_5_2:getConfigTable() and var_5_2.id > 0 then
				self:addShip(var_5_2, false)

				if var_5_0 then
					var_5_1 = var_5_1 + 1
				end

				self.newShipList[#self.newShipList + 1] = var_5_2
			else
				warning("不存在的角色: " .. var_5_2.id)
			end
		end

		if var_5_1 > 0 then
			self:countShip(var_5_1)
		end

		self.metaTransItemMap = {}
	end)

	local var_1_0 = getProxy(PlayerProxy)

	self:on(12019, function(arg_6_0)
		local var_6_0 = self:getShipById(var_1_0:getData().character)

		var_6_0:setLikability(arg_6_0.intimacy)
		self:updateShip(var_6_0)
	end)

	self.shipHighestLevel = 0
end

function BayProxy:recoverAllShipEnergy()
	local var_7_0 = pg.energy_template[4].upper_bound
	local var_7_1 = {}
	local var_7_2 = getProxy(ActivityProxy):getActivitiesByType(ActivityConst.ACTIVITY_TYPE_HOTSPRING)

	table.insertto(var_7_2, getProxy(ActivityProxy):getActivitiesByType(ActivityConst.ACTIVITY_TYPE_HOTSPRING_2))
	table.Foreach(var_7_2, function(arg_8_0, arg_8_1)
		if arg_8_1 and not arg_8_1:isEnd() then
			local var_8_0 = arg_8_1:GetEnergyRecoverAddition()

			_.each(arg_8_1:getData1List(), function(arg_9_0)
				var_7_1[arg_9_0] = (var_7_1[arg_9_0] or 0) + var_8_0
			end)
		end
	end)

	local var_7_3 = getProxy(DormProxy):getRawData()

	for iter_7_0, iter_7_1 in pairs(self.data) do
		local var_7_4 = iter_7_1:getRecoverEnergyPoint()
		local var_7_5 = 0
		local var_7_6 = pg.energy_template[3].upper_bound - 1
		local var_7_7, var_7_8 = var_7_3:InBackYard(iter_7_1.id)

		if var_7_7 then
			if var_7_8 == DormShip.FLOOR_1 then
				var_7_5 = var_7_5 + Ship.BACKYARD_1F_ENERGY_ADDITION
			elseif var_7_8 == DormShip.FLOOR_2 then
				var_7_5 = var_7_5 + Ship.BACKYARD_2F_ENERGY_ADDITION
			end

			for iter_7_2, iter_7_3 in ipairs(BuffHelper.GetBackYardEnergyBuffs()) do
				var_7_5 = var_7_5 + tonumber(iter_7_3:getConfig("benefit_effect"))
			end

			var_7_6 = var_7_0
		end

		if var_7_1[iter_7_1.id] then
			var_7_5 = var_7_5 + var_7_1[iter_7_1.id]
			var_7_6 = var_7_0
		end

		iter_7_1:setEnergy((math.min(iter_7_1:getEnergy() + math.max(math.min(var_7_4, var_7_6 - iter_7_1:getEnergy()), 0) + var_7_5, var_7_0)))
		self:updateShip(iter_7_1)
	end
end

function BayProxy:addEnergyListener(arg_10_1)
	if arg_10_1 <= 0 then
		self:recoverAllShipEnergy()
		self:addEnergyListener(Ship.ENERGY_RECOVER_TIME)

		return
	end

	if self.energyTimer then
		self.energyTimer:Stop()

		self.energyTimer = nil
	end

	self.energyTimer = Timer.New(function()
		self:recoverAllShipEnergy()
		self:addEnergyListener(Ship.ENERGY_RECOVER_TIME)
	end, arg_10_1, 1)

	self.energyTimer:Start()
end

function BayProxy:remove()
	if self.energyTimer then
		self.energyTimer:Stop()

		self.energyTimer = nil
	end
end

function BayProxy:recordShipLevelVertify()
	if self then
		ys.BattleShipLevelVertify[self.id] = BayProxy.generateLevelVertify(self.level)
	end
end

function BayProxy:checkShiplevelVertify()
	if BayProxy.generateLevelVertify(self.level) == ys.BattleShipLevelVertify[self.id] then
		return true
	else
		return false
	end
end

function BayProxy:generateLevelVertify()
	return (self + 1114) * 824
end

function BayProxy:addShip(arg_16_1, arg_16_2)
	assert(isa(arg_16_1, Ship), "should be an instance of Ship")
	assert(self.data[arg_16_1.id] == nil, "ship already exist, use updateShip() instead")

	self.data[arg_16_1.id] = arg_16_1

	BayProxy.recordShipLevelVertify(arg_16_1)
	self:UpdateShipEquipAndSkinCount(arg_16_1, true)

	arg_16_2 = defaultValue(arg_16_2, true)

	if arg_16_2 then
		self:countShip()
	end

	self.shipHighestLevel = math.max(self.shipHighestLevel, arg_16_1.level)

	if arg_16_1:isActivityNpc() then
		table.insert(self.activityNPCShipIds, arg_16_1.id)
		pg.ShipFlagMgr.GetInstance():UpdateFlagShips("isActivityNpc")
	else
		if arg_16_1:isMetaShip() and not table.contains(self.metaShipIDList, arg_16_1.id) then
			table.insert(self.metaShipIDList, arg_16_1.id)
			getProxy(MetaCharacterProxy):requestMetaTacticsInfo({
				arg_16_1.id
			})
		end

		local var_16_0 = getProxy(CollectionProxy)

		if var_16_0 then
			var_16_0:flushCollection(arg_16_1)
		end
	end

	if getProxy(PlayerProxy):getInited() then
		self:sendNotification(BayProxy.SHIP_ADDED, arg_16_1:clone())

		if arg_16_1:isActivityNpc() then
			self:NotifyActivityNpcUpdated(arg_16_1.activityNpc)
		end
	end
end

function BayProxy:countShip(arg_17_1)
	local var_17_0 = getProxy(PlayerProxy)
	local var_17_1 = var_17_0:getData()

	var_17_1:increaseShipCount(arg_17_1)
	var_17_0:updatePlayer(var_17_1)
end

function BayProxy:getNewShip(arg_18_1)
	if arg_18_1 then
		self.newShipList = nil
	end

	return self.newShipList or {}
end

function BayProxy:getMetaTransItemMap(arg_19_1)
	local var_19_0

	if self.metaTransItemMap and self.metaTransItemMap[arg_19_1] and #self.metaTransItemMap[arg_19_1] > 0 then
		var_19_0 = self.metaTransItemMap[arg_19_1][1]

		table.remove(self.metaTransItemMap[arg_19_1], 1)
	end

	return var_19_0
end

function BayProxy:addMetaTransItemMap(arg_20_1, arg_20_2)
	self.metaTransItemMap = self.metaTransItemMap or {}
	self.metaTransItemMap[arg_20_1] = self.metaTransItemMap[arg_20_1] or {}

	table.insert(self.metaTransItemMap[arg_20_1], arg_20_2)
end

function BayProxy:getShipsByFleet(arg_21_1)
	assert(isa(arg_21_1, Fleet), "should be an instance of Fleet")

	local var_21_0 = {}

	for iter_21_0, iter_21_1 in ipairs(arg_21_1:getShipIds()) do
		table.insert(var_21_0, self.data[iter_21_1])
	end

	return var_21_0
end

function BayProxy:getSortShipsByFleet(arg_22_1)
	assert(isa(arg_22_1, Fleet), "should be an instance of Fleet")

	local var_22_0 = {}

	for iter_22_0, iter_22_1 in ipairs(arg_22_1.mainShips) do
		table.insert(var_22_0, self.data[iter_22_1])
	end

	for iter_22_2, iter_22_3 in ipairs(arg_22_1.vanguardShips) do
		table.insert(var_22_0, self.data[iter_22_3])
	end

	for iter_22_4, iter_22_5 in ipairs(arg_22_1.subShips) do
		table.insert(var_22_0, self.data[iter_22_5])
	end

	return var_22_0
end

function BayProxy:getShipByTeam(arg_23_1, arg_23_2)
	assert(isa(arg_23_1, Fleet), "should be an instance of Fleet")

	local var_23_0 = {}

	if arg_23_2 == TeamType.Vanguard then
		for iter_23_0, iter_23_1 in ipairs(arg_23_1.vanguardShips) do
			table.insert(var_23_0, self.data[iter_23_1])
		end
	elseif arg_23_2 == TeamType.Main then
		for iter_23_2, iter_23_3 in ipairs(arg_23_1.mainShips) do
			table.insert(var_23_0, self.data[iter_23_3])
		end
	elseif arg_23_2 == TeamType.Submarine then
		for iter_23_4, iter_23_5 in ipairs(arg_23_1.subShips) do
			table.insert(var_23_0, self.data[iter_23_5])
		end
	end

	return Clone(var_23_0)
end

function BayProxy:getShipsByTypes(arg_24_1)
	local var_24_0 = {}

	for iter_24_0, iter_24_1 in pairs(self.data) do
		if table.contains(arg_24_1, iter_24_1:getShipType()) then
			table.insert(var_24_0, iter_24_1)
		end
	end

	return var_24_0
end

function BayProxy:getShipsByStatus(arg_25_1)
	local var_25_0 = {}

	for iter_25_0, iter_25_1 in pairs(self.data) do
		if iter_25_1.status == arg_25_1 then
			table.insert(var_25_0, iter_25_1)
		end
	end

	return var_25_0
end

function BayProxy:getShipsByTeamType(arg_26_1)
	local var_26_0 = {}

	for iter_26_0, iter_26_1 in pairs(self.data) do
		if iter_26_1:getTeamType() == arg_26_1 then
			table.insert(var_26_0, iter_26_1)
		end
	end

	return var_26_0
end

function BayProxy:getConfigShipCount(arg_27_1)
	local var_27_0 = 0

	for iter_27_0, iter_27_1 in pairs(self.data) do
		if iter_27_1.configId == arg_27_1 then
			var_27_0 = var_27_0 + 1
		end
	end

	return var_27_0
end

function BayProxy:getConfigShips(arg_28_1)
	local var_28_0 = {}

	for iter_28_0, iter_28_1 in pairs(self.data) do
		if iter_28_1.configId == arg_28_1 then
			table.insert(var_28_0, iter_28_1)
		end
	end

	return var_28_0
end

function BayProxy:getShips()
	local var_29_0 = {}

	for iter_29_0, iter_29_1 in pairs(self.data) do
		table.insert(var_29_0, iter_29_1)
	end

	return var_29_0
end

function BayProxy:getShipList(arg_30_1)
	return underscore.map(arg_30_1, function(arg_31_0)
		return self.data[arg_31_0] or false
	end)
end

function BayProxy:getRawShipCount()
	local var_32_0 = 0

	for iter_32_0, iter_32_1 in pairs(self.data) do
		var_32_0 = var_32_0 + 1
	end

	return var_32_0
end

function BayProxy:getShipCount()
	local var_33_0 = {}

	for iter_33_0, iter_33_1 in ipairs(getGameset("unoccupied_ship_nationality")[2]) do
		var_33_0[iter_33_1] = true
	end

	local var_33_1 = 0
	local var_33_2 = 0

	for iter_33_2, iter_33_3 in pairs(self.data) do
		if var_33_0[iter_33_3:getNation()] then
			var_33_2 = var_33_2 + 1
		else
			var_33_1 = var_33_1 + 1
		end
	end

	return var_33_1, var_33_2
end

function BayProxy:getShipById(arg_34_1)
	if self.data[arg_34_1] ~= nil then
		return self.data[arg_34_1]:clone()
	end
end

function BayProxy:RawGetShipById(arg_35_1)
	return self.data[arg_35_1]
end

function BayProxy:NotifyActivityNpcUpdated(arg_36_1)
	self:sendNotification(BayProxy.ACTIVITY_NPC_UPDATED, arg_36_1)
	getProxy(ShopsProxy):RefreshNpcActivityShops(arg_36_1)
end

function BayProxy:getActivityNPCShipByActId(arg_37_1)
	for iter_37_0, iter_37_1 in ipairs(self.activityNPCShipIds) do
		if self.data[iter_37_1].activityNpc == arg_37_1 then
			return iter_37_1
		end
	end
end

function BayProxy:getMetaShipByGroupId(arg_38_1)
	for iter_38_0, iter_38_1 in pairs(self.data) do
		if iter_38_1:isMetaShip() and iter_38_1.metaCharacter.id == arg_38_1 then
			return iter_38_1
		end
	end
end

function BayProxy:getMetaShipIDList()
	return self.metaShipIDList
end

function BayProxy:updateShip(arg_40_1)
	if arg_40_1.isNpc then
		return
	end

	assert(isa(arg_40_1, Ship), "should be an instance of Ship")
	assert(self.data[arg_40_1.id] ~= nil, "ship should exist")

	if arg_40_1.level > self.shipHighestLevel then
		self.shipHighestLevel = arg_40_1.level

		pg.TrackerMgr.GetInstance():Tracking(TRACKING_SHIP_HIGHEST_LEVEL, self.shipHighestLevel)
	end

	local var_40_0 = self.data[arg_40_1.id]

	self:UpdateShipEquipAndSkinCount(self.data[arg_40_1.id], false)

	self.data[arg_40_1.id] = arg_40_1

	BayProxy.recordShipLevelVertify(arg_40_1)
	self:UpdateShipEquipAndSkinCount(arg_40_1, true)

	if var_40_0:isActivityNpc() and not arg_40_1:isActivityNpc() then
		table.removebyvalue(self.activityNPCShipIds, arg_40_1.id)
		pg.ShipFlagMgr.GetInstance():UpdateFlagShips("isActivityNpc")
	end

	if var_40_0.level < arg_40_1.level then
		pg.TrackerMgr.GetInstance():Tracking(TRACKING_SHIP_LEVEL_UP, arg_40_1.level - var_40_0.level)
	end

	if var_40_0:getStar() < arg_40_1:getStar() or var_40_0.intimacy < arg_40_1.intimacy or var_40_0.level < arg_40_1.level or not var_40_0.propose and arg_40_1.propose then
		local var_40_1 = getProxy(CollectionProxy)

		if var_40_1 and not arg_40_1:isActivityNpc() then
			var_40_1:flushCollection(arg_40_1)
		end
	end

	self:sendNotification(BayProxy.SHIP_UPDATED, arg_40_1:clone())

	if var_40_0.activityNpc ~= arg_40_1.activityNpc then
		if var_40_0:isActivityNpc() then
			self:NotifyActivityNpcUpdated(var_40_0.activityNpc)
		end

		if arg_40_1:isActivityNpc() then
			self:NotifyActivityNpcUpdated(arg_40_1.activityNpc)
		end
	end
end

function BayProxy:removeShip(arg_41_1)
	assert(isa(arg_41_1, Ship), "should be an instance of Ship")
	self:removeShipById(arg_41_1.id)
end

function BayProxy:getEquipment2ByflagShip()
	local var_42_0 = self:getShipById(getProxy(PlayerProxy):getData().character)

	assert(var_42_0, "ship is nil")

	return var_42_0:getEquip(2)
end

function BayProxy:removeShipById(arg_43_1)
	local var_43_0 = self.data[arg_43_1]

	assert(self.data[arg_43_1] ~= nil, "ship should exist")

	if var_43_0:isActivityNpc() then
		table.removebyvalue(self.activityNPCShipIds, var_43_0.id)
		pg.ShipFlagMgr.GetInstance():UpdateFlagShips("isActivityNpc")
	end

	self.data[var_43_0.id] = nil

	var_43_0:display("removed")
	self:UpdateShipEquipAndSkinCount(var_43_0, false)
	self:sendNotification(BayProxy.SHIP_REMOVED, var_43_0)

	if var_43_0:isActivityNpc() then
		self:NotifyActivityNpcUpdated(var_43_0.activityNpc)
	end
end

function BayProxy:findShipByGroup(arg_44_1)
	for iter_44_0, iter_44_1 in pairs(self.data) do
		if iter_44_1.groupId == arg_44_1 then
			return iter_44_1
		end
	end

	return nil
end

function BayProxy:findShipsByGroup(arg_45_1)
	local var_45_0 = {}

	for iter_45_0, iter_45_1 in pairs(self.data) do
		if iter_45_1.groupId == arg_45_1 then
			table.insert(var_45_0, iter_45_1)
		end
	end

	return var_45_0
end

function BayProxy:ExistGroupShip(arg_46_1)
	for iter_46_0, iter_46_1 in pairs(self.data) do
		if iter_46_1.groupId == arg_46_1 then
			return true
		end
	end

	return false
end

function BayProxy:_ExistGroupShip(arg_47_1, arg_47_2, arg_47_3)
	local function var_47_0(arg_48_0)
		if arg_47_2 then
			return arg_48_0:isRemoulded()
		else
			return true
		end
	end

	local function var_47_1(arg_49_0)
		if arg_47_3 then
			return arg_49_0.propose
		else
			return true
		end
	end

	for iter_47_0, iter_47_1 in pairs(self.data) do
		if iter_47_1.groupId == arg_47_1 and var_47_0(iter_47_1) and var_47_1(iter_47_1) then
			return true
		end
	end

	return false
end

function BayProxy:getSameGroupShipCount(arg_50_1)
	local var_50_0 = 0

	for iter_50_0, iter_50_1 in pairs(self.data) do
		if iter_50_1.groupId == arg_50_1 then
			var_50_0 = var_50_0 + 1
		end
	end

	return var_50_0
end

function BayProxy:getUpgradeShips(arg_51_1)
	local var_51_0 = arg_51_1:getConfig("rarity")
	local var_51_1 = {}

	for iter_51_0, iter_51_1 in pairs(self.data) do
		if iter_51_1.groupId == arg_51_1.groupId or iter_51_1:isTestShip() and iter_51_1:canUseTestShip(var_51_0) then
			table.insert(var_51_1, iter_51_1)
		end
	end

	return var_51_1
end

function BayProxy:getBayPower()
	local var_52_0 = {}
	local var_52_1 = 0

	for iter_52_0, iter_52_1 in pairs(self.data) do
		local var_52_2 = iter_52_1:getShipCombatPower()

		if ShipGroup.GetGroupConfig(iter_52_1:getGroupId()).handbook_type ~= 1 and (not var_52_0[iter_52_1.configId] or var_52_2 > var_52_0[iter_52_1.configId]) then
			var_52_1 = var_52_1 - defaultValue(var_52_0[iter_52_1.configId], 0)
			var_52_0[iter_52_1.configId] = var_52_2
			var_52_1 = var_52_1 + var_52_2
		end
	end

	return var_52_1
end

function BayProxy:GetBayPowerRootedAsyn(arg_53_1)
	local var_53_0

	var_53_0 = coroutine.wrap(function()
		local var_54_0 = {}
		local var_54_1 = 0
		local var_54_2 = 0

		for iter_54_0, iter_54_1 in pairs(self.data) do
			local var_54_3 = iter_54_1:getShipCombatPower()

			if ShipGroup.GetGroupConfig(iter_54_1:getGroupId()).handbook_type ~= 1 and (not var_54_0[iter_54_1.configId] or var_54_3 > var_54_0[iter_54_1.configId]) then
				var_54_1 = var_54_1 - defaultValue(var_54_0[iter_54_1.configId], 0)
				var_54_0[iter_54_1.configId] = var_54_3
				var_54_1 = var_54_1 + var_54_3
			end

			var_54_2 = var_54_2 + 1

			if var_54_2 == 1 or var_54_2 % 50 == 0 then
				onNextTick(var_53_0)
				coroutine.yield()
			end
		end

		arg_53_1(var_54_1^0.667)
	end)

	;(nil)()
end

function BayProxy:getBayPowerRooted()
	return self:getBayPower()^0.667
end

function BayProxy:getEquipsInShips(arg_56_1)
	local var_56_0 = {}

	for iter_56_0, iter_56_1 in pairs(self.data) do
		for iter_56_2, iter_56_3 in pairs(iter_56_1.equipments) do
			if iter_56_3 and (not arg_56_1 or arg_56_1(iter_56_3, iter_56_1.id)) then
				table.insert(var_56_0, setmetatable({
					shipId = iter_56_1.id,
					shipPos = iter_56_2
				}, {
					__index = iter_56_3
				}))
			end
		end
	end

	return var_56_0
end

function BayProxy:UpdateShipEquipAndSkinCount(arg_57_1, arg_57_2)
	if not arg_57_1 then
		return
	end

	local var_57_0 = arg_57_2 and 1 or -1

	for iter_57_0, iter_57_1 in pairs(arg_57_1.equipments) do
		if iter_57_1 then
			self.equipCountDic[iter_57_1.id] = defaultValue(self.equipCountDic[iter_57_1.id], 0) + var_57_0

			assert(self.equipCountDic[iter_57_1.id] >= 0)
		end
	end

	for iter_57_2, iter_57_3 in pairs(arg_57_1.equipmentSkins) do
		if iter_57_3 > 0 then
			self.equipSkinCountDic[iter_57_3] = defaultValue(self.equipSkinCountDic[iter_57_3], 0) + var_57_0

			assert(self.equipSkinCountDic[iter_57_3] >= 0)
		end
	end
end

function BayProxy:GetEquipCountInShips(arg_58_1)
	return self.equipCountDic[arg_58_1] or 0
end

function BayProxy:GetEquipSkinCountInShips(arg_59_1)
	return self.equipSkinCountDic[arg_59_1] or 0
end

function BayProxy:GetEquipsInShipsRaw()
	local function var_60_0(arg_61_0, arg_61_1, arg_61_2)
		local var_61_0 = CreateShell(arg_61_0)

		var_61_0.shipId = arg_61_1
		var_61_0.shipPos = arg_61_2

		return var_61_0
	end

	local var_60_1 = {}

	for iter_60_0, iter_60_1 in pairs(self.data) do
		for iter_60_2, iter_60_3 in pairs(iter_60_1.equipments) do
			if iter_60_3 then
				table.insert(var_60_1, var_60_0(iter_60_3, iter_60_1.id, iter_60_2))
			end
		end
	end

	return var_60_1
end

function BayProxy:getEquipmentSkinInShips(arg_62_1, arg_62_2)
	local function var_62_0(arg_63_0)
		return (arg_63_0 and arg_63_0 > 0 or nil) and _.any(pg.equip_skin_template[arg_63_0].equip_type, function(arg_64_0)
			return not arg_62_2 or table.contains(arg_62_2, arg_64_0)
		end)
	end

	local var_62_1 = {}

	for iter_62_0, iter_62_1 in pairs(self.data) do
		if not arg_62_1 or arg_62_1.id ~= iter_62_1.id then
			for iter_62_2, iter_62_3 in pairs(iter_62_1:getEquipSkins()) do
				if iter_62_3 and var_62_0(iter_62_3) then
					table.insert(var_62_1, {
						id = iter_62_3,
						shipId = iter_62_1.id,
						shipPos = iter_62_2
					})
				end
			end
		end
	end

	return var_62_1
end

function BayProxy:GetSpWeaponsInShips(arg_65_1)
	local var_65_0 = {}

	for iter_65_0, iter_65_1 in pairs(self.data) do
		if not arg_65_1 or arg_65_1.id ~= iter_65_1.id then
			local var_65_1 = iter_65_1:GetSpWeapon()

			if var_65_1 and (not arg_65_1 or not arg_65_1:IsSpWeaponForbidden(var_65_1)) then
				table.insert(var_65_0, var_65_1)
			end
		end
	end

	return var_65_0
end

function BayProxy:getProposeGroupList()
	local var_66_0 = {}

	for iter_66_0, iter_66_1 in pairs(self.data) do
		if iter_66_1:ShowPropose() then
			var_66_0[iter_66_1.groupId] = true
		end
	end

	return var_66_0
end

function BayProxy:GetRecommendShip(arg_67_1, arg_67_2, arg_67_3)
	assert(arg_67_3)

	local var_67_0 = self:getShipsByTypes(arg_67_1)
	local var_67_1 = {}

	for iter_67_0, iter_67_1 in ipairs(var_67_0) do
		var_67_1[iter_67_1] = iter_67_1:getShipCombatPower()
	end

	table.sort(var_67_0, function(arg_68_0, arg_68_1)
		return var_67_1[arg_68_0] < var_67_1[arg_68_1]
	end)

	if SettingsConst.GetConfigSettingsActivate(SettingsConst.FilterLowEnegyShipInFleet) then
		var_67_0 = underscore.filter(var_67_0, function(arg_69_0)
			return not arg_69_0:isLowEnergy()
		end)
	end

	local var_67_2 = {}

	for iter_67_2, iter_67_3 in ipairs(arg_67_2) do
		var_67_2[#var_67_2 + 1] = self.data[iter_67_3]:getGroupId()
	end

	local var_67_3

	while #var_67_0 > 0 do
		local var_67_4

		if not table.contains(arg_67_2, var_67_0[#var_67_0].id) and not table.contains(var_67_2, (var_67_0[#var_67_0]:getGroupId())) and arg_67_3(var_67_0[#var_67_0]) then
			var_67_3 = var_67_0[#var_67_0]

			break
		else
			var_67_4 = #var_67_0 - 1
		end
	end

	return var_67_3
end

function BayProxy:getActivityRecommendShips(arg_70_1, arg_70_2, arg_70_3, arg_70_4)
	local var_70_0 = self:getShipsByTypes(arg_70_1)
	local var_70_1 = {}

	for iter_70_0, iter_70_1 in ipairs(var_70_0) do
		var_70_1[iter_70_1] = iter_70_1:getShipCombatPower()
	end

	table.sort(var_70_0, CompareFuncs({
		function(arg_71_0)
			return var_70_1[arg_71_0]
		end
	}))

	local var_70_2 = {}

	for iter_70_2, iter_70_3 in ipairs(arg_70_2) do
		var_70_2[#var_70_2 + 1] = self.data[iter_70_3]:getGroupId()
	end

	local var_70_3 = {}

	while #var_70_0 > 0 and arg_70_3 > 0 do
		local var_70_4 = var_70_0[#var_70_0]:getGroupId()

		if not table.contains(arg_70_2, var_70_0[#var_70_0].id) and not table.contains(var_70_2, var_70_4) and ShipStatus.ShipStatusCheck("inActivity", var_70_0[#var_70_0], nil, {
			inActivity = arg_70_4
		}) then
			table.insert(var_70_3, var_70_0[#var_70_0])
			table.insert(var_70_2, var_70_4)

			arg_70_3 = arg_70_3 - 1
		end
	end

	return var_70_3
end

function BayProxy:getDelegationRecommendShips(arg_72_1)
	local var_72_0 = math.max(arg_72_1.template.ship_lv, 2)
	local var_72_1 = Clone(arg_72_1.shipIds)
	local var_72_2 = self:getShipsByTypes(arg_72_1.template.ship_type)

	table.sort(var_72_2, function(arg_73_0, arg_73_1)
		if arg_73_0.maxLevel == arg_73_0.level ~= (arg_73_1.maxLevel == arg_73_1.level) then
			return arg_73_0.maxLevel == arg_73_0.level
		end

		return arg_73_0.level > arg_73_1.level
	end)

	local var_72_3 = {}
	local var_72_4 = false

	for iter_72_0, iter_72_1 in ipairs(var_72_1) do
		if var_72_0 <= self.data[iter_72_1].level then
			var_72_4 = true
		end

		var_72_3[#var_72_3 + 1] = self.data[iter_72_1]:getGroupId()
	end

	if var_72_4 then
		var_72_0 = 2
	end

	local var_72_5 = {}
	local var_72_6 = #var_72_2

	while var_72_6 > 0 do
		if 6 - #arg_72_1.shipIds <= 0 then
			break
		end

		local var_72_7 = var_72_2[var_72_6]
		local var_72_8 = var_72_2[var_72_6]:getGroupId()
		local var_72_9

		if var_72_0 <= var_72_2[var_72_6].level and var_72_7.lockState ~= Ship.LOCK_STATE_UNLOCK and not table.contains(var_72_1, var_72_2[var_72_6].id) and not table.contains(var_72_3, var_72_8) and not table.contains(var_72_5, var_72_2[var_72_6].id) and not var_72_7:getFlag("inElite") and not var_72_7:getFlag("inActivity") and ShipStatus.ShipStatusCheck("inEvent", var_72_7) then
			table.insert(var_72_3, var_72_8)
			table.insert(var_72_5, var_72_2[var_72_6].id)

			var_72_9 = 6 - #arg_72_1.shipIds - 1

			if var_72_4 == false then
				var_72_4 = true
				var_72_0 = 2
				var_72_6 = #var_72_2
			end
		else
			var_72_6 = var_72_6 - 1
		end
	end

	return var_72_5
end

function BayProxy:getDelegationRecommendShipsLV1(arg_74_1)
	local var_74_0 = Clone(arg_74_1.shipIds)
	local var_74_1 = _.select(self:getShipsByTypes(arg_74_1.template.ship_type), function(arg_75_0)
		return arg_75_0.level == 1
	end)

	table.sort(var_74_1, CompareFuncs({
		function(arg_76_0)
			return arg_76_0.lockState == arg_76_0.LOCK_STATE_UNLOCK and 0 or 1
		end
	}))

	local var_74_2 = {}

	for iter_74_0, iter_74_1 in ipairs(var_74_0) do
		var_74_2[#var_74_2 + 1] = self.data[iter_74_1]:getGroupId()
	end

	local var_74_3 = {}

	while #var_74_1 > 0 do
		if 6 - #arg_74_1.shipIds <= 0 then
			break
		end

		local var_74_4 = var_74_1[#var_74_1]
		local var_74_5 = var_74_1[#var_74_1]:getGroupId()
		local var_74_6, var_74_7

		if not table.contains(var_74_0, var_74_1[#var_74_1].id) and not table.contains(var_74_2, var_74_5) and not table.contains(var_74_3, var_74_1[#var_74_1].id) and not var_74_4:getFlag("inElite") and not var_74_4:getFlag("inActivity") and ShipStatus.ShipStatusCheck("inEvent", var_74_4) then
			table.insert(var_74_2, var_74_5)
			table.insert(var_74_3, var_74_1[#var_74_1].id)

			var_74_6 = 6 - #arg_74_1.shipIds - 1
		else
			var_74_7 = #var_74_1 - 1
		end
	end

	return var_74_3
end

function BayProxy:getWorldRecommendShip(arg_77_1, arg_77_2)
	local var_77_0 = self:getShipsByTeamType(arg_77_1)
	local var_77_1 = {}

	for iter_77_0, iter_77_1 in ipairs(var_77_0) do
		var_77_1[iter_77_1] = iter_77_1:getShipCombatPower()
	end

	table.sort(var_77_0, function(arg_78_0, arg_78_1)
		return var_77_1[arg_78_0] < var_77_1[arg_78_1]
	end)

	local var_77_2 = {}

	for iter_77_2, iter_77_3 in ipairs(arg_77_2) do
		var_77_2[#var_77_2 + 1] = self.data[iter_77_3]:getGroupId()
	end

	local var_77_3

	while #var_77_0 > 0 do
		local var_77_4

		if not table.contains(arg_77_2, var_77_0[#var_77_0].id) and not table.contains(var_77_2, (var_77_0[#var_77_0]:getGroupId())) and ShipStatus.ShipStatusCheck("inWorld", var_77_0[#var_77_0]) then
			var_77_3 = var_77_0[#var_77_0]

			break
		else
			var_77_4 = #var_77_0 - 1
		end
	end

	return var_77_3
end

function BayProxy:getModRecommendShip(arg_79_1, arg_79_2)
	local var_79_0 = underscore.map(arg_79_2, function(arg_80_0)
		return self.data[arg_80_0]
	end)
	local var_79_1 = Clone(arg_79_1)

	for iter_79_0, iter_79_1 in pairs(ShipModLayer.getModExpAdditions(var_79_1, var_79_0)) do
		var_79_1:addModAttrExp(iter_79_0, iter_79_1)
	end

	local var_79_2 = var_79_1:getNeedModExp()
	local var_79_3 = 0

	for iter_79_2, iter_79_3 in pairs(var_79_2) do
		var_79_3 = var_79_3 + iter_79_3
	end

	local var_79_4 = {}

	for iter_79_4, iter_79_5 in pairs(self.data) do
		if iter_79_5:isSameKind(arg_79_1) then
			var_79_4.sameKind = var_79_4.sameKind or {}

			table.insert(var_79_4.sameKind, iter_79_5)
		else
			local var_79_5 = iter_79_5:getShipType()

			var_79_4[var_79_5] = var_79_4[var_79_5] or {}

			table.insert(var_79_4[var_79_5], iter_79_5)
		end
	end

	for iter_79_6, iter_79_7 in ipairs(table.mergeArray({
		"sameKind"
	}, pg.ship_data_by_type[arg_79_1:getConfig("type")].strengthen_choose_type)) do
		if #var_79_0 == 12 or var_79_3 == 0 then
			break
		end

		local var_79_6 = var_79_4[iter_79_7] or {}
		local var_79_7 = {}

		for iter_79_8, iter_79_9 in ipairs(pg.ShipFlagMgr.GetInstance():FilterShips(ShipStatus.FILTER_SHIPS_FLAGS_2, underscore.map(var_79_6, function(arg_81_0)
			return arg_81_0.id
		end))) do
			var_79_7[iter_79_9] = true
		end

		for iter_79_10, iter_79_11 in ipairs((underscore.filter(var_79_6, function(arg_82_0)
			return arg_82_0.level == 1 and arg_82_0:getRarity() <= ShipRarity.Gray and arg_82_0:GetLockState() ~= Ship.LOCK_STATE_LOCK and not table.contains(arg_79_2, arg_82_0.id) and arg_79_1.id ~= arg_82_0.id and not var_79_7[arg_82_0.id]
		end))) do
			local var_79_8

			if #var_79_0 == 12 or var_79_3 == 0 then
				do break end

				var_79_8 = false
			end

			for iter_79_12, iter_79_13 in pairs((ShipModLayer.getModExpAdditions(var_79_1, {
				iter_79_11
			}))) do
				if iter_79_13 > 0 and var_79_2[iter_79_12] > 0 then
					var_79_8 = true
					var_79_3 = var_79_3 - math.min(var_79_2[iter_79_12], iter_79_13)
					var_79_2[iter_79_12] = math.max(var_79_2[iter_79_12] - iter_79_13, 0)
				end
			end

			if var_79_8 then
				table.insert(var_79_0, iter_79_11)
			end
		end
	end

	return underscore.map(var_79_0, function(arg_83_0)
		return arg_83_0.id
	end)
end

function BayProxy:getUpgradeRecommendShip(arg_84_1, arg_84_2, arg_84_3)
	local var_84_0 = pg.ShipFlagMgr.GetInstance():FilterShips(ShipStatus.FILTER_SHIPS_FLAGS_4, underscore.keys(self.data))

	local function var_84_1(arg_85_0)
		return arg_85_0.level == 1 and arg_85_0:GetLockState() ~= Ship.LOCK_STATE_LOCK and not table.contains(arg_84_2, arg_85_0.id) and arg_84_1.id ~= arg_85_0.id and not table.contains(var_84_0, arg_85_0.id)
	end

	local var_84_2 = {}

	for iter_84_0, iter_84_1 in ipairs((self:getUpgradeShips(arg_84_1))) do
		if var_84_1(iter_84_1) then
			table.insert(var_84_2, iter_84_1)
		end
	end

	table.sort(var_84_2, CompareFuncs({
		function(arg_86_0)
			return arg_86_0:isSameKind(arg_84_1) and 0 or 1
		end
	}))

	local var_84_3 = {}

	for iter_84_2, iter_84_3 in pairs(arg_84_2) do
		table.insert(var_84_3, self.data[iter_84_3])
	end

	for iter_84_4, iter_84_5 in ipairs(var_84_2) do
		if #var_84_3 == arg_84_3 then
			break
		end

		table.insert(var_84_3, iter_84_5)
	end

	return underscore.map(var_84_3, function(arg_87_0)
		return arg_87_0.id
	end)
end

function BayProxy:getGroupPropose(arg_88_1)
	if self.data then
		for iter_88_0, iter_88_1 in ipairs(self.data) do
			if pg.ship_data_template[iter_88_1.configId].group_type == arg_88_1 and iter_88_1.propose then
				return true
			end
		end
	end

	return false
end

function BayProxy:updateRandomFlagShips(arg_89_1)
	for iter_89_0, iter_89_1 in ipairs(arg_89_1) do
		self.data[iter_89_1.ship_id]:updateRandomFlag(iter_89_1.flag, iter_89_1.shadow)
	end
end

function BayProxy:getRandomFlagShipPhantomMarks()
	local var_90_0 = {}

	for iter_90_0, iter_90_1 in pairs(self.data) do
		table.insertto(var_90_0, iter_90_1:getRandomFlagShipPhantomMarks())
	end

	return var_90_0
end

function BayProxy:getAllShipPhantomMarks()
	local var_91_0 = {}

	for iter_91_0, iter_91_1 in pairs(self.data) do
		table.insertto(var_91_0, iter_91_1:getAllShipPhantomMarks())
	end

	return var_91_0
end

function BayProxy:GetShipPhantom(arg_92_1)
	local var_92_0, var_92_1 = ShipPhantom.UnpackMark(arg_92_1)

	return self.data[var_92_0] and ShipPhantom.Create(self.data[var_92_0], var_92_1) or nil
end

function BayProxy:getShipPhantomList(arg_93_1)
	return underscore.map(arg_93_1, function(arg_94_0)
		return self:GetShipPhantom(arg_94_0)
	end)
end

function BayProxy:ClearChangeSkinAsmr()
	for iter_95_0, iter_95_1 in pairs(self.data) do
		iter_95_1:RevertAsmrSkin()
	end
end

function BayProxy:updateShipSkin(arg_96_1, arg_96_2, arg_96_3)
	assert(self.data[arg_96_1])
	self.data[arg_96_1]:updateSkinId(arg_96_3, arg_96_2)
	self:sendNotification(BayProxy.SHIP_UPDATED, self.data[arg_96_1]:clone())
end

function BayProxy:CanUseShareSkinPhantoms(arg_97_1)
	local var_97_0 = ShipSkin.New({
		id = arg_97_1
	})
	local var_97_1 = var_97_0:IsTransSkin()
	local var_97_2 = var_97_0:IsProposeSkin()
	local var_97_3, var_97_4 = var_97_0:GetShareGroupIds()
	local var_97_5 = {}

	for iter_97_0, iter_97_1 in ipairs(var_97_4) do
		var_97_5[iter_97_1] = true
	end

	local var_97_6 = {}

	for iter_97_2, iter_97_3 in ipairs(underscore.filter(underscore.values(self:getRawData()), function(arg_98_0)
		if not arg_98_0 then
			return false
		end

		if var_97_1 then
			return arg_98_0.groupId == var_97_3 and arg_98_0:isRemoulded()
		elseif arg_98_0.groupId == var_97_3 or var_97_5[arg_98_0.groupId] and math.floor(arg_98_0:getIntimacy() / 100) >= arg_98_0:GetNoProposeIntimacyMax() then
			return not var_97_2 or tobool(arg_98_0.propose)
		else
			return false
		end
	end)) do
		table.insertto(var_97_6, iter_97_3:getAllShipPhantom())
	end

	return var_97_6
end

return BayProxy
