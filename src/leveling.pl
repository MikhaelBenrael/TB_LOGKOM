% === FAKTA STATIS === 
:- include('static-facts').


% === FAKTA DINAMIS ===
:- include('dynamic-facts').

% === GENERAL TOOLS ===
:-include('general-tools')

% === Rules ===
catchRate :-true.

catch :-true.

run :-true.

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
    assertz(Pokemon, _newMaxHP, _newAtk, _newDef).
    retractall(pokemonCurrentLevel(Pokemon, Level, Exp)),
    _newLevel is Level + 1,
    asserta(pokemonCurrentLevel(Pokemon, _newLevel, Exp)),
    write('LEVEL UP !!!'),
    format('~w(~w) telah naik level ke level ~d ~n', [_spesiesPokemon, Pokemon, _newLevel]).
    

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

playerInGrass(Player):-.

initiateEncounter(Action, PokemonEncounter):-
    write("Kamu telah menemukan "), write(_spesiesPokemonEncounter), write(" dengan rarity "), pokemonRarity(_spesiesPokemonEncounter, Rarity), write(Rarity), nl.
    write("Pilih opsi : "), nl,
    write("1. Bertarung"), nl,
    write("2. Tangkap"), nl,
    write("3. Kabur").
    