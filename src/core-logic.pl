% === FAKTA STATIS === 
:- include('static-facts').

% === FAKTA DINAMIS ===
:- include('dynamic-facts').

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
    inventoryList(SlotList, ItemList),
    write('==================== INVENTORY ===================='), nl,
    write('Pokeballs:'), nl,
    printPokeballs(SlotList, ItemList),
    nl, write('Items:'), nl,
    printItems(SlotList, ItemList),
    nl, write('Pokemon:'), nl,
    printPokemon(SlotList, ItemList),
    write('=================================================='), nl.

printPokeballs([], []).
printPokeballs([S|Ss], [pokeball|Is]) :-
    format('- Slot ~w: Pokeball (Kosong)~n', [S]),
    printPokeballs(Ss, Is).
printPokeballs([S|Ss], [PokeID|Is]) :-
    currentPokemonLoaded(PokeID, _),
    format('- Slot ~w: Pokeball (Terisi - ~w)~n', [S, PokeID]),
    printPokeballs(Ss, Is).
printPokeballs([_|Ss], [_|Is]) :- printPokeballs(Ss, Is).

printItems([], []).
printItems([S|Ss], [I|Is]) :-
    item(I),
    format('- Slot ~w: ~w~n', [S, I]),
    printItems(Ss, Is).
printItems([_|Ss], [_|Is]) :- printItems(Ss, Is).

printPokemon([], []).
printPokemon([S|Ss], [PokeID|Is]) :-
    currentPokemonLoaded(PokeID, Species),
    format('- Slot ~w: ~w (ID: ~w)~n', [S, Species, PokeID]),
    printPokemon(Ss, Is).
printPokemon([_|Ss], [_|Is]) :- printPokemon(Ss, Is).

showParty :-
    getPartyList(Party),
    write('=========== YOUR POKEMON PARTY ==========='), nl,
    printParty(0, Party),
    write('=========================================='), nl.

printParty(_, []).
printParty(Idx, [PokemonID | Rest]) :-
    ( currentPokemonLoaded(PokemonID, Species) ->
        format('~w. ~w (ID: ~w)~n', [Idx, Species, PokemonID])
    ; format('~w. [Kosong]~n', [Idx])
    ),
    NextIdx is Idx + 1,
    printParty(NextIdx, Rest).

showInventory :-
    getInventoryList(Inventory),
    inventoryList(SlotList, ItemList),
    write('============= INVENTORY SLOTS ============='), nl,
    printInventory(0, SlotList, ItemList),
    write('==========================================='), nl.

printInventory(_, [], []).
printInventory(Idx, [Slot | SRest], [Item | IRest]) :-
    ( Item = pokeball ->
        format('~w. Slot ~w: Pokeball (Kosong)~n', [Idx, Slot])
    ; currentPokemonLoaded(Item, Species) ->
        format('~w. Slot ~w: Pokeball (Terisi - ~w)~n', [Idx, Slot, Species])
    ; item(Item) ->
        format('~w. Slot ~w: Item - ~w~n', [Idx, Slot, Item])
    ; format('~w. Slot ~w: [Tidak dikenali]~n', [Idx, Slot])
    ),
    NextIdx is Idx + 1,
    printInventory(NextIdx, SRest, IRest).

% -----------------------------
% BATTLE LOGIC
% -----------------------------

attack :-
    currentPokemonOut(Attacker),
    currentOpponent(Defender),
    damage(Attacker, Defender, attack, Dmg),
    format('~w menyerang ~w!~n', [Attacker, Defender]),
    format('Damage: ~w~n', [Dmg]),
    applyDamage(Defender, Dmg).

defend :-
    currentPokemonOut(Pokemon),
    retractall(pokemonCurrentStatus(Pokemon, _)),
    assertz(pokemonCurrentStatus(Pokemon, defend)),
    format('~w dalam posisi bertahan! Defense naik 30%% untuk 1 turn.~n', [Pokemon]).

damage(P1, P2, attack, FinalDamage) :-
    pokemonCurrentStats(P1, _, Atk, _),
    pokemonCurrentStats(P2, _, _, Def),
    pokemonPartyType(P1, TypeAtk),
    pokemonPartyType(P2, TypeDef),
    (typeEffectiveness(TypeAtk, TypeDef, Mod) -> true ; Mod = 1),
    Base is (Atk / Def) * (1/5),
    RawDamage is Base * Mod,
    round(RawDamage, FinalDamage).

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

pokemonPartyType(Pokemon, Type) :-
    playerParty(Pokemon, Species),
    pokemonType(Species, Type).

applyDamage(Pokemon, Dmg) :-
    pokemonCurrentHP(Pokemon, HP),
    NewHP is max(0, HP - Dmg),
    retractall(pokemonCurrentHP(Pokemon, _)),
    assertz(pokemonCurrentHP(Pokemon, NewHP)),
    format('HP ~w sekarang: ~w~n', [Pokemon, NewHP]).