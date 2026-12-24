local CgSkin = class("CgSkin", import(".BaseVO"))

function CgSkin.GetCgShopList()
	local var_1_0 = {}

	for iter_1_0, iter_1_1 in ipairs(pg.ship_skin_illustration.all or {}) do
		if CgSkin.GetCgSkinShopInTime(iter_1_1) then
			table.insert(var_1_0, pg.ship_skin_illustration[iter_1_1])
		end
	end

	return var_1_0
end

function CgSkin:GetCgSkinShopInTime()
	if pg.ship_skin_illustration[self] and pg.ship_skin_illustration[self].pay_id > 0 then
		if pg.pay_data_display[pg.ship_skin_illustration[self].pay_id] then
			local var_2_0, var_2_1 = pg.TimeMgr.GetInstance():inTime(pg.pay_data_display[pg.ship_skin_illustration[self].pay_id].time)

			if var_2_0 then
				return true
			end
		end
	end

	return false
end

function CgSkin.GetCgConfigList()
	local var_3_0 = {}

	for iter_3_0, iter_3_1 in ipairs(pg.ship_skin_illustration.all) do
		if pg.ship_skin_illustration[iter_3_1] and pg.ship_skin_illustration[iter_3_1].show == 1 then
			table.insert(var_3_0, pg.ship_skin_illustration[iter_3_1])
		end
	end

	return var_3_0
end

function CgSkin:GetCgPrint()
	local var_4_0 = {}

	for iter_4_0, iter_4_1 in ipairs(self) do
		table.insert(var_4_0, "painting/" .. pg.ship_skin_illustration[iter_4_1].prefab)
	end

	return var_4_0
end

function CgSkin:IsPayedCgSkin()
	local var_5_0 = false

	if pg.pay_data_display[self].drop_item and #pg.pay_data_display[self].drop_item > 0 then
		for iter_5_0, iter_5_1 in ipairs(pg.pay_data_display[self].drop_item) do
			if iter_5_1[1] == DROP_TYPE_CG then
				local var_5_1 = getProxy(PlayerProxy):getRawData()

				table.insert(var_5_1.cgList, iter_5_1[2])
				getProxy(PlayerProxy):updatePlayer(var_5_1)

				var_5_0 = true
			end
		end
	end

	return var_5_0
end

return CgSkin
