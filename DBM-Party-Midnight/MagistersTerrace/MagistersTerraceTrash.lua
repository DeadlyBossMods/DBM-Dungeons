local mod	= DBM:NewMod("MagistersTerraceTrash", "DBM-Party-Midnight", 3)

mod:SetRevision("@file-date-integer@")
mod:SetZone(2811)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

if DBM:IsRestricted() then
	--mod:AddAuraSoundOption(269936, true, 269936, 1, 1, "fixateyou", 19, 0)
else

end
