:- include('map.pl').
% === FAKTA STATIS === 
:- include('static-facts').


% === FAKTA DINAMIS ===
:- include('dynamic-facts').

% === GENERAL TOOLS ===
:- include('general-tools').

startGame :-
    /*Selamat datang*/
    write('Selamat Datang di game Pokemon buatan KalahCepat!'), nl,
    write('Sebelum mulai, boleh kali pilih pokemon startermu.'), nl, nl,

   /*Starter*/
    write('Maap yak baru 3 ini doang:'), nl,
    write('1. Charmander (Fire)'), nl,
    write('2. Squirtle (Water)'), nl,
    write('3. Pidgey (Flying)'), nl, nl,

    /*Pemilihan starter*/
    repeat,
    write('Choose your first starter (1-3): '),
    read(Choice1),
    validateStarterChoice(Choice1, Starter1), !,

    repeat,
    write('Choose your second starter (1-3): '),
    read(Choice2),
    validateStarterChoice(Choice2, Starter2), !,

    /*masukin starter ke party*/
    generatePokemon(Starter1, 1, p1),
    generatePokemon(Starter2, 1, p2),
    assertz(playerParty(player, p1)),
    assertz(playerParty(player, p2)),

    /* Inisialisasi inventory dengan 20 pokeball dan 20 slot kosong untuk pokemon */
    makeList(20, pokeball, Pokeballs),
    makeList(20, empty, PokemonSlots),
    asserta(playerInventory(Pokeballs, PokemonSlots)),
    
    asserta(currentPokemonOut(p1)),
    asserta(currentTurn(20)),

    /*Map*/
    setupMap,

    /* Gas main */
    nl, write('Game started successfully!'), nl,
    write('Your starters: '), write(Starter1), write(' and '), write(Starter2), nl,
    write('You have 20 moves to defeat the final boss!'), nl, nl.

/*Cek pemilihan starter*/
validateStarterChoice(1, charmander) :- !.
validateStarterChoice(2, squirtle) :- !.
validateStarterChoice(3, pidgey) :- !.
validateStarterChoice(_, _) :-
    write('Gausa aneh2, pilih 1 - 3.'), nl, fail.

makeList(0, _, []) :- !.
makeList(N, Elem, [Elem | Tail]) :-
    N > 0,
    N1 is N - 1,
    makeList(N1, Elem, Tail).

