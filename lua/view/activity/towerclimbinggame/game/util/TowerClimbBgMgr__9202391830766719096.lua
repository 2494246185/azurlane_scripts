local TowerClimbBgMgr = class("TowerClimbBgMgr")
local var_0_1 = {
	{
		"1",
		"2",
		"3"
	},
	{
		"4",
		"5",
		"6"
	},
	{
		"7",
		"8",
		"9"
	}
}

TowerClimbBgMgr.effects = {
	{
		{
			"pata_jiandan",
			{
				0,
				-179.5
			}
		}
	},
	{
		{
			"pata_jiandan",
			{
				0,
				46
			}
		}
	},
	{
		{
			"pata_jiandan",
			{
				0,
				61.5
			}
		}
	},
	{
		{
			"pata_jiandan",
			{
				0,
				-179.5
			}
		}
	},
	{
		{
			"pata_jiandan",
			{
				0,
				46
			}
		}
	},
	{
		{
			"pata_jiandan",
			{
				0,
				61.5
			}
		}
	},
	{
		{
			"pata_kunan",
			{
				0,
				-834.5
			}
		},
		{
			"pata_shandian01",
			{
				370,
				-47.5
			}
		},
		{
			"pata_shandian02",
			{
				370,
				601.5
			}
		}
	},
	{
		{
			"pata_shandian03",
			{
				-210,
				-764
			}
		},
		{
			"pata_shandian04",
			{
				220,
				-259
			}
		},
		{
			"pata_shandian03",
			{
				-210,
				252
			}
		},
		{
			"pata_shandian04",
			{
				252,
				639
			}
		}
	},
	{
		{
			"pata_shandian03",
			{
				-299,
				-99.50002
			}
		},
		{
			"pata_shandian04",
			{
				324,
				174.5
			}
		},
		{
			"pata_kunan",
			{
				0,
				52.5
			}
		}
	}
}

function TowerClimbBgMgr:Ctor(arg_1_1)
	self.tr = arg_1_1
end

function TowerClimbBgMgr:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function TowerClimbBgMgr:Init(arg_3_1, arg_3_2)
	TowerClimbBgMgr.bgMaps = var_0_1[arg_3_1]

	assert(TowerClimbBgMgr.bgMaps, arg_3_1)

	self.list = {
		self.tr:Find("Image1"),
		self.tr:Find("Image2"),
		self.tr:Find("Image3")
	}
	self.names = {}

	local var_3_0 = {}

	for iter_3_0 = 1, 2 do
		setActive(self.list[iter_3_0], false)
		table.insert(var_3_0, function(arg_4_0)
			local var_4_0 = self:GetBg(iter_3_0)

			self:LoadImage(var_4_0, function(arg_5_0)
				setActive(self.list[iter_3_0], true)

				self.list[iter_3_0]:GetComponent(typeof(Image)).sprite = arg_5_0

				self.list[iter_3_0]:GetComponent(typeof(Image)):SetNativeSize()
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

		arg_3_2()
	end)
end

function TowerClimbBgMgr:DoMove(arg_7_1, arg_7_2)
	local var_7_0 = {}
	local var_7_1

	for iter_7_0, iter_7_1 in ipairs(self.list) do
		if iter_7_1 then
			var_7_1 = var_7_1 or iter_7_0

			table.insert(var_7_0, function(arg_8_0)
				LeanTween.value(iter_7_1.gameObject, iter_7_1.anchoredPosition.y, getAnchoredPosition(iter_7_1).y - arg_7_1 * 0.8, 0.2):setOnUpdate(System.Action_float(function(arg_9_0)
					setAnchoredPosition(iter_7_1, {
						y = arg_9_0
					})
				end)):setEase(LeanTweenType.easeOutQuad):setOnComplete(System.Action(arg_8_0))
			end)
		end
	end

	parallelAsync(var_7_0, function()
		self:DoCheck(var_7_1)
		arg_7_2()
	end)
end

function TowerClimbBgMgr:DoCheck(arg_11_1)
	local var_11_0 = self.list[arg_11_1 + 2]
	local var_11_1 = getAnchoredPosition(self.list[arg_11_1])

	if var_11_1.y + self.list[arg_11_1].rect.height + self.list[arg_11_1 + 1].rect.height - self.tr.rect.height >= 50 then
		local var_11_2 = self.list[arg_11_1 + 2]:GetComponent(typeof(Image))
		local var_11_3 = self:GetBg(arg_11_1 + 2)

		if self.names[self.list[arg_11_1 + 2]] ~= var_11_3 then
			self:LoadImage(var_11_3, function(arg_12_0)
				setActive(var_11_0, true)

				var_11_2.sprite = arg_12_0

				var_11_2:SetNativeSize()
			end)
			self:LoadEffect(var_11_3, self.list[arg_11_1 + 2])

			self.names[self.list[arg_11_1 + 2]] = var_11_3
		end
	end

	if math.abs(var_11_1.y) >= self.list[arg_11_1].rect.height then
		self.list[arg_11_1]:GetComponent(typeof(Image)).sprite = nil
		self.names[self.list[arg_11_1]] = nil

		self.list[arg_11_1]:SetAsFirstSibling()

		self.list[arg_11_1 + 3] = self.list[arg_11_1]
		self.list[arg_11_1] = false

		setAnchoredPosition(self.list[arg_11_1], {
			y = getAnchoredPosition(self.list[arg_11_1 + 2]).y + self.list[arg_11_1 + 2].rect.height
		})
		self:ReturnEffect(self.list[arg_11_1])
	end
end

function TowerClimbBgMgr:GetBg(arg_13_1)
	return TowerClimbBgMgr.bgMaps[arg_13_1] or TowerClimbBgMgr.bgMaps[#TowerClimbBgMgr.bgMaps]
end

function TowerClimbBgMgr:LoadImage(arg_14_1, arg_14_2)
	LoadSpriteAsync("clutter/towerclimbing_bg" .. arg_14_1, nil, function(arg_15_0)
		arg_14_2(arg_15_0)
	end)
end

function TowerClimbBgMgr:LoadEffect(arg_16_1, arg_16_2)
	local var_16_0 = TowerClimbBgMgr.effects[tonumber(arg_16_1)]

	if var_16_0 then
		for iter_16_0, iter_16_1 in ipairs(var_16_0) do
			local var_16_1 = iter_16_1[1]
			local var_16_2 = iter_16_1[2]

			self:GetLoader():RemoveInst(arg_16_2)
			self:GetLoader():RegisterInst(arg_16_2, self:GetLoader():GetPrefab("ui/" .. iter_16_1[1], "", true, function(arg_17_0)
				arg_17_0.name = var_16_1

				SetParent(arg_17_0, arg_16_2)

				arg_17_0.transform.anchoredPosition3D = Vector3(var_16_2[1], var_16_2[2], -200)

				setActive(arg_17_0, true)
			end))
		end
	end
end

function TowerClimbBgMgr:ReturnEffect(arg_18_1)
	self:GetLoader():RemoveInst(arg_18_1)
end

function TowerClimbBgMgr:Clear()
	eachChild(self.tr, function(arg_20_0)
		arg_20_0:GetComponent(typeof(Image)).sprite = nil

		self:ReturnEffect(arg_20_0)
	end)

	self.list = nil
	self.names = nil
end

return TowerClimbBgMgr
