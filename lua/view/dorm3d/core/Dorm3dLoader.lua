local Dorm3dLoader = class("Dorm3dLoader")
local var_0_1

local function var_0_2()
	if var_0_1 ~= nil then
		return var_0_1
	end

	local var_1_0 = PLATFORM_CODE == PLATFORM_JP and DORM3D_USE_LEGACY_LOADER
	local var_1_1 = AutoLoader.GetAsset and AutoLoader.CancelRequest and AutoLoader.StoreBundle and AutoLoader.StartRequest
	local var_1_2 = AutoLoader.LoadReference and AutoLoader.ClearRequest and AutoLoader.LoadBundle and AutoLoader.RegisterLoaded

	assert(var_1_1 or var_1_2, "Dorm3D: unsupported AutoLoader")

	var_0_1 = var_1_2 and (var_1_0 or not var_1_1) or false

	if var_0_1 ~= var_1_0 then
		warning("Dorm3D: loader configuration mismatch, using " .. (var_0_1 and "legacy" or "new") .. " AutoLoader")
	end

	return var_0_1
end

function Dorm3dLoader:Ctor(arg_2_1)
	self.legacy = var_0_2()
	self.owned = self.legacy or not arg_2_1

	if self.owned then
		self.loader = AutoLoader.New()
	else
		self.loader = arg_2_1._loader

		if not self.loader then
			error("Dorm3D: bind scene loader during preload")
		end
	end

	if self.legacy then
		self.pending = {}
	end
end

function Dorm3dLoader:GetPrefab(arg_3_1, arg_3_2, arg_3_3, arg_3_4)
	if not self.legacy then
		return self.loader:GetPrefab(arg_3_1, arg_3_2, arg_3_3, arg_3_4)
	end

	assert(arg_3_3, "Dorm3D: legacy GetPrefab requires async")

	local var_3_0 = {}

	return self.loader:GetPrefab(arg_3_1, arg_3_2, function(arg_4_0)
		arg_3_4(arg_4_0, var_3_0)
	end, var_3_0)
end

function Dorm3dLoader:GetAsset(arg_5_1, arg_5_2, arg_5_3, arg_5_4, arg_5_5)
	if not self.legacy then
		return self.loader:GetAsset(arg_5_1, arg_5_2, arg_5_3, arg_5_4, arg_5_5)
	end

	assert(arg_5_4, "Dorm3D: legacy GetAsset requires async")

	local var_5_0 = {}

	return self.loader:LoadReference(arg_5_1, arg_5_2, arg_5_3, function(arg_6_0)
		if IsNil(arg_6_0) then
			warning("Dorm3D: failed to load asset " .. arg_5_1)

			return
		end

		arg_5_5(arg_6_0, var_5_0)
	end, var_5_0)
end

local function var_0_3(arg_7_0, arg_7_1)
	local var_7_0, var_7_1 = HXSet.autoHxShiftPath(arg_7_0, "")

	AssetBundleHelper.LoadAssetBundle(var_7_0, true, true, function(arg_8_0)
		if not EDITOR_TOOL and IsNil(arg_8_0.ab) then
			arg_8_0:ClearDependenciesBundle()

			return arg_7_1(nil)
		end

		AssetBundleHelper.AutoUnloadAssetBundle(arg_8_0, true)
		arg_7_1((EDITOR_TOOL or #arg_8_0:GetAllAssetNames() > 0 or nil) and arg_8_0:LoadAssetSync(var_7_1, typeof(GameObject), false, false))
	end)
end

function Dorm3dLoader:LoadPrefabWithResult(arg_9_1, arg_9_2, arg_9_3)
	if not self.legacy then
		local var_9_0 = GetPrefabRequestPackage.New(arg_9_1, "", true, arg_9_2)

		var_9_0:SetLoadResultCallback(function(arg_10_0)
			if not arg_10_0 then
				arg_9_3()
			end
		end)
		self.loader:StartRequest(var_9_0)

		return var_9_0
	end

	local var_9_1 = {}

	self.pending[var_9_1] = true

	var_0_3(arg_9_1, function(arg_11_0)
		if not self.pending[var_9_1] then
			return
		end

		self.pending[var_9_1] = nil

		if IsNil(arg_11_0) then
			return arg_9_3()
		end

		local var_11_0 = Object.Instantiate(arg_11_0)

		self.loader:RegisterLoaded(var_9_1, var_11_0)
		arg_9_2(var_11_0, var_9_1)
	end)

	return var_9_1
end

function Dorm3dLoader:CancelRequest(arg_12_1)
	if not arg_12_1 or not self.loader then
		return
	end

	if self.legacy then
		self.pending[arg_12_1] = nil

		self.loader:ClearRequest(arg_12_1)
	else
		self.loader:CancelRequest(arg_12_1)
	end
end

function Dorm3dLoader:ClearRequests()
	if not self.owned then
		error("Dorm3D: cannot clear a borrowed scene loader")
	end

	if self.pending then
		table.clear(self.pending)
	end

	self.loader:ClearRequests()
end

function Dorm3dLoader:Dispose()
	if not self.loader then
		return
	end

	if self.pending then
		table.clear(self.pending)
	end

	if self.owned then
		self.loader:Clear()
	end

	self.loader = nil
end

function Dorm3dLoader:LoadFrameInstance(arg_15_1)
	if var_0_2() then
		var_0_3(self, function(arg_16_0)
			arg_15_1(not IsNil(arg_16_0) and Object.Instantiate(arg_16_0) or nil)
		end)
	else
		LoadAnyAsync(self, "", typeof(GameObject), arg_15_1)
	end
end

function Dorm3dLoader:LoadSpriteAsync(arg_17_1, arg_17_2)
	if var_0_2() then
		GetSpriteFromAtlasAsync(self, arg_17_1, arg_17_2)
	else
		LoadSpriteAsync(self, arg_17_1, arg_17_2)
	end
end

local function var_0_4(arg_18_0)
	return string.lower((string.gsub(arg_18_0, "\\", "/")))
end

function Dorm3dLoader:StoreBundle(arg_19_1, arg_19_2)
	if not self.legacy then
		return self.loader:StoreBundle(arg_19_1, function()
			arg_19_2(function(arg_21_0, arg_21_1)
				return AssetBundleHelper.LoadAsset(arg_19_1, arg_21_0, arg_21_1)
			end)
		end)
	end

	return self.loader:LoadBundle(arg_19_1, function(arg_22_0)
		local var_22_0

		if arg_22_0 then
			::label_22_0::

			var_22_0 = EDITOR_TOOL or not IsNil(arg_22_0.ab)
		end

		assert(var_22_0, "Missing Dorm3D bundle: " .. arg_19_1)

		local var_22_1 = {}

		for iter_22_0, iter_22_1 in ipairs(arg_22_0:GetAllAssetNames()) do
			var_22_1[var_0_4(iter_22_1)] = iter_22_1
		end

		arg_19_2(function(arg_23_0, arg_23_1)
			local var_23_0 = var_22_1[var_0_4(arg_23_0)]

			assert(var_23_0, "Missing Dorm3D asset: " .. arg_19_1 .. " / " .. arg_23_0)

			return arg_22_0:LoadAssetSync(var_23_0, arg_23_1, false, false)
		end)
	end)
end

return Dorm3dLoader
