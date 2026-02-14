local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Tagger = require(ReplicatedStorage.Shared.Modules.Tagger)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

local log = Logger.new(script.Name)

local items = ReplicatedStorage.Assets.Items :: Folder
local parent = workspace.Game.Runtime.Items

local LS = {}
LS._itemCache = {} :: { [string]: Model }
LS._preparedTemplates = {} :: { [string]: Model }

export type LS = typeof(LS) & {}

--/ /-----------------------------------------------/ /--

local function prepareTags(model: Model)
	Tagger.addTags(model, Tags.Draggable, Tags.Highlightable, Tags.Storable)
end

local function preparePhysics(model: Model)
	Utils.setCanCollide(model, true)
	Utils.setAnchored(model, false)
end

local function prepareItem(model: Model): Model
	prepareTags(model)
	preparePhysics(model)
	return model
end

local function dropInWorld(model: Model, cframe: CFrame)
	model:PivotTo(cframe)
	model.Parent = parent
end

--/ /-----------------------------------------------/ /--

function LS.init(self: LS)
	for _, obj in ipairs(items:GetDescendants()) do
		if obj:IsA("Model") then
			self._itemCache[obj.Name] = obj
		end
	end

	for name, model in pairs(self._itemCache) do
		local clone = model:Clone()
		self._preparedTemplates[name] = prepareItem(clone)
	end
end

--/ /-----------------------------------------------/ /--

function LS.drop(_: LS, item: Model, cframe: CFrame)
	item = prepareItem(item)
	dropInWorld(item, cframe)
end

function LS.spawn(self: LS, name: string, cframe: CFrame): Model?
	local item = self:clonePrepared(name)
	if not item then
		return
	end

	dropInWorld(item, cframe)
	return item
end

function LS.cloneItem(self: LS, name: string): Model?
	local item = self._itemCache[name]
	if not item then
		log:warn(`Item with name "{name}" not found!`)
		return
	end
	return item:Clone()
end

function LS.clonePrepared(self: LS, name: string): Model?
	local template = self._preparedTemplates[name]
	if not template then
		log:warn(`Prepared template with name "{name}" not found!`)
		return nil
	end
	return template:Clone()
end

return Service(script.Name, LS) :: LS
