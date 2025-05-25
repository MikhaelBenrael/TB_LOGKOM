% === FAKTA STATIS === 

% Daftar Spesies Pokemon
pokemon(charmander).
pokemon(squirtle).
pokemon(pidgey).
pokemon(charmeleon).
pokemon(wartortle).
pokemon(pikachu).
pokemon(geodude).
pokemon(snorlax).
pokemon(articuno).

% Daftar Tipe Pokemon
pokemonType(charmander, fire).
pokemonType(squirtle, water).
pokemonType(pidgey, flying).
pokemonType(charmeleon, fire).
pokemonType(wartortle, water).
pokemonType(pikachu, electric).
pokemonType(geodude, rock).
pokemonType(snorlax, normal).
pokemonType(articuno, ice).

% Statistik Dasar Pokemon (HP, ATK, DEF)
pokemonBaseStats(charmander, 35, 15, 10).
pokemonBaseStats(squirtle, 40, 12, 15).
pokemonBaseStats(pidgey, 30, 14, 10).
pokemonBaseStats(charmeleon, 45, 20, 15).  
pokemonBaseStats(wartortle, 50, 15, 20).   
pokemonBaseStats(pikachu, 30, 16, 10).
pokemonBaseStats(geodude, 30, 20, 25).
pokemonBaseStats(snorlax, 70, 30, 20).
pokemonBaseStats(articuno, 60, 28, 35).

% Catch Rare Berdasarkan Rarity
rarityCatchRate(common, 40).
rarityCatchRate(rare, 30).
rarityCatchRate(epic, 25).
rarityCatchRate(legendary, 20).

% Efektivitas Tipe
% Format: typeEffectiveness(TypeAttack, TypeTarget, Modifier).
typeEffectiveness(fire, water, 0.5).
typeEffectiveness(fire, ice, 1.5).
typeEffectiveness(fire, rock, 0.5).
typeEffectiveness(water, fire, 1.5).
typeEffectiveness(water, rock, 1.5).
typeEffectiveness(water, electric, 0.5).
typeEffectiveness(electric, water, 1.5).
typeEffectiveness(electric, flying, 1.5).
typeEffectiveness(electric, rock, 0.5).
typeEffectiveness(flying, electric, 0.5).
typeEffectiveness(flying, rock, 0.5).
typeEffectiveness(flying, ice, 0.5).
typeEffectiveness(rock, fire, 1.5).
typeEffectiveness(rock, flying, 1.5).
typeEffectiveness(rock, ice, 1.5).
typeEffectiveness(rock, water, 0.5).
typeEffectiveness(ice, flying, 1.5).
typeEffectiveness(ice, fire, 0.5).
typeEffectiveness(ice, rock, 0.5).
typeEffectiveness(ice, water, 0.5).
typeEffectiveness(normal, rock, 0.5).

% === FAKTA DINAMIS === 
:- dynamic(playerInventory/1).
:- dynamic(playerParty/2).

% === IMPLEMENTASI RULES ===

showBag :-
    write('Isi tas kamu:'), nl,
    findall(Item, playerInventory(Item), Items),
    ( Items == [] -> write('- Kosong -'), nl ; list_inventory(Items) ), nl.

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
