% === FAKTA STATIS === 

% Daftar Spesies Pokemon
pokemon(charmander).
pokemon(squirtle).
pokemon(pidgey).
pokemon(charmeleon).
pokemon(wartortle).
pokemon(pikachu).
pokemon(geodude).
pokemon(snorlax).
pokemon(articuno).
pokemon(mewtwo).

% Daftar Tipe Pokemon
pokemonType(charmander, fire).
pokemonType(squirtle, water).
pokemonType(pidgey, flying).
pokemonType(charmeleon, fire).
pokemonType(wartortle, water).
pokemonType(pikachu, electric).
pokemonType(geodude, rock).
pokemonType(snorlax, normal).
pokemonType(articuno, ice).
pokemonType(mewtwo, psychic).

% Statistik Dasar Pokemon (HP, ATK, DEF)
pokemonBaseStats(charmander, 35, 15, 10).
pokemonBaseStats(squirtle, 40, 12, 15).
pokemonBaseStats(pidgey, 30, 14, 10).
pokemonBaseStats(charmeleon, 45, 20, 15).  
pokemonBaseStats(wartortle, 50, 15, 20).   
pokemonBaseStats(pikachu, 30, 16, 10).
pokemonBaseStats(geodude, 30, 20, 25).
pokemonBaseStats(snorlax, 70, 30, 20).
pokemonBaseStats(articuno, 60, 28, 35).
pokemonBaseStats(mewtwo, 212, 281, 231).

% Evolusi Pokemon
pokemonEvolution(charmander, charmeleon).
pokemonEvolution(squirtle, wartortle).

% Daftar Rarity Pokemon
pokemonRarity(charmander, common).
pokemonRarity(squirtle, common).
pokemonRarity(pidgey, common).
pokemonRarity(charmeleon, common).
pokemonRarity(wartortle, common).
pokemonRarity(pikachu, rare).
pokemonRarity(geodude, rare).
pokemonRarity(snorlax, epic).
pokemonRarity(articuno, legendary).
pokemonRarity(mewtwo, boss).

% Daftar Skill yang Dapat di Pelajari Pokemon dan Level Skill Tersebut Dipelajari
pokemonSkills(charmander, scratch, 0).
pokemonSkills(charmander, ember, 5).
pokemonSkills(squirtle, tackle, 0).
pokemonSkills(squirtle, waterGun, 5).
pokemonSkills(charmeleon, ember, 0).
pokemonSkills(charmeleon, fireSpin, 5).
pokemonSkills(wartortle, waterGun, 0).
pokemonSkills(wartortle, bubble, 5).
pokemonSkills(pidgey, tackle, 0).
pokemonSkills(pidgey, gust, 5).
pokemonSkills(pikachu, thunderShock, 0).
pokemonSkills(pikachu, quickAttack, 5).
pokemonSkills(geodude, tackle, 0).
pokemonSkills(geodude, rockThrow, 5).
pokemonSkills(snorlax, tackle, 0).
pokemonSkills(snorlax, rest, 5).
pokemonSkills(articuno, gust, 0).
pokemonSkills(articuno, iceShard, 5).
pokemonSkills(mewtwo, psychicBlast, 0).
pokemonSkills(mewtwo, mindShock, 5).


% Daftar Skill
isSkill(tackle).
isSkill(scratch).
isSkill(ember).
isSkill(waterGun).
isSkill(gust).
isSkill(fireSpin).
isSkill(bubble).
isSkill(thunderShock).
isSkill(quickAttack).
isSkill(rockThrow).
isSkill(rest).
isSkill(iceShard).
isSkill(psychicBlast).
isSkill(mindShock).

% Daftar Tipe Skill
skillType(tackle, normal).
skillType(scratch, normal).
skillType(quickAttack, normal).
skillType(rest, normal).
skillType(ember, fire).
skillType(fireSpin, fire).
skillType(waterGun, water).
skillType(bubble, water).
skillType(thunderShock, electric).
skillType(gust, flying).
skillType(rockThrow, rock).
skillType(iceShard, ice).
skillType(psychicBlast, psychic).
skillType(mindShock, psychic).

% Daftar Nilai Kekuatan Skill
skillStrength(tackle, 35).
skillStrength(scratch, 35).
skillStrength(ember, 40).
skillStrength(waterGun, 40).
skillStrength(gust, 30).
skillStrength(fireSpin, 35).
skillStrength(bubble, 30).
skillStrength(thunderShock, 40).
skillStrength(quickAttack, 30).
skillStrength(rockThrow, 50).
skillStrength(rest, 0).
skillStrength(iceShard, 40).
skillStrength(psychicBlast, 25).
skillStrength(mindShock, 20).
skillStrength(_, 0).

% Bobot EXP untuk Level UP
rarityExpNeeded(common, 20).
rarityExpNeeded(rare, 30).
rarityExpNeeded(epic, 40).
rarityExpNeeded(legendary, 50).
rarityExpNeeded(boss, 50).

% Bobot EXP yang Didapatkan dari Battle
rarityExpGiven(common, 10).
rarityExpGiven(rare, 20).
rarityExpGiven(epic, 30).
rarityExpGiven(legendary, 40).

% Catch Rate Berdasarkan Rarity
rarityCatchRate(common, 40).
rarityCatchRate(rare, 30).
rarityCatchRate(epic, 25).
rarityCatchRate(legendary, 20).

% Efektivitas Tipe
% Format: typeEffectiveness(TypeAttack, TypeTarget, Modifier).
typeEffectiveness(fire, water, 0.5).
typeEffectiveness(fire, ice, 1.5).
typeEffectiveness(fire, rock, 0.5).
typeEffectiveness(water, fire, 1.5).
typeEffectiveness(water, rock, 1.5).
typeEffectiveness(water, electric, 0.5).
typeEffectiveness(electric, water, 1.5).
typeEffectiveness(electric, flying, 1.5).
typeEffectiveness(electric, rock, 0.5).
typeEffectiveness(flying, electric, 0.5).
typeEffectiveness(flying, rock, 0.5).
typeEffectiveness(flying, ice, 0.5).
typeEffectiveness(rock, fire, 1.5).
typeEffectiveness(rock, flying, 1.5).
typeEffectiveness(rock, ice, 1.5).
typeEffectiveness(rock, water, 0.5).
typeEffectiveness(ice, flying, 1.5).
typeEffectiveness(ice, fire, 0.5).
typeEffectiveness(ice, rock, 0.5).
typeEffectiveness(ice, water, 0.5).
typeEffectiveness(normal, rock, 0.5).
typeEffectiveness(_,_,1).

mapSize(8, 8).
/* Simbol peta */
cell_symbol(pokeCenter, 'H').
cell_symbol(empty, '.').
cell_symbol(grass, '#').
cell_symbol(player, 'P').
cell_symbol(common, 'C').
cell_symbol(hidden, ' ').

/* Jumlah objek peta */
grassCount(32).
commonCount(10).
commonStaticCount(3).
rareCount(5).
epicCount(3).
legendaryCount(1).

maxPartySlots(4).
maxInventorySlots(40).

skillCooldown(quickAttack, 1).
skillCooldown(iceShard, 1).
skillCooldown(psychicBlast, 1).
skillCooldown(scratch, 2).
skillCooldown(tackle, 2).
skillCooldown(waterGun, 2).
skillCooldown(ember, 3).
skillCooldown(bubble, 3).
skillCooldown(rockThrow, 3).
skillCooldown(thunderShock, 4).
skillCooldown(mindShock, 4).
skillCooldown(fireSpin, 4).
skillCooldown(rest, 4).

pokemonAbility(mewtwo, magicGuard).

% === ITEM DROP ===
item(pokeball).
item(rareCandy).
item(potion).
item(ether).
item(revive).

itemDropRate(potion, 50).
itemDropRate(ether, 30).
itemDropRate(revive, 20).
