local CourtYardBGAgent = class("CourtYardBGAgent", import(".CourtYardAgent"))

function CourtYardBGAgent:Ctor(arg_1_1)
	CourtYardBGAgent.super.Ctor(self, arg_1_1)

	self.prefab = nil
end

function CourtYardBGAgent:Switch(arg_2_1, arg_2_2)
	if not arg_2_2 then
		return
	end

	if self.prefab then
		local var_2_0 = self.prefab.name or ""

		if arg_2_1 and var_2_0 ~= arg_2_2 then
			self:LoadBG(arg_2_2)
		elseif arg_2_1 and var_2_0 == arg_2_2 then
			-- block empty
		elseif not arg_2_1 and var_2_0 == arg_2_2 then
			self:Clear()
		end
	end

	assert(false)
end

function CourtYardBGAgent:LoadBG(arg_3_1)
	assert(not self.request)

	self.request = self:GetLoader():GetPrefab("BackyardBG/" .. arg_3_1, arg_3_1, true, function(arg_4_0)
		arg_4_0.name = arg_3_1

		setParent(arg_4_0, self._tf)
		arg_4_0.transform:SetAsFirstSibling()
		setActive(arg_4_0, true)

		self.prefab = arg_4_0
	end)
end

function CourtYardBGAgent:Clear()
	if self.request then
		self:GetLoader():CancelRequest(self.request)

		self.request = nil
	end

	self.prefab = nil
end

function CourtYardBGAgent:ClearByName(arg_6_1)
	if self.prefab and self.prefab.name == arg_6_1 then
		self:Clear()
	end
end

function CourtYardBGAgent:Dispose()
	self:Clear(true)

	self.exited = true
end

return CourtYardBGAgent
