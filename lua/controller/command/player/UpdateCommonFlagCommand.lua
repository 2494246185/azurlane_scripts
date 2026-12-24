local UpdateCommonFlagCommand = class("UpdateCommonFlagCommand", pm.SimpleCommand)

function UpdateCommonFlagCommand:execute(arg_1_1)
	local var_1_0 = tonumber(arg_1_1:getBody().flagID)

	pg.ConnectionMgr.GetInstance():Send(11019, {
		flag_id = var_1_0
	}, 11020, function(arg_2_0)
		local var_2_0 = getProxy(PlayerProxy)

		if var_2_0 then
			local var_2_1 = var_2_0:getData()

			var_2_1:UpdateCommonFlag(var_1_0, true)
			var_2_0:updatePlayer(var_2_1)
		end
	end)
end

return UpdateCommonFlagCommand
