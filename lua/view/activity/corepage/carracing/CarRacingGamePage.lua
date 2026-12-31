local CarRacingGamePage = class("CarRacingGamePage", import("view.activity.CorePage.CoreActivityPage"))
local var_0_1 = 91

function CarRacingGamePage:OnInit()
	self.mgHubData = getProxy(MiniGameProxy):GetHubByGameId(var_0_1)
	self.drops = pg.mini_game[var_0_1].simple_config_data.drop_ids
	self.totalTimes = #self.drops
	self.useTimes = self.mgHubData.usedtime
	self.gameTimes = self.mgHubData.count
end

function CarRacingGamePage:OnFirstFlush()
	self.highScoreText = findTF(self._tf, "ad/best_time/Text")
	self.btnRank = findTF(self._tf, "ad/rank_btn")
	self.bestTime = findTF(self._tf, "ad/best_time/Text")
	self.btnStart = findTF(self._tf, "ad/start_btn")

	onButton(self, self.btnRank, function()
		self:getRankData(var_0_1, function(arg_4_0)
			self:UpdateRankData(arg_4_0)
		end)
		self:PopRankUI(true)
	end, SFX_CANCEL)
	self:initRankUI()
	onButton(self, self.btnStart, function()
		pg.m02:sendNotification(GAME.GO_MINI_GAME, var_0_1)
	end, SFX_CANCEL)

	self.battleItems = {}
	self._tplBattleItem = findTF(self._tf, "ad/awards/Viewport/Content/item_tpl")

	setActive(self._tplBattleItem, false)

	for iter_2_0 = 1, 7 do
		local var_2_1 = tf(instantiate(self._tplBattleItem))

		var_2_1.name = "award_" .. iter_2_0

		setParent(var_2_1, findTF(self._tf, "ad/awards/Viewport/Content"))
		setText(findTF(var_2_1, "ad/desc"), "DAY" .. iter_2_0)

		local var_2_2 = findTF(var_2_1, "ad/iconMask/icon")
		local var_2_3 = {
			type = self.drops[iter_2_0][1],
			id = self.drops[iter_2_0][2],
			count = self.drops[iter_2_0][3]
		}

		updateDrop(var_2_2, var_2_3)
		onButton(self, var_2_2, function()
			self:emit(BaseUI.ON_DROP, var_2_3)
		end, SFX_PANEL)
		setActive(var_2_1, true)
		table.insert(self.battleItems, var_2_1)
	end
end

function CarRacingGamePage:OnUpdateFlush()
	self.mgHubData = getProxy(MiniGameProxy):GetHubByGameId(var_0_1)
	self.useTimes = self.mgHubData.usedtime
	self.gameTimes = self.mgHubData.count

	for iter_7_0 = 1, 7 do
		local var_7_0 = findTF(self.battleItems[iter_7_0], "ad/lock")
		local var_7_1 = findTF(self.battleItems[iter_7_0], "ad/got")

		setActive(var_7_0, false)
		setActive(var_7_1, false)

		if iter_7_0 <= self.useTimes then
			setActive(var_7_1, true)
		elseif iter_7_0 == self.useTimes + 1 and self.gameTimes >= 1 then
			-- block empty
		elseif iter_7_0 > self.useTimes and iter_7_0 <= self.useTimes + self.gameTimes then
			-- block empty
		else
			setActive(var_7_0, true)
		end
	end

	setText(self.highScoreText, CarRacingGameHelper.GetTimeHHMM(CarRacingGameHelper.GetBestTime()))
end

function CarRacingGamePage:OnShowFlush()
	if self.battleItems then
		self:OnUpdateFlush()
	end
end

function CarRacingGamePage:setChildVisible(arg_9_1, arg_9_2)
	for iter_9_0 = 1, arg_9_1.childCount do
		setActive(arg_9_1:GetChild(iter_9_0 - 1), arg_9_2)
	end
end

function CarRacingGamePage:initRankUI()
	self.rankUI = findTF(self._tf, "pop/RankUI")

	self:PopRankUI(false)

	self._rankImg = findTF(self.rankUI, "ad/img")
	self._rankBtnClose = findTF(self.rankUI, "ad/btnClose")
	self._rankContent = findTF(self.rankUI, "ad/list/content")
	self._rankItemTpl = findTF(self.rankUI, "ad/list/content/itemTpl")
	self._rankEmpty = findTF(self.rankUI, "ad/empty")
	self._rankDesc = findTF(self.rankUI, "ad/desc")
	self._rankItems = {}

	setActive(self._rankItemTpl, false)
	onButton(self._event, findTF(self.rankUI, "ad/close"), function()
		self:PopRankUI(false)
	end, SFX_CANCEL)
	onButton(self._event, self._rankBtnClose, function()
		self:PopRankUI(false)
	end, SFX_CANCEL)
	setText(self._rankDesc, i18n("carracing_minigame_ranktip"))
	setText(findTF(self.rankUI, "ad/bg/bg_high/rank_text"), i18n("carracing_minigame_ranktext"))
	setText(findTF(self.rankUI, "ad/bg/bg_high/time_text"), i18n("carracing_minigame_timetext"))
end

function CarRacingGamePage:PopRankUI(arg_13_1)
	if arg_13_1 == true then
		pg.UIMgr.GetInstance():BlurPanel(self.rankUI)
	elseif arg_13_1 == false then
		pg.UIMgr.GetInstance():UnOverlayPanel(self.rankUI)
	end

	setActive(self.rankUI, arg_13_1)
end

function CarRacingGamePage:getRankData(arg_14_1, arg_14_2)
	pg.m02:sendNotification(GAME.MINI_GAME_FRIEND_RANK, {
		id = arg_14_1,
		callback = function(self)
			local var_15_0 = {}

			for iter_15_0 = 1, #self do
				local var_15_1 = {}

				for iter_15_1, iter_15_2 in pairs(self[iter_15_0]) do
					var_15_1[iter_15_1] = iter_15_2
				end

				table.insert(var_15_0, var_15_1)
			end

			table.sort(var_15_0, function(arg_16_0, arg_16_1)
				if arg_16_0.score ~= arg_16_1.score then
					return arg_16_0.score > arg_16_1.score
				elseif arg_16_0.time_data ~= arg_16_1.time_data then
					return arg_16_0.time_data > arg_16_1.time_data
				else
					return arg_16_0.player_id < arg_16_1.player_id
				end
			end)

			if arg_14_2 then
				arg_14_2(var_15_0)
			end
		end
	})
end

function CarRacingGamePage:UpdateRankData(arg_17_1)
	for iter_17_0 = 1, #arg_17_1 do
		if iter_17_0 > #self._rankItems then
			local var_17_1 = tf(instantiate(self._rankItemTpl))

			setActive(var_17_1, false)
			setParent(var_17_1, self._rankContent)
			table.insert(self._rankItems, var_17_1)
		end

		local var_17_2 = self._rankItems[iter_17_0]

		self:SetRankItemData(self._rankItems[iter_17_0], arg_17_1[iter_17_0], iter_17_0)
		setActive(var_17_2, true)
	end

	for iter_17_1 = #arg_17_1 + 1, #self._rankItems do
		setActive(self._rankItems[iter_17_1], false)
	end

	setActive(self._rankEmpty, #arg_17_1 == 0)
	setActive(self._rankImg, #arg_17_1 > 0)
end

function CarRacingGamePage:SetRankItemData(arg_18_1, arg_18_2, arg_18_3)
	local var_18_1 = arg_18_2.score
	local var_18_3 = getProxy(PlayerProxy):isSelf(arg_18_2.player_id)

	setText(findTF(arg_18_1, "nameText"), arg_18_2.name)
	self:setChildVisible(findTF(arg_18_1, "bg"), false)
	self:setChildVisible(findTF(arg_18_1, "rank"), false)

	if arg_18_3 <= 3 then
		setActive(findTF(arg_18_1, "bg/" .. arg_18_3), true)
		setActive(findTF(arg_18_1, "rank/" .. arg_18_3), true)
	elseif var_18_3 then
		setActive(findTF(arg_18_1, "bg/me"), true)
		setActive(findTF(arg_18_1, "rank/count"), true)
	else
		setActive(findTF(arg_18_1, "bg/other"), true)
		setActive(findTF(arg_18_1, "rank/count"), true)
	end

	setText(findTF(arg_18_1, "rank/count"), tostring(arg_18_3))
	setText(findTF(arg_18_1, "time"), CarRacingGameHelper.GetTimeHHMM((CarRacingGameHelper.ScoreToTime(var_18_1))))
	setActive(findTF(arg_18_1, "imgMy"), var_18_3)
	setText(findTF(arg_18_1, "imgMy/Text"), i18n("carracing_minigame_own_rank"))
end

function CarRacingGamePage:willExit()
	return
end

return CarRacingGamePage
