local mod	= DBM:NewMod("MaisaraCavernsTrash", "DBM-Party-Midnight", 7)

mod:SetRevision("@file-date-integer@")
mod:SetZone(2874)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

if DBM:IsRestricted() then
	--mod:AddAuraSoundOption(269936, true, 269936, 1, 1, "fixateyou", 19, 0)
else

end
