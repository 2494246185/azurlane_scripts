local BossRushVeritasAcademyBattleResultLayer = class("BossRushVeritasAcademyBattleResultLayer", import("view.activity.BossRush.EscapeManor.BossRushEscapeManorBattleResultLayer"))

function BossRushVeritasAcademyBattleResultLayer:getUIName()
	return "BattleResultBossRushVeritasAcademyEXUI"
end

function BossRushVeritasAcademyBattleResultLayer:didEnter()
	pg.UIMgr.GetInstance():BlurPanel(self._tf)

	local var_2_0 = self.contextData.seriesData

	onButton(self, self._tf:Find("Confirm"), function()
		self:emit(BossRushBattleResultMediator.ON_SETTLE)
	end, SFX_PANEL)
	setText(self._tf:Find("Confirm/Text"), i18n("battle_result_confirm"))

	local var_2_1 = var_2_0 and var_2_0:GetFinalResults() or {}
	local var_2_2 = var_2_0 and var_2_0:GetEXScores()
	local var_2_3 = 0

	self.retPaintings = {}

	_.each(_.range(#var_2_2), function(arg_4_0)
		local var_4_0 = self._tf:Find("Paintings"):GetChild(arg_4_0 - 1)
		local var_4_1 = var_4_0:Find("content/text")
		local var_4_2 = var_4_0:Find("content/desc")
		local var_4_3 = var_4_0:Find("mask/painting")

		setActive(var_4_0, arg_4_0 <= #var_2_2)

		if arg_4_0 > #var_2_2 then
			return
		end

		setText(var_4_1, var_2_2[arg_4_0])
		setText(var_4_2, i18n("series_enemy_score") .. " ")

		var_2_3 = var_2_3 + var_2_2[arg_4_0]

		local var_4_4, var_4_5 = (function()
			local var_5_0 = var_2_1[arg_4_0]

			if not var_2_1[arg_4_0] then
				return
			end

			local var_5_1 = (function()
				if var_5_0.mvp ~= 0 then
					return var_5_0.mvp
				end

				return (var_5_0.newShips[1] or nil) and (var_5_0.newShips[1].id or nil)
			end)()

			if not var_5_1 then
				return
			end

			local var_5_2 = getProxy(BayProxy):RawGetShipById(var_5_1)

			if not var_5_2 then
				return
			end

			return var_5_2:getPainting(), var_5_2
		end)()

		var_4_4 = var_4_4 or "changdao"

		self:setPainting(var_4_3, var_4_4, var_4_5)
		table.insert(self.retPaintings, {
			var_4_3,
			var_4_4
		})
	end)
	setText(self._tf:Find("TotalScore/Text"), var_2_3)
	self:loadUI()
end

function BossRushVeritasAcademyBattleResultLayer:setPainting(arg_7_1, arg_7_2, arg_7_3, arg_7_4)
	self._loader:GetPaintingPrefab({
		arg_7_1,
		arg_7_2,
		"biandui",
		[6] = arg_7_3 and {
			skinID = arg_7_3:getSkinId()
		}
	}, true, arg_7_4)
end

return BossRushVeritasAcademyBattleResultLayer
