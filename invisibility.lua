local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local oldGui = PlayerGui:FindFirstChild("InvisToggleGui")
if oldGui then oldGui:Destroy() end

local Invisible = false
local Saved = {}
local dragging = false
local dragStart = nil
local startPos = nil

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "InvisToggleGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = PlayerGui

local Button = Instance.new("TextButton")
Button.Size = UDim2.new(0, 85, 0, 30)
Button.Position = UDim2.new(0.5, -42, 0.78, 0)
Button.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
Button.TextColor3 = Color3.fromRGB(255, 255, 255)
Button.Text = "Невид: ВЫКЛ"
Button.Font = Enum.Font.GothamBold
Button.TextSize = 12
Button.AutoButtonColor = true
Button.Active = true
Button.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = Button

local function ApplyInvis(state)
    local char = LocalPlayer.Character
    if not char then return end

    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.LocalTransparencyModifier = state and 1 or 0
    end

    for _, v in pairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            if state then
                if not Saved[v] then
                    Saved[v] = {
                        Transparency = v.Transparency,
                        CanCollide = v.CanCollide
                    }
                end
                v.Transparency = 1
                if v.Name == "HumanoidRootPart" or v.Name == "Head" or v.Name == "Torso" or v.Name == "UpperTorso" or v.Name == "LowerTorso" then
                    v.CanCollide = true
                end
            else
                if Saved[v] then
                    v.Transparency = Saved[v].Transparency
                    v.CanCollide = Saved[v].CanCollide
                end
            end
        elseif v:IsA("Decal") or v:IsA("Texture") then
            if state then
                if not Saved[v] then
                    Saved[v] = v.Transparency
                end
                v.Transparency = 1
            else
                if Saved[v] then
                    v.Transparency = Saved[v]
                end
            end
        elseif v:IsA("Accessory") then
            if state then
                for _, part in pairs(v:GetDescendants()) do
                    if part:IsA("BasePart") or part:IsA("Decal") then
                        part.Transparency = 1
                    end
                end
            end
        end
    end
end

local function ToggleInvis()
    Invisible = not Invisible
    ApplyInvis(Invisible)

    if Invisible then
        Button.Text = "Невид: ВКЛ"
        Button.BackgroundColor3 = Color3.fromRGB(0, 160, 70)
    else
        Button.Text = "Невид: ВЫКЛ"
        Button.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        Saved = {}
    end
end

Button.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
        dragStart = input.Position
        startPos = Button.Position
    end
end)

Button.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
        if dragStart then
            local delta = input.Position - dragStart
            if delta.Magnitude > 10 then
                dragging = true
            end
            if dragging then
                local newX = startPos.X.Offset + delta.X
                local newY = startPos.Y.Offset + delta.Y
                Button.Position = UDim2.new(0, newX, 0, newY)
            end
        end
    end
end)

Button.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if not dragging then
            ToggleInvis()
        end
        dragging = false
        dragStart = nil
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    if Invisible then
        ApplyInvis(true)
        Button.Text = "Невид: ВКЛ"
        Button.BackgroundColor3 = Color3.fromRGB(0, 160, 70)
    end
end)
