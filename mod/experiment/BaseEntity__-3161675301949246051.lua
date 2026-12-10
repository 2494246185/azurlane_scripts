local BaseEntity = class("BaseEntity", import(".BaseDispatcher"))

BaseEntity.Fields = {}
BaseEntity.Listeners = {}

local var_0_1 = {
	__index = function(arg_1_0, arg_1_1)
		local var_1_0 = rawget(arg_1_0, "fields")[arg_1_1]

		if var_1_0 ~= nil then
			return var_1_0
		end

		local var_1_1 = rawget(arg_1_0, arg_1_1)

		if var_1_1 ~= nil then
			return var_1_1
		end

		return rawget(arg_1_0, "class")[arg_1_1]
	end,
	__newindex = function(arg_2_0, arg_2_1, arg_2_2)
		local var_2_0 = rawget(arg_2_0, "fields")
		local var_2_1 = rawget(arg_2_0, "class")

		while var_2_1 ~= nil and var_2_1 ~= BaseEntity do
			if var_2_1.Fields[arg_2_1] ~= nil then
				assert(type(arg_2_2) == "nil" or type(arg_2_2) == var_2_1.Fields[arg_2_1], "Field type mismatch: " .. var_2_1.__cname .. "." .. arg_2_1)

				var_2_0[arg_2_1] = arg_2_2

				return
			end

			var_2_1 = var_2_1.super
		end

		assert(false, "Field miss: " .. rawget(arg_2_0, "class").__cname .. "." .. arg_2_1)
	end
}

function BaseEntity:GetLoader()
	return pg.AutoLoaderMgr.GetInstance():GetAutoLoader("world", AutoLoader)
end

function BaseEntity:Ctor(...)
	BaseEntity.super.Ctor(self)

	local var_4_0 = {}

	rawset(self, "fields", var_4_0)

	local var_4_1 = self.class

	while var_4_1 ~= nil and var_4_1 ~= BaseEntity do
		for iter_4_0, iter_4_1 in pairs(var_4_1.Listeners) do
			assert(var_4_1.Fields[iter_4_0] == nil, "Repeated field: " .. var_4_1.__cname .. "." .. iter_4_0)

			local var_4_2 = var_4_1[iter_4_1]

			var_4_0[iter_4_0] = var_4_0[iter_4_0] or function(...)
				var_4_2(self, ...)
			end
		end

		var_4_1 = var_4_1.super
	end

	setmetatable(self, var_0_1)
	self:Build(...)
end

function BaseEntity:Build()
	return
end

function BaseEntity:Dispose()
	self:Clear()
end

function BaseEntity:Clear()
	BaseEntity.super.ClearListeners(self)

	local var_8_0 = rawget(self, "class")
	local var_8_1 = rawget(self, "fields")

	while var_8_0 ~= nil and var_8_0 ~= BaseEntity do
		for iter_8_0, iter_8_1 in pairs(var_8_0.Fields) do
			var_8_1[iter_8_0] = nil
		end

		var_8_0 = var_8_0.super
	end
end

function BaseEntity:Clone()
	return BaseEntity.Clone_Copy(self, {})
end

function BaseEntity:Clone_Copy(arg_10_1)
	if type(self) ~= "table" then
		return self
	elseif arg_10_1[self] then
		return arg_10_1[self]
	end

	if type(self) == "table" and instanceof(self, BaseEntity) then
		local var_10_0 = rawget(self, "class")
		local var_10_1 = var_10_0.New()

		arg_10_1[self] = var_10_1

		local var_10_2 = rawget(self, "fields")

		while var_10_0 ~= nil and var_10_0 ~= BaseEntity do
			for iter_10_0, iter_10_1 in pairs(var_10_0.Fields) do
				var_10_1[iter_10_0] = BaseEntity.Clone_Copy(var_10_2[iter_10_0], arg_10_1)
			end

			var_10_0 = var_10_0.super
		end

		return var_10_1
	else
		local var_10_3 = {}

		arg_10_1[self] = var_10_3

		local var_10_4 = type(self) == "table" and self.__ctype == 2

		for iter_10_2, iter_10_3 in pairs(self) do
			if var_10_4 and iter_10_2 == "class" then
				var_10_3[iter_10_2] = iter_10_3
			else
				var_10_3[BaseEntity.Clone_Copy(iter_10_2, arg_10_1)] = BaseEntity.Clone_Copy(iter_10_3, arg_10_1)
			end
		end

		return setmetatable(var_10_3, getmetatable(self))
	end
end

function BaseEntity:Trans(arg_11_1)
	assert(superof(arg_11_1, BaseEntity), "class error: without super of BaseEntity")

	local var_11_0 = arg_11_1.New()
	local var_11_1 = rawget(self, "fields")

	while arg_11_1 ~= nil and arg_11_1 ~= BaseEntity do
		for iter_11_0, iter_11_1 in pairs(arg_11_1.Fields) do
			var_11_0[iter_11_0] = var_11_1[iter_11_0]
		end

		arg_11_1 = arg_11_1.super
	end

	return var_11_0
end

return BaseEntity
