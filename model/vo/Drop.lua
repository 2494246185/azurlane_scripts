local Drop = class("Drop", import(".BaseVO"))

function Drop:__index(arg_1_1)
	if arg_1_1 == "desc" then
		return HXSet.hxLan(rawget(self, "_desc"))
	end

	return Drop[arg_1_1]
end

function Drop:__newindex(arg_2_1, arg_2_2)
	if arg_2_1 == "desc" then
		rawset(self, "_desc", arg_2_2)
	else
		rawset(self, arg_2_1, arg_2_2)
	end
end

function Drop:Create()
	local var_3_0 = {}

	var_3_0.type, var_3_0.id, var_3_0.count = unpack(self)

	return Drop.New({})
end

function Drop:Change()
	if not getmetatable(self) then
		setmetatable(self, Drop)

		self.class = Drop

		self:InitConfig()
	else
		assert(instanceof(self, Drop))
	end

	return self
end

function Drop:Ctor(arg_5_1)
	assert(not getmetatable(arg_5_1), "drop data should not has metatable")

	for iter_5_0, iter_5_1 in pairs(arg_5_1) do
		self[iter_5_0] = iter_5_1
	end

	self:InitConfig()
end

function Drop:InitConfig()
	if not Drop.inited then
		Drop.InitSwitch()
	end

	self.configId = self.id
	self.cfg = switch(self.type, Drop.ConfigCase, Drop.ConfigDefault, self)
end

function Drop:getConfigTable()
	return self.cfg
end

function Drop:getName()
	return self.name or self:getConfig("name")
end

function Drop:getIcon()
	return switch(self.type, {
		[DROP_TYPE_GALLERY] = function()
			return GalleryConst.DROP_ICON_PATH
		end,
		[DROP_TYPE_ICON_FRAME] = function()
			return "Props/icon_frame"
		end,
		[DROP_TYPE_ISLAND_ITEM] = function()
			local var_12_0 = self:getConfig("icon_normal")

			return var_12_0 ~= "" and var_12_0 or "island/" .. self:getConfig("icon")
		end,
		[DROP_TYPE_ISLAND_ABILITY] = function()
			return "island/" .. self:getConfig("cmd_icon")
		end,
		[DROP_TYPE_ISLAND_INVITATION] = function()
			return "island/" .. pg.island_item_data_template[self:getConfig("invite_item")].icon
		end,
		[VIRTUAL_DROP_TYPE_ISLAND_SEASON_PT] = function()
			return "island/" .. self:getConfig("icon")
		end,
		[DROP_TYPE_ISLAND_COLLECTION] = function()
			return "island/" .. self:getConfig("icon")
		end,
		[DROP_TYPE_ISLAND_FURNITURE] = function()
			return "island/IslandFurnitureIcon/" .. self:getConfig("icon")
		end,
		[DROP_TYPE_ISLAND_CARD_DIY] = function()
			return "island/" .. self:getConfig("icon")
		end,
		[DROP_TYPE_ISLAND_SPEEDUP_TICKET] = function()
			return self:getConfig("icon_normal")
		end,
		[DROP_TYPE_ISLAND_DRESS] = function()
			return "island/IslandDressIcon/" .. self:getConfig("icon")
		end,
		[DROP_TYPE_ISLAND_ACTION] = function()
			return "island/IslandActionIcon/" .. self:getConfig("resource")
		end,
		[DROP_TYPE_ISLAND_SKIN] = function()
			return self:getConfig("icon_normal")
		end,
		[DROP_TYPE_CG] = function()
			return "squareicon/" .. self:getConfig("prefab")
		end
	}, function()
		return self:getConfig("icon")
	end)
end

function Drop:getDefaultIcon()
	return switch(self.type, {
		[DROP_TYPE_DORM3D_FURNITURE] = function()
			return "props/missing_icon_dorm"
		end,
		[DROP_TYPE_DORM3D_GIFT] = function()
			return "props/missing_icon_dorm"
		end,
		[DROP_TYPE_DORM3D_SKIN] = function()
			return "props/missing_icon_dorm"
		end,
		[DROP_TYPE_ISLAND_ITEM] = function()
			return "props/missing_icon_island"
		end,
		[DROP_TYPE_ISLAND_OVERFLOWITEM] = function()
			return "props/missing_icon_island"
		end,
		[DROP_TYPE_ISLAND_ABILITY] = function()
			return "props/missing_icon_island"
		end,
		[DROP_TYPE_ISLAND_INVITATION] = function()
			return "props/missing_icon_island"
		end,
		[DROP_TYPE_ISLAND_FURNITURE] = function()
			return "props/missing_icon_island"
		end,
		[DROP_TYPE_ISLAND_DRESS] = function()
			return "props/missing_icon_island"
		end,
		[DROP_TYPE_ISLAND_SKIN] = function()
			return "props/missing_icon_island"
		end,
		[DROP_TYPE_ISLAND_COLLECTION_FRAMENT] = function()
			return "props/missing_icon_island"
		end,
		[DROP_TYPE_ISLAND_COLLECTION] = function()
			return "props/missing_icon_island"
		end,
		[DROP_TYPE_ISLAND_SPEEDUP_TICKET] = function()
			return "props/missing_icon_island"
		end,
		[DROP_TYPE_ISLAND_ACTION] = function()
			return "props/missing_icon_island"
		end,
		[DROP_TYPE_ISLAND_CARD_DIY] = function()
			return "props/missing_icon_island"
		end
	}, function()
		return "props/missing_icon"
	end)
end

function Drop:getIslandRarity()
	return switch(self.type, {
		[DROP_TYPE_ISLAND_ITEM] = function()
			return self:getConfig("rarity")
		end,
		[DROP_TYPE_ISLAND_FURNITURE] = function()
			return self:getConfig("rarity")
		end,
		[DROP_TYPE_ISLAND_SPEEDUP_TICKET] = function()
			return self:getConfig("rarity")
		end,
		[DROP_TYPE_ISLAND_DRESS] = function()
			return IslandItemRarity.ORANGE
		end,
		[DROP_TYPE_ISLAND_ACTION] = function()
			return IslandItemRarity.ORANGE
		end,
		[DROP_TYPE_ITEM] = function()
			return IslandItemRarity.ORANGE
		end,
		[DROP_TYPE_VITEM] = function()
			return IslandItemRarity.ORANGE
		end
	}, function()
		return IslandItemRarity.GREY
	end)
end

function Drop:getCount()
	if self.type == DROP_TYPE_OPERATION or self.type == DROP_TYPE_LOVE_LETTER or self.type == DROP_TYPE_GALLERY or self.type == DROP_TYPE_CG or MallActivity.IsStaffDrop(self) then
		return 1
	else
		return self.count
	end
end

function Drop:isLoveLetter()
	return self.type == DROP_TYPE_LOVE_LETTER or self.type == DROP_TYPE_ITEM and self:getConfig("type") == Item.LOVE_LETTER_TYPE
end

function Drop:getOwnedCount()
	return switch(self.type, Drop.CountCase, Drop.CountDefault, self)
end

function Drop:getOwnedLimit()
	return switch(self.type, Drop.LimitCase, Drop.LimitDefault, self)
end

function Drop:getSubClass()
	return switch(self.type, Drop.SubClassCase, Drop.SubClassDefault, self)
end

function Drop:getDropRarity()
	return switch(self.type, Drop.RarityCase, Drop.RarityDefault, self)
end

function Drop:getDropRarityDorm()
	return switch(self.type, Drop.RarityCase, Drop.RarityDefaultDorm, self)
end

function Drop:DropTrans(...)
	return switch(self.type, Drop.TransCase, Drop.TransDefault, self, ...)
end

function Drop:AddItemOperation()
	return switch(self.type, Drop.AddItemCase, Drop.AddItemDefault, self)
end

function Drop:MsgboxIntroSet(...)
	return switch(self.type, Drop.MsgboxIntroCase, Drop.MsgboxIntroDefault, self, ...)
end

function Drop:UpdateDropTpl(...)
	return switch(self.type, Drop.UpdateDropCase, Drop.UpdateDropDefault, self, ...)
end

function Drop:UpdateCustomDropTpl(...)
	return switch(self.type, Drop.UpdateCustomDropCase, Drop.UpdateCustomDropDefault, self, ...)
end

function Drop.InitSwitch()
	Drop.inited = true
	Drop.ConfigCase = {
		[DROP_TYPE_RESOURCE] = function(arg_64_0)
			local var_64_0 = Item.getConfigData(id2ItemId(arg_64_0.id))

			arg_64_0.desc = var_64_0.display

			return var_64_0
		end,
		[DROP_TYPE_ITEM] = function(arg_65_0)
			local var_65_0 = Item.getConfigData(arg_65_0.id)

			arg_65_0.desc = var_65_0.display

			if var_65_0.type == Item.LOVE_LETTER_TYPE then
				arg_65_0.desc = string.gsub(arg_65_0.desc, "$1", ShipGroup.getDefaultShipNameByGroupID(arg_65_0.extra))
			end

			return var_65_0
		end,
		[DROP_TYPE_VITEM] = function(arg_66_0)
			local var_66_0 = Item.getConfigData(arg_66_0.id)

			assert(var_66_0, arg_66_0.id)

			arg_66_0.desc = var_66_0.display

			return var_66_0
		end,
		[DROP_TYPE_LOVE_LETTER] = function(arg_67_0)
			local var_67_0 = Item.getConfigData(arg_67_0.id)

			arg_67_0.desc = string.gsub(var_67_0.display, "$1", ShipGroup.getDefaultShipNameByGroupID(arg_67_0.count))

			return var_67_0
		end,
		[DROP_TYPE_EQUIP] = function(arg_68_0)
			local var_68_0 = Equipment.getConfigData(arg_68_0.id)

			arg_68_0.desc = var_68_0.descrip

			return var_68_0
		end,
		[DROP_TYPE_SHIP] = function(arg_69_0)
			local var_69_0, var_69_1, var_69_2 = ShipWordHelper.GetWordAndCV(pg.ship_data_statistics[arg_69_0.id].skin_id, ShipWordHelper.WORD_TYPE_DROP)

			arg_69_0.desc = var_69_2 or i18n("ship_drop_desc_default")
			arg_69_0.ship = Ship.New({
				configId = arg_69_0.id,
				skin_id = arg_69_0.skinId,
				propose = arg_69_0.propose
			})
			arg_69_0.ship.remoulded = arg_69_0.remoulded
			arg_69_0.ship.virgin = arg_69_0.virgin

			return pg.ship_data_statistics[arg_69_0.id]
		end,
		[DROP_TYPE_FURNITURE] = function(arg_70_0)
			arg_70_0.desc = pg.furniture_data_template[arg_70_0.id].describe

			return pg.furniture_data_template[arg_70_0.id]
		end,
		[DROP_TYPE_SKIN] = function(arg_71_0)
			local var_71_0 = pg.ship_skin_template[arg_71_0.id]

			if pg.ship_skin_template[arg_71_0.id].skin_type == ShipSkin.SKIN_TYPE_TB then
				local var_71_1, var_71_2, var_71_3 = EducateCharWordHelper.GetWordAndCV(NewEducateHelper.GetSecIdBySkinId(arg_71_0.id), EducateCharWordHelper.WORD_KEY_LOGIN)

				arg_71_0.desc = var_71_3
			else
				local var_71_4, var_71_5, var_71_6 = ShipWordHelper.GetWordAndCV(arg_71_0.id, ShipWordHelper.WORD_TYPE_DROP)

				arg_71_0.desc = var_71_6
			end

			return var_71_0
		end,
		[DROP_TYPE_SKIN_TIMELIMIT] = function(arg_72_0)
			local var_72_0 = pg.ship_skin_template[arg_72_0.id]

			if pg.ship_skin_template[arg_72_0.id].skin_type == ShipSKin.SKIN_TYPE_TB then
				local var_72_1, var_72_2, var_72_3 = EducateCharWordHelper.GetWordAndCV(NewEducateHelper.GetSecIdBySkinId(arg_72_0.id), EducateCharWordHelper.WORD_KEY_LOGIN)

				arg_72_0.desc = var_72_3
			else
				local var_72_4, var_72_5, var_72_6 = ShipWordHelper.GetWordAndCV(arg_72_0.id, ShipWordHelper.WORD_TYPE_DROP)

				arg_72_0.desc = var_72_6
			end

			return var_72_0
		end,
		[DROP_TYPE_EQUIPMENT_SKIN] = function(arg_73_0)
			arg_73_0.desc = pg.equip_skin_template[arg_73_0.id].desc

			return pg.equip_skin_template[arg_73_0.id]
		end,
		[DROP_TYPE_WORLD_ITEM] = function(arg_74_0)
			arg_74_0.desc = pg.world_item_data_template[arg_74_0.id].display

			return pg.world_item_data_template[arg_74_0.id]
		end,
		[DROP_TYPE_ICON_FRAME] = function(arg_75_0)
			arg_75_0.desc = pg.item_data_frame[arg_75_0.id].desc

			return pg.item_data_frame[arg_75_0.id]
		end,
		[DROP_TYPE_CHAT_FRAME] = function(arg_76_0)
			return pg.item_data_chat[arg_76_0.id]
		end,
		[DROP_TYPE_SPWEAPON] = function(arg_77_0)
			arg_77_0.desc = pg.spweapon_data_statistics[arg_77_0.id].descrip

			return pg.spweapon_data_statistics[arg_77_0.id]
		end,
		[DROP_TYPE_RYZA_DROP] = function(arg_78_0)
			arg_78_0.item = AtelierMaterial.New({
				configId = arg_78_0.id
			})
			arg_78_0.desc = arg_78_0.item:GetDesc()

			return pg.activity_ryza_item[arg_78_0.id]
		end,
		[DROP_TYPE_OPERATION] = function(arg_79_0)
			arg_79_0.ship = getProxy(BayProxy):getShipById(arg_79_0.count)

			local var_79_0, var_79_1, var_79_2 = ShipWordHelper.GetWordAndCV(pg.ship_data_statistics[arg_79_0.ship.configId].skin_id, ShipWordHelper.WORD_TYPE_DROP)

			arg_79_0.desc = var_79_2 or i18n("ship_drop_desc_default")

			return pg.ship_data_statistics[arg_79_0.ship.configId]
		end,
		[DROP_TYPE_STRATEGY] = function(arg_80_0)
			return (arg_80_0.isWorldBuff or nil) and (pg.world_SLGbuff_data[arg_80_0.id] or pg.strategy_data_template[arg_80_0.id])
		end,
		[DROP_TYPE_EMOJI] = function(arg_81_0)
			arg_81_0.name = pg.emoji_template[arg_81_0.id].item_name
			arg_81_0.desc = pg.emoji_template[arg_81_0.id].item_desc

			return pg.emoji_template[arg_81_0.id]
		end,
		[DROP_TYPE_WORLD_COLLECTION] = function(arg_82_0)
			local var_82_0 = WorldCollectionProxy.GetCollectionTemplate(arg_82_0.id)

			arg_82_0.desc = var_82_0.name

			return var_82_0
		end,
		[DROP_TYPE_META_PT] = function(arg_83_0)
			local var_83_0 = Item.getConfigData(pg.ship_strengthen_meta[arg_83_0.id].itemid)

			arg_83_0.desc = var_83_0.display

			return var_83_0
		end,
		[DROP_TYPE_WORKBENCH_DROP] = function(arg_84_0)
			arg_84_0.item = WorkBenchItem.New({
				configId = arg_84_0.id
			})
			arg_84_0.desc = arg_84_0.item:GetDesc()

			return pg.activity_workbench_item[arg_84_0.id]
		end,
		[DROP_TYPE_BUFF] = function(arg_85_0)
			arg_85_0.desc = pg.benefit_buff_template[arg_85_0.id].desc

			return pg.benefit_buff_template[arg_85_0.id]
		end,
		[DROP_TYPE_COMMANDER_CAT] = function(arg_86_0)
			arg_86_0.desc = pg.commander_data_template[arg_86_0.id].desc

			return pg.commander_data_template[arg_86_0.id]
		end,
		[DROP_TYPE_ISLAND_ITEM] = function(arg_87_0)
			arg_87_0.desc = pg.island_item_data_template[arg_87_0.id].desc

			return pg.island_item_data_template[arg_87_0.id]
		end,
		[DROP_TYPE_ISLAND_ABILITY] = function(arg_88_0)
			arg_88_0.desc = ""

			return pg.island_ability_template[arg_88_0.id]
		end,
		[DROP_TYPE_ISLAND_INVITATION] = function(arg_89_0)
			arg_89_0.desc = pg.island_item_data_template[pg.island_chara_template[arg_89_0.id].invite_item].desc

			return pg.island_chara_template[arg_89_0.id]
		end,
		[DROP_TYPE_ISLAND_FURNITURE] = function(arg_90_0)
			arg_90_0.desc = pg.island_furniture_template[arg_90_0.id].describe

			return pg.island_furniture_template[arg_90_0.id]
		end,
		[DROP_TYPE_ISLAND_DRESS] = function(arg_91_0)
			arg_91_0.desc = pg.island_dress_template[arg_91_0.id].desc

			return pg.island_dress_template[arg_91_0.id]
		end,
		[DROP_TYPE_ISLAND_SKIN] = function(arg_92_0)
			arg_92_0.desc = pg.island_skin_template[arg_92_0.id].desc

			return pg.island_skin_template[arg_92_0.id]
		end,
		[DROP_TYPE_ISLAND_ACTION] = function(arg_93_0)
			arg_93_0.desc = pg.island_action[arg_93_0.id].desc

			return pg.island_action[arg_93_0.id]
		end,
		[DROP_TYPE_ISLAND_SPEEDUP_TICKET] = function(arg_94_0)
			arg_94_0.desc = pg.island_speedup_ticket[arg_94_0.id].desc

			return pg.island_speedup_ticket[arg_94_0.id]
		end,
		[DROP_TYPE_ISLAND_CARD_DIY] = function(arg_95_0)
			arg_95_0.desc = pg.island_card_diy[arg_95_0.id].desc

			return pg.island_card_diy[arg_95_0.id]
		end,
		[DROP_TYPE_TRANS_ITEM] = function(arg_96_0)
			return pg.drop_data_restore[arg_96_0.id]
		end,
		[DROP_TYPE_DORM3D_FURNITURE] = function(arg_97_0)
			arg_97_0.desc = pg.dorm3d_furniture_template[arg_97_0.id].desc

			return pg.dorm3d_furniture_template[arg_97_0.id]
		end,
		[DROP_TYPE_DORM3D_GIFT] = function(arg_98_0)
			arg_98_0.desc = pg.dorm3d_gift[arg_98_0.id].display

			return pg.dorm3d_gift[arg_98_0.id]
		end,
		[DROP_TYPE_DORM3D_SKIN] = function(arg_99_0)
			arg_99_0.desc = ""

			return pg.dorm3d_resource[arg_99_0.id]
		end,
		[DROP_TYPE_LIVINGAREA_COVER] = function(arg_100_0)
			arg_100_0.desc = pg.livingarea_cover[arg_100_0.id].desc

			return pg.livingarea_cover[arg_100_0.id]
		end,
		[DROP_TYPE_COMBAT_UI_STYLE] = function(arg_101_0)
			return pg.item_data_battleui[arg_101_0.id]
		end,
		[DROP_TYPE_ACTIVITY_MEDAL] = function(arg_102_0)
			return pg.item_virtual_data_statistics[pg.activity_medal_template[arg_102_0.id].item]
		end,
		[DROP_TYPE_CG] = function(arg_103_0)
			assert(pg.ship_skin_illustration[arg_103_0.id], arg_103_0.id)

			arg_103_0.name = pg.ship_skin_illustration[arg_103_0.id].name
			arg_103_0.desc = pg.ship_skin_illustration[arg_103_0.id].name_illustration

			return pg.ship_skin_illustration[arg_103_0.id]
		end,
		[DROP_TYPE_GALLERY] = function(arg_104_0)
			assert(pg.gallery_config[arg_104_0.id], arg_104_0.id)

			arg_104_0.desc = pg.gallery_config[arg_104_0.id].illustrate

			return pg.gallery_config[arg_104_0.id]
		end,
		[DROP_TYPE_HOLIDAY_VILLA] = function(arg_105_0)
			local var_105_0 = Item.getConfigData(arg_105_0.id)

			assert(var_105_0, arg_105_0.id)

			arg_105_0.desc = var_105_0.display

			return var_105_0
		end,
		[DROP_TYPE_ISLAND_COLLECTION] = function(arg_106_0)
			return pg.island_collection[arg_106_0.id]
		end,
		[VIRTUAL_DROP_TYPE_ISLAND_SEASON_PT] = function(arg_107_0)
			arg_107_0.desc = pg.island_item_data_template[pg.island_set.season_pt_show.key_value_int].desc

			return pg.island_item_data_template[pg.island_set.season_pt_show.key_value_int]
		end
	}

	function Drop:ConfigDefault()
		if tonumber(self.type) and self.type > DROP_TYPE_USE_ACTIVITY_DROP then
			return pg.activity_drop_type[self.type].relevance and pg[pg.activity_drop_type[self.type].relevance][self.id]
		end
	end

	Drop.CountCase = {
		[DROP_TYPE_RESOURCE] = function(arg_109_0)
			return getProxy(PlayerProxy):getRawData():getResById(arg_109_0.id), true
		end,
		[DROP_TYPE_ITEM] = function(arg_110_0)
			local var_110_0 = getProxy(BagProxy):getItemCountById(arg_110_0.id)

			if arg_110_0:getConfig("type") == Item.LOVE_LETTER_TYPE then
				return math.min(var_110_0, 1), true
			else
				return var_110_0, true
			end
		end,
		[DROP_TYPE_EQUIP] = function(arg_111_0)
			local var_111_0 = arg_111_0:getConfig("group")

			assert(pg.equip_data_template.get_id_list_by_group[var_111_0], "equip groupId not exist")

			return underscore.reduce(pg.equip_data_template.get_id_list_by_group[var_111_0], 0, function(arg_112_0, arg_112_1)
				local var_112_0 = getProxy(EquipmentProxy):getEquipmentById(arg_112_1)

				return arg_112_0 + ((var_112_0 or nil) and (var_112_0.count or 0)) + getProxy(BayProxy):GetEquipCountInShips(arg_112_1)
			end)
		end,
		[DROP_TYPE_SHIP] = function(arg_113_0)
			return getProxy(BayProxy):getConfigShipCount(arg_113_0.id)
		end,
		[DROP_TYPE_FURNITURE] = function(arg_114_0)
			return getProxy(DormProxy):getRawData():GetOwnFurnitureCount(arg_114_0.id)
		end,
		[DROP_TYPE_STRATEGY] = function(arg_115_0)
			return arg_115_0.count, tobool(arg_115_0.count)
		end,
		[DROP_TYPE_SKIN] = function(arg_116_0)
			return getProxy(ShipSkinProxy):getSkinCountById(arg_116_0.id)
		end,
		[DROP_TYPE_SKIN_TIMELIMIT] = function(arg_117_0)
			return getProxy(ShipSkinProxy):getSkinCountById(arg_117_0.id)
		end,
		[DROP_TYPE_VITEM] = function(arg_118_0)
			local var_118_0 = arg_118_0:getConfig("album_config")

			if type(var_118_0) == "table" and (var_118_0[1] == Task.MEDAL_TYPE_TROPHY or var_118_0[1] == Task.MEDAL_TYPE_ACT) then
				return Task.OwnSpAward({
					arg_118_0.type,
					arg_118_0.id,
					arg_118_0.count
				}) and 1 or 0
			end

			return switch(arg_118_0:getConfig("virtual_type"), {
				[22] = function()
					local var_119_0 = getProxy(ActivityProxy):getActivityById(arg_118_0:getConfig("link_id"))

					return (var_119_0 or nil) and (var_119_0.data1 or 0), true
				end,
				[101] = function()
					local var_120_0 = getProxy(ActivityProxy):getActivityById(arg_118_0:getConfig("link_id"))

					return (var_120_0 or nil) and (var_120_0.data1 or 0)
				end,
				[103] = function()
					local var_121_0 = getProxy(ActivityProxy):getActivityById(arg_118_0:getConfig("link_id"))

					return switch(var_121_0:getConfig("type"), {
						[ActivityConst.ACTIVITY_TYPE_PT_BUFF_MARK2] = function()
							return var_121_0.data4
						end
					}, function()
						assert(false)
					end)
				end,
				[104] = function()
					local var_124_0 = getProxy(CollectionProxy):GetTrophyById(arg_118_0:getConfig("link_id"))

					if var_124_0 and (var_124_0:canClaimed() or var_124_0:isClaimed()) then
						return 1
					else
						return 0
					end
				end
			}, function()
				return nil
			end)
		end,
		[DROP_TYPE_EQUIPMENT_SKIN] = function(arg_126_0)
			local var_126_0 = getProxy(EquipmentProxy):getEquipmnentSkinById(arg_126_0.id)

			return ((var_126_0 or nil) and (var_126_0.count or 0)) + getProxy(BayProxy):GetEquipSkinCountInShips(arg_126_0.id)
		end,
		[DROP_TYPE_RYZA_DROP] = function(arg_127_0)
			local var_127_0 = getProxy(ActivityProxy):getActivityById(pg.activity_drop_type[arg_127_0.type].activity_id)

			if not var_127_0 then
				return 0
			end

			local var_127_1 = var_127_0:GetItemById(arg_127_0.id)

			return (var_127_1 or nil) and (var_127_1.count or 0)
		end,
		[DROP_TYPE_ICON_FRAME] = function(arg_128_0)
			local var_128_0 = getProxy(AttireProxy):getAttireFrame(AttireConst.TYPE_ICON_FRAME, arg_128_0.id)

			return var_128_0 and var_128_0:isOwned() and 1 or 0
		end,
		[DROP_TYPE_CHAT_FRAME] = function(arg_129_0)
			local var_129_0 = getProxy(AttireProxy):getAttireFrame(AttireConst.TYPE_CHAT_FRAME, arg_129_0.id)

			return var_129_0 and var_129_0:isOwned() and 1 or 0
		end,
		[DROP_TYPE_WORLD_ITEM] = function(arg_130_0)
			local var_130_0 = nowWorld()

			if var_130_0.type ~= World.TypeFull then
				assert(false)

				return 0, false
			else
				return var_130_0:GetInventoryProxy():GetItemCount(arg_130_0.id), false
			end
		end,
		[DROP_TYPE_COMMANDER_CAT] = function(arg_131_0)
			return getProxy(CommanderProxy):GetSameConfigIdCommanderCount(arg_131_0.id)
		end,
		[DROP_TYPE_LIVINGAREA_COVER] = function(arg_132_0)
			local var_132_0 = getProxy(LivingAreaCoverProxy):GetCover(arg_132_0.id)

			return var_132_0 and var_132_0:IsUnlock() and 1 or 0
		end,
		[DROP_TYPE_DORM3D_GIFT] = function(arg_133_0)
			return getProxy(ApartmentProxy):getGiftCount(arg_133_0.id), true
		end,
		[DROP_TYPE_COMBAT_UI_STYLE] = function(arg_134_0)
			local var_134_0 = getProxy(AttireProxy):getAttireFrame(AttireConst.TYPE_COMBAT_UI_STYLE, arg_134_0.id)

			return 1
		end,
		[DROP_TYPE_ISLAND_ITEM] = function(arg_135_0)
			local var_135_1 = getProxy(IslandProxy):GetIsland()

			return (var_135_1 or nil) and var_135_1:GetInventoryAgency():GetOwnCount(arg_135_0.id)
		end,
		[DROP_TYPE_ISLAND_ABILITY] = function(arg_136_0)
			return 0
		end,
		[DROP_TYPE_ISLAND_INVITATION] = function(arg_137_0)
			return 0
		end,
		[DROP_TYPE_ISLAND_FURNITURE] = function(arg_138_0)
			local var_138_0 = getProxy(IslandProxy):GetIsland()

			if var_138_0 then
				for iter_138_0, iter_138_1 in ipairs((var_138_0:GetAgoraAgency():GetFurnitures())) do
					if iter_138_1.id == arg_138_0.id then
						return iter_138_1.count
					end
				end
			end

			return 0
		end,
		[DROP_TYPE_CG] = function(arg_139_0)
			return getProxy(PlayerProxy):getRawData():ExistCgId(arg_139_0.id) and 1 or 0, true
		end,
		[DROP_TYPE_ISLAND_DRESS] = function(arg_140_0)
			local var_140_0 = getProxy(IslandProxy):GetIsland()

			if var_140_0 then
				local var_140_1 = arg_140_0:getConfig("belongto")

				if var_140_1 == 1 then
					return var_140_0:GetDressUpAgency():CheckOwnDress(arg_140_0.id) and 1 or 0
				elseif var_140_1 == 2 then
					return var_140_0:GetCharacterAgency():GetDressIdRealCount(arg_140_0.id)
				end
			end

			return 0
		end,
		[DROP_TYPE_ISLAND_SKIN] = function(arg_141_0)
			local var_141_0 = getProxy(IslandProxy)

			if not var_141_0 then
				return 0
			end

			local var_141_1 = var_141_0:GetIsland()

			if var_141_1 then
				return var_141_1:GetCharacterAgency():CheckSkinIsOwned(arg_141_0.id) and 1 or 0
			end

			return 0
		end,
		[DROP_TYPE_ISLAND_ACTION] = function(arg_142_0)
			local var_142_0 = getProxy(IslandProxy)

			if not var_142_0 then
				return 0
			end

			local var_142_1 = var_142_0:GetIsland()

			if var_142_1 then
				return var_142_1:GetActionAgency():ExistAction(arg_142_0.id) and 1 or 0
			end

			return 0
		end,
		[VIRTUAL_DROP_TYPE_ISLAND_SEASON_PT] = function(arg_143_0)
			local var_143_0 = getProxy(IslandProxy)

			if not var_143_0 then
				return 0
			end

			local var_143_1 = var_143_0:GetIsland()

			if var_143_1 then
				return var_143_1:GetSeasonAgency():GetSeason():GetPt()
			end

			return 0
		end,
		[DROP_TYPE_ISLAND_CARD_DIY] = function(arg_144_0)
			local var_144_0 = getProxy(IslandProxy)

			if not var_144_0 then
				return 0
			end

			local var_144_1 = var_144_0:GetIsland()

			if var_144_1 then
				return var_144_1:GetCardDiyAgency():GetIdCount(arg_144_0.id)
			end

			return 0
		end,
		[DROP_TYPE_ACTIVITY_MEDAL] = function(arg_145_0)
			local var_145_0 = getProxy(PlayerProxy):getRawData()

			return var_145_0 and var_145_0:getActivityMedalExist(arg_145_0.id) and 1 or 0
		end,
		[DROP_TYPE_GALLERY] = function(arg_146_0)
			return GalleryConst.isUnlocked(arg_146_0.id) and 1 or 0, true
		end
	}

	function Drop:CountDefault()
		if self.type > DROP_TYPE_USE_ACTIVITY_DROP then
			return getProxy(ActivityProxy):getActivityById(pg.activity_drop_type[self.type].activity_id):getVitemNumber(self.id)
		else
			return 0, false
		end
	end

	Drop.LimitCase = {
		[DROP_TYPE_FURNITURE] = function(arg_148_0)
			return arg_148_0:getConfig("count")
		end,
		[DROP_TYPE_ICON_FRAME] = function(arg_149_0)
			return 1
		end,
		[DROP_TYPE_CHAT_FRAME] = function(arg_150_0)
			return 1
		end,
		[DROP_TYPE_SKIN] = function(arg_151_0)
			return 1
		end,
		[DROP_TYPE_CG] = function(arg_152_0)
			return 1
		end
	}

	function Drop.LimitDefault(arg_153_0)
		return 0
	end

	Drop.SubClassCase = {
		[DROP_TYPE_RESOURCE] = function(arg_154_0)
			return
		end,
		[DROP_TYPE_ITEM] = function(arg_155_0)
			return Item.New(arg_155_0)
		end,
		[DROP_TYPE_VITEM] = function(arg_156_0)
			return Item.New(arg_156_0)
		end,
		[DROP_TYPE_EQUIP] = function(arg_157_0)
			return Equipment.New(arg_157_0)
		end,
		[DROP_TYPE_LOVE_LETTER] = function(arg_158_0)
			return Item.New({
				count = 1,
				id = arg_158_0.id,
				extra = arg_158_0.count
			})
		end,
		[DROP_TYPE_WORLD_ITEM] = function(arg_159_0)
			return WorldItem.New(arg_159_0)
		end
	}

	function Drop:SubClassDefault()
		assert(false, string.format("drop type %d without subClass", self.type))
	end

	Drop.RarityCase = {
		[DROP_TYPE_RESOURCE] = function(arg_161_0)
			return arg_161_0:getConfig("rarity")
		end,
		[DROP_TYPE_ITEM] = function(arg_162_0)
			return arg_162_0:getConfig("rarity")
		end,
		[DROP_TYPE_EQUIP] = function(arg_163_0)
			return arg_163_0:getConfig("rarity") - 1
		end,
		[DROP_TYPE_SHIP] = function(arg_164_0)
			return arg_164_0:getConfig("rarity") - 1
		end,
		[DROP_TYPE_FURNITURE] = function(arg_165_0)
			return arg_165_0:getConfig("rarity")
		end,
		[DROP_TYPE_SKIN] = function(arg_166_0)
			return ItemRarity.Gold
		end,
		[DROP_TYPE_SKIN_TIMELIMIT] = function(arg_167_0)
			return ItemRarity.Gold
		end,
		[DROP_TYPE_VITEM] = function(arg_168_0)
			return arg_168_0:getConfig("rarity")
		end,
		[DROP_TYPE_WORLD_ITEM] = function(arg_169_0)
			return arg_169_0:getConfig("rarity")
		end,
		[DROP_TYPE_BUFF] = function(arg_170_0)
			return ItemRarity.Purple
		end,
		[DROP_TYPE_COMMANDER_CAT] = function(arg_171_0)
			return arg_171_0:getConfig("rarity") - 1
		end,
		[DROP_TYPE_DORM3D_FURNITURE] = function(arg_172_0)
			return arg_172_0:getConfig("rarity")
		end,
		[DROP_TYPE_DORM3D_SKIN] = function(arg_173_0)
			return ItemRarity.Gold
		end,
		[DROP_TYPE_WORLD_COLLECTION] = function(arg_174_0)
			return ItemRarity.Gold
		end,
		[DROP_TYPE_COMBAT_UI_STYLE] = function(arg_175_0)
			return arg_175_0:getConfig("rare")
		end,
		[DROP_TYPE_ACTIVITY_MEDAL] = function(arg_176_0)
			return arg_176_0:getConfig("rarity")
		end,
		[DROP_TYPE_ISLAND_ITEM] = function(arg_177_0)
			return arg_177_0:getConfig("rarity")
		end,
		[DROP_TYPE_ISLAND_ABILITY] = function(arg_178_0)
			return ItemRarity.Gold
		end,
		[DROP_TYPE_ISLAND_INVITATION] = function(arg_179_0)
			return ItemRarity.Gold
		end,
		[DROP_TYPE_ISLAND_FURNITURE] = function(arg_180_0)
			return arg_180_0:getConfig("rarity")
		end,
		[DROP_TYPE_ISLAND_DRESS] = function(arg_181_0)
			return ItemRarity.Gold
		end,
		[DROP_TYPE_ISLAND_SKIN] = function(arg_182_0)
			return ItemRarity.Gold
		end,
		[VIRTUAL_DROP_TYPE_ISLAND_SEASON_PT] = function(arg_183_0)
			return ItemRarity.Gold
		end,
		[DROP_TYPE_GALLERY] = function(arg_184_0)
			return ItemRarity.Gold
		end,
		[DROP_TYPE_CG] = function(arg_185_0)
			return ItemRarity.Gold
		end
	}

	function Drop:RarityDefault()
		return self:getConfig("rarity") or ItemRarity.Gray
	end

	function Drop:RarityDefaultDorm()
		return self:getConfig("rarity") or ItemRarity.Purple
	end

	Drop.TransCase = {
		[DROP_TYPE_TRANS_ITEM] = function(arg_188_0)
			local var_188_0 = Drop.New({
				type = arg_188_0:getConfig("type"),
				id = arg_188_0:getConfig("resource_type"),
				count = arg_188_0:getConfig("resource_num") * arg_188_0.count
			})
			local var_188_1 = Drop.New({
				type = arg_188_0:getConfig("target_type"),
				id = arg_188_0:getConfig("target_id"),
				count = arg_188_0.count
			})

			PlayerConst.UpdateLinkActivity({
				var_188_1
			})

			var_188_0.name = string.format("%s(%s)", var_188_0:getName(), var_188_1:getName())

			return var_188_0
		end,
		[DROP_TYPE_RESOURCE] = function(arg_189_0)
			for iter_189_0, iter_189_1 in ipairs(getProxy(ActivityProxy):getActivitiesByType(ActivityConst.ACTIVITY_TYPE_PT_CRUSING)) do
				if pg.battlepass_event_pt[iter_189_1.id].pt == arg_189_0.id then
					return nil, arg_189_0
				end
			end

			for iter_189_2, iter_189_3 in ipairs(getProxy(ActivityProxy):getActivitiesByType(ActivityConst.ACTIVITY_TYPE_PT_HEI5)) do
				if pg.black_friday_battlepass_event_pt[iter_189_3.id].pt == arg_189_0.id then
					return nil, arg_189_0
				end
			end

			return arg_189_0
		end,
		[DROP_TYPE_OPERATION] = function(arg_190_0)
			if arg_190_0.id ~= 3 then
				return nil
			end

			return arg_190_0
		end,
		[DROP_TYPE_EMOJI] = function(arg_191_0)
			return nil, arg_191_0
		end,
		[DROP_TYPE_VITEM] = function(arg_192_0, arg_192_1, arg_192_2)
			assert(arg_192_0:getConfig("type") == 0, "item type error:must be virtual type from " .. arg_192_0.id)

			return switch(arg_192_0:getConfig("virtual_type"), {
				function()
					if arg_192_0:getConfig("link_id") == ActivityConst.LINLK_DUNHUANG_ACT then
						return nil, arg_192_0
					end

					return arg_192_0
				end,
				[6] = function()
					local var_194_0 = getProxy(ActivityProxy)
					local var_194_1 = var_194_0:getActivityByType(ActivityConst.ACTIVITY_TYPE_REFLUX)

					if var_194_1 then
						var_194_1.data1KeyValueList[1][arg_192_2.taskId] = defaultValue(var_194_1.data1KeyValueList[1][arg_192_2.taskId], 0) + arg_192_0.count

						var_194_0:updateActivity(var_194_1)
					end

					return nil, arg_192_0
				end,
				[13] = function()
					local var_195_0 = arg_192_0:getName()
					local var_195_1 = getProxy(ActivityProxy):getActivityById(arg_192_0:getConfig("link_id"))

					if not var_195_1 or var_195_1:isEnd() then
						pg.TipsMgr.GetInstance():ShowTips(i18n("coupon_timeout_tip", var_195_0))

						return nil
					elseif var_195_1:IsMaxCnt() then
						pg.TipsMgr.GetInstance():ShowTips(i18n("coupon_repeat_tip", var_195_0))

						return nil
					else
						return arg_192_0, nil
					end
				end,
				[17] = function()
					local var_196_0 = getProxy(ActivityProxy):getActivityById(arg_192_0:getConfig("link_id"))

					if var_196_0.data1 < 1 then
						return Drop.New({
							count = 1,
							type = DROP_TYPE_SHIP,
							id = var_196_0:getConfig("config_id")
						}), arg_192_0
					else
						return Drop.New({
							id = 3,
							type = DROP_TYPE_OPERATION,
							count = var_196_0.data2
						}), arg_192_0
					end
				end,
				[21] = function()
					return nil, arg_192_0
				end,
				[28] = function()
					return Drop.New({
						type = arg_192_0.type,
						id = arg_192_0.id,
						count = math.floor(arg_192_0.count / 1000)
					}), (Drop.New({
						type = arg_192_0.type,
						id = arg_192_0.id,
						count = arg_192_0.count - math.floor(arg_192_0.count / 1000)
					}))
				end
			}, function()
				return arg_192_0
			end)
		end,
		[DROP_TYPE_SHIP] = function(arg_200_0, arg_200_1)
			if Ship.isMetaShipByConfigID(arg_200_0.id) and Player.isMetaShipNeedToTrans(arg_200_0.id) then
				local var_200_0 = table.indexof(arg_200_1, arg_200_0.id, 1)

				if var_200_0 then
					table.remove(arg_200_1, var_200_0)
				else
					local var_200_1 = Drop.New(Player.metaShip2Res(arg_200_0.id)[1])

					getProxy(BayProxy):addMetaTransItemMap(arg_200_0.id, var_200_1)

					return arg_200_0, var_200_1
				end
			end

			return arg_200_0
		end,
		[DROP_TYPE_SKIN] = function(arg_201_0)
			arg_201_0.isNew = not getProxy(ShipSkinProxy):hasNonLimitSkin(arg_201_0.id)

			return arg_201_0
		end,
		[DROP_TYPE_BUFF] = function(arg_202_0)
			return nil, arg_202_0
		end,
		[DROP_TYPE_CG] = function(arg_203_0)
			arg_203_0.isNew = not getProxy(PlayerProxy):getRawData():ExistCgId(arg_203_0.id)

			return arg_203_0
		end
	}

	function Drop.TransDefault(arg_204_0)
		return arg_204_0
	end

	Drop.AddItemCase = {
		[DROP_TYPE_RESOURCE] = function(arg_205_0)
			local var_205_0 = id2res(arg_205_0.id)

			assert(var_205_0, "res should be defined: " .. arg_205_0.id)

			local var_205_1 = getProxy(PlayerProxy)
			local var_205_2 = var_205_1:getData()

			var_205_2:addResources({
				[var_205_0] = arg_205_0.count
			})
			var_205_1:updatePlayer(var_205_2)
		end,
		[DROP_TYPE_ITEM] = function(arg_206_0)
			if arg_206_0:getConfig("type") == Item.EXP_BOOK_TYPE then
				local var_206_0 = math.min(arg_206_0:getConfig("max_num") - getProxy(BagProxy):getItemCountById(arg_206_0.id), arg_206_0.count)

				if var_206_0 > 0 then
					getProxy(BagProxy):addItemById(arg_206_0.id, var_206_0)
				end
			else
				getProxy(BagProxy):addItemById(arg_206_0.id, arg_206_0.count, arg_206_0.extra)
			end
		end,
		[DROP_TYPE_LOVE_LETTER] = function(arg_207_0)
			local var_207_0 = arg_207_0:getSubClass()

			getProxy(BagProxy):addItemById(var_207_0.id, var_207_0.count, var_207_0.extra)
		end,
		[DROP_TYPE_EQUIP] = function(arg_208_0)
			getProxy(EquipmentProxy):addEquipmentById(arg_208_0.id, arg_208_0.count)
		end,
		[DROP_TYPE_SHIP] = function(arg_209_0)
			return
		end,
		[DROP_TYPE_FURNITURE] = function(arg_210_0)
			local var_210_0 = getProxy(DormProxy)
			local var_210_1 = Furniture.New({
				id = arg_210_0.id,
				count = arg_210_0.count
			})

			if var_210_1:isRecordTime() then
				var_210_1.date = pg.TimeMgr.GetInstance():GetServerTime()
			end

			local var_210_2 = var_210_0:getRawData()

			var_210_2:AddFurniture(var_210_1)
			var_210_0:updateDrom(var_210_2, BackYardConst.DORM_UPDATE_TYPE_FURNITURE)
		end,
		[DROP_TYPE_SKIN] = function(arg_211_0)
			getProxy(ShipSkinProxy):addSkin((ShipSkin.New({
				id = arg_211_0.id
			})))
		end,
		[DROP_TYPE_VITEM] = function(arg_212_0)
			arg_212_0 = arg_212_0:getSubClass()

			assert(arg_212_0:isVirtualItem(), "item type error(virtual item)>>" .. arg_212_0.id)
			switch(arg_212_0:getConfig("virtual_type"), {
				[0] = function()
					getProxy(ActivityProxy):addVitemById(arg_212_0.id, arg_212_0.count)
				end,
				function()
					local var_214_0 = getProxy(ActivityProxy)
					local var_214_1 = arg_212_0:getConfig("link_id")
					local var_214_2 = var_214_1 > 0 and var_214_0:getActivityById(var_214_1) or var_214_0:getActivityByType(ActivityConst.ACTIVITY_TYPE_PUZZLA)

					if var_214_2 and not var_214_2:isEnd() then
						if not table.contains(var_214_2.data1_list, arg_212_0.id) then
							table.insert(var_214_2.data1_list, arg_212_0.id)
						end

						var_214_0:updateActivity(var_214_2)
					end
				end,
				function()
					local var_215_0 = getProxy(ActivityProxy)

					for iter_215_0, iter_215_1 in ipairs((var_215_0:getActivitiesByType(ActivityConst.ACTIVITY_TYPE_VOTE))) do
						iter_215_1.data1 = iter_215_1.data1 + arg_212_0.count

						local var_215_1 = pg.activity_vote[iter_215_1:getConfig("config_id")]

						if var_215_1 and var_215_1.ticket_id_period == arg_212_0.id then
							iter_215_1.data3 = iter_215_1.data3 + arg_212_0.count
						end

						var_215_0:updateActivity(iter_215_1)
						pg.ToastMgr.GetInstance():ShowToast(pg.ToastMgr.TYPE_VOTE, {
							ptId = arg_212_0.id,
							ptCount = arg_212_0.count
						})
					end
				end,
				[4] = function()
					local var_216_0 = getProxy(ColoringProxy):getColorItems()

					var_216_0[arg_212_0.id] = (var_216_0[arg_212_0.id] or 0) + arg_212_0.count
				end,
				[6] = function()
					local var_217_0 = getProxy(ActivityProxy)
					local var_217_1 = var_217_0:getActivityByType(ActivityConst.ACTIVITY_TYPE_REFLUX)

					if var_217_1 then
						var_217_1.data3 = var_217_1.data3 + arg_212_0.count

						var_217_0:updateActivity(var_217_1)
					end
				end,
				[7] = function()
					local var_218_0 = getProxy(ChapterProxy)

					var_218_0:updateRemasterTicketsNum(math.min(var_218_0.remasterTickets + arg_212_0.count, pg.gameset.reactivity_ticket_max.key_value))
				end,
				[9] = function()
					local var_219_0 = getProxy(ActivityProxy):getActivityByType(ActivityConst.ACTIVITY_TYPE_MONOPOLY)

					if var_219_0 then
						var_219_0.data1_list[1] = var_219_0.data1_list[1] + arg_212_0.count

						getProxy(ActivityProxy):updateActivity(var_219_0)
					end
				end,
				[11] = function()
					local var_220_0 = getProxy(ActivityProxy):getActivityByType(ActivityConst.ACTIVITY_TYPE_RED_PACKETS)

					if var_220_0 and not var_220_0:isEnd() then
						var_220_0.data1 = var_220_0.data1 + arg_212_0.count
					end
				end,
				[12] = function()
					local var_221_0 = getProxy(ActivityProxy):getActivityByType(ActivityConst.ACTIVITY_TYPE_BUILDING_BUFF)

					if var_221_0 and not var_221_0:isEnd() then
						var_221_0.data1KeyValueList[1][arg_212_0.id] = (var_221_0.data1KeyValueList[1][arg_212_0.id] or 0) + arg_212_0.count
					end
				end,
				[13] = function()
					local var_222_0 = getProxy(ActivityProxy):getActivityById(arg_212_0:getConfig("link_id"))

					if var_222_0:IsMaxCnt() then
						pg.TipsMgr.GetInstance():ShowTips(i18n("common_already owned"))

						return
					end

					var_222_0.data1 = var_222_0.data1 + arg_212_0.count

					getProxy(ActivityProxy):updateActivity(var_222_0)
				end,
				[14] = function()
					local var_223_0 = nowWorld():GetBossProxy()

					if WorldBossConst.WORLD_BOSS_ITEM_ID == arg_212_0.id then
						var_223_0:AddSummonPt(arg_212_0.count)
					elseif WorldBossConst.WORLD_PAST_BOSS_ITEM_ID == arg_212_0.id then
						var_223_0:AddSummonPtOld(arg_212_0.count)
					end
				end,
				[15] = function()
					local var_224_0 = getProxy(ActivityProxy)
					local var_224_1 = var_224_0:getActivityById(arg_212_0:getConfig("link_id"))

					if not var_224_1 or var_224_1:isEnd() then
						return
					end

					if var_224_1:getConfig("type") == ActivityConst.ACTIVITY_TYPE_WORLDINPICTURE then
						if arg_212_0.id == pg.activity_event_grid[var_224_1.data1].ticket_item then
							var_224_1.data2 = var_224_1.data2 + arg_212_0.count
						elseif arg_212_0.id == pg.activity_event_grid[var_224_1.data1].explore_item then
							var_224_1.data3 = var_224_1.data3 + arg_212_0.count
						end
					elseif var_224_1:getConfig("type") == ActivityConst.ACTIVITY_TYPE_EXPEDITION then
						var_224_1.data3 = var_224_1.data3 + arg_212_0.count
					end

					var_224_0:updateActivity(var_224_1)
				end,
				[16] = function()
					local var_225_0 = getProxy(ActivityProxy)

					for iter_225_0, iter_225_1 in pairs((var_225_0:getActivitiesByType(ActivityConst.ACTIVITY_TYPE_SHAKE_BEADS))) do
						if iter_225_1 and not iter_225_1:isEnd() and arg_212_0.id == iter_225_1:getConfig("config_id") then
							iter_225_1.data1 = iter_225_1.data1 + arg_212_0.count

							var_225_0:updateActivity(iter_225_1)
						end
					end
				end,
				[17] = function()
					local var_226_0 = getProxy(ActivityProxy)
					local var_226_1 = var_226_0:getActivityById(arg_212_0:getConfig("link_id"))

					if not var_226_1 or var_226_1:isEnd() then
						return
					end

					var_226_1.data1 = 2

					var_226_0:updateActivity(var_226_1)
				end,
				[20] = function()
					local var_227_0 = getProxy(BagProxy)
					local var_227_1 = math.min(pg.gameset.urpt_chapter_max.description[2] - var_227_0:GetLimitCntById(pg.gameset.urpt_chapter_max.description[1]), arg_212_0.count)

					if var_227_1 > 0 then
						var_227_0:addItemById(pg.gameset.urpt_chapter_max.description[1], var_227_1)
						var_227_0:AddLimitCnt(pg.gameset.urpt_chapter_max.description[1], var_227_1)
					end
				end,
				[21] = function()
					local var_228_0 = getProxy(ActivityProxy)
					local var_228_1 = var_228_0:getActivityById(arg_212_0:getConfig("link_id"))

					if var_228_1 and not var_228_1:isEnd() then
						var_228_1.data2 = 1

						var_228_0:updateActivity(var_228_1)
					end
				end,
				[22] = function()
					local var_229_0 = getProxy(ActivityProxy)
					local var_229_1 = var_229_0:getActivityById(arg_212_0:getConfig("link_id"))

					if var_229_1 and not var_229_1:isEnd() then
						var_229_1.data1 = var_229_1.data1 + arg_212_0.count

						var_229_0:updateActivity(var_229_1)
					end
				end,
				[23] = function()
					local var_230_0 = (function()
						for iter_231_0, iter_231_1 in ipairs(pg.gameset.package_lv.description) do
							if arg_212_0.id == iter_231_1[1] then
								return iter_231_1[2]
							end
						end
					end)()

					assert(var_230_0)

					local var_230_1 = getProxy(PlayerProxy)
					local var_230_2 = var_230_1:getData()

					var_230_2:addExpToLevel(var_230_0)
					var_230_1:updatePlayer(var_230_2)
				end,
				[24] = function()
					local var_232_0 = getProxy(ActivityProxy):getActivityById((arg_212_0:getConfig("link_id")))

					if var_232_0 and not var_232_0:isEnd() and var_232_0:getConfig("type") == ActivityConst.ACTIVITY_TYPE_HOTSPRING then
						var_232_0.data2 = var_232_0.data2 + arg_212_0.count

						getProxy(ActivityProxy):updateActivity(var_232_0)
					end
				end,
				[25] = function()
					local var_233_0 = getProxy(ActivityProxy)
					local var_233_1 = var_233_0:getActivityByType(ActivityConst.ACTIVITY_TYPE_FIREWORK)

					if var_233_1 and not var_233_1:isEnd() then
						var_233_1.data1 = var_233_1.data1 - 1

						if not table.contains(var_233_1.data1_list, arg_212_0.id) then
							table.insert(var_233_1.data1_list, arg_212_0.id)
						end

						var_233_0:updateActivity(var_233_1)

						local var_233_2 = arg_212_0:getConfig("link_id")

						if var_233_2 > 0 then
							local var_233_3 = var_233_0:getActivityById(var_233_2)

							if var_233_3 and not var_233_3:isEnd() then
								var_233_3.data1 = var_233_3.data1 + 1

								var_233_0:updateActivity(var_233_3)
							end
						end
					end
				end,
				[26] = function()
					local var_234_0 = getProxy(ActivityProxy)
					local var_234_1 = Clone(var_234_0:getActivityByType(ActivityConst.ACTIVITY_TYPE_PT_CRUSING))

					if var_234_1 and not var_234_1:isEnd() then
						var_234_1.data1 = var_234_1.data1 + arg_212_0.count

						var_234_0:updateActivity(var_234_1)
					end
				end,
				[27] = function()
					local var_235_0 = getProxy(ActivityProxy)
					local var_235_1 = Clone(var_235_0:getActivityByType(ActivityConst.ACTIVITY_TYPE_TOWN))

					if var_235_1 and not var_235_1:isEnd() then
						var_235_1:AddExp(arg_212_0.count)
						var_235_0:updateActivity(var_235_1)
					end
				end,
				[28] = function()
					local var_236_0 = getProxy(ActivityProxy)
					local var_236_1 = Clone(var_236_0:getActivityByType(ActivityConst.ACTIVITY_TYPE_TOWN))

					if var_236_1 and not var_236_1:isEnd() then
						var_236_1:AddGold(arg_212_0.count)
						var_236_0:updateActivity(var_236_1)
					end
				end,
				[29] = function()
					local var_237_0 = getProxy(ActivityProxy)
					local var_237_1 = Clone(var_237_0:getActivityByType(ActivityConst.ACTIVITY_TYPE_PT_HEI5))

					if var_237_1 and not var_237_1:isEnd() then
						var_237_1.data1 = var_237_1.data1 + arg_212_0.count

						var_237_0:updateActivity(var_237_1)
					end
				end,
				[30] = function()
					local var_238_0 = getProxy(ActivityProxy):getActivityById((arg_212_0:getConfig("link_id")))

					if not var_238_0 or var_238_0:isEnd() then
						return
					end

					local var_238_1 = arg_212_0.count

					if var_238_0:IsLimitExpItem(arg_212_0.id) then
						var_238_1 = var_238_0:FilterExp(var_238_1)
						var_238_1 = getProxy(LoveLetterProxy):AddLoveLetterExp(var_238_0:GetTargetGroupId(), var_238_1)

						var_238_0:AddDailyProgress(var_238_1)
					else
						local var_238_2 = getProxy(LoveLetterProxy):AddLoveLetterExp(var_238_0:GetTargetGroupId(), var_238_1)
					end

					getProxy(ActivityProxy):updateActivity(var_238_0)
				end,
				[31] = function()
					getProxy(AuctionGameBaseProxy):AddGold(arg_212_0.count)
				end,
				[32] = function()
					getProxy(ChapterAutoProxy):AddTicketByItem(ChapterAutoTicket.TYPE.WORLD, arg_212_0)
				end,
				[33] = function()
					getProxy(ChapterAutoProxy):AddTicketByItem(ChapterAutoTicket.TYPE.TIME, arg_212_0)
				end,
				[34] = function()
					getProxy(ChapterAutoProxy):AddTicketByItem(ChapterAutoTicket.TYPE.MAIN, arg_212_0)
				end,
				[99] = function()
					return
				end,
				[100] = function()
					return
				end,
				[101] = function()
					local var_245_0 = getProxy(ActivityProxy):getActivityById((arg_212_0:getConfig("link_id")))

					if var_245_0 and not var_245_0:isEnd() then
						var_245_0.data1 = var_245_0.data1 + arg_212_0.count

						getProxy(ActivityProxy):updateActivity(var_245_0)
					end
				end,
				[102] = function()
					local var_246_0 = arg_212_0:getConfig("link_id")

					switch(pg.activity_template[var_246_0].type, {
						[ActivityConst.ACTIVITY_TYPE_CITY_REBUILD] = function()
							getProxy(CityRebuildProxy):AddPt(var_246_0, arg_212_0.count)
						end
					})
				end,
				[103] = function()
					local var_248_0 = getProxy(ActivityProxy):getActivityById((arg_212_0:getConfig("link_id")))

					if not var_248_0 or var_248_0:isEnd() then
						return
					end

					local var_248_1 = var_248_0:getConfig("type")

					switch(var_248_1, {
						[ActivityConst.ACTIVITY_TYPE_TOWN2] = function()
							local var_249_0 = getProxy(ActivityProxy)
							local var_249_1 = Clone(var_249_0:getActivityByType(ActivityConst.ACTIVITY_TYPE_TOWN2))

							if arg_212_0:getConfig("id") == pg.activity_town_2[var_249_1.id].bubble_drop[1][2] then
								var_249_1:AddGold(arg_212_0.count)
								var_249_1:AddAllGold(arg_212_0.count)
							else
								var_249_1:AddGold2(arg_212_0.count)
							end

							var_249_0:updateActivity(var_249_1)
						end,
						[ActivityConst.ACTIVITY_TYPE_MALL] = function()
							local var_250_0 = arg_212_0.id ~= var_248_0:getConfig("config_data")[1]

							if var_250_0 then
								var_248_0:AddStaff(arg_212_0.id, arg_212_0.count)
							else
								var_248_0:AddGold(arg_212_0.count)
							end

							getProxy(ActivityProxy):updateActivity(var_248_0)

							if var_250_0 then
								pg.m02:sendNotification(GAME.ACTIVITY_MALL_OP, {
									activity_id = var_248_0.id,
									cmd = ActivityMallOPCommand.CMD.GET_STAFF_DATA,
									arg1 = arg_212_0.count
								})
							end
						end,
						[ActivityConst.ACTIVITY_TYPE_REVERSE_PACMAN] = function()
							var_248_0:AddVitemNumber(arg_212_0.id, arg_212_0.count)
							getProxy(ActivityProxy):updateActivity(var_248_0)
						end,
						[ActivityConst.ACTIVITY_TYPE_PT_BUFF] = function()
							assert(var_248_0:getDataConfig("pt") == arg_212_0.id, "error drop id for pt_buff")

							if var_248_0:getDataConfig("type") == 8 then
								var_248_0.data1 = var_248_0.data1 + arg_212_0.count

								getProxy(ActivityProxy):updateActivity(var_248_0)
							end
						end,
						[ActivityConst.ACTIVITY_TYPE_PT_BUFF_MARK2] = function()
							assert(var_248_0:getDataConfig("pt") == arg_212_0.id, "error drop id for pt_buff_mark2")

							if var_248_0:getDataConfig("type") == 8 then
								var_248_0.data1 = var_248_0.data1 + arg_212_0.count
							end

							var_248_0.data4 = var_248_0.data4 + arg_212_0.count

							getProxy(ActivityProxy):UpdatePTRank({
								Drop.New({
									type = DROP_TYPE_VITEM,
									id = arg_212_0.id,
									count = arg_212_0.count
								})
							})
							getProxy(ActivityProxy):updateActivity(var_248_0)
						end
					}, function()
						assert(var_248_0 .. "对应" .. var_248_1 .. "错误")
					end)
				end,
				[104] = function()
					return
				end
			})
		end,
		[DROP_TYPE_EQUIPMENT_SKIN] = function(arg_256_0)
			getProxy(EquipmentProxy):addEquipmentSkin(arg_256_0.id, arg_256_0.count)
		end,
		[DROP_TYPE_OPERATION] = function(arg_257_0)
			local var_257_0 = getProxy(BayProxy)
			local var_257_1 = var_257_0:getShipById(arg_257_0.count)

			if var_257_1 then
				var_257_1:unlockActivityNpc(0)
				var_257_0:updateShip(var_257_1)
				getProxy(CollectionProxy):flushCollection(var_257_1)
			end
		end,
		[DROP_TYPE_WORLD_ITEM] = function(arg_258_0)
			nowWorld():GetInventoryProxy():AddItem(arg_258_0.id, arg_258_0.count)
		end,
		[DROP_TYPE_ICON_FRAME] = function(arg_259_0)
			local var_259_0 = IconFrame.New({
				id = arg_259_0.id
			})

			var_259_0:updateData({
				isNew = true,
				end_time = pg.TimeMgr.GetInstance():GetServerTime() + var_259_0:getConfig("time_second")
			})
			getProxy(AttireProxy):addAttireFrame(var_259_0)
			pg.ToastMgr.GetInstance():ShowToast(pg.ToastMgr.TYPE_ATTIRE, var_259_0)
		end,
		[DROP_TYPE_CHAT_FRAME] = function(arg_260_0)
			local var_260_0 = ChatFrame.New({
				id = arg_260_0.id
			})

			var_260_0:updateData({
				isNew = true,
				end_time = pg.TimeMgr.GetInstance():GetServerTime() + var_260_0:getConfig("time_second")
			})
			getProxy(AttireProxy):addAttireFrame(var_260_0)
			pg.ToastMgr.GetInstance():ShowToast(pg.ToastMgr.TYPE_ATTIRE, var_260_0)
		end,
		[DROP_TYPE_EMOJI] = function(arg_261_0)
			getProxy(EmojiProxy):addNewEmojiID(arg_261_0.id)
			pg.ToastMgr.GetInstance():ShowToast(pg.ToastMgr.TYPE_EMOJI, arg_261_0:getConfigTable())
		end,
		[DROP_TYPE_WORLD_COLLECTION] = function(arg_262_0)
			nowWorld():GetCollectionProxy():Unlock(arg_262_0.id)
		end,
		[DROP_TYPE_META_PT] = function(arg_263_0)
			getProxy(MetaCharacterProxy):getMetaProgressVOByID(arg_263_0.id):addPT(arg_263_0.count)
		end,
		[DROP_TYPE_SKIN_TIMELIMIT] = function(arg_264_0)
			local var_264_0 = getProxy(ShipSkinProxy)
			local var_264_1 = var_264_0:getSkinById(arg_264_0.id)

			if var_264_1 and var_264_1:isExpireType() then
				var_264_0:addSkin((ShipSkin.New({
					id = arg_264_0.id,
					end_time = arg_264_0.count + var_264_1.endTime
				})))
			elseif not var_264_1 then
				var_264_0:addSkin((ShipSkin.New({
					id = arg_264_0.id,
					end_time = arg_264_0.count + pg.TimeMgr.GetInstance():GetServerTime()
				})))
			end
		end,
		[DROP_TYPE_BUFF] = function(arg_265_0)
			assert(pg.benefit_buff_template[arg_265_0.id] and pg.benefit_buff_template[arg_265_0.id].act_id > 0, "should exist act id")

			local var_265_0 = getProxy(ActivityProxy):getActivityById(pg.benefit_buff_template[arg_265_0.id].act_id)

			if var_265_0 and not var_265_0:isEnd() then
				var_265_0:AddBuff(ActivityBuff.New(var_265_0.id, arg_265_0.id, pg.TimeMgr.GetInstance():GetServerTime() + pg.benefit_buff_template[arg_265_0.id].max_time))
				getProxy(ActivityProxy):updateActivity(var_265_0)
			end
		end,
		[DROP_TYPE_COMMANDER_CAT] = function(arg_266_0)
			return
		end,
		[DROP_TYPE_DORM3D_FURNITURE] = function(arg_267_0)
			getProxy(ApartmentProxy):ModifyRoom(arg_267_0:getConfig("room_id"), function(arg_268_0)
				arg_268_0:AddFurnitureByID(arg_267_0.id)
			end)
		end,
		[DROP_TYPE_DORM3D_GIFT] = function(arg_269_0)
			getProxy(ApartmentProxy):changeGiftCount(arg_269_0.id, arg_269_0.count)
		end,
		[DROP_TYPE_DORM3D_SKIN] = function(arg_270_0)
			getProxy(ApartmentProxy):ModifyApartment(arg_270_0:getConfig("ship_group"), function(arg_271_0)
				arg_271_0:addSkin(arg_270_0.id)
			end)
		end,
		[DROP_TYPE_LIVINGAREA_COVER] = function(arg_272_0)
			local var_272_0 = LivingAreaCover.New({
				isNew = true,
				unlock = true,
				id = arg_272_0.id
			})

			getProxy(LivingAreaCoverProxy):UpdateCover(var_272_0)
			pg.ToastMgr.GetInstance():ShowToast(pg.ToastMgr.TYPE_COVER, var_272_0)
			pg.m02:sendNotification(GAME.APARTMENT_TRACK, Dorm3dTrackCommand.BuildDataCover(arg_272_0.id, 1))
		end,
		[DROP_TYPE_COMBAT_UI_STYLE] = function(arg_273_0)
			local var_273_0 = pg.TimeMgr.GetInstance():GetServerTime()
			local var_273_1 = CombatUIStyle.New({
				id = arg_273_0.id
			})

			var_273_1:setUnlock()
			var_273_1:setNew()
			getProxy(AttireProxy):addAttireFrame(var_273_1)
			pg.ToastMgr.GetInstance():ShowToast(pg.ToastMgr.TYPE_COMBAT_UI, var_273_1)
		end,
		[DROP_TYPE_ISLAND_ITEM] = function(arg_274_0)
			local var_274_0 = getProxy(IslandProxy):GetIsland()

			if not var_274_0 then
				return
			end

			var_274_0:GetInventoryAgency():AddItem(IslandItem.New({
				id = arg_274_0.id,
				num = arg_274_0.count
			}))
		end,
		[DROP_TYPE_ACTIVITY_MEDAL] = function(arg_275_0)
			getProxy(PlayerProxy):getRawData():updateMedalList({
				{
					key = arg_275_0.id,
					value = pg.TimeMgr.GetInstance():GetServerTime()
				}
			})
		end,
		[DROP_TYPE_GALLERY] = function(arg_276_0)
			getProxy(AppreciateProxy):addPicIDToUnlockList(arg_276_0.id)
			getProxy(LoadingPicProxy):addGalleryDropNewID(arg_276_0.id)
		end,
		[DROP_TYPE_CG] = function(arg_277_0)
			local var_277_0 = getProxy(PlayerProxy)
			local var_277_1 = var_277_0:getRawData()

			var_277_1:AddCgChar(arg_277_0.id)
			var_277_0:updatePlayer(var_277_1)
		end
	}

	function Drop:AddItemDefault()
		if self.type > DROP_TYPE_USE_ACTIVITY_DROP then
			local var_278_0 = getProxy(ActivityProxy):getActivityById(pg.activity_drop_type[self.type].activity_id)

			if self.type == DROP_TYPE_RYZA_DROP then
				if var_278_0 and not var_278_0:isEnd() then
					var_278_0:AddItem(AtelierMaterial.New({
						configId = self.id,
						count = self.count
					}))
					getProxy(ActivityProxy):updateActivity(var_278_0)
				end
			elseif var_278_0 and not var_278_0:isEnd() then
				var_278_0:addVitemNumber(self.id, self.count)
				getProxy(ActivityProxy):updateActivity(var_278_0)
			end
		elseif self.type >= DROP_TYPE_ISLAND_ITEM and self.type <= DROP_TYPE_ISLAND_CARD_DIY then
			if not getProxy(IslandProxy):GetIsland() then
				return
			end

			local var_278_1 = {}

			table.insert(var_278_1, {
				type = self.type,
				id = self.id,
				number = self.count
			})
			IslandDropHelper.AddItems({
				drop_list = var_278_1
			})
		else
			print("can not handle this type>>" .. self.type)
		end
	end

	Drop.MsgboxIntroCase = {
		[DROP_TYPE_RESOURCE] = function(arg_279_0, arg_279_1, arg_279_2)
			setText(arg_279_2, arg_279_0:getConfig("display"))
		end,
		[DROP_TYPE_ITEM] = function(arg_280_0, arg_280_1, arg_280_2)
			local var_280_0 = arg_280_0:getConfig("display")

			if arg_280_0:getConfig("type") == Item.LOVE_LETTER_TYPE then
				var_280_0 = string.gsub(var_280_0, "$1", ShipGroup.getDefaultShipNameByGroupID(arg_280_0.extra))
			elseif arg_280_0:getConfig("combination_display") ~= nil then
				local var_280_1 = arg_280_0:getConfig("combination_display")

				if var_280_1 and #var_280_1 > 0 then
					var_280_0 = Item.StaticCombinationDisplay(var_280_1)
				end
			end

			setText(arg_280_2, SwitchSpecialChar(var_280_0, true))
		end,
		[DROP_TYPE_FURNITURE] = function(arg_281_0, arg_281_1, arg_281_2)
			setText(arg_281_2, arg_281_0:getConfig("describe"))
		end,
		[DROP_TYPE_SHIP] = function(arg_282_0, arg_282_1, arg_282_2)
			local var_282_0, var_282_1, var_282_2 = ShipWordHelper.GetWordAndCV(arg_282_0:getConfig("skin_id"), ShipWordHelper.WORD_TYPE_DROP, nil, PLATFORM_CODE ~= PLATFORM_US)

			setText(arg_282_2, var_282_2 or i18n("ship_drop_desc_default"))
		end,
		[DROP_TYPE_OPERATION] = function(arg_283_0, arg_283_1, arg_283_2)
			local var_283_0, var_283_1, var_283_2 = ShipWordHelper.GetWordAndCV(arg_283_0:getConfig("skin_id"), ShipWordHelper.WORD_TYPE_DROP, nil, PLATFORM_CODE ~= PLATFORM_US)

			setText(arg_283_2, var_283_2 or i18n("ship_drop_desc_default"))
		end,
		[DROP_TYPE_EQUIP] = function(arg_284_0, arg_284_1, arg_284_2)
			local var_284_0 = arg_284_1.name

			if not arg_284_1.name then
				var_284_0 = arg_284_0:getConfig("name")
				var_284_0 = var_284_0 or ""
			end

			setText(arg_284_2, var_284_0)
		end,
		[DROP_TYPE_STRATEGY] = function(arg_285_0, arg_285_1, arg_285_2)
			local var_285_0 = arg_285_0:getConfig("desc")

			for iter_285_0, iter_285_1 in ipairs({
				arg_285_0.count
			}) do
				var_285_0 = string.gsub(var_285_0, "$" .. iter_285_0, iter_285_1)
			end

			setText(arg_285_2, var_285_0)
		end,
		[DROP_TYPE_SKIN] = function(arg_286_0, arg_286_1, arg_286_2)
			setText(arg_286_2, arg_286_0:getConfig("desc"))
		end,
		[DROP_TYPE_SKIN_TIMELIMIT] = function(arg_287_0, arg_287_1, arg_287_2)
			setText(arg_287_2, arg_287_0:getConfig("desc"))
		end,
		[DROP_TYPE_EQUIPMENT_SKIN] = function(arg_288_0, arg_288_1, arg_288_2)
			setText(arg_288_2, arg_288_0:getConfig("desc") .. "\n\n" .. i18n("word_fit") .. ": " .. table.concat(_.map(arg_288_0:getConfig("equip_type"), function(arg_289_0)
				return EquipType.Type2Name2(arg_289_0)
			end), ","))
		end,
		[DROP_TYPE_VITEM] = function(arg_290_0, arg_290_1, arg_290_2)
			if arg_290_0:getConfig("virtual_type") == VIRTUAL_DROP_TYPE_SKIN_COUPON then
				setText(arg_290_2, arg_290_0:getConfig("display"))
			else
				setText(arg_290_2, arg_290_0:getConfig("display"))
			end
		end,
		[DROP_TYPE_WORLD_ITEM] = function(arg_291_0, arg_291_1, arg_291_2)
			setText(arg_291_2, arg_291_0:getConfig("display"))
		end,
		[DROP_TYPE_WORLD_COLLECTION] = function(arg_292_0, arg_292_1, arg_292_2, arg_292_3)
			local var_292_0 = WorldCollectionProxy.GetCollectionType(arg_292_0.id) == WorldCollectionProxy.WorldCollectionType.FILE and "file" or "record"

			setText(arg_292_2, i18n("world_" .. var_292_0 .. "_desc", arg_292_0:getConfig("name")))
			setText(arg_292_3, i18n("world_" .. var_292_0 .. "_name", arg_292_0:getConfig("name")))
		end,
		[DROP_TYPE_ICON_FRAME] = function(arg_293_0, arg_293_1, arg_293_2)
			setText(arg_293_2, (arg_293_0.desc or nil) and (arg_293_0.desc or arg_293_0:getConfig("desc")))
		end,
		[DROP_TYPE_CHAT_FRAME] = function(arg_294_0, arg_294_1, arg_294_2)
			setText(arg_294_2, arg_294_0:getConfig("desc"))
		end,
		[DROP_TYPE_EMOJI] = function(arg_295_0, arg_295_1, arg_295_2)
			setText(arg_295_2, arg_295_0:getConfig("item_desc"))
		end,
		[DROP_TYPE_LOVE_LETTER] = function(arg_296_0, arg_296_1, arg_296_2)
			setText(arg_296_2, SwitchSpecialChar(string.gsub(arg_296_0:getConfig("display"), "$1", ShipGroup.getDefaultShipNameByGroupID(arg_296_0.count)), true))
		end,
		[DROP_TYPE_META_PT] = function(arg_297_0, arg_297_1, arg_297_2)
			setText(arg_297_2, arg_297_0:getConfig("display"))
		end,
		[DROP_TYPE_BUFF] = function(arg_298_0, arg_298_1, arg_298_2)
			setText(arg_298_2, arg_298_0:getConfig("desc"))
		end,
		[DROP_TYPE_COMBAT_UI_STYLE] = function(arg_299_0, arg_299_1, arg_299_2)
			setText(arg_299_2, arg_299_0:getConfig("desc"))
		end,
		[DROP_TYPE_ACTIVITY_MEDAL] = function(arg_300_0, arg_300_1, arg_300_2)
			setText(arg_300_2, arg_300_0:getConfig("display"))
		end,
		[DROP_TYPE_GALLERY] = function(arg_301_0, arg_301_1, arg_301_2)
			setText(arg_301_2, arg_301_0:getConfig("illustrate"))
		end,
		[DROP_TYPE_LIVINGAREA_COVER] = function(arg_302_0, arg_302_1, arg_302_2)
			setText(arg_302_2, arg_302_0:getConfig("desc"))
		end,
		[DROP_TYPE_ISLAND_ITEM] = function(arg_303_0, arg_303_1, arg_303_2)
			setText(arg_303_2, arg_303_0:getConfig("desc"))
		end,
		[DROP_TYPE_ISLAND_ABILITY] = function(arg_304_0, arg_304_1, arg_304_2)
			setText(arg_304_2, "")
		end,
		[DROP_TYPE_ISLAND_INVITATION] = function(arg_305_0, arg_305_1, arg_305_2)
			setText(arg_305_2, arg_305_0.desc)
		end,
		[DROP_TYPE_ISLAND_FURNITURE] = function(arg_306_0, arg_306_1, arg_306_2)
			setText(arg_306_2, arg_306_0.desc)
		end,
		[DROP_TYPE_ISLAND_DRESS] = function(arg_307_0, arg_307_1, arg_307_2)
			setText(arg_307_2, arg_307_0.desc)
		end,
		[DROP_TYPE_ISLAND_SKIN] = function(arg_308_0, arg_308_1, arg_308_2)
			setText(arg_308_2, arg_308_0.desc)
		end
	}

	function Drop:MsgboxIntroDefault(arg_309_1, arg_309_2)
		if self.type > DROP_TYPE_USE_ACTIVITY_DROP then
			setText(arg_309_2, self:getConfig("display"))
		else
			setText(arg_309_2, (not self.desc or nil) and "")
		end
	end

	Drop.UpdateDropCase = {
		[DROP_TYPE_RESOURCE] = function(arg_310_0, arg_310_1, arg_310_2)
			if arg_310_0.id == PlayerConst.ResStoreGold or arg_310_0.id == PlayerConst.ResStoreOil then
				arg_310_2 = arg_310_2 or {}
				arg_310_2.frame = "frame_store"
			end

			updateItem(arg_310_1, Item.New({
				id = id2ItemId(arg_310_0.id)
			}), arg_310_2)
		end,
		[DROP_TYPE_ITEM] = function(arg_311_0, arg_311_1, arg_311_2)
			updateItem(arg_311_1, arg_311_0:getSubClass(), arg_311_2)
		end,
		[DROP_TYPE_EQUIP] = function(arg_312_0, arg_312_1, arg_312_2)
			updateEquipment(arg_312_1, arg_312_0:getSubClass(), arg_312_2)
		end,
		[DROP_TYPE_SHIP] = function(arg_313_0, arg_313_1, arg_313_2)
			updateShip(arg_313_1, arg_313_0.ship, arg_313_2)
		end,
		[DROP_TYPE_OPERATION] = function(arg_314_0, arg_314_1, arg_314_2)
			updateShip(arg_314_1, arg_314_0.ship, arg_314_2)
		end,
		[DROP_TYPE_FURNITURE] = function(arg_315_0, arg_315_1, arg_315_2)
			updateFurniture(arg_315_1, arg_315_0, arg_315_2)
		end,
		[DROP_TYPE_STRATEGY] = function(arg_316_0, arg_316_1, arg_316_2)
			arg_316_2.isWorldBuff = arg_316_0.isWorldBuff

			updateStrategy(arg_316_1, arg_316_0, arg_316_2)
		end,
		[DROP_TYPE_SKIN] = function(arg_317_0, arg_317_1, arg_317_2)
			arg_317_2.isSkin = true
			arg_317_2.isNew = arg_317_0.isNew

			updateShip(arg_317_1, Ship.New({
				configId = tonumber(arg_317_0:getConfig("ship_group") .. "1"),
				skin_id = arg_317_0.id
			}), arg_317_2)
		end,
		[DROP_TYPE_EQUIPMENT_SKIN] = function(arg_318_0, arg_318_1, arg_318_2)
			updateEquipmentSkin(arg_318_1, setmetatable({
				count = arg_318_0.count
			}, {
				__index = arg_318_0:getConfigTable()
			}), arg_318_2)
		end,
		[DROP_TYPE_VITEM] = function(arg_319_0, arg_319_1, arg_319_2)
			updateItem(arg_319_1, Item.New({
				id = arg_319_0.id
			}), arg_319_2)
		end,
		[DROP_TYPE_WORLD_ITEM] = function(arg_320_0, arg_320_1, arg_320_2)
			updateWorldItem(arg_320_1, WorldItem.New({
				id = arg_320_0.id
			}), arg_320_2)
		end,
		[DROP_TYPE_WORLD_COLLECTION] = function(arg_321_0, arg_321_1, arg_321_2)
			updateWorldCollection(arg_321_1, arg_321_0, arg_321_2)
		end,
		[DROP_TYPE_CHAT_FRAME] = function(arg_322_0, arg_322_1, arg_322_2)
			updateAttire(arg_322_1, AttireConst.TYPE_CHAT_FRAME, arg_322_0:getConfigTable(), arg_322_2)
		end,
		[DROP_TYPE_ICON_FRAME] = function(arg_323_0, arg_323_1, arg_323_2)
			updateAttire(arg_323_1, AttireConst.TYPE_ICON_FRAME, arg_323_0:getConfigTable(), arg_323_2)
		end,
		[DROP_TYPE_EMOJI] = function(arg_324_0, arg_324_1, arg_324_2)
			updateEmoji(arg_324_1, arg_324_0:getConfigTable(), arg_324_2)
		end,
		[DROP_TYPE_LOVE_LETTER] = function(arg_325_0, arg_325_1, arg_325_2)
			arg_325_2.count = 1

			updateItem(arg_325_1, arg_325_0:getSubClass(), arg_325_2)
		end,
		[DROP_TYPE_SPWEAPON] = function(arg_326_0, arg_326_1, arg_326_2)
			updateSpWeapon(arg_326_1, SpWeapon.New({
				id = arg_326_0.id
			}), arg_326_2)
		end,
		[DROP_TYPE_META_PT] = function(arg_327_0, arg_327_1, arg_327_2)
			updateItem(arg_327_1, Item.New({
				id = arg_327_0:getConfig("id")
			}), arg_327_2)
		end,
		[DROP_TYPE_SKIN_TIMELIMIT] = function(arg_328_0, arg_328_1, arg_328_2)
			arg_328_2.isSkin = true
			arg_328_2.isTimeLimit = true
			arg_328_2.count = 1

			updateShip(arg_328_1, Ship.New({
				configId = tonumber(arg_328_0:getConfig("ship_group") .. "1"),
				skin_id = arg_328_0.id
			}), arg_328_2)
		end,
		[DROP_TYPE_RYZA_DROP] = function(arg_329_0, arg_329_1, arg_329_2)
			AtelierMaterial.UpdateRyzaItem(arg_329_1, arg_329_0.item, arg_329_2)
		end,
		[DROP_TYPE_WORKBENCH_DROP] = function(arg_330_0, arg_330_1, arg_330_2)
			WorkBenchItem.UpdateDrop(arg_330_1, arg_330_0.item, arg_330_2)
		end,
		[DROP_TYPE_FEAST_DROP] = function(arg_331_0, arg_331_1, arg_331_2)
			WorkBenchItem.UpdateDrop(arg_331_1, WorkBenchItem.New({
				configId = arg_331_0.id,
				count = arg_331_0.count
			}), arg_331_2)
		end,
		[DROP_TYPE_BUFF] = function(arg_332_0, arg_332_1, arg_332_2)
			updateBuff(arg_332_1, arg_332_0.id, arg_332_2)
		end,
		[DROP_TYPE_COMMANDER_CAT] = function(arg_333_0, arg_333_1, arg_333_2)
			updateCommander(arg_333_1, arg_333_0, arg_333_2)
		end,
		[DROP_TYPE_LIVINGAREA_COVER] = function(arg_334_0, arg_334_1, arg_334_2)
			updateCover(arg_334_1, arg_334_0, arg_334_2)
		end,
		[DROP_TYPE_COMBAT_UI_STYLE] = function(arg_335_0, arg_335_1, arg_335_2)
			updateAttireCombatUI(arg_335_1, AttireConst.TYPE_ICON_FRAME, arg_335_0:getConfigTable(), arg_335_2)
		end,
		[DROP_TYPE_ACTIVITY_MEDAL] = function(arg_336_0, arg_336_1, arg_336_2)
			updateActivityMedal(arg_336_1, arg_336_0:getConfigTable(), arg_336_2)
		end,
		[DROP_TYPE_GALLERY] = function(arg_337_0, arg_337_1, arg_337_2)
			updateGallery(arg_337_1, arg_337_0, arg_337_2)
		end
	}

	function Drop.UpdateDropDefault(arg_338_0, arg_338_1, arg_338_2)
		updateDefaultIconTpl(arg_338_1, arg_338_0, arg_338_2)
	end

	Drop.UpdateCustomDropCase = {
		[DROP_TYPE_DORM3D_FURNITURE] = function(arg_339_0, arg_339_1, arg_339_2)
			updateDorm3dIcon(arg_339_1, arg_339_0, arg_339_2)
		end,
		[DROP_TYPE_DORM3D_GIFT] = function(arg_340_0, arg_340_1, arg_340_2)
			updateDorm3dIcon(arg_340_1, arg_340_0, arg_340_2)
		end,
		[DROP_TYPE_DORM3D_SKIN] = function(arg_341_0, arg_341_1, arg_341_2)
			updateDorm3dIcon(arg_341_1, arg_341_0, arg_341_2)
		end,
		[DROP_TYPE_ISLAND_ITEM] = function(arg_342_0, arg_342_1, arg_342_2)
			updateIslandItem(arg_342_1, arg_342_0, arg_342_2)
		end,
		[DROP_TYPE_ISLAND_ABILITY] = function(arg_343_0, arg_343_1, arg_343_2)
			updateIslandUnlock(arg_343_1, arg_343_0, arg_343_2)
		end,
		[DROP_TYPE_ISLAND_INVITATION] = function(arg_344_0, arg_344_1, arg_344_2)
			updateIslandInvitation(arg_344_1, arg_344_0, arg_344_2)
		end,
		[VIRTUAL_DROP_TYPE_ISLAND_SEASON_PT] = function(arg_345_0, arg_345_1, arg_345_2)
			updateIslandSeasonPt(arg_345_1, arg_345_0, arg_345_2)
		end,
		[DROP_TYPE_ISLAND_COLLECTION] = function(arg_346_0, arg_346_1, arg_346_2)
			updateIslandWatherCollect(arg_346_1, arg_346_0, arg_346_2)
		end,
		[DROP_TYPE_ISLAND_FURNITURE] = function(arg_347_0, arg_347_1, arg_347_2)
			updateIslandFurniture(arg_347_1, arg_347_0, arg_347_2)
		end,
		[DROP_TYPE_ISLAND_CARD_DIY] = function(arg_348_0, arg_348_1, arg_348_2)
			updateIslandCardDiy(arg_348_1, arg_348_0, arg_348_2)
		end,
		[DROP_TYPE_ISLAND_SPEEDUP_TICKET] = function(arg_349_0, arg_349_1, arg_349_2)
			updateIslandSpeedupTicket(arg_349_1, arg_349_0, arg_349_2)
		end,
		[DROP_TYPE_HOLIDAY_VILLA] = function(arg_350_0, arg_350_1, arg_350_2)
			updateItem(arg_350_1, Item.New({
				id = arg_350_0.id
			}), arg_350_2)
		end,
		[DROP_TYPE_ISLAND_SKIN] = function(arg_351_0, arg_351_1, arg_351_2)
			updateIslandSkin(arg_351_1, arg_351_0, arg_351_2)
		end,
		[DROP_TYPE_ISLAND_DRESS] = function(arg_352_0, arg_352_1, arg_352_2)
			updateIslandDress(arg_352_1, arg_352_0, arg_352_2)
		end
	}

	function Drop:UpdateCustomDropDefault(arg_353_1, arg_353_2)
		if arg_353_2.style == "dorm" then
			updateDorm3dIcon(arg_353_1, self, arg_353_2)
		elseif arg_353_2.style == "island" then
			updateIslandDefaultIconTpl(arg_353_1, self, arg_353_2)
		else
			warning(string.format("without dropType %d in updateCustomDrop", self.type))
		end
	end
end

function Drop:GetSkinCouponDesc(arg_354_1)
	local var_354_0 = arg_354_1:getConfig("display") .. i18n("shop_new_coupon_tip1")

	for iter_354_0, iter_354_1 in ipairs(pg.activity_event_shop_discount[arg_354_1:getConfig("link_id")].shop_list) do
		local var_354_2 = pg.ship_skin_template[pg.shop_template[iter_354_1].effect_args[1]]

		var_354_0 = var_354_0 .. i18n("shop_new_coupon_tip2", pg.ship_skin_template[pg.shop_template[iter_354_1].effect_args[1]].skin_type == ShipSkin.SKIN_TYPE_TB and NewEducateHelper.GetShipNameBySecId(NewEducateHelper.GetSecIdBySkinId(pg.shop_template[iter_354_1].effect_args[1])) or ShipGroup.getDefaultShipConfig(var_354_2.ship_group).name, var_354_2.name)
	end

	return var_354_0
end

function Drop:IsSkinCoupon(arg_355_1)
	return arg_355_1.type == DROP_TYPE_VITEM and arg_355_1:getConfig("virtual_type") == VIRTUAL_DROP_TYPE_SKIN_COUPON
end

return Drop
