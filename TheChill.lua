-- Скрипт проверки времени по Европе (CET/CEST)
-- Если время с 16:00 до 17:00 — кикает с ошибкой, иначе загружает Chilli.lua

local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- Создаём простую панель "Подождите, проверка..."
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TimeCheckGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 320, 0, 100)
frame.Position = UDim2.new(0.5, -160, 0.5, -50)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -20, 1, -20)
label.Position = UDim2.new(0, 10, 0, 10)
label.BackgroundTransparency = 1
label.Text = "Подождите, проверка..."
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextScaled = true
label.Font = Enum.Font.GothamBold
label.Parent = frame

-- Получаем время по Европе (UTC+1 зимой / UTC+2 летом)
-- Используем os.date с UTC и добавляем смещение
local function getEuropeHour()
    -- Определяем, действует ли летнее время (последнее воскресенье марта - последнее воскресенье октября)
    local now = os.time()
    local utc = os.date("!*t", now)
    
    -- Приблизительное определение летнего времени для Европы
    -- Март: последнее воскресенье, Октябрь: последнее воскресенье
    local year = utc.year
    local month = utc.month
    local day = utc.day
    local hour = utc.hour
    
    local isSummer = false
    if month > 3 and month < 10 then
        isSummer = true
    elseif month == 3 then
        -- последнее воскресенье марта
        local lastSunday = 31
        for d = 31, 25, -1 do
            local t = os.date("!*t", os.time({year=year, month=3, day=d, hour=12}))
            if t.wday == 1 then lastSunday = d; break end
        end
        if day > lastSunday then isSummer = true end
        if day == lastSunday and hour >= 1 then isSummer = true end
    elseif month == 10 then
        -- последнее воскресенье октября
        local lastSunday = 31
        for d = 31, 25, -1 do
            local t = os.date("!*t", os.time({year=year, month=10, day=d, hour=12}))
            if t.wday == 1 then lastSunday = d; break end
        end
        if day < lastSunday then isSummer = true end
        if day == lastSunday and hour < 1 then isSummer = true end
    end
    
    local offset = isSummer and 2 or 1
    local europeHour = (utc.hour + offset) % 24
    return europeHour, utc.min, isSummer
end

-- Небольшая задержка, чтобы панель отобразилась
task.wait(0.5)

local hour, minute = getEuropeHour()
print(string.format("[TimeCheck] Europe time: %02d:%02d", hour, minute))

-- Проверяем: если от 16:00 до 17:00 — кикаем
if hour == 16 then
    -- Показываем сообщение об ошибке
    label.Text = "ERROR: Скрипт не может быть загружен\n(временная блокировка 16:00-17:00)"
    label.TextColor3 = Color3.fromRGB(255, 80, 80)
    task.wait(1)
    player:Kick("ERROR: Загрузка скрипта невозможна (16:00-17:00 CET)")
    return
end

-- Иначе загружаем Chilli.lua
label.Text = "Проверка пройдена! Загрузка..."
task.wait(0.5)
screenGui:Destroy()

loadstring(game:HttpGet("https://raw.githubusercontent.com/tienkhanh1/spicy/main/Chilli.lua"))()
