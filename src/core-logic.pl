% === FAKTA STATIS === 
:- include('static-facts').


% === FAKTA DINAMIS ===
:- include('dynamic-facts').

% === IMPLEMENTASI RULES ===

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

list_inventory([]).
list_inventory([H|T]) :-
    write('- '), write(H), nl,
    list_inventory(T).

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

switch(IdxParty, IdxBag) :-
    getPartyList(Party),
    getInventoryList(Bag),
    nth0(IdxParty, Party, Old),
    nth0(IdxBag, Bag, New),
    replace_nth(Party, IdxParty, New, NewParty),
    replace_nth(Bag, IdxBag, Old, NewBag),
    setPartyList(NewParty),
    setInventoryList(NewBag),
    format('Menukar ~w dengan ~w.~n', [Old, New]).

% --- HELPER: replace_nth ---
replace_nth([_|T], 0, X, [X|T]).
replace_nth([H|T], I, X, [H|R]) :-
    I > 0, I1 is I - 1,
    replace_nth(T, I1, X, R).

% --- HELPER: party & inventory as list ---
:- dynamic(partyList/1).
:- dynamic(inventoryList/1).

getPartyList(L) :- partyList(L).
setPartyList(L) :- retractall(partyList(_)), assertz(partyList(L)).
getInventoryList(L) :- inventoryList(L).
setInventoryList(L) :- retractall(inventoryList(_)), assertz(inventoryList(L)).

% --- HELPER ---
pokemonPartyType(Pokemon, Type) :-
    playerParty(Pokemon, Species),
    pokemonType(Species, Type).

% --- HELPER ---
applyDamage(Pokemon, Dmg) :-
    pokemonCurrentHP(Pokemon, HP),
    NewHP is max(0, HP - Dmg),
    retractall(pokemonCurrentHP(Pokemon, _)),
    assertz(pokemonCurrentHP(Pokemon, NewHP)),
    format('HP ~w sekarang: ~w~n', [Pokemon, NewHP]).