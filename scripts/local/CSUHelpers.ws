//Shorthand to set/get values from menu
function CSUMenuInt(group: name, key: name, optional defaultValue: int): int {
    return StringToInt(theGame.GetInGameConfigWrapper().GetVarValue(group, key), defaultValue);
}

function CSUMenuFloat(group: name, key: name, optional defaultValue: float): float {
    return StringToFloat(theGame.GetInGameConfigWrapper().GetVarValue(group, key), defaultValue);
}

function CSUMenuBool(group: name, key: name): bool {
	return theGame.GetInGameConfigWrapper().GetVarValue(group, key);
}

function CSUMenuSet(groupName : name, varName : name, varValue : string) {
    theGame.GetInGameConfigWrapper().SetVarValue(groupName, varName, varValue);
}

//For character reset
@addMethod(W3PlayerAbilityManager) public function CSUGetMutations(): array<SMutation> { 
    return mutations; 
}

//Menu toggle checks
function CSUGetMutationsColourLocked(): bool {
    return CSUMenuBool('SlotUnlock', 'MutationsColourLocked');
}

function CSUGetAllowYellowInMutationSlots(): bool {
    return CSUMenuBool('SlotUnlock', 'AllowYellowInMutationSlots');
}

@addMethod(CR4IngameMenu) private function CSUCheckMenuResetToggle() {
    var resetEnabled: bool = CSUMenuBool('CSUReset', 'ResetProgression');
    var wp: W3PlayerWitcher = GetWitcherPlayer();

    if (resetEnabled) { 										//Check menu toggle
        wp.CSUPlayerReset();
        CSUMenuSet('CSUReset', 'ResetProgression', false); 		//Revert menu toggle to false 
    }
}
