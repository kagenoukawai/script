--[[
    ============================================================
    DRAGON CAT HUB - LICENSE KEY AUTHENTICATION SYSTEM
    Version 1.0 | Blox Fruits | Liquid Glass UI
    ============================================================
    HƯỚNG DẪN CONFIG (BÊN NGOÀI SCRIPT):
        getgenv().Key = "YOUR_LICENSE_KEY"
        getgenv().id  = "YOUR_WHITELIST_ID"
        loadstring(game:HttpGet("URL_SCRIPT"))()

    EXECUTOR SUPPORT:
        - gethui() / syn.protect_gui() / protect_gui()
        - game:HttpGet()
        - syn.request() / request() / http_request()
        - queue_on_teleport (tùy chọn)
        - Đã test: Synapse X, Script-Ware, Krnl, Fluxus, Delta, Codex, Arceus
    ============================================================
]]

--//============================================================
--// 00. SERVICES & SAFE HELPERS
--//============================================================
local Players            = game:GetService("Players")
local TweenService       = game:GetService("TweenService")
local UserInputService   = game:GetService("UserInputService")
local RunService         = game:GetService("RunService")

local LocalPlayer        = Players.LocalPlayer

local function SafeCall(fn, ...)
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
    return nil, a
end

--//============================================================
--// EXECUTOR HELPERS (tích hợp sẵn - không cần sửa)
--//============================================================

-- Lấy parent phù hợp cho ScreenGui (ưu tiên môi trường protected)
local function GetUIParent()
    -- 1) gethui() - Synapse, Krnl, Fluxus, Delta, Codex, Arceus...
    if gethui then
        local ok, hui = pcall(gethui)
        if ok and hui then
            return hui
        end
    end
    -- 2) CoreGui
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then
        return cg
    end
    -- 3) Fallback PlayerGui
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- Bảo vệ GUI khỏi bị game xóa (gọi TRƯỚC khi parent)
local function ProtectGUI(gui)
    if syn and syn.protect_gui then
        pcall(syn.protect_gui, gui)
        return true
    end
    if protect_gui then
        pcall(protect_gui, gui)
        return true
    end
    return false
end

-- Tải source từ URL, tự động dò executor
local function FetchSource(url)
    -- 1) game:HttpGet (phổ biến nhất)
    if game and game.HttpGet then
        local ok, res = pcall(function()
            return game:HttpGet(url)
        end)
        if ok and type(res) == "string" and #res > 0 then
            return res, "HttpGet"
        end
    end
    -- 2) syn.request
    if syn and syn.request then
        local ok, res = pcall(function()
            local r = syn.request({ Url = url, Method = "GET" })
            return r and r.Body
        end)
        if ok and type(res) == "string" and #res > 0 then
            return res, "syn.request"
        end
    end
    -- 3) request (Krnl / Fluxus / Delta / Codex / Arceus)
    if request then
        local ok, res = pcall(function()
            local r = request({ Url = url, Method = "GET" })
            if type(r) == "table" then return r.Body end
            if type(r) == "string" then return r end
            return nil
        end)
        if ok and type(res) == "string" and #res > 0 then
            return res, "request"
        end
    end
    -- 4) http_request (Synapse cũ)
    if http_request then
        local ok, res = pcall(function()
            local r = http_request({ Url = url, Method = "GET" })
            if type(r) == "table" then return r.Body end
            if type(r) == "string" then return r end
            return nil
        end)
        if ok and type(res) == "string" and #res > 0 then
            return res, "http_request"
        end
    end
    return nil, "no method"
end

--//============================================================
--// 01. CONFIGURATION (KHÔNG ĐƯỢC THAY ĐỔI BỞI CONFIG NGOÀI)
--//============================================================
local CONFIG = {
    HubName           = "Dragon Cat Hub",
    Version           = "1.0",
    SupportedGameID   = "2753915549",              -- Blox Fruits
    GetKeyURL         = "https://getkey.cyx",
    DiscordURL        = "Discord:/xxxxx",
    LoaderURL         = "https://nighthub.site/loader.lua",
    SaveFolder        = "DragonCatHub",
    SettingsFile      = "settings.txt",
    RememberKeyFile   = "remember_key.txt",
}

--//============================================================
--// 02. LICENSE DATABASE (200 KEY - KHÔNG ĐƯỢC SỬA)
--//============================================================
local LICENSE_KEYS = {
    "WHcMxpcat4Igm19moxjZqGRtBhrCvo1M",
    "bD2zQwRzlOxLBZet7AeRZrPOhsrD7mIG",
    "VMDjlDjlUIVsiVBosKw1TBWh5MWzIZW5",
    "j1KYwfMh1uoP69WP8LrMmPyiw4LsBZzg",
    "9WUNKvsGfIVAKjMdnfzaVoHFm4aJCXFk",
    "06394WM8fHp3ra3k1jvPcU7P10DEv1Zo",
    "eSON0Sm1zf3zUV4CFJPxIVnq7eIG7O81",
    "dfqp0Gz6EvogoViTo7yylB4jjMhVhNjJ",
    "SlgJh3MynGV7uYMhwJPiJEyoqgLdwfLT",
    "QJXdRkpC965U9Bxk71SIKf0ukXQbjWyG",
    "wstQw8eXVAMD67Y50Z0xHPKNEIZYxJ9H",
    "QQHJdNdGuNLDX1GKlJ9Ch2axk5QIqpPi",
    "3UqypOmStHEN3e4P4B8MUFUq7HrjMUTN",
    "D3g2YrD027Q732gngDfVOnWSs4CNSqc3",
    "TDpPN1hT6tq7USPCMgWsWNAcmuLJLBME",
    "s6DDSPyjVkSZJpStSb50RpO3EAYNXJr6",
    "DS3bGBzmNT0xrptywQtkNFAUlJZSnLOK",
    "ly3jI92ne3sLE0KYwtmQBPfbsEV7n0IA",
    "4UTMlStFwmNq3yvz0S8PIcyT1ChY3hBe",
    "0w48hzuATFWRCZ3aw9Xr00coB7wlvlTK",
    "JjkS7QkP79pzSGiv8zlbrj06lr6zC3NY",
    "zKrXLEPScKLYGFNvegJVK0KqbbbQ4cIu",
    "zt4HfQ0LSSe6ZSZUfb5hfRgsWquv8EJ2",
    "59drOuBCW7uFm979xLlz23Y7Z1l2Z5d6",
    "qP4k6c4yeYuSYNnykzkSyT8WFrXi4f9u",
    "h2LmzcELWMbbrjgrwqOAjeO8w2cRvMRE",
    "GoHVZkjinZxpW7tGhIpA1Sr4GXGV60Tq",
    "OEnbjrYVzxvTqQ1zT2U79PFZnp9kMg1W",
    "7mZibv6b458Cvd4aru1QysbBMoTl0o2i",
    "9dGl6bAKW2WrtdQSp8jLjBwqSOWCtZmM",
    "M7TImyg3USl4E5L14OTWnvhBQolcEySA",
    "ONAc432MEVQj9RCvngPmlDtM7JMR9UDU",
    "sDpUZizLchjsdsCSHzZlEcfj77mCH3XW",
    "pHY8Mk8Z1lGn1NGIvA4q3pWnkOg4pdoa",
    "UsPNtsDY5pg56xMM7pYKImjz4Jxf4qgY",
    "EQ7zBG503rFHXe5aJzKK6D6alXL69AbB",
    "ZeaianD4qy1nbFn8AVEdgsUVkEwBhEgi",
    "sYg7mj6mnHLkgqV51aFG3VwNqGQIXVjL",
    "4qIDIESwfA42CQgmNoJK7UYRkX0XNLg4",
    "ieG7nCXGJ25Ltrfyy5F1QTtSIp2PdJqK",
    "aAKQXQhPDyCRMFEVkJCIeEqiMjk5bUHt",
    "zCS3xMBmhJ46ciRGx3EY36rVqkMDvE7v",
    "tsZykyt0tiS0K6JmuvFRm6YvxKxn1mqs",
    "sbPbkEcO5XCbGizaqEWce9oWvQhZwTjK",
    "4fiWWzuaxXRDMFk5Cg70c9Gk6Z6jgTW8",
    "zR6r569aLlIAbi1FZu4kxCPmHl4swMvp",
    "AAh0cr1u0mAaxLqZrrhQy1WlR1Uw00SE",
    "632pfMz0V44a7S3UhJmLI8cx9SBMb9tG",
    "cE0rENt0OF8LiDtLEeToQ6QZjC2YNx9l",
    "0T2gxWJnEKkT6wA1gJFoKifbrUPllRQW",
    "PSqKqfW1a3dQ1p5XLGorl7yNrpA9jmki",
    "QT37hXWXYFNZrdO07iwAQmf1wvoA5Cwv",
    "q4Sm2GKAX1rGItub4T6lhoK7gcZjyL5U",
    "zr32M2kpVfZZITqtiOZVNCqx0wzU2GQc",
    "66ycD8dhk2UhySDlpLeRQInLTB7jndyT",
    "3xYSL11nSbXVJfOBqCtPy8UhGW9kk1qT",
    "LJzIJzIi5sT9U5LJCA6YANjzTICYatMr",
    "Ev27nx0wEWaMoXCX17PFhWpFqYRFTlOL",
    "GyQfvP212EXq8vifaQsu1h3YS02soCaj",
    "3JkIc5mP1gIPp70QborG55EHAFEvakSy",
    "9hbGcRjYGxt2dj97sRFMNRVjL7lPNwdz",
    "zkr88sMBJK1htSk2hB5J6KR5VoocsKI0",
    "ud1CmYndSvQ3v9OPWzEah8UHCC9wMWKv",
    "iyQ2aXXsquL5gLr418bSJNscp3dKkti7",
    "FIpSsebouT2fFwlnc156dnGxpT0QxYU4",
    "tx9spraUMi2I44MrOIwr3ZBLNkDDbI09",
    "rwhpr8khZLcIXUAaoJg9omXyEk9xU924",
    "m8smPvFofemdCYE479z4OrhYhzLq3Avs",
    "OIA2UQbHxU9QSLiuslDIditRVoEBgruJ",
    "KoFlOLos1ori71DqFYkApvSxOiEKRVVB",
    "iKJXhysS2qeLlz53RaAxmR1phl08tbBD",
    "yfqZWOd2WtYpI9jpZ3gbpur5uDcVDkxe",
    "IrWXec8Ol70D9Wu5rTnPn7jLTneKvBqq",
    "agreQ2KTfvWp6LlOU30Pdq25PfCMz19G",
    "bxscCaFDJ6KVt29szDiEFmB22b1egXm3",
    "ql7KeYkXc3HxRZyDcbOXeZb3tKTjmQB4",
    "uu3uXncLKvb6rRKO8Fiu39BoIbsIKEjo",
    "9PhOB4bzUCsJ2h5Nn5d4V1I3z16TJRL3",
    "1usXsa5xLr4BZGPh6QuuDD0hMWzJ56gi",
    "ANM8SoZwBt47uuRNKSqLjyCpKQUVhk3x",
    "OJipDSRHSV7B1hstYzEXX2SzbW52G1Y0",
    "RzgIK1ac1skJeFinVtKs4JFZaJJvroMH",
    "WisViWrRXcphCGwjFELUbXyxJeTkQLNg",
    "KN1fSLgckva9oDY9q9DJfqQ7mNmGCXpC",
    "cS2OnLz5h4MFjJvThS5220XbvOq9GAo1",
    "kqUgxHL03JWtHKtTSmXwzpj0Uf00lKi4",
    "gSE5MxoQHXn2GLAidE49p1W3faeuaTBg",
    "iLZUjJwRsDOx7PReZEG3OEsMLy59rNdg",
    "7QNODEryIyXxqGgSPjyTWth6zrYMfI4J",
    "xM2KIOe25Dl7LgyUloq2twSLXPV5Osck",
    "oNOuUhQe4KZSQUAYbRRV1WVDXUXplu0O",
    "ITSCiK3IFqcI24eMEUwpmK9nKOGz9E6I",
    "fJnLR0wrv4l3ovgOiT9REbYC7cINec6E",
    "eYpWX6ntxgwbnPKZbKSmlA2DhTKe8ECe",
    "jgAl3poKL7D2YDMU1PFSPhEkiWnrksgn",
    "fE5ctKOrnF2vOeHSdXTx3Y4bqZasImnE",
    "WQ4KrHp52i0DD32NCxpQzUptk4dOS1Fn",
    "WeUlWHVWsN0FVZElDBYLLcWxQekJk0kQ",
    "pbHqbkIM3QHZ4pJUsgHREy9cXHdjTMO8",
    "K44qorcZ7lGCM4A4cQju9cqy7efdYx3B",
    "4qOfMMeJqgsyKKX2BXbBb4EJYhR5rcv8",
    "YwzQMbZM6YwLWtUwiZXyXwLukhtBFVMX",
    "PODQqlQyVDUABo28Xghy1PTvSfFWPYGf",
    "fl3XvyA1llEfcDLfYXnUewJpL58zavLx",
    "Ht9Z6FmEWYJv7sW9U0A96TsO7v3C4EQ2",
    "74DTpuIzhb1pSZn4B4Ad7Np0aFeqaXMD",
    "Uh9oRhAI2QAUC8kzeCiXi7kVvYBI876M",
    "rKpkZ4FbNYkI5hVuerxgDpzg3bPZUBQq",
    "LJxUK7xZThm0FXIyTOUOdrn7glAhzerB",
    "pjYBFGLUtpUTmzgl7R0R3AgfFR2lsYtW",
    "biSJPF1rihUvPbiV27bHSJoYWOFa4UuT",
    "NMrNwJX55Vp0WWhq9PrQcF7ZEP90eGk8",
    "bPUOoJRcNeBZunpFVzbd4Rb9JT1xQQLp",
    "CmD7kosFDyS8DyjU6aB5p0L8VOof65OX",
    "FUtSA4fu0IRPy99fMny8rgIMFe5JEM2o",
    "llsBKDTuxKNN3iJCYq7kC63LE1XQmNBq",
    "jrAVke6F19y9CxsKLUJueBRCIB6uElGB",
    "9sJik3GdsAmkbfsw50Um3rCj78tfKYGe",
    "SLEaoYiC6mPjOD2qj5NmjKCq0wYt8vo0",
    "mnUOGFmLFa0b3tl2nFuIgAojDX2zYaPH",
    "4fpKGP1HKc1gu9d2NbPZJt3S09U3j2lB",
    "QoboOukhnoLC0KwGXKIxsEl9oSawJkLE",
    "8qUM2M31Iyo89ZEWCIrnNL52HlSWb7vG",
    "fhhhd7iMvUAldQ91SXgXHfhZ90UZ2LAp",
    "pwVAEjHTfQl1dDZ48ZzN22lxmbtUYrSE",
    "rFSVFlZEj3iaVVIWloNPx1ZeIjIpOVHN",
    "0LlxUCBROWvEoktNd4esqk4i0belTqrr",
    "VXnOo7RJIudPSgAGKANTHFti2qyj3X49",
    "12VziL5hm0Ncz637tS8CXDmIml14xK3G",
    "vv2GFQCvHhPZVyRRWPTH2d1vwtdlYR9h",
    "oJtFLNDj7JQFKkJxk2dYXkjzPgH8EiEX",
    "togOkquCZn3FR5xyeRVvIOJU1SC1WZOy",
    "cD5qjgcoaQJYamHw81HPHpsdOSXEpOv4",
    "EA8Xj9EY5pFz0Ex424Gmt7bX0ZA4dEhZ",
    "eT3MJfKDPhjpJipeu5OyPkxmla2grhlk",
    "DZFMiaRZT4FMvoRQNv8wGWJ1n5eo6zYH",
    "j22fat1OyhvlB6Qxa7vaM1W8k9HoZa6K",
    "41jb2nl4mvL3ou1reqQBHN9nKFc74JwS",
    "xPksIoGdcNv7Flr6YGGPGomtWyvvqv8C",
    "7kvCzth3l2V6yOMswxJ9eMMB9rwPzzHB",
    "JXFed1il6AD04cdaZKWmB6cxef0WVBZj",
    "Tapa3zvmU5V1QlYy5jDwXboqLncgodmi",
    "zsasby3uUt6hLmBgvoqxBZX5MwhMV8HQ",
    "ZTnudRw2SST2TGmPS2e2InD9oCPJfto6",
    "1ntbSzTkUl45LbjxKFNyNjUdJWzKA5Re",
    "uhnTFOWWgjj19XdyoqEbcEIpjCaA89GQ",
    "xSGa1YQVLnMbmiq7WOsQFkSwkNPwSOI2",
    "sAyJSLT1l2ZEZpChhAKI6G6QcQTlF8bQ",
    "AF10igU6i0ucevCNPPlXHIkWNmchFhQz",
    "6zvPK7o4LUGlGq54AecSud7PqeAX32gH",
    "VVXPum1z8HIuu9d99Qg8ObwPmtdCJgW6",
    "5fBOCM1nze2vmcjjSJFywjlTjlECObQ0",
    "6vuRvApEmJ97ONKVzMJPb05JnhSLUwIC",
    "BZstPJCQ23r4o9D9R8oFXZhix8hP1fZD",
    "y7WTObc5vq1ZyMfMYeZiiqXvBeDyMHUb",
    "5iogKhYUgFDRJUbee6ZN2xZlxAEFtvhN",
    "2A9md0tC5cznsVcXpyFjMIlwW3G8Lyw5",
    "oxGIdwQpNvvgweAKXh6RZlsHUojuJL04",
    "mdebFZL1uTC5d1BxBfscba79rGfi6fhl",
    "3r42drwU3d0sKMwBI1NN9egZSS1EGDqV",
    "K4Zf3nEWTgHIZUJbNX7M6govTim6nzY8",
    "DkCAHt280WLhJKvcrFvorVLpCbT04ypq",
    "RgzKp4eLQS28YHSCMBQoMBlIMMCl3J5V",
    "CQDgPh4hr3LdtP7UfCKxlqwPlfUXs189",
    "kJQBjL7NuEHmUMHry6WoQWG1NTXtXd2o",
    "IWJNs4bNOtgxXlOx5rEjdlQ7c2ZphXsn",
    "fvHXVMOU9H4UNbpgGLJpkFKB2NG4W56M",
    "QpBfpq2saA5xeJMpzH9O4dBgyubnutOQ",
    "VTI7ABN121jlQtSEaANwj9RzsA1xB4ho",
    "DfeyXADtQn3cK4JWqFSVYxJjIMs9Ub1k",
    "iWQG2n9A7LsKzFoij7BgNSDh9815EhXZ",
    "XSV104cPmpWp5Lni9MEvtbkK9Bpm3Fir",
    "reF39psQ0Injg83MzX90lHmYClh0IL3P",
    "lvvxpFL8GkOVsQSYszZmPL06BRlZum2g",
    "2xxmmZMHGakZkOlnYvaQNJqR0BwJCQoh",
    "o5g6p6ZJML5znzbzp224dxmh18JTBOua",
    "Ezyiu1pMiIV61tkJnB3bs9IDJF8beAuS",
    "q9U62KIsodqmPxvTfAymiDiTddhbgM5E",
    "tV0uM7tsfdHYq8lW0KvnZlVwpaNaOauC",
    "cvtgJipsMTrjW242ZEnvsuctXV2VwOrU",
    "UsMHoigaPGn1sxjp2qbSkVV4akEkFzWS",
    "bJOGlt83j7gN6z4DtyN37otBmzqTGzD8",
    "ldDesjKXkEC67IOJ7hy7q8MJ9pMIVgLI",
    "fUviwRsPGzZWyuVBdBZTjZVUa2xofDbl",
    "74D5ksXnCw7i6DBrKVtGYN87QuxcLTq7",
    "dedWTjIxXRLw1IXnJrqtoxd63jeH17Yf",
    "bUfNhHbBdyr0xbgn1tu6B31zJ0noOUAO",
    "i4cVSVhBURJhDQtugot2M9Mc9Gp0raq8",
    "S5g9hKBmgnODGnG2jd7d9mdCQv2OsOCY",
    "k7hLlVp8UQcESY1WONV7LSE3kENy7dby",
    "buVfugbkt2KA22jWSxCIL7ttpB6VAVDb",
    "WrnHhp6HkaOgyvz78uW4zGXwk10dvNFt",
    "vcaA8auvK6myTRXTAj7lUjB6tdPE2mE6",
    "HKAcsggbNPdcsZDR4FvY78wogK71XTIq",
    "PnDn5bjrzsHuxuQA6GHD8olTK1jjfYuL",
    "ELdeRHGa2dQj2CqHwKMuCxCMbTkXEQVx",
    "nebJNC8YBor7vi8tkBRpVClzG4R6Qv1k",
    "VwJNbKjFgkix3wH7r9IPm725ia0hjsQj",
    "OsdlepzUta4HXC0NdDlTrsrBlg6ZYyBo",
    "hMswnUQkNhZehmW1SLPwjyTnytJ5MFbK",
}

local KEY_LOOKUP = {}
for _, k in ipairs(LICENSE_KEYS) do
    KEY_LOOKUP[k] = true
end

--//============================================================
--// 03. WHITELIST
--//============================================================
local WhitelistIDs = {
    ["153601438942"] = true,
    ["129198757199"] = true,
}

--//============================================================
--// 04. BLACKLIST
--//============================================================
local BlacklistKeys = {
    ["1234567"] = true,
}

local BlacklistIDs = {
    ["12345678"] = true,
}

--//============================================================
--// 05. GAME VALIDATION
--//============================================================
local function ValidateGameID()
    local ok, placeId = pcall(function()
        return tostring(game.PlaceId)
    end)
    if not ok then
        return false, "Dragon Cat Hub | Game Not Supported"
    end
    if placeId ~= CONFIG.SupportedGameID then
        return false, "Dragon Cat Hub | Game Not Supported"
    end
    return true
end

--//============================================================
--// 06. AUTHENTICATION
--//============================================================
local function GetCurrentID()
    local gid = nil
    SafeCall(function()
        if getgenv then gid = getgenv().id end
    end)
    if gid ~= nil and gid ~= "" then
        return tostring(gid)
    end
    return tostring(LocalPlayer.UserId)
end

local function Authenticate(key, id)
    local okGame, gameMsg = ValidateGameID()
    if not okGame then
        return false, gameMsg
    end

    if type(key) ~= "string" or key == "" then
        return false, "Key Invalid"
    end

    if BlacklistKeys[key] then
        return false, "Key Blacklisted"
    end

    if type(id) == "string" and BlacklistIDs[id] then
        return false, "ID Blacklisted"
    end

    if type(id) ~= "string" or id == "" or not WhitelistIDs[id] then
        return false, "ID Not on the Whitelist"
    end

    if #key ~= 32 or not KEY_LOOKUP[key] then
        return false, "Key Invalid"
    end

    return true, "Authentication Successful"
end

--//============================================================
--// 07. REMEMBER KEY + SETTINGS STORAGE
--//============================================================
local Settings = {
    Theme           = "Dark",
    Transparency    = 0.15,
    Blur            = true,
    RememberKey     = true,
    Animations      = true,
    Position        = nil,
}

local function FileExists(path)
    if isfile then
        local ok, r = pcall(isfile, path)
        return ok and r
    end
    return false
end

local function EnsureFolder()
    if makefolder and isfolder then
        pcall(function()
            if not isfolder(CONFIG.SaveFolder) then
                makefolder(CONFIG.SaveFolder)
            end
        end)
    end
end

local function SaveTextFile(name, content)
    if not writefile then return false end
    EnsureFolder()
    local path = CONFIG.SaveFolder .. "/" .. name
    local ok = pcall(writefile, path, content)
    return ok
end

local function ReadTextFile(name)
    if not readfile then return nil end
    local path = CONFIG.SaveFolder .. "/" .. name
    if not FileExists(path) then return nil end
    local ok, content = pcall(readfile, path)
    if ok then return content end
    return nil
end

local function DeleteTextFile(name)
    if not delfile then return end
    local path = CONFIG.SaveFolder .. "/" .. name
    pcall(delfile, path)
end

local function SaveSettings()
    local lines = {
        "theme:" .. tostring(Settings.Theme),
        "transparency:" .. tostring(Settings.Transparency),
        "blur:" .. tostring(Settings.Blur),
        "rememberkey:" .. tostring(Settings.RememberKey),
        "animations:" .. tostring(Settings.Animations),
    }
    SaveTextFile(CONFIG.SettingsFile, table.concat(lines, "\n"))
end

local function LoadSettings()
    local content = ReadTextFile(CONFIG.SettingsFile)
    if not content then return end
    for line in string.gmatch(content, "[^\r\n]+") do
        local k, v = line:match("^(%w+):(.+)$")
        if k and v then
            if k == "theme" and (v == "Dark" or v == "Light") then
                Settings.Theme = v
            elseif k == "transparency" then
                local n = tonumber(v)
                if n then Settings.Transparency = math.clamp(n, 0, 0.85) end
            elseif k == "blur" then
                Settings.Blur = (v == "true")
            elseif k == "rememberkey" then
                Settings.RememberKey = (v == "true")
            elseif k == "animations" then
                Settings.Animations = (v == "true")
            end
        end
    end
end

local function SaveRememberKey(key)
    if not Settings.RememberKey then return end
    SaveTextFile(CONFIG.RememberKeyFile, tostring(key))
end

local function LoadRememberKey()
    local content = ReadTextFile(CONFIG.RememberKeyFile)
    if content and #content > 0 then
        return content
    end
    return nil
end

local function ClearRememberKey()
    DeleteTextFile(CONFIG.RememberKeyFile)
end

LoadSettings()

--//============================================================
--// 08. LIQUID GLASS UI
--//============================================================
local UI = {
    Gui         = nil,
    Backdrop    = nil,
    Window      = nil,
    Blur        = nil,
    StatusLabel = nil,
    KeyInput    = nil,
    Tabs        = {},
    TabButtons  = {},
    SettingsUI  = {},
}

local THEME = {
    Dark = {
        WindowColor       = Color3.fromRGB(22, 20, 38),
        WindowTransp      = Settings.Transparency,
        GradientA         = Color3.fromRGB(80, 50, 160),
        GradientB         = Color3.fromRGB(35, 45, 110),
        GradientC         = Color3.fromRGB(30, 20, 60),
        TextColor         = Color3.fromRGB(240, 240, 250),
        SubTextColor      = Color3.fromRGB(170, 170, 200),
        Accent            = Color3.fromRGB(150, 100, 255),
        Accent2           = Color3.fromRGB(90, 140, 255),
        FieldBG           = Color3.fromRGB(35, 32, 60),
        ButtonBG          = Color3.fromRGB(55, 45, 110),
        BorderColor       = Color3.fromRGB(120, 110, 200),
        BackdropColor     = Color3.fromRGB(5, 5, 15),
        BackdropTransp    = 0.35,
    },
    Light = {
        WindowColor       = Color3.fromRGB(235, 235, 245),
        WindowTransp      = Settings.Transparency,
        GradientA         = Color3.fromRGB(200, 180, 255),
        GradientB         = Color3.fromRGB(180, 200, 255),
        GradientC         = Color3.fromRGB(220, 210, 245),
        TextColor         = Color3.fromRGB(30, 25, 60),
        SubTextColor      = Color3.fromRGB(90, 85, 130),
        Accent            = Color3.fromRGB(120, 70, 220),
        Accent2           = Color3.fromRGB(60, 110, 220),
        FieldBG           = Color3.fromRGB(250, 250, 255),
        ButtonBG          = Color3.fromRGB(200, 185, 245),
        BorderColor       = Color3.fromRGB(150, 130, 220),
        BackdropColor     = Color3.fromRGB(220, 220, 235),
        BackdropTransp    = 0.55,
    },
}

local function GetTheme()
    return THEME[Settings.Theme] or THEME.Dark
end

local function Tween(obj, props, time, easing)
    if not Settings.Animations then
        for k, v in pairs(props) do pcall(function() obj[k] = v end) end
        return nil
    end
    local info = TweenInfo.new(time or 0.25, easing or Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

local function Corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 12)
    c.Parent = parent
    return c
end

local function Stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(255, 255, 255)
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0.5
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function Gradient(parent, a, b, c, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, a),
        ColorSequenceKeypoint.new(0.5, b),
        ColorSequenceKeypoint.new(1, c or b),
    })
    g.Rotation = rotation or 45
    g.Parent = parent
    return g
end

local function AddBlur(parent)
    local b = nil
    SafeCall(function()
        b = Instance.new("UIBlur")
        b.Size = UDim2.new(1, 0, 1, 0)
        b.Parent = parent
    end)
    return b
end

local function MakeDraggable(frame, dragArea)
    local dragging = false
    local dragStart, startPos
    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

local function ShowToast(text, color)
    if not UI.Gui then return end
    local old = UI.Gui:FindFirstChild("DCH_Toast")
    if old then old:Destroy() end

    local toast = Instance.new("Frame")
    toast.Name = "DCH_Toast"
    toast.Size = UDim2.new(0, 320, 0, 48)
    toast.Position = UDim2.new(0.5, -160, 0, 24)
    toast.BackgroundColor3 = Color3.fromRGB(35, 30, 65)
    toast.BackgroundTransparency = 0.05
    toast.BorderSizePixel = 0
    toast.Parent = UI.Gui
    Corner(toast, 14)
    Stroke(toast, color or Color3.fromRGB(150, 100, 255), 1.5, 0.2)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(240, 240, 250)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.TextWrapped = true
    lbl.Parent = toast

    toast.Position = UDim2.new(0.5, -160, 0, -60)
    Tween(toast, { Position = UDim2.new(0.5, -160, 0, 24) }, 0.35, Enum.EasingStyle.Back)
    task.delay(2.2, function()
        Tween(toast, { Position = UDim2.new(0.5, -160, 0, -60), BackgroundTransparency = 1 }, 0.25)
        task.wait(0.3)
        if toast and toast.Parent then toast:Destroy() end
    end)
end

-- Build the UI
local function BuildUI()
    local parent = GetUIParent()
    if not parent then return end

    local gui = Instance.new("ScreenGui")
    gui.Name = "DragonCatHub_UI"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 999999

    -- Bảo vệ GUI trước khi parent
    ProtectGUI(gui)
    gui.Parent = parent
    UI.Gui = gui

    -- Backdrop
    local backdrop = Instance.new("Frame")
    backdrop.Name = "Backdrop"
    backdrop.Size = UDim2.new(1, 0, 1, 0)
    backdrop.BackgroundColor3 = GetTheme().BackdropColor
    backdrop.BackgroundTransparency = GetTheme().BackdropTransp
    backdrop.BorderSizePixel = 0
    backdrop.Parent = gui
    UI.Backdrop = backdrop

    if Settings.Blur then
        UI.Blur = AddBlur(backdrop)
    end

    -- Main Window
    local window = Instance.new("Frame")
    window.Name = "Window"
    window.Size = UDim2.new(0, 560, 0, 440)
    window.Position = UDim2.new(0.5, -280, 0.5, -220)
    window.BackgroundColor3 = GetTheme().WindowColor
    window.BackgroundTransparency = GetTheme().WindowTransp
    window.BorderSizePixel = 0
    window.Parent = gui
    UI.Window = window
    Corner(window, 18)
    local winStroke = Stroke(window, GetTheme().BorderColor, 1.2, 0.35)
    UI.WindowStroke = winStroke

    local winGradient = Gradient(window, GetTheme().GradientA, GetTheme().GradientB, GetTheme().GradientC, 135)
    UI.WindowGradient = winGradient

    -- Title Bar
    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, 44)
    titleBar.BackgroundTransparency = 1
    titleBar.Parent = window

    local logoDot = Instance.new("Frame")
    logoDot.Size = UDim2.new(0, 14, 0, 14)
    logoDot.Position = UDim2.new(0, 18, 0.5, -7)
    logoDot.BackgroundColor3 = GetTheme().Accent
    logoDot.BorderSizePixel = 0
    logoDot.Parent = titleBar
    Corner(logoDot, 7)
    local lg = Gradient(logoDot, Color3.fromRGB(180, 120, 255), Color3.fromRGB(90, 140, 255), Color3.fromRGB(180, 120, 255), 0)
    UI.LogoDotGradient = lg

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(0, 300, 1, 0)
    titleLbl.Position = UDim2.new(0, 40, 0, 0)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = CONFIG.HubName .. "  •  v" .. CONFIG.Version
    titleLbl.TextColor3 = GetTheme().TextColor
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = titleBar
    UI.TitleLabel = titleLbl

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -38, 0.5, -14)
    closeBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 80)
    closeBtn.BackgroundTransparency = 0.15
    closeBtn.BorderSizePixel = 0
    closeBtn.Text = ""
    closeBtn.Parent = titleBar
    Corner(closeBtn, 14)

    local closeX = Instance.new("TextLabel")
    closeX.Size = UDim2.new(1, 0, 1, 0)
    closeX.BackgroundTransparency = 1
    closeX.Text = "×"
    closeX.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeX.Font = Enum.Font.GothamBold
    closeX.TextSize = 18
    closeX.Parent = closeBtn

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 28, 0, 28)
    minBtn.Position = UDim2.new(1, -72, 0.5, -14)
    minBtn.BackgroundColor3 = Color3.fromRGB(240, 190, 60)
    minBtn.BackgroundTransparency = 0.15
    minBtn.BorderSizePixel = 0
    minBtn.Text = ""
    minBtn.Parent = titleBar
    Corner(minBtn, 14)

    local minX = Instance.new("TextLabel")
    minX.Size = UDim2.new(1, 0, 1, 0)
    minX.BackgroundTransparency = 1
    minX.Text = "–"
    minX.TextColor3 = Color3.fromRGB(255, 255, 255)
    minX.Font = Enum.Font.GothamBold
    minX.TextSize = 18
    minX.Parent = minBtn

    -- Tab bar
    local tabBar = Instance.new("Frame")
    tabBar.Name = "TabBar"
    tabBar.Size = UDim2.new(1, -36, 0, 40)
    tabBar.Position = UDim2.new(0, 18, 0, 50)
    tabBar.BackgroundColor3 = GetTheme().FieldBG
    tabBar.BackgroundTransparency = 0.3
    tabBar.BorderSizePixel = 0
    tabBar.Parent = window
    Corner(tabBar, 12)
    UI.TabBar = tabBar

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 6)
    tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    tabLayout.Parent = tabBar

    -- Tab content container
    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Size = UDim2.new(1, -36, 1, -140)
    content.Position = UDim2.new(0, 18, 0, 96)
    content.BackgroundTransparency = 1
    content.Parent = window
    UI.Content = content

    local function CreateTab(name)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 160, 0, 30)
        btn.BackgroundColor3 = GetTheme().ButtonBG
        btn.BackgroundTransparency = 0.4
        btn.BorderSizePixel = 0
        btn.Text = name
        btn.TextColor3 = GetTheme().TextColor
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 13
        btn.AutoButtonColor = false
        btn.Parent = tabBar
        Corner(btn, 10)
        btn.Name = "Tab_" .. name
        return btn
    end

    local authTabBtn = CreateTab("Key Authentication")
    local setTabBtn  = CreateTab("Settings")

    local authFrame = Instance.new("Frame")
    authFrame.Name = "AuthFrame"
    authFrame.Size = UDim2.new(1, 0, 1, 0)
    authFrame.BackgroundTransparency = 1
    authFrame.Parent = content

    local setFrame = Instance.new("Frame")
    setFrame.Name = "SetFrame"
    setFrame.Size = UDim2.new(1, 0, 1, 0)
    setFrame.BackgroundTransparency = 1
    setFrame.Visible = false
    setFrame.Parent = content

    UI.Tabs.Auth = authFrame
    UI.Tabs.Settings = setFrame
    UI.TabButtons.Auth = authTabBtn
    UI.TabButtons.Settings = setTabBtn

    local function SelectTab(which)
        if which == "Auth" then
            authFrame.Visible = true
            setFrame.Visible = false
            Tween(authTabBtn, { BackgroundTransparency = 0.05, BackgroundColor3 = GetTheme().Accent })
            Tween(setTabBtn, { BackgroundTransparency = 0.4, BackgroundColor3 = GetTheme().ButtonBG })
        else
            authFrame.Visible = false
            setFrame.Visible = true
            Tween(setTabBtn, { BackgroundTransparency = 0.05, BackgroundColor3 = GetTheme().Accent })
            Tween(authTabBtn, { BackgroundTransparency = 0.4, BackgroundColor3 = GetTheme().ButtonBG })
        end
    end
    SelectTab("Auth")

    authTabBtn.MouseButton1Click:Connect(function() SelectTab("Auth") end)
    setTabBtn.MouseButton1Click:Connect(function() SelectTab("Settings") end)

    -- AUTH TAB
    local logoFrame = Instance.new("Frame")
    logoFrame.Size = UDim2.new(0, 70, 0, 70)
    logoFrame.Position = UDim2.new(0.5, -35, 0, 6)
    logoFrame.BackgroundColor3 = GetTheme().Accent
    logoFrame.BackgroundTransparency = 0.1
    logoFrame.BorderSizePixel = 0
    logoFrame.Parent = authFrame
    Corner(logoFrame, 20)
    local lgFrame = Gradient(logoFrame, Color3.fromRGB(180, 120, 255), Color3.fromRGB(90, 140, 255), Color3.fromRGB(120, 80, 220), 45)
    UI.LogoFrameGradient = lgFrame

    local logoLbl = Instance.new("TextLabel")
    logoLbl.Size = UDim2.new(1, 0, 1, 0)
    logoLbl.BackgroundTransparency = 1
    logoLbl.Text = "🐉"
    logoLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    logoLbl.Font = Enum.Font.GothamBold
    logoLbl.TextSize = 32
    logoLbl.Parent = logoFrame

    local hubTitle = Instance.new("TextLabel")
    hubTitle.Size = UDim2.new(1, 0, 0, 26)
    hubTitle.Position = UDim2.new(0, 0, 0, 84)
    hubTitle.BackgroundTransparency = 1
    hubTitle.Text = CONFIG.HubName
    hubTitle.TextColor3 = GetTheme().TextColor
    hubTitle.Font = Enum.Font.GothamBold
    hubTitle.TextSize = 20
    hubTitle.Parent = authFrame
    UI.HubTitle = hubTitle

    local versionLbl = Instance.new("TextLabel")
    versionLbl.Size = UDim2.new(1, 0, 0, 18)
    versionLbl.Position = UDim2.new(0, 0, 0, 110)
    versionLbl.BackgroundTransparency = 1
    versionLbl.Text = "Version " .. CONFIG.Version .. "  •  Blox Fruits"
    versionLbl.TextColor3 = GetTheme().SubTextColor
    versionLbl.Font = Enum.Font.Gotham
    versionLbl.TextSize = 12
    versionLbl.Parent = authFrame
    UI.VersionLbl = versionLbl

    local inputWrap = Instance.new("Frame")
    inputWrap.Size = UDim2.new(1, -40, 0, 42)
    inputWrap.Position = UDim2.new(0, 20, 0, 140)
    inputWrap.BackgroundColor3 = GetTheme().FieldBG
    inputWrap.BackgroundTransparency = 0.25
    inputWrap.BorderSizePixel = 0
    inputWrap.Parent = authFrame
    Corner(inputWrap, 10)
    Stroke(inputWrap, GetTheme().BorderColor, 1, 0.6)
    UI.InputWrap = inputWrap

    local keyInput = Instance.new("TextBox")
    keyInput.Size = UDim2.new(1, -20, 1, 0)
    keyInput.Position = UDim2.new(0, 10, 0, 0)
    keyInput.BackgroundTransparency = 1
    keyInput.PlaceholderText = "Enter your license key..."
    keyInput.PlaceholderColor3 = GetTheme().SubTextColor
    keyInput.Text = ""
    keyInput.TextColor3 = GetTheme().TextColor
    keyInput.Font = Enum.Font.Gotham
    keyInput.TextSize = 13
    keyInput.TextXAlignment = Enum.TextXAlignment.Left
    keyInput.ClearTextOnFocus = false
    keyInput.Parent = inputWrap
    UI.KeyInput = keyInput

    local rememberRow = Instance.new("Frame")
    rememberRow.Size = UDim2.new(1, -40, 0, 24)
    rememberRow.Position = UDim2.new(0, 20, 0, 190)
    rememberRow.BackgroundTransparency = 1
    rememberRow.Parent = authFrame

    local rememberLbl = Instance.new("TextLabel")
    rememberLbl.Size = UDim2.new(0, 200, 1, 0)
    rememberLbl.BackgroundTransparency = 1
    rememberLbl.Text = "Remember Key on this device"
    rememberLbl.TextColor3 = GetTheme().SubTextColor
    rememberLbl.Font = Enum.Font.Gotham
    rememberLbl.TextSize = 12
    rememberLbl.TextXAlignment = Enum.TextXAlignment.Left
    rememberLbl.Parent = rememberRow

    local rememberToggle = Instance.new("TextButton")
    rememberToggle.Size = UDim2.new(0, 42, 0, 22)
    rememberToggle.Position = UDim2.new(1, -42, 0.5, -11)
    rememberToggle.BackgroundColor3 = Settings.RememberKey and GetTheme().Accent or Color3.fromRGB(80, 80, 100)
    rememberToggle.BorderSizePixel = 0
    rememberToggle.Text = ""
    rememberToggle.AutoButtonColor = false
    rememberToggle.Parent = rememberRow
    Corner(rememberToggle, 11)

    local rememberKnob = Instance.new("Frame")
    rememberKnob.Size = UDim2.new(0, 18, 0, 18)
    rememberKnob.Position = Settings.RememberKey and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
    rememberKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    rememberKnob.BorderSizePixel = 0
    rememberKnob.Parent = rememberToggle
    Corner(rememberKnob, 9)

    local function refreshRememberToggle()
        rememberToggle.BackgroundColor3 = Settings.RememberKey and GetTheme().Accent or Color3.fromRGB(80, 80, 100)
        rememberKnob.Position = Settings.RememberKey and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
    end

    rememberToggle.MouseButton1Click:Connect(function()
        Settings.RememberKey = not Settings.RememberKey
        refreshRememberToggle()
        SaveSettings()
    end)

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Size = UDim2.new(1, -40, 0, 18)
    statusLbl.Position = UDim2.new(0, 20, 0, 222)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Text = ""
    statusLbl.TextColor3 = GetTheme().SubTextColor
    statusLbl.Font = Enum.Font.Gotham
    statusLbl.TextSize = 12
    statusLbl.TextXAlignment = Enum.TextXAlignment.Center
    statusLbl.Parent = authFrame
    UI.StatusLabel = statusLbl

    local function CreateButton(parent, text, color, pos, size)
        local b = Instance.new("TextButton")
        b.Size = size or UDim2.new(0.5, -10, 0, 42)
        b.Position = pos
        b.BackgroundColor3 = color
        b.BackgroundTransparency = 0.05
        b.BorderSizePixel = 0
        b.Text = text
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 13
        b.AutoButtonColor = false
        b.Parent = parent
        Corner(b, 10)
        Stroke(b, Color3.fromRGB(255, 255, 255), 1, 0.7)

        b.MouseEnter:Connect(function()
            Tween(b, { BackgroundTransparency = 0 }, 0.15)
        end)
        b.MouseLeave:Connect(function()
            Tween(b, { BackgroundTransparency = 0.05 }, 0.15)
        end)
        return b
    end

    local submitBtn = CreateButton(authFrame, "Submit", GetTheme().Accent,
        UDim2.new(0, 20, 0, 250), UDim2.new(0.5, -25, 0, 42))
    local getKeyBtn = CreateButton(authFrame, "Get Key", GetTheme().Accent2,
        UDim2.new(0.5, 5, 0, 250), UDim2.new(0.5, -25, 0, 42))
    local discordBtn = CreateButton(authFrame, "Discord", Color3.fromRGB(90, 100, 200),
        UDim2.new(0, 20, 0, 300), UDim2.new(1, -40, 0, 42))

    UI.SubmitBtn = submitBtn
    UI.GetKeyBtn = getKeyBtn
    UI.DiscordBtn = discordBtn

    -- SETTINGS TAB
    local function CreateSettingRow(yPos, labelText)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -40, 0, 34)
        row.Position = UDim2.new(0, 20, 0, yPos)
        row.BackgroundTransparency = 1
        row.Parent = setFrame

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0, 220, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = GetTheme().TextColor
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 13
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = row
        return row
    end

    local function CreateToggle(row, initial)
        local tg = Instance.new("TextButton")
        tg.Size = UDim2.new(0, 42, 0, 22)
        tg.Position = UDim2.new(1, -42, 0.5, -11)
        tg.BackgroundColor3 = initial and GetTheme().Accent or Color3.fromRGB(80, 80, 100)
        tg.BorderSizePixel = 0
        tg.Text = ""
        tg.AutoButtonColor = false
        tg.Parent = row
        Corner(tg, 11)

        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 18, 0, 18)
        knob.Position = initial and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
        knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        knob.BorderSizePixel = 0
        knob.Parent = tg
        Corner(knob, 9)

        local state = initial
        local function refresh()
            tg.BackgroundColor3 = state and GetTheme().Accent or Color3.fromRGB(80, 80, 100)
            knob.Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
        end
        tg.MouseButton1Click:Connect(function()
            state = not state
            refresh()
        end)
        return tg, function() return state end
    end

    local themeRow = CreateSettingRow(6, "Dark / Light Theme")
    local themeBtn = CreateButton(themeRow, Settings.Theme, GetTheme().ButtonBG,
        UDim2.new(1, -100, 0.5, -15), UDim2.new(0, 90, 0, 30))
    themeBtn.TextSize = 12
    UI.SettingsUI.ThemeBtn = themeBtn

    local transRow = CreateSettingRow(48, "UI Transparency")
    local transVal = Instance.new("TextLabel")
    transVal.Size = UDim2.new(0, 50, 1, 0)
    transVal.Position = UDim2.new(1, -60, 0, 0)
    transVal.BackgroundTransparency = 1
    transVal.Text = tostring(Settings.Transparency):sub(1, 4)
    transVal.TextColor3 = GetTheme().SubTextColor
    transVal.Font = Enum.Font.Gotham
    transVal.TextSize = 12
    transVal.Parent = transRow
    UI.SettingsUI.TransVal = transVal

    local transBar = Instance.new("Frame")
    transBar.Size = UDim2.new(0, 180, 0, 6)
    transBar.Position = UDim2.new(1, -250, 0.5, -3)
    transBar.BackgroundColor3 = GetTheme().FieldBG
    transBar.BorderSizePixel = 0
    transBar.Parent = transRow
    Corner(transBar, 3)

    local transFill = Instance.new("Frame")
    transFill.Size = UDim2.new(Settings.Transparency / 0.85, 0, 1, 0)
    transFill.BackgroundColor3 = GetTheme().Accent
    transFill.BorderSizePixel = 0
    transFill.Parent = transBar
    Corner(transFill, 3)

    local transBtn = Instance.new("TextButton")
    transBtn.Size = UDim2.new(1, 0, 1, 0)
    transBtn.BackgroundTransparency = 1
    transBtn.Text = ""
    transBtn.Parent = transBar
    UI.SettingsUI.TransFill = transFill
    UI.SettingsUI.TransBar = transBar

    local function setTransparency(v)
        Settings.Transparency = math.clamp(v, 0, 0.85)
        transFill.Size = UDim2.new(Settings.Transparency / 0.85, 0, 1, 0)
        transVal.Text = tostring(Settings.Transparency):sub(1, 4)
        if UI.Window then
            UI.Window.BackgroundTransparency = Settings.Transparency
        end
    end

    transBtn.MouseButton1Down:Connect(function()
        local function update()
            local mouse = UserInputService:GetMouseLocation()
            local barPos = transBar.AbsolutePosition
            local barSize = transBar.AbsoluteSize
            local rel = math.clamp((mouse.X - barPos.X) / barSize.X, 0, 1)
            setTransparency(rel * 0.85)
        end
        local conn
        conn = UserInputService.InputChanged:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseMovement then update() end
        end)
        UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 then
                if conn then conn:Disconnect() end
            end
        end)
    end)

    local blurRow = CreateSettingRow(90, "Blur Effect")
    local blurToggle, blurGet = CreateToggle(blurRow, Settings.Blur)
    UI.SettingsUI.BlurToggle = blurToggle
    UI.SettingsUI.BlurGet = blurGet

    local remRow = CreateSettingRow(132, "Remember Key")
    local remToggle, remGet = CreateToggle(remRow, Settings.RememberKey)
    UI.SettingsUI.RemToggle = remToggle
    UI.SettingsUI.RemGet = remGet

    local animRow = CreateSettingRow(174, "Animations")
    local animToggle, animGet = CreateToggle(animRow, Settings.Animations)
    UI.SettingsUI.AnimToggle = animToggle
    UI.SettingsUI.AnimGet = animGet

    local resetPosBtn = CreateButton(setFrame, "Reset UI Position", GetTheme().ButtonBG,
        UDim2.new(0, 20, 0, 220), UDim2.new(0.5, -25, 0, 34))
    resetPosBtn.TextSize = 12

    local saveSetBtn = CreateButton(setFrame, "Save Settings", GetTheme().Accent,
        UDim2.new(0.5, 5, 0, 220), UDim2.new(0.5, -25, 0, 34))
    saveSetBtn.TextSize = 12

    local minUIbtn = CreateButton(setFrame, "Minimize UI", Color3.fromRGB(200, 140, 60),
        UDim2.new(0, 20, 0, 264), UDim2.new(1, -40, 0, 34))
    minUIbtn.TextSize = 12

    UI.SettingsUI.ResetPosBtn = resetPosBtn
    UI.SettingsUI.SaveSetBtn = saveSetBtn
    UI.SettingsUI.MinBtn = minUIbtn

    MakeDraggable(window, titleBar)

    closeBtn.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)

    local minimized = false
    local function minimizeWindow()
        minimized = not minimized
        if minimized then
            Tween(window, { Size = UDim2.new(0, 560, 0, 44) }, 0.25, Enum.EasingStyle.Quad)
        else
            Tween(window, { Size = UDim2.new(0, 560, 0, 440) }, 0.25, Enum.EasingStyle.Quad)
        end
    end
    minBtn.MouseButton1Click:Connect(minimizeWindow)
    minUIbtn.MouseButton1Click:Connect(minimizeWindow)

    resetPosBtn.MouseButton1Click:Connect(function()
        Tween(window, { Position = UDim2.new(0.5, -280, 0.5, -220) }, 0.3, Enum.EasingStyle.Back)
        ShowToast("UI position reset", GetTheme().Accent)
    end)

    themeBtn.MouseButton1Click:Connect(function()
        Settings.Theme = (Settings.Theme == "Dark") and "Light" or "Dark"
        themeBtn.Text = Settings.Theme
        local T = GetTheme()
        window.BackgroundColor3 = T.WindowColor
        UI.WindowStroke.Color = T.BorderColor
        UI.WindowGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, T.GradientA),
            ColorSequenceKeypoint.new(0.5, T.GradientB),
            ColorSequenceKeypoint.new(1, T.GradientC),
        })
        backdrop.BackgroundColor3 = T.BackdropColor
        backdrop.BackgroundTransparency = T.BackdropTransp
        titleLbl.TextColor3 = T.TextColor
        hubTitle.TextColor3 = T.TextColor
        versionLbl.TextColor3 = T.SubTextColor
        UI.InputWrap.BackgroundColor3 = T.FieldBG
        keyInput.TextColor3 = T.TextColor
        keyInput.PlaceholderColor3 = T.SubTextColor
        statusLbl.TextColor3 = T.SubTextColor
        rememberLbl.TextColor3 = T.SubTextColor
        submitBtn.BackgroundColor3 = T.Accent
        getKeyBtn.BackgroundColor3 = T.Accent2
        SaveSettings()
    end)

    blurToggle.MouseButton1Click:Connect(function()
        task.wait(0.02)
        Settings.Blur = blurGet()
        if Settings.Blur then
            if not UI.Blur then
                UI.Blur = AddBlur(backdrop)
            end
        else
            if UI.Blur then UI.Blur:Destroy(); UI.Blur = nil end
        end
        SaveSettings()
    end)

    remToggle.MouseButton1Click:Connect(function()
        task.wait(0.02)
        Settings.RememberKey = remGet()
        refreshRememberToggle()
        SaveSettings()
    end)

    animToggle.MouseButton1Click:Connect(function()
        task.wait(0.02)
        Settings.Animations = animGet()
        SaveSettings()
    end)

    saveSetBtn.MouseButton1Click:Connect(function()
        Settings.RememberKey = remGet()
        Settings.Blur = blurGet()
        Settings.Animations = animGet()
        SaveSettings()
        ShowToast("Settings saved", GetTheme().Accent)
    end)

    -- AUTH LOGIC
    local function setStatus(msg, ok)
        statusLbl.Text = msg
        if ok == true then
            statusLbl.TextColor3 = Color3.fromRGB(120, 220, 140)
        elseif ok == false then
            statusLbl.TextColor3 = Color3.fromRGB(240, 100, 100)
        else
            statusLbl.TextColor3 = GetTheme().SubTextColor
        end
    end

    --============================================================
    -- HUB INITIALIZATION (tích hợp executor)
    --============================================================
    local function proceedToHub()
        ShowToast("Authentication Successful", Color3.fromRGB(120, 220, 140))
        task.wait(0.4)
        pcall(function() gui:Destroy() end)

        -- Tải loader từ URL (tự động dò phương thức HTTP của executor)
        local source, method = FetchSource(CONFIG.LoaderURL)
        if not source then
            warn("[Dragon Cat Hub] Không thể tải loader. Executor không hỗ trợ HTTP.")
            return
        end
        print("[Dragon Cat Hub] Loader fetched via: " .. tostring(method))

        -- Chạy loader
        local ok, err = pcall(function()
            local fn = loadstring(source)
            if not fn then error("loadstring returned nil") end
            fn()
        end)
        if not ok then
            warn("[Dragon Cat Hub] Lỗi khi chạy loader: " .. tostring(err))
        end
    end

    local function attemptAuth()
        local key = keyInput.Text or ""
        local id  = GetCurrentID()
        local ok, msg = Authenticate(key, id)
        setStatus(msg, ok)
        if ok then
            if Settings.RememberKey then
                SaveRememberKey(key)
            end
            task.wait(0.3)
            proceedToHub()
        else
            if Settings.RememberKey then
                ClearRememberKey()
            end
        end
    end

    submitBtn.MouseButton1Click:Connect(attemptAuth)
    keyInput.FocusLost:Connect(function(enter)
        if enter then attemptAuth() end
    end)

    getKeyBtn.MouseButton1Click:Connect(function()
        local ok = SafeCall(function()
            if setclipboard then setclipboard(CONFIG.GetKeyURL) end
        end)
        if ok then
            ShowToast("Copied: " .. CONFIG.GetKeyURL, GetTheme().Accent2)
        else
            ShowToast("Copy failed. URL: " .. CONFIG.GetKeyURL, Color3.fromRGB(220, 100, 100))
        end
    end)

    discordBtn.MouseButton1Click:Connect(function()
        local ok = SafeCall(function()
            if setclipboard then setclipboard(CONFIG.DiscordURL) end
        end)
        if ok then
            ShowToast("Copied: " .. CONFIG.DiscordURL, Color3.fromRGB(90, 100, 200))
        else
            ShowToast("Copy failed. Discord: " .. CONFIG.DiscordURL, Color3.fromRGB(220, 100, 100))
        end
    end)

    -- REMEMBER KEY AUTO-LOAD
    local saved = LoadRememberKey()
    if saved and Settings.RememberKey then
        keyInput.Text = saved
        local id = GetCurrentID()
        local ok, msg = Authenticate(saved, id)
        if ok then
            setStatus("Auto-authenticating...", true)
            task.wait(0.4)
            proceedToHub()
        else
            setStatus(msg, false)
            ClearRememberKey()
        end
    end

    -- Fade in
    window.BackgroundTransparency = 1
    if Settings.Animations then
        Tween(window, { BackgroundTransparency = GetTheme().WindowTransp }, 0.35)
    else
        window.BackgroundTransparency = GetTheme().WindowTransp
    end
end

--//============================================================
--// 09 & 10 & 11. INITIALIZATION + ERROR HANDLING
--//============================================================
local function main()
    local okGame, gameMsg = ValidateGameID()
    if not okGame then
        warn("[Dragon Cat Hub] " .. gameMsg)
        local parent = GetUIParent()
        if parent then
            local gui = Instance.new("ScreenGui")
            gui.Name = "DragonCatHub_Error"
            gui.ResetOnSpawn = false
            ProtectGUI(gui)
            gui.Parent = parent
            local frame = Instance.new("Frame")
            frame.Size = UDim2.new(0, 420, 0, 80)
            frame.Position = UDim2.new(0.5, -210, 0.5, -40)
            frame.BackgroundColor3 = Color3.fromRGB(30, 20, 40)
            frame.BorderSizePixel = 0
            frame.Parent = gui
            Corner(frame, 14)
            Stroke(frame, Color3.fromRGB(220, 80, 100), 1.5, 0.2)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, -20, 1, 0)
            lbl.Position = UDim2.new(0, 10, 0, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = gameMsg
            lbl.TextColor3 = Color3.fromRGB(240, 200, 200)
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 14
            lbl.Parent = frame
        end
        return
    end

    local okBuild, errBuild = pcall(BuildUI)
    if not okBuild then
        warn("[Dragon Cat Hub] UI build error: " .. tostring(errBuild))
    end
end

local okMain, errMain = pcall(main)
if not okMain then
    warn("[Dragon Cat Hub] Critical error: " .. tostring(errMain))
end

--//============================================================
--// 12. EXECUTOR PLACEHOLDER (đã tích hợp sẵn)
--//============================================================
--[[
    Các điểm tích hợp executor đã được xử lý tự động:

    1. GetUIParent()
       - Ưu tiên: gethui() (Synapse, Krnl, Fluxus, Delta, Codex, Arceus...)
       - Fallback: CoreGui
       - Cuối cùng: PlayerGui

    2. ProtectGUI(gui)
       - Dùng syn.protect_gui() nếu có (Synapse X, Script-Ware)
       - Fallback: protect_gui()
       - Gọi TRƯỚC khi gui.Parent = parent

    3. FetchSource(url)
       - Tự động dò: game:HttpGet → syn.request → request → http_request
       - Trả về (source, method_used)

    4. proceedToHub()
       - Dùng FetchSource(CONFIG.LoaderURL)
       - loadstring(source)() để chạy hub

    NẾU MUỐN THÊM queue_on_teleport:
       Mở proceedToHub() và thêm trước phần loadstring:
           if queue_on_teleport then
               pcall(queue_on_teleport, string.format(
                   'loadstring(game:HttpGet("%s"))()',
                   CONFIG.LoaderURL
               ))
           end
--]]