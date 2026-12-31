local MapWeatherCellView = class("MapWeatherCellView", import(".StaticCellView"))

function MapWeatherCellView:Ctor(...)
	MapWeatherCellView.super.Ctor(self, ...)

	self.weatherPrefabs = {}
end

function MapWeatherCellView:GetOrder()
	return ChapterConst.CellPriorityUpperEffect
end

function MapWeatherCellView:Update(arg_3_1)
	if IsNil(self.go) then
		self:PrepareBase("weathers" .. self.line.row .. "_" .. self.line.column)
	end

	for iter_3_0, iter_3_1 in ipairs(arg_3_1) do
		if not self.weatherPrefabs[iter_3_1] then
			self.weatherPrefabs[iter_3_1] = true

			if pg.weather_data_template[iter_3_1].icon and #pg.weather_data_template[iter_3_1].icon > 0 then
				self.weatherPrefabs[iter_3_1] = self:GetLoader():GetPrefab("ui/" .. pg.weather_data_template[iter_3_1].icon, pg.weather_data_template[iter_3_1].icon, true, function(arg_4_0)
					setParent(arg_4_0, self.tf)
					setActive(arg_4_0, true)
					self:OnLoadedPrefab(arg_4_0, iter_3_1)
				end)
			end
		end
	end

	for iter_3_2, iter_3_3 in pairs(self.weatherPrefabs) do
		if not table.contains(arg_3_1, iter_3_2) then
			self.weatherPrefabs[iter_3_2] = nil

			if isa(iter_3_3, RequestPackage) then
				self:GetLoader():CancelRequest(iter_3_3)
			end
		end
	end
end

function MapWeatherCellView:Clear()
	for iter_5_0, iter_5_1 in pairs(self.weatherPrefabs) do
		if isa(iter_5_1, RequestPackage) then
			self:GetLoader():CancelRequest(iter_5_1)
		end
	end

	table.clear(self.weatherPrefabs)
	MapWeatherCellView.super.Clear(self)
end

function MapWeatherCellView:OnLoadedPrefab(arg_6_1, arg_6_2)
	if arg_6_2 == ChapterConst.FlagWeatherFog then
		local var_6_0 = tf(arg_6_1).childCount
		local var_6_1 = math.random(1, var_6_0)

		for iter_6_0 = 1, var_6_0 do
			setActive(tf(arg_6_1):GetChild(iter_6_0 - 1), iter_6_0 == var_6_1)
		end
	elseif arg_6_2 == ChapterConst.FlagWeatherFogVisible then
		local var_6_2 = WorldConst.Pos2FogRes(self.line.row, self.line.column)

		eachChild(tf(arg_6_1), function(arg_7_0, arg_7_1)
			setActive(arg_7_0, arg_7_0.name == var_6_2)
		end)
	end
end

return MapWeatherCellView
