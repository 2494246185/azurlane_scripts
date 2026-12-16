local BlackSunCollectPage = class("BlackSunCollectPage", import("view.activity.CorePage.ShadowCity.ShadowCityCollectPage"))

function BlackSunCollectPage:OnInit()
	BlackSunCollectPage.super.OnInit(self)

	self.msgBox = BlackSunCollectMsgBox.New(self._tf, self.event)
end

function BlackSunCollectPage:GetTogglesDropTypes()
	return {
		DROP_TYPE_SHIP,
		DROP_TYPE_EQUIPMENT_SKIN,
		{
			DROP_TYPE_FURNITURE,
			DROP_TYPE_VITEM,
			DROP_TYPE_ICON_FRAME
		}
	}
end

function BlackSunCollectPage:UpdatePage(arg_3_1)
	BlackSunCollectPage.super.super.UpdatePage(self, arg_3_1)
	setActive(self.itemPanel:Find("full_scroll_bar"), false)
end

function BlackSunCollectPage:OnUpdateItem(arg_4_1, arg_4_2)
	local var_4_0 = self.showDataList[arg_4_1 + 1]
	local var_4_1 = arg_4_2:Find("icon_mask/icon")
	local var_4_2 = {
		type = self.showDataList[arg_4_1 + 1].config.type,
		id = self.showDataList[arg_4_1 + 1].config.drop_id
	}

	updateDrop(var_4_1, var_4_2)
	onButton(self, var_4_1, function()
		self:OnClickItem(var_4_0)
	end, SFX_PANEL)
	changeToScrollText(arg_4_2:Find("name_mask/name"), Drop.New({
		type = var_4_0.config.type,
		id = var_4_0.config.drop_id
	}):getName())

	if var_4_2.type == DROP_TYPE_SHIP and var_4_2.id ~= 801101 then
		var_4_0.count = #getProxy(BayProxy):findShipsByGroup((Ship.getGroupIdByConfigId(var_4_0.config.drop_id)))

		setActive(arg_4_2:Find("got"), var_4_0.count >= 1)
	else
		setActive(arg_4_2:Find("got"), var_4_0.config.count > 0 and var_4_0.count >= var_4_0.config.count)
	end

	self:RefreshCountText(var_4_0, arg_4_2)

	GetOrAddComponent(arg_4_2:Find("owner"), typeof(CanvasGroup)).alpha = var_4_0.count > 0 and var_4_0.count >= var_4_0.config.count and 0.5 or 1

	setActive(arg_4_2:Find("new"), var_4_0.config.is_new == "1")
end

function BlackSunCollectPage:BuildDatas()
	self.dataList = {}

	for iter_6_0, iter_6_1 in ipairs(pg.activity_limit_item_guide.get_id_list_by_activity[self.activity.id] or {}) do
		local var_6_1 = {
			id = iter_6_1
		}

		var_6_1.config = self.guideConfig[var_6_1.id]
		var_6_1.count = self.activity:getKVPList(1, var_6_1.id)

		if var_6_1.config.count_storage == 1 then
			var_6_1.count = Drop.New({
				type = var_6_1.config.type,
				id = var_6_1.config.drop_id
			}):getOwnedCount()
		end

		if var_6_1.config.drop_id == 801101 then
			var_6_1.count = 0

			for iter_6_2, iter_6_3 in ipairs((getProxy(BayProxy):findShipsByGroup((Ship.getGroupIdByConfigId(var_6_1.config.drop_id))))) do
				if not iter_6_3:isActivityNpc() then
					var_6_1.count = var_6_1.count + 1
				end
			end
		end

		table.insert(self.dataList, var_6_1)
	end
end

return BlackSunCollectPage
