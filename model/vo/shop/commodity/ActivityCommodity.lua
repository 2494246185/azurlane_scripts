local ActivityCommodity = class("ActivityCommodity", import(".BaseCommodity"))

function ActivityCommodity:bindConfigTable()
	return pg.activity_shop_template
end

function ActivityCommodity:CheckCntLimit()
	if self:getConfig("num_limit") == 0 then
		return true
	end

	return self:GetPurchasableCnt() > 0
end

function ActivityCommodity:ShouldShow()
	local var_3_0 = self:getConfig("limit_args")

	if type(var_3_0) ~= "table" then
		return true
	end

	for iter_3_0, iter_3_1 in ipairs(var_3_0) do
		if iter_3_1[1] == ShopArgs.LIMIT_ARGS_NPC then
			if getProxy(BayProxy):getActivityNPCShipByActId(iter_3_1[2]) ~= nil ~= (iter_3_1[3] == ShopArgs.NPC_REQUIRED) then
				return false
			end
		end
	end

	return true
end

function ActivityCommodity:CheckArgLimit()
	local var_4_0 = self:getConfig("limit_args")

	if not var_4_0 or var_4_0 == "" or #var_4_0 == 0 then
		return true
	end

	local var_4_1 = false

	for iter_4_0, iter_4_1 in ipairs(var_4_0) do
		local var_4_2 = iter_4_1[1]
		local var_4_3 = iter_4_1[2]
		local var_4_4 = iter_4_1[3]

		if (iter_4_1[1] == ShopArgs.LIMIT_ARGS_META_SHIP_EXISTENCE or var_4_2 == ShopArgs.LIMIT_ARGS_TRAN_ITEM_WHEN_FULL) and (var_4_4 or 1) == 1 then
			var_4_1 = getProxy(BayProxy):getMetaShipByGroupId(var_4_3) ~= nil

			if not var_4_1 then
				return var_4_1, var_4_2, i18n("meta_shop_exchange_limit"), var_4_3
			end
		elseif var_4_2 == ShopArgs.LIMIT_ARGS_SALE_START_TIME then
			var_4_1 = pg.TimeMgr.GetInstance():passTime(var_4_3)

			if not var_4_1 then
				return var_4_1, var_4_2, i18n("meta_shop_exchange_limit_2"), var_4_3
			end
		elseif var_4_2 == ShopArgs.LIMIT_ARGS_UNIQUE_SHIP then
			var_4_1 = getProxy(BayProxy):findShipByGroup(var_4_3) == nil

			if not var_4_1 then
				return var_4_1, var_4_2, i18n("quota_shop_good_limit"), var_4_3
			end
		elseif var_4_2 == ShopArgs.LIMIT_ARGS_NPC then
			var_4_1 = self:ShouldShow()

			if not var_4_1 then
				return false, var_4_2, nil, var_4_3
			end
		elseif var_4_2 == "pass" then
			local var_4_5 = getProxy(ChapterProxy):getChapterById(var_4_3)

			var_4_1 = var_4_5 and var_4_5:isClear()

			if not var_4_1 then
				return var_4_1, var_4_2, var_4_4, var_4_3
			end
		end
	end

	return var_4_1
end

local function var_0_1(arg_5_0, arg_5_1)
	local var_5_0 = getProxy(BayProxy):getMetaShipByGroupId(arg_5_1)

	if var_5_0 then
		local var_5_1 = var_5_0:getMetaCharacter():getSpecialMaterialInfoToMaxStar()

		return math.max(var_5_1.count - getProxy(BagProxy):getItemCountById(var_5_1.itemID), 0)
	else
		return arg_5_0:getConfig("num_limit") - arg_5_0.buyCount
	end

	return 0
end

function ActivityCommodity:GetTranCntWhenFull(arg_6_1)
	local var_6_0 = self:getConfig("limit_args")
	local var_6_1 = 0
	local var_6_2

	if not var_6_0 or var_6_0 == "" or #var_6_0 == 0 then
		-- block empty
	else
		for iter_6_0, iter_6_1 in ipairs(var_6_0) do
			if iter_6_1[1] == ShopArgs.LIMIT_ARGS_TRAN_ITEM_WHEN_FULL then
				local var_6_4 = var_0_1(self, iter_6_1[2]) - arg_6_1

				if var_6_4 < 0 then
					var_6_1 = math.abs(var_6_4)
					var_6_2 = Drop.Create(iter_6_1[4])
				end
			end
		end
	end

	return var_6_1, var_6_2
end

function ActivityCommodity:CheckTimeLimit()
	local var_7_0 = false
	local var_7_1 = false
	local var_7_2 = false
	local var_7_3 = self:getConfig("commodity_type")
	local var_7_4 = self:getConfig("commodity_id")

	if var_7_4 == 0 then
		-- block empty
	else
		local var_7_5 = Item.getConfigData(var_7_4)

		if var_7_3 == DROP_TYPE_VITEM and var_7_5.virtual_type == 22 then
			var_7_0 = true
			var_7_2 = true

			local var_7_6 = getProxy(ActivityProxy):getActivityById(var_7_5.link_id)

			if var_7_6 and not var_7_6:isEnd() then
				var_7_1 = true
			end
		elseif var_7_3 == DROP_TYPE_ITEM and var_7_5.time_limit == 1 then
			var_7_0 = false
			var_7_1 = true
		end
	end

	return var_7_0, var_7_1, var_7_2
end

function ActivityCommodity:canPurchase()
	local var_8_0, var_8_1, var_8_2 = self:CheckCntLimit()
	local var_8_3, var_8_4, var_8_5 = self:CheckArgLimit()

	if not var_8_0 then
		return false, var_8_1, var_8_2
	end

	if not var_8_3 then
		return false, var_8_4, var_8_5
	end

	return true
end

function ActivityCommodity:getSkinId()
	if self:getConfig("commodity_type") == DROP_TYPE_SKIN then
		return self:getConfig("commodity_id")
	end

	return nil
end

function ActivityCommodity:checkCommodityType(arg_10_1)
	return self:getConfig("commodity_type") == arg_10_1
end

function ActivityCommodity:GetPurchasableCnt()
	local var_11_0 = self:getConfig("commodity_type")
	local var_11_1 = self:getConfig("commodity_id")

	if var_11_0 == DROP_TYPE_SKIN then
		return getProxy(ShipSkinProxy):hasSkin(var_11_1) and 0 or 1
	elseif var_11_0 == DROP_TYPE_FURNITURE then
		return math.min(pg.furniture_data_template[var_11_1].count - getProxy(DormProxy):getRawData():GetOwnFurnitureCount(var_11_1), self:getConfig("num_limit") - self.buyCount)
	else
		local var_11_2 = self:getConfig("limit_args")
		local var_11_3

		if type(var_11_2) == "table" then
			var_11_3 = _.detect(var_11_2, function(arg_12_0)
				return arg_12_0[1] == ShopArgs.LIMIT_ARGS_META_SHIP_EXISTENCE
			end)
		end

		if var_11_3 then
			return var_0_1(self, var_11_3[2])
		else
			return self:getConfig("num_limit") - self.buyCount
		end
	end
end

function ActivityCommodity:GetConsume()
	return Drop.New({
		type = self:getConfig("resource_category"),
		id = self:getConfig("resource_type"),
		count = self:getConfig("resource_num")
	})
end

function ActivityCommodity:Selectable()
	return false
end

function ActivityCommodity:getDropInfo()
	local var_15_0 = self:getConfig("commodity_id")

	if not var_15_0 or var_15_0 == 0 then
		var_15_0 = self:getConfig("commodity_id_list")[1]
	end

	return Drop.New({
		type = self:getConfig("commodity_type"),
		id = var_15_0,
		count = self:getConfig("num")
	})
end

function ActivityCommodity:GetDropList()
	local var_16_0 = {}

	table.insert(var_16_0, self:getDropInfo())

	return var_16_0
end

return ActivityCommodity
