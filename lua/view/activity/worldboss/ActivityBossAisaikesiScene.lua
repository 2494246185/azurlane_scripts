local ActivityBossAisaikesiScene = class("ActivityBossAisaikesiScene", import(".ActivityBossSceneTemplate"))

ActivityBossAisaikesiScene.ASKSRemasterStage = 1201204

function ActivityBossAisaikesiScene:getUIName()
	return "ActivityBossAisaikesiUI"
end

function ActivityBossAisaikesiScene:didEnter()
	ActivityBossAisaikesiScene.super.didEnter(self)

	local var_2_0 = 0

	onButton(self, self.mainTF:Find("logo"), function()
		var_2_0 = var_2_0 + 1

		if var_2_0 >= 10 then
			self:RemasterSuffering()

			var_2_0 = 0

			return
		end

		pg.TipsMgr.GetInstance():ShowTips(10 - var_2_0)
	end)
end

function ActivityBossAisaikesiScene:UpdatePage()
	ActivityBossAisaikesiScene.super.UpdatePage(self)
end

function ActivityBossAisaikesiScene:EnterAnim()
	local function var_5_0()
		ActivityBossAisaikesiScene.super.EnterAnim(self)
		self._loader:GetPrefab("ui/ASKS_Loop", "", true, function(arg_7_0)
			setParent(arg_7_0, self.mainTF)
			setAnchoredPosition(arg_7_0, {
				x = -154.7,
				y = -120.9
			})
			tf(arg_7_0):SetAsFirstSibling()

			self.raidarAnim = arg_7_0

			setActive(arg_7_0, true)
		end)
	end

	if not self.contextData.showAni then
		var_5_0()

		return
	end

	self.contextData.showAni = nil

	local var_5_1 = self.mainTF:Find("logo")

	setActive(var_5_1, false)

	local var_5_2

	local function var_5_3()
		setActive(var_5_1, true)
		setActive(var_5_2, false)

		if self.requestAnim then
			self._loader:CancelRequest(self.requestAnim)

			self.requestAnim = nil
		end
	end

	self.requestAnim = self._loader:GetPrefab("ui/asks", "asks", true, function(arg_9_0)
		setParent(arg_9_0, self._tf)

		var_5_2 = arg_9_0

		local var_9_0
		local var_9_1 = arg_9_0:GetComponent("DftAniEvent")

		var_9_1:SetEndEvent(var_5_3)
		var_9_1:SetTriggerEvent(function()
			var_5_0()

			var_9_0 = true
		end)
		onButton(self, arg_9_0, function()
			local var_11_0 = var_9_0

			if not var_9_0 then
				var_11_0 = var_5_0()
				var_11_0 = var_11_0 or true
			end

			var_9_0 = var_11_0

			var_5_3()
		end)
	end)
end

function ActivityBossAisaikesiScene:RemasterSuffering()
	local var_12_0 = GameObject.New("Mask")
	local var_12_1 = var_12_0:AddComponent(typeof(RectTransform))

	var_12_1.anchorMin = Vector2.zero
	var_12_1.anchorMax = Vector2.one

	local var_12_2 = var_12_0:AddComponent(typeof(Image))

	var_12_2.color = Color.New(0, 0, 0, 1)
	var_12_2.raycastTarget = false

	var_12_1:SetParent(self._tf)
	pg.NewStoryMgr.GetInstance():Play("AISAIKESICAIDAN", function()
		self:emit(self.contextData.mediatorClass.ON_PERFORM_COMBAT, self.ASKSRemasterStage)
	end)
end

function ActivityBossAisaikesiScene:willExit()
	ActivityBossAisaikesiScene.super.willExit(self)
end

return ActivityBossAisaikesiScene
