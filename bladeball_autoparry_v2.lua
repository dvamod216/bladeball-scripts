--[[
    bladeball_autoparry_v2.lua
    Auto-parry co debounce, rate limit, va dieu kien chat hon ban v1.
    Chay trong executor khi dang trong tran Blade Ball.
]]

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local Workspace         = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local Remotes = ReplicatedStorage:WaitForChild("Remotes", 10)
if not Remotes then
    warn("[AutoParry v2] Khong co Remotes - dung.")
    return
end

local ParryButtonPress = Remotes:FindFirstChild("ParryButtonPress")
local ParryAttempt     = Remotes:FindFirstChild("ParryAttempt")
local UseButtonPress   = ParryButtonPress ~= nil
local ParryRemote      = UseButtonPress and ParryButtonPress or ParryAttempt

if not ParryRemote then
    warn("[AutoParry v2] Khong co ParryButtonPress/ParryAttempt - dung.")
    return
end

local Balls = Workspace:WaitForChild("Balls", 10)
if not Balls then
    warn("[AutoParry v2] Khong co Workspace.Balls - dung.")
    return
end

print(("[AutoParry v2] Remote dung: %s (%s)")
    :format(ParryRemote.Name, ParryRemote.ClassName))

local PARRY_MIN       = 2.0
local PARRY_MAX       = 14.0
local MIN_INTERVAL    = 0.25
local ENABLED_DEFAULT = true

local enabled    = ENABLED_DEFAULT
local lastFire   = 0
local lastBallCf = setmetatable({}, { __mode = "k" })

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.R then
        enabled = not enabled
        print("[AutoParry v2] " .. (enabled and "BAT" or "TAT"))
    end
end)

local function getMyChar()
    local char = LocalPlayer.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return nil end
    return hrp
end

local function ballTargetsMe(ball)
    local t = ball:GetAttribute("target")
    return t == LocalPlayer.Name
end

local function ballApproaching(ball, hrp, dt)
    local prev = lastBallCf[ball]
    local cur  = ball.CFrame
    lastBallCf[ball] = cur
    if not prev then return true end
    local toMe = (hrp.Position - cur.Position)
    local vel  = (cur.Position - prev.Position) / math.max(dt, 1e-3)
    return toMe:Dot(vel) > 0
end

local function fireParry(ball, hrp)
    local now = os.clock()
    if now - lastFire < MIN_INTERVAL then return end
    lastFire = now

    local ok, err = pcall(function()
        if UseButtonPress then
            ParryRemote:FireServer()
        else
            ParryRemote:FireServer(
                0.5,
                CFrame.new(hrp.Position, ball.Position),
                { target = ball.Position },
                { hrp.Position.X, hrp.Position.Y }
            )
        end
    end)
    if not ok then
        warn("[AutoParry v2] FireServer loi: " .. tostring(err))
    end
end

RunService.Heartbeat:Connect(function(dt)
    if not enabled then return end

    local hrp = getMyChar()
    if not hrp then return end

    for _, ball in ipairs(Balls:GetChildren()) do
        if ball:IsA("BasePart")
           and ball:GetAttribute("realBall") == true
           and ballTargetsMe(ball)
           and ballApproaching(ball, hrp, dt) then

            local dist = (ball.Position - hrp.Position).Magnitude
            if dist >= PARRY_MIN and dist <= PARRY_MAX then
                fireParry(ball, hrp)
                break
            end
        end
    end
end)

print("[AutoParry v2] Dang chay. Nhan R de bat/tat.")
