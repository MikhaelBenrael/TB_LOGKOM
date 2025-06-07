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

setParty(IdxParty, IdxBag) :-
    getPartyList(Party),
    getInventoryList(Bag),
    length(Party, PartyLen),
    length(Bag, BagLen),
    IdxParty >= 0, IdxParty < PartyLen,
    IdxBag >= 0, IdxBag < BagLen,
    nth0(IdxParty, Party, PartyMon),
    nth0(IdxBag, Bag, InvObj),
    ( currentPokemonLoaded(InvObj, _) -> true
    ; format('Slot inventori ke-~w tidak berisi Pokemon.~n', [IdxBag]), !, fail
    ),
    replace_nth(Party, IdxParty, InvObj, NewParty),
    replace_nth(Bag, IdxBag, PartyMon, NewBag),
    setPartyList(NewParty),
    setInventoryList(NewBag),
    format('Berhasil menukar ~w dari inventory ke party (slot ~w).~n', [InvObj, IdxParty]).

% -----------------------------
% HELPER FUNCTIONS
% -----------------------------

replace_nth([_|T], 0, X, [X|T]).
replace_nth([H|T], I, X, [H|R]) :-
    I > 0, I1 is I - 1,
    replace_nth(T, I1, X, R).

:- dynamic(partyList/1).
:- dynamic(inventoryList/1).

getPartyList(L) :- partyList(L).
setPartyList(L) :- retractall(partyList(_)), assertz(partyList(L)).
getInventoryList(L) :- inventoryList(L).
setInventoryList(L) :- retractall(inventoryList(_)), assertz(inventoryList(L)).

