local BeachGuardAsset = class("BeachGuardAsset")

BeachGuardAsset.card_asset_path = "beachguardgameassets/char_icon"
BeachGuardAsset.cardQ_asset_path = "beachguardgameassets/char_Qicon"
BeachGuardAsset.map_asset_path = "beachguardgameassets/map"
BeachGuardAsset.char_asset_path = "beachguardgameassets/char"
BeachGuardAsset.bullet_asset_path = "beachguardgameassets/bullet"
BeachGuardAsset.effect_asset_path = "beachguardgameassets/effect"

function BeachGuardAsset:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function BeachGuardAsset:Ctor(arg_2_1)
	self._tf = arg_2_1
end

function BeachGuardAsset:getCardIcon()
	return LoadSprite(BeachGuardAsset.card_asset_path, self)
end

function BeachGuardAsset:getCardQIcon()
	return LoadSprite(BeachGuardAsset.cardQ_asset_path, self)
end

function BeachGuardAsset:getBeachMap()
	return LoadSprite(BeachGuardAsset.map_asset_path, self)
end

BeachGuardAsset.requestList = {}

function BeachGuardAsset:getChar()
	local var_6_0

	table.insert(BeachGuardAsset.requestList, self:GetLoader():GetPrefab(BeachGuardAsset.char_asset_path, self, false, function(arg_7_0)
		var_6_0 = arg_7_0
	end))

	return tf(nil)
end

function BeachGuardAsset:getBullet()
	local var_8_0

	table.insert(BeachGuardAsset.requestList, self:GetLoader():GetPrefab(BeachGuardAsset.bullet_asset_path, self, false, function(arg_9_0)
		var_8_0 = arg_9_0
		GetOrAddComponent(var_8_0, typeof(CanvasGroup)).blocksRaycasts = false
	end))

	return tf(nil)
end

function BeachGuardAsset:getEffect()
	local var_10_0

	table.insert(BeachGuardAsset.requestList, self:GetLoader():GetPrefab(BeachGuardAsset.effect_asset_path, self, false, function(arg_11_0)
		var_10_0 = arg_11_0
		GetOrAddComponent(var_10_0, typeof(CanvasGroup)).blocksRaycasts = false
	end))

	return tf(nil)
end

function BeachGuardAsset.clear()
	for iter_12_0, iter_12_1 in ipairs(BeachGuardAsset.requestList) do
		self:GetLoader():CancelRequest(iter_12_1)
	end

	BeachGuardAsset.requestList = {}
end

return BeachGuardAsset
