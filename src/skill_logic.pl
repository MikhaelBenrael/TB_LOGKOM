% === FAKTA STATIS === 

% Daftar Skill
isSkill(tackle).
isSkill(scratch).
isSkill(ember).
isSkill(waterGun).
isSkill(gust).
isSkill(fireSpin).
isSkill(bubble).
isSkill(thunderShock).
isSkill(quickAttack).
isSkill(rockThrow).
isSkill(rest).
isSkill(iceShard).
isSkill(psychicBlast).
isSkill(mindShock).

% Daftar Tipe Skill
skillType(tackle, normal).
skillType(scratch, normal).
skillType(quickAttack, normal).
skillType(rest, normal).
skillType(ember, fire).
skillType(fireSpin, fire).
skillType(waterGun, water).
skillType(bubble, water).
skillType(thunderShock, electric).
skillType(gust, flying).
skillType(rockThrow, rock).
skillType(iceShard, ice).
skillType(psychicBlast, psychic).
skillType(mindShock, psychic).

% Daftar Nilai Kekuatan Skill
skillStrength(tackle, 35).
skillStrength(tackle, 35).
skillStrength(ember, 40).
skillStrength(waterGun, 40).
skillStrength(gust, 30).
skillStrength(fireSpin, 35).
skillStrength(bubble, 30).
skillStrength(thunderShock, 40).
skillStrength(quickAttack, 30).
skillStrength(rockThrow, 50).
skillStrength(rest, 0).
skillStrength(iceShard, 40).

% Daftar Skill yang Dapat di Pelajari Pokemon dan Level Skill Tersebut Dipelajari
pokemonSkills(charmander, scratch, 0).
pokemonSkills(charmander, ember, 5).
pokemonSkills(squirtle, tackle, 0).
pokemonSkills(squirtle, waterGun, 5).
pokemonSkills(charmeleon, ember, 0).
pokemonSkills(charmeleon, fireSpin, 5).
pokemonSkills(wartortle, waterGun, 0).
pokemonSkills(wartortle, bubble, 5).
pokemonSkills(pidgey, tackle, 0).
pokemonSkills(pidgey, gust, 5).
pokemonSkills(pikachu, thunderShock, 0).
pokemonSkills(pikachu, quickAttack, 5).
pokemonSkills(geodude, tackle, 0).
pokemonSkills(geodude, rockThrow, 5).
pokemonSkills(snorlax, tackle, 0).
pokemonSkills(snorlax, rest, 5).
pokemonSkills(articuno, gust, 0).
pokemonSkills(articuno, iceShard, 5).

% === FAKTA DINAMIS === 
:- dynamic(pokemonCurrentSkills/3). 
:- dynamic(pokemonCurrentStatus/3). 
:- dynamic(pokemonCurrentActionStatus/2). 
:- dynamic(pokemonBattlingStats/3). 
:- dynamic(currentPokemonOut/1). 
:- dynamic(currentOpponent/2). 
:- dynamic(playerInBattle/1).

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