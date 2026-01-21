--[[ 
    AUTO-REFILL LEGACYPOSE (PERSISTENTE)
    - Espera 2 segundos para iniciar.
    - Verifica a cada 2 segundos se o item está na sua Backpack.
    - Se sumir, ele busca: 1º no ReplicatedStorage (Global), 2º nos outros Players.
]]

task.wait(2)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local ItemName = "LegacyPose"

-- Função para procurar o item em qualquer lugar possível
local function BuscarItemOriginal()
    -- 1. Tenta buscar no ReplicatedStorage (Onde ficam os modelos do jogo)
    -- Isso permite pegar o item mesmo se não houver ninguém com ele no servidor
    local template = ReplicatedStorage:FindFirstChild(ItemName, true) -- O 'true' faz uma busca profunda
    if template and template:IsA("Tool") then
        return template
    end

    -- 2. Se não achou no storage, busca nos outros jogadores (como você fazia antes)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local item = p.Backpack:FindFirstChild(ItemName) or (p.Character and p.Character:FindFirstChild(ItemName))
            if item then
                return item
            end
        end
    end
    
    return nil
end

-- Loop Infinito de Verificação (Anti-Morte)
task.spawn(function()
    while true do
        task.wait(2) -- Verifica a cada 2 segundos
        
        -- Verifica se o item JÁ ESTÁ com você (na mochila ou na mão)
        local jaTemNaMochila = LocalPlayer.Backpack:FindFirstChild(ItemName)
        local jaTemNaMao = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild(ItemName)
        
        if not jaTemNaMochila and not jaTemNaMao then
            print("🔍 Item sumiu! Tentando recuperar...")
            
            local original = BuscarItemOriginal()
            
            if original then
                local clone = original:Clone()
                clone.Parent = LocalPlayer.Backpack
                print("✅ LegacyPose recuperado com sucesso!")
            else
                warn("⚠️ Não foi possível encontrar o LegacyPose no servidor no momento.")
            end
        end
    end
end)
