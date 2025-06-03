% === FAKTA STATIS === 
:- include('static-facts').


% === FAKTA DINAMIS ===
:- include('dynamic-facts').


% === GENERAL TOOLS ===
:-include('general-tools').


% === Rules ===
/*Representasi catchPokemon adalah species*/
catchRate(catchPokemon, Rate) :-
    pokemonRarity(catchPokemon, Rarity),
    rarityCatchRate(Rarity, X),
    random(0, 35, Rd),
    Rate is X + Rd.

catch(catchPokemon, Amount) :-
    catchRate(catchPokemon, Rate),
    (Rate > 50 -> insertToInventory(Pokemon, Amount)
    ;             write('Battle!!!')).


run :-
    write('KABURRR!!!!').

/*Representasi Pokemon adalah id*/
nextLevelUp(Pokemon, Expneeded):- 
    pokemonCurrentLevel(Pokemon, Level, Exp),
    currentPokemonLoaded(Pokemon, _spesiesPokemon),
    pokemonRarity(_spesiesPokemon, Rarity),
    rarityExpNeeded(Rarity, X),
    Expneeded is X * Level.

levelUp(Pokemon):-
    pokemonCurrentLevel(Pokemon, Level, Exp),
    currentPokemonLoaded(Pokemon, _spesiesPokemon),
    nextLevelUp(Pokemon, Expneeded), 
    Exp >= Expneeded,
    _newMaxHP is MaxHP + 2,
    _newAtk is Atk + 1, 
    _newDef is Def + 1,
    retractall(pokemonCurrentStats(Pokemon, _, _, _)),
    assertz(Pokemon, _newMaxHP, _newAtk, _newDef),
    retractall(pokemonCurrentLevel(Pokemon, Level, Exp)),
    _newLevel is Level + 1,
    asserta(pokemonCurrentLevel(Pokemon, _newLevel, Exp)),
    write('LEVEL UP !!!'),
    format('~w(~w) telah naik level ke level ~w ~n', [_spesiesPokemon, Pokemon, _newLevel]).

evolution(Pokemon) :-
    pokemonCurrentLevel(Pokemon, Level, Exp),
    currentPokemonLoaded(Pokemon, _spesiesPokemon),
    pokemonEvolution(_spesiesPokemon, _pokemonEvolutionSp),
    Level == 15,
    retractall(currentPokemonLoaded(Pokemon, _spesiesPokemon)), 
    appendz(currentPokemonLoaded(Pokemon, _pokemonEvolutionSp)),
    retractall(playerParty(Pokemon, _spesiesPokemon)),
    appendz(playerParty(Pokemon, _pokemonEvolutionSp)),
    write('EVOLUTION!!!'),
    format('~w(~w) telah berevolusi menjadi ~w~n', [_spesiesPokemon, Pokemon, _pokemonEvolutionSp]).

playerInGrass(Player):-
    write("Anda memasuki semak-semak.").

initiateEncounter :-
    write("Kamu telah menemukan "), write(_spesiesPokemonEncounter), write(" dengan rarity "), pokemonRarity(_spesiesPokemonEncounter, Rarity), write(Rarity), nl,
    write("Pilih opsi : "), nl,
    write("1. Bertarung"), nl,
    write("2. Tangkap"), nl,
    write("3. Kabur"), nl,
    read(Action),
    write(Action).
    