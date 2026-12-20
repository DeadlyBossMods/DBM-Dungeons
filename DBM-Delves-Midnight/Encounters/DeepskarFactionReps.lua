local mod	= DBM:NewMod("DeepskarFactionReps", "DBM-Delves-Midnight", 2)

mod.statTypes = "normal"
mod.soloChallenge = true

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:EnableGenericTrash()
mod:SetEncounterID(3665, 3666, 3667, 3668)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone()

mod:RegisterCombat("combat")
