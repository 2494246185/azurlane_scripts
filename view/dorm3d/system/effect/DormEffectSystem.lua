local DormEffectSystem = class("DormEffectSystem", import("view.dorm3d.Core.BaseSystem"))

DormEffectSystem.PLAY_EFFECT = "DormEffectSystem.PLAY_EFFECT"
DormEffectSystem.STOP_EFFECT = "DormEffectSystem.STOP_EFFECT"
DormEffectSystem.CLEAR_EFFECT = "DormEffectSystem.CLEAR_EFFECT"

function DormEffectSystem:OnInit()
	self.effects = DormEffectPlayer.New(self.scene)
end

function DormEffectSystem:RegisterEvents()
	self:Bind(DormEffectSystem.PLAY_EFFECT, function(arg_3_0, arg_3_1)
		self:PlayEffect(arg_3_1)
	end)
	self:Bind(DormEffectSystem.STOP_EFFECT, function()
		self.effects:Stop()
	end)
	self:Bind(DormEffectSystem.CLEAR_EFFECT, function()
		self.effects:Clear()
	end)
end

function DormEffectSystem.GetInterests()
	return {
		DormEffectSystem.PLAY_EFFECT,
		DormEffectSystem.STOP_EFFECT,
		DormEffectSystem.CLEAR_EFFECT,
		"RoomIKSystem.PLAY_EFFECT"
	}
end

function DormEffectSystem:OnHandleNotification(arg_7_1, arg_7_2)
	if arg_7_1 == DormEffectSystem.PLAY_EFFECT or arg_7_1 == "RoomIKSystem.PLAY_EFFECT" then
		self:PlayEffect(arg_7_2.data)
	elseif arg_7_1 == DormEffectSystem.STOP_EFFECT then
		self.effects:Stop()
	elseif arg_7_1 == DormEffectSystem.CLEAR_EFFECT then
		self.effects:Clear()
	end
end

function DormEffectSystem:PlayEffect(arg_8_1)
	if not arg_8_1 or #arg_8_1 == 0 then
		self.effects:Stop()

		return
	end

	self.effects:Play(arg_8_1[1], arg_8_1[2])
end

function DormEffectSystem:OnDispose()
	self.effects:Dispose()
end

return DormEffectSystem
