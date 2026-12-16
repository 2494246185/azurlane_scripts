local MainRemoveNpcSequence = class("MainRemoveNpcSequence")

function MainRemoveNpcSequence:Execute(arg_1_1)
	local var_1_0 = getProxy(BayProxy)

	if not var_1_0.isClearNpc then
		local var_1_1 = getProxy(ActivityProxy)

		for iter_1_0, iter_1_1 in pairs(var_1_0:getRawData()) do
			if iter_1_1:isActivityNpc() and not var_1_1:IsActivityNotEnd(iter_1_1.activityNpc) then
				local var_1_2 = iter_1_1:clone()

				self:UnloadEquipments(var_1_2)
				self:CheckChapters(var_1_2)
				self:CheckFormations(var_1_2)
				self:CheckNavTactics(var_1_2)
				self:CheckFlagShip(var_1_2)
				var_1_0:removeShipById(var_1_2.id)

				var_1_0.isClearNpc = true
			end
		end
	end

	arg_1_1()
end

function MainRemoveNpcSequence:CheckFlagShip(arg_2_1)
	self:RemoveNpcFromRandomFlagShips(arg_2_1)
	self:RemoveNpcFromFlagShips(arg_2_1)
end

function MainRemoveNpcSequence:RemoveNpcFromRandomFlagShips(arg_3_1)
	local var_3_0 = {}

	for iter_3_0, iter_3_1 in ipairs((getProxy(SettingsProxy):GetRandomFlagShipList())) do
		local var_3_1, var_3_2 = ShipPhantom.UnpackMark(iter_3_1)

		if var_3_1 ~= arg_3_1.id then
			table.insert(var_3_0, iter_3_1)
		end
	end

	getProxy(SettingsProxy):UpdateRandomFlagShipList(var_3_0)
end

function GetMinIdShip()
	local var_4_0 = math.huge

	for iter_4_0, iter_4_1 in pairs((getProxy(BayProxy):getRawData())) do
		if var_4_0 > iter_4_1.id then
			var_4_0 = iter_4_1.id
		end
	end

	return var_4_0
end

function MainRemoveNpcSequence:RemoveNpcFromFlagShips(arg_5_1)
	local var_5_0 = getProxy(PlayerProxy):getRawData()
	local var_5_1 = {}
	local var_5_2 = 0

	for iter_5_0, iter_5_1 in ipairs((var_5_0:GetCharacters())) do
		if iter_5_1 == arg_5_1.id then
			var_5_2 = iter_5_0
		else
			table.insert(var_5_1, iter_5_1)
		end
	end

	if var_5_2 > 0 and #var_5_1 == 0 then
		table.insert(var_5_1, var_5_2, (GetMinIdShip()))
	end

	var_5_0:UpdateCharacters(var_5_1)
end

function MainRemoveNpcSequence:UnloadEquipments(arg_6_1)
	local var_6_0 = getProxy(EquipmentProxy)

	for iter_6_0, iter_6_1 in pairs(arg_6_1.equipments) do
		if iter_6_1 then
			arg_6_1:updateEquip(iter_6_0, nil)
			var_6_0:addEquipmentById(iter_6_1.id, 1)
		end

		if arg_6_1:getEquipSkin(iter_6_0) ~= 0 then
			arg_6_1:updateEquipmentSkin(iter_6_0, 0)
			var_6_0:addEquipmentSkin(iter_6_1.skinId, 1)
		end
	end

	local var_6_1 = arg_6_1:GetSpWeapon()

	if var_6_1 then
		arg_6_1:UpdateSpWeapon(nil)
		var_6_0:AddSpWeapon(var_6_1)
	end
end

function MainRemoveNpcSequence:CheckChapters(arg_7_1)
	local var_7_0 = getProxy(ChapterProxy):getActiveChapter()

	if var_7_0 then
		for iter_7_0, iter_7_1 in pairs(var_7_0.fleets) do
			if iter_7_1:containsShip(arg_7_1.id) then
				pg.m02:sendNotification(GAME.CHAPTER_OP, {
					type = ChapterConst.OpRetreat
				})

				break
			end
		end
	end
end

function MainRemoveNpcSequence:CheckFormations(arg_8_1)
	local var_8_0 = getProxy(FleetProxy)

	for iter_8_0, iter_8_1 in pairs((var_8_0:getData())) do
		if iter_8_1:containShip(arg_8_1) then
			iter_8_1:removeShip(arg_8_1)
			var_8_0:updateFleet(iter_8_1)
		end
	end
end

function MainRemoveNpcSequence:CheckNavTactics(arg_9_1)
	local var_9_0 = getProxy(NavalAcademyProxy)

	for iter_9_0, iter_9_1 in ipairs((var_9_0:getStudents())) do
		if iter_9_1.shipId == arg_9_1.id then
			var_9_0:deleteStudent(iter_9_1.id)

			break
		end
	end
end

return MainRemoveNpcSequence
