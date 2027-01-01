if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("AVHTrash", "DBM-Party-Legion", 9)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 204966 204963 205090",
	"SPELL_AURA_APPLIED 204962 205088 204608",
	"SPELL_DAMAGE 204762",
	"SPELL_MISSED 204762",
	"UNIT_DIED"
--	"CHAT_MSG_MONSTER_YELL"
)

--TODO, change fel slam to dodge if tank can actually dodge it.
--Regular Warnings
local warnSummonBeasts				= mod:Warning({type = "spell", spellId = 204966, color = 1, legacyOption = "announce204966spell"})
local warnShadowBomb				= mod:Warning({type = "target", spellId = 204962, color = 2, legacyOption = "announce204962target"})
--local warningPortalNow				= mod:Warning({type = "text", text = "WarningPortalNow", color = 1, icon = 57687})
local warningPortalSoon				= mod:Warning({type = "text", text = "WarningPortalSoon", color = 0, icon = 57687})
--local warningBossNow				= mod:Warning({type = "text", text = "WarningBossNow", color = 3, icon = 33341})

--Special Warnings
local warnShadowBombMoveAway			= mod:Warning({type = "moveaway", spellId = 204962, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn204962moveaway"})--Malgath bomb debuff.
local warnShadowBoltVolley		= mod:Warning({type = "interrupt", spellId = 204963, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn204963interrupt"})--Malgath interruptable aoe
local warnHellfire				= mod:Warning({type = "interrupt", spellId = 205088, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn205088interrupt"})--Infernal AOE
local warnFelSlam				= mod:Warning({type = "spell", spellId = 205090, color = 2, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn205090spell"})--Infernal frontal fel line/shockwave thingy
local warnFelEnergy				= mod:Warning({type = "move", spellId = 204762, color = 2, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn204762move"})--Felguard Axe damage
local warnFelPrison				= mod:Warning({type = "switch", spellId = 204608, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "helpme", legacyOption = "SpecWarn204608switch"})
local yellFelPrison					= mod:NewYell(204608)

local timerPortal					= mod:NewTimer(122, "TimerPortal", 57687, nil, nil, 6)
--local timerShieldDestruction		= mod:NewNextTimer(12.5, 202312, nil, nil, nil, 1)--Time between boss yell and shield coming down.

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 204966 and self:AntiSpam(2, 1) then
		warnSummonBeasts:Show()
	elseif spellId == 204963 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnShadowBoltVolley:Show(args.sourceName)
		warnShadowBoltVolley:Play("kickcast")
	elseif spellId == 205090 then
		warnFelSlam:Show()
		warnFelSlam:Play("shockwave")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 204962 then
		if args:IsPlayer() then
			warnShadowBombMoveAway:Show()
			warnShadowBombMoveAway:Play("runout")
		else
			warnShadowBomb:CombinedShow(0.3, args.destName)
		end
	elseif spellId == 205088 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnHellfire:Show(args.sourceName)
		warnHellfire:Play("kickcast")
	elseif spellId == 204608 then
		if args:IsPlayer() then
			yellFelPrison:Yell()
		else
			warnFelPrison:Show()
			warnFelPrison:Play("helpme")
		end
	end
end

--I don't like using spell damage events in trash mods if I can help it, but this attack particularly bad, has no debuff, and cast doesn't appear in combat log
function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if not self.Options.Enabled then return end
	if spellId == 204762 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) then
		warnFelEnergy:Show()
		warnFelEnergy:Play("runaway")
	end
end
mod.SPELL_MISSED = mod.SPELL_DAMAGE

function mod:UNIT_DIED(args)
	local z = self:GetCIDFromGUID(args.destGUID)
	if z == 102246 or z == 101995 or z == 101976 or z == 101950 or z == 102431 or z == 101951 then  -- bosses (at least one is missing, Saelorn)
		timerPortal:Start(30)--30-35
		warningPortalSoon:Schedule(25)
--	elseif z == 102336 or z == 102302 or z == 102335 then--Portal Keeper/Portal Guardian
--		timerPortal:Start(12)--8-12, nearly always 12
--		warningPortalSoon:Schedule(7)
	end
end

--[[
function mod:CHAT_MSG_MONSTER_YELL(msg, mob)
	--Boss only yells when he's spawning a boss (including himself), otherwise he's quiet
	if mob == L.Malgath then--Fact this has to be localized because blizzard didn't put him anywhere in journal, is stupid
		warningBossNow:Show()
		timerShieldDestruction:Start()
	end
end
--]]
