local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(script.Config)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local CS = {}

export type CS = typeof(CS) & {
	networker: Networker.Networker,
}

--/ /-----------------------------------------------/ /--

local function ensureGroup(name: string)
	-- RegisterCollisionGroup бросает ошибку если группа уже есть
	pcall(function()
		PhysicsService:RegisterCollisionGroup(name)
	end)
end

--/ /-----------------------------------------------/ /--

function CS.init(self: CS)
	self.networker = Networker.new(script.Name, self, {})
end

function CS.start(_: CS)
	-- 1) группы
	for _, name in ipairs(Config.Groups) do
		ensureGroup(name)
	end

	-- 2) матрица коллизий
	for _, rule in ipairs(Config.Collides) do
		local a, b, canCollide = rule[1], rule[2], rule[3]
		-- CollisionGroupSetCollidable симметричен (a,b) == (b,a)
		PhysicsService:CollisionGroupSetCollidable(a, b, canCollide)
	end
end

return Service(script.Name, CS) :: CS
