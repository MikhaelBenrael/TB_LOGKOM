% === FAKTA STATIS === 

% Evolusi Pokemon
pokemonEvolution(charmander, chameleon).
pokemonEvolution(squirtle, wartortle).

% Daftar Rarity Pokemon
pokemonRarity(charmander, common).
pokemonRarity(squirtle, common).
pokemonRarity(pidgey, common).
pokemonRarity(chameleon, common).
pokemonRarity(wartortle, common).
pokemonRarity(pikachu, rare).
pokemonRarity(geodude, rare).
pokemonRarity(snorlax, epic).
pokemonRarity(articuno, legendary).

% Bobot EXP untuk Level UP
rarityExpNeeded(common, 20).
rarityExpNeeded(rare, 30).
rarityExpNeeded(epic, 40).
rarityExpNeeded(legendary, 50).

% Bobot EXP yang Didapatkan dari Battle
rarityExpGiven(common, 10).
rarityExpGiven(rare, 20).
rarityExpGiven(epic, 30).
rarityExpGiven(legendary, 40).

% === FAKTA DINAMIS ===
:-dynamic(pokemonCurrentHP/2).
:-dynamic(pokemonCurrentLevel/3).
:-dynamic(pokemonCurrentStats/4).

% === Rules ===
catch :-
run :- 

% Evolute bernilai 1 jika memenuhi syarat evolusi, 0 jika tidak. 
nextEvolution(Pokemon, Expneeded):- 
    pokemonCurrentLevel(Pokemon, Level, Exp),
    Expneeded = rarityExpNeeded * Level,
    (Expneeded < Exp -> Expneeded is 0
    ;Expneeded >= Exp -> Expneeded is 1).

evolution(Pokemon) :-
    nextEvolution(Pokemon, Expeneded),
    (Expneeded =:= 1 -> /*lakukan evolusi*/
    ;Expneeded \== 0 -> /*tidak dilakukan evolusi*/).

nextLevelUp(Pokemon, ExpTreshold, Ready):-
    pokemonRarity(Pokemon, Rarity),
    rarityExpNeeded(Rarity, ExpNeed),
    pokemonCurrentLevel(Pokemon, Level, Exp),
    ExpTreshold is ExpNeed * Level,
    (ExpTreshold <= Exp -> Ready is 1
    ;                      Ready is 0).

levelUp(Pokemon):-
    nextLevelUp(Pokemon, ExpTreshold, Ready),
    pokemonCurrentStats(Pokemon, MaxHP, Atk, Def),
    (Ready =:= 1 -> MaxHP is MaxHP + 2, Atk is Atk + 1, Def is Def + 1
    ; Ready =:= 0 -> write("Belum bisa level Up")
    ).
    
playerInGrass(Player):-
initiateEncounter(Action, PokemonEncounter):-
    write("Kamu telah menemukan "), write(PokemonEncounter), write(" dengan rarity "), pokemonRarity(PokemonEncounter, Rarity), write(Rarity), nl.
    write("Pilih opsi : "), nl,
    write("1. Bertarung"), nl,
    write("2. Tangkap"), nl,
    write("3. Kabur").
    