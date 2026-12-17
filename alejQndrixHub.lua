--[[
    alejqndrixHub V1.6
    PRISON LIFE
    BLACK & PURPLE EDITION
    Creado por: Alejqndrix381

    Changelog V1.5:
    - Aim suave con RenderStepped + Lerp (sin terremoto)
    - MouseBehavior.LockCenter (dispara al enemigo, no al aire)
    - Snap de 1 frame antes de disparar
    - Fallback Click virtual
    - God Mode instantáneo (HealthChanged + Heartbeat)
    - Vida infinita = MaxHealth math.huge
    - StopAim() al cerrar menú
    - Sistema de código: escribe "premium" en Settings
      para desbloquear la pestaña Premium oculta
    - Premium: Noclip, ESP oro global y Kill Aura

    Changelog V1.5b (alejqndrixHub completo):
    - Selector de color del menú (8 temas Rayfield)
    - Nueva pestaña "Movimiento": Fly, velocidad/salto por texto,
      auto-disparo a objetivo personalizado, teleport a jugadores
    - Fix: limpieza total de conexiones al cerrar el menú

    Changelog V1.6:
    - FIX tema: Rayfield:ChangeTheme no existe, se usa Window.ModifyTheme
      y Theme = "Amethyst" en CreateWindow
    - FIX noclip: StopNoclip restaura CanCollide original (ya no caes
      al vacío al apagarlo)
    - FIX fly: PlatformStand + WalkSpeed 0, restauración al apagar y
      reenganche automático al reaparecer
    - NUEVO: Cleanup global al re-ejecutar el script
]]

-- ==========================================
-- 1. SERVICIOS
-- ==========================================

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser      = game:GetService("VirtualUser")
local LocalPlayer      = Players.LocalPlayer

local env = getgenv()

if env.alejqndrixHub and env.alejqndrixHub.Cleanup then
    pcall(env.alejqndrixHub.Cleanup)
end

env.alejqndrixHub = { Running = true }

-- ==========================================
-- 2. CARGAR RAYFIELD
-- ==========================================

local loadstringFn = getgenv().loadstring or loadstring

local Rayfield = loadstringFn(
    game:HttpGet("https://sirius.menu/rayfield")
)()

local Window = Rayfield:CreateWindow({
    Name = "👑 alejqndrixHub V1.6",
    LoadingTitle = "alejqndrixHub",
    LoadingSubtitle = "BLACK & PURPLE EDITION",
    ConfigurationSaving = { Enabled = false },
    Theme = "Amethyst",
    KeySystem = false
})

-- 🟣 FIX: Rayfield:ChangeTheme no existe. El tema se aplica con
-- Theme = "Amethyst" arriba y se cambia con Window.ModifyTheme.
-- Helper que aguanta builds viejos donde sí existía ChangeTheme.
local function SetTheme(tema)
    if Window.ModifyTheme then
        Window.ModifyTheme(tema)
        return true
    elseif type(Rayfield.ChangeTheme) == "function" then
        Rayfield.ChangeTheme(tema)
        return true
    end
    return false
end

-- ==========================================
-- 3. FUNCIONES GENERALES
-- ==========================================

local function Notify(Title, Content)
    Rayfield:Notify({
        Title = Title,
        Content = Content,
        Duration = 3
    })
end

local function GetCharacter()
    return LocalPlayer.Character
end

local function GetHumanoid()
    local Character = GetCharacter()
    return Character and Character:FindFirstChildOfClass("Humanoid")
end

local function GetRoot()
    local Character = GetCharacter()
    return Character and Character:FindFirstChild("HumanoidRootPart")
end

local function GetTools()
    local Tools = {}
    local Backpack = LocalPlayer:FindFirstChild("Backpack")
    local Character = GetCharacter()

    if Backpack then
        for _, Tool in ipairs(Backpack:GetChildren()) do
            if Tool:IsA("Tool") then
                table.insert(Tools, Tool.Name)
            end
        end
    end
    if Character then
        for _, Tool in ipairs(Character:GetChildren()) do
            if Tool:IsA("Tool") then
                table.insert(Tools, Tool.Name)
            end
        end
    end
    return Tools
end

local function EquipTool(Tool)
    local Humanoid = GetHumanoid()
    if Humanoid and Tool then
        Humanoid:EquipTool(Tool)
    end
end

local function TeleportTo(X, Y, Z)
    local Root = GetRoot()
    if not Root then
        Notify("Teleport", "Personaje no disponible")
        return
    end
    Root.CFrame = CFrame.new(X, Y + 3, Z)
    Notify("Teleport", "Destino seleccionado")
end

-- ==========================================
-- 4. CREAR PESTAÑAS
-- ==========================================

local PrincipalTab    = Window:CreateTab("Principal", 4483362458)
local TeleportTab     = Window:CreateTab("Teleport", 4483362458)
local CombatTab       = Window:CreateTab("Combat", 4483362458)
local PlayerTab       = Window:CreateTab("Player", 4483362458)
local VisualsTab      = Window:CreateTab("Visuals", 4483362458)
local InventoryTab    = Window:CreateTab("Inventory", 4483362458)
local VidaTab         = Window:CreateTab("Vida", 4483362458)
local MovimientoTab   = Window:CreateTab("Movimiento", 4483362458)
local SettingsTab     = Window:CreateTab("Settings", 4483362458)

-- ==========================================
-- 5. PRINCIPAL
-- ==========================================

PrincipalTab:CreateSection("Bienvenido")

PrincipalTab:CreateParagraph({
    Title = "alejqndrixHub V1.6",
    Content = "BLACK & PURPLE EDITION\nScript para Prison Life."
})

PrincipalTab:CreateParagraph({
    Title = "Información del jugador",
    Content = "Jugador: " .. LocalPlayer.Name
})

PrincipalTab:CreateButton({
    Name = "Consultar salud",
    Callback = function()
        local Humanoid = GetHumanoid()
        if Humanoid then
            Notify("Principal",
                "Salud: " .. math.floor(Humanoid.Health)
                .. " / " .. math.floor(Humanoid.MaxHealth))
        end
    end
})

PrincipalTab:CreateButton({
    Name = "Consultar coordenadas",
    Callback = function()
        local Root = GetRoot()
        if Root then
            local P = Root.Position
            Notify("Coordenadas",
                string.format("X: %.1f | Y: %.1f | Z: %.1f", P.X, P.Y, P.Z))
        end
    end
})

PrincipalTab:CreateButton({
    Name = "Contar herramientas",
    Callback = function()
        Notify("Principal", "Herramientas: " .. #GetTools())
    end
})

PrincipalTab:CreateParagraph({
    Title = "Créditos",
    Content = "Creado por: Alejqndrix381"
})

-- ==========================================
-- 6. TELEPORT
-- ==========================================

TeleportTab:CreateSection("Ubicaciones")

TeleportTab:CreateButton({
    Name = "Armería",
    Callback = function() TeleportTo(828.4, 100.0, 2241.2) end
})

TeleportTab:CreateButton({
    Name = "Patio",
    Callback = function() TeleportTo(770.3, 98.0, 2490.8) end
})

TeleportTab:CreateButton({
    Name = "Base criminal",
    Callback = function() TeleportTo(-974.7, 108.3, 2058.4) end
})

TeleportTab:CreateParagraph({
    Title = "Información",
    Content = "El servidor puede corregir o bloquear movimientos realizados desde el cliente."
})


-- ==========================================
-- 7. COMBAT
-- ==========================================

local SelectedTool    = nil
local AutoShoot       = false
local ShootTask       = nil
local AimConnection   = nil
local TargetMode      = "Auto (equipo)"
local AimSpeed        = 0.9
local MaxDistance     = 500
local AimEnabled      = true
local SnapBeforeShot  = true
local UseVirtualClick = false

local ENEMY_ROLES = {
    Police   = {"Criminal", "Criminales", "Inmate", "Innocent", "Prisoner", "Convict"},
    Criminal = {"Police", "Guards", "Policía", "PoliceOfficer", "Guard", "Guards"},
    Inmate   = {"Police", "Guards", "Criminal", "Criminales"},
    Innocent = {"Police", "Criminal", "Criminales"},
}

local ToolDropdown = CombatTab:CreateDropdown({
    Name = "Seleccionar arma",
    Options = GetTools(),
    CurrentOption = {},
    MultipleOptions = false,
    Flag = "CombatTool",
    Callback = function(Option) SelectedTool = Option[1] end
})

CombatTab:CreateButton({
    Name = "Actualizar armas",
    Callback = function()
        ToolDropdown:Refresh(GetTools(), true)
        Notify("Combat", "Lista de armas actualizada")
    end
})

CombatTab:CreateButton({
    Name = "Equipar arma seleccionada",
    Callback = function()
        if not SelectedTool then
            return Notify("Combat", "Selecciona un arma primero")
        end
        local Char, BP = GetCharacter(), LocalPlayer:FindFirstChild("Backpack")
        if not Char or not BP then return end
        local T = Char:FindFirstChild(SelectedTool) or BP:FindFirstChild(SelectedTool)
        if T and T:IsA("Tool") then
            EquipTool(T)
            Notify("Combat", "Arma equipada: " .. SelectedTool)
        else
            Notify("Combat", "No tienes esa arma")
        end
    end
})

CombatTab:CreateButton({
    Name = "Desequipar arma",
    Callback = function()
        local H = GetHumanoid()
        if H then H:UnequipTools(); Notify("Combat", "Arma desequipada") end
    end
})

CombatTab:CreateButton({
    Name = "Ver mi rol actual",
    Callback = function()
        local Team = LocalPlayer.Team
        Notify("Combat", "Tu rol: " .. (Team and Team.Name or "Sin equipo"))
    end
})

CombatTab:CreateDropdown({
    Name = "Modo de objetivo",
    Options = {"Auto (equipo)", "Todos los demás"},
    CurrentOption = {"Auto (equipo)"},
    MultipleOptions = false,
    Flag = "TargetMode",
    Callback = function(Option) TargetMode = Option[1] end
})

local function GetMyRole()
    return LocalPlayer.Team and LocalPlayer.Team.Name or nil
end

local function IsEnemy(Player)
    if Player == LocalPlayer then return false end
    local Char = Player.Character
    if not Char then return false end
    local H = Char:FindFirstChildOfClass("Humanoid")
    if not H or H.Health <= 0 then return false end
    if TargetMode == "Todos los demás" then return true end
    local MyRole = GetMyRole()
    if not MyRole then return false end
    if Player.Team and Player.Team.Name == MyRole then return false end
    local List = ENEMY_ROLES[MyRole]
    if not List then return true end
    for _, roleName in ipairs(List) do
        if Player.Team and Player.Team.Name == roleName then return true end
    end
    return false
end

local function GetNearestEnemy()
    local MyRoot = GetRoot()
    if not MyRoot then return nil end
    local best, bestDist = nil, math.huge
    for _, P in ipairs(Players:GetPlayers()) do
        if IsEnemy(P) then
            local R = P.Character and P.Character:FindFirstChild("HumanoidRootPart")
            if R then
                local d = (MyRoot.Position - R.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = { Player = P, Root = R, Distance = d }
                end
            end
        end
    end
    return best
end

local function LockMouseCenter()
    pcall(function()
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
    end)
end

local function UnlockMouse()
    pcall(function()
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    end)
end

local function StartAim()
    if AimConnection then return end
    LockMouseCenter()
    AimConnection = RunService.RenderStepped:Connect(function()
        if not AutoShoot or not AimEnabled then return end
        local H = GetHumanoid()
        if not H or H.Health <= 0 then return end
        local Enemy = GetNearestEnemy()
        if not Enemy or Enemy.Distance > MaxDistance then return end
        local Cam = workspace.CurrentCamera
        if not Cam then return end
        local desired = CFrame.lookAt(Cam.CFrame.Position, Enemy.Root.Position)
        Cam.CFrame = Cam.CFrame:Lerp(desired, AimSpeed)
    end)
end

local function StopAim()
    if AimConnection then
        AimConnection:Disconnect()
        AimConnection = nil
    end
    UnlockMouse()
end

local function FireWeapon(Tool)
    pcall(function() Tool:Activate() end)
    if UseVirtualClick then
        pcall(function()
            local vp = workspace.CurrentCamera.ViewportSize
            VirtualUser:Button1Down(Vector2.new(vp.X / 2, vp.Y / 2))
            task.wait(0.02)
            VirtualUser:Button1Up(Vector2.new(vp.X / 2, vp.Y / 2))
        end)
    end
end

CombatTab:CreateToggle({
    Name = "🎯 Auto Shoot (rol + apuntado)",
    CurrentValue = false,
    Flag = "AutoShoot",
    Callback = function(Value)
        AutoShoot = Value
        if not Value then
            StopAim()
            Notify("Combat", "Auto Shoot desactivado")
            return
        end
        if not SelectedTool then
            AutoShoot = false
            return Notify("Combat", "Primero selecciona un arma")
        end
        if ShootTask then return end
        Notify("Combat", "Auto Shoot activado")
        StartAim()
        ShootTask = task.spawn(function()
            while AutoShoot do
                task.wait(0.15)
                local Char, H, BP = GetCharacter(), GetHumanoid(),
                                     LocalPlayer:FindFirstChild("Backpack")
                if not Char or not H or H.Health <= 0 or not BP then continue end
                if not SelectedTool then continue end
                local Enemy = GetNearestEnemy()
                if not Enemy then continue end
                if Enemy.Distance > MaxDistance then continue end
                local Tool = Char:FindFirstChild(SelectedTool)
                if not Tool then
                    local bpTool = BP:FindFirstChild(SelectedTool)
                    if bpTool then
                        EquipTool(bpTool)
                        task.wait(0.25)
                        Tool = Char:FindFirstChild(SelectedTool)
                    end
                end
                if not Tool or not Tool:IsA("Tool") then continue end
                if SnapBeforeShot then
                    local Cam = workspace.CurrentCamera
                    if Cam then
                        Cam.CFrame = CFrame.lookAt(Cam.CFrame.Position, Enemy.Root.Position)
                        RunService.RenderStepped:Wait()
                    end
                end
                FireWeapon(Tool)
            end
            StopAim()
            ShootTask = nil
        end)
    end
})

CombatTab:CreateSlider({
    Name = "Velocidad de apuntado",
    Range = {0.1, 1.0},
    Increment = 0.05,
    CurrentValue = 0.9,
    Flag = "AimSpeed",
    Callback = function(V) AimSpeed = V end
})

CombatTab:CreateSlider({
    Name = "Distancia máxima (studs)",
    Range = {50, 1000},
    Increment = 25,
    CurrentValue = 500,
    Flag = "MaxDistance",
    Callback = function(V) MaxDistance = V end
})

CombatTab:CreateToggle({
    Name = "Mover cámara al apuntar",
    CurrentValue = true,
    Flag = "AimEnabled",
    Callback = function(V) AimEnabled = V end
})

CombatTab:CreateToggle({
    Name = "Snap antes de disparar",
    CurrentValue = true,
    Flag = "SnapBeforeShot",
    Callback = function(V) SnapBeforeShot = V end
})

CombatTab:CreateToggle({
    Name = "Click virtual (fallback)",
    CurrentValue = false,
    Flag = "UseVirtualClick",
    Callback = function(V)
        UseVirtualClick = V
        Notify("Combat", V and "Fallback activado" or "Fallback desactivado")
    end
})

CombatTab:CreateParagraph({
    Title = "Auto Shoot",
    Content = "Bloquea el mouse al centro para que Mouse.Hit apunte hacia la cámara. Si aún no dispara, activa el 'Click virtual'."
})

-- ==========================================
-- 8. PLAYER
-- ==========================================

local SpeedEnabled = false
local JumpEnabled  = false
local CustomSpeed  = 32
local CustomJump   = 75

local function ApplyPlayerSettings()
    local Humanoid = GetHumanoid()
    if not Humanoid then return end
    if SpeedEnabled then Humanoid.WalkSpeed = CustomSpeed end
    if JumpEnabled then
        Humanoid.UseJumpPower = true
        Humanoid.JumpPower = CustomJump
    end
end

PlayerTab:CreateButton({
    Name = "Ver estadísticas",
    Callback = function()
        local Humanoid = GetHumanoid()
        local Root = GetRoot()
        if not Humanoid or not Root then
            Notify("Player", "Personaje no disponible")
            return
        end
        local P = Root.Position
        Notify("Player",
            "Velocidad: " .. math.floor(Humanoid.WalkSpeed)
            .. " | Salto: " .. math.floor(Humanoid.JumpPower)
            .. " | X: " .. math.floor(P.X))
    end
})

PlayerTab:CreateSlider({
    Name = "Velocidad personalizada",
    Range = {16, 100},
    Increment = 1,
    CurrentValue = 32,
    Flag = "CustomSpeed",
    Callback = function(Value)
        CustomSpeed = Value
        if SpeedEnabled then ApplyPlayerSettings() end
    end
})

PlayerTab:CreateToggle({
    Name = "Activar velocidad",
    CurrentValue = false,
    Flag = "SpeedEnabled",
    Callback = function(Value)
        SpeedEnabled = Value
        local Humanoid = GetHumanoid()
        if Humanoid then
            Humanoid.WalkSpeed = Value and CustomSpeed or 16
        end
    end
})

PlayerTab:CreateSlider({
    Name = "Salto personalizado",
    Range = {50, 150},
    Increment = 1,
    CurrentValue = 75,
    Flag = "CustomJump",
    Callback = function(Value)
        CustomJump = Value
        if JumpEnabled then ApplyPlayerSettings() end
    end
})

PlayerTab:CreateToggle({
    Name = "Activar salto personalizado",
    CurrentValue = false,
    Flag = "JumpEnabled",
    Callback = function(Value)
        JumpEnabled = Value
        local Humanoid = GetHumanoid()
        if Humanoid then
            Humanoid.UseJumpPower = true
            Humanoid.JumpPower = Value and CustomJump or 50
        end
    end
})

PlayerTab:CreateButton({
    Name = "Restablecer movimiento",
    Callback = function()
        SpeedEnabled = false
        JumpEnabled = false
        local Humanoid = GetHumanoid()
        if Humanoid then
            Humanoid.WalkSpeed = 16
            Humanoid.UseJumpPower = true
            Humanoid.JumpPower = 50
        end
        Notify("Player", "Movimiento restablecido")
    end
})

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    ApplyPlayerSettings()
end)

-- ==========================================
-- 9. VISUALS
-- ==========================================

local ESPEnabled    = false
local ShowNames     = true
local ShowDistance  = true
local ESPObjects    = {}

local function RemoveESP(Player)
    local Objects = ESPObjects[Player]
    if Objects then
        for _, Object in ipairs(Objects) do
            pcall(function() Object:Destroy() end)
        end
        ESPObjects[Player] = nil
    end
end

local function ClearESP()
    for Player in pairs(ESPObjects) do
        RemoveESP(Player)
    end
end

local function IsEnemyESP(Player)
    if Player == LocalPlayer then return false end
    local MyTeam = LocalPlayer.Team
    local TheirTeam = Player.Team
    if not MyTeam or not TheirTeam then return false end
    return MyTeam ~= TheirTeam
end

local function CreateESP(Player)
    if not ESPEnabled or not IsEnemyESP(Player) then
        RemoveESP(Player)
        return
    end
    local Character = Player.Character
    local Root = Character and Character:FindFirstChild("HumanoidRootPart")
    local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
    if not Root or not Humanoid or Humanoid.Health <= 0 then
        RemoveESP(Player)
        return
    end
    RemoveESP(Player)

    local Highlight = Instance.new("Highlight")
    Highlight.Name = "AlejqndrixESP"
    Highlight.FillColor = Color3.fromRGB(140, 60, 220)
    Highlight.OutlineColor = Color3.fromRGB(220, 170, 255)
    Highlight.FillTransparency = 0.55
    Highlight.Adornee = Character
    Highlight.Parent = Character

    local Billboard = Instance.new("BillboardGui")
    Billboard.Name = "AlejqndrixESPTag"
    Billboard.Adornee = Root
    Billboard.Size = UDim2.new(0, 180, 0, 35)
    Billboard.StudsOffset = Vector3.new(0, 3, 0)
    Billboard.AlwaysOnTop = true
    Billboard.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local Label = Instance.new("TextLabel")
    Label.BackgroundTransparency = 1
    Label.Size = UDim2.new(1, 0, 1, 0)
    Label.Font = Enum.Font.GothamBold
    Label.TextColor3 = Color3.fromRGB(220, 170, 255)
    Label.TextStrokeTransparency = 0.2
    Label.TextScaled = true
    Label.Parent = Billboard

    ESPObjects[Player] = {Highlight, Billboard}

    task.spawn(function()
        while ESPEnabled and ESPObjects[Player] and Billboard.Parent do
            task.wait(0.25)
            local MyRoot = GetRoot()
            local EnemyRoot = Player.Character
                and Player.Character:FindFirstChild("HumanoidRootPart")
            if not MyRoot or not EnemyRoot or not IsEnemyESP(Player) then break end
            local Distance = math.floor((MyRoot.Position - EnemyRoot.Position).Magnitude)
            local Visible = Distance <= 600
            Billboard.Enabled = Visible
            Highlight.Enabled = Visible
            local Text = ""
            if ShowNames then Text = Player.Name end
            if ShowDistance then
                if Text ~= "" then Text = Text .. " | " end
                Text = Text .. Distance .. " m"
            end
            Label.Text = Text
        end
        RemoveESP(Player)
    end)
end

local function RefreshESP()
    if not ESPEnabled then ClearESP(); return end
    for _, Player in ipairs(Players:GetPlayers()) do
        if Player ~= LocalPlayer then CreateESP(Player) end
    end
end

VisualsTab:CreateToggle({
    Name = "Activar ESP enemigos",
    CurrentValue = false,
    Flag = "ESPEnabled",
    Callback = function(Value)
        ESPEnabled = Value
        if Value then
            RefreshESP()
            Notify("Visuals", "ESP activado")
        else
            ClearESP()
            Notify("Visuals", "ESP desactivado")
        end
    end
})

VisualsTab:CreateToggle({
    Name = "Mostrar nombres",
    CurrentValue = true,
    Flag = "ESPNames",
    Callback = function(Value) ShowNames = Value; RefreshESP() end
})

VisualsTab:CreateToggle({
    Name = "Mostrar distancia",
    CurrentValue = true,
    Flag = "ESPDistance",
    Callback = function(Value) ShowDistance = Value; RefreshESP() end
})

VisualsTab:CreateButton({
    Name = "Actualizar ESP",
    Callback = function() RefreshESP(); Notify("Visuals", "ESP actualizado") end
})

Players.PlayerRemoving:Connect(function(Player) RemoveESP(Player) end)


-- ==========================================
-- 10. INVENTORY
-- ==========================================

local SelectedInventoryTool = nil

local InventoryDropdown = InventoryTab:CreateDropdown({
    Name = "Seleccionar herramienta",
    Options = GetTools(),
    CurrentOption = {},
    MultipleOptions = false,
    Flag = "InventoryTool",
    Callback = function(Option) SelectedInventoryTool = Option[1] end
})

InventoryTab:CreateButton({
    Name = "Actualizar inventario",
    Callback = function()
        InventoryDropdown:Refresh(GetTools(), true)
        Notify("Inventory", "Inventario actualizado")
    end
})

InventoryTab:CreateButton({
    Name = "Equipar seleccionada",
    Callback = function()
        if not SelectedInventoryTool then
            return Notify("Inventory", "Selecciona una herramienta")
        end
        local Character = GetCharacter()
        local Backpack = LocalPlayer:FindFirstChild("Backpack")
        if not Character or not Backpack then return end
        local Tool = Character:FindFirstChild(SelectedInventoryTool)
            or Backpack:FindFirstChild(SelectedInventoryTool)
        if Tool and Tool:IsA("Tool") then
            EquipTool(Tool)
            Notify("Inventory", "Herramienta equipada")
        else
            Notify("Inventory", "Herramienta no encontrada")
        end
    end
})

InventoryTab:CreateButton({
    Name = "Desequipar todo",
    Callback = function()
        local Humanoid = GetHumanoid()
        if Humanoid then
            Humanoid:UnequipTools()
            Notify("Inventory", "Herramientas desequipadas")
        end
    end
})

InventoryTab:CreateButton({
    Name = "Contar herramientas",
    Callback = function()
        Notify("Inventory", "Tienes " .. #GetTools() .. " herramientas")
    end
})

InventoryTab:CreateParagraph({
    Title = "Inventario",
    Content = "Consulta y administra las herramientas de tu personaje."
})

-- ==========================================
-- 11. VIDA
-- ==========================================

local LowHealthAlert    = false
local RespawnAlert      = false
local HealthThreshold   = 30
local InfiniteHealth    = false
local InfiniteConns     = {}
local PreviousHealth    = nil
local PreviousCharacter = LocalPlayer.Character

local function ClearInfiniteConns()
    for _, conn in ipairs(InfiniteConns) do
        pcall(function() conn:Disconnect() end)
    end
    InfiniteConns = {}
end

local function HookHumanoid(H)
    ClearInfiniteConns()
    table.insert(InfiniteConns, H.HealthChanged:Connect(function(newHealth)
        if InfiniteHealth and newHealth > 0 and newHealth < H.MaxHealth then
            H.Health = H.MaxHealth
        end
    end))
    table.insert(InfiniteConns, RunService.Heartbeat:Connect(function()
        if InfiniteHealth and H.Parent and H.Health > 0
            and H.Health < H.MaxHealth then
            H.Health = H.MaxHealth
        end
    end))
end

VidaTab:CreateButton({
    Name = "Consultar salud",
    Callback = function()
        local Humanoid = GetHumanoid()
        if not Humanoid then
            return Notify("Vida", "Personaje no disponible")
        end
        Notify("Vida",
            "Salud: " .. math.floor(Humanoid.Health)
            .. " / " .. math.floor(Humanoid.MaxHealth))
    end
})

VidaTab:CreateSlider({
    Name = "Umbral de poca vida",
    Range = {10, 90},
    Increment = 5,
    Suffix = "%",
    CurrentValue = 30,
    Flag = "HealthThreshold",
    Callback = function(Value) HealthThreshold = Value end
})

VidaTab:CreateToggle({
    Name = "Alerta de poca vida",
    CurrentValue = false,
    Flag = "LowHealthAlert",
    Callback = function(Value)
        LowHealthAlert = Value
        Notify("Vida", Value and "Alerta activada" or "Alerta desactivada")
    end
})

VidaTab:CreateToggle({
    Name = "Alerta al reaparecer",
    CurrentValue = false,
    Flag = "RespawnAlert",
    Callback = function(Value)
        RespawnAlert = Value
        Notify("Vida", Value and "Alerta de respawn activada" or "Alerta de respawn desactivada")
    end
})

VidaTab:CreateToggle({
    Name = "⚡ Vida infinita instantánea",
    CurrentValue = false,
    Flag = "InfiniteHealth",
    Callback = function(Value)
        InfiniteHealth = Value
        if not Value then
            ClearInfiniteConns()
            local H = GetHumanoid()
            if H and H.MaxHealth == math.huge then
                H.MaxHealth = 100
                H.Health = 100
            end
            Notify("Vida", "God Mode desactivado")
            return
        end
        Notify("Vida", "⚡ God Mode activado")
        local H = GetHumanoid()
        if H then
            H.MaxHealth = math.huge
            H.Health = math.huge
            HookHumanoid(H)
        end
    end
})

VidaTab:CreateParagraph({
    Title = "Información",
    Content = "Vida infinita client-side: el server puede registrar daño letal pero la barra se rellena en el mismo frame."
})

-- FIX: conexión guardada para desconectarla al cerrar el menú
GodmodeRespawnConn = LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.3)
    if InfiniteHealth then
        local H = char:WaitForChild("Humanoid", 5)
        if H then
            H.MaxHealth = math.huge
            H.Health = math.huge
            HookHumanoid(H)
        end
    end
end)

-- FIX: flag global para detener el loop al cerrar el menú
HubRunning = true
task.spawn(function()
    while HubRunning and task.wait(0.5) do
        local Character = LocalPlayer.Character
        if Character and Character ~= PreviousCharacter then
            PreviousCharacter = Character
            PreviousHealth = nil
            if RespawnAlert then
                Notify("Vida", "Tu personaje ha reaparecido")
            end
        end
        local Humanoid = GetHumanoid()
        if Humanoid and Humanoid.MaxHealth > 0
            and Humanoid.MaxHealth ~= math.huge then
            local Health = Humanoid.Health
            local MaxHealth = Humanoid.MaxHealth
            local Percentage = (Health / MaxHealth) * 100
            if LowHealthAlert and Percentage <= HealthThreshold
                and (PreviousHealth == nil or PreviousHealth > Health) then
                Notify("Vida", "Salud baja: " .. math.floor(Percentage) .. "%")
            end
            PreviousHealth = Health
        end
    end
end)

-- ==========================================
-- 12. SETTINGS (CORREGIDO)
-- ==========================================

SettingsTab:CreateParagraph({
    Title = "alejqndrixHub V1.6",
    Content = "BLACK & PURPLE EDITION\nPrison Life"
})

-- 🎨 Selector de color del menú
local TemasRayfield = {
    "Default", "DarkBlue", "Ocean", "Amethyst",
    "Serenity", "Green", "Bloom", "Light"
}

SettingsTab:CreateDropdown({
    Name = "🎨 Color del menú",
    Options = TemasRayfield,
    CurrentOption = {"Amethyst"},
    MultipleOptions = false,
    Flag = "ThemeSelector",
    Callback = function(Option)
        local tema = Option[1]
        -- FIX: Window.ModifyTheme, ya no Rayfield:ChangeTheme
        if SetTheme(tema) then
            Notify("Tema", "Color cambiado a: " .. tema)
        else
            Notify("Tema", "Error al cambiar tema")
        end
    end
})

SettingsTab:CreateButton({
    Name = "Ver información",
    Callback = function()
        local Humanoid = GetHumanoid()
        local Root = GetRoot()
        local Health, Position = "N/A", "N/A"
        if Humanoid then
            Health = tostring(math.floor(Humanoid.Health))
        end
        if Root then
            local P = Root.Position
            Position = string.format("X: %.1f | Y: %.1f | Z: %.1f", P.X, P.Y, P.Z)
        end
        Notify("alejqndrixHub",
            "Jugador: " .. LocalPlayer.Name
            .. " | Vida: " .. Health
            .. " | " .. Position)
    end
})

SettingsTab:CreateButton({
    Name = "Cerrar menú",
    Callback = function()
        Cleanup()
    end
})

local PremiumUnlocked = false

SettingsTab:CreateInput({
    Name = "🔑 Código",
    PlaceholderText = "Escribe el código...",
    RemoveTextAfterFocusLost = false,
    Flag = "PremiumCode",
    Callback = function(Text)
        if PremiumUnlocked then
            return Notify("Código", "Premium ya está activado")
        end
        if string.lower(tostring(Text)) == "premium" then
            PremiumUnlocked = true
            CreatePremiumTab()
            Notify("⭐ Premium", "Código canjeado: pestaña Premium desbloqueada")
        else
            Notify("Código", "Código incorrecto")
        end
    end
})

-- ==========================================
-- 13. MOVIMIENTO (NUEVA PESTAÑA)
-- ==========================================

-- ---------- FLY ----------

FlyEnabled      = false
FlySpeed        = 50
FlyKeys         = {}
FlyBodyVel      = nil
FlyConn         = nil
FlyOriginalWalk = nil
FlyInputConns   = {}

-- FIX: soltar PlatformStand y devolver la velocidad de caminata
function StopFly()
    FlyEnabled = false
    FlyKeys = {}
    if FlyConn then
        pcall(function() FlyConn:Disconnect() end)
        FlyConn = nil
    end
    if FlyBodyVel then
        pcall(function() FlyBodyVel:Destroy() end)
        FlyBodyVel = nil
    end
    local H = GetHumanoid()
    if H then
        pcall(function()
            H.PlatformStand = false
            if FlyOriginalWalk then
                H.WalkSpeed = FlyOriginalWalk
                FlyOriginalWalk = nil
            end
        end)
    end
end

function StartFly()
    local Root, H = GetRoot(), GetHumanoid()
    if not Root or not H then
        return Notify("Fly", "Personaje no disponible")
    end
    StopFly()
    FlyEnabled = true
    -- FIX: aislar el Humanoid para que no pelee con el BodyVelocity
    FlyOriginalWalk = H.WalkSpeed
    H.PlatformStand = true
    H.WalkSpeed = 0

    FlyBodyVel = Instance.new("BodyVelocity")
    FlyBodyVel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    FlyBodyVel.Velocity = Vector3.zero
    FlyBodyVel.Parent = Root

    FlyConn = RunService.RenderStepped:Connect(function()
        if not FlyEnabled or not FlyBodyVel or not FlyBodyVel.Parent then return end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local dir = Vector3.zero
        if FlyKeys["w"]     then dir = dir + cam.CFrame.LookVector end
        if FlyKeys["s"]     then dir = dir - cam.CFrame.LookVector end
        if FlyKeys["d"]     then dir = dir + cam.CFrame.RightVector end
        if FlyKeys["a"]     then dir = dir - cam.CFrame.RightVector end
        if FlyKeys["space"] then dir = dir + Vector3.new(0, 1, 0) end
        if FlyKeys["shift"] then dir = dir + Vector3.new(0, -1, 0) end
        FlyBodyVel.Velocity = dir.Magnitude > 0 and dir.Unit * FlySpeed or Vector3.zero
    end)

    Notify("Fly", "✈️ Fly activado — WASD para moverte, Space/Shift sube/baja")
end

-- FIX: reenganchar el vuelo si reapareces con el toggle encendido
FlyRespawnConn = LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if FlyEnabled then
        pcall(StartFly)
    end
end)

table.insert(FlyInputConns, UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    local k = input.KeyCode
    if     k == Enum.KeyCode.W          then FlyKeys["w"] = true
    elseif k == Enum.KeyCode.A          then FlyKeys["a"] = true
    elseif k == Enum.KeyCode.S          then FlyKeys["s"] = true
    elseif k == Enum.KeyCode.D          then FlyKeys["d"] = true
    elseif k == Enum.KeyCode.Space      then FlyKeys["space"] = true
    elseif k == Enum.KeyCode.LeftShift  then FlyKeys["shift"] = true
    end
end))

table.insert(FlyInputConns, UserInputService.InputEnded:Connect(function(input)
    local k = input.KeyCode
    if     k == Enum.KeyCode.W          then FlyKeys["w"] = false
    elseif k == Enum.KeyCode.A          then FlyKeys["a"] = false
    elseif k == Enum.KeyCode.S          then FlyKeys["s"] = false
    elseif k == Enum.KeyCode.D          then FlyKeys["d"] = false
    elseif k == Enum.KeyCode.Space      then FlyKeys["space"] = false
    elseif k == Enum.KeyCode.LeftShift  then FlyKeys["shift"] = false
    end
end))

MovimientoTab:CreateToggle({
    Name = "✈️ Fly",
    CurrentValue = false,
    Flag = "FlyToggle",
    Callback = function(Value)
        if Value then StartFly() else StopFly() Notify("Fly", "Fly desactivado") end
    end
})

MovimientoTab:CreateSlider({
    Name = "Velocidad de fly",
    Range = {16, 300},
    Increment = 2,
    Suffix = "",
    CurrentValue = 50,
    Flag = "FlySpeedSlider",
    Callback = function(Value) FlySpeed = Value end
})

-- ---------- VELOCIDAD Y SALTO POR TEXTO ----------

MovimientoTab:CreateInput({
    Name = "Velocidad de caminata",
    PlaceholderText = "Ej: 50",
    RemoveTextAfterFocusLost = false,
    Flag = "WalkSpeedInput",
    Callback = function(Text)
        local num = tonumber(Text)
        if not num or num < 0 then
            return Notify("Velocidad", "Número inválido")
        end
        local H = GetHumanoid()
        if H then
            H.WalkSpeed = num
            Notify("Velocidad", "WalkSpeed: " .. num)
        end
    end
})

MovimientoTab:CreateInput({
    Name = "Poder de salto",
    PlaceholderText = "Ej: 100",
    RemoveTextAfterFocusLost = false,
    Flag = "JumpPowerInput",
    Callback = function(Text)
        local num = tonumber(Text)
        if not num or num < 0 then
            return Notify("Salto", "Número inválido")
        end
        local H = GetHumanoid()
        if H then
            H.JumpPower = num
            Notify("Salto", "JumpPower: " .. num)
        end
    end
})

MovimientoTab:CreateButton({
    Name = "Restablecer velocidad y salto",
    Callback = function()
        local H = GetHumanoid()
        if H then
            H.WalkSpeed = 16
            H.JumpPower = 50
            Notify("Movimiento", "Valores restablecidos")
        end
    end
})

-- ---------- AUTO-DISPARO A OBJETIVO ----------

local TargetPlayerName = nil
local AutoShootTargetEnabled = false
ShootTargetTask = nil

local function GetPlayerByName(name)
    name = string.lower(tostring(name or ""))
    if name == "" then return nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and string.lower(p.Name) == name then
            return p
        end
    end
    return nil
end

function StopTargetShoot()
    AutoShootTargetEnabled = false
    if ShootTargetTask then
        pcall(function() task.cancel(ShootTargetTask) end)
        ShootTargetTask = nil
    end
end

local function StartTargetShoot()
    StopTargetShoot()
    AutoShootTargetEnabled = true
    ShootTargetTask = task.spawn(function()
        while AutoShootTargetEnabled do
            task.wait(0.15)
            local Target = GetPlayerByName(TargetPlayerName)
            local Character = GetCharacter()
            local Root = GetRoot()
            local Tool = Character and Character:FindFirstChildOfClass("Tool")
            if Target and Character and Root and Tool then
                local TChar = Target.Character
                local THumanoid = TChar and TChar:FindFirstChildOfClass("Humanoid")
                local THead = TChar and TChar:FindFirstChild("Head")
                if THumanoid and THumanoid.Health > 0 and THead then
                    Root.CFrame = CFrame.lookAt(Root.Position, THead.Position)
                    Tool:Activate()
                end
            end
        end
    end)
end

MovimientoTab:CreateInput({
    Name = "Objetivo (nombre exacto)",
    PlaceholderText = "Ej: JuanGamer123",
    RemoveTextAfterFocusLost = false,
    Flag = "TargetNameInput",
    Callback = function(Text)
        if GetPlayerByName(Text) then
            TargetPlayerName = Text
            Notify("Objetivo", "Objetivo: " .. Text)
        else
            Notify("Objetivo", "Jugador no encontrado")
        end
    end
})

MovimientoTab:CreateToggle({
    Name = "🔫 Auto-disparar al objetivo",
    CurrentValue = false,
    Flag = "AutoShootTarget",
    Callback = function(Value)
        if Value then
            if not TargetPlayerName then
                Notify("Auto-disparo", "Escribe un objetivo primero")
                return
            end
            StartTargetShoot()
            Notify("Auto-disparo", "Disparando a: " .. TargetPlayerName)
        else
            StopTargetShoot()
            Notify("Auto-disparo", "Desactivado")
        end
    end
})

-- ---------- TELETRANSPORTE A JUGADORES ----------

local function GetPlayerNames()
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            table.insert(names, p.Name)
        end
    end
    return names
end

local TeleportTarget = nil
local PlayerDropdown = MovimientoTab:CreateDropdown({
    Name = "Seleccionar jugador",
    Options = GetPlayerNames(),
    CurrentOption = {},
    MultipleOptions = false,
    Flag = "TeleportPlayer",
    Callback = function(Option) TeleportTarget = Option[1] end
})

MovimientoTab:CreateButton({
    Name = "Actualizar lista de jugadores",
    Callback = function()
        PlayerDropdown:Refresh(GetPlayerNames(), true)
        Notify("Teletransporte", "Lista actualizada")
    end
})

MovimientoTab:CreateButton({
    Name = "🌀 Teletransportarme al jugador",
    Callback = function()
        if not TeleportTarget then
            return Notify("Teletransporte", "Selecciona un jugador")
        end
        local Target = GetPlayerByName(TeleportTarget)
        local Root = GetRoot()
        local TChar = Target and Target.Character
        local TRoot = TChar and TChar:FindFirstChild("HumanoidRootPart")
        if Root and TRoot then
            Root.CFrame = TRoot.CFrame + Vector3.new(0, 3, 0)
            Notify("Teletransporte", "Te teleportaste a " .. Target.Name)
        else
            Notify("Teletransporte", "Jugador no disponible")
        end
    end
})

MovimientoTab:CreateButton({
    Name = "🌀 Traer jugador a mí",
    Callback = function()
        if not TeleportTarget then
            return Notify("Teletransporte", "Selecciona un jugador")
        end
        local Target = GetPlayerByName(TeleportTarget)
        local Root = GetRoot()
        local TChar = Target and Target.Character
        local TRoot = TChar and TChar:FindFirstChild("HumanoidRootPart")
        if Root and TRoot then
            TRoot.CFrame = Root.CFrame + Vector3.new(0, 3, 0)
            Notify("Teletransporte", "Trajiste a " .. Target.Name)
        else
            Notify("Teletransporte", "Jugador no disponible")
        end
    end
})

MovimientoTab:CreateParagraph({
    Title = "Movimiento",
    Content = "Fly con WASD + Space/Shift. Escribe la velocidad y el salto que quieras. Auto-disparo apunta a la cabeza del objetivo."
})


-- ==========================================
-- 14. PREMIUM (SE DESBLOQUEA CON EL CÓDIGO)
-- ==========================================

PremiumTabCreated = false

function CreatePremiumTab()
    if PremiumTabCreated then return end
    PremiumTabCreated = true

    local PremiumTab = Window:CreateTab("⭐ Premium", 4483362458)

    -- ---------- NOCLIP ----------
    NoclipEnabled   = false
    NoclipConn      = nil
    NoclipOriginals = {}

    -- FIX: restaurar la colisión original de cada parte al apagar
    function StopNoclip()
        NoclipEnabled = false
        if NoclipConn then
            pcall(function() NoclipConn:Disconnect() end)
            NoclipConn = nil
        end
        local Character = GetCharacter()
        if Character then
            for part, original in pairs(NoclipOriginals) do
                if part.Parent then
                    pcall(function() part.CanCollide = original end)
                end
            end
        end
        NoclipOriginals = {}
    end

    local function StartNoclip()
        StopNoclip()
        NoclipEnabled = true
        NoclipConn = RunService.Stepped:Connect(function()
            local Character = GetCharacter()
            if not Character then return end
            for _, part in ipairs(Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    -- FIX: guardar el estado original solo la primera vez
                    if NoclipOriginals[part] == nil then
                        NoclipOriginals[part] = part.CanCollide
                    end
                    part.CanCollide = false
                end
            end
        end)
    end

    PremiumTab:CreateToggle({
        Name = "👻 Noclip (atraviesa paredes)",
        CurrentValue = false,
        Flag = "PremiumNoclip",
        Callback = function(Value)
            if Value then StartNoclip() else StopNoclip() end
            Notify("Premium", Value and "Noclip activado" or "Noclip desactivado")
        end
    })

    -- ---------- ESP TODOS LOS JUGADORES ----------
    ESPTodosEnabled = false

    local function ClearESPTodos()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local h = p.Character:FindFirstChild("AlejqndrixESPTodos")
                if h then pcall(function() h:Destroy() end) end
            end
        end
    end

    local function CreateESPTodos()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character
                and not p.Character:FindFirstChild("AlejqndrixESPTodos") then
                local Highlight = Instance.new("Highlight")
                Highlight.Name = "AlejqndrixESPTodos"
                Highlight.FillColor = Color3.fromRGB(255, 215, 0)
                Highlight.OutlineColor = Color3.fromRGB(255, 255, 150)
                Highlight.FillTransparency = 0.5
                Highlight.Adornee = p.Character
                Highlight.Parent = p.Character
            end
        end
    end

    PremiumTab:CreateToggle({
        Name = "👁️ ESP oro (todos los jugadores)",
        CurrentValue = false,
        Flag = "PremiumESPAll",
        Callback = function(Value)
            ESPTodosEnabled = Value
            if Value then CreateESPTodos() else ClearESPTodos() end
            Notify("Premium", Value and "ESP global activado" or "ESP global desactivado")
        end
    })

    PremiumTab:CreateButton({
        Name = "Actualizar ESP oro",
        Callback = function()
            if ESPTodosEnabled then
                CreateESPTodos()
                Notify("Premium", "ESP actualizado")
            else
                Notify("Premium", "Activa el ESP primero")
            end
        end
    })

    -- ---------- KILL AURA ----------
    KillAuraEnabled = false
    KillAuraRange = 12
    KillAuraTask = nil

    function StopKillAura()
        KillAuraEnabled = false
        if KillAuraTask then
            pcall(function() task.cancel(KillAuraTask) end)
            KillAuraTask = nil
        end
    end

    PremiumTab:CreateToggle({
        Name = "💀 Kill Aura",
        CurrentValue = false,
        Flag = "PremiumKillAura",
        Callback = function(Value)
            if Value then
                KillAuraEnabled = true
                KillAuraTask = task.spawn(function()
                    while KillAuraEnabled do
                        task.wait(0.2)
                        local Character = GetCharacter()
                        local Root = GetRoot()
                        local Tool = Character
                            and Character:FindFirstChildOfClass("Tool")
                        if Root and Tool then
                            for _, p in ipairs(Players:GetPlayers()) do
                                if p ~= LocalPlayer and p.Character then
                                    local H = p.Character:FindFirstChildOfClass("Humanoid")
                                    local R = p.Character:FindFirstChild("HumanoidRootPart")
                                    if H and H.Health > 0 and R
                                        and (Root.Position - R.Position).Magnitude <= KillAuraRange then
                                        Root.CFrame = CFrame.lookAt(Root.Position, R.Position)
                                        Tool:Activate()
                                        break
                                    end
                                end
                            end
                        end
                    end
                end)
                Notify("Premium", "💀 Kill Aura activada")
            else
                StopKillAura()
                Notify("Premium", "Kill Aura desactivada")
            end
        end
    })

    PremiumTab:CreateSlider({
        Name = "Rango de Kill Aura",
        Range = {5, 30},
        Increment = 1,
        CurrentValue = 12,
        Flag = "PremiumKillAuraRange",
        Callback = function(Value) KillAuraRange = Value end
    })

    PremiumTab:CreateParagraph({
        Title = "⭐ Premium",
        Content = "Funciones exclusivas desbloqueadas con el código."
    })
end

-- ==========================================
-- 15. LIMPIEZA Y FINALIZACIÓN
-- ==========================================

function Cleanup()
    HubRunning = false
    AutoShoot = false
    ESPEnabled = false
    InfiniteHealth = false

    pcall(function() StopAim() end)
    pcall(function() StopFly() end)
    pcall(function() StopTargetShoot() end)
    pcall(function() StopNoclip() end)
    pcall(function() StopKillAura() end)
    pcall(function() ClearESP() end)
    pcall(function() ClearInfiniteConns() end)

    if ShootTask then
        pcall(function() task.cancel(ShootTask) end)
        ShootTask = nil
    end

    if GodmodeRespawnConn then
        pcall(function() GodmodeRespawnConn:Disconnect() end)
        GodmodeRespawnConn = nil
    end

    if FlyRespawnConn then
        pcall(function() FlyRespawnConn:Disconnect() end)
        FlyRespawnConn = nil
    end

    for _, conn in ipairs(FlyInputConns) do
        pcall(function() conn:Disconnect() end)
    end
    FlyInputConns = {}

    local H = GetHumanoid()
    if H and H.MaxHealth == math.huge then
        pcall(function()
            H.MaxHealth = 100
            H.Health = 100
        end)
    end

    if env.alejqndrixHub then
        env.alejqndrixHub.Running = false
    end

    pcall(function() Rayfield:Destroy() end)
end

-- se registra para que la próxima ejecución limpie esta sesión
env.alejqndrixHub.Cleanup = Cleanup

Notify("alejqndrixHub V1.6", "Script cargado correctamente")

-- FIN DEL SCRIPT