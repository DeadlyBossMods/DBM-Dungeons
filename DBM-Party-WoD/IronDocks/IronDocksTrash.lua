local mod	= DBM:NewMod("IronDocksTrash", "DBM-Party-WoD", 4)

mod:SetRevision("@file-date-integer@")
mod:SetZone(1195)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

if DBM:IsRestricted() then
	--mod:AddAuraSoundOption(269936, true, 269936, 1, 1, "fixateyou", 19, 0)
else

end
