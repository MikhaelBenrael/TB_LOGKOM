% PROGRAM PLAN

% Static facts

pokemon (Species)
pokemonType (Species, Type)
pokemonBaseStats (Species, HP, Atk, Def)

pokemonSkills (Species, Move, LvlLearned)
pokemonEvolution (Species 1, Species2) // P1 evolves to P2
pokemonRarity(Species, Rarity)

skill (M)
skillType (M, Type)
skillStrength (M, Strength)
rarityExpNeeded(Rarity, ExpGained)
rarityExpGiven(Rarity, ExpGiven)

rarityCatchRate(Rarity, CatchRate)
typeEffectiveness(Type1, Type2, Modifier)  // Type 1 weak to Type2
mapSize (Length, Width)
item (I)


% Fact determined by setup 

grassInfo(X,Y, Species, Rarity, Level)
commonStaticEncounter(X,Y, Species, Level)


% Dynamic Facts :

playerCoord(X,Y)
playerInventory(Slot)
playerParty(Pokemon, Species)
pokemonCurrentHP(Pokemon, CurrentHP)
pokemonCurrentLevel(Pokemon, Level, Exp)
pokemonCurrentStats(Pokemon, MaxHP, Atk, Def)
pokemonCurrentSkills(Pokemon, Skill1, Skill2)
pokemonCurrentStatus(Pokemon, Status)
currentPokemonOut(Pokemon)
currentOpponent(Pokemon)
currentTurn(Turn)

% Rule :

startGame() :-.
move(direction) :-.
showMap():-.
showBag():-.
battle():-.
catch():-.
run():-.
attack():-.
defend():-.
skill(SkillSlot):-.


skillEffect(Skill):-.
statusEffects(Status):-.
damage(Pokemon1, Pokemon2, Action, DamageAmount):-.
checkEvolution(Pokemon):-.
levelUp(Pokemon):-.
playerInGrass(Player):-.
initiateEncounter():-.
initiateBoss():-.



