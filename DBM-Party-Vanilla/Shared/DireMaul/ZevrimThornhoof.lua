local mod	= DBM:NewMod(402, "DBM-Party-Vanilla", DBM:IsPostCata() and 3 or 6, 230)
local L		= mod:GetLocalizedStrings()
mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(11490)
mod:SetEncounterID(343)
mod:SetModelID(11335)
mod:SetMinSyncRevision(20190917000000)--2019, 9, 17
mod:SetZone(429)
mod:RegisterCombat("combat")
mod:DisableFriendlyDetection()
if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 22651"
	)
	local warnSacrifice				= mod:Warning({type = "target", spellId = 22651, color = 3, noFilter = true, legacyOption = "announce22651target"})
	local yellSacrifice				= mod:NewYell(22651)
	function mod:SacTarget(targetname, uId)
		if not targetname then return end
		warnSacrifice:Show(targetname)
		if targetname == UnitName("player") then
			yellSacrifice:Yell()
		end
	end
	function mod:SPELL_CAST_START(args)
		if args:IsSpell(22651) then
			self:BossTargetScanner(args.sourceGUID, "SacTarget", 0.1, 8)
		end
	end
end
