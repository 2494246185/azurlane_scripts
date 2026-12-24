local TowerClimbingResMgr = class("TowerClimbingResMgr")
local var_0_1 = {
	salatuojia = "TowerClimbingPlayer1"
}

local function var_0_2(arg_1_0)
	return var_0_1[arg_1_0]
end

function TowerClimbingResMgr:GetBlock(arg_2_1)
	LoadAnyAsync("ui/" .. self, "", typeof(GameObject), arg_2_1)
end

function TowerClimbingResMgr:GetPlayer(arg_3_1)
	local var_3_0 = var_0_2(self)

	assert(var_3_0, self)
	LoadAnyAsync("ui/" .. var_3_0, "", typeof(GameObject), arg_3_1)
end

function TowerClimbingResMgr:GetGround(arg_4_1)
	LoadAnyAsync("ui/" .. self, "", typeof(GameObject), arg_4_1)
end

function TowerClimbingResMgr:ReturnBlock(arg_5_1)
	Destroy(arg_5_1)
end

function TowerClimbingResMgr:ReturnPlayer(arg_6_1)
	assert(var_0_2(self), self)
	Destroy(arg_6_1)
end

function TowerClimbingResMgr:ReturnGround(arg_7_1)
	Destroy(arg_7_1)
end

return TowerClimbingResMgr
