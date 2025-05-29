% === FAKTA STATIS === 
:- include('static-facts').


% === FAKTA DINAMIS ===
:- include('dynamic-facts').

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
    Expneeded =:= 1,
    pokemonEvolution(Pokemon, NextPokemon),
    Pokemon is NextPokemon.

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
    Ready =:= 1, 
    MaxHP is MaxHP + 2,
    Atk is Atk + 1, 
    Def is Def + 1.
    
playerInGrass(Player):-.
initiateEncounter(Action, PokemonEncounter):-
    write("Kamu telah menemukan "), write(PokemonEncounter), write(" dengan rarity "), pokemonRarity(PokemonEncounter, Rarity), write(Rarity), nl.
    write("Pilih opsi : "), nl,
    write("1. Bertarung"), nl,
    write("2. Tangkap"), nl,
    write("3. Kabur").
    