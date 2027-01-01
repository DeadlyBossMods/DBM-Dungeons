local mod	= DBM:NewMod(335, "DBM-Party-MoP", 1, 313)
local L		= mod:GetLocalizedStrings()

if DBM:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(56439)
mod:SetEncounterID(1439)
mod:SetHotfixNoticeRev(20230103000000)
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 106113",--106736
	"SPELL_AURA_APPLIED 117665 106113 110099",
	"SPELL_AURA_REMOVED 117665 106113"
)

--[[
(ability.id = 106736 or ability.id = 106113) and type = "cast"
 or ability.id = 117665 and (type = "begincast" or type = "removebuff")
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--NOTE, 106736 no longer in combat log
--TODO, verify bounds of reality on more logs, including non mythic+
--local warnWitherWill					= mod:Warning({type = "spell", spellId = 106736, color = 2, optionDefault = false, optionVersion = 2, legacyOption = "announce106736spell2"})
--Regular Warnings
local warnBoundsOfReality				= mod:Warning({type = "spell", spellId = 117665, color = 2, legacyOption = "announce117665spell"})
local warnTouchofNothingness			= mod:Warning({type = "target", spellId = 106113, color = 2, legacyOption = "announce106113target"})

--Special Warnings
local warnTouchOfNothingness		= mod:Warning({type = "moveaway", spellId = 106113, color = 2, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn106113moveaway"})
local yellTouchOfNothingness			= mod:NewYell(106113)
local warnTouchOfNothingnessDispel	= mod:Warning({type = "dispel", spellId = 106113, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn106113dispel"})
local warnShadowsOfDoubt			= mod:Warning({type = "gtfo", spellId = 110099, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn110099gtfo"})--Actually used by his trash, but in a speed run, you tend to pull it all together

local timerTouchofNothingnessCD			= mod:NewCDTimer(20.2, 106113, nil, nil, 3, 3, nil, DBM_COMMON_L.MAGIC_ICON)--15.5~20 second variations.
local timerTouchofNothingness			= mod:NewTargetTimer(30, 106113, nil, false, 2, 5, nil, DBM_COMMON_L.MAGIC_ICON)
local timerBoundsOfRealityCD			= mod:NewCDTimer(58.2, 117665, nil, nil, nil, 6)
local timerBoundsOfReality				= mod:NewBuffFadesTimer(30, 117665, nil, nil, nil, 6)

function mod:OnCombatStart(delay)
	timerTouchofNothingnessCD:Start(10.9-delay)
	timerBoundsOfRealityCD:Start(20.3-delay)
end


function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 106113 then
		timerTouchofNothingnessCD:Start()
--	elseif args.spellId == 106736 then
--		warnWitherWill:Show()
	end
end


function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 117665 then
		warnBoundsOfReality:Show()
		timerTouchofNothingnessCD:Cancel()
		timerBoundsOfReality:Start()
		timerBoundsOfRealityCD:Start(self:IsMythicPlus() and 68.2 or 58.2)--TODO, confirm if non mythic plus still 58
	elseif args.spellId == 106113 then
--		if self:AntiSpam() then
--			timerTouchofNothingnessCD:Start()
--		end
		if args:IsPlayer() then
			warnTouchOfNothingness:Show()
			warnTouchOfNothingness:Play("scatter")
			yellTouchOfNothingness:Yell()
		elseif self:CheckDispelFilter("magic") then
			warnTouchOfNothingnessDispel:CombinedShow(1, args.destName)
			warnTouchOfNothingnessDispel:ScheduleVoice(1, "helpdispel")
		end
		warnTouchofNothingness:CombinedShow(0.8, args.destName)
		timerTouchofNothingness:Start(args.destName)
	elseif args.spellId == 110099 and args:IsPlayer() then
		warnShadowsOfDoubt:Show(args.spellName)
		warnShadowsOfDoubt:Play("watchfeet")
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 117665 then
		timerBoundsOfReality:Cancel()
	elseif args.spellId == 106113 then
		timerTouchofNothingness:Cancel(args.destName)
	end
end
