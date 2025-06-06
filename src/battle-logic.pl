battleTurnStart :-
    currentPokemonOut(Pokemon1),
    currentOpponent(Pokemon2),
    findall(X1, pokemonCurrentSkillCooldown(Pokemon1, X1, _), CDList1),
    findall(X2, pokemonCurrentSkillCooldown(Pokemon2, X2, _), CDList2),
    cooldownTickDown(CDList1, Pokemon1),
    cooldownTickDown(CDList2, Pokemon2),
    cooldownClear,
    statusClear,
    startStatusCheck(Pokemon1),
    startStatusCheck(Pokemon2),
    !.

battleTurnEnd :-
    currentPokemonOut(Pokemon1),
    currentOpponent(Pokemon2),
    actionStatusClear,
    statusClear,
    endStatusCheck(Pokemon1),
    endStatusCheck(Pokemon2),
    !.
damage(_, _, _, 10).
battleAction(User, Target, Skill) :- % Skill
    getName(User, UserName),
    
    % === CEK COOLDOWN ===
    (pokemonCurrentSkillCooldown(User, Skill, CD) ->
        format('Skill ~w sedang cooldown selama ~w turn lagi.~n', [Skill, CD]),
        !, fail
    ; true),

    format('~w menggunakan skill ~w!~n', [UserName, Skill]),

    pokemonCurrentHP(Target, TargetHP),
    damage(User, Target, Skill, DamageAmount),
    NewTargetHP is TargetHP - DamageAmount,
    retract(pokemonCurrentHP(Target, _)),
    asserta(pokemonCurrentHP(Target, NewTargetHP)),

    skillCooldown(Skill, CDVal),
    (CDVal > 0 -> asserta(pokemonCurrentSkillCooldown(User, Skill, CDVal)) ; true),

    skillEffect(Skill, Target, User),
    !.


battleAction(User, _, defend) :- % defend
    getName(User, UserName),
    format('~w dalam posisi bertahan!', [UserName]), nl,
    !.


battleTurn(PlayerDecision) :-
    currentPokemonOut(PlayerPokemon),
    currentOpponent(OpponentPokemon),
    opponentAction(OpponentDecision),
    nl,
    battleTurnStart,
    (pokemonCurrentActionStatus(PlayerPokemon, skipTurn);
    (PlayerDecision = defend, battleAction(PlayerPokemon, _, PlayerDecision)); 
    true),
    (pokemonCurrentActionStatus(OpponentPokemon, skipTurn);
    (OpponentDecision = defend, battleAction(OpponentPokemon, _, OpponentDecision)); 
    true),
    (pokemonCurrentActionStatus(PlayerPokemon, skipTurn);
    (PlayerDecision \= defend, battleAction(PlayerPokemon, OpponentPokemon, PlayerDecision)); 
    true),
    (pokemonCurrentActionStatus(OpponentPokemon, skipTurn);
    (OpponentDecision \= defend, battleAction(OpponentPokemon, PlayerPokemon, OpponentDecision)); 
    true),
    battleTurnEnd,
    displayHealthBar,
    displayBattleActions,
    (opponentLoseCheck; 
    (playerLoseCheck; true)),
    !.


playerLoseCheck :-
    currentPokemonOut(Pokemon),
    pokemonCurrentHP(Pokemon, 0),
    findall(X, playerParty(X,_), PartyList),
    pokemonAliveInParty(PartyList, N),
    ((N > 0, autoSwitchOut);
    battleLost), !.

opponentLoseCheck :-
    currentOpponent(Pokemon),
    pokemonCurrentHP(Pokemon, 0),
    battleWon, !.

battleWon :-
    currentOpponent(Opponent),
    getName(Opponent, OppName),
    format('~w dikalahkan!~n', [OppName]),
    ( OppName == 'Mewtwo' ->
        write('SELAMAT! Kamu mengalahkan boss terakhir dan menyelamatkan dunia Pokemon!'), nl,
        halt
    ; currentPokemonOut(PlayerPokemon),
      addExpAfterBattle(PlayerPokemon),
      dropItem,
      exitbattle
    ), !.

battleLost :-
    write('Player sudah kehabisan pokemon sehat di party!'), nl,
    exitbattle,
    gameEnd, !.

skill(SkillSlot) :-
    currentPokemonOut(Pokemon),
    getName(Pokemon, Name),
    pokemonCurrentSkills(Pokemon, Skill1, Skill2),
    (
        (SkillSlot =:= 1 -> SkillChosen = Skill1;
         SkillSlot =:= 2 -> 
            (Skill2 \= none -> SkillChosen = Skill2;
             format('~w belum memiliki skill di slot tersebut!~n', [Name]), !, fail);
         format('Pilihan slot skill tidak valid.~n'), !, fail),
        (pokemonCurrentSkillCooldown(Pokemon, SkillChosen, CD) ->
            format('Skill ~w sedang cooldown selama ~w turn lagi. Silakan pilih aksi lain.~n', [SkillChosen, CD]),
            !, fail
        ;
            battleTurn(SkillChosen)
        )
    ), !.

autoSwitchOut :-
    currentPokemonOut(Pokemon1),
    currentPokemonLoaded(Pokemon1, Species1),
    retract(playerParty(Pokemon1, Species1)),
    retract(currentPokemonOut(Pokemon1)),
    findall(X, playerParty(X, _), [Pokemon2|_]),
    asserta(currentPokemonOut(Pokemon2)),
    assertz(playerParty(Pokemon1, Species1)), !.

pokemonAliveInParty([], 0) :- !.
pokemonAliveInParty([F|L], N) :-
    pokemonAliveInParty(L, Next),
    ((pokemonCurrentHP(F, 0), N is Next);
    (N is Next + 1)), !.

battle :-
    asserta(playerInBattle(player)),
    pokemonCurrentStats(Pokemon, _, Atk, Def),
    asserta(pokemonBattlingStats(Pokemon, Atk, Def)), !.

exitbattle :-
    retract(playerInBattle(player)),
    retractall(currentPokemonOut(_)),
    retractall(currentOpponent(_)),
    (retractall(pokemonCurrentStatus(_,_,_)); true),
    retractall(pokemonBattlingStats(_,_,_)),
    !.

% === ITEM DROP ===

dropItem :-
    findall(Item, item(Item), ItemList),
    tryDropItems(ItemList).

tryDropItems([]).
tryDropItems([Item|Rest]) :-
    itemDropRate(Item, Rate),
    random(0, 100, Rand),
    ( Rand < Rate ->
        format('Kamu mendapatkan item: ~w!~n', [Item]),
        insertToInventory(Item, 1)
    ; true),
    tryDropItems(Rest).