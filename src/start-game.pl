startGame :-
    % Display welcome message
    write('Welcome to Pokemon Prolog!'), nl,
    write('Please choose your starter Pokemon.'), nl, nl,

    % Display starter options
    write('Available starters:'), nl,
    write('1. Charmander (Fire)'), nl,
    write('2. Squirtle (Water)'), nl,
    write('3. Pidgey (Flying)'), nl, nl,

    % Get first starter choice
    repeat,
    write('Choose your first starter (1-3): '),
    read(Choice1),
    validateStarterChoice(Choice1, Starter1), !,

    % Get second starter choice
    repeat,
    write('Choose your second starter (1-3): '),
    read(Choice2),
    validateStarterChoice(Choice2, Starter2), !,

    % Generate initial player coordinates (0-7)
    random(0, 8, X),
    random(0, 8, Y),
    asserta(playerCoord(X, Y)),

    % Initialize inventory
    makeList(20, pokeball, Pokeballs),
    makeList(20, empty, PokemonSlots),
    asserta(playerInventory(Pokeballs, PokemonSlots)),

    % Add starters
    asserta(playerParty(p1, Starter1)),
    asserta(playerParty(p2, Starter2)),
    asserta(partyList([p1, p2])),

    initPokemon(p1, Starter1),
    initPokemon(p2, Starter2),

    % Set active Pokémon and turn
    asserta(currentPokemonOut(p1)),
    asserta(currentTurn(20)),

    % Setup map
    setupMap,

    % Done
    nl, write('Game started successfully!'), nl,
    write('Your starters: '), write(Starter1), write(' and '), write(Starter2), nl,
    write('You have 20 moves to defeat the final boss!'), nl, nl.

% Validasi pilihan starter
validateStarterChoice(1, charmander) :- !.
validateStarterChoice(2, squirtle) :- !.
validateStarterChoice(3, pidgey) :- !.
validateStarterChoice(_, _) :-
    write('Invalid choice. Please enter 1, 2, or 3.'), nl, fail.
