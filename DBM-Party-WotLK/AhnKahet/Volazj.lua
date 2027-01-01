local mod	= DBM:NewMod(584, "DBM-Party-WotLK", 1, 271)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(29311)
mod:SetEncounterID(1968)

mod:RegisterCombat("combat")

mod:RegisterEvents(
	"SPELL_CAST_START 60848"
)

if mod:IsClassic() then
	mod:RegisterEventsInCombat(
		"UNIT_SPELLCAST_START"
	)
else
	mod.statTypes = "normal,heroic,timewalker"
	mod:RegisterEventsInCombat(
		"UNIT_SPELLCAST_START boss1"
	)
end

--Regular Warnings
local warnShadowCrash			= mod:Warning({type = "target", spellId = 62660, color = 3, legacyOption = "announce62660target"})
local warningInsanity			= mod:Warning({type = "cast", spellId = 57496, color = 2, legacyOption = "announce57496cast"})--Not currently working, no CLEU for it

--Special Warnings
local warnShadowCrashDodge		= mod:Warning({type = "dodge", spellId = 62660, color = 1, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn62660dodge"})
local yellShadowCrash			= mod:NewYell(62660)

local timerInsanity				= mod:NewCastTimer(5, 57496, nil, nil, nil, 6)
local timerAchieve				= mod:NewAchievementTimer(120, 1862)

function mod:OnCombatStart(delay)
	if not self:IsDifficulty("normal5") then
		timerAchieve:Start(-delay)
	end
end

function mod:ShadowCrashTarget(targetname, uId)
	if not targetname then
		if DBM.Options.DebugMode then
			warnShadowCrash:Show(DBM_COMMON_L.UNKNOWN)
		end
		return
	end
	if self:AntiSpam(2, targetname) then--In case more than 1 pulled and target same person, avoid double/tripple warn
		if targetname == UnitName("player") then
			warnShadowCrashDodge:Show()
			warnShadowCrashDodge:Play("watchstep")
			yellShadowCrash:Yell()
		else
			warnShadowCrash:Show(targetname)
		end
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 60848 then
		self:BossTargetScanner(args.sourceGUID, "ShadowCrashTarget", 0.1, 12, nil, nil, nil, nil, true)
	end
end

function mod:UNIT_SPELLCAST_START(uId, _, spellId)
   if spellId == 57496 then -- Insanity
		if self:IsClassic() then
			self:SendSync("Insanity")
		else
			warningInsanity:Show()
			timerInsanity:Start()
		end
   end
end

function mod:OnSync(event)
	if not self:IsInCombat() then return end
	if event == "Insanity" then
		warningInsanity:Show()
		timerInsanity:Start()
	end
end
