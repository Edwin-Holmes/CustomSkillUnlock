@addMethod(W3PlayerAbilityManager) private function GetSlotUnlocks(out unlockLevel: array<int>) {
	var i: int;
	var slotName: name;

	//Populate array
    unlockLevel.Clear();

    unlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Slot1Lvl', 0));
	unlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Slot2Lvl', 2));
	unlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Slot3Lvl', 4));
	unlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Slot4Lvl', 6));
	unlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Slot5Lvl', 8));
	unlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Slot6Lvl', 10));
	unlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Slot7Lvl', 12));
	unlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Slot8Lvl', 15));
	unlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Slot9Lvl', 18));
	unlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Slot10Lvl', 22));
	unlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Slot11Lvl', 26));
	unlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Slot12Lvl', 30));

	//Ensure logical progression
	for (i = 1; i < unlockLevel.Size(); i += 1) {
	    if (unlockLevel[i] < unlockLevel[i-1]) {
	        unlockLevel[i] = unlockLevel[i-1];

			switch(i) {
            case 1:  slotName = 'Slot2Lvl';  break;
            case 2:  slotName = 'Slot3Lvl';  break;
            case 3:  slotName = 'Slot4Lvl';  break;
            case 4:  slotName = 'Slot5Lvl';  break;
            case 5:  slotName = 'Slot6Lvl';  break;
            case 6:  slotName = 'Slot7Lvl';  break;
            case 7:  slotName = 'Slot8Lvl';  break;
            case 8:  slotName = 'Slot9Lvl';  break;
            case 9:  slotName = 'Slot10Lvl'; break;
            case 10: slotName = 'Slot11Lvl'; break;
            case 11: slotName = 'Slot12Lvl'; break;
        	}

            CSUMenuSet('SlotUnlock', slotName, IntToString(unlockLevel[i]));
	    }
	}
}

@addMethod(W3PlayerAbilityManager) private function GetMutagenUnlocks(out mutagenUnlockLevel: array<int>) {
	var i: int;
	var mutagenName: name;
	
	//Populate array
	mutagenUnlockLevel.Clear();

    mutagenUnlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Mutagen1Lvl', 2)); 
    mutagenUnlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Mutagen2Lvl', 9)); 
    mutagenUnlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Mutagen3Lvl', 16)); 
    mutagenUnlockLevel.PushBack(CSUMenuInt('SlotUnlock', 'Mutagen4Lvl', 28)); 

	//Ensure logical progression
	for (i = 1; i < mutagenUnlockLevel.Size(); i += 1) {
	    if (mutagenUnlockLevel[i] < mutagenUnlockLevel[i-1]) {
	        mutagenUnlockLevel[i] = mutagenUnlockLevel[i-1];

			switch(i) {
                case 1: mutagenName = 'Mutagen2Lvl'; break;
                case 2: mutagenName = 'Mutagen3Lvl'; break;
                case 3: mutagenName = 'Mutagen4Lvl'; break;
            }

            CSUMenuSet('SlotUnlock', mutagenName, IntToString(mutagenUnlockLevel[i]));
	    }
	}
}

@addMethod(W3PlayerAbilityManager) public function UpdateSlotUnlocks() {
	var unlockLevel: array<int>;
	var mutagenUnlockLevel: array<int>;
	var i: int;

	this.GetSlotUnlocks(unlockLevel);									//Get user unlock levels	
	for (i = 0; i < skillSlots.Size(); i += 1) {
		if (i < unlockLevel.Size()) {
			skillSlots[i].unlockedOnLevel = unlockLevel[i];				//Replace vanilla unlock
		}
	}

	this.GetMutagenUnlocks(mutagenUnlockLevel); 						//Get user unlock levels
	for (i = 0; i < mutagenSlots.Size(); i += 1) {
		if (i < mutagenUnlockLevel.Size()) {
			mutagenSlots[i].unlockedAtLevel = mutagenUnlockLevel[i];	//Replace vanilla unlock
		}
	}
}

@addMethod(W3PlayerAbilityManager) private function GetCustomMutationsForUnlock(stage: int): int {
    var costSlot1: int = CSUMenuInt('SlotUnlock', 'MutationCostSlot1', 2);
    var costSlot2: int = CSUMenuInt('SlotUnlock', 'MutationCostSlot2', 4);
    var costSlot3: int = CSUMenuInt('SlotUnlock', 'MutationCostSlot3', 8);
    var costSlot4: int = CSUMenuInt('SlotUnlock', 'MutationCostSlot4', 12);

    //Ensure logical progression
    if (costSlot2 < costSlot1) {
        costSlot2 = costSlot1;
        CSUMenuSet('SlotUnlock', 'MutationCostSlot2', IntToString(costSlot2));
    }
    if (costSlot3 < costSlot2) {
        costSlot3 = costSlot2;
        CSUMenuSet('SlotUnlock', 'MutationCostSlot3', IntToString(costSlot3));
    }
    if (costSlot4 < costSlot3) {
        costSlot4 = costSlot3;
        CSUMenuSet('SlotUnlock', 'MutationCostSlot4', IntToString(costSlot4));
    }

    //Mirror vanilla logic using modified values
    switch(stage) {
        case 1:  return costSlot1;
        case 2:  return costSlot2;
        case 3:  return costSlot3;
        case 4:  return costSlot4;
        default:
            LogChannel('MutationUnlockCost', "Invalid stage value: " + stage);
            return costSlot1;
    }
}

@wrapMethod(CR4IngameMenu) function OnClosingMenu() {
	var am: W3PlayerAbilityManager;
	var retVal: bool;

	retVal = wrappedMethod();											//Store vanilla bool return value
	this.CSUCheckMenuResetToggle();										//Check reset progression toggle
	
	am = (W3PlayerAbilityManager)GetWitcherPlayer().abilityManager;
	if (am) {
		am.UpdateSlotUnlocks();											//Update slot unlock levels
	}

	return retVal;
}

@wrapMethod(W3PlayerAbilityManager) function InitSkillSlots( isFromLoad : bool ) {
    wrappedMethod(isFromLoad);
    this.UpdateSlotUnlocks();
}

@wrapMethod(W3PlayerAbilityManager) function LoadMutagenSlotsDataFromXML() {
    wrappedMethod();
    this.UpdateSlotUnlocks();
}

@wrapMethod(W3PlayerAbilityManager) function GetMutationsRequiredForMasterStage( stage : int ): int {
    var customMutationsReq: int = this.GetCustomMutationsForUnlock(stage);

    if (customMutationsReq >= 0) {
		return customMutationsReq;
	}

    return wrappedMethod(stage);
}

@wrapMethod(W3PlayerAbilityManager) function GetMutationColors( mutationType : EPlayerMutationType ): array< ESkillColor > {
    var colors : array< ESkillColor >;
    if (!CSUGetMutationsColourLocked()) {	//Menu allows all colours
        colors.PushBack(SC_Blue);
        colors.PushBack(SC_Red);
        colors.PushBack(SC_Green);
        colors.PushBack(SC_Yellow); 		//Add General skills
        return colors;						//Unlocked
    }

    colors = wrappedMethod(mutationType);	//Locked to mutation colour
    if (CSUGetAllowYellowInMutationSlots() && !colors.Contains(SC_Yellow)) {
        colors.PushBack(SC_Yellow);
    }
    return colors;
}

@addMethod(CR4CharacterDupeMenu) private function CSUGetMutationColorBorderId(equippedMutationId : EPlayerMutationType, includePosition : bool, slotId : int) : string {
	var colorsList		: array< ESkillColor >;
	var colorBorderId	: string;

	colorBorderId = "";
	if (equippedMutationId == EPMT_None) {
		return colorBorderId;
	}

	colorsList = ((W3PlayerAbilityManager)thePlayer.abilityManager).GetMutationColors( equippedMutationId );	//Use my colour list

	if( colorsList.Contains(SC_Red) ) {
		colorBorderId += "Red";
	}
	if( colorsList.Contains(SC_Green) ) {
		colorBorderId += "Green";
	}
	if( colorsList.Contains(SC_Blue) ) {
		colorBorderId += "Blue";
	}
	if( colorsList.Contains(SC_Yellow) ) {	//Required for Flash to allow Yellow skills in BSS (but kills border colour) 
		colorBorderId += "Yellow";
	}

	if (includePosition) {
		if( BSS_SkillSlot3 <= slotId ) {
			colorBorderId += "_Top";
		} else {
			colorBorderId += "_Bottom";
		}
	}

	return colorBorderId;
}

//Effectively replaceMethod because of the flash array :(
@wrapMethod(CR4CharacterDupeMenu) function UpdateAppliedSkills(): void {
	var i, slotsCount 		: int;
	var curSlot      		: SSkillSlot;
	var skillSlots   		: array<SSkillSlot>;
	var equipedSkill 		: SSkill;
	var gfxSlots     		: CScriptedFlashObject;
	var gfxSlotsList 		: CScriptedFlashArray;
	var equippedMutationId 	: EPlayerMutationType;
	var colorBorderId      	: string;
	
	wrappedMethod();
	
	if ( CSUGetMutationsColourLocked() && !CSUGetAllowYellowInMutationSlots() ) {
		return;
	}

	skillSlots = thePlayer.GetSkillSlots();
	slotsCount = skillSlots.Size();
	gfxSlotsList = m_flashValueStorage.CreateTempFlashArray();
	equippedMutationId = GetWitcherPlayer().GetEquippedMutationType();
	
	for( i=0; i < slotsCount; i+=1 ) 
	{
		curSlot = skillSlots[i];
		equipedSkill = thePlayer.GetPlayerSkill( curSlot.socketedSkill );
		
		gfxSlots = m_flashValueStorage.CreateTempFlashObject();
		GetSkillGFxObject( equipedSkill, false, gfxSlots );
		
		gfxSlots.SetMemberFlashInt( 'tabId', GetTabForSkill( curSlot.socketedSkill ) );
		gfxSlots.SetMemberFlashInt( 'slotId', curSlot.id );
		gfxSlots.SetMemberFlashInt( 'unlockedOnLevel', curSlot.unlockedOnLevel );
		gfxSlots.SetMemberFlashInt( 'groupID', curSlot.groupID );
		gfxSlots.SetMemberFlashBool( 'unlocked', curSlot.unlocked );
		
		colorBorderId = "";
		if( curSlot.id >= BSS_SkillSlot1 ) 
		{
			gfxSlots.SetMemberFlashBool( 'isMutationSkill', true );
			gfxSlots.SetMemberFlashInt( 'unlockedOnLevel', ( curSlot.id - BSS_SkillSlot1 + 1 ) );
			
			colorBorderId = CSUGetMutationColorBorderId( equippedMutationId, true, curSlot.id );
			
			gfxSlots.SetMemberFlashString( 'colorBorder', colorBorderId );
		}
		else 
		{
			gfxSlots.SetMemberFlashInt( 'unlockedOnLevel', curSlot.unlockedOnLevel );
		}
	
		gfxSlotsList.PushBackFlashObject( gfxSlots );
	}
	
	m_flashValueStorage.SetFlashArray( "character.skills.slots", gfxSlotsList );
}

@wrapMethod(CR4CharacterDupeMenu) function SendEquippedSkillInfo(curSlot : SSkillSlot): void {
	var gfxSlot       		: CScriptedFlashObject;
	var equipedSkill  		: SSkill;
	var colorBorderId 		: string;
	var equippedMutationId 	: EPlayerMutationType;

	wrappedMethod(curSlot);

	if ( CSUGetMutationsColourLocked() && !CSUGetAllowYellowInMutationSlots() ) {
		return;
	}

	equippedMutationId = GetWitcherPlayer().GetEquippedMutationType();
	equipedSkill = thePlayer.GetPlayerSkill(curSlot.socketedSkill);

	gfxSlot = m_flashValueStorage.CreateTempFlashObject();
	GetSkillGFxObject(equipedSkill, false, gfxSlot);

	gfxSlot.SetMemberFlashInt('tabId', GetTabForSkill(curSlot.socketedSkill));
	gfxSlot.SetMemberFlashInt('slotId', curSlot.id);
	gfxSlot.SetMemberFlashInt('unlockedOnLevel', curSlot.unlockedOnLevel);
	gfxSlot.SetMemberFlashInt('groupID', curSlot.groupID);
	gfxSlot.SetMemberFlashBool('unlocked', curSlot.unlocked);

	colorBorderId = "";
	if( equippedMutationId != EPMT_None && curSlot.id >= BSS_SkillSlot1 )
	{
		colorBorderId = CSUGetMutationColorBorderId( equippedMutationId, false, curSlot.id );
		gfxSlot.SetMemberFlashString( 'colorBorder', colorBorderId );
	}

	m_flashValueStorage.SetFlashObject( "character.skills.slot.update", gfxSlot);
}

//Clear purchases and activations; refresh character panel
@addMethod(W3PlayerWitcher) public final function CSUPlayerReset() {
	//Vanilla cleardevelop without the inventory logic + collect & restore xp / mutagens / skill points
	var i: int;															//Vanilla
	var abs: array<name>;
	var playerXP: int = levelManager.GetPointsTotal(EExperiencePoint);	//XP (level)
	var pointsBefore: int = levelManager.GetPointsTotal(ESkillPoint);	//Skill points
	var pointsAfter: int;
	var am: W3PlayerAbilityManager;										//Greater mutagens	
    var tempMutations: array<SMutation>;
    var spentRed, spentBlue, spentGreen: int;
    var inv: CInventoryComponent = this.GetInventory();

	am = (W3PlayerAbilityManager)abilityManager;						//Store spent greater mutagens	
    if (am) {
 	    tempMutations = am.CSUGetMutations();
        for (i = 0; i < tempMutations.Size(); i += 1) {
            spentRed   += tempMutations[i].progress.redUsed;
            spentBlue  += tempMutations[i].progress.blueUsed;
            spentGreen += tempMutations[i].progress.greenUsed;
        }
    }

	delete abilityManager;
	delete levelManager;
	delete effectManager;
	
	
	GetCharacterStats().GetAbilities(abs, false);
	for(i=0; i<abs.Size(); i+=1)
		RemoveAbility(abs[i]);
		
	
	abs.Clear();
	GetCharacterStatsParam(abs);		
	for(i=0; i<abs.Size(); i+=1)
		AddAbility(abs[i]);
				
	
	levelManager = new W3LevelManager in this;			
	levelManager.Initialize();
	levelManager.PostInit(this, false, true);		
					
	
	AddAbility('GeraltSkills_Testing');
	SetAbilityManager();		
	abilityManager.Init(this, GetCharacterStats(), false, theGame.GetDifficultyMode());
	
	SetEffectManager();
	
	abilityManager.PostInit();

	this.AddPoints(EExperiencePoint, playerXP, false);		//Restore player level

	if (spentRed > 0)   inv.AddAnItem('Greater mutagen red', spentRed, true, true);			//Restore spent greater mutagens
	if (spentBlue > 0)  inv.AddAnItem('Greater mutagen blue', spentBlue, true, true);
	if (spentGreen > 0) inv.AddAnItem('Greater mutagen green', spentGreen, true, true);	

	tempMutations.Clear();

	pointsAfter = levelManager.GetPointsTotal(ESkillPoint);
    
    if (pointsBefore > pointsAfter) {						//Restore any skill points that didn't come from level-ups
        this.AddPoints(ESkillPoint, pointsBefore - pointsAfter, false);
    }	
}
