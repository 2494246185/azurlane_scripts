ys = ys or {}

local var_0_0 = ys.Battle.BattleUnitEvent
local var_0_1 = ys.Battle.BattleAirFighterUnit

ys.Battle.BattleAirFighterCharacter = class("BattleAirFighterCharacter", ys.Battle.BattleAircraftCharacter)
ys.Battle.BattleAirFighterCharacter.__name = "BattleAirFighterCharacter"

local var_0_2 = ys.Battle.BattleAirFighterCharacter

function ys.Battle.BattleAirFighterCharacter.Ctor(arg_1_0)
	var_0_2.super.Ctor(arg_1_0)

	arg_1_0._scaleVector = Vector3(1, 1, 1)
end

function ys.Battle.BattleAirFighterCharacter:SetUnitData(arg_2_1)
	self._unitData = arg_2_1

	self:AddUnitEvent()
	arg_2_1:SetUnVisitable()
end

function ys.Battle.BattleAirFighterCharacter:AddModel(arg_3_1)
	self:SetGO(arg_3_1)
	self:SetBoneList()
	self._unitData:ActiveCldBox()
end

function ys.Battle.BattleAirFighterCharacter:Update()
	if not self._go or IsNil(self._go) then
		return
	end

	self:UpdateMatrix()
	self:UpdateUIComponentPosition()
	self:UpdateHPPop()
	self:UpdateHPPopContainerPosition()
	self:UpdateHPBarPosition()
	self:UpdatePosition()
	self:UpdateHpBar()

	local var_4_0 = self._unitData:GetStrikeState()

	if var_4_0 == var_0_1.STRIKE_STATE_DOWN or var_4_0 == var_0_1.STRIKE_STATE_ATTACK or var_4_0 == var_0_1.STRIKE_STATE_UP then
		self:UpdateShadow()
	end
end

function ys.Battle.BattleAirFighterCharacter:AddUnitEvent()
	var_0_2.super.AddUnitEvent(self)
	self._unitData:RegisterEventListener(self, var_0_0.AIR_STRIKE_STATE_CHANGE, self.onStrikeStateChange)
end

function ys.Battle.BattleAirFighterCharacter:RemoveUnitEvent()
	var_0_2.super.RemoveUnitEvent(self)
	self._unitData:UnregisterEventListener(self, var_0_0.AIR_STRIKE_STATE_CHANGE)
end

function ys.Battle.BattleAirFighterCharacter:SyncStrikeState()
	local var_7_0 = self._unitData:GetStrikeState()

	if not self._tf or IsNil(self._tf) then
		return
	end

	if var_7_0 == var_0_1.STRIKE_STATE_FLY then
		local var_7_1 = (12 / (self._unitData:GetFormationIndex() + 3) + 1) * self._unitData:GetSize()

		self._scaleVector:Set(var_7_1, var_7_1, var_7_1)

		self._tf.localScale = self._scaleVector

		if self._HPBar and not IsNil(self._HPBar) then
			self._HPBar:SetActive(false)
		end

		if self._shadow and not IsNil(self._shadow) then
			self._shadow:SetActive(false)
		end
	else
		local var_7_2 = self._unitData:GetSize()

		self._scaleVector:Set(((var_7_0 == var_0_1.STRIKE_STATE_BACKWARD or var_7_0 == var_0_1.STRIKE_STATE_RECYCLE) and 1 or -1) * var_7_2, var_7_2, var_7_2)

		self._tf.localScale = self._scaleVector

		if self._HPBar and not IsNil(self._HPBar) then
			self._HPBar:SetActive(true)
		end

		if self._shadow and not IsNil(self._shadow) then
			self._shadow:SetActive(true)
		end
	end
end

function ys.Battle.BattleAirFighterCharacter:onStrikeStateChange()
	self:SyncStrikeState()
end
