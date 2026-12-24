local TowerClimbingMap = class("TowerClimbingMap")

function TowerClimbingMap:Ctor(arg_1_1, arg_1_2)
	self._tf = arg_1_1.gameView
	self.view = arg_1_1
	self.map = arg_1_2
end

function TowerClimbingMap:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function TowerClimbingMap:Init(arg_3_1)
	self.blocks = {}
	self.groundContainer = self._tf:Find("game")
	self.blockPlayCon = self.groundContainer:Find("block_play_con")

	setAnchoredPosition(self.blockPlayCon, {
		x = 0,
		y = 0
	})

	self.blockContainer = self.blockPlayCon:Find("blocks")
	self.hearts = {
		self._tf:Find("prints/score/hearts/1"),
		self._tf:Find("prints/score/hearts/2"),
		self._tf:Find("prints/score/hearts/3")
	}
	self.score = self._tf:Find("prints/score/Text"):GetComponent(typeof(Text))
	self.heartProgress = self._tf:Find("prints/score/progress")
	self.heartProgressTxt = self._tf:Find("prints/score/progress/Text"):GetComponent(typeof(Text))
	self.bg = TowerClimbBgMgr.New(self._tf:Find("bgs"))

	self.bg:Init(self.map.id, arg_3_1)

	self.npc = self._tf:Find("prints/npc")

	self:LoadEffect(self.map.id)

	self.tip = self._tf:Find("prints/tip")

	setActive(self.tip, false)

	self.requestDic = {}
	self.timers = {}
end

function TowerClimbingMap:LoadEffect(arg_4_1)
	if TowerClimbingGameSettings.MAPID2EFFECT[arg_4_1] then
		for iter_4_0, iter_4_1 in ipairs(TowerClimbingGameSettings.MAPID2EFFECT[arg_4_1]) do
			self:LoadSingleEffect(iter_4_1[1], iter_4_1[2])
		end
	end
end

function TowerClimbingMap:LoadSingleEffect(arg_5_1, arg_5_2, arg_5_3)
	self.requestDic[arg_5_1] = self:GetLoader():GetPrefab("ui/" .. arg_5_1, "", true, function(arg_6_0)
		arg_6_0.name = arg_5_1

		SetParent(arg_6_0, self.groundContainer)

		arg_6_0.transform.anchoredPosition3D = Vector3(arg_5_2[1], arg_5_2[2], -200)

		setActive(arg_6_0, true)
		existCall(arg_5_3, arg_6_0)
	end)
end

function TowerClimbingMap:ReturnEffect(arg_7_1)
	if TowerClimbingGameSettings.MAPID2EFFECT[arg_7_1] then
		for iter_7_0, iter_7_1 in ipairs(TowerClimbingGameSettings.MAPID2EFFECT[arg_7_1]) do
			if self.requestDic[iter_7_1[1]] then
				self:GetLoader():CancelRequest(self.requestDic[iter_7_1[1]])

				self.requestDic[iter_7_1[1]] = nil
			end
		end
	end
end

function TowerClimbingMap:OnReachAwardScore()
	if LOCK_TOWERCLIMBING_AWARD then
		return
	end

	if self.tipTimer then
		self.tipTimer:Stop()

		self.tipTimer = nil
	end

	setActive(self.tip, true)

	self.tipTimer = Timer.New(function()
		setActive(self.tip, false)
		self.tipTimer:Stop()

		self.tipTimer = nil
	end, 3, 1)

	self.tipTimer:Start()

	local var_8_0 = self.groundContainer:InverseTransformPoint(self.npc.position)
	local var_8_1 = self.groundContainer:InverseTransformPoint(self.player._tf.position)

	local function var_8_2()
		local function var_10_0()
			setActive(self.awardEffect1, true)

			self.awardTimer = Timer.New(function()
				setActive(self.awardEffect1, false)
			end, 2, 1)

			self.awardTimer:Start()
		end

		if not self.awardEffect1 then
			self:LoadSingleEffect(TowerClimbingGameSettings.AWARDEFFECT1, {
				var_8_0.x,
				var_8_0.y
			}, function(arg_13_0)
				self.awardEffect1 = arg_13_0

				var_10_0()
			end)
		else
			var_10_0()
		end
	end

	local function var_8_3()
		local var_14_0 = Vector3(var_8_0.x, var_8_1.y + 200, -200)
		local var_14_1 = {}

		table.insert(var_14_1, Vector3(var_8_1.x, var_8_1.y, -200))
		table.insert(var_14_1, var_14_0)
		table.insert(var_14_1, var_14_0)
		table.insert(var_14_1, Vector3(var_8_0.x, var_8_0.y, -200))

		self.awardEffect.transform.localPosition = Vector3(var_8_1.x, var_8_1.y, -200)

		setActive(self.awardEffect, true)
		LeanTween.moveLocal(self.awardEffect, var_14_1, 1):setOnComplete(System.Action(function()
			setActive(self.awardEffect, false)
			var_8_2()
		end))
	end

	if not self.awardEffect then
		self:LoadSingleEffect(TowerClimbingGameSettings.AWARDEFFECT, {
			var_8_1.x,
			var_8_1.y
		}, function(arg_16_0)
			self.awardEffect = arg_16_0

			var_8_3()
		end)
	else
		var_8_3()
	end
end

function TowerClimbingMap:GetFirstBlock()
	return self.blocks[1]
end

function TowerClimbingMap:GetHitBlock(arg_18_1)
	local var_18_0 = _.detect(self.blocks, function(arg_19_0)
		return arg_19_0.go == arg_18_1
	end)

	if var_18_0 then
		return var_18_0
	end
end

function TowerClimbingMap:OnCreateGround(arg_20_1, arg_20_2)
	self.ground = arg_20_1

	TowerClimbingResMgr.GetGround(arg_20_1.name, function(arg_21_0)
		self.groundGo = arg_21_0
		arg_21_0.name = "manjuu"

		SetParent(arg_21_0.transform, self.groundContainer)

		arg_21_0.transform.anchoredPosition = arg_20_1.position

		setActive(arg_21_0, true)
		arg_21_0:GetComponent("SpineAnimUI"):SetAction("normal", 0)
		setText(self.groundGo.transform:Find("Text"), "")
		arg_20_2()
	end)
end

function TowerClimbingMap:TranslateBlockPosition(arg_22_1)
	return self.blockContainer:InverseTransformVector(self.groundContainer:TransformVector(arg_22_1))
end

function TowerClimbingMap:OnCreateBlock(arg_23_1, arg_23_2)
	TowerClimbingResMgr.GetBlock(arg_23_1.type, function(arg_24_0)
		SetParent(arg_24_0, self.blockContainer)

		arg_24_0.transform.anchoredPosition = self:TranslateBlockPosition(arg_23_1.position)
		arg_24_0.name = TowerClimbingGameSettings.BLOCK_NAME

		setActive(arg_24_0, true)
		table.insert(self.blocks, {
			go = arg_24_0,
			block = arg_23_1,
			colliders = arg_24_0:GetComponentsInChildren(typeof(UnityEngine.Collider2D)):ToTable()
		})
		self:OnActiveBlock(arg_23_1)

		local var_24_0 = arg_24_0.transform:Find("firer")

		if var_24_0 then
			local var_24_1 = var_24_0:GetComponent(typeof(Animation))

			self.timers[arg_23_1.level] = Timer.New(function()
				var_24_1:Play("action")
			end, math.random(TowerClimbingGameSettings.FIRE_TIME[1], TowerClimbingGameSettings.FIRE_TIME[2]), -1)

			self.timers[arg_23_1.level]:Start()
		end

		arg_23_2()
	end)
end

function TowerClimbingMap:OnActiveBlock(arg_26_1)
	for iter_26_0, iter_26_1 in ipairs(_.detect(self.blocks, function(arg_27_0)
		return arg_27_0.block.level == arg_26_1.level
	end).colliders) do
		iter_26_1.enabled = arg_26_1.isActive
	end
end

function TowerClimbingMap:SinkHandler(arg_28_1, arg_28_2)
	LeanTween.value(self.blockPlayCon.gameObject, self.blockPlayCon.anchoredPosition.y, self.blockPlayCon.anchoredPosition.y - arg_28_1, 0.2):setOnUpdate(System.Action_float(function(arg_29_0)
		setAnchoredPosition(self.blockPlayCon, {
			y = arg_29_0
		})
	end)):setEase(LeanTweenType.easeOutQuad):setOnComplete(System.Action(arg_28_2))
end

function TowerClimbingMap:OnBlockDestory(arg_30_1)
	if self.timers[arg_30_1] then
		self.timers[arg_30_1]:Stop()

		self.timers[arg_30_1] = nil
	end

	local var_30_0 = _.detect(self.blocks, function(arg_31_0)
		return arg_31_0.block.level == arg_30_1
	end)

	TowerClimbingResMgr.ReturnBlock(var_30_0.block.type, var_30_0.go)
end

function TowerClimbingMap:OnSink(arg_32_1, arg_32_2)
	self.bg:DoMove(arg_32_1, arg_32_2)
	arg_32_2()
end

function TowerClimbingMap:OnPlayerLifeUpdate(arg_33_1)
	triggerToggle(self.hearts[3], arg_33_1 >= 3)
	triggerToggle(self.hearts[2], arg_33_1 >= 2)
	triggerToggle(self.hearts[1], arg_33_1 >= 1)

	self.heartProgressTxt.text = arg_33_1 .. "/" .. 3

	setFillAmount(self.heartProgress, arg_33_1 / 3)
end

function TowerClimbingMap:OnScoreUpdate(arg_34_1)
	self.score.text = arg_34_1
end

function TowerClimbingMap:OnCreatePlayer(arg_35_1, arg_35_2)
	self.player = TowerClimbingPlayer.New(self, arg_35_1)

	self.player:Init(arg_35_2)
end

function TowerClimbingMap:OnEnableStab(arg_36_1, arg_36_2)
	local var_36_0 = _.detect(self.blocks, function(arg_37_0)
		return arg_37_0.block.level == arg_36_1.level
	end)

	assert(var_36_0)

	local var_36_1 = var_36_0.go:GetComponent(typeof(UnityEngine.Collider2D))

	for iter_36_0, iter_36_1 in ipairs(var_36_0.colliders) do
		if iter_36_1 ~= var_36_1 then
			iter_36_1.enabled = arg_36_2
		end
	end
end

function TowerClimbingMap:OnEnableGround(arg_38_1)
	self.groundGo:GetComponent(typeof(UnityEngine.Collider2D)).enabled = arg_38_1
end

function TowerClimbingMap:GetPlayer()
	return self.player
end

function TowerClimbingMap:SendEvent(arg_40_1, ...)
	self.view.controller[arg_40_1](self.view.controller, unpack({
		...
	}))
end

function TowerClimbingMap:OnGroundRuning()
	self.groundGo:GetComponent("SpineAnimUI"):SetAction("up", 0)
end

function TowerClimbingMap:OnGroundPositionChange(arg_42_1)
	setAnchoredPosition(self.groundGo.transform, arg_42_1)
end

function TowerClimbingMap:OnGroundSleepTimeChange(arg_43_1)
	local var_43_0 = math.ceil(arg_43_1)

	if var_43_0 > 0 then
		setText(self.groundGo.transform:Find("Text"), var_43_0)
	else
		setText(self.groundGo.transform:Find("Text"), "")
	end
end

function TowerClimbingMap:Dispose()
	if self.awardTimer then
		self.awardTimer:Stop()

		self.awardTimer = nil
	end

	self.bg:Clear()

	if self.requestDic then
		for iter_44_0, iter_44_1 in pairs(self.requestDic) do
			self:GetLoader():CancelRequest(iter_44_1)
		end

		self.requestDic = nil
	end

	if self.tipTimer then
		self.tipTimer:Stop()
	end

	self.tipTimer = nil

	for iter_44_2, iter_44_3 in pairs(self.timers or {}) do
		iter_44_3:Stop()
	end

	self.timers = nil

	if self.player then
		self.player:Dispose()

		self.player = nil
	end

	if self.ground and not IsNil(self.groundGo) then
		TowerClimbingResMgr.ReturnGround(self.ground.name, self.groundGo)
	end

	if self.blocks then
		for iter_44_4, iter_44_5 in ipairs(self.blocks) do
			if not IsNil(iter_44_5.go) then
				TowerClimbingResMgr.ReturnBlock(iter_44_5.block.type, iter_44_5.go)
			end
		end

		self.blocks = nil
	end
end

return TowerClimbingMap
