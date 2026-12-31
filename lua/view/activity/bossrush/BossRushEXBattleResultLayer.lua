local BossRushEXBattleResultLayer = class("BossRushEXBattleResultLayer", import("view.base.BaseUI"))

function BossRushEXBattleResultLayer:getUIName()
	return "BattleResultBossRushEXUI"
end

function BossRushEXBattleResultLayer:init()
	setText(self._tf:Find("TotalScore/Desc"), i18n("series_enemy_total_score"))
end

function BossRushEXBattleResultLayer:didEnter()
	pg.UIMgr.GetInstance():BlurPanel(self._tf)

	local var_3_0 = self.contextData.seriesData

	onButton(self, self._tf:Find("Confirm"), function()
		self:emit(BossRushBattleResultMediator.ON_SETTLE)
	end, SFX_PANEL)

	local var_3_1 = var_3_0 and var_3_0:GetFinalResults() or {}
	local var_3_2 = var_3_0 and var_3_0:GetEXScores()
	local var_3_3 = 0

	self.retPaintings = {}

	_.each(_.range(#var_3_2), function(arg_5_0)
		local var_5_0 = self._tf:Find("List"):GetChild(arg_5_0 - 1)
		local var_5_1 = self._tf:Find("Paintings"):GetChild(arg_5_0 - 1)
		local var_5_2 = var_5_0:Find("content/text")
		local var_5_3 = var_5_0:Find("content/desc")
		local var_5_4 = var_5_1:Find("mask/painting")

		setActive(var_5_0, arg_5_0 <= #var_3_2)
		setActive(var_5_1, arg_5_0 <= #var_3_2)

		if arg_5_0 > #var_3_2 then
			return
		end

		setText(var_5_2, var_3_2[arg_5_0])
		setText(var_5_3, i18n("series_enemy_score") .. " ")

		var_3_3 = var_3_3 + var_3_2[arg_5_0]

		local var_5_5 = (function()
			local var_6_0 = var_3_1[arg_5_0]

			if not var_3_1[arg_5_0] then
				return
			end

			local var_6_1 = (function()
				if var_6_0.mvp ~= 0 then
					return var_6_0.mvp
				end

				return (var_6_0.newShips[1] or nil) and (var_6_0.newShips[1].id or nil)
			end)()

			if not var_6_1 then
				return
			end

			local var_6_2 = getProxy(BayProxy):RawGetShipById(var_6_1)

			if not var_6_2 then
				return
			end

			return var_6_2:getPainting()
		end)() or "changdao"

		self:setPainting(var_5_4, var_5_5)
		table.insert(self.retPaintings, {
			var_5_4,
			var_5_5
		})
	end)
	setText(self._tf:Find("TotalScore/Text"), var_3_3)
	self:loadUI()
end

function BossRushEXBattleResultLayer:shareEx()
	return
end

function BossRushEXBattleResultLayer:setPainting(arg_9_1, arg_9_2, arg_9_3)
	self._loader:GetPaintingPrefab({
		arg_9_1,
		arg_9_2,
		"biandui"
	}, true, arg_9_3)
end

function BossRushEXBattleResultLayer:onBackPressed()
	triggerButton(self._tf:Find("Confirm"))
end

function BossRushEXBattleResultLayer:willExit()
	pg.UIMgr.GetInstance():UnOverlayPanel(self._tf)
end

function BossRushEXBattleResultLayer:loadUI()
	self._loader:GetPrefab("ui/ShareUI", "", false, function(arg_13_0)
		setParent(arg_13_0.transform, self._tf)

		local var_13_0 = arg_13_0.transform:Find("deck")

		setActive(arg_13_0.transform:Find("panel"), false)
		setActive(arg_13_0.transform:Find("panel_pink"), false)
		GetComponent(arg_13_0.transform:Find("deck/logo"), "Image"):SetNativeSize()

		local var_13_1 = pg.share_template[pg.ShareMgr.TypeBossRushEX]

		assert(pg.share_template[pg.ShareMgr.TypeBossRushEX], "share_template not exist: " .. pg.ShareMgr.TypeBossRushEX)

		local var_13_2 = getProxy(PlayerProxy)
		local var_13_3 = var_13_2:getRawData()
		local var_13_4 = getProxy(UserProxy):getRawData()
		local var_13_5 = getProxy(ServerProxy).getRawData(var_13_2)[(var_13_4 or nil) and (var_13_4.server or 0)]
		local var_13_6

		if var_13_3 then
			var_13_6 = var_13_3.name or ""

			local var_13_7

			if var_13_5 then
				var_13_7 = var_13_5.name or ""
			end
		end

		local var_13_8 = pg.ShareMgr.ANCHORS_TYPE[var_13_1.deck] or {
			0.5,
			0.5,
			0.5,
			0.5
		}

		var_13_0.anchorMin = Vector2(var_13_8[1], var_13_8[2])
		var_13_0.anchorMax = Vector2(var_13_8[3], var_13_8[4])

		setText(var_13_0:Find("name/value"), var_13_6)
		setText(var_13_0:Find("server/value"), var_13_7)
		setText(var_13_0:Find("lv/value"), var_13_3.level)

		if PLATFORM_CODE == PLATFORM_CHT or PLATFORM_CODE == PLATFORM_CH then
			setActive(var_13_0:Find("code_bg"), true)
		else
			setActive(var_13_0:Find("code_bg"), false)
		end

		var_13_0.anchoredPosition3D = Vector3(var_13_1.qrcode_location[1], var_13_1.qrcode_location[2], -100)
		var_13_0.anchoredPosition = Vector2(var_13_1.qrcode_location[1], var_13_1.qrcode_location[2])
	end)
end

return BossRushEXBattleResultLayer
