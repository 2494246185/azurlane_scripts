local BossRushEscapeManorBattleResultLayer = class("BossRushEscapeManorBattleResultLayer", import("view.base.BaseUI"))

function BossRushEscapeManorBattleResultLayer:getUIName()
	return "BattleResultBossRushEscapeManorEXUI"
end

function BossRushEscapeManorBattleResultLayer:init()
	setText(self._tf:Find("TotalScore/Desc"), i18n("series_enemy_total_score"))
end

function BossRushEscapeManorBattleResultLayer:didEnter()
	pg.UIMgr.GetInstance():BlurPanel(self._tf)

	local var_3_0 = self.contextData.seriesData

	onButton(self, self._tf:Find("Confirm"), function()
		self:emit(BossRushBattleResultMediator.ON_SETTLE)
	end, SFX_PANEL)
	setText(self._tf:Find("Confirm/Text"), i18n("battle_result_confirm"))

	local var_3_1 = var_3_0 and var_3_0:GetFinalResults() or {}
	local var_3_2 = var_3_0 and var_3_0:GetEXScores()
	local var_3_3 = 0

	self.retPaintings = {}

	_.each(_.range(#var_3_2), function(arg_5_0)
		local var_5_0 = self._tf:Find("Paintings"):GetChild(arg_5_0 - 1)
		local var_5_1 = var_5_0:Find("content/text")
		local var_5_2 = var_5_0:Find("content/desc")
		local var_5_3 = var_5_0:Find("mask/painting")

		setActive(var_5_0, arg_5_0 <= #var_3_2)

		if arg_5_0 > #var_3_2 then
			return
		end

		setText(var_5_1, var_3_2[arg_5_0])
		setText(var_5_2, i18n("series_enemy_score") .. " ")

		var_3_3 = var_3_3 + var_3_2[arg_5_0]

		local var_5_4 = (function()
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

		self:setPainting(var_5_3, var_5_4)
		table.insert(self.retPaintings, {
			var_5_3,
			var_5_4
		})
	end)
	setText(self._tf:Find("TotalScore/Text"), var_3_3)
	self:loadUI()
end

function BossRushEscapeManorBattleResultLayer:setPainting(arg_8_1, arg_8_2, arg_8_3)
	self._loader:GetPaintingPrefab({
		arg_8_1,
		arg_8_2,
		"biandui"
	}, true, arg_8_3)
end

function BossRushEscapeManorBattleResultLayer:onBackPressed()
	triggerButton(self._tf:Find("Confirm"))
end

function BossRushEscapeManorBattleResultLayer:willExit()
	pg.UIMgr.GetInstance():UnOverlayPanel(self._tf)
end

function BossRushEscapeManorBattleResultLayer:loadUI()
	local var_11_0 = getProxy(PlayerProxy)
	local var_11_1 = var_11_0:getRawData()
	local var_11_2 = getProxy(UserProxy):getRawData()
	local var_11_3 = getProxy(ServerProxy).getRawData(var_11_0)[(var_11_2 or nil) and (var_11_2.server or 0)]
	local var_11_4

	if var_11_1 then
		var_11_4 = var_11_1.name or ""

		local var_11_5

		if var_11_3 then
			var_11_5 = var_11_3.name or ""
		end
	end

	local var_11_6 = self._tf:Find("share")

	setText(var_11_6:Find("name/value"), var_11_4)
	setText(var_11_6:Find("server"), i18n("zengke_series_serverinfo"))
	setText(var_11_6:Find("server/value"), var_11_5)
	setText(var_11_6:Find("lv/value"), var_11_1.level)
end

return BossRushEscapeManorBattleResultLayer
