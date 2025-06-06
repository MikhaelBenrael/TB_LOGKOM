:- include('static-facts.pl').
:- include('dynamic-facts.pl').
:- include('general-tools.pl').
:- include('core-logic.pl').
:- include('map.pl').

% === FAKTA DINAMIS ===
:- dynamic(player/1).
:- dynamic(currentTurn/1).
:- dynamic(playerCoord/2).
:- dynamic(mapCell/3).
:- dynamic(grassInfo/5).
:- dynamic(commonstaticencounter/4).
:- dynamic(currentOpponent/1).
:- dynamic(opponentLevel/1).

% === FAKTA STATIS ===
mapSize(8, 8).
item(pokeball).

% === VALIDASI STARTER ===
validateStarterChoice(1, charmander) :- !.
validateStarterChoice(2, squirtle) :- !.
validateStarterChoice(3, pidgey) :- !.
validateStarterChoice(_, _) :-
    write('Pilihan tidak valid. Masukkan angka 1 sampai 3.'), nl, fail.

% === ENCOUNTER MENU ===
encounterMenu(Species) :-
    nl,
    write('Apa yang ingin kamu lakukan?'), nl,
    write('1. Attack'), nl,
    write('2. Tangkap'), nl,
    write('3. Kabur'), nl,
    repeat,
    write('Masukkan pilihan (1-3): '),
    read(Choice),
    handleEncounterChoice(Choice, Species), !.

handleEncounterChoice(1, Species) :-
    format('Kamu memilih untuk bertarung dengan ~w!~n', [Species]),
    % Tambahkan sistem battle di sini nanti
    true.

handleEncounterChoice(2, Species) :-
    format('Kamu mencoba menangkap ~w...~n', [Species]),
    % Tambahkan sistem tangkap di sini nanti
    true.

handleEncounterChoice(3, _) :-
    write('Kamu berhasil kabur!~n'),
    retractall(currentOpponent(_)),
    retractall(opponentLevel(_)).

handleEncounterChoice(_, Species) :-
    write('Pilihan tidak valid.'), nl,
    encounterMenu(Species).

% === START GAME ===
% === START GAME ===
startGame :-
    write('Selamat Datang di game Pokemon buatan KalahCepat!'), nl,
    write('Masukkan nama pemainmu (gunakan titik di akhir): '), nl,
    read(Name),
    asserta(player(Name)),

    write('Sebelum mulai, pilih dua starter Pokemon-mu.'), nl, nl,
    write('1. Charmander (Fire)'), nl,
    write('2. Squirtle (Water)'), nl,
    write('3. Pidgey (Flying)'), nl, nl,

    repeat,
    write('Choose your first starter (1-3): '),
    read(Choice1),
    validateStarterChoice(Choice1, Starter1), !,

    repeat,
    write('Choose your second starter (1-3): '),
    read(Choice2),
    validateStarterChoice(Choice2, Starter2), !,

    generatePokemon(Starter1, 5, ID1),
    generatePokemon(Starter2, 5, ID2),
    assertz(playerParty(ID1, Starter1)),
    assertz(playerParty(ID2, Starter2)),
    assertz(currentPokemonOut(ID1)),

    maxInventorySlots(Max),
    initiateInventory(Max),
    insertToInventory(pokeball, 20),

    assertz(currentTurn(20)),
    setupMap,

    nl, write('Game started successfully!'), nl,
    format('Your starters: ~w (~w) and ~w (~w)~n', [Starter1, ID1, Starter2, ID2]),
    write('You have 20 moves to defeat the final boss!'), nl,
    write('Gunakan command seperti "move(Direction).", "showMap.", dan lainnya untuk bermain.'), nl.

% === MOVE RULE ===
directionDelta(up, 0, -1).
directionDelta(down, 0, 1).
directionDelta(left, -1, 0).
directionDelta(right, 1, 0).

% === MOVE RULE ===
move(Direction) :-
    currentTurn(T), T > 0,
    playerCoord(X, Y),
    directionDelta(Direction, DX, DY),
    NX is X + DX, NY is Y + DY,
    mapSize(MaxX, MaxY),
    NX >= 0, NX < MaxX, NY >= 0, NY < MaxY,
    % Update player position
    retract(mapCell(X, Y, player)),
    assertz(mapCell(X, Y, empty)),
    retract(mapCell(NX, NY, Target)),
    assertz(mapCell(NX, NY, player)),
    retract(playerCoord(X, Y)),
    assertz(playerCoord(NX, NY)),
    % Update turn count
    retract(currentTurn(T)),
    T1 is T - 1, 
    assertz(currentTurn(T1)),
    % Heal party by 20% after moving
    healParty(0.2),
    format('Bergerak ke ~w.~n', [Direction]),
    format('Sisa turn: ~d~n', [T1]),
    format('HP Pokemon dipulihkan sebanyak 20%% dari total max HP masing-masing.~n', []),
    % Handle encounter based on new position
    handleEncounter(NX, NY, Target),
    showMap.

move(_) :-
    write('Gagal bergerak! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!~n').

% === HEAL PARTY ===
healParty(Percent) :-
    findall(Pokemon, playerParty(Pokemon, _), Pokemons),
    healPokemons(Pokemons, Percent).

healPokemons([], _).
healPokemons([P|Rest], Percent) :-
    pokemonCurrentStats(P, MaxHP, _, _),
    pokemonCurrentHP(P, CurrentHP),
    HealAmount is MaxHP * Percent,
    NewHP is min(MaxHP, CurrentHP + HealAmount),
    retract(pokemonCurrentHP(P, _)),
    asserta(pokemonCurrentHP(P, NewHP)),
    healPokemons(Rest, Percent).

% === HANDLE ENCOUNTER ===
handleEncounter(X, Y, grass) :-
    ( grassInfo(X, Y, Species, Rarity, Level) ->
        format('Kamu memasuki semak-semak!~n', []),
        format('Kamu menemukan pokemon dengan rarity ~w!~n', [Rarity]),
        showEncounterOptions(Species, Rarity, Level)
    ; format('Kamu memasuki semak-semak!~nSepertinya tidak ada tanda-tanda kehidupan disini...~n', [])
    ), !.

handleEncounter(X, Y, common) :-
    commonstaticencounter(X, Y, Species, Level),
    pokemonRarity(Species, Rarity),
    format('Kamu bertemu dengan ~w (rarity ~w) level ~d!~n', [Species, Rarity, Level]),
    showEncounterOptions(Species, Rarity, Level), !.

handleEncounter(_, _, pokeCenter) :-
    write('Kamu menemukan Pokemon Center!~n'),
    write('Gunakan command "heal" untuk memulihkan semua Pokemon-mu.~n'), !.

handleEncounter(_, _, _) :- true.

% === SHOW ENCOUNTER OPTIONS ===
showEncounterOptions(Species, Rarity, Level) :-
    asserta(currentOpponent(Species)),
    asserta(opponentLevel(Level)),
    write('Pilih opsi:'), nl,
    write('1. Bertarung'), nl,
    write('2. Tangkap'), nl,
    write('3. Kabur (noob)'), nl,
    repeat,
    write('Masukkan pilihan (1-3): '),
    read(Choice),
    handleEncounterChoice(Choice, Species, Rarity, Level), !.

% === HANDLE ENCOUNTER CHOICE ===
handleEncounterChoice(1, Species, _, Level) :-
    format('Kamu memilih bertarung dengan ~w level ~d!~n', [Species, Level]),
    write('Persiapkan dirimu!~n'),
    write('Pertarungan yang epik baru saja dimulai!~n'),
    battle(Species, Level), !.

handleEncounterChoice(2, Species, Rarity, Level) :-
    format('Kamu mencoba menangkap ~w...~n', [Species]),
    ( playerInventory(_, pokeball) ->
        random(0, 35, RandomBonus),
        rarityCatchRate(Rarity, BaseRate),
        CatchRate is BaseRate + RandomBonus,
        format('Hasil catch rate: ~w~n', [CatchRate]),
        ( CatchRate > 50 ->
            format('Kamu berhasil menangkap ~w!~n', [Species]),
            generatePokemon(Species, Level, NewID),
            assertz(playerParty(NewID, Species)),
            retract(playerInventory(FirstSlot, pokeball)),
            assertz(playerInventory(FirstSlot, empty))
        ; format('Kamu gagal menangkap ~w!~n', [Species]),
          format('Persiapkan dirimu!~n'),
          format('Pertarungan yang epik baru saja dimulai!~n'),
          battle(Species, Level)
        )
    ; write('Kamu tidak memiliki pokeball!~n'),
      write('Pertarungan yang epik baru saja dimulai!~n'),
      battle(Species, Level)
    ), !.

handleEncounterChoice(3, _, _, _) :-
    write('Kamu memilih kabur!~n'),
    write('Skill issue.~n'),
    retractall(currentOpponent(_)),
    retractall(opponentLevel(_)), !.

handleEncounterChoice(_, Species, Rarity, Level) :-
    write('Pilihan tidak valid.~n'),
    showEncounterOptions(Species, Rarity, Level).

% === SHOW MAP ===
showMap :-
    currentTurn(T1),
    format('Move left: ~d~n', [T1]),
    forall(between(0,7,Y),
        (forall(between(0,7,X),
            (mapCell(X, Y, C), cell_symbol(C, S), write(S), write(' '))
        ), nl)
    ).
