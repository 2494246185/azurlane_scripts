local EffectPlayer = class("EffectPlayer")

function EffectPlayer:Ctor(arg_1_1)
	self.callbacks = arg_1_1
end

function EffectPlayer:Play(arg_2_1, arg_2_2)
	self.callbacks.cancelConfigLoad()

	if self.configPath == arg_2_1 and self.player then
		self.player:Play(arg_2_2)

		return
	end

	self:ClearPlayer()

	self.configPath = arg_2_1

	self.callbacks.loadConfig(arg_2_1, function(arg_3_0)
		self.player = EffectPlayback.EffectPlayer.Create(arg_3_0, self.callbacks.resolveMount)

		self.player:Play(arg_2_2)
	end)
end

function EffectPlayer:Stop()
	self.callbacks.cancelConfigLoad()

	if self.player then
		self.player:Stop()
	end
end

function EffectPlayer:ClearPlayer()
	if self.player then
		self.player:Dispose()

		self.player = nil
	end

	self.configPath = nil
end

function EffectPlayer:Clear()
	self.callbacks.cancelConfigLoad()
	self:ClearPlayer()
end

function EffectPlayer:Dispose()
	self:Clear()

	self.callbacks = nil
end

return EffectPlayer
