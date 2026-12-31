ys = ys or {}

local var_0_0 = ys
local var_0_1 = ys.Battle.BattleConfig

ys.Battle.BattleSkillFloatSpecialView = class("BattleSkillFloatSpecialView")
ys.Battle.BattleSkillFloatSpecialView.__name = "BattleSkillFloatSpecialView"

function ys.Battle.BattleSkillFloatSpecialView:Ctor(arg_1_1)
	self._go = arg_1_1
	self._tf = tf(arg_1_1)

	self:init()
end

function ys.Battle.BattleSkillFloatSpecialView.init(arg_2_0)
	arg_2_0._skillList = {}

	local function var_2_0(arg_3_0)
		arg_2_0._skillList[arg_3_0] = {}

		for iter_3_0 = 1, 3 do
			table.insert(arg_2_0._skillList[arg_3_0], {
				idle = true,
				tf = arg_2_0._tf:Find("skill_" .. iter_3_0 * arg_3_0)
			})
		end
	end

	var_2_0(var_0_1.FRIENDLY_CODE)
	var_2_0(var_0_1.FOE_CODE)
end

function ys.Battle.BattleSkillFloatSpecialView:DoSkillFloat(arg_4_1, arg_4_2)
	assert(self._skillList[arg_4_2], "Invalid IFF for BattleSkillFloatSpecial: " .. tostring(arg_4_2))

	local var_4_0

	for iter_4_0 = 1, 3 do
		if self._skillList[arg_4_2][iter_4_0].idle then
			var_4_0 = self._skillList[arg_4_2][iter_4_0]

			break
		end
	end

	if not var_4_0 then
		return
	end

	var_4_0.idle = false

	local var_4_1 = var_0_0.Battle.BattleResourceManager.GetInstance()
	local var_4_2 = var_4_1:InstSkillFloatSpecialUI(arg_4_1)
	local var_4_3 = tf(var_4_2):Find("anima")

	assert(var_4_3, "BattleSkillFloatSpecial prefab is missing anima: " .. arg_4_1)
	setParent(var_4_2, var_4_0.tf, false)

	var_4_2.transform.localPosition = Vector3.zero

	local var_4_4 = arg_4_2 < 0 and -1 or 1

	var_4_2.transform.localScale = Vector3(arg_4_2 < 0 and -1 or 1, var_4_2.transform.localScale.y, var_4_2.transform.localScale.z)
	var_4_3.localScale = Vector3(var_4_4, var_4_3.localScale.y, var_4_3.localScale.z)

	local var_4_5 = var_4_3:GetComponent(typeof(DftAniEvent))

	assert(var_4_5, "BattleSkillFloatSpecial anima is missing DftAniEvent: " .. arg_4_1)
	var_4_5:SetEndEvent(function()
		var_4_0.idle = true

		var_4_1:DestroyOb(var_4_2)
	end)
end

function ys.Battle.BattleSkillFloatSpecialView.Dispose(arg_6_0)
	arg_6_0._skillList = nil
	arg_6_0._tf = nil
	arg_6_0._go = nil
end
