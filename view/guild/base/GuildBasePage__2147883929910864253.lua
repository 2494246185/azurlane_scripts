local GuildBasePage = class("GuildBasePage", import("...base.BaseSubView"))

function GuildBasePage:getUIName()
	local var_1_0, var_1_1 = self:getTargetUI()
	local var_1_2 = getProxy(GuildProxy):getRawData()

	if not var_1_2 then
		return self.uiname
	end

	local var_1_3 = var_1_2:getFaction()

	if var_1_3 == GuildConst.FACTION_TYPE_BLHX then
		self.uiname = var_1_0
	elseif var_1_3 == GuildConst.FACTION_TYPE_CSZZ then
		self.uiname = var_1_1
	end

	return self.uiname
end

function GuildBasePage:getTargetUI()
	assert(false)
end

return GuildBasePage
