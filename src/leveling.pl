% === RULES ===

/* Representasi catchPokemon adalah species */
catchRate(catchPokemon, Rate) :-
    pokemonRarity(catchPokemon, Rarity),
    rarityCatchRate(Rarity, X),
    random(0, 35, Rd),
    Rate is X + Rd.

catch(catchPokemon, Amount) :-
    catchRate(catchPokemon, Rate),
    (Rate > 50 -> insertToInventory(catchPokemon, Amount)
    ; write('Battle!!!')).

run :-
    write('KABURRR!!!!').

/* Representasi Pokemon adalah id */
nextLevelUp(Pokemon, ExpNeeded):-
    pokemonCurrentLevel(Pokemon, Level, _),
    currentPokemonLoaded(Pokemon, Species),
    pokemonRarity(Species, Rarity),
    rarityExpNeeded(Rarity, Base),
    ExpNeeded is Base * Level.

levelUp(Pokemon) :-
    pokemonCurrentLevel(Pokemon, Level, Exp),
    getName(Pokemon, Name),
    nextLevelUp(Pokemon, ExpNeeded),
    Exp >= ExpNeeded ->
    pokemonCurrentStats(Pokemon, MaxHP, Atk, Def),
    NewHP is MaxHP + 2,
    NewAtk is Atk + 1,
    NewDef is Def + 1,
    retractall(pokemonCurrentStats(Pokemon, _, _, _)),
    assertz(pokemonCurrentStats(Pokemon, NewHP, NewAtk, NewDef)),
    NewLevel is Level + 1,
    retractall(pokemonCurrentLevel(Pokemon, _, _)),
    assertz(pokemonCurrentLevel(Pokemon, NewLevel, Exp)),
    write('LEVEL UP !!!'), nl,
    format('~w telah naik level ke level ~w~n', [Name, NewLevel]),
    !.

evolution(Pokemon) :-
    pokemonCurrentLevel(Pokemon, Level, _),
    currentPokemonLoaded(Pokemon, OldSpecies),
    getName(Pokemon, Name),
    pokemonEvolution(OldSpecies, NewSpecies),
    capitalizeFirstLetter(NewSpecies, NewSpeciesName),
    Level >= 10,
    retractall(currentPokemonLoaded(Pokemon, OldSpecies)),
    assertz(currentPokemonLoaded(Pokemon, NewSpecies)),
    write('EVOLUTION!!!'), nl,
    format('~w telah berevolusi menjadi ~w~n', [Name, NewSpeciesName]),
    !.

% === EXP GAIN SYSTEM ===
giveExpToPokemon(Pokemon, ExpGain) :-
    pokemonCurrentLevel(Pokemon, Level, ExpOld),
    ExpNew is ExpOld + ExpGain,
    retract(pokemonCurrentLevel(Pokemon, Level, ExpOld)),
    assertz(pokemonCurrentLevel(Pokemon, Level, ExpNew)),
    getName(Pokemon, Name),
    format('~w mendapatkan ~w EXP!~n', [Name, ExpGain]),
    (levelUp(Pokemon); true),
    (evolution(Pokemon); true),
    !.

addExpAfterBattle(Pokemon) :-
    currentOpponent(OpponentID),
    currentPokemonLoaded(OpponentID, OppSpecies),
    opponentLevel(OppLevel),
    pokemonRarity(OppSpecies, Rarity),
    rarityExpGiven(Rarity, BaseExp),
    ExpGain is BaseExp + OppLevel * 2,
    giveExpToPokemon(Pokemon, ExpGain),
    !.

    

    

    
