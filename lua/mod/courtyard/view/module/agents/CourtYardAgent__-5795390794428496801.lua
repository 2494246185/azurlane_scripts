local CourtYardAgent = class("CourtYardAgent")

function CourtYardAgent:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetBaseLoader()
end

function CourtYardAgent:Ctor(arg_2_1)
	setmetatable(self, {
		__index = function(arg_3_0, arg_3_1)
			local var_3_0 = rawget(arg_3_0, "class")

			return (var_3_0[arg_3_1] or nil) and (var_3_0[arg_3_1] or arg_2_1[arg_3_1])
		end
	})
end

function CourtYardAgent:Dispose()
	return
end

return CourtYardAgent
