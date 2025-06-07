% === VALIDASI STARTER ===
validateStarterChoice(1, charmander) :- !.
validateStarterChoice(2, squirtle) :- !.
validateStarterChoice(3, pidgey) :- !.
validateStarterChoice(_, _) :-
    write('Pilihan tidak valid. Masukkan angka 1 sampai 3.'), nl, fail.

startGame :-
    playingGame(_),
    format('Game sudah dimulai!~n', []), !.

startGame :-
    retractall(player(_)),
    retractall(playerInBattle(_)),
    retractall(playerParty(_)),
    retractall(currentPokemonOut(_)),
    retractall(currentTurn(_)),
    retractall(playerCoord(_, _)),
    retractall(playerInventory(_, _)),
    retractall(currentOpponent(_)),
    retractall(opponentLevel(_)),
    retractall(mapCell(_, _, _)),
    retractall(currentPokemonLoaded(_, _)),
    retractall(pokemonCurrentLevel(_, _, _)),
    retractall(pokemonCurrentStats(_, _, _, _)),
    retractall(pokemonCurrentHP(_, _)),
    retractall(pokemonCurrentSkills(_, _, _)),
    retractall(pokemonCurrentSkillCooldown(_, _, _, _)),
    retractall(bossActionPatternMemory(_)),
    retractall(grassInfo(_, _, _, _, _)),
    retractall(commonstaticencounter(_, _, _, _)),
    retractall(currentPokemonId(_)),

    % Introduction
    write('Selamat Datang di game Pokemon buatan KalahCepat!'), nl,
    write('Masukkan nama pemainmu (gunakan titik di akhir): '), nl,
    read(Name),
    asserta(player(Name)),
    asserta(playingGame(Name)),

    % Starter selection
    write('Sebelum mulai, pilih dua starter Pokemon-mu.'), nl, nl,
    write('1. Charmander (Fire)'), nl,
    write('2. Squirtle (Water)'), nl,
    write('3. Pidgey (Flying)'), nl, nl,

    % First starter selection with validation
    repeat,
    write('Choose your first starter (1-3): '),
    read(Choice1),
    validateStarterChoice(Choice1, Starter1),
    !, 

    % Second starter selection with validation
    repeat,
    write('Choose your second starter (1-3): '),
    read(Choice2),
    validateStarterChoice(Choice2, Starter2),
    !, 

    % Initialize game state
    generatePokemon(Starter1, 1, ID1),
    generatePokemon(Starter2, 1, ID2),
    assertz(playerParty(ID1)),
    assertz(playerParty(ID2)),

    % Initialize inventory
    maxInventorySlots(Max),
    initiateInventory(Max),
    insertToInventory(pokeball, 20),

    % Initialize game mechanics
    assertz(currentTurn(20)),
    setupMap,
    assertz(healUsed(0)),

    % Success message
    nl, write('Game started successfully!'), nl,
    format('Your starters: ~w and ~w ~n', [Starter1, Starter2]),
    write('You have 20 moves to defeat the final boss!'), nl,
    write('Gunakan command seperti "move(Direction).", "showMap.", dan lainnya untuk bermain.'), nl.
    
% === MOVE RULE ===
directionDelta(up, 0, -1).
directionDelta(down, 0, 1).
directionDelta(left, -1, 0).
directionDelta(right, 1, 0).

% === MOVE RULE ===
move(Direction) :-
    checkNotInBattle,
    checkInGame,
    currentTurn(T), T > 0,
    playerCoord(X, Y),
    directionDelta(Direction, DX, DY),
    NX is X + DX, NY is Y + DY,
    mapSize(MaxX, MaxY),
    NX >= 0, NX < MaxX, NY >= 0, NY < MaxY,
    % Update player position
    retract(mapCell(X, Y, player)),
    (mapCell(X, Y, pokeCenter); assertz(mapCell(X, Y, empty))),
    retract(mapCell(NX, NY, Target)),
    ((Target = pokeCenter, assertz(mapCell(NX, NY, pokeCenter))); true),
    asserta(mapCell(NX, NY, player)),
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
    ( T1 =< 0 ->
        write('Turn habis! Saatnya melawan Mewtwo!'), nl,
        initiateBossFight
    ; handleEncounter(NX, NY, Target)
    ), !.

move(_) :-
    format('Gagal bergerak! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!~n', []).

% === HEAL PARTY ===
healParty(Percent) :-
    findall(Pokemon, playerParty(Pokemon), Pokemons),
    healPokemons(Pokemons, Percent).

healPokemons([], _).
healPokemons([P|Rest], Percent) :-
    pokemonCurrentStats(P, MaxHP, _, _),
    pokemonCurrentHP(P, CurrentHP),
    HealAmount is ceiling(MaxHP * Percent),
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
    format('Kamu menemukan Pokemon Center!~n',[]),
    format('Gunakan command "heal" untuk memulihkan semua Pokemon-mu.~n',[]), !.

handleEncounter(_, _, _) :- true.

% === SHOW ENCOUNTER OPTIONS ===
showEncounterOptions(Species, Rarity, Level) :-
    asserta(currentOpponent(Species)),
    asserta(opponentLevel(Level)),
    write('Pilih opsi:'), nl,
    write('1. Bertarung'), nl,
    write('2. Tangkap'), nl,
    write('3. Kabur (noob)'), nl,
    get_valid_choice(Choice),
    handleEncounterChoice(Choice, Species, Rarity, Level), !.

get_valid_choice(Choice) :-
    repeat,
    write('Masukkan pilihan (1-3): '),
    read(Choice),
    validate_choice(Choice),
    !.  % Cut to commit to this choice once valid

validate_choice(1).
validate_choice(2).
validate_choice(3).
validate_choice(_) :-
    write('Pilihan tidak valid. Masukkan angka 1 sampai 3.'), nl,
    fail.

% === HANDLE ENCOUNTER CHOICE ===
handleEncounterChoice(1, Species, _, Level) :-
    format('Kamu memilih bertarung dengan ~w level ~d!~n', [Species, Level]),
    battle(Species, Level), !.

handleEncounterChoice(2, Species, Rarity, Level) :-
    capitalizeFirstLetter(Species, PokemonName),
    format('Kamu mencoba menangkap ~w liar...~n', [PokemonName]),
    ( playerInventory(_, pokeball) ->
        random(0, 35, RandomBonus),
        rarityCatchRate(Rarity, BaseRate),
        CatchRate is BaseRate + RandomBonus,
        format('Hasil catch rate: ~w~n', [CatchRate]),
        ( CatchRate > 50 ->
            generatePokemon(Species, Level, NewID),
            catchPokemon(NewID)
        ; format('Kamu gagal menangkap ~w liar!~n', [PokemonName]),
          removeFromInventory(pokeball, 1),
          battle(Species, Level)
        )
    ; format('Kamu tidak memiliki pokeball!~n', []),
      battle(Species, Level)
    ), !.

handleEncounterChoice(3, _, _, _) :-
    format('Kamu memilih kabur!~n',[]),
    format('Skill issue.~n',[]),
    !.

handleEncounterChoice(_, Species, Rarity, Level) :-
    format('Pilihan tidak valid.~n'),
    showEncounterOptions(Species, Rarity, Level).

catchPokemon(Pokemon) :-
    playerInventory(_, pokeball),
    currentPokemonLoaded(Pokemon, Species),
    capitalizeFirstLetter(Species, PokemonName),
    format('Kamu berhasil menangkap ~w liar!~n', [PokemonName]),
    findall(X, playerParty(X), PartyList),
    length(PartyList, PartyAmount),
    (
        (PartyAmount == 4, 
            insertPokemonToInventory(Pokemon),
            format('~w telah dimasukan ke dalam Inventory!~n', [PokemonName])
        )
        ;
        (
            assertz(playerParty(Pokemon)),
            format('~w telah dimasukan ke dalam Party!~n', [PokemonName])
        )
    ),
    removeFromInventory(pokeball, 1), !.

catchPokemon(Pokemon) :-
    format('Kamu tidak memiliki pokeball!~n', []),
    currentPokemonLoaded(Pokemon, Species),
    capitalizeFirstLetter(Species, PokemonName),
    format('~w liar berhasil kabur!~n',[PokemonName]), 
    removePokemonData(Pokemon), !.
    

% === SHOW MAP ===
showMap :-
    checkNotInBattle,
    checkInGame,
    currentTurn(T1),
    format('Move left: ~d~n', [T1]),
    forall(between(0,7,Y),
        (forall(between(0,7,X),
            (mapCell(X, Y, C), cell_symbol(C, S), write(S), write(' '))
        ), nl)
    ), !.

gameEnd :-
    format('Anda kembali ke rumah kecewa tidak dapat menjadi master Pokemon...~n', []),
    retractall(playingGame(_)), !.

checkInGame :-
    playingGame(_), !.
checkInGame :-
    write('Game belum dimulai. Gunakan startGame. untuk memulai!'), nl,
    fail.
