ys = ys or {}

local var_0_0 = ys

ys.Battle.BattleSkillFloatSpecial = class("BattleSkillFloatSpecial", ys.Battle.BattleSkillEffect)
ys.Battle.BattleSkillFloatSpecial.__name = "BattleSkillFloatSpecial"

local var_0_1 = ys.Battle.BattleSkillFloatSpecial

function ys.Battle.BattleSkillFloatSpecial:Ctor(arg_1_1, arg_1_2)
	var_0_1.super.Ctor(self, arg_1_1, arg_1_2)

	self._prefabName = self._tempData.arg_list.prefabName
end

function ys.Battle.BattleSkillFloatSpecial:DoDataEffect(arg_2_1)
	self:doSkillFloatSpecial(arg_2_1)
end

function ys.Battle.BattleSkillFloatSpecial:DoDataEffectWithoutTarget(arg_3_1)
	self:doSkillFloatSpecial(arg_3_1)
end

function ys.Battle.BattleSkillFloatSpecial:doSkillFloatSpecial(arg_4_1)
	var_0_0.Battle.BattleDataProxy.GetInstance():DispatchSkillFloatSpecial(self._prefabName, arg_4_1:GetIFF())
end
