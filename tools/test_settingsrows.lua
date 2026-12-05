-- Settings rows that share one row (2026-11-16): the bag helpers and the
-- places Butler opens at. Since the one Settings window (2026-12-04) they
-- are chips on Butler's pages, and each keeps the saved key it always had.

local env = dofile(lfs_cwd .. "/tools/testenv.lua")
local suite = env.NewSuite("settingsrows")

local ns = env.Load()
ns.HandleSlash("settings")

local function Tick(chip) chip:GetScript("OnClick")(chip) end
local function Chip(page, text) return env.SettingsFind(ns, "butler", page, text) end

-- Each chip writes the key it always did.
local free, trash, swap = Chip("panels", "Free Space"), Chip("panels", "Trash Can"), Chip("panels", "Swap When Full")
suite.check("the bag helpers are chips on Butler's page", free and trash and swap)
suite.check("the helpers start as saved", free:GetChecked() and trash:GetChecked() and not swap:GetChecked())
Tick(trash)
suite.check("Trash Can off saves trashCan off", ns.db.trashCan == false and ns.db.freeSpace ~= false)
Tick(swap)
suite.check("Swap When Full on saves swapWhenFull on", ns.db.swapWhenFull == true)

-- What's New's two choices are one After Updates pick on All Addons
-- (2026-11-16), each still its own saved key.
local after = env.SettingsControl(ns, "all", "whatsnew", "After Updates:")
suite.check("After Updates is a pick", after and after.choose ~= nil)
ns.WhatsNew:SetOn(false)
ns.OneSettings:Refresh()
suite.check("the pop-up off reads Off", after:GetValue() == "off")

-- Open Butler At: one row, three chips, the keys they always wrote.
local vendor, mailbox, bank = Chip("errands", "Vendors"), Chip("errands", "Mailboxes"), Chip("errands", "The Bank")
suite.check("the three places start as saved", vendor:GetChecked() and mailbox:GetChecked() and bank:GetChecked())
Tick(bank)
suite.check("The Bank off saves openAtBank off", ns.db.openAtBank == false
    and ns.db.openAtVendor ~= false and ns.db.openAtMailbox ~= false)

-- The Keep page holds the lists and keep groups; Errands the rest.
local function Has(page, label)
    local byLabel = env.SettingsRows(ns, "butler", page)
    return byLabel[label] ~= nil
end
suite.check("Keep has its own page", Has("keep", "Learn From My Picks:")
    and Has("keep", "Mail Upgrades to Alts:") and Has("keep", "Count the Bank:"))
suite.check("Errands keeps the vendor and mail rows", Has("errands", "Open Butler At:")
    and Has("errands", "Buy More:") and Has("errands", "Sell Below:") and not Has("errands", "Count the Bank:"))

suite.done()
