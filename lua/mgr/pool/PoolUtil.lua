local PoolUtil = class("PoolUtil")

PoolUtil = PoolUtil

function PoolUtil:Ctor(arg_1_1, arg_1_2, arg_1_3)
	self.origin = arg_1_1
	self.capacity = arg_1_2
	self.root = arg_1_3
	self.type = tostring(arg_1_1:GetType())
	self.isGO = UIUtil.IsGameObject(arg_1_1)
	self.isSingle = PoolUtil.IsSingleType(arg_1_1:GetType())
	self.balance = 0
	self.items = {}
end

local var_0_1
local var_0_2 = {}

function PoolUtil:IsSingleType()
	local var_2_0 = tostring(self)
	local var_2_1 = var_0_2[var_2_0]

	if var_0_2[var_2_0] == nil then
		var_0_1 = var_0_1 or {
			typeof(UnityEngine.Sprite),
			typeof(UnityEngine.Texture2D),
			typeof(UnityEngine.Material),
			typeof(UnityEngine.Mesh),
			typeof(UnityEngine.AnimationClip),
			typeof(UnityEngine.RuntimeAnimatorController),
			typeof(UnityEngine.TextAsset),
			typeof(UnityEngine.Font),
			typeof(UnityEngine.ScriptableObject)
		}
		var_2_1 = false

		for iter_2_0, iter_2_1 in ipairs(var_0_1) do
			if iter_2_1:IsAssignableFrom(self) then
				var_2_1 = true

				break
			end
		end

		var_0_2[var_2_0] = var_2_1
	end

	return var_2_1
end

function PoolUtil:Enqueue(arg_3_1, arg_3_2)
	self.balance = self.balance - 1

	if self.isSingle then
		return
	end

	if #self.items < self.capacity and (self.keep or not arg_3_2) then
		if self.isGO then
			local var_3_0 = go(arg_3_1)

			setActive(var_3_0, false)
			var_3_0.transform:SetParent(self.root, false)
		end

		table.insert(self.items, arg_3_1)

		return false
	else
		PoolUtil.Destroy(arg_3_1)

		return true
	end
end

function PoolUtil:Dequeue()
	self.balance = self.balance + 1

	if self.isSingle then
		return self.origin
	end

	local var_4_0

	while IsNil(var_4_0) and #self.items > 0 do
		var_4_0 = table.remove(self.items)
	end

	if IsNil(var_4_0) then
		var_4_0 = self:NewItem()
	elseif self.isGO then
		setActive(go(var_4_0), true)
	end

	return var_4_0
end

function PoolUtil:NewItem()
	if self.isSingle then
		return self.origin
	end

	local var_5_0 = Object.Instantiate(self.origin)

	if self.isGO then
		local var_5_1 = go(var_5_0)

		var_5_1.transform:SetParent(self.root, false)
		setActive(var_5_1, true)
	end

	return var_5_0
end

function PoolUtil:AllReturned()
	return self.balance == 0 and not self.keep
end

function PoolUtil:ClearOrigin()
	PoolUtil.Destroy(self.origin)

	self.origin = nil
end

function PoolUtil:ClearItems()
	while #self.items > 0 do
		Object.Destroy(table.remove(self.items))
	end

	self.balance = 0
end

function PoolUtil:SetKeep(arg_9_1)
	self.keep = arg_9_1
end

function PoolUtil:Clear()
	self:ClearOrigin()
	self:ClearItems()
end

function PoolUtil:Destroy()
	if UIUtil.IsGameObject(self) and self.scene:IsValid() then
		Object.Destroy(self)

		return true
	end

	return false
end

return PoolUtil
