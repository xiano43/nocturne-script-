local REPO = "xiano43/nocturne-script-"
local RAW = "https://raw.githubusercontent.com/" .. REPO .. "/main/"
local API = "https://api.github.com/repos/" .. REPO .. "/contents/status.txt"
local g = (getgenv and getgenv()) or _G
local Http = game:GetService("HttpService")
local http = request or http_request

local function kabari(teks)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Nocturne", Text = teks, Duration = 8})
    end)
end

local function serverOn()
    local ok, s = pcall(function() return game:HttpGet(RAW .. "status.txt?t=" .. os.time()) end)
    if not ok then return nil end
    return s:match("^%s*ON%s*$") ~= nil
end

local function jalankan()
    local ok, err = pcall(function()
        g.XianoKeyOK = true
        loadstring(game:HttpGet(RAW .. "script.lua?t=" .. os.time()))()
    end)
    if not ok then kabari("Gagal: " .. tostring(err)) end
end

local gui = Instance.new("ScreenGui")
gui.Name = "NocturneLoader"
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = (gethui and gethui()) or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")

local box = Instance.new("Frame")
box.AnchorPoint = Vector2.new(0.5, 0.5)
box.Position = UDim2.fromScale(0.5, 0.5)
box.Size = UDim2.fromOffset(280, 140)
box.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
box.Parent = gui

box.Size = UDim2.fromOffset(440, 180)
box.BorderSizePixel = 0
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 14)
local cahaya = {}
for i, tebal in ipairs({2, 6, 12, 20}) do
    local st = Instance.new("UIStroke")
    st.Color = Color3.new(1, 1, 1)
    st.Thickness = tebal
    local lapis = Instance.new("Frame")
    lapis.Size = UDim2.fromScale(1, 1)
    lapis.BackgroundTransparency = 1
    lapis.Parent = box
    Instance.new("UICorner", lapis).CornerRadius = UDim.new(0, 14)
    st.Parent = lapis
    cahaya[i] = st
end
local skala = Instance.new("UIScale", box)
skala.Scale = 0.2
game:GetService("TweenService"):Create(skala, TweenInfo.new(0.5, Enum.EasingStyle.Back), {Scale = 1}):Play()

local foto = Instance.new("ImageLabel")
foto.Size = UDim2.fromScale(1, 1)
foto.ZIndex = 0
foto.BackgroundColor3 = Color3.fromRGB(25, 20, 40)
foto.ScaleType = Enum.ScaleType.Crop
foto.Parent = box
Instance.new("UICorner", foto).CornerRadius = UDim.new(0, 14)

local bawah = Instance.new("Frame")
bawah.AnchorPoint = Vector2.new(0.5, 1)
bawah.Position = UDim2.new(0.5, 0, 1, -6)
bawah.Size = UDim2.fromOffset(280, 118)
bawah.BackgroundTransparency = 1
bawah.ZIndex = 3
bawah.Parent = box

task.spawn(function()
    while gui.Parent do
        local denyut = (math.sin(os.clock() * 3) + 1) / 2
        for i, st in ipairs(cahaya) do
            st.Transparency = math.min(0.95, (i - 1) * 0.25 + denyut * 0.2)
        end
        task.wait()
    end
end)
task.spawn(function()
    while gui.Parent do
        local p = Instance.new("Frame")
        local s = math.random(2, 5)
        p.Size = UDim2.fromOffset(s, s)
        p.Position = UDim2.new(math.random(), 0, 1, -6)
        p.BackgroundColor3 = Color3.new(1, 1, 1)
        p.BorderSizePixel = 0
        p.ZIndex = 1
        p.Parent = box
        local t = game:GetService("TweenService"):Create(p, TweenInfo.new(2.5), {Position = UDim2.new(p.Position.X.Scale, 0, 0, 4), BackgroundTransparency = 1})
        t.Completed:Connect(function() p:Destroy() end)
        t:Play()
        task.wait(0.15)
    end
end)

local function putarGif()
local function gifToSheet(d, maxSide)
local yield = (task and task.wait) or function() end
if d:sub(1,3) ~= "GIF" then error("bukan file GIF") end
local function u16(p) local a, c = d:byte(p, p+1) return a + c*256 end
local function be32(n) return string.char(math.floor(n/16777216)%256, math.floor(n/65536)%256, math.floor(n/256)%256, n%256) end
local crcT = {}
for n = 0, 255 do
local c = n
for _ = 1, 8 do
if c%2 == 1 then c = bit32.bxor(3988292384, math.floor(c/2)) else c = math.floor(c/2) end
end
crcT[n] = c
end
local function chunk(kind, data)
local s, c = kind..data, 4294967295
for i = 1, #s do
c = bit32.bxor(crcT[bit32.bxor(c%256, s:byte(i))], math.floor(c/256))
if i % 200000 == 0 then yield() end
end
return be32(#data)..s..be32(4294967295 - c)
end
local function png(w, h, raw)
local z, i = {"\120\1"}, 1
while i <= #raw do
local part = raw:sub(i, i+65534)
i = i + #part
local n = #part
z[#z+1] = string.char(i > #raw and 1 or 0, n%256, math.floor(n/256), (65535-n)%256, math.floor((65535-n)/256))..part
end
local a, c = 1, 0
for k = 1, #raw do
a = (a + raw:byte(k)) % 65521
c = (c + a) % 65521
if k % 200000 == 0 then yield() end
end
z[#z+1] = be32(c*65536 + a)
return "\137PNG\r\n\26\n"..chunk("IHDR", be32(w)..be32(h).."\8\6\0\0\0")..chunk("IDAT", table.concat(z))..chunk("IEND", "")
end
local function palette(p, n)
local t = {}
for i = 0, n-1 do t[i] = d:sub(p+i*3, p+i*3+2).."\255" end
return t
end
local function blocks(p)
local t = {}
while true do
local n = d:byte(p)
if not n or n == 0 then return table.concat(t), p+1 end
t[#t+1] = d:sub(p+1, p+n)
p = p+n+1
end
end
local function lzw(data, min)
local out, count = {}, 0
local pre, suf, first, stack = {}, {}, {}, {}
local clear = 2^min
for i = 0, clear-1 do first[i] = i end
local size, nextc, prev = min+1, clear+2, nil
local buf, bits, p = 0, 0, 1
while true do
while bits < size do
local byte = data:byte(p)
if not byte then return out end
buf = buf + byte * 2^bits
bits = bits + 8
p = p + 1
end
local width = 2^size
local code = math.floor(buf % width)
buf = math.floor(buf / width)
bits = bits - size
if code == clear then
size, nextc, prev = min+1, clear+2, nil
elseif code == clear+1 then
return out
elseif not prev then
count = count + 1
out[count] = code
prev = code
else
local incode, n = code, 0
if code >= nextc then n = 1 stack[1] = first[prev] code = prev end
while code > clear do n = n + 1 stack[n] = suf[code] code = pre[code] end
n = n + 1
stack[n] = code
for i = n, 1, -1 do count = count + 1 out[count] = stack[i] end
if nextc < 4096 then
pre[nextc], suf[nextc], first[nextc] = prev, code, first[prev]
nextc = nextc + 1
if nextc == 2^size and size < 12 then size = size + 1 end
end
prev = incode
end
end
end
local W, H, flags = u16(7), u16(9), d:byte(11)
local p, gct = 14, nil
if flags >= 128 then
local n = 2^(flags%8 + 1)
gct = palette(p, n)
p = p + n*3
end
local scale = math.min(1, maxSide / math.max(W, H))
local tw, th = math.max(1, math.floor(W*scale)), math.max(1, math.floor(H*scale))
local empty = "\0\0\0\0"
local store = {}
local function removeBackground(px)
local stack, n, seen = {}, 0, {}
local function push(i)
if seen[i] then return end
seen[i] = true
local r, gr, bl, al = px[i]:byte(1, 4)
if al == 0 or (r <= 28 and gr <= 28 and bl <= 28) then n = n + 1 stack[n] = i end
end
for x = 1, tw do push(x) push((th-1)*tw + x) end
for y = 0, th-1 do push(y*tw + 1) push(y*tw + tw) end
while n > 0 do
local i = stack[n]
n = n - 1
px[i] = empty
local x = (i-1) % tw
if x > 0 then push(i-1) end
if x < tw-1 then push(i+1) end
if i > tw then push(i-tw) end
if i + tw <= tw*th then push(i+tw) end
end
for i = 1, tw*th do
local r, gr, bl = px[i]:byte(1, 3)
if r <= 6 and gr <= 6 and bl <= 6 then px[i] = empty end
end
end
local canvas = {}
for i = 1, W*H do canvas[i] = empty end
local frames, delay, trans, disposal, total = 0, 0, nil, 0, 0
local minX, minY, maxX, maxY = tw, th, -1, -1
while p <= #d and frames < 40 do
local b = d:byte(p)
if b == 33 then
if d:byte(p+1) == 249 then
local f = d:byte(p+3)
disposal = math.floor(f/4) % 8
delay = u16(p+4)
trans = f%2 == 1 and d:byte(p+6) or nil
end
local _, np = blocks(p+2)
p = np
elseif b == 44 then
local x, y, w, h, f = u16(p+1), u16(p+3), u16(p+5), u16(p+7), d:byte(p+9)
p = p+10
local pal = gct
if f >= 128 then
local n = 2^(f%8 + 1)
pal = palette(p, n)
p = p + n*3
end
local min = d:byte(p)
local data, np = blocks(p+1)
p = np
local idx = lzw(data, min)
local rows = {}
if math.floor(f/64) % 2 == 1 then
for _, pass in ipairs({{0,8},{4,8},{2,4},{1,2}}) do
for r = pass[1], h-1, pass[2] do rows[#rows+1] = r end
end
end
local saved
if disposal == 3 then saved = {} for i = 1, W*H do saved[i] = canvas[i] end end
for i = 1, math.min(#idx, w*h) do
local v = idx[i]
if v ~= trans then
local r = math.floor((i-1)/w)
r = rows[r+1] or r
local cx, cy = x + (i-1)%w, y + r
if cx < W and cy < H then canvas[cy*W + cx + 1] = pal[v] or empty end
end
end
local px = {}
for ty = 0, th-1 do
local sy = math.floor(ty*H/th)
for tx = 0, tw-1 do px[ty*tw + tx + 1] = canvas[sy*W + math.floor(tx*W/tw) + 1] end
end
for ty = 0, th-1 do
for tx = 0, tw-1 do
if px[ty*tw + tx + 1]:byte(4) > 0 then
if tx < minX then minX = tx end
if tx > maxX then maxX = tx end
if ty < minY then minY = ty end
if ty > maxY then maxY = ty end
end
end
end
frames = frames + 1
total = total + (delay > 1 and delay or 10)
store[frames] = px
yield()
if disposal == 2 then
for cy = y, math.min(H, y+h)-1 do
for cx = x, math.min(W, x+w)-1 do canvas[cy*W + cx + 1] = empty end
end
elseif saved then
canvas = saved
end
trans, disposal = nil, 0
else
break
end
end
if frames == 0 then error("GIF tidak punya frame") end
if maxX < 0 then minX, minY, maxX, maxY = 0, 0, tw-1, th-1 end
local cw, ch = maxX-minX+1, maxY-minY+1
local step = math.ceil(frames/24)
local pick = {}
for k = 1, frames, step do pick[#pick+1] = store[k] end
local n = #pick
local cols = math.max(1, math.min(n, math.ceil(math.sqrt(n*ch/cw))))
local rows = math.ceil(n/cols)
local fitScale = math.min(1, 1024/(cols*cw), 1024/(rows*ch))
local fw, fh = math.floor(cw*fitScale), math.floor(ch*fitScale)
local lines = {}
for r = 0, rows-1 do
for y = 0, fh-1 do
local sy = minY + math.floor(y*ch/fh)
local line, len = {"\0"}, 1
for c = 0, cols-1 do
local px = pick[r*cols + c + 1]
for x = 0, fw-1 do
len = len + 1
line[len] = px and px[sy*tw + minX + math.floor(x*cw/fw) + 1] or empty
end
end
lines[#lines+1] = table.concat(line)
end
yield()
end
local sheet = png(cols*fw, rows*fh, table.concat(lines))
return sheet, n, total/frames/100*step, cols, fw, fh
end
    assert(writefile and readfile and isfile and getcustomasset, "executor tidak mendukung file")
    local nama = "nocturne_key_sZMza7ua"
    if not isfile(nama .. ".txt") then
        local data = game:HttpGet("https://cdn.imagetourls.com/uploads/tyImg/sZMza7ua.gif")
        local sheet, n, d, cols, w, h = gifToSheet(data, 260)
        writefile(nama .. ".png", sheet)
        writefile(nama .. ".txt", table.concat({n, d, cols, w, h}, " "))
    end
    local v = {}
    for num in readfile(nama .. ".txt"):gmatch("[%d%.]+") do v[#v + 1] = tonumber(num) end
    local n, d, cols, w, h = v[1], v[2], v[3], v[4], v[5]
    foto.ImageRectSize = Vector2.new(w, h)
    box.Size = UDim2.fromOffset(440, math.clamp(math.floor(440 * h / w), 180, 290))
    foto.Image = getcustomasset(nama .. ".png")
    local k = 0
    while gui.Parent do
        foto.ImageRectOffset = Vector2.new((k % cols) * w, math.floor(k / cols) * h)
        k = (k + 1) % n
        task.wait(math.max(d, 0.03))
    end
end
task.spawn(function()
    local ok, err = pcall(putarGif)
    if not ok then kabari("GIF gagal: " .. tostring(err)) end
end)

local function buat(kelas, teks, x, y, w)
    local o = Instance.new(kelas)
    o.Position = UDim2.fromOffset(x, y - 6)
    o.BackgroundTransparency = 0.35
    Instance.new("UICorner", o).CornerRadius = UDim.new(0, 8)
    o.Size = UDim2.fromOffset(w, 30)
    o.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    o.TextColor3 = Color3.new(1, 1, 1)
    o.Font = Enum.Font.GothamBold
    o.TextSize = 13
    o.Text = teks
    o.Parent = bawah
    return o
end

local judul = buat("TextLabel", "Masukkan key", 10, 8, 260)
local input = buat("TextBox", "", 10, 46, 260)
input.PlaceholderText = "KEY"
input.ClearTextOnFocus = false
input.ClipsDescendants = true
local masuk = buat("TextButton", "Masuk", 10, 84, 170)
local tutup = buat("TextButton", "Tutup", 186, 84, 84)
tutup.Activated:Connect(function() gui:Destroy() end)

local function panelAdmin(token)
    local header = {Authorization = "Bearer " .. token, Accept = "application/vnd.github+json"}
    local function ambil()
        local r = http({Url = API .. "?t=" .. os.time(), Method = "GET", Headers = header})
        assert(r.StatusCode == 200, "token ditolak (" .. r.StatusCode .. ")")
        return Http:JSONDecode(r.Body)
    end
    local ok, err = pcall(ambil)
    if not ok then judul.Text = "Key admin salah" kabari(tostring(err)) return end
    input:Destroy() masuk:Destroy()
    if writefile then pcall(writefile, "nocturne_token.txt", token) end
    judul.Text = "Kontrol Panel Admin"
    local function atur(nama, isi)
        local ok2, err2 = pcall(function()
            local r = http({Url = API, Method = "PUT", Headers = header, Body = Http:JSONEncode({
                message = "server " .. nama, content = isi, sha = ambil().sha})})
            assert(r.StatusCode == 200, "gagal menyimpan (" .. r.StatusCode .. ")")
        end)
        judul.Text = ok2 and ("Server: " .. nama) or "Gagal"
        if not ok2 then kabari(tostring(err2)) end
    end
    buat("TextButton", "Server ON", 10, 46, 127).Activated:Connect(function() atur("ON", "T04=") end)
    buat("TextButton", "Server OFF", 143, 46, 127).Activated:Connect(function() atur("OFF", "T0ZG") end)
    buat("TextButton", "Jalankan script", 10, 84, 170).Activated:Connect(function() gui:Destroy() jalankan() end)
end

masuk.Activated:Connect(function()
    local key = input.Text:gsub("%s", "")
    if key:lower() == "admin_key" then
        if isfile and isfile("nocturne_token.txt") then
            key = readfile("nocturne_token.txt")
        else
            judul.Text = "Pertama kali: tempel token github_pat_"
            return
        end
    end
    if key:sub(1, 11) == "github_pat_" then
        if not http then judul.Text = "Executor tidak mendukung" return end
        panelAdmin(key)
    elseif key:upper() ~= "XIANOGANTENG" then
        judul.Text = "Key salah"
    elseif not serverOn() then
        judul.Text = "Server mati / sedang update"
    else
        gui:Destroy()
        g.NocturneSesi = (g.NocturneSesi or 0) + 1
        local sesi = g.NocturneSesi
        jalankan()
        while g.NocturneSesi == sesi do
            task.wait(60)
            if serverOn() == false and g.NocturneSesi == sesi then
                if g.XianoCleanup then pcall(g.XianoCleanup) end
                if g.UnlockAllStop then pcall(g.UnlockAllStop) end
                kabari("Server dimatikan admin")
                break
            end
        end
    end
end)
