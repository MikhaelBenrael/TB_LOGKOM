% === IMPLEMENTASI RULES ===

% ----------------------------------
% COMMAND DAFTAR / HELP
% ----------------------------------

daftar :-
    write('=============== DAFTAR COMMAND ==============='), nl,
    write('> start.                  : Memulai game'), nl,
    write('> w. / a. / s. / d.       : Gerak (atas/kiri/bawah/kanan)'), nl,
    write('> map.                    : Tampilkan map'), nl,
    write('> status.                 : Tampilkan status pemain'), nl,
    write('> showBag.                : Lihat isi tas secara lengkap'), nl,
    write('> showInventory.          : Lihat slot dan isi inventory'), nl,
    write('> showParty.              : Lihat tim Pokemon yang aktif'), nl,
    write('> setParty(P, I).         : Tukar Pokemon di party ke inventory (index)'), nl,
    write('> skill(N).               : Gunakan skill ke-N saat battle'), nl,
    write('> attack.                 : Serangan biasa saat battle'), nl,
    write('> defend.                 : Bertahan saat battle'), nl,
    write('> useItem(Item, Target).  : Gunakan item dari tas'), nl,
    write('> heal.                   : Menyembuhkan party di PokeCenter'), nl,
    write('> catch.                  : Tangkap Pokemon liar'), nl,
    write('> run.                    : Kabur dari Pokemon liar'), nl,
    write('> quit.                   : Keluar dari permainan'), nl,
    write('==============================================='), nl.

% -----------------------------
% INVENTORY & PARTY DISPLAY
% -----------------------------

showBag :-
    checkNotInBattle,
    checkInGame,
    inventoryList(_, ItemList),
    getUniqueListWithAmount(ItemList, UniqueItemList, AmountList),
    write('==================== INVENTORY ==================='), nl,
    nl, write('Pokemon:'), nl,
    printPokemonList(0, UniqueItemList),
    nl, write('Items:'), nl,
    printItems(UniqueItemList, AmountList),
    write('=================================================='), nl.

printItems([], []) :- !.
printItems([I|Is], [A|As]) :-
    item(I),
    capitalizeFirstLetter(I, IName),
    format('- ~w  x~w~n', [IName, A]),
    printItems(Is, As), !.
printItems([_|Ss], [_|Is]) :- printItems(Ss, Is), !.

showParty :-
    checkNotInBattle,
    checkInGame,
    findall(X, playerParty(X), Party),
    write('=========== YOUR POKEMON PARTY ==========='), nl,
    printPokemonList(0, Party),
    write('=========================================='), nl.

printPokemonList(_, []).
printPokemonList(Idx, [PokemonID | Rest]) :-
    currentPokemonLoaded(PokemonID, _),
    NextIdx is Idx + 1,
    getName(PokemonID, Name),
    pokemonCurrentHP(PokemonID, CurrHP),
    pokemonCurrentStats(PokemonID, MaxHP, _, _),
    pokemonCurrentLevel(PokemonID, Level, _),
    format('~w. ~w (Lvl ~w) ~w/~w HP~n', [NextIdx, Name, Level, CurrHP, MaxHP]), 
    printPokemonList(NextIdx, Rest),!.
printPokemonList(_, _) :- !.

% -----------------------------
% PARTY/INVENTORY MANAGEMENT
% -----------------------------


pokemonInInventoryCount(Count) :-
    findall(X, (currentPokemonLoaded(X,_), playerInventory(_, X)), PokemonList),
    length(PokemonList, Count), !.

swapOrder(IdxParty1, IdxParty2) :-
    findall(X, playerParty(X), Party),
    length(Party, PartyLen),
    IdxParty1 > 0, IdxParty1 =< PartyLen,
    IdxParty2 > 0, IdxParty2 =< PartyLen,
    getValFromIdx(Party, 0, IdxParty1, PartyMon1),
    getValFromIdx(Party, 0, IdxParty2, PartyMon2),
    setValToIdx(Party, 0, IdxParty1, PartyMon2, NewParty1),
    setValToIdx(NewParty1, 0, IdxParty2, PartyMon1, NewParty2),
    retractall(playerParty(_)),
    fillRestParty(NewParty2),
    getName(PartyMon1, NameSwitched1),
    getName(PartyMon2, NameSwitched2),
    format('Berhasil menukar ~w dan ~w di urutan party.~n', [NameSwitched1, NameSwitched2]), !.
swapOrder(_, _) :-
    format('Penukaran gagal! Pilihlah dua slot party yang valid!~n',[]), !.

setParty(IdxParty, IdxBag) :-
    checkNotInBattle,
    checkInGame,
    findall(X, playerParty(X), Party),
    findall(Z, playerInventory(Z, _), BagIdx),
    findall(Y, playerInventory(_, Y), Bag),
    length(Party, PartyLen),
    pokemonInInventoryCount(BagLen),
    IdxParty > 0, IdxParty =< PartyLen,
    IdxBag > 0, IdxBag =< BagLen,
    getValFromIdx(Party, 0, IdxParty, PartyMon),
    getValFromIdx(Bag, 0, IdxBag, InvObj),
    setValToIdx(Party, 0, IdxParty, InvObj, NewParty),
    setValToIdx(Bag, 0, IdxBag, PartyMon, NewBag),
    (retractall(playerInventory(_,_)); true),
    retractall(playerParty(_)),
    fillRestInventory(BagIdx, NewBag),
    fillRestParty(NewParty),
    getName(InvObj, NameSwitched),
    format('Berhasil menukar ~w dari inventory ke party (slot ~w).~n', [NameSwitched, IdxParty]), !.
setParty(_, _) :-
    format('Penukaran gagal! Pilihlah slot party dan inventory yang valid!~n',[]), !.

% -----------------------------
% HELPER FUNCTIONS
% -----------------------------

replace_nth([_|T], 0, X, [X|T]).
replace_nth([H|T], I, X, [H|R]) :-
    I > 0, I1 is I - 1,
    replace_nth(T, I1, X, R).

heal :-
    healUsed(N),
    N >= 2,
    write('Heal hanya bisa digunakan maksimal 2 kali dalam satu game.'), nl, !.

heal :-
    healUsed(N),
    N < 2,
    mapCell(X,Y, pokeCenter),
    playerCoord(X,Y),
    findall(P, playerParty(P), Party),
    healPokemons(Party, 1.0),
    N1 is N + 1,
    retractall(healUsed(_)),
    asserta(healUsed(N1)),
    HealLeft is 2 - N1,
    format('Semua Pokemon berhasil disembuhkan. Heal tersisa: ~w~n', [HealLeft]), !.

heal :-
    write('Heal hanya bisa digunakan di PokeCenter!.'), nl, !.



