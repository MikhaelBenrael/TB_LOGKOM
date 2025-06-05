:- dynamic(playerInventory/2).
:- dynamic(currentPokemonLoaded/2).
:- dynamic(currentPokemonId/1).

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
    (N =< 0, true, !);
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

getIdxFromVal([], _, _, []) :- !.
getIdxFromVal([F|L], N, Value, IdxList) :-
    Next is N + 1,
    getIdxFromVal(L, Next, Value, IdxList1),
    ((Value =:= F, append(IdxList1, [Next], IdxList));
    IdxList = IdxList1), !.

getValFromIdx([], _, _, -9999) :- !.
getValFromIdx([F|L], N, Idx, Val) :-
    Next is N + 1,
    ((Next =:= Idx, Val = F);
    getValFromIdx(L, Next, Idx, Val)), !.

addValToIdx([], _, _, _, []) :- !.
addValToIdx([F|L], N, Idx, Val, [FNew|ListNow]) :-
    Next is N + 1,
    addValToIdx(L, Next, Idx, Val, ListNow),
    ((Next =:= Idx, FNew is F + Val);
    (FNew is F)), !.

addLists([], [], []) :- !.
addLists([F1|L1], [F2|L2], [F3|L3]) :-
    addLists(L1,L2,L3),
    F3 is F1 + F2, !.

makeAscendingList(Y,X,[]) :- 
    Y > X, !.
makeAscendingList(First, Last, [First|List]) :-
    Next is First + 1,
    makeAscendingList(Next, Last, List), !.

getListFromRange(_, Y, X, []) :- 
    Y > X, !.
getListFromRange(List, FirstIdx, LastIdx, [ValNow|ListNow]) :- 
    NextIdx is FirstIdx + 1,
    getValFromIdx(List, 0, FirstIdx, ValNow),
    getListFromRange(List, NextIdx, LastIdx, ListNow), !.

listIsEqual([], []) :- !.
listIsEqual([F1|L1], [F2|L2]) :-
    F1 == F2,
    listIsEqual(L1, L2), !.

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
    asserta(pokemonCurrentLevel(Id, Lvl, 0)),
    asserta(pokemonCurrentStats(Id, HP, Atk, Def)),
    asserta(pokemonCurrentHP(Id, HP)),
    asserta(pokemonCurrentSkills(Id, Skill1, Skill2)), !.

initiateInventory(0) :- !.
initiateInventory(N) :-
    Next is N - 1,
    initiateInventory(Next),
    numberToString(N, NString),
    combineString('i', NString, InventoryId),
    assertz(playerInventory(InventoryId, empty)), !.

makeList(0, _, []) :- !.
makeList(N, Elem, [Elem | Tail]) :-
    N > 0,
    N1 is N - 1,
    makeList(N1, Elem, Tail).

fillRest([], []) :- !.
fillRest([F1|L1], [F2|L2]) :-
    assertz(playerInventory(F1, F2)),
    fillRest(L1, L2), !.

splitList([], _, [], []) :- !.
splitList([Seperator|Rest], Seperator, [], [Seperator|Rest]) :- !.
splitList([F|L], Seperator, [F|NewL], Rest) :-
    splitList(L, Seperator, NewL, Rest), !.

splitPokemonAndItem([], [], []) :- !.
splitPokemonAndItem([F|L], [], [F|L]) :- 
    \+ currentPokemonLoaded(F, _), !.
splitPokemonAndItem([F|L], [F|NewL], Rest) :-
    splitPokemonAndItem(L, NewL, Rest), !.

removeLastElement([_|[]], []) :- !.
removeLastElement([F|L], [F|NewL]) :-
    removeLastElement(L, NewL), !.
    

insertToInventory(_, 0) :- !.
insertToInventory(Item, 1) :-
    inventoryList(FullIdList, FullItemList),
    splitList(FullItemList, Item, _, ListB),
    ListB == [],
    splitList(FullItemList, empty, FirstHalf, [_|SecondHalf]),
    append([Item], SecondHalf, NewSecondHalf),
    append(FirstHalf, NewSecondHalf, NewItemList),
    retractall(playerInventory(_,_)),
    fillRest(FullIdList, NewItemList),
    !.
insertToInventory(Item, Amount) :-
    Next is Amount - 1,
    insertToInventory(Item, Next),
    inventoryList(FullIdList, FullItemList),
    splitList(FullItemList, Item, FirstHalf, SecondHalf),
    append([Item], SecondHalf, SecondHalf1),
    removeLastElement(SecondHalf1, NewSecondHalf),
    append(FirstHalf, NewSecondHalf, NewItemList),
    retractall(playerInventory(_,_)),
    fillRest(FullIdList, NewItemList),
    !.

removeFromInventory(_, 0) :- !.
removeFromInventory(Item, Amount) :-
    Next is Amount - 1,
    removeFromInventory(Item, Next),
    inventoryList(FullIdList, FullItemList),
    splitList(FullItemList, Item, FirstHalf, [_|SecondHalf]),
    append(SecondHalf, [empty], NewSecondHalf),
    append(FirstHalf, NewSecondHalf, NewItemList),
    retractall(playerInventory(_,_)),
    fillRest(FullIdList, NewItemList),
    !.

inventoryList(ListId, ListItem) :-
    findall(X, playerInventory(X, _), ListId),
    findall(Y, playerInventory(_, Y), ListItem), !.

insertPokemonToInventory(Pokemon) :-
    inventoryList(ListId, ListObject),
    splitPokemonAndItem(ListObject, ListPokemon, ListItem),
    append(ListPokemon, [Pokemon], NewListPokemon),
    removeLastElement(ListItem, NewListItem),
    append(NewListPokemon, NewListItem, NewListObject),
    retractall(playerInventory(_,_)),
    fillRest(ListId, NewListObject),
    !.

printInventory([], []) :- !.
printInventory([F1|L1], [F2|L2]) :-
    format('~w - ~w', [F1,F2]),
    nl,
    printInventory(L1, L2), !.

capitalizeFirstLetter(String, StringCapitalized) :-
    atom_codes(String, [F|L]),
    FNew is F - 32,
    atom_codes(StringCapitalized, [FNew|L]), !.

getName(Pokemon, NameString) :-
    currentPokemonLoaded(Pokemon, Name),
    capitalizeFirstLetter(Name, Name1),
    ((currentOpponent(Pokemon), Title = ' liar');
    Title = ''),
    combineString(Name1, Title, NameString), !.

    