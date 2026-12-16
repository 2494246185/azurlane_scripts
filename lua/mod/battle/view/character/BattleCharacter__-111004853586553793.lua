ys = ys or {}

local var_0_0 = ys
local var_0_1 = ys.Battle.BattleUnitEvent
local var_0_2 = ys.Battle.BattleBuffEvent
local var_0_3 = ys.Battle.BattleConst
local var_0_4 = ys.Battle.BattleConfig
local var_0_5 = ys.Battle.BattleResourceManager
local var_0_6 = ys.Battle.BattleFormulas
local BattleCharacter = class("BattleCharacter", ys.Battle.BattleSceneObject)

ys.Battle.BattleCharacter = BattleCharacter
BattleCharacter.__name = "BattleCharacter"

local var_0_8 = Vector2(-1200, -1200)
local var_0_9 = Vector3.New(0.3, -1.8, 0)

BattleCharacter.AIM_OFFSET = Vector3.New(0, -3.5, 0)

function BattleCharacter:Ctor()
	BattleCharacter.super.Ctor(self)
	self:Init()
end

function BattleCharacter:Init()
	var_0_0.EventListener.AttachEventListener(self)
	self:InitBulletFactory()
	self:InitEffectView()

	self._tagFXList = {}
	self._cacheFXList = {}
	self._allFX = {}
	self._bulletCache = {}
	self._weaponRegisterList = {}
	self._characterPos = Vector3.zero
	self._orbitCount = 0
	self._orbitList = {}
	self._orbitSpineOrderOffset = 0
	self._orbitActionCacheList = {}
	self._orbitSpeedUpdateList = {}
	self._orbitActionUpdateList = {}
	self._inViewArea = false
	self._alwaysHideArrow = false
	self._hideHP = false
	self._referenceVector = Vector3.zero
	self._referenceVectorCache = Vector3.zero
	self._referenceVectorTemp = Vector3.zero
	self._referenceUpdateFlag = false
	self._referenceVectorBorn = nil
	self._hpBarPos = Vector3.zero
	self._arrowVector = Vector3.zero
	self._arrowAngleVector = Vector3.zero
	self._blinkDict = {}
	self._blinkList = {}
	self._blinkSeq = 0
	self._blinkTweenId = nil
	self._instantBlink = false
	self._blinkCurColor = nil
	self._coverSpineHPBarOffset = 0
	self._shaderType = nil
	self._color = nil
	self._actionIndex = nil
end

function BattleCharacter:InitBulletFactory()
	self._bulletFactoryList = var_0_0.Battle.BattleBulletFactory.GetFactoryList()
end

function BattleCharacter:SetUnitData(arg_4_1)
	self._unitData = arg_4_1

	self:AddUnitEvent()
end

function BattleCharacter:SetBoneList()
	self._boneList = {}
	self._remoteBoneTable = {}
	self._bonePosTable = nil
	self._posMatrix = nil

	local var_5_0 = self:GetInitScale()

	for iter_5_0, iter_5_1 in pairs(self._unitData:GetTemplate().bound_bone) do
		if iter_5_0 ~= "remote" then
			self:insertBondList(iter_5_0, iter_5_1)
		end
	end

	for iter_5_2, iter_5_3 in pairs(var_0_4.CommonBone) do
		self:insertBondList(iter_5_2, iter_5_3)
	end
end

function BattleCharacter:insertBondList(arg_6_1, arg_6_2)
	for iter_6_0, iter_6_1 in ipairs(arg_6_2) do
		if type(iter_6_1) == "table" then
			local var_6_0 = {}

			var_6_0[#var_6_0 + 1] = Vector3(iter_6_1[1], iter_6_1[2], iter_6_1[3])
			self._boneList[arg_6_1] = var_6_0
		end
	end
end

function BattleCharacter:SpawnBullet(arg_7_1, arg_7_2, arg_7_3, arg_7_4)
	self._bulletFactoryList[arg_7_1:GetTemplate().type]:CreateBullet(self._tf, arg_7_1, arg_7_4 or self._unitData:GetRemoteBoundBone(arg_7_2) or self:GetBonePos(arg_7_2), arg_7_3, self._unitData:GetDirection())
end

function BattleCharacter:GetBonePos(arg_8_1)
	local var_8_0 = self._boneList[arg_8_1]

	if self._boneList[arg_8_1] == nil or #var_8_0 == 0 then
		for iter_8_0, iter_8_1 in pairs(self._boneList) do
			var_8_0 = iter_8_1

			break
		end
	end

	local var_8_1

	if not self._posMatrix then
		var_8_1 = self._tf.localToWorldMatrix
		self._posMatrix = self._tf.localToWorldMatrix
		self._bonePosTable = {}
	else
		var_8_1 = self._posMatrix
	end

	local var_8_2 = self._bonePosTable[arg_8_1]

	if self._bonePosTable[arg_8_1] == nil then
		var_8_2 = {}

		for iter_8_2, iter_8_3 in ipairs(var_8_0) do
			var_8_2[#var_8_2 + 1] = var_8_1:MultiplyPoint3x4(iter_8_3)
		end

		self._bonePosTable[arg_8_1] = var_8_2
	end

	if #var_8_2 == 1 then
		return var_8_2[1]
	else
		return var_8_2[math.floor(math.Random(0, #var_8_2)) + 1]
	end
end

function BattleCharacter:GetBoneList()
	return self._boneList
end

function BattleCharacter:AddFXOffsets(arg_10_1, arg_10_2)
	self._FXAttachPoint = arg_10_1
	self._FXOffset = arg_10_2
end

function BattleCharacter:GetFXOffsets(arg_11_1)
	arg_11_1 = arg_11_1 or 1

	return self._FXOffset[arg_11_1]
end

function BattleCharacter:GetAttachPoint()
	return self._FXAttachPoint
end

function BattleCharacter:GetSpecificFXScale()
	return {}
end

function BattleCharacter:PlayFX(arg_14_1)
	pg.EffectMgr.GetInstance():PlayBattleEffect(self:GetFactory():GetFXPool():GetFX(arg_14_1), self:GetPosition(), true)
end

function BattleCharacter:AddFX(arg_15_1, arg_15_2, arg_15_3, arg_15_4)
	local var_15_0 = self:GetFactory():GetFXPool():GetCharacterFX(arg_15_1, self, not arg_15_2, function(arg_16_0)
		if arg_15_4 then
			arg_15_4()
		end

		self._allFX[arg_16_0] = nil
	end, arg_15_3)

	if arg_15_2 then
		local var_15_1 = self._cacheFXList[arg_15_1] or {}

		table.insert(var_15_1, var_15_0)

		self._cacheFXList[arg_15_1] = var_15_1
	end

	self._allFX[var_15_0] = true

	return var_15_0
end

function BattleCharacter:RemoveFX(arg_17_1)
	if self._allFX and self._allFX[arg_17_1] then
		self._allFX[arg_17_1] = nil

		var_0_5.GetInstance():DestroyOb(arg_17_1)
	end
end

function BattleCharacter:RemoveCacheFX(arg_18_1)
	if self._cacheFXList[arg_18_1] ~= nil and #self._cacheFXList[arg_18_1] > 0 then
		local var_18_0 = table.remove(self._cacheFXList[arg_18_1])

		self._allFX[var_18_0] = nil

		var_0_5.GetInstance():DestroyOb(var_18_0)
	end
end

function BattleCharacter:AddWaveFX(arg_19_1)
	self._waveFX = self:AddFX(arg_19_1)
end

function BattleCharacter:RemoveWaveFX()
	if not self._waveFX then
		return
	end

	self:RemoveFX(self._waveFX)
end

function BattleCharacter:onAddBuffClock(arg_21_1)
	if arg_21_1.Data.isActive then
		if not self._buffClock then
			self._factory:MakeBuffClock(self)
		end

		self._buffClock:Casting(arg_21_1.Data)
	else
		self._buffClock:Interrupt(arg_21_1.Data)
	end
end

function BattleCharacter:AddBlink(arg_22_1, arg_22_2, arg_22_3, arg_22_4, arg_22_5, arg_22_6, arg_22_7)
	if self._unitData:GetDiveInvisible() then
		return nil
	end

	if not self._unitData:GetExposed() then
		return nil
	end

	arg_22_4 = arg_22_4 or 0.1
	arg_22_5 = arg_22_5 or 0.1
	arg_22_6 = arg_22_6 or false
	arg_22_7 = arg_22_7 or 0.18

	local var_22_0 = -1

	if not arg_22_6 then
		var_22_0 = self:pushBlinkData({
			r = arg_22_1,
			g = arg_22_2,
			b = arg_22_3,
			a = arg_22_7,
			peroid = arg_22_4,
			duration = arg_22_5
		})
	end

	self:setBlink(Color.New(arg_22_1, arg_22_2, arg_22_3, arg_22_7), arg_22_4, arg_22_5, arg_22_6)

	return var_22_0
end

function BattleCharacter:RemoveBlink(arg_23_1)
	if self._blinkDict[arg_23_1] then
		self._blinkDict[arg_23_1] = nil

		for iter_23_0 = #self._blinkList, 1, -1 do
			if self._blinkList[iter_23_0] == self._blinkDict[arg_23_1] then
				table.remove(self._blinkList, iter_23_0)

				break
			end
		end
	end

	local var_23_0 = #self._blinkList

	if #self._blinkList == 0 then
		if self._blinkTweenId and LeanTween.isTweening(self._blinkTweenId) and self._instantBlink then
			return
		end

		self:cancelBlinkTween()
		self:setBlinkColor(Color.New(0, 0, 0, 0))

		self._instantBlink = false
	else
		self:setBlink(Color.New(self._blinkList[var_23_0].r, self._blinkList[var_23_0].g, self._blinkList[var_23_0].b, self._blinkList[var_23_0].a), self._blinkList[var_23_0].peroid, self._blinkList[var_23_0].duration, false)
	end
end

function BattleCharacter:pushBlinkData(arg_24_1)
	self._blinkSeq = self._blinkSeq + 1
	self._blinkDict[self._blinkSeq] = arg_24_1

	table.insert(self._blinkList, arg_24_1)

	return self._blinkSeq
end

function BattleCharacter:getSpineRenderer()
	if not self._go then
		return nil
	end

	if self._blinkRendererGo ~= self._go then
		self._blinkRendererGo = self._go
		self._blinkRenderer = self._go:GetComponent(typeof(Renderer))
	end

	return self._blinkRenderer
end

function BattleCharacter:setBlinkColor(arg_26_1)
	self._blinkCurColor = arg_26_1

	local var_26_0 = self:getSpineRenderer()

	if not var_26_0 then
		return
	end

	local var_26_1 = var_26_0.sharedMaterials

	for iter_26_0 = 0, var_26_0.sharedMaterials.Length - 1 do
		if var_26_1[iter_26_0] and var_26_1[iter_26_0]:HasProperty("_Color") then
			var_26_1[iter_26_0]:SetColor("_Color", arg_26_1)
		end
	end
end

function BattleCharacter:cancelBlinkTween()
	if self._blinkTweenId and LeanTween.isTweening(self._blinkTweenId) then
		LeanTween.cancel(self._blinkTweenId)
	end

	self._blinkTweenId = nil
end

function BattleCharacter:setBlink(arg_28_1, arg_28_2, arg_28_3, arg_28_4)
	if not self._go then
		return
	end

	local var_28_0 = true
	local var_28_1 = Color.New(0, 0, 0, 0)

	if self._blinkTweenId and LeanTween.isTweening(self._blinkTweenId) then
		if self._instantBlink and arg_28_4 then
			LeanTween.cancel(self._blinkTweenId)
		elseif not self._instantBlink then
			LeanTween.cancel(self._blinkTweenId)

			var_28_1 = self._blinkCurColor or var_28_1
		else
			var_28_0 = false
		end
	end

	if not var_28_0 then
		return
	end

	self._instantBlink = arg_28_4

	local var_28_2 = arg_28_1

	self._blinkTweenId = LeanTween.value(self._go, 0, 1, arg_28_2):setLoopPingPong((math.floor(arg_28_3 / arg_28_2 + 0.0001))):setOnUpdate(System.Action_float(function(arg_29_0)
		self:setBlinkColor(Color.Lerp(var_28_1, var_28_2, arg_29_0))
	end)):setOnComplete(System.Action(function()
		self._blinkTweenId = nil

		if #self._blinkList == 0 then
			self:setBlinkColor(Color.New(0, 0, 0, 0))

			self._instantBlink = false
		else
			self:setBlink(Color.New(self._blinkList[#self._blinkList].r, self._blinkList[#self._blinkList].g, self._blinkList[#self._blinkList].b, self._blinkList[#self._blinkList].a), self._blinkList[#self._blinkList].peroid, self._blinkList[#self._blinkList].duration, false)
		end
	end)).id
end

function BattleCharacter:AddShaderColor(arg_31_1)
	if not self._unitData:GetExposed() then
		return
	end

	arg_31_1 = arg_31_1 or Color.New(0, 0, 0, 0)

	self:setBlinkColor(arg_31_1)
end

function BattleCharacter:GetPosition()
	return self._characterPos
end

function BattleCharacter:GetUnitData()
	return self._unitData
end

function BattleCharacter:GetDestroyFXID()
	return self:GetUnitData():GetTemplate().bomb_fx
end

function BattleCharacter:GetOffsetPos()
	return (BuildVector3(self._unitData:GetTemplate().position_offset))
end

function BattleCharacter:GetReferenceVector(arg_36_1)
	if arg_36_1 == nil then
		return self._referenceVector
	else
		self._referenceVectorTemp:Set(self._characterPos.x, self._characterPos.y, self._characterPos.z)
		self._referenceVectorTemp:Sub(arg_36_1)
		var_0_0.Battle.BattleVariable.CameraPosToUICameraByRef(self._referenceVectorTemp)

		self._referenceVectorTemp.z = 2

		return self._referenceVectorTemp
	end
end

function BattleCharacter:GetInitScale()
	return self._unitData:GetAttrByName("modelScale")
end

function BattleCharacter:AddUnitEvent()
	self._unitData:RegisterEventListener(self, var_0_1.SPAWN_CACHE_BULLET, self.onSpawnCacheBullet)
	self._unitData:RegisterEventListener(self, var_0_1.CREATE_TEMPORARY_WEAPON, self.onNewWeapon)
	self._unitData:RegisterEventListener(self, var_0_1.POP_UP, self.onPopup)
	self._unitData:RegisterEventListener(self, var_0_1.VOICE, self.onVoice)
	self._unitData:RegisterEventListener(self, var_0_1.PLAY_FX, self.onPlayFX)
	self._unitData:RegisterEventListener(self, var_0_1.REMOVE_WEAPON, self.onRemoveWeapon)
	self._unitData:RegisterEventListener(self, var_0_1.ADD_BLINK, self.onBlink)
	self._unitData:RegisterEventListener(self, var_0_1.SUBMARINE_VISIBLE, self.onUpdateDiveInvisible)
	self._unitData:RegisterEventListener(self, var_0_1.SUBMARINE_DETECTED, self.onDetected)
	self._unitData:RegisterEventListener(self, var_0_1.SUBMARINE_FORCE_DETECTED, self.onForceDetected)
	self._unitData:RegisterEventListener(self, var_0_1.BLIND_VISIBLE, self.onUpdateBlindInvisible)
	self._unitData:RegisterEventListener(self, var_0_1.BLIND_EXPOSE, self.onBlindExposed)
	self._unitData:RegisterEventListener(self, var_0_1.INIT_ANIT_SUB_VIGILANCE, self.onInitVigilantState)
	self._unitData:RegisterEventListener(self, var_0_1.INIT_CLOAK, self.onInitCloak)
	self._unitData:RegisterEventListener(self, var_0_1.UPDATE_CLOAK_CONFIG, self.onUpdateCloakConfig)
	self._unitData:RegisterEventListener(self, var_0_1.UPDATE_CLOAK_LOCK, self.onUpdateCloakLock)
	self._unitData:RegisterEventListener(self, var_0_1.INIT_AIMBIAS, self.onInitAimBias)
	self._unitData:RegisterEventListener(self, var_0_1.UPDATE_AIMBIAS_LOCK, self.onUpdateAimBiasLock)
	self._unitData:RegisterEventListener(self, var_0_1.HOST_AIMBIAS, self.onHostAimBias)
	self._unitData:RegisterEventListener(self, var_0_1.REMOVE_AIMBIAS, self.onRemoveAimBias)
	self._unitData:RegisterEventListener(self, var_0_1.HIDE_WAVE_FX, self.RemoveWaveFX)
	self._unitData:RegisterEventListener(self, var_0_1.ADD_BUFF_CLOCK, self.onAddBuffClock)
	self._unitData:RegisterEventListener(self, var_0_1.SWITCH_SPINE, self.onSwitchSpine)
	self._unitData:RegisterEventListener(self, var_0_1.SWITCH_SHADER, self.onSwitchShader)
	self._unitData:RegisterEventListener(self, var_0_1.UPDATE_SCORE, self.onUpdateScore)
	self._unitData:RegisterEventListener(self, var_0_2.BUFF_EFFECT_CHNAGE_SIZE, self.onChangeSize)
	self._unitData:RegisterEventListener(self, var_0_2.BUFF_EFFECT_NEW_WEAPON, self.onNewWeapon)
	self._unitData:RegisterEventListener(self, var_0_2.BUFF_EFFECT_RECOIL_SHIELD, self.onRecoilShield)

	for iter_38_0, iter_38_1 in ipairs((self._unitData:GetAutoWeapons())) do
		self:RegisterWeaponListener(iter_38_1)
	end

	self._effectOb:SetUnitDataEvent(self._unitData)
end

function BattleCharacter:RemoveUnitEvent()
	self._unitData:UnregisterEventListener(self, var_0_1.UPDATE_HP)
	self._unitData:UnregisterEventListener(self, var_0_1.CREATE_TEMPORARY_WEAPON)
	self._unitData:UnregisterEventListener(self, var_0_1.CHANGE_ACTION)
	self._unitData:UnregisterEventListener(self, var_0_1.SPAWN_CACHE_BULLET)
	self._unitData:UnregisterEventListener(self, var_0_1.POP_UP)
	self._unitData:UnregisterEventListener(self, var_0_1.VOICE)
	self._unitData:UnregisterEventListener(self, var_0_1.PLAY_FX)
	self._unitData:UnregisterEventListener(self, var_0_1.REMOVE_WEAPON)
	self._unitData:UnregisterEventListener(self, var_0_1.ADD_BLINK)
	self._unitData:UnregisterEventListener(self, var_0_1.SUBMARINE_VISIBLE)
	self._unitData:UnregisterEventListener(self, var_0_1.SUBMARINE_DETECTED)
	self._unitData:UnregisterEventListener(self, var_0_1.SUBMARINE_FORCE_DETECTED)
	self._unitData:UnregisterEventListener(self, var_0_1.BLIND_VISIBLE)
	self._unitData:UnregisterEventListener(self, var_0_1.BLIND_EXPOSE)
	self._unitData:UnregisterEventListener(self, var_0_1.UPDATE_SCORE)
	self._unitData:UnregisterEventListener(self, var_0_1.CHANGE_ANTI_SUB_VIGILANCE)
	self._unitData:UnregisterEventListener(self, var_0_1.INIT_ANIT_SUB_VIGILANCE)
	self._unitData:UnregisterEventListener(self, var_0_1.ANTI_SUB_VIGILANCE_SONAR_CHECK)
	self._unitData:UnregisterEventListener(self, var_0_1.UPDATE_CLOAK_CONFIG)
	self._unitData:UnregisterEventListener(self, var_0_1.UPDATE_CLOAK_LOCK)
	self._unitData:UnregisterEventListener(self, var_0_1.INIT_CLOAK)
	self._unitData:UnregisterEventListener(self, var_0_1.HOST_AIMBIAS)
	self._unitData:UnregisterEventListener(self, var_0_1.UPDATE_AIMBIAS_LOCK)
	self._unitData:UnregisterEventListener(self, var_0_1.INIT_AIMBIAS)
	self._unitData:UnregisterEventListener(self, var_0_1.REMOVE_AIMBIAS)
	self._unitData:UnregisterEventListener(self, var_0_1.ADD_BUFF_CLOCK)
	self._unitData:UnregisterEventListener(self, var_0_1.SWITCH_SPINE)
	self._unitData:UnregisterEventListener(self, var_0_1.SWITCH_SHADER)
	self._unitData:UnregisterEventListener(self, var_0_2.BUFF_EFFECT_CHNAGE_SIZE)
	self._unitData:UnregisterEventListener(self, var_0_2.BUFF_EFFECT_NEW_WEAPON)
	self._unitData:UnregisterEventListener(self, var_0_2.BUFF_EFFECT_RECOIL_SHIELD)

	for iter_39_0, iter_39_1 in pairs(self._weaponRegisterList) do
		self:UnregisterWeaponListener(iter_39_0)
	end
end

function BattleCharacter:Update()
	local var_40_0 = pg.TimeMgr.GetInstance():GetCombatTime()

	self._bonePosSet = nil

	self:UpdateUIComponentPosition()
	self:UpdateHPPop()
	self:UpdateAniEffect(var_40_0)
	self:UpdateTagEffect(var_40_0)

	if self._referenceUpdateFlag then
		self:UpdateHPBarPosition()
		self:UpdateHPPopContainerPosition()
	end

	self:UpdateChatPosition()
	self:UpdateHpBar()
	self:updateSomkeFX()
	self:UpdateAimBiasBar()
	self:UpdateShieldBar()
	self:UpdateBuffClock()
	self:UpdateOrbit()
end

function BattleCharacter:RegisterWeaponListener(arg_41_1)
	if self._weaponRegisterList[arg_41_1] then
		return
	end

	arg_41_1:RegisterEventListener(self, var_0_1.CREATE_BULLET, self.onCreateBullet)
	arg_41_1:RegisterEventListener(self, var_0_1.FIRE, self.onCannonFire)

	self._weaponRegisterList[arg_41_1] = true
end

function BattleCharacter:UnregisterWeaponListener(arg_42_1)
	self._weaponRegisterList[arg_42_1] = nil

	arg_42_1:UnregisterEventListener(self, var_0_1.CREATE_BULLET)
	arg_42_1:UnregisterEventListener(self, var_0_1.FIRE)
end

function BattleCharacter:onCreateBullet(arg_43_1)
	self:SpawnBullet(arg_43_1.Data.bullet, arg_43_1.Data.spawnBound, arg_43_1.Data.fireFxID, arg_43_1.Data.position)
end

function BattleCharacter:onCannonFire(arg_44_1)
	local var_44_0 = arg_44_1.Data.target
	local var_44_1 = arg_44_1.Data.actionIndex
	local var_44_2

	if not arg_44_1.Data.actionIndex then
		var_44_1 = "attack"
	end

	if not self._unitData:NeedWeaponCache() then
		var_44_2 = self._cacheWeapon ~= nil
	else
		self._cacheWeapon = {}
		var_44_2 = true

		self._unitData:StateChange(var_0_0.Battle.UnitState.STATE_ATTACK, var_44_1)
	end

	if var_44_2 == true then
		self._cacheWeapon[#self._cacheWeapon + 1] = {
			weapon = arg_44_1.Dispatcher,
			target = var_44_0,
			weapon = arg_44_1.Dispatcher,
			target = var_44_0
		}
	else
		arg_44_1.Dispatcher:DoAttack(var_44_0)
	end
end

function BattleCharacter:onSpawnCacheBullet()
	if self._cacheWeapon then
		for iter_45_0, iter_45_1 in ipairs(self._cacheWeapon) do
			iter_45_1.weapon:DoAttack(iter_45_1.target)

			if not self._unitData:IsAlive() then
				break
			end
		end

		self._cacheWeapon = nil
	end
end

function BattleCharacter:onNewWeapon(arg_46_1)
	self:RegisterWeaponListener(arg_46_1.Data.weapon)
end

function BattleCharacter:onPopup(arg_47_1)
	self:SetPopup(arg_47_1.Data.content, arg_47_1.Data.duration, arg_47_1.Data.key)
end

function BattleCharacter:onVoice(arg_48_1)
	self:Voice(arg_48_1.Data.content, arg_48_1.Data.key)
end

function BattleCharacter:onPlayFX(arg_49_1)
	if arg_49_1.Data.notAttach then
		self:PlayFX(arg_49_1.Data.fxName)
	else
		self:AddFX(arg_49_1.Data.fxName)
	end
end

function BattleCharacter:onRemoveWeapon(arg_50_1)
	if self._cacheWeapon then
		for iter_50_0, iter_50_1 in ipairs(self._cacheWeapon) do
			if iter_50_1.weapon == arg_50_1.Data.weapon then
				table.remove(self._cacheWeapon, iter_50_0)

				break
			end
		end
	end

	self:UnregisterWeaponListener(arg_50_1.Data.weapon)
end

function BattleCharacter:onBlink(arg_51_1)
	self:AddBlink(arg_51_1.Data.blink.red, arg_51_1.Data.blink.green, arg_51_1.Data.blink.blue, arg_51_1.Data.blink.peroid, arg_51_1.Data.blink.duration, true, arg_51_1.Data.blink.alpha)
end

function BattleCharacter:onUpdateDiveInvisible(arg_52_1)
	self:UpdateDiveInvisible()
end

function BattleCharacter:UpdateDiveInvisible(arg_53_1)
	if not self._go then
		return
	end

	local var_53_0 = not self._unitData:GetForceExpose() and self._unitData:GetDiveInvisible()
	local var_53_1 = self._unitData:GetIFF() == var_0_4.FOE_CODE

	if var_53_0 then
		self:updateInvisible(var_53_0, var_53_1 and "GRID_TRANSPARENT" or "SEMI_TRANSPARENT", (self:GetFactory():GetDivingFilterColor()))

		if not arg_53_1 and var_53_1 then
			self:spineSemiTransparentFade(0, 0.7, 0)
		end
	else
		self:updateInvisible(var_53_0)

		if not var_53_1 then
			self:AddShaderColor()
		end
	end

	if var_53_1 then
		self:updateComponentVisible()
	end
end

function BattleCharacter:onUpdateBlindInvisible(arg_54_1)
	self:UpdateBlindInvisible()
end

function BattleCharacter:UpdateBlindInvisible()
	self:GetTf():GetComponent(typeof(Renderer)).enabled = self._unitData:GetExposed()

	self:updateComponentVisible()
end

function BattleCharacter:updateInvisible(arg_56_1, arg_56_2, arg_56_3)
	if arg_56_1 then
		self:SwitchShader(arg_56_2, arg_56_3)
		self._animator:ChangeRenderQueue(2999)
	else
		self:SwitchShader("COLORED_ALPHA")
		self._animator:ChangeRenderQueue(3000)
	end

	if self._waveFX then
		SetActive(self._waveFX.transform, not arg_56_1)
	end
end

function BattleCharacter:onDetected(arg_57_1)
	if not self._go then
		return
	end

	if self._unitData:GetDiveDetected() and self._unitData:GetIFF() == var_0_4.FOE_CODE then
		self._shockFX = self:AddFX("shock", true, true)
	else
		self:RemoveCacheFX("shock")
	end

	if self._unitData:GetIFF() == var_0_4.FOE_CODE then
		self:UpdateCharacterDetected()
	end

	self:updateComponentVisible()
end

function BattleCharacter:UpdateCharacterDetected()
	if self._unitData:GetIFF() == var_0_4.FRIENDLY_CODE or self._unitData:GetDiveDetected() then
		self:spineSemiTransparentFade(0, 0.7, var_0_4.SUB_FADE_IN_DURATION)
	else
		self:spineSemiTransparentFade(0.7, 0, var_0_4.SUB_FADE_OUT_DURATION)
	end
end

function BattleCharacter:onForceDetected(arg_59_1)
	self:UpdateCharacterForceDetected()
end

function BattleCharacter:UpdateCharacterForceDetected()
	if self._unitData:GetIFF() == var_0_4.FOE_CODE and self._unitData:GetForceExpose() then
		self:spineSemiTransparentFade(0, 0.7, var_0_4.SUB_FADE_IN_DURATION)
		self:updateComponentVisible()
	end
end

function BattleCharacter:onBlindExposed(arg_61_1)
	self:GetTf():GetComponent(typeof(Renderer)).enabled = self._unitData:GetExposed()

	self:updateComponentVisible()
end

function BattleCharacter:updateComponentVisible()
	local var_62_0 = self._unitData:GetIFF() ~= var_0_4.FOE_CODE and self._unitData:GetAttrByName(var_0_0.Battle.BattleBuffSetBattleUnitType.ATTR_KEY) > var_0_4.FUSION_ELEMENT_UNIT_TYPE or self._unitData:GetForceExpose() or self._unitData:GetExposed() and (not self._unitData:GetDiveInvisible() or not not self._unitData:GetDiveDetected())

	SetActive(self._arrowBarTf, var_62_0)
	SetActive(self._HPBarTf, var_62_0)
	SetActive(self._FXAttachPoint, var_62_0)
	SetActive(self._hpPopContainerTF, var_62_0)

	if self._hpCloakBar then
		self._hpCloakBar:SetActive(var_62_0)
	end

	if self._cloakBar then
		self._cloakBar:SetActive(var_62_0)
	end

	if self._aimBiarBar then
		self._aimBiarBar:SetActive(var_62_0)
	end

	if self._shieldBar then
		self._shieldBar:SetActive(var_62_0)
	end
end

function BattleCharacter:updateComponentDiveInvisible()
	local var_63_2 = not not (self._unitData:GetDiveDetected() and self._unitData:GetIFF() == var_0_4.FOE_CODE or not self._unitData:GetDiveInvisible())

	SetActive(self._arrowBarTf, (self._unitData:GetDiveDetected() and self._unitData:GetIFF() == var_0_4.FOE_CODE or not self._unitData:GetDiveInvisible()) and true or false)
	SetActive(self._HPBarTf, var_63_2)
	SetActive(self._FXAttachPoint, var_63_2)
end

function BattleCharacter:updateComponentBlindInvisible()
	local var_64_0 = self._unitData:GetExposed()

	self:GetTf():GetComponent(typeof(Renderer)).enabled = var_64_0

	SetActive(self._arrowBarTf, var_64_0)
	SetActive(self._HPBarTf, var_64_0)
	SetActive(self._FXAttachPoint, var_64_0)
end

function BattleCharacter:spineSemiTransparentFade(arg_65_1, arg_65_2, arg_65_3)
	LeanTween.cancel(self._go)
	onDelayTick(function()
		if not self._go then
			return
		end

		arg_65_3 = arg_65_3 or 0

		local var_66_0 = self._go:GetComponent(typeof(Renderer))

		if not var_66_0 then
			return
		end

		local function var_66_1(arg_67_0)
			for iter_67_0 = 0, var_66_0.sharedMaterials.Length - 1 do
				if var_66_0.sharedMaterials[iter_67_0] and var_66_0.sharedMaterials[iter_67_0]:HasProperty("_Invisible") then
					var_66_0.sharedMaterials[iter_67_0]:SetFloat("_Invisible", arg_67_0)
				end
			end
		end

		if arg_65_3 == 0 then
			var_66_1(arg_65_2)
		else
			LeanTween.value(self._go, arg_65_1, arg_65_2, arg_65_3):setOnUpdate(System.Action_float(var_66_1))
		end
	end, 0.06)
end

function BattleCharacter:onInitVigilantState(arg_68_1)
	self._factory:MakeVigilantBar(self)

	range = arg_68_1.Data.sonarRange * 0.5

	local var_68_0 = self:AddFX("AntiSubArea", true).transform

	var_68_0.localScale = Vector3(range, 0, range)

	self._unitData:RegisterEventListener(self, var_0_1.CHANGE_ANTI_SUB_VIGILANCE, self.onVigilantStateChange)
	self._unitData:RegisterEventListener(self, var_0_1.ANTI_SUB_VIGILANCE_SONAR_CHECK, function()
		local var_69_0 = var_68_0:Find("Quad"):GetComponent(typeof(Animator))

		var_69_0.enabled = true

		var_69_0:Play("antiSubZoom", -1, 0)
	end)
end

function BattleCharacter:onVigilantStateChange(arg_70_1)
	self:updateVigilantMark()
end

function BattleCharacter:updateVigilantMark()
	if self._vigilantBar then
		self._vigilantBar:UpdateVigilantMark()
	end
end

function BattleCharacter:OnActionChange(arg_72_1)
	self:PlayAction(arg_72_1.Data.actionType)
end

function BattleCharacter:PlayAction(arg_73_1)
	local var_73_0 = arg_73_1
	local var_73_1 = false

	if self._skeletonRenderer then
		var_73_0, var_73_1 = SpineAnimUtil.GetCharAnimDirect(self._skeletonRenderer, math.sign(self._modelScale.x), var_73_0)
	end

	if var_73_1 then
		self:setLocalScale(Vector3(math.abs(self._modelScale.x), self._modelScale.y, self._modelScale.z), true)
	end

	self._animator:SetAction(var_73_0, 0, var_0_3.ActionLoop[arg_73_1])

	self._actionIndex = arg_73_1

	if arg_73_1 == var_0_3.ActionName.VICTORY or arg_73_1 == var_0_3.ActionName.VICTORY_SWIM then
		self._effectOb:ClearEffect()
	end

	if #self._orbitActionUpdateList > 0 then
		for iter_73_0, iter_73_1 in ipairs(self._orbitActionUpdateList) do
			local var_73_2 = false

			for iter_73_2, iter_73_3 in ipairs(iter_73_1.change.condition.param) do
				if string.find(arg_73_1, iter_73_3) then
					var_73_2 = true

					break
				end
			end

			if var_73_2 then
				self:changeOrbitAction(iter_73_1.orbit, iter_73_1.change)

				break
			end
		end
	end
end

function BattleCharacter:SetAnimaSpeed(arg_74_1)
	self._skeletonRenderer = self._skeletonRenderer or self:GetTf():GetComponent("SkeletonRenderer")
	self._skeletonAnimation = self._skeletonAnimation or self:GetTf():GetComponent("SkeletonAnimation")
	arg_74_1 = arg_74_1 or 1
	self._skeletonAnimation.timeScale = arg_74_1
end

function BattleCharacter:UpdatePosition()
	if not self._go then
		return
	end

	local var_75_0 = self._unitData:GetPosition()

	if self._unitData:GetSpeed() == Vector3.zero and self._characterPos == var_75_0 then
		return
	end

	self._characterPos = var_75_0
	self._tf.localPosition = self:getCharacterPos()
end

function BattleCharacter:getCharacterPos()
	return self._characterPos
end

function BattleCharacter:UpdateMatrix()
	self._bonePosTable = nil
	self._posMatrix = nil
end

function BattleCharacter:UpdateUIComponentPosition()
	local var_78_0 = self._unitData:GetPosition()

	self._referenceVector:Set(var_78_0.x, var_78_0.y, var_78_0.z)
	var_0_0.Battle.BattleVariable.CameraPosToUICameraByRef(self._referenceVector)

	self._referenceVector.z = 10
	self._referenceUpdateFlag = not self._referenceVector:Equals(self._referenceVectorCache)

	if self._referenceUpdateFlag then
		self._referenceVectorCache:Copy(self._referenceVector)
	end
end

function BattleCharacter:UpdateHPPopContainerPosition()
	self._hpPopContainerTF.position = self._referenceVector
end

function BattleCharacter:UpdateHPBarPosition()
	if not self._hideHP then
		self._hpBarPos:Copy(self._referenceVector):Add(self._hpBarOffset)

		self._HPBarTf.position = self._hpBarPos
	end
end

function BattleCharacter:SetBarHidden(arg_81_1, arg_81_2)
	self._alwaysHideArrow = arg_81_1
	self._hideHP = arg_81_2

	if self._arrowBar then
		if self._alwaysHideArrow then
			self._arrowBarTf.anchoredPosition = var_0_8
		else
			self._arrowBarTf.position = self._arrowVector
		end
	end
end

function BattleCharacter:UpdateCastClockPosition()
	self._castClock:UpdateCastClockPosition(self._referenceVector)
end

function BattleCharacter:UpdateBarrierClockPosition()
	self._barrierClock:UpdateBarrierClockPosition(self._referenceVector)
end

function BattleCharacter:SetArrowPoint()
	self._arrowVector:Set()

	self._cameraUtil = var_0_0.Battle.BattleCameraUtil.GetInstance()
	self._arrowCenterPos = self._cameraUtil:GetArrowCenterPos()
end

local var_0_10 = Vector3(-1, 1, 1)
local var_0_11 = Vector3(1, 1, 1)

function BattleCharacter:UpdateArrowBarPosition()
	local var_85_0 = self._cameraUtil:GetCharacterArrowBarPosition(self._referenceVector, self._arrowVector)

	if not var_85_0 then
		if not self._inViewArea then
			self._inViewArea = true
			self._arrowBarTf.anchoredPosition = var_0_8
		end
	else
		local var_85_1 = self._unitData:GetBornPosition()

		if var_85_1 and var_85_1 ~= self._unitData:GetPosition() then
			var_85_0 = self._cameraUtil:GetCharacterArrowBarPosition(self._referenceVectorBorn, self._arrowVector)
		end

		self._arrowVector = var_85_0
		self._inViewArea = false

		if not self._alwaysHideArrow then
			self._arrowBarTf.position = self._arrowVector
			self._arrowBarTf.localScale = self._arrowVector.x > 0 and var_0_10 or var_0_11
		end
	end
end

function BattleCharacter:UpdateArrowBarRotation()
	if self._inViewArea then
		return
	end

	self._arrowAngleVector.z = math.rad2Deg * math.atan2(self._arrowVector.y - self._arrowCenterPos.y, self._arrowVector.x - self._arrowCenterPos.x)
	self._arrowBarTf.eulerAngles = self._arrowAngleVector
end

function BattleCharacter:UpdateChatPosition()
	if not self._popGO then
		return
	end

	self._popTF.position = self._inViewArea and self:GetReferenceVector() or self._arrowVector + var_0_9
end

function BattleCharacter:Dispose()
	if self._popGO then
		LeanTween.cancel(self._popGO)
	end

	if self._popNumBundle then
		self._hpPopContainerTF = nil

		self._popNumBundle:Clear()

		self._popNumBundle = nil
	end

	self._popNumPool = nil

	self:cancelBlinkTween()
	Object.Destroy(self._popGO)

	if self._voicePlaybackInfo then
		self._voicePlaybackInfo:PlaybackStop()
	end

	if self._cloakBar then
		self._cloakBar:Dispose()

		self._cloakBar = nil
		self._cloakBarTf = nil
	end

	if self._aimBiarBar then
		self._aimBiarBar:Dispose()

		self._aimBiarBar = nil
	end

	if self._shieldBar then
		self._shieldBar:Dispose()

		self._shieldBar = nil
	end

	if self._buffClock then
		self._buffClock:Dispose()

		self._buffClock = nil
	end

	self._voicePlaybackInfo = nil
	self._popGO = nil
	self._popTF = nil
	self._cacheWeapon = nil

	for iter_88_0, iter_88_1 in pairs(self._allFX) do
		var_0_5.GetInstance():DestroyOb(iter_88_0)
	end

	for iter_88_2, iter_88_3 in pairs(self._orbitList) do
		var_0_5.GetInstance():DestroyOb(iter_88_2)
	end

	self._orbitList = nil
	self._orbitActionCacheList = nil
	self._orbitSpeedUpdateList = nil
	self._orbitActionUpdateList = nil

	pg.TimeMgr.GetInstance():RemoveBattleTimer(self._voiceTimer)

	self._voiceTimer = nil

	self._effectOb:RemoveUnitEvent(self._unitData)
	self._effectOb:Dispose()

	self._HPProgressBar = nil
	self._HPProgress = nil

	self._factory:GetHPBarPool():DestroyObj(self._HPBar)

	self._HPBar = nil
	self._HPBarTf = nil
	self._arrowBar = nil
	self._arrowBarTf = nil

	if self._animator then
		self._animator:ClearOverrideMaterial()

		self._animator = nil
	end

	self._skeletonRenderer = nil
	self._skeletonAnimation = nil
	self._posMatrix = nil
	self._shockFX = nil
	self._waveFX = nil

	self:RemoveUnitEvent()
	var_0_0.EventListener.DetachEventListener(self)

	self._bulletFactoryList = nil

	for iter_88_4, iter_88_5 in pairs(self._tagFXList) do
		iter_88_5:Dispose()
	end

	self._tagFXList = nil
	self._weaponRegisterList = nil

	BattleCharacter.super.Dispose(self)
end

function BattleCharacter:AddModel(arg_89_1)
	self:SetGO(arg_89_1)

	self._hpBarOffset = Vector3(0, self._unitData:GetBoxSize().y, 0)
	self._animator = self:GetTf():GetComponent(typeof(SpineAnim))
	self._skeletonRenderer = self:GetTf():GetComponent("SkeletonRenderer")
	self._skeletonAnimation = self:GetTf():GetComponent("SkeletonAnimation")

	if self._animator then
		self._animator:Start()
	end

	self:SetBoneList()
	self:UpdateMatrix()
	self._unitData:ActiveCldBox()

	local var_89_0 = self:GetInitScale()

	self:setLocalScale(Vector3(var_89_0 * self._unitData:GetDirection(), var_89_0, var_89_0))

	local var_89_1 = self._unitData:GetOxyState()

	if var_89_1 and var_89_1:GetCurrentDiveState() == var_0_0.Battle.BattleConst.OXY_STATE.DIVE then
		self:PlayAction(var_0_0.Battle.BattleConst.ActionName.DIVE)
	else
		self:PlayAction(var_0_0.Battle.BattleConst.ActionName.MOVE)
	end

	self._animator:SetActionCallBack(function(arg_90_0)
		if arg_90_0 == "finish" then
			self:OnAnimatorEnd()
		elseif arg_90_0 == "action" then
			self:OnAnimatorTrigger()
		else
			self:changeOrbitListVisible(arg_90_0)
		end
	end)
	self._unitData:RegisterEventListener(self, var_0_1.CHANGE_ACTION, self.OnActionChange)
end

function BattleCharacter:changeOrbitListVisible(arg_91_1)
	local var_91_0

	if arg_91_1 == "skin_on" then
		var_91_0 = true
	elseif arg_91_1 == "skin_off" then
		var_91_0 = false
	else
		return
	end

	if self._orbitList then
		for iter_91_0, iter_91_1 in pairs(self._orbitList) do
			SetActive(iter_91_0, var_91_0)
		end
	end
end

function BattleCharacter:SwitchModel(arg_92_1, arg_92_2)
	self:SetGO(arg_92_1)

	self._animator = self:GetTf():GetComponent(typeof(SpineAnim))
	self._skeletonRenderer = self:GetTf():GetComponent("SkeletonRenderer")
	self._skeletonAnimation = self:GetTf():GetComponent("SkeletonAnimation")

	if self._animator then
		self._animator:Start()
	end

	self:SetBoneList()

	self._tf.position = self._unitData:GetPosition()

	self:UpdateMatrix()

	self._hpBarOffset.y = self._hpBarOffset.y + self._coverSpineHPBarOffset

	self:UpdateHPBarPosition()

	local var_92_0 = self:GetInitScale()

	self:setLocalScale(Vector3(var_92_0 * self._unitData:GetDirection(), var_92_0, var_92_0))
	self._animator:SetActionCallBack(function(arg_93_0)
		if arg_93_0 == "finish" then
			self:OnAnimatorEnd()
		elseif arg_93_0 == "action" then
			self:OnAnimatorTrigger()
		else
			self:changeAttachLListVisible(arg_93_0)
		end
	end)
	self:SwitchShader(self._shaderType, self._color)

	local var_92_1 = {}

	self._blinkDict = {}
	self._blinkList = {}

	for iter_92_0, iter_92_1 in pairs(self._blinkDict) do
		var_92_1[iter_92_0] = self:pushBlinkData(iter_92_1)

		self:setBlink(Color.New(iter_92_1.r, iter_92_1.g, iter_92_1.b, iter_92_1.a), iter_92_1.peroid, iter_92_1.duration, false)
	end

	self:PlayAction(self._actionIndex)

	if not arg_92_2 then
		for iter_92_2, iter_92_3 in pairs(self._orbitList) do
			SpineAnim.AddFollower(iter_92_3.boundBone, self._tf, iter_92_2.transform):GetComponent("Spine.Unity.BoneFollower").followBoneRotation = false
		end
	end

	self._effectOb:SwitchOwner(self, var_92_1)
	self._FXAttachPoint.transform:SetParent(self:GetTf(), false)
	var_0_5.GetInstance():DestroyOb(self._go)
end

function BattleCharacter:AddOrbit(arg_94_1, arg_94_2, arg_94_3)
	local var_94_0 = arg_94_2.orbit_combat_bound[1]
	local var_94_1

	if arg_94_3 then
		var_94_0 = arg_94_3 .. "_" .. var_94_0
		var_94_1 = arg_94_2.orbit_hidden_action
	end

	arg_94_1.transform.localPosition = Vector3(arg_94_2.orbit_combat_bound[2][1], arg_94_2.orbit_combat_bound[2][2], arg_94_2.orbit_combat_bound[2][3])

	local var_94_2 = SpineAnim.AddFollower(var_94_0, self._tf, arg_94_1.transform):GetComponent("Spine.Unity.BoneFollower")

	if arg_94_2.orbit_rotate then
		var_94_2.followBoneRotation = true
		arg_94_1.transform.localEulerAngles = Vector3(arg_94_1.transform.localEulerAngles.x, arg_94_1.transform.localEulerAngles.y, arg_94_1.transform.localEulerAngles.z - 90)
	else
		var_94_2.followBoneRotation = false
	end

	self._orbitList[arg_94_1] = {
		hiddenAction = var_94_1,
		boundBone = var_94_0,
		offset = self._orbitSpineOrderOffset
	}

	if arg_94_2.orbit_combat_anima_change.default then
		self:changeOrbitAction(arg_94_1, arg_94_2.orbit_combat_anima_change.default)

		for iter_94_0, iter_94_1 in ipairs(arg_94_2.orbit_combat_anima_change.change) do
			if iter_94_1.condition.type == 1 then
				table.insert(self._orbitSpeedUpdateList, {
					orbit = arg_94_1,
					change = Clone(iter_94_1)
				})
			elseif iter_94_1.condition.type == 2 then
				table.insert(self._orbitActionUpdateList, {
					orbit = arg_94_1,
					change = Clone(iter_94_1)
				})
			end
		end
	end

	self._orbitSpineOrderOffset = self._orbitSpineOrderOffset + BattleCharacter.getMaxZSort(arg_94_1)

	self:sortOrbitZOrder()
end

function BattleCharacter:sortOrbitZOrder()
	for iter_95_0, iter_95_1 in pairs(self._orbitList) do
		local var_95_0 = BattleCharacter.getMaxZSort(iter_95_0)

		eachChild(iter_95_0, function(arg_96_0)
			if arg_96_0 and arg_96_0:GetComponent("MeshRenderer") then
				local var_96_0 = arg_96_0:GetComponent("MeshRenderer").sortingOrder

				if var_96_0 > 0 then
					arg_96_0:GetComponent("MeshRenderer").sortingOrder = self._orbitSpineOrderOffset - iter_95_1.offset - var_95_0 + var_96_0
				end
			end
		end)
	end
end

function BattleCharacter:getMaxZSort()
	local var_97_0 = 0

	eachChild(self, function(arg_98_0)
		if arg_98_0 and arg_98_0:GetComponent("MeshRenderer") then
			var_97_0 = math.max(var_97_0, arg_98_0:GetComponent("MeshRenderer").sortingOrder)
		end
	end)

	return 0
end

function BattleCharacter:changeOrbitAction(arg_99_1, arg_99_2)
	for iter_99_0, iter_99_1 in ipairs(arg_99_2) do
		local var_99_0 = arg_99_1.transform:Find(iter_99_1.node)

		if var_99_0 then
			SetActive(var_99_0, iter_99_1.active)

			if iter_99_1.active and self._orbitActionCacheList[var_99_0] ~= iter_99_1.activate then
				var_99_0:GetComponent(typeof(Animator)):SetBool("activate", iter_99_1.activate)

				self._orbitActionCacheList[var_99_0] = iter_99_1.activate
			end
		end
	end
end

function BattleCharacter:UpdateOrbit()
	if #self._orbitSpeedUpdateList <= 0 then
		return
	end

	local var_100_0 = self._unitData:GetSpeed():Magnitude()

	for iter_100_0, iter_100_1 in pairs(self._orbitSpeedUpdateList) do
		local var_100_1 = true

		for iter_100_2, iter_100_3 in ipairs(iter_100_1.change.condition.param) do
			var_100_1 = var_0_6.simpleCompare(iter_100_3, var_100_0) and var_100_1
		end

		if var_100_1 then
			self:changeOrbitAction(iter_100_1.orbit, iter_100_1.change)
		end
	end
end

function BattleCharacter:AddSmokeFXs(arg_101_1)
	self._smokeList = arg_101_1

	self:updateSomkeFX()
end

function BattleCharacter:AddShadow(arg_102_1)
	self._shadow = arg_102_1
end

function BattleCharacter:AddHPBar(arg_103_1)
	self._HPBar = arg_103_1
	self._HPBarTf = arg_103_1.transform
	self._HPProgressBar = self._HPBarTf:Find("blood")
	self._HPProgress = self._HPProgressBar:GetComponent(typeof(Image))

	self._unitData:RegisterEventListener(self, var_0_1.UPDATE_HP, self.OnUpdateHP)

	self._HPBarTf.position = self._referenceVector + self._hpBarOffset
end

function BattleCharacter:AddUIComponentContainer(arg_104_1)
	self:UpdateUIComponentPosition()
end

function BattleCharacter:AddPopNumPool(arg_105_1)
	self._popNumPool = arg_105_1
	self._hpPopIndex_put = 1
	self._hpPopIndex_get = 1
	self._hpPopCount = 0
	self._hpPopCatch = {}
	self._popNumBundle = self._popNumPool:GetBundle(self._unitData:GetUnitType())
	self._hpPopContainerTF = self._popNumBundle:GetContainer().transform
end

function BattleCharacter:AddArrowBar(arg_106_1)
	self._arrowBar = arg_106_1
	self._arrowBarTf = arg_106_1.transform

	self:SetArrowPoint()
end

function BattleCharacter:AddCastClock(arg_107_1)
	SetActive(arg_107_1.transform, false)

	self._castClock = var_0_0.Battle.BattleCastBar.New(arg_107_1.transform)

	self:UpdateCastClockPosition()
end

function BattleCharacter:AddBuffClock(arg_108_1)
	SetActive(arg_108_1.transform, false)

	self._buffClock = var_0_0.Battle.BattleBuffClock.New(arg_108_1.transform)
end

function BattleCharacter:AddBarrierClock(arg_109_1)
	SetActive(arg_109_1.transform, false)

	self._barrierClock = var_0_0.Battle.BattleBarrierBar.New(arg_109_1.transform)

	self:UpdateBarrierClockPosition()
end

function BattleCharacter:AddVigilantBar(arg_110_1)
	self._vigilantBar = var_0_0.Battle.BattleVigilantBar.New(arg_110_1.transform)

	self._vigilantBar:ConfigVigilant(self._unitData:GetAntiSubState())
	self._vigilantBar:UpdateVigilantProgress()
	self:updateVigilantMark()
end

function BattleCharacter:UpdateVigilantBarPosition()
	self._vigilantBar:UpdateVigilantBarPosition(self._hpBarPos)
end

function BattleCharacter:AddCloakBar(arg_112_1)
	self._cloakBarTf = arg_112_1.transform
	self._cloakBar = var_0_0.Battle.BattleCloakBar.New(self._cloakBarTf)

	self._cloakBar:ConfigCloak(self._unitData:GetCloak())
	self._cloakBar:UpdateCloakProgress()
end

function BattleCharacter:UpdateCloakBarPosition(arg_113_1)
	if self._inViewArea then
		self._cloakBarTf.anchoredPosition = var_0_8
	else
		self._cloakBar:UpdateCloarBarPosition(self._arrowVector)
	end
end

function BattleCharacter:onInitCloak(arg_114_1)
	self._factory:MakeCloakBar(self)
end

function BattleCharacter:onUpdateCloakConfig(arg_115_1)
	self._cloakBar:UpdateCloakConfig()
end

function BattleCharacter:onUpdateCloakLock(arg_116_1)
	self._cloakBar:UpdateCloakLock()
end

function BattleCharacter:IsDoubleChar()
	if self._skeletonRenderer then
		if self._skeletonRenderer.skeleton:FindBone("char1_face") and self._skeletonRenderer.skeleton:FindBone("char2_face") then
			return true
		end
	end

	return false
end

function BattleCharacter:AddAimBiasBar(arg_118_1)
	self._aimBiarBarTF = arg_118_1
	self._aimBiarBar = var_0_0.Battle.BattleAimbiasBar.New(arg_118_1)

	self._aimBiarBar:ConfigAimBias(self._unitData:GetAimBias())
	self._aimBiarBar:UpdateAimBiasProgress()
end

function BattleCharacter:UpdateAimBiasBar()
	if self._aimBiarBar then
		self._aimBiarBar:UpdateAimBiasProgress()
	end
end

function BattleCharacter:AddShieldBar(arg_120_1)
	self._shieldBarTF = arg_120_1
	self._shieldBar = var_0_0.Battle.BattleRecoilShieldBar.New(self._shieldBarTF)

	self:configShieldBuffBar()
	self._shieldBar:UpdateRecoilShieldProgress()
end

function BattleCharacter:UpdateShieldBar()
	if self._shieldBar then
		self._shieldBar:UpdateRecoilShieldProgress()
	end
end

function BattleCharacter:onRecoilShield(arg_122_1)
	if not self._shieldBar then
		self._factory:MakeShieldBar(self)
	else
		self:configShieldBuffBar()
	end
end

function BattleCharacter:configShieldBuffBar()
	local var_123_0

	for iter_123_0, iter_123_1 in pairs((self._unitData:GetBuffList())) do
		for iter_123_2, iter_123_3 in ipairs((iter_123_1:GetEffectList())) do
			if iter_123_3.__name == var_0_0.Battle.BattleBuffRecoilShield.__name then
				var_123_0 = iter_123_3

				break
			end
		end
	end

	self._shieldBar:ConfigShieldBuff(var_123_0)
end

function BattleCharacter:UpdateBuffClock()
	if self._buffClock and self._buffClock:IsActive() then
		self._buffClock:UpdateCastClockPosition(self._referenceVector)
		self._buffClock:UpdateCastClock()
	end
end

function BattleCharacter:onUpdateAimBiasLock(arg_125_1)
	self._aimBiarBar:UpdateLockStateView()
end

function BattleCharacter:onInitAimBias(arg_126_1)
	if self._unitData:GetAimBias():GetHost() == self._unitData then
		self._factory:MakeAimBiasBar(self)
	end
end

function BattleCharacter:onHostAimBias(arg_127_1)
	self._factory:MakeAimBiasBar(self)
end

function BattleCharacter:onRemoveAimBias(arg_128_1)
	self._aimBiarBar:SetActive(false)
	self._aimBiarBar:Dispose()

	self._aimBiarBar = nil
	self._aimBiarBarTF = nil
end

function BattleCharacter:AddAimBiasFogFX()
	local var_129_0 = self._unitData:GetTemplate().fog_fx

	if var_129_0 and var_129_0 ~= "" then
		self._fogFx = self:AddFX(var_129_0)
	end
end

function BattleCharacter:OnUpdateHP(arg_130_1)
	self:_DealHPPop(arg_130_1.Data)
end

function BattleCharacter:_DealHPPop(arg_131_1)
	if self._hpPopIndex_put == self._hpPopIndex_get and self._hpPopCount == 0 then
		self:_PlayHPPop(arg_131_1)

		self._hpPopCount = 1
	elseif self._unitData:IsAlive() then
		self._hpPopCatch[self._hpPopIndex_put] = arg_131_1
		self._hpPopIndex_put = self._hpPopIndex_put + 1
	else
		self:_PlayHPPop(arg_131_1)
	end
end

function BattleCharacter:UpdateHPPop()
	if self._hpPopIndex_put == self._hpPopIndex_get then
		return
	else
		self._hpPopCount = self._hpPopCount + 1

		if self:_CalcHPPopCount() <= self._hpPopCount then
			self:_PlayHPPop(self._hpPopCatch[self._hpPopIndex_get])

			self._hpPopCatch[self._hpPopIndex_get] = nil
			self._hpPopIndex_get = self._hpPopIndex_get + 1
			self._hpPopCount = 0
		end
	end
end

function BattleCharacter:_PlayHPPop(arg_133_1)
	if self._popNumBundle:IsScorePop() then
		return
	end

	local var_133_0 = arg_133_1.posOffset or Vector3.zero
	local var_133_1 = self._popNumBundle:GetPop(arg_133_1.isHeal, arg_133_1.isCri, arg_133_1.isMiss, arg_133_1.dHP, arg_133_1.font)

	var_133_1:SetReferenceCharacter(self, var_133_0)
	var_133_1:Play()
end

function BattleCharacter:_CalcHPPopCount()
	if self._hpPopIndex_put - self._hpPopIndex_get > 5 then
		return 1
	else
		return 5
	end
end

function BattleCharacter:onUpdateScore(arg_135_1)
	local var_135_0 = self._popNumBundle:GetScorePop(arg_135_1.Data.score)

	var_135_0:SetReferenceCharacter(self, Vector3.zero)
	var_135_0:Play()
end

function BattleCharacter:UpdateHpBar()
	local var_136_0 = self._unitData:GetCurrentHP()

	if self._HPProgress and self._cacheHP ~= var_136_0 then
		self._HPProgress.fillAmount = self._unitData:GetHPRate()
		self._cacheHP = var_136_0
	end
end

function BattleCharacter:onChangeSize(arg_137_1)
	self:doChangeSize(arg_137_1)
end

function BattleCharacter:updateSomkeFX()
	local var_138_0 = self._unitData:GetHPRate()

	for iter_138_0, iter_138_1 in ipairs(self._smokeList) do
		if var_138_0 < iter_138_1.rate then
			if iter_138_1.active == false then
				iter_138_1.active = true

				for iter_138_2, iter_138_3 in pairs(iter_138_1.smokes) do
					if iter_138_2.unInitialize then
						local var_138_1 = self:AddFX(iter_138_2.resID)

						var_138_1.transform.localPosition = iter_138_2.pos
						iter_138_1.smokes[iter_138_2] = var_138_1

						SetActive(var_138_1, true)

						iter_138_2.unInitialize = false
					else
						SetActive(iter_138_3, true)
					end
				end
			end
		elseif iter_138_1.active == true then
			iter_138_1.active = false

			for iter_138_4, iter_138_5 in pairs(iter_138_1.smokes) do
				if iter_138_4.unInitialize then
					-- block empty
				else
					SetActive(iter_138_5, false)
				end
			end
		end
	end
end

function BattleCharacter:doChangeSize(arg_139_1)
	local var_139_0 = self._unitData:GetAttrByName("modelScale")

	self:setLocalScale(Vector3(var_139_0 * self._unitData:GetDirection(), var_139_0, var_139_0))
end

function BattleCharacter:InitEffectView()
	self._effectOb = var_0_0.Battle.BattleEffectComponent.New(self)
end

function BattleCharacter:UpdateAniEffect(arg_141_1)
	self._effectOb:Update(arg_141_1)
end

function BattleCharacter:UpdateTagEffect(arg_142_1)
	local var_142_0 = self._unitData:GetBoxSize().y * 0.5

	for iter_142_0, iter_142_1 in pairs(self._tagFXList) do
		iter_142_1:Update(arg_142_1)
		iter_142_1:SetPosition(self._referenceVector + Vector3(0, var_142_0, 0))
	end
end

function BattleCharacter:SetPopup(arg_143_1, arg_143_2, arg_143_3)
	if self._voiceTimer then
		if self._voiceKey == arg_143_3 then
			self._voiceKey = nil
		else
			return
		end
	end

	if self._popGO then
		LeanTween.cancel(self._popGO)

		local var_143_0 = self._popGO.transform:GetComponent(typeof(Animation))

		if var_143_0 then
			var_143_0:Play("popup_out")
			self._popGO:GetComponent("DftAniEvent"):SetEndEvent(function(arg_144_0)
				self.ChatPopAnimation(self._popGO, arg_143_2)
			end)
		else
			LeanTween.cancel(self._popGO)
			LeanTween.scale(rtf(self._popGO.gameObject), Vector3.New(0, 0, 1), 0.1):setEase(LeanTweenType.easeInBack):setOnComplete(System.Action(function()
				self.ChatPop(self._popGO, arg_143_2)
			end))
		end
	else
		self._popGO = self._factory:MakePopup()
		self._popTF = self._popGO.transform

		if self._popGO.transform:GetComponent(typeof(Animation)) then
			self.ChatPopAnimation(self._popGO, arg_143_2)
		else
			self._popTF.localScale = Vector3(0, 0, 0)

			self.ChatPop(self._popGO, arg_143_2)
		end
	end

	BattleCharacter.setChatText(self._popGO, arg_143_1)
	SetActive(self._popGO, true)
end

function BattleCharacter:ChatPopAnimation(arg_146_1)
	local var_146_0 = self.transform:GetComponent(typeof(Animation))

	var_146_0:Play("popup_in")
	LeanTween.delayedCall(self.gameObject, arg_146_1, System.Action(function()
		var_146_0:Play("popup_out")
		self:GetComponent("DftAniEvent"):SetEndEvent(function(arg_148_0)
			SetActive(self, false)
		end)
	end))
end

function BattleCharacter:ChatPop(arg_149_1)
	arg_149_1 = arg_149_1 or 2.5

	LeanTween.scale(rtf(self.gameObject), Vector3.New(1, 1, 1), 0.3):setEase(LeanTweenType.easeOutBack):setOnComplete(System.Action(function()
		LeanTween.scale(rtf(self.gameObject), Vector3.New(0, 0, 1), 0.3):setEase(LeanTweenType.easeInBack):setDelay(arg_149_1):setOnComplete(System.Action(function()
			SetActive(self, false)
		end))
	end))
end

function BattleCharacter:setChatText(arg_152_1)
	local var_152_0 = findTF(self, "Text"):GetComponent(typeof(Text))

	var_152_0.text = arg_152_1
	var_152_0.alignment = #var_152_0.text > CHAT_POP_STR_LEN and TextAnchor.MiddleLeft or TextAnchor.MiddleCenter
end

function BattleCharacter:Voice(arg_153_1, arg_153_2)
	if self._voiceTimer then
		return
	end

	pg.CriMgr.GetInstance():PlayMultipleSound_V3(arg_153_1, function(arg_154_0)
		if arg_154_0 then
			self._voiceKey = arg_153_2
			self._voicePlaybackInfo = arg_154_0
			self._voiceTimer = pg.TimeMgr.GetInstance():AddBattleTimer("", 0, self._voicePlaybackInfo:GetLength() * 0.001, function()
				pg.TimeMgr.GetInstance():RemoveBattleTimer(self._voiceTimer)

				self._voiceTimer = nil
				self._voiceKey = nil
				self._voicePlaybackInfo = nil
			end)
		end
	end)
end

function BattleCharacter:setLocalScale(arg_156_1, arg_156_2)
	self._tf.localScale = arg_156_1

	if not arg_156_2 then
		self._modelScale = arg_156_1
	end
end

function BattleCharacter:SonarAcitve(arg_157_1)
	return
end

function BattleCharacter:SwitchShader(arg_158_1, arg_158_2, arg_158_3)
	LeanTween.cancel(self._go)

	arg_158_2 = arg_158_2 or Color.New(0, 0, 0, 0)

	if arg_158_1 then
		self._animator:ShiftShader(var_0_5.GetInstance():GetShader(arg_158_1), arg_158_2)

		if arg_158_3 then
			self:spineSemiTransparentFade(0, arg_158_3.invisible, 0)
		end
	end

	self._shaderType = arg_158_1
	self._color = arg_158_2
end

function BattleCharacter:PauseActionAnimation(arg_159_1)
	self._animator:GetAnimationState().TimeScale = arg_159_1 and 0 or 1
end

function BattleCharacter:GetFactory()
	return self._factory
end

function BattleCharacter:SetFactory(arg_161_1)
	self._factory = arg_161_1
end

function BattleCharacter:onSwitchSpine(arg_162_1)
	self._coverSpineHPBarOffset = arg_162_1.Data.HPBarOffset or 0

	self:SwitchSpine(arg_162_1.Data.skin)
end

function BattleCharacter:SwitchSpine(arg_163_1)
	self:cancelBlinkTween()
	self:setBlinkColor(Color.New(0, 0, 0, 0))

	self._instantBlink = false
	self._blinkList = {}

	self._factory:SwitchCharacterSpine(self, arg_163_1)
end

function BattleCharacter:onSwitchShader(arg_164_1)
	self:SwitchShader(arg_164_1.Data.shader, arg_164_1.Data.color, arg_164_1.Data.args)
end
