AssetBundleHelper = {}

local var_0_0 = ResourceMgr.Inst

function AssetBundleHelper.LoadAsset(arg_1_0, arg_1_1, arg_1_2)
	arg_1_0 = string.lower(arg_1_0)

	return var_0_0:LoadAsset(arg_1_0, arg_1_1, arg_1_2)
end

function AssetBundleHelper.LoadAssetAsync(arg_2_0, arg_2_1, arg_2_2, arg_2_3)
	arg_2_0 = string.lower(arg_2_0)

	var_0_0:LoadAssetAsync(arg_2_0, arg_2_1, arg_2_2, arg_2_3)
end

function AssetBundleHelper.LoadManyAssets(arg_3_0, arg_3_1, arg_3_2)
	arg_3_0 = string.lower(arg_3_0)

	return (var_0_0:LoadManyAssets(arg_3_0, arg_3_1, arg_3_2):ToTable())
end

function AssetBundleHelper.LoadAllAssets(arg_4_0, arg_4_1, arg_4_2)
	arg_4_0 = string.lower(arg_4_0)

	return (var_0_0:LoadAllAssets(arg_4_0, arg_4_1):ToTable())
end

function AssetBundleHelper.LoadAllAssetsAsync(arg_5_0, arg_5_1, arg_5_2)
	arg_5_0 = string.lower(arg_5_0)

	var_0_0:LoadAllAssetsAsync(arg_5_0, arg_5_1, function(arg_6_0)
		existCall(arg_5_2, (arg_6_0:ToTable()))
	end)
end

function AssetBundleHelper.StoreAssetBundle(arg_7_0, arg_7_1)
	arg_7_0 = string.lower(arg_7_0)

	var_0_0:StoreAssetBundle(arg_7_0, arg_7_1)
end

function AssetBundleHelper.UnstoreAssetBundle(arg_8_0, arg_8_1)
	arg_8_0 = string.lower(arg_8_0)

	var_0_0:UnstoreAssetBundle(arg_8_0, arg_8_1)
end

function AssetBundleHelper.BundleExist(arg_9_0)
	arg_9_0 = string.lower(arg_9_0)

	return var_0_0:BundleExist(arg_9_0)
end

function AssetBundleHelper.LoadShaderAndCached(arg_10_0, arg_10_1)
	arg_10_0 = string.lower(arg_10_0)

	var_0_0:LoadShaderAndCached(arg_10_0, arg_10_1)
end

function AssetBundleHelper.GetShader(arg_11_0)
	return var_0_0:GetShader(arg_11_0)
end

function AssetBundleHelper.GetTotalRefList(arg_12_0)
	if not arg_12_0 or #arg_12_0 == 0 then
		return {}
	else
		return var_0_0:GetTotalRefList(arg_12_0):ToTable()
	end
end

function AssetBundleHelper.UnloadUnusedAssetBundles()
	return var_0_0:UnloadUnusedAssetBundles()
end

function AssetBundleHelper.ResUnloadAsync()
	return var_0_0:ResUnloadAsync()
end

return AssetBundleHelper
