local BuySkinGiveGiftActivity = class("BuySkinGiveGiftActivity", import("model.vo.Activity"))

function BuySkinGiveGiftActivity:GetTargetCount()
	return self:getConfig("config_data")[1]
end

function BuySkinGiveGiftActivity:GetOwnedSkinCount()
	local var_2_0 = getProxy(ShipSkinProxy)
	local var_2_1 = 0

	for iter_2_0, iter_2_1 in ipairs(self:GetSkinIds()) do
		if var_2_0:hasNonLimitSkin(iter_2_1) then
			var_2_1 = var_2_1 + 1
		end
	end

	return var_2_1
end

function BuySkinGiveGiftActivity:GetAward()
	return Drop.Create(self:getConfig("config_data")[2])
end

function BuySkinGiveGiftActivity:GetSkinIds()
	return self:getConfig("config_data")[3]
end

function BuySkinGiveGiftActivity:IsAwardGot()
	return self.data1 == 1
end

function BuySkinGiveGiftActivity:CanGetAward()
	return not self:isEnd() and not self:IsAwardGot() and self:GetOwnedSkinCount() >= self:GetTargetCount()
end

function BuySkinGiveGiftActivity:ShouldShowSkinTag(arg_7_1)
	return not self:isEnd() and not self:IsAwardGot() and self:GetOwnedSkinCount() < self:GetTargetCount() and table.contains(self:GetSkinIds(), arg_7_1)
end

function BuySkinGiveGiftActivity:SetAwardGot()
	self.data1 = 1
end

function BuySkinGiveGiftActivity:readyToAchieve()
	return self:CanGetAward()
end

return BuySkinGiveGiftActivity
