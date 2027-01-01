local mod	= DBM:NewMod(537, "DBM-Party-BC", 8, 250)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(18344)
mod:SetEncounterID(1899)
mod:SetZone(557)

if not mod:IsRetail() then
	mod:SetModelID(19780)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"UNIT_SPELLCAST_SUCCEEDED"
)

local warnAdds	= mod:Warning({type = "adds", spellId = 32371, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn32371adds"})

function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
	if spellId == 32371 then
		self:SendSync("Adds")
	end
end

function mod:OnSync(msg)
	if not self:IsInCombat() then return end
	if msg == "Adds" and self:AntiSpam(5, 1) then
		warnAdds:Show()
		warnAdds:Play("killmob")
	end
end
