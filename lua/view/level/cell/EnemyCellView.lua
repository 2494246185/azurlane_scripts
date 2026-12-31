local EnemyCellView = class("EnemyCellView")

function EnemyCellView:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetAutoLoader("level", AutoLoader)
end

function EnemyCellView:Ctor()
	self._extraEffectList = {}
end

function EnemyCellView:SetPoolType(arg_3_1)
	self.poolType = arg_3_1
end

function EnemyCellView:GetPoolType()
	return self.poolType
end

function EnemyCellView:ClearExtraEffects()
	self:GetLoader():RemoveInst(self.tf)
	table.clear(self._extraEffectList)
end

function EnemyCellView:LoadExtraEffects(arg_6_1)
	if arg_6_1 and #arg_6_1 > 0 then
		local var_6_0 = "effect/" .. arg_6_1

		self:GetLoader():RegisterInst(self.tf, self:GetLoader():GetPrefab("effect/" .. arg_6_1, arg_6_1, true, function(arg_7_0)
			self._extraEffectList[var_6_0] = arg_7_0

			setParent(arg_7_0, self.tf, false)

			arg_7_0.transform.localScale = arg_7_0.transform.localScale

			self:ResetCanvasOrder()
		end))
	end
end

function EnemyCellView:RefreshEnemyTplIcons(arg_8_1, arg_8_2)
	local var_8_0 = self.tf:Find("random_buff_container")

	if not var_8_0 then
		return
	end

	local var_8_1 = {}

	if arg_8_1.icon_type == 1 then
		if ChapterConst.EnemySize[arg_8_1.type] == 1 or not ChapterConst.EnemySize[arg_8_1.type] then
			table.insert(var_8_1, "xiao")
		elseif ChapterConst.EnemySize[arg_8_1.type] == 2 then
			table.insert(var_8_1, "zhong")
		elseif ChapterConst.EnemySize[arg_8_1.type] == 3 then
			table.insert(var_8_1, "da")
		end
	end

	if arg_8_1.bufficon and #arg_8_1.bufficon > 0 then
		table.insertto(var_8_1, arg_8_1.bufficon)
	end

	underscore(arg_8_2:GetWeather(self.line.row, self.line.column)):chain():filter(function(arg_9_0)
		return arg_9_0 == ChapterConst.FlagWeatherFog
	end):each(function(arg_10_0)
		table.insert(var_8_1, pg.weather_data_template[arg_10_0].buff_icon)
	end)
	setActive(var_8_0, true)
	LevelGrid.AlignListContainer(var_8_0, #var_8_1)

	for iter_8_0, iter_8_1 in ipairs(var_8_1) do
		if #iter_8_1 > 0 then
			self:GetLoader():GetImageSprite("ui/share/ship_gizmos_atlas", iter_8_1, (var_8_0:GetChild(iter_8_0 - 1)))
		end
	end
end

function EnemyCellView:Clear()
	LevelCellView.Clear(self)
	self:ClearExtraEffects()
end

return EnemyCellView
