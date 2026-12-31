local CourtYardEffectAgent = class("CourtYardEffectAgent", import(".CourtYardAgent"))

function CourtYardEffectAgent:Ctor(arg_1_1)
	CourtYardEffectAgent.super.Ctor(self, arg_1_1)

	self.effects = {}
	self.counts = {}
end

function CourtYardEffectAgent:EnableEffect(arg_2_1)
	if not arg_2_1 then
		return
	end

	if self.effects[arg_2_1] then
		self.counts[arg_2_1] = (self.counts[arg_2_1] or 0) + 1

		return
	end

	pg.UIMgr.GetInstance():LoadingOn()

	self.effects[arg_2_1] = self:GetLoader():GetPrefab("ui/" .. arg_2_1, arg_2_1, true, function(arg_3_0)
		pg.UIMgr.GetInstance():LoadingOff()

		arg_3_0.name = arg_2_1

		setParent(arg_3_0, self.effectContainer)
		setActive(arg_3_0, true)

		self.counts[arg_2_1] = (self.counts[arg_2_1] or 0) + 1
	end)
end

function CourtYardEffectAgent:DisableEffect(arg_4_1)
	if not self.effects[arg_4_1] then
		return
	end

	self.counts[arg_4_1] = (self.counts[arg_4_1] or 0) - 1

	if self.counts[arg_4_1] <= 0 then
		self:GetLoader():CancelRequest(self.effects[arg_4_1])

		self.effects[arg_4_1] = nil
	end
end

function CourtYardEffectAgent:Dispose()
	for iter_5_0, iter_5_1 in pairs(self.effects) do
		self:GetLoader():CancelRequest(iter_5_1)
	end

	self.effects = nil
	self.counts = nil
end

return CourtYardEffectAgent
