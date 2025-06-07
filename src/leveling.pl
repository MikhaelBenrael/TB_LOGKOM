% === FAKTA STATIS ===
:- include('static-facts').

% === FAKTA DINAMIS ===
:- include('dynamic-facts').

% === GENERAL TOOLS ===
:- include('general-tools').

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
    currentPokemonLoaded(Pokemon, Species),
    nextLevelUp(Pokemon, ExpNeeded),
    (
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
            format('~w (~w) telah naik level ke level ~w~n', [Species, Pokemon, NewLevel])
        ;
            format('~w belum cukup EXP untuk naik level (butuh ~w EXP total).~n', [Species, ExpNeeded])
    ),
    !.

evolution(Pokemon) :-
    pokemonCurrentLevel(Pokemon, Level, _),
    currentPokemonLoaded(Pokemon, OldSpecies),
    (
        pokemonEvolution(OldSpecies, NewSpecies) ->
            (Level >= 15 ->
                retractall(currentPokemonLoaded(Pokemon, OldSpecies)),
                assertz(currentPokemonLoaded(Pokemon, NewSpecies)),
                retractall(playerParty(Pokemon, OldSpecies)),
                assertz(playerParty(Pokemon, NewSpecies)),
                write('EVOLUTION!!!'), nl,
                format('~w (~w) telah berevolusi menjadi ~w~n', [OldSpecies, Pokemon, NewSpecies])
            ;
                format('Level belum cukup untuk evolusi (~w/15).~n', [Level])
            )
        ;
            format('~w tidak memiliki evolusi lebih lanjut.~n', [OldSpecies])
    ),
    !.

% === EXP GAIN SYSTEM ===
addExpAfterBattle(Pokemon) :-
    currentOpponent(OpponentID),
    currentPokemonLoaded(OpponentID, OppSpecies),
    opponentLevel(OppLevel),
    pokemonRarity(OppSpecies, Rarity),
    rarityExpGiven(Rarity, BaseExp),
    ExpGain is BaseExp + OppLevel * 2,

    pokemonCurrentLevel(Pokemon, Level, ExpOld),
    ExpNew is ExpOld + ExpGain,

    retract(pokemonCurrentLevel(Pokemon, Level, ExpOld)),
    assertz(pokemonCurrentLevel(Pokemon, Level, ExpNew)),

    getName(Pokemon, Name),
    format('~w mendapatkan ~w EXP!~n', [Name, ExpGain]),

    levelUp(Pokemon),
    evolution(Pokemon),
    !.
