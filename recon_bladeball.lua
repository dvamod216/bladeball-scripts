--[[
    recon_bladeball.lua
    Chạy trong executor khi đang ở trong Blade Ball (placeId 13772394625).
    Chỉ đọc, không sửa state. In ra console + lưu file nếu có writefile.
]]

local out = {}
local function log(fmt, ...)
    local line = select("#", ...) > 0 and string.format(fmt, ...) or fmt
    table.insert(out, line)
    print(line)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

log("===== BLADE BALL RECON =====")
log("PlaceId: %s", tostring(game.PlaceId))
log("LocalPlayer: %s", LocalPlayer and LocalPlayer.Name or "?")

log("\n[1] PARRY REMOTES")
local known = {
    {parent = "Remotes", name = "ParryAttempt"},
    {parent = "Remotes", name = "ParryButtonPress"},
    {parent = "Remotes", name = "Parry"},
    {parent = "Remotes", name = "ParryRemote"},
    {parent = "RemoteEvents", name = "Parry"},
    {parent = "RemoteEvents", name = "SpawnBall"},
}
for _, k in ipairs(known) do
    local parent = ReplicatedStorage:FindFirstChild(k.parent)
    local remote = parent and parent:FindFirstChild(k.name)
    log("  %s.%s -> %s", k.parent, k.name,
        remote and remote.ClassName or "KHONG TIM THAY")
end

log("\n[2] TAT CA REMOTE TRONG Remotes / RemoteEvents")
for _, parentName in ipairs({"Remotes", "RemoteEvents"}) do
    local parent = ReplicatedStorage:FindFirstChild(parentName)
    if parent then
        log("  -- %s --", parentName)
        for _, child in ipairs(parent:GetChildren()) do
            log("    %-28s %s", child.Name, child.ClassName)
            if child:IsA("Folder") then
                for _, sub in ipairs(child:GetChildren()) do
                    log("      %-24s %s", sub.Name, sub.ClassName)
                end
            end
        end
    else
        log("  (%s khong ton tai)", parentName)
    end
end

log("\n[3] WORKSPACE.BALLS")
local ballsFolder = Workspace:FindFirstChild("Balls")
if ballsFolder then
    local balls = ballsFolder:GetChildren()
    log("  So ball hien tai: %d", #balls)
    for i, ball in ipairs(balls) do
        if i > 10 then log("  ... va %d ball khac", #balls - 10); break end
        log("  Ball[%d] Name=%s Class=%s", i, ball.Name, ball.ClassName)
        local ok, attrs = pcall(function() return ball:GetAttributes() end)
        if ok and attrs then
            for k, v in pairs(attrs) do
                log("    attr %s = %s", k, tostring(v))
            end
        end
    end
else
    log("  (Khong tim thay Workspace.Balls)")
end

log("\n[4] ABILITY / STORE REMOTES")
local store = ReplicatedStorage:FindFirstChild("Remotes") and
              ReplicatedStorage.Remotes:FindFirstChild("Store")
if store then
    for _, child in ipairs(store:GetChildren()) do
        log("  Store.%s (%s)", child.Name, child.ClassName)
    end
else
    log("  (Khong tim thay Remotes.Store)")
end

log("\n[5] EXECUTOR")
for _, fn in ipairs({"writefile","readfile","getgenv","hookfunction","hookmetamethod","Drawing"}) do
    local exists = (fn == "Drawing") and (type(rawget(getfenv(), "Drawing")) == "table")
                   or (type(rawget(getfenv(), fn)) == "function")
    log("  %-16s %s", fn, tostring(exists))
end

log("\n===== DONE =====")

if type(writefile) == "function" then
    pcall(writefile, "recon_bladeball.txt", table.concat(out, "\n"))
    log("Da luu: recon_bladeball.txt")
end
