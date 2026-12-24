local CatterySettlementCard = class("CatterySettlementCard")

function CatterySettlementCard:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

local var_0_1 = 1

function CatterySettlementCard:Ctor(arg_2_1)
	self.tr = arg_2_1
	self.go = arg_2_1.gameObject
	self.emptyTF = findTF(self.tr, "empty")
	self.commanderTF = findTF(self.tr, "commander")
	self.nameTxt = findTF(self.commanderTF, "name"):GetComponent(typeof(Text))
	self.char = findTF(self.commanderTF, "mask/char")
	self.expTxt = findTF(self.commanderTF, "exp/Text"):GetComponent(typeof(Text))
	self.slider = findTF(self.commanderTF, "exp_bar"):GetComponent(typeof(Slider))
	self.levelTxt = findTF(self.commanderTF, "level"):GetComponent(typeof(Text))
end

function CatterySettlementCard:Update(arg_3_1, arg_3_2)
	self.cattery = arg_3_1
	self.exp = arg_3_2

	local var_3_0 = arg_3_1:ExistCommander()

	if var_3_0 then
		self:UpdateCommander()
	end

	setActive(self.emptyTF, not var_3_0)
	setActive(self.commanderTF, var_3_0)
end

function CatterySettlementCard:UpdateCommander()
	local var_4_0 = self.cattery:GetCommander()
	local var_4_1 = self:GetOldCommander(var_4_0, self.exp)

	self.oldCommander = var_4_1
	self.commander = var_4_0

	self:LoadCommander(var_4_0)

	self.slider.value = var_4_1.exp / var_4_1:getNextLevelExp()
	self.levelTxt.text = "LV." .. var_4_1:getLevel()
	self.expTxt.text = var_4_1.exp .. "/" .. var_4_1:getNextLevelExp()
	self.nameTxt.text = var_4_1:getName()
end

function CatterySettlementCard:InitAnim(arg_5_1)
	local var_5_0 = self.commander:getNextLevelExp()
	local var_5_1 = self.commander.exp / var_5_0

	if self.oldCommander:getLevel() < self.commander:getLevel() then
		table.insert(arg_5_1, function(arg_6_0)
			self:DoUpgradeAnim(arg_6_0)
		end)
	else
		table.insert(arg_5_1, function(arg_7_0)
			self:AddExpAnim(self.slider.value, var_5_1, self.oldCommander.exp, self.commander.exp, var_5_0, arg_7_0)
		end)
	end
end

function CatterySettlementCard:Action(arg_8_1)
	if not self.commander then
		arg_8_1()

		return
	end

	local var_8_0 = {}

	self:InitAnim(var_8_0)
	parallelAsync(var_8_0, arg_8_1)
end

function CatterySettlementCard:DoUpgradeAnim(arg_9_1)
	local var_9_0 = self.oldCommander:getLevel()
	local var_9_1 = var_9_0
	local var_9_2 = self.commander:getNextLevelExp()
	local var_9_3 = self.commander.exp / var_9_2

	local function var_9_4()
		var_9_1 = var_9_1 + 1
		self.levelTxt.text = "LV." .. var_9_1
	end

	local var_9_5 = {}
	local var_9_6 = var_9_0 + 1

	table.insert(var_9_5, function(arg_11_0)
		local var_11_0 = self.oldCommander:getNextLevelExp()

		self:AddExpAnim(self.slider.value, 1, self.oldCommander.exp, var_11_0, var_11_0, function()
			var_9_4()
			arg_11_0()
		end)
	end)

	while var_9_6 ~= self.commander:getLevel() do
		var_9_6 = var_9_6 + 1

		table.insert(var_9_5, function(arg_13_0)
			local var_13_0 = self.oldCommander:getConfigExp(var_9_1)

			self:AddExpAnim(0, 1, 0, var_13_0, var_13_0, function()
				var_9_4()
				arg_13_0()
			end)
		end)
	end

	table.insert(var_9_5, function(arg_15_0)
		self:AddExpAnim(0, var_9_3, 0, self.commander.exp, var_9_2, arg_15_0)
	end)
	seriesAsync(var_9_5, arg_9_1)
end

function CatterySettlementCard:LoadCommander(arg_16_1)
	self:ReturnCommander()

	self.painting = arg_16_1:getPainting()

	self:GetLoader():GetPaintingPrefab({
		self.char,
		self.painting,
		"result",
		nil,
		"commanderpainting/"
	}, false, nil)
end

function CatterySettlementCard:ReturnCommander()
	if self.painting then
		self:GetLoader():RemoveInst(self.char)

		self.painting = nil
	end
end

function CatterySettlementCard:Clear()
	if LeanTween.isTweening(go(self.slider)) then
		LeanTween.cancel(go(self.slider))
	end

	if LeanTween.isTweening(go(self.expTxt)) then
		LeanTween.cancel(go(self.expTxt))
	end
end

function CatterySettlementCard:Dispose()
	self:Clear()
	self:ReturnCommander()
end

function CatterySettlementCard:GetOldCommander(arg_20_1, arg_20_2)
	local var_20_0 = Clone(arg_20_1)

	var_20_0:ReduceExp(arg_20_2)

	return var_20_0
end

function CatterySettlementCard:AddExpAnim(arg_21_1, arg_21_2, arg_21_3, arg_21_4, arg_21_5, arg_21_6)
	parallelAsync({
		function(arg_22_0)
			LeanTween.value(go(self.slider), arg_21_1, arg_21_2, var_0_1):setOnUpdate(System.Action_float(function(arg_23_0)
				self.slider.value = arg_23_0
			end)):setOnComplete(System.Action(arg_22_0))
		end,
		function(arg_24_0)
			LeanTween.value(go(self.expTxt), arg_21_3, arg_21_4, var_0_1):setOnUpdate(System.Action_float(function(arg_25_0)
				self.expTxt.text = "<color=#94d53eFF>" .. math.ceil(arg_25_0) .. "/</color>" .. "<color=" .. self:GetColor() .. ">" .. arg_21_5 .. "</color>"
			end)):setOnComplete(System.Action(arg_24_0))
		end
	}, function()
		if arg_21_6 then
			arg_21_6()
		end
	end)
end

function CatterySettlementCard:GetColor()
	return "#9f9999"
end

return CatterySettlementCard
