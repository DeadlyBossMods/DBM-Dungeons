local mod = DBM:NewMod(2914, "DBM-Party-Midnight", 10, 1329)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetEncounterID(3554)
mod:SetZone(3062)

mod:RegisterCombat("combat")
