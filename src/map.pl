:- dynamic([
    playerCoord/2,
    currentTurn/1,
    mapCell/3
]).

/* biar ga error dulu ya*/
mapCell(dummy, dummy, dummy).
playerCoord(dummy, dummy).
currentTurn(dummy).

/* Simbol peta */
cell_symbol(kosong, '.').
cell_symbol(rumput, '#').
cell_symbol(player, 'P').
cell_symbol(common, 'C').

/* Jumlah objek peta */
grassCount(32).
commonCount(10).
rareCount(5).
epicCount(3).
legendaryCount(1).

/* Setup map awal: inisialisasi semuanya acak*/
setupMap :-
    /* Bersihkan data map lama */
    retractall(mapCell(_, _, _)),
    /* Set semua petak jadi empty */
    forall(between(0,7,Y),
        forall(between(0,7,X),
            asserta(mapCell(X, Y, kosong))
        )
    ),

    /* Masukin rumput, common, rare, epic, legendary di petak rumput (hidden) */
    grassCount(GC), placeRandom(GC, rumput),
    commonCount(CC), placeRandomOnType(CC, common, kosong),
    rareCount(RC), placeRandomOnType(RC, hidden, rumput),
    epicCount(EC), placeRandomOnType(EC, hidden, rumput),
    legendaryCount(LC), placeRandomOnType(LC, hidden, rumput),

    /* Tempatkan player secara acak di petak kosong */
    placePlayer.

/* Menempatkan N objek Obj secara acak pada cell yang kosong (empty) */
placeRandom(0, _) :- !.
placeRandom(N, Obj) :-
    random(0, 8, X),
    random(0, 8, Y),
    mapCell(X, Y, kosong),
    !,
    retract(mapCell(X, Y, kosong)),
    asserta(mapCell(X, Y, Obj)),
    N1 is N - 1,
    placeRandom(N1, Obj).
placeRandom(N, Obj) :- placeRandom(N, Obj). 

/* Menempatkan objek secara random sesuai tipenya */
placeRandomOnType(0, _, _) :- !.
placeRandomOnType(N, Obj, TargetType) :-
    random(0, 8, X),
    random(0, 8, Y),
    mapCell(X, Y, TargetType),
    !,
    retract(mapCell(X, Y, TargetType)),
    asserta(mapCell(X, Y, Obj)),
    N1 is N - 1,
    placeRandomOnType(N1, Obj, TargetType).
placeRandomOnType(N, Obj, TargetType) :-
    placeRandomOnType(N, Obj, TargetType). 

/* Tempatkan player di petak kosong secara acak */
placePlayer :-
    random(0, 8, X),
    random(0, 8, Y),
    mapCell(X, Y, kosong),
    !,
    retract(mapCell(X, Y, kosong)),
    asserta(mapCell(X, Y, player)),
    retractall(playerCoord(_, _)),
    asserta(playerCoord(X, Y)).

printMap :-
    forall(between(0,7,Y),
        (forall(between(0,7,X),
            (mapCell(X,Y,CellType),
             cell_symbol(CellType, Sym),
             write(Sym), write(' ')
            )
         ),
         nl
        )
    ).
