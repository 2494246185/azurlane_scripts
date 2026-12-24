local GetLive2DRequestPackage = class("GetLive2DRequestPackage", import(".RequestPackage"))
local var_0_1 = "_BumpMap"
local var_0_2 = "(Instance)"
local var_0_3

local function var_0_4(arg_1_0)
	var_0_3 = var_0_3 or UnityEngine.MaterialPropertyBlock.New()

	local var_1_0 = {}

	local function var_1_1(arg_2_0)
		if var_1_0[arg_2_0] then
			return
		end

		var_1_0[arg_2_0] = true

		Object.Destroy(arg_2_0)
	end

	local var_1_2 = arg_1_0:GetComponentsInChildren(typeof(MeshRenderer), true)

	for iter_1_0 = 0, var_1_2.Length - 1 do
		if not IsNil(var_1_2[iter_1_0].sharedMaterial) and string.find(var_1_2[iter_1_0].sharedMaterial.name, var_0_2, 1, true) then
			var_1_1(var_1_2[iter_1_0].sharedMaterial)
		end

		var_1_2[iter_1_0]:GetPropertyBlock(var_0_3)

		local var_1_3 = var_0_3:GetTexture(var_0_1)

		if not IsNil(var_1_3) and var_1_3.name == "" then
			var_1_1(var_1_3)
		end
	end

	var_0_3:Clear()
end

local function var_0_5(arg_3_0, arg_3_1)
	local var_3_0 = pg.PoolMgr.GetInstance():GetPool(arg_3_0, arg_3_1)

	if not var_3_0 then
		return true
	end

	return not var_3_0.keep or #var_3_0.items >= var_3_0.capacity
end

function GetLive2DRequestPackage:Ctor(arg_4_1, arg_4_2, arg_4_3)
	self.name = arg_4_1
	self.async = arg_4_2
	self.onLoaded = arg_4_3
end

function GetLive2DRequestPackage:OnStart(arg_5_1)
	local var_5_0, var_5_1 = HXSet.autoHxShiftPath("live2d/" .. self.name, "")

	pg.PoolMgr.GetInstance():GetPoolAsset(var_5_0, var_5_1, typeof(GameObject), self.async, arg_5_1)
end

function GetLive2DRequestPackage:OnLoaded()
	self.target:SetActive(true)
end

function GetLive2DRequestPackage:OnReturn()
	local var_7_0, var_7_1 = HXSet.autoHxShiftPath("live2d/" .. self.name, "")

	if not IsNil(self.target) and var_0_5(var_7_0, var_7_1) then
		local var_7_2, var_7_3 = pcall(var_0_4, self.target)

		if not var_7_2 then
			warning("Live2D ReleaseRuntimeObjects failed: " .. tostring(var_7_3))
		end
	end

	setActiveViaLayer(self.target, true)
	self.target:SetActive(false)
	pg.PoolMgr.GetInstance():ReturnPoolAsset(var_7_0, var_7_1, self.target)
end

return GetLive2DRequestPackage
