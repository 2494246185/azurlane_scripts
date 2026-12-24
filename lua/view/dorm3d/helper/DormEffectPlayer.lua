local DormEffectPlayer = class("DormEffectPlayer", EffectPlayer)

function DormEffectPlayer:Ctor(arg_1_1)
	self.scene = arg_1_1

	local var_1_0 = Dorm3dLoader.New()

	DormEffectPlayer.super.Ctor(self, {
		loadConfig = function(arg_2_0, arg_2_1)
			var_1_0:GetAsset(arg_2_0, "", typeof(EffectPlayback.EffectConfigAsset), true, arg_2_1)
		end,
		cancelConfigLoad = function()
			var_1_0:ClearRequests()
		end,
		resolveMount = function(arg_4_0)
			return self:ResolveMount(arg_4_0)
		end
	})
end

function DormEffectPlayer:ResolveMount(arg_5_1)
	local var_5_0

	if arg_5_1.type == "dorm.furniture" then
		local var_5_1 = self.scene:GetExtraSystem(FurnitureSystem)

		var_5_0 = var_5_1 and var_5_1:GetFurnitureRoot(arg_5_1.furnitureId)
	elseif arg_5_1.type == "dorm.character" then
		local var_5_2 = self.scene:GetCurrentLadyEnv()

		var_5_0 = var_5_2 and tf(var_5_2.lady)
	end

	if IsNil(var_5_0) then
		return nil
	end

	return arg_5_1.path == "" and var_5_0 or var_5_0:Find(arg_5_1.path)
end

function DormEffectPlayer:Dispose()
	DormEffectPlayer.super.Dispose(self)

	self.scene = nil
end

return DormEffectPlayer
