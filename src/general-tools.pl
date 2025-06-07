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

setValToIdx([], _, _, _, []) :- !.
setValToIdx([F|L], N, Idx, Val, [FNew|ListNow]) :-
    Next is N + 1,
    setValToIdx(L, Next, Idx, Val, ListNow),
    ((Next =:= Idx, FNew = Val);
    (FNew = F)), !.

addLists([], [], []) :- !.
addLists([F1|L1], [F2|L2], [F3|L3]) :-
    addLists(L1,L2,L3),
    F3 is F1 + F2, !.

removeLastElement([_|[]], []) :- !.
removeLastElement([F|L], [F|NewL]) :-
    removeLastElement(L, NewL), !.
    
removeValFromList([],_,[]) :- !.
removeValFromList([F|L], El, LNew) :-
    removeValFromList(L, El, LCurr),
    ((F == El, LCurr = LNew); append(LCurr, [F], LNew)), !.

removeSetFromList(X, [], X) :- !.
removeSetFromList(OriginalList, [F|L], NewList) :-
    removeValFromList(OriginalList, F, NextList),
    removeSetFromList(NextList, L, NewList), !.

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

getMaxLengthInList([], 0) :- !.
getMaxLengthInList([F|L], N) :-
    getMaxLengthInList(L, CurrN),
    stringLength(F, CurrLength),
    ((CurrLength > CurrN, N is CurrLength);
    N is CurrN), !.

listIsEqual([], []) :- !.
listIsEqual([F1|L1], [F2|L2]) :-
    F1 == F2,
    listIsEqual(L1, L2), !.

getFirstElement([], []) :- !.
getFirstElement([F1|_], F1) :- !.

getUniqueListWithAmount([], [], []) :- !.
getUniqueListWithAmount([F1|L1], NewList, AmountList) :-
    getUniqueListWithAmount(L1, CurrList, CurrAmount), 
    getFirstElement(CurrList, F2),
    ((F1 == F2, NewList = CurrList, addValToIdx(CurrAmount, 0, 1, 1, AmountList));
    (append([F1], CurrList, NewList), append([1], CurrAmount, AmountList))),
    !.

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
    pokemonRarity(Species, Rarity),
    rarityExpNeeded(Rarity, ExpNeeded),
    CurrentExp is ExpNeeded * (Lvl - 1),
    pokemonSkills(Species, Skill1, 0),
    pokemonSkills(Species, Skill1, 0),
    ((Lvl >= 5, pokemonSkills(Species, Skill2, 5)); Skill2 = none),
    asserta(currentPokemonLoaded(Id, Species)),
    asserta(pokemonCurrentLevel(Id, Lvl, CurrentExp)),
    asserta(pokemonCurrentStats(Id, HP, Atk, Def)),
    asserta(pokemonCurrentHP(Id, HP)),
    asserta(pokemonCurrentSkills(Id, Skill1, Skill2)), !.

removePokemonData(PokemonId) :-
    retractall(currentPokemonLoaded(PokemonId, _)),
    retractall(pokemonCurrentLevel(PokemonId, _, _)),
    retractall(pokemonCurrentStats(PokemonId, _, _, _)),
    retractall(pokemonCurrentHP(PokemonId, _)),
    retractall(pokemonCurrentSkills(PokemonId,_,_)),
    (retractall(pokemonCurrentSkillCooldown(PokemonId, _,_)) ; true), !.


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

fillRestInventory([], []) :- !.
fillRestInventory([F1|L1], [F2|L2]) :-
    assertz(playerInventory(F1, F2)),
    fillRestInventory(L1, L2), !.

fillRestParty([]) :- !.
fillRestParty([F|L]) :-
    assertz(playerParty(F)),
    fillRestParty(L), !.

splitList([], _, [], []) :- !.
splitList([Seperator|Rest], Seperator, [], [Seperator|Rest]) :- !.
splitList([F|L], Seperator, [F|NewL], Rest) :-
    splitList(L, Seperator, NewL, Rest), !.

splitPokemonAndItem([], [], []) :- !.
splitPokemonAndItem([F|L], [], [F|L]) :- 
    \+ currentPokemonLoaded(F, _), !.
splitPokemonAndItem([F|L], [F|NewL], Rest) :-
    splitPokemonAndItem(L, NewL, Rest), !.




insertToInventory(_, 0) :- !.
insertToInventory(Item, 1) :-
    inventoryList(FullIdList, FullItemList),
    splitList(FullItemList, Item, _, ListB),
    ListB == [],
    splitList(FullItemList, empty, FirstHalf, [_|SecondHalf]),
    append([Item], SecondHalf, NewSecondHalf),
    append(FirstHalf, NewSecondHalf, NewItemList),
    retractall(playerInventory(_,_)),
    fillRestInventory(FullIdList, NewItemList),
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
    fillRestInventory(FullIdList, NewItemList),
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
    fillRestInventory(FullIdList, NewItemList),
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
    fillRestInventory(ListId, NewListObject),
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
    ((currentOpponent(Pokemon), \+(pokemonRarity(Name, boss)), Title = ' liar');
    Title = ''),
    combineString(Name1, Title, NameString), !.

getPokemonFromPartyIdx(PartyIdx, PokemonId) :-
    findall(X, playerParty(X), PartyList),
    length(PartyList, PartyLen),
    PartyIdx > 0, PartyIdx =< PartyLen,
    getValFromIdx(PartyList, 0, PartyIdx, PokemonId), !.

% === USE ITEM ===

pokemonMaxHP(Pokemon, MaxHP) :-
    currentPokemonLoaded(Pokemon, Species),
    pokemonBaseStats(Species, MaxHP, _, _).

useItem(Item, _) :-
    \+ playerInventory(_, Item), !,
    format('Kamu tidak memiliki item ~w.~n', [Item]), !.
useItem(_, TargetIdx) :-
    findall(X, playerParty(X), PartyList),
    length(PartyList, PartyLen),
    (TargetIdx =< 0; TargetIdx > PartyLen),
    format('Index party yang dituju tidak valid!~n',[]), !.
useItem(potion, TargetIdx) :-
    playerInventory(_, potion),
    getPokemonFromPartyIdx(TargetIdx, Target),
    pokemonCurrentHP(Target, HP),
    pokemonMaxHP(Target, MaxHP),
    NewHP is min(MaxHP, HP + 20),
    retract(pokemonCurrentHP(Target, _)),
    asserta(pokemonCurrentHP(Target, NewHP)),
    removeFromInventory(potion, 1),
    getName(Target, Name),
    format('~w dipulihkan sebesar 20 HP (Total HP: ~w).~n', [Name, NewHP]), !.
useItem(ether, TargetIdx) :-
    playerInventory(_, ether),
    getPokemonFromPartyIdx(TargetIdx, Target),
    findall(Skill, pokemonCurrentSkillCooldown(Target, Skill, _), CDList),
    forall(member(Skill, CDList), retract(pokemonCurrentSkillCooldown(Target, Skill, _))),
    removeFromInventory(ether, 1),
    getName(Target, Name),
    format('Cooldown seluruh skill ~w direset.~n', [Name]), !.
useItem(revive, TargetIdx) :-
    playerInventory(_, revive),
    getPokemonFromPartyIdx(TargetIdx, Target),
    pokemonCurrentHP(Target, HP),
    HP =< 0,
    pokemonMaxHP(Target, MaxHP),
    NewHP is round(MaxHP * 0.3),
    retract(pokemonCurrentHP(Target, _)),
    asserta(pokemonCurrentHP(Target, NewHP)),
    removeFromInventory(revive, 1),
    getName(Target, Name),
    format('~w dihidupkan kembali dengan ~w HP!~n', [Name, NewHP]), !.
useItem(revive, TargetIdx) :-
    getPokemonFromPartyIdx(TargetIdx, Target),
    pokemonCurrentHP(Target, HP),
    HP > 0,
    write('Pokemon ini belum pingsan, tidak perlu revive.'), nl, !.
useItem(rareCandy, TargetIdx) :-
    getPokemonFromPartyIdx(TargetIdx, Target),
    currentPokemonLevel(Target, 20),
    getName(Target, Name),
    format('~w tidak bisa memakan Rare Candy lagi!~n', [Name]), !.
    
    
useItem(rareCandy, TargetIdx) :-
    getPokemonFromPartyIdx(TargetIdx, Target),
    currentPokemonLoaded(Target, Species),
    getName(Target, Name),
    format('~w memakan Rare Candy!~n', [Name]),
    pokemonRarity(Species, Rarity),
    rarityExpNeeded(Rarity, ExpGain),
    giveExpToPokemon(Target, ExpGain),
    removeFromInventory(rareCandy, 1),
    !.
useItem(_, _) :-
    write('Item tidak dikenali atau tidak dapat digunakan dengan cara ini.'), nl.

    