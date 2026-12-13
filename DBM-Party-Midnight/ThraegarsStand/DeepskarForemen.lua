local mod = DBM:NewMod(2913, "DBM-Party-Midnight", 10, 1329)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetEncounterID(3553)
mod:SetZone(3062)

mod:RegisterCombat("combat")
