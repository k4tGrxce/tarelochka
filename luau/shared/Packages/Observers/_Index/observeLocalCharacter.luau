local Players = game:GetService("Players")

local localPlayer: Player = Players.LocalPlayer

--[=[
    Observes ONLY the local player's character.
    Calls the callback on character spawn and returns a cleanup callback.

    ```lua
    observeLocalCharacter(function(character)
        print("Local Character appeared:", character)

        return function()
            print("Local Character removed:", character)
        end
    end)
    ```
]=]
local function observeLocalCharacter(callback: (character: Model) -> (() -> ())?)
	local cleanupFn: (() -> ())? = nil
	local characterAddedConn: RBXScriptConnection

	local function onCharacterAdded(character: Model)
		local currentCleanup: (() -> ())? = nil

		-- Defer to let Humanoid/parts initialize
		task.defer(function()
			local cleanup = callback(character)

			if typeof(cleanup) == "function" then
				-- character still valid?
				if character.Parent and characterAddedConn.Connected then
					currentCleanup = cleanup
					cleanupFn = cleanup
				else
					-- Character destroyed too early → cleanup immediately
					task.spawn(cleanup)
				end
			end
		end)

		-- Detect character removal
		local ancestryConn: RBXScriptConnection
		ancestryConn = character.AncestryChanged:Connect(function(_, newParent)
			if newParent == nil and ancestryConn.Connected then
				ancestryConn:Disconnect()

				if currentCleanup then
					task.spawn(currentCleanup)
					if cleanupFn == currentCleanup then
						cleanupFn = nil
					end
					currentCleanup = nil
				end
			end
		end)
	end

	-- Track new characters
	characterAddedConn = localPlayer.CharacterAdded:Connect(onCharacterAdded)

	-- Handle existing character
	task.defer(function()
		if localPlayer.Character and characterAddedConn.Connected then
			task.spawn(onCharacterAdded, localPlayer.Character)
		end
	end)

	-- Return observer cleanup
	return function()
		if characterAddedConn.Connected then
			characterAddedConn:Disconnect()
		end
		if cleanupFn then
			task.spawn(cleanupFn)
			cleanupFn = nil
		end
	end
end

return observeLocalCharacter
