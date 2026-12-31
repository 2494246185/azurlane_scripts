ys = ys or {}

local BattleSkillInstantCoolDown = class("BattleSkillInstantCoolDown", ys.Battle.BattleSkillEffect)

ys.Battle.BattleSkillInstantCoolDown = BattleSkillInstantCoolDown
BattleSkillInstantCoolDown.__name = "BattleSkillInstantCoolDown"

function BattleSkillInstantCoolDown:Ctor(arg_1_1)
	BattleSkillInstantCoolDown.super.Ctor(self, arg_1_1, lv)

	self._weaponType = self._tempData.arg_list.weaponType
end

function BattleSkillInstantCoolDown:DoDataEffect(arg_2_1, arg_2_2)
	local var_2_0 = self:_GetWeapon(arg_2_1)

	if var_2_0 then
		var_2_0:QuickCoolDown()
	end
end

function BattleSkillInstantCoolDown:DoDataEffectWithoutTarget(arg_3_1)
	self:DoDataEffect(arg_3_1, nil)
end

function BattleSkillInstantCoolDown:_GetWeapon(arg_4_1)
	local var_4_0

	if self._weaponType == "AirAssist" then
		local var_4_1 = arg_4_1:GetAirAssistQueue()

		var_4_0 = var_4_1 and var_4_1:GetQueueHead()
	elseif self._weaponType == "ChargeWeapon" then
		local var_4_2 = arg_4_1:GetChargeQueue()

		var_4_0 = var_4_2 and var_4_2:GetQueueHead()
	end

	return var_4_0
end
