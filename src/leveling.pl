% Facts
pokemonEvolution(charmander, chameleon).
pokemonEvolution(squirtle, wartortle).

pokemonRarity(charmander, common).
pokemonRarity(squirtle, common).
pokemonRarity(pidgey, common).
pokemonRarity(chameleon, common).
pokemonRarity(wartortle, common).
pokemonRarity(pikachu, rare).
pokemonRarity(geodude, rare).
pokemonRarity(snorlax, epic).
pokemonRarity(articuno, legendary).

rarityExpNeeded(common, 20).
rarityExpNeeded(rare, 30).
rarityExpNeeded(epic, 40).
rarityExpNeeded(legendary, 50).
rarityExpGiven(common, 10).
rarityExpGiven(rare, 20).
rarityExpGiven(epic, 30).
rarityExpGiven(legendary, 40).

:-dynamic(pokemonCurrentHP/2).
:-dynamic(pokemonCurrentLevel/3).
:-dynamic(pokemonCurrentStats/4).

% Rules
catch :-
run :- 
checkEvolution(Pokemon) :-
levelUp(Pokemon):-
playerInGrass(Player):-
initiateEncounter :-