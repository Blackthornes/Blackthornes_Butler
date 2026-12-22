-- A bank alt for each realm and side (the owner's pick, 2026-12-22). The
-- bank alt was one name for the whole account, so a pick on a second realm,
-- or on the other side, took the first one away.
--
-- What must hold:
--   1. The name saved before still counts, and nothing writes over it.
--   2. A pick on another realm or side stands beside it.
--   3. Nobody picked here means nobody, whatever was saved before.
--   4. The old name is left alone where it is a character of yours on
--      another realm or side.
--   5. While the client won't say who is playing, nothing is kept.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("bankaltplace")

local said
local function Play(guid, side, saved, char)
    local ns = env.Load()
    _G.UnitGUID = function() return guid end
    _G.UnitFactionGroup = function() return side end
    _G.BlackthornesTS = { Butler = {
        Advise = function() return {} end,
        Holdings = function()
            local list = {
                { key = "Player-11-HORDE", short = "Me Here", realm = "R", faction = "Horde" },
                { key = "Player-11-BANK", short = "Banky Vault", realm = "R", faction = "Horde" },
                { key = "Player-11-ALLY", short = "Ally Me", realm = "R", faction = "Alliance" },
                { key = "Player-11-ALLYBANK", short = "Ally Vault", realm = "R", faction = "Alliance" },
                { key = "Player-22-FAR", short = "Far Me", realm = "Elsewhere", faction = "Horde" },
            }
            for _, entry in ipairs(list) do entry.isCurrent = entry.key == guid end
            return list
        end,
        Lists = function() return {}, nil end,
        FillMail = function() return true end,
        Mailbox = function() end,
    } }
    env.Enable(ns)
    for key, value in pairs(saved or {}) do ns.db[key] = value end
    for key, value in pairs(char or {}) do ns.charDB[key] = value end
    ns.Verdicts:Changed(true)
    said = nil
    ns.Print = function(text) said = text end
    return ns
end
local function Keep(ns) return { bankAlt = ns.db.bankAlt, bankAltHere = ns.db.bankAltHere } end

-- 1.
local ns = Play("Player-11-HORDE", "Horde", { bankAlt = "Banky Vault" })
suite.check("the name from before still counts", ns.BankAlt:Name() == "Banky Vault")
suite.check("and looking writes nothing", ns.db.bankAltHere == nil)

-- 4. and 2.
ns = Play("Player-11-ALLY", "Alliance", Keep(ns))
suite.check("on the other side it is nobody", ns.BankAlt:Name() == nil, ns.BankAlt:Name())
ns.BankAlt:SetName("Ally Vault")
suite.check("a pick there counts there", ns.BankAlt:Name() == "Ally Vault")
suite.check("and the old name is untouched", ns.db.bankAlt == "Banky Vault")
ns = Play("Player-11-HORDE", "Horde", Keep(ns))
suite.check("back on this side it is the first one", ns.BankAlt:Name() == "Banky Vault", ns.BankAlt:Name())

-- 3.
ns.BankAlt:SetName(nil)
suite.check("nobody here is nobody", ns.BankAlt:Name() == nil)
ns = Play("Player-11-ALLY", "Alliance", Keep(ns))
suite.check("and the other side keeps its own", ns.BankAlt:Name() == "Ally Vault")

-- Another realm.
ns = Play("Player-22-FAR", "Horde", Keep(ns))
suite.check("another realm has none yet", ns.BankAlt:Name() == nil)
ns.BankAlt:SetName("Otto Farside")
ns = Play("Player-11-ALLY", "Alliance", Keep(ns))
suite.check("a pick there leaves this one", ns.BankAlt:Name() == "Ally Vault")

-- A name typed for another account's character is no character of yours, so
-- the old one counts everywhere, as before.
ns = Play("Player-22-FAR", "Horde", { bankAlt = "Otto Farside" })
suite.check("a typed name still counts everywhere", ns.BankAlt:Name() == "Otto Farside")
suite.check("a pick made before keeps Quick Setup away", ns.QuickSetup:AnySet())
ns = Play("Player-22-FAR", "Horde", { bankAltHere = { ["11:Horde"] = "Banky Vault" } })
suite.check("and so does one made on another realm", ns.QuickSetup:AnySet())

-- 5.
ns = Play(nil, "Horde", { bankAlt = "Banky Vault" })
ns.BankAlt:SetName("Ally Vault")
suite.check("not sure who's playing: nothing kept", ns.db.bankAltHere == nil and ns.db.bankAlt == "Banky Vault")
suite.check("and it says so", said ~= nil and said:find("can't tell", 1, true) ~= nil, said)

-- 6. After a reload in a dungeon the GUID can't be read. The character's own
--    save knows its realm and side, so its bank alt still counts there.
ns = Play("Player-11-HORDE", "Horde", { bankAlt = "Banky Vault" })
ns.BankAlt:SetName("Otto Farside")
suite.check("the place is kept with the character at login", ns.charDB.bankAltPlace == "11:Horde",
    tostring(ns.charDB.bankAltPlace))
ns = Play(nil, "Horde", Keep(ns), { bankAltPlace = ns.charDB.bankAltPlace })
suite.check("in a dungeon it is still the one picked", ns.BankAlt:Name() == "Otto Farside", ns.BankAlt:Name())
ns = Play("Player-11-ALLY", "Alliance", Keep(ns), { bankAltPlace = "11:Horde" })
suite.check("a GUID that can be read wins", ns.BankAlt:Name() == nil, ns.BankAlt:Name())

-- 7. The chat command says only what happened.
ns = Play(nil, "Horde", {})
local lines = {}
ns.Print = function(text) lines[#lines + 1] = tostring(text) end
local name, why = ns.BankAlt:TypeName("Otto Farside")
suite.check("nothing kept, nothing to name", name == nil and why == nil and #lines == 1, table.concat(lines, " / "))
suite.check("off says it could not", ns.BankAlt:SetName(nil) == false)

suite.done()
