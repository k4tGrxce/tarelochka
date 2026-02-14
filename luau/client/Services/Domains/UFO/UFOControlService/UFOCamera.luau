local Players = game:GetService("Players")

local player = Players.LocalPlayer

local UC = {}

--/ /-----------------------------------------------/ /--

local function setCameraSubject(subject: Humanoid | BasePart)
	local camera = workspace.CurrentCamera
	if camera and camera.CameraSubject ~= subject then
		camera.CameraSubject = subject
	end
end

--/ /-----------------------------------------------/ /--

function UC.set(ufo: Model)
	local cameraPart = ufo:FindFirstChild("CameraPart", true)
	if cameraPart then
		setCameraSubject(cameraPart)
		return
	end

	UC.reset()
end

function UC.reset()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		setCameraSubject(hum)
	end
end

return table.freeze(UC)
