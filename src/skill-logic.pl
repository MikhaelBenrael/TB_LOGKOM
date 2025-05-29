% === FAKTA STATIS === 
:- include('static-facts').


% === FAKTA DINAMIS ===
:- include('dynamic-facts').

% === IMPLEMENTASI RULES ===

skillEffect(ember, Target, _) :-
    \+ (pokemonCurrentStatus(Target, burn, _)),
    asserta(pokemonCurrentStatus(Target, burn, 2)), !.

skillEffect(fireSpin, Target, _) :-
    \+ (pokemonCurrentStatus(Target, fireTrapped, _)),
    asserta(pokemonCurrentStatus(Target, fireTrapped, 3)), !.

skillEffect(bubble, Target, _) :-
    \+ (pokemonCurrentStatus(Target, attackDropped, _)),
    asserta(pokemonCurrentStatus(Target, attackDropped, 99999)), 
    pokemonBattlingStats(Target, Atk, Def),
    AtkNew is Atk - 3,
    retract(pokemonBattlingStats(Target, Atk, Def)),
    asserta(pokemonBattlingStats(Target, AtkNew, Def)), !.

skillEffect(thunderShock, Target, _) :-
    \+ (pokemonCurrentStatus(Target, paralyzed, _)),
    asserta(pokemonCurrentStatus(Target, paralyzed, 99999)), !.

skillEffect(rest, _, User) :-
    pokemonCurrentStats(User, MaxHP, _, _),
    pokemonCurrentHP(User, HP),
    RecoveredHP is HP + (0.4*MaxHP),
    retract(pokemonCurrentHP(User, _)),
    asserta(pokemonCurrentHP(User, RecoveredHP)), 
    asserta(pokemonCurrentStatus(User, sleep, 1)), !.

skillEffect(_,_,_).


statusEffect(_, Effected) :-
    pokemonAbility(Effected, magicGuard), !.

statusEffect(burn, Effected) :-
    pokemonCurrentHP(Effected, HP),
    pokemonCurrentStatus(Effected, burn, Timer),
    DamagedHP is HP - 2,
    TimerNow is Timer - 1,
    retract(pokemonCurrentHP(Effected, _)),
    retract(pokemonCurrentStatus(Effected, burn, _)),
    asserta(pokemonCurrentHP(Effected, DamagedHP)),
    asserta(pokemonCurrentStatus(Effected, burn, TimerNow)), !.

statusEffect(sleep, Effected) :-
    pokemonCurrentStatus(Effected, sleep, Timer),
    asserta(pokemonCurrentStatus(Effected, skipTurn, 0)),
    TimerNow is Timer - 1,
    retract(pokemonCurrentStatus(Effected, sleep, _)),
    asserta(pokemonCurrentStatus(Effected, sleep, TimerNow)), !.

statusEffect(paralyzed, Effected) :-
    pokemonCurrentStatus(Effected, paralyzed, _),
    random(1,10,X),
    X =< 2,
    asserta(pokemonCurrentStatus(Effected, skipTurn, 0)), !.

statusEffect(fireTrapped, Effected) :-
    pokemonCurrentHP(Effected, HP),
    pokemonCurrentStatus(Effected, fireTrapped, Timer),
    DamagedHP is HP - 5,
    TimerNow is Timer - 1,
    retract(pokemonCurrentHP(Effected, _)),
    retract(pokemonCurrentStatus(Effected, fireTrapped, _)),
    asserta(pokemonCurrentHP(Effected, DamagedHP)),
    asserta(pokemonCurrentStatus(Effected, fireTrapped, TimerNow)), !.

realStatusCheck(Pokemon) :-
    (statusEffect(burn, Pokemon,_); true),
    (statusEffect(paralyzed, Pokemon,_); true),
    (statusEffect(fireTrapped, Pokemon, _); true),
    (statusEffect(sleep, Pokemon, _); true), !.

statusClear :-
    retractall(pokemonCurrentStatus(_,_,0)), !.

skillAttack(User, Target, Skill) :-
    pokemonCurrentHP(Target, TargetHP),
    damage(User, Target, Skill, DamageAmount),
    NewTargetHP is TargetHP - DamageAmount,
    retract(pokemonCurrentHP(Target, _)),
    asserta(pokemonCurrentHP(Target, NewTargetHP)),
    skillEffect(Skill, Target, User), !.

battle :-
    asserta(playerInBattle(player)), !.

exitbattle :-
    retract(playerInBattle(player)),
    retractall(currentPokemonOut(_)),
    retractall(currentOpponent(_, _)),
    retractall(pokemonCurrentStatus(_,_,_)),
    retractall(pokemonBattlingStats(_,_,_)),
    retractall(pokemonCurrentHP(_,_,_)), !.