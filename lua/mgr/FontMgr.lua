pg = pg or {}
pg.FontMgr = singletonClass("FontMgr")

local var_0_0 = pg.FontMgr

pg.FontMgr.FONT_NAME_IMPACT = "impact"

function pg.FontMgr.Init(arg_1_0, arg_1_1)
	print("initializing font manager...")

	local var_1_0 = {}

	for iter_1_0, iter_1_1 in pairs({
		weijichuanFont = "weijichuanFont",
		remfont = "remfont",
		chuanjiadanFont = "chuanjiadanFont",
		heitibold = "ZhunYuan_Bold",
		crifont = "crifont",
		heiti = "zhunyuan",
		explofont = "explofont",
		impact = "impact",
		countnumber = "countnumber",
		weaponcountfont = "weaponcountfont",
		missfont = "missfont",
		treatfont = "treatfont",
		MStiffHei = "MStiffHei",
		lvnumber = "lvnumber",
		number = "number",
		sourcehanserifcn = "sourcehanserifcn-bold_0",
		bankgthd = "bankgthd"
	}) do
		table.insert(var_1_0, function(arg_2_0)
			AssetBundleHelper.StoreAssetBundle("font/" .. iter_1_1, arg_2_0)
		end)
	end

	parallelAsync(var_1_0, function(arg_3_0)
		arg_1_1(arg_3_0)
	end)
end

local var_0_1 = {
	ZhunYuan_Bold = true,
	ZhunYuan = true,
	["SourceHanSerifCN-Bold_0"] = true,
	MStiffHei = true
}
local var_0_2

function pg.FontMgr.GetDefaultFont()
	if not var_0_2 or IsNil(var_0_2) then
		var_0_2 = LoadAny("font/zhunyuan", "", typeof(UnityEngine.Font))
	end

	return var_0_2
end

function pg.FontMgr.IsHanCheckExempt(arg_5_0)
	return var_0_1[arg_5_0] == true
end

function pg.FontMgr.FindFirstHanPosition(arg_6_0)
	local var_6_0 = 1

	while var_6_0 <= #arg_6_0 do
		local var_6_1 = string.byte(arg_6_0, var_6_0)

		if var_6_1 < 192 then
			var_6_0 = var_6_0 + 1
		elseif var_6_1 < 224 then
			var_6_0 = var_6_0 + 2
		elseif var_6_1 < 240 then
			local var_6_2, var_6_3 = string.byte(arg_6_0, var_6_0 + 1, var_6_0 + 2)

			if var_6_2 and var_6_3 and var_6_2 >= 128 and var_6_2 <= 191 and var_6_3 >= 128 and var_6_3 <= 191 then
				if var_6_1 % 16 * 4096 + var_6_2 % 64 * 64 + var_6_3 % 64 >= 19968 and var_6_1 % 16 * 4096 + var_6_2 % 64 * 64 + var_6_3 % 64 <= 40959 or var_6_1 % 16 * 4096 + var_6_2 % 64 * 64 + var_6_3 % 64 >= 13312 and var_6_1 % 16 * 4096 + var_6_2 % 64 * 64 + var_6_3 % 64 <= 19903 or var_6_1 % 16 * 4096 + var_6_2 % 64 * 64 + var_6_3 % 64 >= 63744 and var_6_1 % 16 * 4096 + var_6_2 % 64 * 64 + var_6_3 % 64 <= 64255 then
					return var_6_0
				end
			end

			var_6_0 = var_6_0 + 3
		else
			local var_6_4, var_6_5, var_6_6 = string.byte(arg_6_0, var_6_0 + 1, var_6_0 + 3)

			if var_6_1 <= 244 and var_6_4 and var_6_5 and var_6_6 and var_6_4 >= 128 and var_6_4 <= 191 and var_6_5 >= 128 and var_6_5 <= 191 and var_6_6 >= 128 and var_6_6 <= 191 then
				if var_6_1 % 8 * 262144 + var_6_4 % 64 * 4096 + var_6_5 % 64 * 64 + var_6_6 % 64 >= 131072 and var_6_1 % 8 * 262144 + var_6_4 % 64 * 4096 + var_6_5 % 64 * 64 + var_6_6 % 64 <= 192095 or var_6_1 % 8 * 262144 + var_6_4 % 64 * 4096 + var_6_5 % 64 * 64 + var_6_6 % 64 >= 194560 and var_6_1 % 8 * 262144 + var_6_4 % 64 * 4096 + var_6_5 % 64 * 64 + var_6_6 % 64 <= 195103 or var_6_1 % 8 * 262144 + var_6_4 % 64 * 4096 + var_6_5 % 64 * 64 + var_6_6 % 64 >= 196608 and var_6_1 % 8 * 262144 + var_6_4 % 64 * 4096 + var_6_5 % 64 * 64 + var_6_6 % 64 <= 210047 then
					return var_6_0
				end
			end

			var_6_0 = var_6_0 + 4
		end
	end

	return nil
end

function pg.FontMgr.SplitTextAtFirstHan(arg_7_0)
	local var_7_0 = var_0_0.FindFirstHanPosition(arg_7_0)

	if not var_7_0 then
		return arg_7_0, "", nil
	end

	return string.sub(arg_7_0, 1, var_7_0 - 1), string.sub(arg_7_0, var_7_0), var_7_0
end

function pg.FontMgr.SplitTextFontRuns(arg_8_0, arg_8_1, arg_8_2)
	local var_8_0 = {}
	local var_8_1 = {}
	local var_8_2
	local var_8_3
	local var_8_4 = {
		i = true,
		color = true,
		size = true,
		material = true,
		b = true
	}

	local function var_8_5()
		if not var_8_2 then
			return
		end

		for iter_9_0 = #var_8_1, 1, -1 do
			var_8_2[#var_8_2 + 1] = "</" .. var_8_1[iter_9_0].name .. ">"
		end

		var_8_0[#var_8_0 + 1] = {
			text = table.concat(var_8_2),
			useHanFont = var_8_3
		}
		var_8_2 = nil
	end

	local var_8_6 = 1

	while var_8_6 <= #arg_8_0 do
		local var_8_7
		local var_8_8
		local var_8_9
		local var_8_10

		if arg_8_1 and string.byte(arg_8_0, var_8_6) == 60 then
			local var_8_11, var_8_12, var_8_13, var_8_14 = string.find(arg_8_0, "<(/?)(%a+)[^>]*>", var_8_6)

			if var_8_11 == var_8_6 and var_8_4[var_8_14] then
				var_8_9 = var_8_14
				var_8_8 = var_8_13 == "/"
				var_8_7 = var_8_12
				var_8_10 = string.sub(arg_8_0, var_8_6, var_8_12)
			end
		end

		if var_8_7 then
			if var_8_2 then
				var_8_2[#var_8_2 + 1] = var_8_10
			end

			if var_8_8 then
				if var_8_1[#var_8_1] and var_8_1[#var_8_1].name == var_8_9 then
					var_8_1[#var_8_1] = nil
				end
			else
				var_8_1[#var_8_1 + 1] = {
					name = var_8_9,
					token = var_8_10
				}
			end

			var_8_6 = var_8_7 + 1
		else
			local var_8_15 = string.byte(arg_8_0, var_8_6)
			local var_8_16 = var_8_15 < 192 and 1 or var_8_15 < 224 and 2 or var_8_15 < 240 and 3 or 4
			local var_8_17 = string.sub(arg_8_0, var_8_6, var_8_6 + (var_8_15 < 192 and 1 or var_8_15 < 224 and 2 or var_8_15 < 240 and 3 or 4) - 1)
			local var_8_18 = var_8_15 >= 128 and (not arg_8_2 or var_0_0.FindFirstHanPosition(var_8_17) ~= nil)

			if var_8_2 and var_8_3 ~= var_8_18 then
				var_8_5()
			end

			if not var_8_2 then
				var_8_3 = var_8_18
				var_8_2 = {}

				for iter_8_0, iter_8_1 in ipairs(var_8_1) do
					var_8_2[#var_8_2 + 1] = iter_8_1.token
				end
			end

			var_8_2[#var_8_2 + 1] = var_8_17
			var_8_6 = var_8_6 + var_8_16
		end
	end

	var_8_5()

	return var_8_0
end

function pg.FontMgr:CheckTextFontHaveHan(arg_10_1)
	if not self or var_0_0.IsHanCheckExempt(self.name) then
		return false, nil
	end

	local var_10_0 = var_0_0.FindFirstHanPosition(arg_10_1)

	return var_10_0 ~= nil, var_10_0
end
