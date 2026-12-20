local mod	= DBM:NewMod("TheEmptyEcho", "DBM-Delves-Midnight", 2)

mod.statTypes = "normal"
mod.soloChallenge = true

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()
mod:SetEncounterID(3655)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone()

mod:RegisterCombat("combat")
