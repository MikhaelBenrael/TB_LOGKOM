setupMap :-
    retractall(mapCell(_, _, _)),
    retractall(playerCoord(_, _)),
    forall(between(0,7,Y),
        forall(between(0,7,X),
            assertz(mapCell(X, Y, empty))
        )
    ),
    grassCount(GC), placeRandom(GC, grass),
    commonStaticCount(CSC), placeCommon(CSC),
    commonCount(CC), CGC is CC - CSC, placeRandomOn(grass, CGC, common),
    rareCount(RC), placeRandomOn(grass, RC, rare),
    epicCount(EC), placeRandomOn(grass, EC, epic),
    legendaryCount(LC), placeRandomOn(grass, LC, legendary),
    placePlayer,
    placePokeCenter.

placeRandom(0, _) :- !.
placeRandom(N, Obj) :-
    random(0, 8, X), random(0, 8, Y),
    mapCell(X, Y, empty), !,
    retract(mapCell(X, Y, empty)),
    assertz(mapCell(X, Y, Obj)),
    N1 is N - 1, placeRandom(N1, Obj).
placeRandom(N, Obj) :- placeRandom(N, Obj).

placeRandomOn(_, 0, _) :- !.
placeRandomOn(Type, N, Rarity) :-
    random(0, 8, X), random(0, 8, Y),
    mapCell(X, Y, Type), !,
    randomLevel(Rarity, Level),
    randomPokemon(Rarity, Species),
    assertz(grassInfo(X, Y, Species, Rarity, Level)),
    retract(mapCell(X, Y, Type)),
    assertz(mapCell(X, Y, grass)),
    N1 is N - 1, placeRandomOn(Type, N1, Rarity).
placeRandomOn(Type, N, Rarity) :- placeRandomOn(Type, N, Rarity).

placeCommon(0) :- !.
placeCommon(N) :-
    random(0, 8, X), random(0, 8, Y),
    mapCell(X, Y, empty), !,
    randomPokemon(common, Species),
    randomLevel(common, Level),
    assertz(commonstaticencounter(X, Y, Species, Level)),
    retract(mapCell(X, Y, empty)),
    assertz(mapCell(X, Y, common)),
    N1 is N - 1, placeCommon(N1).
placeCommon(N) :- placeCommon(N).

placePlayer :-
    random(0,8,X), random(0,8,Y),
    mapCell(X, Y, empty), !,
    retract(mapCell(X, Y, empty)),
    assertz(mapCell(X, Y, player)),
    assertz(playerCoord(X, Y)).

placePlayer :- placePlayer.

placePokeCenter :-
    random(0,8,X), random(0,8,Y),
    mapCell(X, Y, empty), !,
    retract(mapCell(X, Y, empty)),
    assertz(mapCell(X, Y, pokeCenter)).

placePokeCenter :- placePokeCenter.

% === RANDOMIZATION HELPERS ===
randomLevel(Rarity, Level) :-
    (Rarity = legendary -> random(15, 17, Level) ; random(3, 11, Level)).

randomPokemon(Rarity, Species) :-
    findall(S, pokemonRarity(S, Rarity), List),
    length(List, Len),
    random(0, Len, Index),
    nth0(Index, List, Species).
