local PileGameView = class("PileGameView")

function PileGameView:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function PileGameView:Ctor(arg_2_1)
	self.controller = arg_2_1
end

function PileGameView:SetUI(arg_3_1)
	pg.DelegateInfo.New(self)

	self._go = arg_3_1
	self._tf = tf(arg_3_1)
	self.bg = self._tf:Find("AD")
	self.curtainTF = self._tf:Find("AD/curtain")
	self.countDown = self.curtainTF:Find("Text"):GetComponent(typeof(Text))
	self.itemTpl = self._tf:Find("AD/item")
	self.groundTpl = self._tf:Find("AD/ground")
	self.gameContainer = self._tf:Find("AD/game")
	self.itemsContainer = self._tf:Find("AD/game/items")
	self.scoreTxt = self._tf:Find("AD/score_panel/Text"):GetComponent(typeof(Text))
	self.heats = {
		self._tf:Find("AD/score_panel/heart1"),
		self._tf:Find("AD/score_panel/heart2"),
		self._tf:Find("AD/score_panel/heart3")
	}
	self.manjuuAnim = self._tf:Find("AD/npc/manjuu"):GetComponent(typeof(Animator))
	self.anikiAnim = self._tf:Find("AD/npc/aniki"):GetComponent(typeof(Animator))
	self.manjuuPilot = self._tf:Find("AD/npc/manjuu_pilot")
	self.backBtn = self._tf:Find("AD/back")
	self.exitPanel = self._tf:Find("AD/exit_panel")
	self.exitPanelConfirmBtn = self.exitPanel:Find("frame/confirm")
	self.exitPanelCancelBtn = self.exitPanel:Find("frame/cancel")
	self.resultPanel = self._tf:Find("AD/result")
	self.endGameBtn = self.resultPanel:Find("frame/endGame")
	self.finalScoreTxt = self.resultPanel:Find("frame/score/Text"):GetComponent(typeof(Text))
	self.highestScoreText = self.resultPanel:Find("frame/highestscore/Text"):GetComponent(typeof(Text))
	self.itemIndexTF = self._tf:Find("AD/score_panel/index/target")
	self.overviewPanel = self._tf:Find("overview")
	self.startBtn = self._tf:Find("overview/start")
	self.helpBtn = self._tf:Find("overview/help")
	self.deathLine = self._tf:Find("death_line")
	self.safeLine = self._tf:Find("safe_line")
	self.itemCollider = self._tf:Find("item_collider")
	self.items = {}
	self.itemRequests = {}
	self.bgMgr = PileGameBgMgr.New(self._tf:Find("AD/bgs"))
end

function PileGameView:OnEnterGame(arg_4_1)
	self.viewData = arg_4_1

	if self.viewData.tip then
		self.gameHelpTip = self.viewData.tip or nil
	end

	setActive(self.overviewPanel, true)
	setActive(self.bg, false)
	onButton(self, self.startBtn, function()
		self.controller:StartGame()
	end, SFX_PANEL)
	onButton(self, self.helpBtn, function()
		local var_6_0 = {
			type = MSGBOX_TYPE_HELP
		}

		var_6_0.helps = self.gameHelpTip or pg.gametip.pile_game_notice.tip

		pg.MsgboxMgr.GetInstance():ShowMsgBox(var_6_0)
	end, SFX_PANEL)
	onButton(self, self.backBtn, function()
		self:ShowExitMsg()
	end, SFX_PANEL)
end

function PileGameView:ShowExitMsg()
	pg.UIMgr.GetInstance():BlurPanel(self.exitPanel)
	setActive(self.exitPanel, true)

	local function var_8_0()
		setActive(self.exitPanel, false)
		pg.UIMgr.GetInstance():UnOverlayPanel(self.exitPanel, self.bg)
	end

	onButton(self, self.exitPanelCancelBtn, var_8_0, SFX_PANEL)
	onButton(self, self.exitPanelConfirmBtn, function()
		var_8_0()
		self.controller:OnEndGame(false)
	end, SFX_PANEL)
end

function PileGameView:DoCurtain(arg_11_1)
	seriesAsync({
		function(arg_12_0)
			self.bgMgr:Init(arg_12_0)
		end,
		function(arg_13_0)
			setActive(self.overviewPanel, false)
			setActive(self.bg, true)
			setActive(self.curtainTF, true)
			setAnchoredPosition(self.anikiAnim.gameObject, {
				x = -177,
				y = 158
			})

			local var_13_0 = 4

			self.timer = Timer.New(function()
				var_13_0 = var_13_0 - 1

				if var_13_0 == 3 then
					pg.CriMgr.GetInstance():PlaySoundEffect_V3(SFX_STEP_PILE_COUNTDOWN)
				end

				self.countDown.text = var_13_0

				if var_13_0 == 0 then
					setActive(self.curtainTF, false)
					arg_13_0()
				end
			end, 1, 4)

			self.timer:Start()
			self.timer.func()
		end
	}, arg_11_1)
end

function PileGameView:UpdateScore(arg_15_1, arg_15_2)
	self.scoreTxt.text = arg_15_1

	local var_15_0 = false

	if arg_15_1 > 0 and arg_15_1 % PileGameConst.LEVEL_TO_HAPPY_ANIM == 0 then
		self.manjuuAnim:SetTrigger("happy")
		self.anikiAnim:SetTrigger("nice")

		var_15_0 = true
	end

	local var_15_1 = self.items[arg_15_2]

	if self.items[arg_15_2] and var_15_0 then
		var_15_1:Find("anim"):GetComponent(typeof(Animator)):SetTrigger("win")
	elseif var_15_1 then
		var_15_1:Find("anim"):GetComponent(typeof(Animator)):SetTrigger("idle")
	end

	if arg_15_2 then
		self.itemIndexTF.localPosition = Vector3(arg_15_2.position.x / PileGameConst.RATIO, 0, 0)

		pg.CriMgr.GetInstance():PlaySoundEffect_V3(SFX_STEP_PILE_SUCCESS)
	end
end

function PileGameView:UpdateFailedCnt(arg_16_1, arg_16_2, arg_16_3, arg_16_4)
	for iter_16_0, iter_16_1 in ipairs(self.heats) do
		setActive(iter_16_1, arg_16_2 < iter_16_0)
	end

	if arg_16_3 then
		self.anikiAnim:SetTrigger("miss")
		self.items[arg_16_4]:Find("anim"):GetComponent(typeof(Animator)):SetTrigger("miss")
	end
end

function PileGameView:AddPile(arg_17_1, arg_17_2, arg_17_3)
	self.itemRequests[arg_17_1] = self:GetLoader():GetPrefab("Stacks/" .. arg_17_1.gname, "", true, function(arg_18_0)
		local var_18_0 = tf(arg_18_0)

		SetParent(var_18_0, self.itemsContainer)

		var_18_0.sizeDelta = arg_17_1.sizeDelta
		var_18_0.pivot = arg_17_1.pivot
		go(var_18_0).name = arg_17_1.name .. "_" .. arg_17_1.gname
		self.items[arg_17_1] = var_18_0
		var_18_0.eulerAngles = Vector3(0, 0, 0)

		self:OnItemPositionChange(arg_17_1)
		setActive(var_18_0, not arg_17_2)

		if not arg_17_2 then
			var_18_0:Find("anim"):GetComponent(typeof(Animator)):SetTrigger("exit")
		end

		if PileGameConst.DEBUG then
			self:AddPileCollider(arg_17_1)
		end

		arg_17_3()
	end)
end

function PileGameView:OnStartDrop(arg_19_1, arg_19_2, arg_19_3)
	if arg_19_3 then
		self.manjuuAnim:SetBool("despair", PileGameController.DROP_AREA_WARN == arg_19_2)
	else
		self.manjuuAnim:SetTrigger("shock")
	end

	self.items[arg_19_1]:Find("anim"):GetComponent(typeof(Animator)):SetTrigger("drop")
end

function PileGameView:OnItemPositionChange(arg_20_1)
	if self.items[arg_20_1] then
		self.items[arg_20_1].localPosition = arg_20_1.position
	end
end

function PileGameView:OnItemPositionChangeWithAnim(arg_21_1, arg_21_2)
	if self.items[arg_21_1] then
		LeanTween.moveLocalY(go(self.items[arg_21_1]), arg_21_1.position.y, PileGameConst.SINK_TIME):setOnComplete(System.Action(arg_21_2))
	end
end

function PileGameView:OnItemIndexPositionChange(arg_22_1)
	local var_22_0 = arg_22_1.position.x

	self.prevPosition = self.prevPosition or self.manjuuPilot.localPosition.x

	local var_22_1 = 0
	local var_22_2 = 1

	if var_22_0 - self.prevPosition <= 0 then
		var_22_1 = var_22_0 + 140
		var_22_2 = -1
	else
		var_22_1 = var_22_0 - 140
	end

	self.manjuuPilot.localPosition = Vector3(var_22_1, arg_22_1.position.y + arg_22_1.sizeDelta.y + self.manjuuPilot.rect.height / 2, 0)
	self.manjuuPilot.localScale = Vector3(var_22_2, 1, 1)
	self.prevPosition = var_22_0
end

function PileGameView:OnExceedingTheHighestScore()
	self.manjuuAnim:SetTrigger("satisfied")
end

function PileGameView:DoSink(arg_24_1, arg_24_2)
	local var_24_0 = getAnchoredPosition(self.anikiAnim.gameObject)

	LeanTween.value(self.anikiAnim.gameObject, var_24_0.y, var_24_0.y - arg_24_1, PileGameConst.SINK_TIME):setOnUpdate(System.Action_float(function(arg_25_0)
		setAnchoredPosition(self.anikiAnim.gameObject, {
			y = arg_25_0
		})
	end)):setOnComplete(System.Action(arg_24_2))
	self.bgMgr:DoMove(arg_24_1)
end

function PileGameView:OnRemovePile(arg_26_1)
	if self.items[arg_26_1] then
		if PileGameConst.DEBUG then
			Destroy(self.items[arg_26_1]:Find("collider").gameObject)
		end

		self.items[arg_26_1]:Find("anim"):GetComponent(typeof(Animator)):SetTrigger("exit")

		self.items[arg_26_1].eulerAngles = Vector3(0, 0, 0)
		self.items[arg_26_1] = nil
	end

	if self.itemRequests[arg_26_1] then
		self:GetLoader():CancelRequest(self.itemRequests[arg_26_1])

		self.itemRequests[arg_26_1] = nil
	end
end

function PileGameView:PlaySpeAction(arg_27_1)
	if self.items[arg_27_1] then
		if arg_27_1.speActionCount == 0 then
			return
		end

		local var_27_0 = math.random(1, arg_27_1.speActionCount) - 1

		self.items[arg_27_1]:Find("anim"):GetComponent(typeof(Animator)):SetTrigger(var_27_0 == 0 and "spe" or "spe" .. var_27_0)
	end
end

function PileGameView:OnGameStart()
	onButton(self, self.bg, function()
		self.controller:Drop()
	end, SFX_PANEL)
end

function PileGameView:OnGameExited()
	setActive(self.overviewPanel, true)
	setActive(self.bg, false)

	self.itemsContainer.eulerAngles = Vector3(0, 0, 0)
	self.itemsContainer.pivot = Vector2(0.5, 0.5)

	self.bgMgr:Clear()

	if PileGameConst.DEBUG then
		Destroy(self.gameContainer:Find("ground").gameObject)
		Destroy(self.gameContainer:Find("deathLineR").gameObject)
		Destroy(self.gameContainer:Find("deathLineL").gameObject)
		Destroy(self.gameContainer:Find("safeLineL").gameObject)
		Destroy(self.gameContainer:Find("safeLineR").gameObject)
	end
end

function PileGameView:OnGameEnd(arg_31_1, arg_31_2)
	(function()
		pg.UIMgr.GetInstance():BlurPanel(self.resultPanel)
		setActive(self.resultPanel, true)
		onButton(self, self.endGameBtn, function()
			setActive(self.resultPanel, false)
			pg.UIMgr.GetInstance():UnOverlayPanel(self.resultPanel, self.bg)
			self.controller:ExitGame()
		end)

		self.finalScoreTxt.text = arg_31_1
		self.highestScoreText.text = arg_31_2
	end)()
end

function PileGameView:OnShake(arg_34_1)
	setAnchoredPosition(self.anikiAnim, {
		x = getAnchoredPosition(self.anikiAnim).x + arg_34_1
	})
end

function PileGameView:OnCollapse(arg_35_1, arg_35_2, arg_35_3)
	local function var_35_0(arg_36_0, arg_36_1, arg_36_2, arg_36_3)
		LeanTween.value(go(self.itemsContainer), arg_36_0, arg_36_1, arg_36_2):setOnUpdate(System.Action_float(function(arg_37_0)
			self.itemsContainer.eulerAngles = Vector3(0, 0, arg_37_0)
		end)):setOnComplete(System.Action(arg_36_3))
	end

	seriesAsync({
		function(arg_38_0)
			self.manjuuAnim:SetTrigger("shock")

			self.itemsContainer.pivot = Vector2(0.5 + arg_35_1 / self.itemsContainer.rect.width, 0)

			local var_38_0 = arg_35_2 == 1 and -35 or 35

			var_35_0(0, arg_35_2 == 1 and -35 or 35, 0.5, function()
				arg_38_0(var_38_0)
			end)
		end,
		function(arg_40_0, arg_40_1)
			local var_40_0 = {}
			local var_40_1 = _.values(self.items)

			table.sort(var_40_1, function(arg_41_0, arg_41_1)
				return arg_41_0.localPosition.y < arg_41_1.localPosition.y
			end)

			for iter_40_0, iter_40_1 in ipairs(var_40_1) do
				table.insert(var_40_0, function(arg_42_0)
					local var_42_0 = arg_35_2 == 1 and -90 or 90

					parallelAsync({
						function(arg_43_0)
							var_35_0(arg_40_1, var_42_0, 1, arg_43_0)
						end,
						function(arg_44_0)
							LeanTween.value(go(iter_40_1), 0, arg_35_2 == 1 and -356 or 356, 1):setOnUpdate(System.Action_float(function(arg_45_0)
								iter_40_1.eulerAngles = Vector3(0, 0, arg_45_0)
							end)):setOnComplete(System.Action(arg_44_0))
						end,
						function(arg_46_0)
							LeanTween.moveLocalY(go(iter_40_1), iter_40_1.localPosition.y + 50 * iter_40_0, 1):setOnComplete(System.Action(arg_46_0))
						end
					}, arg_42_0)
				end)
			end

			parallelAsync(var_40_0, arg_40_0)
		end
	}, arg_35_3)
end

function PileGameView:InitSup(arg_47_1)
	if PileGameConst.DEBUG then
		local var_47_0 = cloneTplTo(self.groundTpl, self.gameContainer, "ground")

		var_47_0.sizeDelta = arg_47_1.ground.sizeDelta
		var_47_0.pivot = arg_47_1.ground.pivot
		var_47_0.localPosition = arg_47_1.ground.position
		cloneTplTo(self.deathLine, self.gameContainer, "deathLineR").localPosition = Vector3(arg_47_1.deathLine.y, 0, 0)
		cloneTplTo(self.deathLine, self.gameContainer, "deathLineL").localPosition = Vector3(arg_47_1.deathLine.x, 0, 0)
		cloneTplTo(self.safeLine, self.gameContainer, "safeLineL").localPosition = Vector3(arg_47_1.safeLine.x, 0, 0)
		cloneTplTo(self.safeLine, self.gameContainer, "safeLineR").localPosition = Vector3(arg_47_1.safeLine.y, 0, 0)
	end
end

function PileGameView:AddPileCollider(arg_48_1)
	local var_48_0 = cloneTplTo(self.itemCollider, self.items[arg_48_1], "collider")

	var_48_0.localPosition = Vector3((0.5 - arg_48_1.pivot.x) * arg_48_1.sizeDelta.x + arg_48_1.collider.offset.x, (0.5 - arg_48_1.pivot.y) * arg_48_1.sizeDelta.y + arg_48_1.collider.offset.y, 0)
	var_48_0.sizeDelta = arg_48_1.collider.sizeDelta
end

function PileGameView:onBackPressed()
	if isActive(self.resultPanel) then
		setActive(self.resultPanel, false)
		pg.UIMgr.GetInstance():UnOverlayPanel(self.resultPanel, self.bg)
		self.controller:ExitGame()

		return true
	elseif isActive(self.exitPanel) then
		setActive(self.exitPanel, false)
		pg.UIMgr.GetInstance():UnOverlayPanel(self.exitPanel, self.bg)

		return true
	elseif isActive(self.bg) then
		self.controller:ExitGame()

		if self.timer then
			self.timer:Stop()

			self.timer = nil
		end

		return true
	end

	return false
end

function PileGameView:Dispose()
	pg.DelegateInfo.Dispose(self)

	if self.timer then
		self.timer:Stop()

		self.timer = nil
	end

	self.bgMgr:Clear()
end

return PileGameView
