--[[
    AUTO CLICK ULTRA RÁPIDO
    GitHub: pedrosc022025-prog
    Usuário Roblox: amiguinho1706
    Versão: 2.0
]]

-- Serviços
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local VirtualInputManager = game:GetService("VirtualInputManager")

-- Verificação de usuário (EXCLUSIVO para amiguinho1706)
local player = Players.LocalPlayer
local AUTHORIZED_USER = "amiguinho1706"

if player.Name ~= AUTHORIZED_USER then
    StarterGui:SetCore("SendNotification", {
        Title = "❌ ACESSO NEGADO",
        Text = "Este script é exclusivo para amiguinho1706!",
        Duration = 3
    })
    return
end

-- Variáveis de controle
local isActive = false
local isDragging = false
local clickConnection = nil
local clickPosition = Vector2.new(500, 300)
local debounce = false

-- Criar interface
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoClick_" .. player.UserId
screenGui.Parent = CoreGui
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999999

-- Frame principal
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(1, 0, 1, 0)
mainFrame.BackgroundTransparency = 1
mainFrame.Parent = screenGui

-- Função para arredondar
local function makeRounded(frame, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or frame.AbsoluteSize.X/2)
    corner.Parent = frame
end

-- ALVO (arrastável)
local target = Instance.new("Frame")
target.Name = "Target"
target.Size = UDim2.new(0, 90, 0, 90)
target.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
target.BackgroundTransparency = 0.4
target.BorderSizePixel = 4
target.BorderColor3 = Color3.fromRGB(255, 255, 255)
target.Parent = mainFrame

-- Círculo interno
local innerCircle = Instance.new("Frame")
innerCircle.Size = UDim2.new(0, 40, 0, 40)
innerCircle.Position = UDim2.new(0.5, -20, 0.5, -20)
innerCircle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
innerCircle.BackgroundTransparency = 0.3
innerCircle.Parent = target

-- Ponto central
local centerDot = Instance.new("Frame")
centerDot.Size = UDim2.new(0, 12, 0, 12)
centerDot.Position = UDim2.new(0.5, -6, 0.5, -6)
centerDot.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
centerDot.BorderSizePixel = 2
centerDot.BorderColor3 = Color3.fromRGB(255, 255, 255)
centerDot.Parent = innerCircle

-- Texto de arrasto
local dragText = Instance.new("TextLabel")
dragText.Size = UDim2.new(1, 0, 0, 20)
dragText.Position = UDim2.new(0, 0, 1, 5)
dragText.BackgroundTransparency = 1
dragText.Text = "⇦ ARRASTE ⇨"
dragText.TextColor3 = Color3.fromRGB(255, 255, 255)
dragText.TextScaled = true
dragText.Font = Enum.Font.GothamBold
dragText.TextStrokeTransparency = 0.5
dragText.Parent = target

-- Arredondar alvo
makeRounded(target, 45)
makeRounded(innerCircle, 20)
makeRounded(centerDot, 6)

-- BOTÃO PRINCIPAL
local buttonFrame = Instance.new("Frame")
buttonFrame.Size = UDim2.new(0, 140, 0, 140)
buttonFrame.Position = UDim2.new(0.5, -70, 0.8, -70)
buttonFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
buttonFrame.BackgroundTransparency = 0.3
buttonFrame.BorderSizePixel = 3
buttonFrame.BorderColor3 = Color3.fromRGB(255, 255, 255)
buttonFrame.Parent = mainFrame

makeRounded(buttonFrame, 70)

local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleButton"
toggleButton.Size = UDim2.new(0.9, 0, 0.9, 0)
toggleButton.Position = UDim2.new(0.05, 0, 0.05, 0)
toggleButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
toggleButton.Text = "DESLIGADO"
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.TextSize = 18
toggleButton.Font = Enum.Font.GothamBold
toggleButton.BorderSizePixel = 0
toggleButton.Parent = buttonFrame

makeRounded(toggleButton, 60)

-- PAINEL DE STATUS
local statusPanel = Instance.new("Frame")
statusPanel.Size = UDim2.new(0, 160, 0, 40)
statusPanel.Position = UDim2.new(0, 15, 0, 15)
statusPanel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
statusPanel.BackgroundTransparency = 0.3
statusPanel.BorderSizePixel = 2
statusPanel.BorderColor3 = Color3.fromRGB(255, 255, 255)
statusPanel.Parent = mainFrame

makeRounded(statusPanel, 10)

local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.new(1, 0, 1, 0)
statusText.BackgroundTransparency = 1
statusText.Text = "🔴 DESATIVADO"
statusText.TextColor3 = Color3.fromRGB(255, 0, 0)
statusText.TextSize = 18
statusText.Font = Enum.Font.GothamBold
statusText.Parent = statusPanel

-- COORDENADAS
local coordPanel = Instance.new("Frame")
coordPanel.Size = UDim2.new(0, 160, 0, 30)
coordPanel.Position = UDim2.new(0, 15, 0, 60)
coordPanel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
coordPanel.BackgroundTransparency = 0.3
coordPanel.BorderSizePixel = 2
coordPanel.BorderColor3 = Color3.fromRGB(255, 255, 0)
coordPanel.Parent = mainFrame

makeRounded(coordPanel, 8)

local coordText = Instance.new("TextLabel")
coordText.Size = UDim2.new(1, 0, 1, 0)
coordText.BackgroundTransparency = 1
coordText.Text = "X: 500 Y: 300"
coordText.TextColor3 = Color3.fromRGB(255, 255, 0)
coordText.TextSize = 16
coordText.Font = Enum.Font.Gotham
coordText.Parent = coordPanel

-- Função para atualizar UI
local function updateUI()
    if isActive then
        statusText.Text = "🟢 ATIVADO"
        statusText.TextColor3 = Color3.fromRGB(0, 255, 0)
        toggleButton.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        toggleButton.Text = "LIGADO"
        target.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        statusPanel.BorderColor3 = Color3.fromRGB(0, 255, 0)
    else
        statusText.Text = "🔴 DESATIVADO"
        statusText.TextColor3 = Color3.fromRGB(255, 0, 0)
        toggleButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        toggleButton.Text = "DESLIGADO"
        target.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
        statusPanel.BorderColor3 = Color3.fromRGB(255, 0, 0)
    end
    
    coordText.Text = string.format("X: %d Y: %d", 
        math.floor(clickPosition.X), 
        math.floor(clickPosition.Y))
end

-- Sistema de arrasto
target.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or 
       input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDragging = true
        target.BackgroundTransparency = 0.2
        target.BorderColor3 = Color3.fromRGB(0, 255, 255)
        dragText.Visible = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if isDragging and (input.UserInputType == Enum.UserInputType.Touch or 
                      input.UserInputType == Enum.UserInputType.MouseMovement) then
        
        local newPos = Vector2.new(
            input.Position.X - target.AbsoluteSize.X / 2,
            input.Position.Y - target.AbsoluteSize.Y / 2
        )
        
        local maxX = mainFrame.AbsoluteSize.X - target.AbsoluteSize.X
        local maxY = mainFrame.AbsoluteSize.Y - target.AbsoluteSize.Y
        
        newPos = Vector2.new(
            math.clamp(newPos.X, 0, maxX),
            math.clamp(newPos.Y, 0, maxY)
        )
        
        target.Position = UDim2.new(0, newPos.X, 0, newPos.Y)
        
        clickPosition = Vector2.new(
            newPos.X + target.AbsoluteSize.X / 2,
            newPos.Y + target.AbsoluteSize.Y / 2
        )
        
        updateUI()
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or 
       input.UserInputType == Enum.UserInputType.MouseButton1 then
        isDragging = false
        target.BackgroundTransparency = 0.4
        target.BorderColor3 = Color3.fromRGB(255, 255, 255)
        dragText.Visible = true
    end
end)

-- Função de clique
local function performClick()
    if not isActive then return end
    
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(
            clickPosition.X,
            clickPosition.Y,
            0,
            true,
            game,
            1
        )
        task.wait(0.01)
        VirtualInputManager:SendMouseButtonEvent(
            clickPosition.X,
            clickPosition.Y,
            0,
            false,
            game,
            1
        )
    end)
    
    target.BackgroundTransparency = 0.8
    task.wait(0.02)
    target.BackgroundTransparency = 0.4
end

-- Função toggle
local function toggleAutoClick()
    if debounce then return end
    debounce = true
    
    isActive = not isActive
    
    if isActive then
        if clickConnection then
            clickConnection:Disconnect()
        end
        clickConnection = RunService.Heartbeat:Connect(performClick)
        
        StarterGui:SetCore("SendNotification", {
            Title = "✅ AUTO CLICK",
            Text = "ATIVADO! Posição: X=" .. math.floor(clickPosition.X) .. " Y=" .. math.floor(clickPosition.Y),
            Duration = 1.5
        })
    else
        if clickConnection then
            clickConnection:Disconnect()
            clickConnection = nil
        end
        
        StarterGui:SetCore("SendNotification", {
            Title = "❌ AUTO CLICK",
            Text = "DESATIVADO!",
            Duration = 1
        })
    end
    
    updateUI()
    task.wait(0.5)
    debounce = false
end

-- Conectar botão
toggleButton.MouseButton1Click:Connect(toggleAutoClick)
toggleButton.TouchTap:Connect(toggleAutoClick)

-- Tecla X para PC
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.X then
        toggleAutoClick()
    end
end)

-- Posicionar alvo no centro
task.wait(0.5)
local screenSize = mainFrame.AbsoluteSize
clickPosition = Vector2.new(screenSize.X / 2, screenSize.Y / 2)
target.Position = UDim2.new(0, clickPosition.X - 45, 0, clickPosition.Y - 45)
updateUI()

-- Mensagem inicial
StarterGui:SetCore("SendNotification", {
    Title = "⚡ AUTO CLICK",
    Text = "Bem-vindo amiguinho1706!\nArraste o alvo e toque no botão",
    Duration = 3
})

print("===================================")
print(" AUTO CLICK CARREGADO")
print(" Usuário: amiguinho1706")
print(" GitHub: pedrosc022025-prog")
print("===================================")
