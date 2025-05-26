% === FAKTA STATIS === 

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
skillStrength(tackle, 35).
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

% Daftar Skill yang Dapat di Pelajari Pokemon dan Level Skill Tersebut Dipelajari
pokemonSkills(charmander, scratch, 0).
pokemonSkills(charmander, ember, 5).
pokemonSkills(squirtle, tackle, 0).
pokemonSkills(squirtle, waterGun, 5)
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