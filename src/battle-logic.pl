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

damage(Attacker, Opponent, Attack, FinalDamage) :-
    pokemonCurrentStats(Attacker, _, Atk, _),
    pokemonCurrentStats(Opponent, _, _, Def),
    getName(Attacker, AttackerName),
    getName(Opponent, OpponentName),
    ( (isSkill(Attack) -> 
        skillStrength(Attack, Strength), 
        Mod1 is Strength // 5,
        skillType(Attack, SkillType),
        currentPokemonLoaded(Opponent, OpponentSpecies),
        pokemonType(OpponentSpecies, OpponentType),
        typeEffectiveness(SkillType, OpponentType, Mod2))
    ;   
        (Mod1 is 1,
        Mod2 is 1)
    ),
    ((Mod2 == 1.5, format('Serangan ~w super-efektif terhadap ~w!', [AttackerName, OpponentName]));
    (Mod2 == 0.5, format('Serangan ~w tidak terlalu efektif terhadap ~w', [AttackerName, OpponentName]));
    true),
    ( pokemonCurrentActionStatus(Opponent, defending) ->
        format('~w menahan sebagian serangan dari ~w~n', [OpponentName, AttackerName]),
        Mod3 is 2/3
    ; 
        Mod3 is 1
    ),
    FinalDamage is ceiling((Atk / (Def * (1/5))) * Mod1 * Mod2 *Mod3),
    !.

applyDamage(Pokemon, Dmg) :-
    pokemonCurrentHP(Pokemon, HP),
    NewHP is max(0, HP - Dmg),
    retractall(pokemonCurrentHP(Pokemon, _)),
    assertz(pokemonCurrentHP(Pokemon, NewHP)),
    !.

battleAction(User, Target, attack) :- % attack
    getName(User, UserName),
    getName(Target, TargetName),
    format('~w menyerang ~w!', [UserName, TargetName]), nl,
    damage(User, Target, attack, DamageAmount),
    applyDamage(Target, DamageAmount),
    !.


battleAction(User, _, defend) :- % defend
    getName(User, UserName),
    format('~w dalam posisi bertahan!', [UserName]), nl,
    asserta(pokemonCurrentActionStatus(User, defending)),
    !.

battleAction(User, Target, Skill) :- % Skill
    getName(User, UserName),
    format('~w menggunakan skill ~w!~n', [UserName, Skill]),
    damage(User, Target, Skill, DamageAmount),
    applyDamage(Target, DamageAmount),
    skillCooldown(Skill, CDVal),
    (CDVal > 0 -> asserta(pokemonCurrentSkillCooldown(User, Skill, CDVal)) ; true),
    skillEffect(Skill, Target, User),
    !.


battleTurn(PlayerDecision) :-
    currentPokemonOut(PlayerPokemon),
    currentOpponent(OpponentPokemon),
    opponentAction(OpponentDecision),
    nl,
    battleTurnStart,
    (pokemonCurrentActionStatus(PlayerPokemon, skipTurn);
    (PlayerDecision = defend, battleAction(PlayerPokemon, _, PlayerDecision), nl); 
    true),
    (pokemonCurrentActionStatus(OpponentPokemon, skipTurn);
    (OpponentDecision = defend, battleAction(OpponentPokemon, _, OpponentDecision), nl); 
    true),
    (pokemonCurrentActionStatus(PlayerPokemon, skipTurn);
    (PlayerDecision \= defend, battleAction(PlayerPokemon, OpponentPokemon, PlayerDecision), nl); 
    true),
    ((pokemonCurrentActionStatus(OpponentPokemon, skipTurn));
    (OpponentDecision \= defend, pokemonCurrentHP(OpponentPokemon, OppHP), OppHP > 0, 
    battleAction(OpponentPokemon, PlayerPokemon, OpponentDecision), nl); 
    true),
    battleTurnEnd,
    displayHealthBar,
    (opponentLoseCheck; playerLoseCheck; true),
    ((playerInBattle(_), displayBattleActions); true),
    !.


playerLoseCheck :-
    currentPokemonOut(Pokemon),
    pokemonCurrentHP(Pokemon, HP),
    HP =< 0,
    getName(Pokemon, Name),
    format('~w tidak bisa bertarung lagi!~n', [Name]),
    findall(X, playerParty(X), PartyList),
    pokemonAliveInParty(PartyList, N),
    ((N > 0, autoSwitchOut);
    battleLost), !.

opponentLoseCheck :-
    currentPokemonOut(Pokemon1),
    getName(Pokemon1, Name1),
    currentOpponent(Pokemon),
    pokemonCurrentHP(Pokemon, 0),
    getName(Pokemon, Name),
    format('~w telah mengalahkan ~w!~n', [Name1, Name]),
    battleWon, !.

battleWon :-
    ( (currentTurn(21) ->
        write('SELAMAT! Kamu mengalahkan boss terakhir dan menyelamatkan dunia Pokemon!'), nl,
        halt)
    ; (currentPokemonOut(PlayerPokemon),
      addExpAfterBattle(PlayerPokemon),
      (dropItem; true),
      currentOpponent(Opponent),
      catchPokemon(Opponent),
      exitbattle)
    ), !.

battleLost :-
    write('Player sudah kehabisan pokemon sehat di party!'), nl,
    write('Player melarikan diri...'), nl,
    exitbattle,
    ((bossActionPatternMemory(_), gameEnd); true),
    !.


attack :-
    battleTurn(attack).

defend :-
    battleTurn(defend).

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
    getName(Pokemon1, Name1),
    currentPokemonLoaded(Pokemon1, _),
    retract(playerParty(Pokemon1)),
    retract(currentPokemonOut(Pokemon1)),
    findall(X, playerParty(X), [Pokemon2|_]),
    getName(Pokemon2, Name2),
    asserta(currentPokemonOut(Pokemon2)),
    assertz(playerParty(Pokemon1)), 
    format('~w menggantikan posisi ~w!~n', [Name2, Name1]),!.

pokemonAliveInParty([], 0) :- !.
pokemonAliveInParty([F|L], N) :-
    pokemonAliveInParty(L, Next),
    ((pokemonCurrentHP(F, 0), N is Next);
    (N is Next + 1)), !.

checkNotInBattle :-
    playerInBattle(_),
    write('Kamu sedang dalam pertempuran! Selesaikan dulu pertempuranmu.'), nl,
    !, fail.
checkNotInBattle.

battle(Species, Level) :-
    format('Persiapkan dirimu!~n', []),
    format('Pertarungan yang epik baru saja dimulai!~n', []),
    generatePokemon(Species, Level, Opponent),
    asserta(currentOpponent(Opponent)),
    player(Player),
    asserta(playerInBattle(Player)),
    findall(X, playerParty(X), [FirstSlot|_]),
    asserta(currentPokemonOut(FirstSlot)),
    pokemonCurrentStats(FirstSlot, _, AtkP, DefP),
    pokemonCurrentStats(Opponent, _, AtkO, DefO),
    asserta(pokemonBattlingStats(FirstSlot, AtkP, DefP)),
    asserta(pokemonBattlingStats(Opponent, AtkO, DefO)), 
    displayHealthBar, nl,
    displayBattleActions, !.

exitbattle :-
    retract(playerInBattle(_)),
    retractall(currentPokemonOut(_)),
    retractall(currentOpponent(_)),
    (retractall(pokemonCurrentStatus(_,_,_)); true),
    retractall(pokemonBattlingStats(_,_,_)),
    !.

% === ITEM DROP ===

dropItem :-
    findall(Item, item(Item), ItemList),
    tryDropItems(ItemList), !.

tryDropItems([]) :- !.
tryDropItems([Item|Rest]) :-
    itemDropRate(Item, Rate),
    random(0, 100, Rand),
    Rand < Rate,
    format('Kamu mendapatkan item: ~w!~n', [Item]),
    insertToInventory(Item, 1),
    tryDropItems(Rest), !.
tryDropItems([_|Rest]) :- tryDropItems(Rest), !.
