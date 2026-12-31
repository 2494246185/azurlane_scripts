pg = pg or {}
pg.ShaderMgr = singletonClass("ShaderMgr")

function pg.ShaderMgr.Init(arg_1_0, arg_1_1)
	print("initializing shader manager...")
	Shader.DisableKeyword("LOW_DEVICE_PERFORMANCE")

	local var_1_0 = {
		function(arg_2_0)
			AssetBundleHelper.LoadShaderAndCached("shader", arg_2_0)
		end,
		function(arg_3_0)
			AssetBundleHelper.LoadShaderAndCached("l2dshader", arg_3_0)
		end,
		function(arg_4_0)
			AssetBundleHelper.LoadShaderAndCached("spineshader", arg_4_0)
		end,
		function(arg_5_0)
			arg_5_0()
		end
	}

	;(function(arg_6_0)
		AssetBundleHelper.LoadShaderAndCached("custom_builtin", arg_6_0)
	end)(function()
		parallelAsync(var_1_0, function()
			arg_1_1()
		end)
	end)
end

function pg.ShaderMgr.GetShader(arg_9_0, arg_9_1)
	return (AssetBundleHelper.GetShader(arg_9_1))
end

function pg.ShaderMgr:GetBlurMaterialSync()
	if self.blurMaterial ~= nil then
		return self.blurMaterial
	else
		self.blurMaterial = Material.New((self:GetShader("Hidden/MobileBlur")))

		self.blurMaterial:SetVector("_Parameter", Vector4.New(1, -1, 0, 0))

		return self.blurMaterial
	end
end

function pg.ShaderMgr:BlurTexture(arg_11_1)
	local var_11_0 = UnityEngine.RenderTexture.GetTemporary(Screen.width * 0.25, Screen.height * 0.25, 0)
	local var_11_1 = UnityEngine.RenderTexture.GetTemporary(Screen.width * 0.25, Screen.height * 0.25, 0)

	var_11_0.filterMode = UnityEngine.FilterMode.Bilinear

	local var_11_2 = self:GetBlurMaterialSync()

	UnityEngine.Graphics.Blit(arg_11_1, var_11_0, var_11_2, 0)

	for iter_11_0 = 0, 1 do
		var_11_2:SetVector("_Parameter", Vector4.New(1 + iter_11_0, -1 - iter_11_0, 0, 0))
		UnityEngine.Graphics.Blit(var_11_0, var_11_1, var_11_2, 1)
		UnityEngine.Graphics.Blit(var_11_1, var_11_0, var_11_2, 2)
	end

	UnityEngine.RenderTexture.ReleaseTemporary(var_11_1)

	return var_11_0
end

function pg.ShaderMgr:SetSpineUIOutline(arg_12_1, arg_12_2)
	local var_12_0 = Material.New((self:GetShader("M02/Unlit Colored_Alpha_UI_Outline")))

	var_12_0:SetColor("_OutlineColor", arg_12_2)
	var_12_0:SetFloat("_OutlineWidth", 5.75)
	var_12_0:SetFloat("_ThresholdEnd", 0.2)

	GetComponent(arg_12_1, "SkeletonGraphic").material = var_12_0
end

function pg.ShaderMgr.DelSpineUIOutline(arg_13_0, arg_13_1)
	GetComponent(arg_13_1, "SkeletonGraphic").material = nil
end
