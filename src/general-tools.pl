% === FAKTA STATIS === 
:- include('static-facts').


% === FAKTA DINAMIS ===
:- include('dynamic-facts').

digitCount(Number, C) :-
    number_chars(Number, X),
    length(X, C), !.

stringLength(String, L) :-
    atom_chars(String, X),
    length(X, L), !.

numberToString(N, String) :- 
    number_chars(N, ListOfChars),
    atom_chars(String, ListOfChars), !.

repeatWrite(String, N) :-
    (N =:= 0, true, !);
    (Next is N - 1,
    repeatWrite(String, Next),
    write(String)), !.

combineString(String1, String2, StringNew) :-
    atom_chars(String1, LChar1),
    atom_chars(String2, LChar2),
    append(LChar1,LChar2,LCharNew),
    atom_chars(StringNew, LCharNew), !.

centeredWrite(String, LineLength) :-
    stringLength(String, SL),
    TotalSpace is LineLength - SL,
    LeftHalf is TotalSpace // 2,
    RightHalf is TotalSpace // 2 + (TotalSpace mod 2),
    repeatWrite(' ', LeftHalf),
    write(String),
    repeatWrite(' ', RightHalf), !.

leftWrite(String, LineLength) :-
    stringLength(String, SL),
    TotalSpace is LineLength - SL,
    write(String),
    repeatWrite(' ', TotalSpace), !.

rightWrite(String, LineLength) :-
    stringLength(String, SL),
    TotalSpace is LineLength - SL,
    repeatWrite(' ', TotalSpace),
    write(String), !.

generateNewPokemonId(PokemonId) :- 
    (currentPokemonId(I); I is 0),
    retractall(currentPokemonId(_)),
    INew is I + 1,
    (retractall(currentPokemonId(_)); true),
    asserta(currentPokemonId(INew)),
    numberToString(INew, INewString),
    combineString('p', INewString, PokemonId),
    !.

generatePokemon(Species, Lvl, Id) :-
    generateNewPokemonId(Id),
    pokemonBaseStats(Species, BaseHP, BaseAtk, BaseDef),
    HP is BaseHP + (Lvl - 1)*2,
    Atk is BaseAtk + Lvl - 1,
    Def is BaseDef + Lvl - 1,
    pokemonSkills(Species, Skill1, 0),
    ((Lvl >= 5, pokemonSkills(Species, Skill2, 5)); Skill2 = none),
    asserta(currentPokemonLoaded(Id, Species)),
    asserta(pokemonCurrentLevel(Id, Lvl)),
    asserta(pokemonCurrentStats(Id, HP, Atk, Def)),
    asserta(pokemonCurrentHP(Id, HP)),
    asserta(pokemonCurrentSkills(Id, Skill1, Skill2)), !.

initiateInventory(0) :- !.
initiateInventory(N) :-
    Next is N - 1,
    initiateInventory(Next),
    numberToString(N, NString),
    combine('i', NString, InventoryId),
    assertz(playerInventory(InventoryId, empty)), !.

fillRest([]) :- , !.
fillRest([F|L]) :-
    assertz(playerInventory(F, empty)),
    fillRest(L), !.


insertToInventory(_, 0) :- !.
insertToInventory(Item, Amount) :-
    Next is Amount - 1,
    insertToInventory(Item, Next),
    findall(X, playerInventory(X, empty), [FirstSlotFound|Rest]),
    (FirstSlotFound \= []; (!, write('Error: Inventory Full'), fail)),
    retractall(playerInventory(_, empty)),
    assertz(playerInventory(FirstSlotFound, Item)),
    fillRest(Rest), !.


    

    
