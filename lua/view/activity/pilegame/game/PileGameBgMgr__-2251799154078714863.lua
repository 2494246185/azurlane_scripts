local PileGameBgMgr = class("PileGameBgMgr")

PileGameBgMgr.bgMaps = {
	"1",
	"2",
	"3",
	"4",
	"5",
	"6",
	"7",
	"8",
	"9",
	"10",
	"11",
	"12"
}
PileGameBgMgr.effects = {
	nil,
	"diediele_1yanhua",
	nil,
	"diediele_2liuxin",
	"diediele_2liuxin",
	[12] = "diediele_3xinxin"
}

function PileGameBgMgr:Ctor(arg_1_1)
	self.tr = arg_1_1
end

function PileGameBgMgr:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function PileGameBgMgr:Init(arg_3_1)
	self.list = {
		self.tr:Find("Image1"),
		self.tr:Find("Image2"),
		self.tr:Find("Image3")
	}
	self.names = {}
	self.requestDic = {}

	local var_3_0 = {}

	for iter_3_0 = 1, 2 do
		setActive(self.list[iter_3_0], false)
		table.insert(var_3_0, function(arg_4_0)
			local var_4_0 = self:GetBg(iter_3_0)

			self:LoadImage(var_4_0, function(arg_5_0)
				setActive(self.list[iter_3_0], true)

				self.list[iter_3_0]:GetComponent(typeof(Image)).sprite = arg_5_0

				arg_4_0()
			end)

			self.names[self.list[iter_3_0]] = var_4_0

			self:LoadEffect(var_4_0, self.list[iter_3_0])
		end)
	end

	seriesAsync(var_3_0, function()
		local var_6_0 = 0

		for iter_6_0, iter_6_1 in ipairs(self.list) do
			if self.list[iter_6_0 - 1] then
				var_6_0 = var_6_0 + self.list[iter_6_0 - 1].rect.height
			end

			setAnchoredPosition(iter_6_1, {
				z = 0,
				x = 0,
				y = var_6_0
			})
		end

		arg_3_1()
	end)
end

function PileGameBgMgr:DoMove(arg_7_1)
	local var_7_0

	for iter_7_0, iter_7_1 in ipairs(self.list) do
		if iter_7_1 then
			local var_7_2

			if not var_7_0 then
				var_7_0 = iter_7_0
				var_7_2 = {}
			end

			var_7_2.y = getAnchoredPosition(iter_7_1).y - arg_7_1

			setAnchoredPosition(iter_7_1, var_7_2)
		end
	end

	self:DoCheck(var_7_0)
end

function PileGameBgMgr:DoCheck(arg_8_1)
	local var_8_0 = self.list[arg_8_1 + 2]
	local var_8_1 = getAnchoredPosition(self.list[arg_8_1])

	if var_8_1.y + self.list[arg_8_1].rect.height + self.list[arg_8_1 + 1].rect.height - self.tr.rect.height >= 50 then
		local var_8_2 = self.list[arg_8_1 + 2]:GetComponent(typeof(Image))
		local var_8_3 = self:GetBg(arg_8_1 + 2)

		if self.names[self.list[arg_8_1 + 2]] ~= var_8_3 then
			self:LoadImage(var_8_3, function(arg_9_0)
				setActive(var_8_0, true)

				var_8_2.sprite = arg_9_0

				var_8_2:SetNativeSize()
			end)
			self:LoadEffect(var_8_3, self.list[arg_8_1 + 2])

			self.names[self.list[arg_8_1 + 2]] = var_8_3
		end
	end

	if math.abs(var_8_1.y) >= self.list[arg_8_1].rect.height then
		self.list[arg_8_1]:GetComponent(typeof(Image)).sprite = nil
		self.names[self.list[arg_8_1]] = nil

		self.list[arg_8_1]:SetAsFirstSibling()

		self.list[arg_8_1 + 3] = self.list[arg_8_1]
		self.list[arg_8_1] = false

		setAnchoredPosition(self.list[arg_8_1], {
			y = getAnchoredPosition(self.list[arg_8_1 + 2]).y + self.list[arg_8_1 + 2].rect.height
		})
		self:ReturnEffect(self.list[arg_8_1])
	end
end

function PileGameBgMgr:GetBg(arg_10_1)
	return PileGameBgMgr.bgMaps[arg_10_1] or PileGameBgMgr.bgMaps[#PileGameBgMgr.bgMaps]
end

function PileGameBgMgr:LoadImage(arg_11_1, arg_11_2)
	LoadSpriteAsync("clutter/bg" .. arg_11_1, nil, function(arg_12_0)
		arg_11_2(arg_12_0)
	end)
end

function PileGameBgMgr:LoadEffect(arg_13_1, arg_13_2)
	local var_13_0 = PileGameBgMgr.effects[tonumber(arg_13_1)]

	if var_13_0 then
		if self.requestDic[var_13_0] then
			self:GetLoader():CancelRequest(self.requestDic[var_13_0])

			self.requestDic[var_13_0] = nil
		end

		self:GetLoader():RemoveInst(arg_13_2)
		self:GetLoader():RegisterInst(arg_13_2, self:GetLoader():GetPrefab("ui/" .. var_13_0, "", true, function(arg_14_0)
			arg_14_0.name = var_13_0

			SetParent(arg_14_0, arg_13_2)
			setActive(arg_14_0, true)
		end))
	end
end

function PileGameBgMgr:ReturnEffect(arg_15_1)
	self:GetLoader():RemoveInst(arg_15_1)
end

function PileGameBgMgr:Clear()
	eachChild(self.tr, function(arg_17_0)
		arg_17_0:GetComponent(typeof(Image)).sprite = nil

		self:ReturnEffect(arg_17_0)
	end)

	self.list = nil
	self.names = nil
end

return PileGameBgMgr
