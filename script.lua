--// Inicialização da UI (Rayfield)
local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/twistedk1d/BloxStrike/refs/heads/main/Source/UI/source.lua"))() [cite: 82]

--// ==========================================
--// SISTEMA DE VALIDAÇÃO DE CHAVE (LOOTLABS)
--// ==========================================
-- SUBSTITUA a URL abaixo pelo seu link "Raw" do GitHub Gist
local URL_Do_Gist = "https://gist.githubusercontent.com/ps3w/e8761c51a1d400bf5cc178099d11ffcc/raw/7e9e349975e434f67ae5e0eb6c73c5b13c852a50/key.txt"

-- Tentativa de ler a chave na nuvem de forma segura
local SucessoLeitura, ChaveCorreta = pcall(function()
    return game:HttpGet(URL_Do_Gist):gsub("%s+", "")
end)

-- Caso o Gist falhe ou esteja offline, define uma chave reserva local para não quebrar o script
if not SucessoLeitura or not ChaveCorreta or ChaveCorreta == "" then
    ChaveCorreta = "NERAL_KEY_V1_2026"
end

local KeyWindow = Rayfield:CreateWindow({
    Name = "NeralScript | Autenticação",
    Icon = 0,
    LoadingTitle = "Verificando Credenciais...",
    LoadingSubtitle = "By .Pudimn712",
    ShowText = "Menu",
    Theme = "Amethyst",
    DisableRayfieldPrompts = true
})

local Tab_Key = KeyWindow:CreateTab("Chave", "key")
Tab_Key:CreateSection("Insira a Chave para Liberar o Script")

local ExecutarMenuPrincipal -- Declaração antecipada da função do core do cheat

Tab_Key:CreateInput({
    Name = "Chave de Acesso",
    PlaceholderText = "Cole a key aqui...",
    RemoveTextAfterFocusLost = false,
    Callback = function(TextoDigitado)
        if TextoDigitado == ChaveCorreta then
            Rayfield:Notify({
                Title = "Acesso Concedido!",
                Content = "Chave válida! Carregando o menu do cheat...",
                Duration = 3,
                Image = "check"
            })
            task.wait(1)
            KeyWindow:Destroy() -- Fecha a janela de chave de forma limpa
            
            -- Executa o cheat principal
            task.spawn(ExecutarMenuPrincipal)
        else
            Rayfield:Notify({
                Title = "Chave Incorreta!",
                Content = "A chave digitada é inválida ou expirou. Pegue uma nova no botão abaixo.",
                Duration = 4,
                Image = "x"
            })
        end
    end
})

Tab_Key:CreateButton({
    Name = "Pegar Chave Grátis (Copiar Link)",
    Callback = function()
        -- Substitua a URL abaixo pelo link gerado no painel do seu LootLabs
        local LinkMonetizado = "https://loot-link.com/s/XXXX"
        
        if setclipboard then
            setclipboard(LinkMonetizado)
            Rayfield:Notify({
                Title = "Link Copiado!",
                Content = "O link do LootLabs foi copiado para sua área de transferência.",
                Duration = 3
            })
        else
            print("Seu link de acesso: " .. LinkMonetizado)
            Rayfield:Notify({
                Title = "Aviso",
                Content = "Seu executor não suporta cópia automática. Link enviado no F9.",
                Duration = 4
            })
        end
    end
})

--// ==========================================
--// CORE DO SCRIPT (SÓ EXECUTA APÓS A KEY)
--// ==========================================
ExecutarMenuPrincipal = function()

local Window = Rayfield:CreateWindow({ [cite: 82]
    Name = "NeralScript | BloxStrike", [cite: 82]
    Icon = 0, [cite: 82]
    LoadingTitle = "NeralScript", [cite: 82]
    LoadingSubtitle = "By .Pudimn712", [cite: 82]
    ShowText = "Menu", [cite: 82]
    Theme = "Amethyst", [cite: 82]
    ToggleUIKeybind = Enum.KeyCode.RightShift, [cite: 82]
    DisableRayfieldPrompts = true, [cite: 82]
    ConfigurationSaving = { [cite: 82]
        Enabled = true, [cite: 82]
        FolderName = "NeralScript", [cite: 82]
        FileName = "NeralScript_BloxStrike_Config" [cite: 82]
    } [cite: 83]
}) [cite: 83]

--// Core Services [cite: 83]
local RS = game:GetService("ReplicatedStorage") [cite: 83]
local RunService = game:GetService("RunService") [cite: 83]
local TweenService = game:GetService("TweenService") [cite: 83]
local CAS = game:GetService("ContextActionService") [cite: 83]
local Players = game:GetService("Players") [cite: 83]
local Workspace = game:GetService("Workspace") [cite: 83]
local UserInputService = game:GetService("UserInputService") [cite: 83]

local player = Players.LocalPlayer [cite: 83]
local camera = Workspace.CurrentCamera [cite: 83]
local CharactersFolder = Workspace:WaitForChild("Characters", 10) [cite: 83]

--// Shared Runtime State (Combat, Visuals, Movement) [cite: 83]
local State = { [cite: 83]
    Combat = { Aimbot = false, Triggerbot = false, Hitbox = false, TriggerDelay = 0, HitboxSize = 3, FOV = 100, Smoothing = 3 }, [cite: 83]
    Visuals = { Esp = false, Box = true, Health = true, Name = true, Distance = true, MaxDistance = 400, AntiFlash = false, AntiSmoke = false }, [cite: 83]
    Movement = { Bhop = false } [cite: 84]
} [cite: 84]

--// Variables from twistedk1d's Skin & Viewmodel System [cite: 84]
local scriptRunning = false [cite: 84]
local selectedKnife = "Butterfly Knife" [cite: 84]
local spawned = false [cite: 84]
local inspecting = false [cite: 84]
local swinging = false [cite: 84]
local lastAttackTime = 0 [cite: 84]

local ATTACK_COOLDOWN = 1 [cite: 84]
local ACTION_INSPECT = "InspectKnifeAction" [cite: 84]
local ACTION_ATTACK  = "AttackKnifeAction" [cite: 84]

local SkinChangerEnabled = false [cite: 84]
local SelectedSkins = {} [cite: 84]
local DropdownObjects = {} [cite: 84]
local COOLDOWN = 0.1 [cite: 84]
local WEAR = "Factory New" [cite: 84]

--// OTIMIZAÇÃO: Cache de Componentes dos Jogadores [cite: 84]
local PlayerCache = {} [cite: 84]

local function updatePlayerCache(enemy) [cite: 84]
    if not enemy then return nil end [cite: 84]
    local root = enemy:FindFirstChild("HumanoidRootPart") [cite: 84]
    local head = enemy:FindFirstChild("Head") [cite: 85]
    local hum = enemy:FindFirstChildOfClass("Humanoid") [cite: 85]
    
    if root and head and hum then [cite: 85]
        PlayerCache[enemy] = { [cite: 85]
            Root = root, [cite: 85]
            Head = head, [cite: 85]
            Humanoid = hum [cite: 85]
        } [cite: 85]
        return PlayerCache[enemy] [cite: 85]
    end [cite: 85]
    return nil [cite: 86]
end [cite: 86]

--// Remove BasePart Karambit Light Fix [cite: 86]
pcall(function() [cite: 86]
    RS.Assets.Weapons.Karambit.Camera.ViewmodelLight.Transparency = 1 [cite: 86]
end) [cite: 86]

--// Knife definitions & groups [cite: 86]
local knives = { [cite: 86]
    ["Karambit"]       = {Offset = CFrame.new(0, -1.5, 1.5)}, [cite: 86]
    ["Butterfly Knife"] = {Offset = CFrame.new(0, -1.5, 1.5)}, [cite: 86]
    ["M9 Bayonet"]     = {Offset = CFrame.new(0, -1.5, 1)}, [cite: 86]
    ["Flip Knife"]     = {Offset = CFrame.new(0, -1.5, 1.25)}, [cite: 86]
    ["Gut Knife"]      = {Offset = CFrame.new(0, -1.5, 0.5)}, [cite: 86]
} [cite: 86]

local CT_ONLY = { [cite: 86]
    ["USP-S"] = true, ["Five-SeveN"] = true, ["MP9"] = true, [cite: 87]
    ["FAMAS"] = true, ["M4A1-S"] = true, ["M4A4"] = true, ["AUG"] = true [cite: 87]
} [cite: 87]

local SHARED = { [cite: 87]
    ["P250"] = true, ["Desert Eagle"] = true, ["Dual Berettas"] = true, [cite: 87]
    ["Negev"] = true, ["P90"] = true, ["Nova"] = true, ["XM1014"] = true, [cite: 87]
    ["AWP"] = true, ["SSG 08"] = true [cite: 87]
} [cite: 87]

local KNIVES = { [cite: 87]
    ["Karambit"] = true, ["Butterfly Knife"] = true, ["M9 Bayonet"] = true, [cite: 88]
    ["Flip Knife"] = true, ["Gut Knife"] = true, ["T Knife"] = true, ["CT Knife"] = true [cite: 88]
} [cite: 88]

local GLOVES = { [cite: 88]
    ["Sports Gloves"] = true [cite: 88]
} [cite: 88]

local SkinsFolder = RS:WaitForChild("Assets"):WaitForChild("Skins") [cite: 88]

local IgnoreFolders = { [cite: 88]
    ["HE Grenade"] = true, ["Incendiary Grenade"] = true, ["Molotov"] = true, [cite: 88]
    ["Smoke Grenade"] = true, ["Flashbang"] = true, ["Decoy Grenade"] = true, [cite: 88]
    ["C4"] = true, ["CT Glove"] = true, ["T Glove"] = true [cite: 88]
} [cite: 88]

local vm, animator [cite: 88]
local equipAnim, idleAnim, inspectAnim [cite: 88]
local HeavySwingAnim, Swing1Anim, Swing2Anim [cite: 88]

--// UI Tabs [cite: 88]
local Tab_Combat  = Window:CreateTab("Combat", "crosshair") [cite: 88]
local Tab_Visuals = Window:CreateTab("Visuals", "eye") [cite: 88]
local Tab_Skins   = Window:CreateTab("Skins", "shirt") [cite: 88]

--// ========================================== [cite: 88]
--// TEAMS & CONDITIONS DETECTOR [cite: 88]
--// ========================================== [cite: 88]
local function getTFolder() return CharactersFolder:FindFirstChild("Terrorists") end [cite: 88]
local function getCTFolder() return CharactersFolder:FindFirstChild("Counter-Terrorists") end [cite: 88]

local function isAlive() [cite: 89]
    if not player or not player.Name then return false end [cite: 89]
    local t, ct = getTFolder(), getCTFolder() [cite: 89]
    return (t and t:FindFirstChild(player.Name)) or (ct and ct:FindFirstChild(player.Name)) [cite: 89]
end [cite: 89]

local function getEnemyFolder() [cite: 89]
    if not isAlive() then return nil end [cite: 89]
    local t, ct = getTFolder(), getCTFolder() [cite: 89]
    if t and t:FindFirstChild(player.Name) then return ct end [cite: 89]
    if ct and ct:FindFirstChild(player.Name) then return t end [cite: 89]
    return nil [cite: 89]
end [cite: 89]

local function getKnifeInCamera() [cite: 89]
    return camera:FindFirstChild("T Knife") or camera:FindFirstChild("CT Knife") [cite: 89]
end [cite: 89]

--// ========================================== [cite: 89]
--// TWISTEDK1D'S VIEWMODEL UTILITIES [cite: 89]
--// ========================================== [cite: 90]
local function cleanPart(part) [cite: 90]
    if not part:IsA("BasePart") then return end [cite: 90]
    part.CanCollide  = false [cite: 90]
    part.Anchored    = false [cite: 90]
    part.CastShadow  = false [cite: 90]
    part.CanTouch    = false [cite: 90]
    part.CanQuery    = false [cite: 90]
end [cite: 90]

local function disableCollisions(model) [cite: 90]
    for _, part in ipairs(model:GetDescendants()) do [cite: 90]
        cleanPart(part) [cite: 90]
    end [cite: 90]
end [cite: 90]

local function hideOriginalKnife(knife) [cite: 90]
    for _, part in ipairs(knife:GetDescendants()) do [cite: 90]
        if part:IsA("BasePart") or part:IsA("MeshPart") or part:IsA("Texture") then [cite: 90]
            part.Transparency = 1 [cite: 91]
        end [cite: 91]
    end [cite: 91]
end [cite: 91]

local function playSound(folder, name) [cite: 91]
    local weaponSounds = RS.Sounds:FindFirstChild(selectedKnife) [cite: 91]
    if not weaponSounds then return end [cite: 91]

    local sound = weaponSounds:WaitForChild(folder):WaitForChild(name):Clone() [cite: 91]
    sound.Parent = camera [cite: 91]
    sound:Play() [cite: 91]
    sound.Ended:Once(function() sound:Destroy() end) [cite: 91]
    return sound [cite: 91]
end [cite: 91]

local function attachAsset(folder, armPartName, assetModelName, finalName, offset) [cite: 91]
    local targetArm = vm:FindFirstChild(armPartName) [cite: 92]
    if not targetArm then return end [cite: 92]

    local assetMesh = folder:WaitForChild(assetModelName):Clone() [cite: 92]
    cleanPart(assetMesh) [cite: 92]
    assetMesh.Name = finalName [cite: 92]
    assetMesh.Parent = targetArm [cite: 92]

    local motor = Instance.new("Motor6D") [cite: 92]
    motor.Part0 = targetArm [cite: 92]
    motor.Part1 = assetMesh [cite: 92]
    motor.C0 = offset [cite: 92]
    motor.Parent = targetArm [cite: 92]
end [cite: 92]

--// Action Handler for Custom Knife Viewmodel [cite: 92]
local function handleAction(actionName, inputState, inputObject) [cite: 92]
    if inputState ~= Enum.UserInputState.Begin then [cite: 92]
        return Enum.ContextActionResult.Pass [cite: 92]
    end [cite: 92]

    if not spawned or not animator or not isAlive() then [cite: 92]
        return Enum.ContextActionResult.Pass [cite: 93]
    end [cite: 93]

    if actionName == ACTION_INSPECT then [cite: 93]
        if (equipAnim and equipAnim.IsPlaying) or inspecting or swinging then [cite: 93]
            return Enum.ContextActionResult.Pass [cite: 93]
        end [cite: 93]

        inspecting = true [cite: 93]
        if idleAnim then idleAnim:Stop() end [cite: 93]
        inspectAnim:Play() [cite: 93]
        inspectAnim.Stopped:Once(function() inspecting = false end) [cite: 93]

    elseif actionName == ACTION_ATTACK then [cite: 93]
        local currentTime = os.clock() [cite: 94]
        if (equipAnim and equipAnim.IsPlaying) or (currentTime - lastAttackTime < ATTACK_COOLDOWN) then [cite: 94]
            return Enum.ContextActionResult.Pass [cite: 94]
        end [cite: 94]

        lastAttackTime = currentTime [cite: 94]

        if inspecting then [cite: 94]
            inspecting = false [cite: 94]
            if inspectAnim then inspectAnim:Stop() end [cite: 94]
        end [cite: 95]

        swinging = true [cite: 95]
        if idleAnim then idleAnim:Stop() end [cite: 95]

        local anims = {HeavySwingAnim, Swing1Anim, Swing2Anim} [cite: 95]
        local chosenAnim = anims[math.random(1, #anims)] [cite: 95]

        local soundFolder = [cite: 95]
            (chosenAnim == HeavySwingAnim and "HitOne") or [cite: 95]
            (chosenAnim == Swing1Anim and "HitTwo") or [cite: 95]
            "HitThree" [cite: 96]

        chosenAnim:Play() [cite: 96]
        local s = playSound(soundFolder, "1") [cite: 96]
        if s then s.Volume = 5 end [cite: 96]

        chosenAnim.Stopped:Once(function() swinging = false end) [cite: 96]
    end [cite: 96]

    return Enum.ContextActionResult.Pass [cite: 96]
end [cite: 96]

local function removeViewmodel() [cite: 96]
    spawned = false [cite: 96]
    CAS:UnbindAction(ACTION_INSPECT) [cite: 96]
    CAS:UnbindAction(ACTION_ATTACK) [cite: 96]

    if vm then [cite: 96]
        vm:Destroy() [cite: 97]
        vm = nil [cite: 97]
    end [cite: 97]
    animator = nil [cite: 97]
    inspecting = false [cite: 97]
    swinging = false [cite: 97]
end [cite: 97]

local function spawnViewmodel(knife) [cite: 97]
    if spawned or not scriptRunning then return end [cite: 97]
    if not isAlive() then return end [cite: 97]

    spawned = true [cite: 97]

    local knifeTemplate = RS.Assets.Weapons:WaitForChild(selectedKnife) [cite: 97]
    local knifeOffset = knives[selectedKnife].Offset [cite: 97]

    vm = knifeTemplate:WaitForChild("Camera"):Clone() [cite: 97]
    vm.Name = selectedKnife [cite: 97]
    vm.Parent = camera [cite: 97]

    disableCollisions(vm) [cite: 97]
    hideOriginalKnife(knife) [cite: 98]

    local myModel = getTFolder():FindFirstChild(player.Name) or getCTFolder():FindFirstChild(player.Name) [cite: 98]
    if myModel and myModel.Parent.Name == "Terrorists" then [cite: 98]
        local tGloves = RS.Assets.Weapons:WaitForChild("T Glove") [cite: 98]
        attachAsset(tGloves, "Left Arm",  "Left Arm",  "Glove", CFrame.new(0, 0, -1.5)) [cite: 98]
        attachAsset(tGloves, "Right Arm", "Right Arm", "Glove", CFrame.new(0, 0, -1.5)) [cite: 98]
    else [cite: 98]
        local sleeves   = RS.Assets.Sleeves:WaitForChild("IDF") [cite: 98]
        local ctGloves  = RS.Assets.Weapons:WaitForChild("CT Glove") [cite: 98]

        attachAsset(sleeves,  "Left Arm",  "Left Arm",  "Sleeve", CFrame.new(0, 0, 0.5)) [cite: 99]
        attachAsset(ctGloves, "Left Arm",  "Left Arm",  "Glove",  CFrame.new(0, 0, -1.5)) [cite: 99]
        attachAsset(sleeves,  "Right Arm", "Right Arm", "Sleeve", CFrame.new(0, 0, 0.5)) [cite: 99]
        attachAsset(ctGloves, "Right Arm", "Right Arm", "Glove",  CFrame.new(0, 0, -1.5)) [cite: 99]
    end [cite: 99]

    local animController = vm:FindFirstChildOfClass("AnimationController") or vm:FindFirstChildOfClass("Animator") [cite: 99]
    animator = animController:FindFirstChildWhichIsA("Animator") or animController [cite: 99]

    local animFolder = RS.Assets.WeaponAnimations:WaitForChild(selectedKnife):WaitForChild("CameraAnimations") [cite: 99]

    equipAnim       = animator:LoadAnimation(animFolder:WaitForChild("Equip")) [cite: 99]
    idleAnim        = animator:LoadAnimation(animFolder:WaitForChild("Idle")) [cite: 100]
    inspectAnim     = animator:LoadAnimation(animFolder:WaitForChild("Inspect")) [cite: 100]
    HeavySwingAnim  = animator:LoadAnimation(animFolder:WaitForChild("Heavy Swing")) [cite: 100]
    Swing1Anim      = animator:LoadAnimation(animFolder:WaitForChild("Swing1")) [cite: 100]
    Swing2Anim      = animator:LoadAnimation(animFolder:WaitForChild("Swing2")) [cite: 100]

    vm:SetPrimaryPartCFrame(camera.CFrame * CFrame.new(0, -1.5, 5)) [cite: 100]
    TweenService:Create(vm.PrimaryPart, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { [cite: 100]
        CFrame = camera.CFrame * knifeOffset [cite: 100]
    }):Play() [cite: 100]

    equipAnim:Play() [cite: 100]
    playSound("Equip", "1") [cite: 101]

    CAS:BindAction(ACTION_INSPECT, handleAction, false, Enum.KeyCode.F) [cite: 101]
    CAS:BindAction(ACTION_ATTACK,  handleAction, false, Enum.UserInputType.MouseButton1) [cite: 101]
end [cite: 101]

--// ========================================== [cite: 101]
--// SKIN CHANGER LOGIC [cite: 101]
--// ========================================== [cite: 101]
local function applyWeaponSkin(model) [cite: 101]
    if not model or not SkinChangerEnabled or not isAlive() then return end [cite: 101]

    local skinName = SelectedSkins[model.Name] [cite: 101]
    if not skinName then return end [cite: 101]

    pcall(function() [cite: 101]
        local skinFolder = SkinsFolder:FindFirstChild(model.Name) [cite: 101]
        if not skinFolder then return end [cite: 101]

        local skinType = skinFolder:FindFirstChild(skinName) [cite: 101]
        local sourceFolder = skinType and skinType:FindFirstChild("Camera") and skinType.Camera:FindFirstChild(WEAR) [cite: 102]
        if not sourceFolder then return end [cite: 102]

        for _, obj in ipairs(camera:GetChildren()) do [cite: 102]
            local left  = obj:FindFirstChild("Left Arm") [cite: 102]
            local right = obj:FindFirstChild("Right Arm") [cite: 102]
            if left or right then [cite: 102]
                local gloveFolder = SkinsFolder:FindFirstChild("Sports Gloves") [cite: 103]
                local gloveSkin   = gloveFolder and gloveFolder:FindFirstChild(SelectedSkins["Sports Gloves"]) [cite: 103]
                local gloveSource = gloveSkin and gloveSkin:FindFirstChild("Camera") and gloveSkin.Camera:FindFirstChild(WEAR) [cite: 103]

                if gloveSource then [cite: 103]
                    for _, side in ipairs({"Left Arm", "Right Arm"}) do [cite: 103]
                        local arm = obj:FindFirstChild(side) [cite: 104]
                        local src = gloveSource:FindFirstChild(side) [cite: 104]
                        if arm and src then [cite: 104]
                            local gloveMesh = arm:FindFirstChild("Glove") [cite: 105]
                            if gloveMesh then [cite: 105]
                                local existing = gloveMesh:FindFirstChildOfClass("SurfaceAppearance") [cite: 105]
                                if existing then existing:Destroy() end [cite: 106]
                                
                                local clone = src:Clone() [cite: 106]
                                if clone:IsA("BasePart") or clone:IsA("MeshPart") then [cite: 107]
                                    clone.CanCollide = false [cite: 107]
                                    clone.Anchored = false [cite: 107]
                                    clone.CanTouch = false [cite: 108]
                                    clone.CanQuery = false [cite: 108]
                                end [cite: 108]
                                clone.Name = "SurfaceAppearance" [cite: 109]
                                clone.Parent = gloveMesh [cite: 109]
                            end [cite: 109]
                        end [cite: 110]
                    end [cite: 110]
                end [cite: 110]
            end [cite: 110]
        end [cite: 110]

        if not GLOVES[model.Name] then [cite: 110]
            local weaponFolder = model:FindFirstChild("Weapon") [cite: 110]
            if weaponFolder then [cite: 111]
                for _, part in ipairs(weaponFolder:GetDescendants()) do [cite: 111]
                    if part:IsA("BasePart") or part:IsA("MeshPart") then [cite: 111]
                        local newSkin = sourceFolder:FindFirstChild(part.Name) [cite: 111]
                        if newSkin then [cite: 112]
                            local existing = part:FindFirstChildOfClass("SurfaceAppearance") [cite: 112]
                            if existing then existing:Destroy() end [cite: 112]
                            
                            local clone = newSkin:Clone() [cite: 113]
                            if clone:IsA("BasePart") or clone:IsA("MeshPart") then [cite: 113]
                                clone.CanCollide = false [cite: 113]
                                clone.Anchored = false [cite: 114]
                                clone.CanTouch = false [cite: 114]
                                clone.CanQuery = false [cite: 115]
                            end [cite: 115]
                            clone.Name = "SurfaceAppearance" [cite: 115]
                            clone.Parent = part [cite: 115]
                        end [cite: 116]
                    end [cite: 116]
                end [cite: 116]
            end [cite: 116]
        end [cite: 116]

        model:SetAttribute("SkinApplied", skinName) [cite: 116]
    end) [cite: 116]
end [cite: 116]

--// ========================================== [cite: 116]
--// HITBOX EXPANDER GERENCIADOR [cite: 116]
--// ========================================== [cite: 116]
local HitboxManager = { Storage = {}, Listeners = {} } [cite: 116]

function HitboxManager:Apply(enemy, head, size) [cite: 116]
    if not head or not head:IsA("BasePart") then return end [cite: 117]
    if self.Storage[enemy] and self.Storage[enemy].Instance ~= head then self:Reset(enemy) end [cite: 117]

    if not self.Storage[enemy] then [cite: 117]
        self.Storage[enemy] = { [cite: 117]
            Instance = head, [cite: 117]
            OriginalSize = head.Size, [cite: 117]
            OriginalTransparency = head.Transparency [cite: 117]
        } [cite: 117]
        if self.Listeners[enemy] then self.Listeners[enemy]:Disconnect() end [cite: 117]
        self.Listeners[enemy] = enemy.AncestryChanged:Connect(function(_, parent) [cite: 118]
            if not parent then self:Reset(enemy) end [cite: 118]
        end) [cite: 118]
    end [cite: 118]

    head.Size = Vector3.new(size, size, size) [cite: 118]
    head.CanCollide = false [cite: 118]
    head.Transparency = 0.5 [cite: 118]
end [cite: 118]

function HitboxManager:Reset(enemy) [cite: 118]
    local data = self.Storage[enemy] [cite: 118]
    if data and data.Instance and data.Instance.Parent then [cite: 118]
        pcall(function() [cite: 118]
            data.Instance.Size = data.OriginalSize [cite: 119]
            data.Instance.Transparency = data.OriginalTransparency [cite: 119]
        end) [cite: 119]
    end [cite: 119]
    
    self.Storage[enemy] = nil [cite: 119]
    if self.Listeners[enemy] then [cite: 119]
        self.Listeners[enemy]:Disconnect() [cite: 119]
        self.Listeners[enemy] = nil [cite: 119]
    end [cite: 119]
end [cite: 119]

function HitboxManager:ResetAll() [cite: 119]
    for enemy, _ in pairs(self.Storage) do self:Reset(enemy) end [cite: 119]
end [cite: 119]

--// ========================================== [cite: 119]
--// ESP ENGINE CORE (BOX/HEALTH/NAME/DIST) [cite: 119]
--// ========================================== [cite: 119]
local EspRenderEngine = { Cache = {} } [cite: 119]

local function createEspElements() [cite: 119]
    local e = { [cite: 120]
        boxOutline = Drawing.new("Square"), box = Drawing.new("Square"), [cite: 120]
        name = Drawing.new("Text"), distance = Drawing.new("Text"), [cite: 120]
        healthOutline = Drawing.new("Line"), healthBar = Drawing.new("Line") [cite: 120]
    } [cite: 120]
    e.boxOutline.Thickness = 3 [cite: 120]
    e.boxOutline.Filled = false [cite: 120]
    e.boxOutline.Color = Color3.new(0, 0, 0) [cite: 120]
    e.box.Thickness = 1 [cite: 120]
    e.box.Filled = false [cite: 120]
    e.box.Color = Color3.fromRGB(155, 89, 182) [cite: 120]
    e.name.Center = true [cite: 120]
    e.name.Outline = true [cite: 120]
    e.name.Color = Color3.new(1, 1, 1) [cite: 121]
    e.name.Size = 13 [cite: 121]
    e.distance.Center = true [cite: 121]
    e.distance.Outline = true [cite: 121]
    e.distance.Color = Color3.new(0.8, 0.8, 0.8) [cite: 121]
    e.distance.Size = 11 [cite: 121]
    e.healthOutline.Thickness = 3 [cite: 121]
    e.healthOutline.Color = Color3.new(0, 0, 0) [cite: 121]
    e.healthBar.Thickness = 1 [cite: 121]
    e.healthBar.Color = Color3.new(0, 1, 0) [cite: 121]
    return e [cite: 121]
end [cite: 121]

function EspRenderEngine:Clear(enemy) [cite: 121]
    if self.Cache[enemy] then [cite: 121]
        for _, obj in pairs(self.Cache[enemy]) do [cite: 121]
            pcall(function() [cite: 122]
                obj.Visible = false [cite: 122]
                obj:Remove() [cite: 122]
            end) [cite: 122]
        end [cite: 122]
        self.Cache[enemy] = nil [cite: 122]
    end [cite: 122]
end [cite: 122]

function EspRenderEngine:ClearAll() [cite: 122]
    for enemy, _ in pairs(self.Cache) do self:Clear(enemy) end [cite: 122]
end [cite: 122]

function EspRenderEngine:Update(enemy, screenSpecs) [cite: 122]
    if not State.Visuals.Esp then return self:ClearAll() end [cite: 122]
    if not self.Cache[enemy] then self.Cache[enemy] = createEspElements() end [cite: 123]
    local esp = self.Cache[enemy] [cite: 123]
    
    local boxH = math.abs(screenSpecs.HeadPos.Y - screenSpecs.LegPos.Y) [cite: 123]
    local boxW = boxH / 2 [cite: 123]
    
    if State.Visuals.Box then [cite: 123]
        local pos = Vector2.new(screenSpecs.RootPos.X - boxW / 2, screenSpecs.HeadPos.Y) [cite: 123]
        esp.boxOutline.Size = Vector2.new(boxW, boxH) [cite: 123]
        esp.boxOutline.Position = pos [cite: 123]
        esp.boxOutline.Visible = true [cite: 123]
        esp.box.Size = Vector2.new(boxW, boxH) [cite: 124]
        esp.box.Position = pos [cite: 124]
        esp.box.Visible = true [cite: 124]
    else [cite: 124]
        esp.boxOutline.Visible, esp.box.Visible = false, false [cite: 124]
    end [cite: 124]

    if State.Visuals.Health then [cite: 124]
        local barX = screenSpecs.RootPos.X - boxW / 2 - 6 [cite: 124]
        esp.healthOutline.From = Vector2.new(barX, screenSpecs.HeadPos.Y - 1) [cite: 124]
        esp.healthOutline.To = Vector2.new(barX, screenSpecs.HeadPos.Y + boxH + 1) [cite: 124]
        esp.healthOutline.Visible = true [cite: 125]

        esp.healthBar.From = Vector2.new(barX, screenSpecs.HeadPos.Y + boxH) [cite: 125]
        esp.healthBar.To = Vector2.new(barX, screenSpecs.HeadPos.Y + boxH - (boxH * screenSpecs.HpPct)) [cite: 125]
        esp.healthBar.Color = Color3.new(1 - screenSpecs.HpPct, screenSpecs.HpPct, 0) [cite: 125]
        esp.healthBar.Visible = true [cite: 125]
    else [cite: 125]
        esp.healthOutline.Visible, esp.healthBar.Visible = false, false [cite: 125]
    end [cite: 125]

    if State.Visuals.Name and screenSpecs.Distance < (State.Visuals.MaxDistance * 0.75) then [cite: 125]
        esp.name.Text = enemy.Name [cite: 126]
        esp.name.Position = Vector2.new(screenSpecs.RootPos.X, screenSpecs.HeadPos.Y - 18) [cite: 126]
        esp.name.Visible = true [cite: 126]
    else [cite: 126]
        esp.name.Visible = false [cite: 126]
    end [cite: 126]

    if State.Visuals.Distance then [cite: 126]
        esp.distance.Text = string.format("[%dm]", screenSpecs.Distance) [cite: 126]
        esp.distance.Position = Vector2.new(screenSpecs.RootPos.X, screenSpecs.HeadPos.Y + boxH + 2) [cite: 126]
        esp.distance.Visible = true [cite: 126]
    else [cite: 126]
        esp.distance.Visible = false [cite: 127]
    end [cite: 127]
end [cite: 127]

--// ========================================== [cite: 127]
--// COMBAT LOGIC (AIMBOT HELPER) [cite: 127]
--// ========================================== [cite: 127]
local FOVCircle = Drawing.new("Circle") [cite: 127]
FOVCircle.Filled = false [cite: 127]
FOVCircle.Thickness = 1 [cite: 127]
FOVCircle.Color = Color3.fromRGB(255, 255, 255) [cite: 127]

local function getClosestEnemyToMouse() [cite: 127]
    local target = nil [cite: 127]
    local shortestDist = State.Combat.FOV [cite: 127]
    local enemyFolder = getEnemyFolder() [cite: 127]
    
    if not enemyFolder or not State.Combat.Aimbot then return nil end [cite: 127]
    
    local mousePos = UserInputService:GetMouseLocation() [cite: 127]
    for _, enemy in ipairs(enemyFolder:GetChildren()) do [cite: 127]
        local cData = PlayerCache[enemy] or updatePlayerCache(enemy) [cite: 128]
        if cData and cData.Humanoid.Health > 0 and cData.Head.Parent then -- Trava de segurança .Parent
            local headPos, onScreen = camera:WorldToViewportPoint(cData.Head.Position) [cite: 128]
            if onScreen then [cite: 128]
                local d = (Vector2.new(headPos.X, headPos.Y) - mousePos).Magnitude [cite: 128]
                if d < shortestDist then [cite: 128]
                    shortestDist = d [cite: 129]
                    target = cData.Head [cite: 129]
                end [cite: 129]
            end [cite: 129]
        end [cite: 129]
    end [cite: 129]
    return target [cite: 129]
end [cite: 129]

--// Limpeza Automática do Cache de Jogadores [cite: 129]
Players.PlayerRemoving:Connect(function(plr) [cite: 130]
    for enemy, _ in pairs(PlayerCache) do [cite: 130]
        if enemy.Name == plr.Name then [cite: 130]
            PlayerCache[enemy] = nil [cite: 130]
        end [cite: 130]
    end [cite: 130]
end) [cite: 130]

--// ========================================== [cite: 130]
--// CENTRAL FRAME ENGINE [cite: 130]
--// ========================================== [cite: 130]
RunService.RenderStepped:Connect(function() [cite: 130]
    if scriptRunning and vm and vm.PrimaryPart then [cite: 130]
        vm.PrimaryPart.CFrame = camera.CFrame * knives[selectedKnife].Offset [cite: 130]

        if not (equipAnim and equipAnim.IsPlaying) and not inspecting and not swinging then [cite: 131]
            if idleAnim and not idleAnim.IsPlaying then [cite: 131]
                idleAnim:Play() [cite: 131]
            end [cite: 131]
        end [cite: 131]
    end [cite: 131]

    local mouseLocation = UserInputService:GetMouseLocation() [cite: 131]
    
    if State.Combat.Aimbot and State.Combat.FOV > 0 then [cite: 131]
        FOVCircle.Position = mouseLocation [cite: 132]
        FOVCircle.Radius = State.Combat.FOV [cite: 132]
        FOVCircle.Visible = true [cite: 132]
    else [cite: 132]
        FOVCircle.Visible = false [cite: 132]
    end [cite: 132]

    if State.Combat.Aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) and isAlive() then [cite: 132]
        local target = getClosestEnemyToMouse() [cite: 132]
        if target and mousemoverel then [cite: 132]
            local tPos = camera:WorldToViewportPoint(target.Position) [cite: 132]
            
            -- Jitter Humano Dinâmico [cite: 133]
            local jitterX = math.random(-100, 100) / 1500 [cite: 133]
            local jitterY = math.random(-100, 100) / 1500 [cite: 133]
            
            local moveX = ((tPos.X - mouseLocation.X) / State.Combat.Smoothing) + jitterX [cite: 133]
            local moveY = ((tPos.Y - mouseLocation.Y) / State.Combat.Smoothing) + jitterY [cite: 134]
            
            mousemoverel(moveX, moveY) [cite: 134]
        end [cite: 134]
    end [cite: 134]

    local enemyFolder = getEnemyFolder() [cite: 134]
    if not State.Visuals.Esp or not enemyFolder then [cite: 134]
        EspRenderEngine:ClearAll() [cite: 134]
        return [cite: 135]
    end [cite: 135]

    local localCenter = camera.CFrame.Position [cite: 135]
    local activeThisFrame = {} [cite: 135]

    for _, enemy in ipairs(enemyFolder:GetChildren()) do [cite: 135]
        local cData = PlayerCache[enemy] or updatePlayerCache(enemy) [cite: 135]

        if cData and cData.Humanoid.Health > 0 and cData.Root.Parent then [cite: 135]
            local dist = (localCenter - cData.Root.Position).Magnitude [cite: 135]
        
            if dist <= State.Visuals.MaxDistance then [cite: 136]
                activeThisFrame[enemy] = true [cite: 136]
                local rootPos, onScreen = camera:WorldToViewportPoint(cData.Root.Position) [cite: 136]
                if onScreen then [cite: 136]
                    local headPos = camera:WorldToViewportPoint(cData.Head.Position + Vector3.new(0, 0.5, 0)) [cite: 136]
                    local legPos = camera:WorldToViewportPoint(cData.Root.Position - Vector3.new(0, 3, 0)) [cite: 137]
                    EspRenderEngine:Update(enemy, { [cite: 137]
                        RootPos = rootPos, [cite: 137]
                        HeadPos = headPos, [cite: 137]
                        LegPos = legPos, [cite: 138]
                        Distance = math.floor(dist), [cite: 138]
                        HpPct = cData.Humanoid.Health / cData.Humanoid.MaxHealth [cite: 138]
                    }) [cite: 138]
                else [cite: 139]
                    EspRenderEngine:Clear(enemy) [cite: 139]
                end [cite: 139]
            end [cite: 139]
        end [cite: 139]
    end [cite: 139]

    for cachedEnemy, _ in pairs(EspRenderEngine.Cache) do [cite: 139]
        if not activeThisFrame[cachedEnemy] then [cite: 139]
            EspRenderEngine:Clear(cachedEnemy) [cite: 139]
        end [cite: 140]
    end [cite: 140]
end) [cite: 140]

--// Background Workers [cite: 140]
RunService.Heartbeat:Connect(function() [cite: 140]
    if not isAlive() then return end [cite: 140]
    
    -- Auto BunnyHop [cite: 140]
    if State.Movement.Bhop and UserInputService:IsKeyDown(Enum.KeyCode.Space) then [cite: 140]
        local myModel = getTFolder():FindFirstChild(player.Name) or getCTFolder():FindFirstChild(player.Name) [cite: 140]
        local hum = myModel and myModel:FindFirstChildOfClass("Humanoid") [cite: 140]
        if hum and hum:GetState() ~= Enum.HumanoidStateType.Jumping and hum:GetState() ~= Enum.HumanoidStateType.Freefall then [cite: 140]
            hum.Jump = true [cite: 140]
        end [cite: 141]
    end [cite: 141]

    -- Hitbox expander synchronization [cite: 141]
    local enemyFolder = getEnemyFolder() [cite: 141]
    if enemyFolder then [cite: 141]
        for _, enemy in ipairs(enemyFolder:GetChildren()) do [cite: 141]
            local cData = PlayerCache[enemy] or updatePlayerCache(enemy) [cite: 141]
            if cData and cData.Humanoid.Health > 0 and cData.Head.Parent then [cite: 141]
                if State.Combat.Hitbox then [cite: 141]
                    HitboxManager:Apply(enemy, cData.Head, State.Combat.HitboxSize) [cite: 142]
                else [cite: 142]
                    HitboxManager:Reset(enemy) [cite: 142]
                end [cite: 142]
            end [cite: 142]
        end [cite: 142]
    else [cite: 142]
        HitboxManager:ResetAll() [cite: 143]
    end [cite: 143]
end) [cite: 143]

--// Viewmodel Watch Dog Thread [cite: 143]
task.spawn(function() [cite: 143]
    while true do [cite: 143]
        local living = isAlive() [cite: 143]
        local currentKnife = getKnifeInCamera() [cite: 143]

        if scriptRunning and living and currentKnife and not spawned then [cite: 143]
            spawnViewmodel(currentKnife) [cite: 143]
        elseif (not scriptRunning or not currentKnife or not living) and spawned then [cite: 143]
            removeViewmodel() [cite: 144]
        end [cite: 144]

        task.wait(0.1) [cite: 144]
    end [cite: 144]
end) [cite: 144]

--// Triggerbot Processing Thread [cite: 144]
task.spawn(function() [cite: 144]
    while task.wait(0.01) do [cite: 144]
        if State.Combat.Triggerbot and isAlive() then [cite: 144]
            local vSize = camera.ViewportSize [cite: 144]
            local ray = camera:ViewportPointToRay(vSize.X / 2, vSize.Y / 2) [cite: 144]
            local params = RaycastParams.new() [cite: 144]
        
            params.FilterType = Enum.RaycastFilterType.Exclude [cite: 145]
            
            local ignore = {camera} [cite: 145]
            local myChar = getTFolder():FindFirstChild(player.Name) or getCTFolder():FindFirstChild(player.Name) [cite: 145]
            if myChar then table.insert(ignore, myChar) end [cite: 145]
            params.FilterDescendantsInstances = ignore [cite: 145]
            
            local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, params) [cite: 146]
            if hit and hit.Instance then [cite: 146]
                local model = hit.Instance:FindFirstAncestorOfClass("Model") [cite: 146]
                local enemyFolder = getEnemyFolder() [cite: 146]
                if model and enemyFolder and model.Parent == enemyFolder then [cite: 146]
                    local hum = model:FindFirstChildOfClass("Humanoid") [cite: 146]
                    if hum and hum.Health > 0 then [cite: 147]
                        if State.Combat.TriggerDelay > 0 then [cite: 147]
                            task.wait(State.Combat.TriggerDelay / 1000) [cite: 147]
                        end [cite: 148]
                        
                        -- TRAVA DE SEGURANÇA: Executa o clique apenas se a função global existir no executor
                        if mouse1click then 
                            pcall(mouse1click)
                        elseif mouse1press and mouse1release then
                            pcall(function()
                                mouse1press()
                                task.wait(0.02)
                                mouse1release()
                            end)
                        end
                        task.wait(0.05) [cite: 148]
                    end [cite: 148]
                end [cite: 149]
            end [cite: 149]
        end [cite: 149]
    end [cite: 149]
end) [cite: 149]

--// Evento reativo puro para aplicar skins [cite: 149]
camera.ChildAdded:Connect(function(obj) [cite: 150]
    if not SkinChangerEnabled or not isAlive() then return end [cite: 150]
    task.wait(COOLDOWN) [cite: 150]
    applyWeaponSkin(obj) [cite: 150]
end) [cite: 150]

local playerGui = player:WaitForChild("PlayerGui", 5) [cite: 150]
if playerGui then [cite: 150]
    playerGui.ChildAdded:Connect(function(child) [cite: 150]
        if State.Visuals.AntiFlash and child.Name == "FlashbangEffect" then [cite: 150]
            task.defer(function() child:Destroy() end) [cite: 150]
        end [cite: 150]
    end) [cite: 150]
end [cite: 150]

game:GetService("Lighting").ChildAdded:Connect(function(child) [cite: 150]
    if State.Visuals.AntiFlash and child.Name == "FlashbangColorCorrection" then [cite: 150]
        task.defer(function() child:Destroy() end) [cite: 151]
    end [cite: 151]
end) [cite: 151]

local debris = Workspace:FindFirstChild("Debris") [cite: 151]
if debris then [cite: 151]
    debris.ChildAdded:Connect(function(child) [cite: 151]
        if State.Visuals.AntiSmoke and child.Name:match("Voxel") then [cite: 151]
            task.defer(function() child:Destroy() end) [cite: 151]
        end [cite: 151]
    end) [cite: 151]
end [cite: 151]

--// SKIN DROPDOWN GENERATOR FACTORY [cite: 151]
local function CreateSkinDropdown(weaponName) [cite: 151]
    local folder = SkinsFolder:FindFirstChild(weaponName) [cite: 151]
    if not folder then return end [cite: 151]

    local options = {} [cite: 151]
    for _, skin in ipairs(folder:GetChildren()) do [cite: 151]
        table.insert(options, skin.Name) [cite: 151]
    end [cite: 152]
    
    table.sort(options) -- OTIMIZAÇÃO: Organiza as skins em ordem alfabética no menu

    if not SelectedSkins[weaponName] then [cite: 152]
        SelectedSkins[weaponName] = options[1] [cite: 152]
    end [cite: 152]

    local dp = Tab_Skins:CreateDropdown({ [cite: 152]
        Name = weaponName, [cite: 152]
        Options = options, [cite: 152]
        CurrentOption = {SelectedSkins[weaponName]}, [cite: 152]
        Flag = "Skin_" .. weaponName, [cite: 152]
        Callback = function(opt) [cite: 152]
            local newSkin = opt[1] [cite: 152]
            SelectedSkins[weaponName] = newSkin [cite: 153]

            if DropdownObjects[weaponName] then [cite: 153]
                for _, other in ipairs(DropdownObjects[weaponName]) do [cite: 153]
                    if other.CurrentOption[1] ~= newSkin then [cite: 153]
                        other:Set({newSkin}) [cite: 153]
                    end [cite: 154]
                end [cite: 154]
            end [cite: 154]

            for _, obj in ipairs(camera:GetChildren()) do [cite: 154]
                obj:SetAttribute("SkinApplied", nil) [cite: 154]
                applyWeaponSkin(obj) [cite: 154]
            end [cite: 155]
        end [cite: 155]
    }) [cite: 155]

    DropdownObjects[weaponName] = DropdownObjects[weaponName] or {} [cite: 155]
    table.insert(DropdownObjects[weaponName], dp) [cite: 155]
end [cite: 155]

--// INTERFACE SECTIONS [cite: 155]

-- Tab: Combat [cite: 155]
Tab_Combat:CreateSection("Legit Aimbot") [cite: 155]
Tab_Combat:CreateToggle({Name = "Enable Aimbot", CurrentValue = false, Flag = "A_1", Callback = function(v) State.Combat.Aimbot = v end}) [cite: 155]
Tab_Combat:CreateSlider({Name = "Field of View", Range = {10, 300}, Increment = 5, Suffix = "px", CurrentValue = 100, Flag = "A_2", Callback = function(v) State.Combat.FOV = v end}) [cite: 155]
Tab_Combat:CreateSlider({Name = "Smoothing", Range = {1, 15}, Increment = 1, Suffix = " factor", CurrentValue = 3, Flag = "A_3", Callback = function(v) State.Combat.Smoothing = v end}) [cite: 155]

Tab_Combat:CreateSection("TriggerBot Core") [cite: 156]
Tab_Combat:CreateToggle({Name = "Enable Triggerbot", CurrentValue = false, Flag = "T_1", Callback = function(v) State.Combat.Triggerbot = v end}) [cite: 156]
Tab_Combat:CreateSlider({Name = "Reaction Delay", Range = {0, 300}, Increment = 5, Suffix = "ms", CurrentValue = 0, Flag = "T_2", Callback = function(v) State.Combat.TriggerDelay = v end}) [cite: 156]

Tab_Combat:CreateSection("Target Hitbox") [cite: 156]
Tab_Combat:CreateToggle({Name = "Expand Hitbox Size", CurrentValue = false, Flag = "H_1", Callback = function(v) State.Combat.Hitbox = v end}) [cite: 156]
Tab_Combat:CreateSlider({Name = "Hitbox Multiplier", Range = {2, 15}, Increment = 0.5, Suffix = " studs", CurrentValue = 3, Flag = "H_2", Callback = function(v) State.Combat.HitboxSize = v end}) [cite: 156]

Tab_Combat:CreateSection("Movement Mechanics") [cite: 156]
Tab_Combat:CreateToggle({Name = "Auto BunnyHop", CurrentValue = false, Flag = "M_1", Callback = function(v) State.Movement.Bhop = v end}) [cite: 156]

-- Tab: Visuals [cite: 157]
Tab_Visuals:CreateSection("Master ESP Switch") [cite: 157]
Tab_Visuals:CreateToggle({Name = "Enable Player Visuals", CurrentValue = false, Flag = "V_1", Callback = function(v) State.Visuals.Esp = v end}) [cite: 157]
Tab_Visuals:CreateSlider({Name = "Max Render Distance", Range = {100, 2000}, Increment = 50, Suffix = "m", CurrentValue = 400, Flag = "V_2", Callback = function(v) State.Visuals.MaxDistance = v end}) [cite: 157]

Tab_Visuals:CreateSection("ESP Components") [cite: 157]
Tab_Visuals:CreateToggle({Name = "Draw 2D Bounding Box", CurrentValue = true, Flag = "V_3", Callback = function(v) State.Visuals.Box = v end}) [cite: 157]
Tab_Visuals:CreateToggle({Name = "Show Health Metric Bar", CurrentValue = true, Flag = "V_4", Callback = function(v) State.Visuals.Health = v end}) [cite: 157]
Tab_Visuals:CreateToggle({Name = "Display Player Names", CurrentValue = true, Flag = "V_5", Callback = function(v) State.Visuals.Name = v end}) [cite: 157]
Tab_Visuals:CreateToggle({Name = "Display Distance Label", CurrentValue = true, Flag = "V_6", Callback = function(v) State.Visuals.Distance = v end}) [cite: 158]

Tab_Visuals:CreateSection("World Modifiers") [cite: 158]
Tab_Visuals:CreateToggle({Name = "Disable Flashbang Effects", CurrentValue = false, Flag = "W_1", Callback = function(v) State.Visuals.AntiFlash = v end}) [cite: 158]
Tab_Visuals:CreateToggle({Name = "Disable Smoke Particles", CurrentValue = false, Flag = "W_2", Callback = function(v) State.Visuals.AntiSmoke = v end}) [cite: 158]

-- Tab: Skins [cite: 158]
Tab_Skins:CreateSection("CT & T | Knives Skins / Gloves / Weapons") [cite: 158]

Tab_Skins:CreateToggle({ [cite: 159]
    Name = "Enable SkinChanger", [cite: 159]
    CurrentValue = false, [cite: 159]
    Flag = "MainToggle", [cite: 159]
    Callback = function(Value) [cite: 159]
        SkinChangerEnabled = Value [cite: 159]
        if not Value then [cite: 159]
            for _, obj in ipairs(camera:GetChildren()) do [cite: 159]
                obj:SetAttribute("SkinApplied", nil) [cite: 159]
            end [cite: 159]
        end [cite: 160]
    end [cite: 160]
}) [cite: 160]

Tab_Skins:CreateToggle({ [cite: 160]
    Name = "Enabled Custom Knife", [cite: 160]
    CurrentValue = false, [cite: 160]
    Flag = "KnifeToggle", [cite: 160]
    Callback = function(Value) [cite: 160]
        scriptRunning = Value [cite: 160]
        if not Value then [cite: 160]
            removeViewmodel() [cite: 160]
        end [cite: 160]
    end [cite: 160]
}) [cite: 160]

Tab_Skins:CreateDropdown({ [cite: 160]
    Name = "Selected Custom Knife", [cite: 160]
    Options = {"Butterfly Knife", "Karambit", "M9 Bayonet", "Flip Knife", "Gut Knife"}, [cite: 160]
    CurrentOption = {"Butterfly Knife"}, [cite: 161]
    MultipleOptions = false, [cite: 161]
    Flag = "KnifeDropdown", [cite: 161]
    Callback = function(Options) [cite: 161]
        selectedKnife = Options[1] [cite: 161]
        if spawned then [cite: 161]
            removeViewmodel() [cite: 161]
        end [cite: 161]
    end [cite: 161]
}) [cite: 161]

-- Carregamento Dinâmico de Dropdowns [cite: 161]
Tab_Skins:CreateSection("Knives Skins") [cite: 161]
for name in pairs(KNIVES) do CreateSkinDropdown(name) end [cite: 161]

Tab_Skins:CreateSection("CT & T | Gloves") [cite: 161]
for name in pairs(GLOVES) do CreateSkinDropdown(name) end [cite: 162]

Tab_Skins:CreateSection("CT | Weapons") [cite: 162]
for name in pairs(CT_ONLY) do CreateSkinDropdown(name) end [cite: 162]

Tab_Skins:CreateSection("T | Weapons") [cite: 162]
for name in pairs(SHARED) do CreateSkinDropdown(name) end [cite: 162]

-- Elementos Restantes [cite: 162]
for _, folder in ipairs(SkinsFolder:GetChildren()) do [cite: 162]
    local n = folder.Name [cite: 162]
    if not IgnoreFolders[n] and not KNIVES[n] and not GLOVES[n] and not CT_ONLY[n] and not SHARED[n] then [cite: 162]
        CreateSkinDropdown(n) [cite: 162]
    end [cite: 162]
end [cite: 162]

--// Load configuration registry [cite: 162]
Rayfield:LoadConfiguration() [cite: 162]

end