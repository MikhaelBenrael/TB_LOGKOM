% === IMPLEMENTASI RULES ===

skillEffect(ember, Target, _) :-
    \+ (pokemonCurrentStatus(Target, burned, _), pokemonAbility(Target, magicGuard)),
    asserta(pokemonCurrentStatus(Target, burned, 2)), !.

skillEffect(fireSpin, Target, _) :-
    \+ (pokemonCurrentStatus(Target, fireTrapped, _), pokemonAbility(Target, magicGuard)),
    asserta(pokemonCurrentStatus(Target, fireTrapped, 3)), !.

skillEffect(bubble, Target, _) :-
    \+ (pokemonCurrentStatus(Target, attackDropped, _)),
    asserta(pokemonCurrentStatus(Target, attackDropped, 99999)), 
    pokemonBattlingStats(Target, Atk, Def),
    AtkNew is Atk - 3,
    retract(pokemonBattlingStats(Target, Atk, Def)),
    asserta(pokemonBattlingStats(Target, AtkNew, Def)), !.

skillEffect(thunderShock, Target, _) :-
    \+ (pokemonCurrentStatus(Target, paralyzed, _), pokemonAbility(Target, magicGuard)),
    asserta(pokemonCurrentStatus(Target, paralyzed, 99999)), !.

skillEffect(psychicBlast, Target, _) :-
    \+ (pokemonCurrentStatus(Target, confused, _), pokemonAbility(Target, magicGuard)),
    asserta(pokemonCurrentStatus(Target, confused, 99999)), !.

skillEffect(mindShock, _, User) :-
    currentOpponent(User),
    getName(User, Name),
    findall(X, (playerParty(X), pokemonCurrentHP(X, HP), HP > 0), AlivePartyList),
    format('Seluruh Pokemon di Party terkena serangan mental!~n', [Name]),
    damageAllPartyMembers(AlivePartyList, User), !.
    

skillEffect(rest, _, User) :-
    pokemonCurrentStats(User, MaxHP, _, _),
    pokemonCurrentHP(User, HP),
    RecoveredHP is HP + (4 * MaxHP // 10),
    ((RecoveredHP > MaxHP, NewHP is MaxHP);
    NewHP is RecoveredHP),
    retract(pokemonCurrentHP(User, _)),
    asserta(pokemonCurrentHP(User, NewHP)), 
    asserta(pokemonCurrentStatus(User, asleep, 1)), !.

skillEffect(_,_,_).

damageAllPartyMembers([], _) :- !.
damageAllPartyMembers([F|L], User) :-
    currentPokemonOut(F),
    damageAllPartyMembers(L, User), !.
damageAllPartyMembers([F|L], User) :-
    getName(F, Name),
    getName(User, BossName),
    format('~w terkena serangan ~w!~n', [Name, BossName]),
    applyDamage(F, 5),
    damageAllPartyMembers(L, User), !.

statusEffect(_, Effected) :-
    pokemonAbility(Effected, magicGuard), !.

statusEffect(burned, Effected) :-
    pokemonCurrentHP(Effected, HP),
    pokemonCurrentStatus(Effected, burned, Timer),
    getName(Effected, Name),
    format('~w tersakiti oleh luka bakar!', [Name]), nl,
    ((HP >= 3, DamagedHP is HP - 3); DamagedHP is 0),
    TimerNow is Timer - 1,
    retract(pokemonCurrentHP(Effected, _)),
    retract(pokemonCurrentStatus(Effected, burned, _)),
    asserta(pokemonCurrentHP(Effected, DamagedHP)),
    asserta(pokemonCurrentStatus(Effected, burned, TimerNow)), !.

statusEffect(asleep, Effected) :-
    pokemonCurrentStatus(Effected, asleep, Timer),
    getName(Effected, Name),
    format('~w masih tertidur.', [Name]), nl,
    asserta(pokemonCurrentActionStatus(Effected, skipTurn)),
    TimerNow is Timer - 1,
    retract(pokemonCurrentStatus(Effected, asleep, _)),
    asserta(pokemonCurrentStatus(Effected, asleep, TimerNow)), !.

statusEffect(paralyzed, Effected) :-
    pokemonCurrentStatus(Effected, paralyzed, _),
    random(0,10,X),
    X < 2,
    getName(Effected, Name),
    format('~w terkena paralysis! Ia tidak bisa bergerak!', [Name]), nl,
    asserta(pokemonCurrentActionStatus(Effected, skipTurn)),
    retract(pokemonCurrentStatus(Effected, paralyzed, _)), !.

statusEffect(confused, Effected) :-
    pokemonCurrentStatus(Effected, paralyzed, _),
    random(0,10,X),
    X < 2,
    getName(Effected, Name),
    format('~w kebingungan! Ia tidak jadi bergerak!', [Name]), nl,
    asserta(pokemonCurrentActionStatus(Effected, skipTurn)),
    retract(pokemonCurrentStatus(Effected, confused, _)), !.

statusEffect(fireTrapped, Effected) :-
    pokemonCurrentHP(Effected, HP),
    pokemonCurrentStatus(Effected, fireTrapped, Timer),
    getName(Effected, Name),
    format('~w tersakiti oleh pusaran api!', [Name]), nl,
    ((HP >= 5, DamagedHP is HP - 5); DamagedHP is 0),
    TimerNow is Timer - 1,
    retract(pokemonCurrentHP(Effected, _)),
    retract(pokemonCurrentStatus(Effected, fireTrapped, _)),
    asserta(pokemonCurrentHP(Effected, DamagedHP)),
    asserta(pokemonCurrentStatus(Effected, fireTrapped, TimerNow)), !.

startStatusCheck(Pokemon) :-
    (statusEffect(confused, Pokemon); true),
    (statusEffect(paralyzed, Pokemon); true),
    (statusEffect(asleep, Pokemon); true), !.

endStatusCheck(Pokemon) :-
    (statusEffect(burned, Pokemon); true),
    (statusEffect(fireTrapped, Pokemon); true), !.

statusClear :-
    (retractall(pokemonCurrentStatus(_,_,0)); true), !.

actionStatusClear :-
    (retractall(pokemonCurrentActionStatus(_,_)); true), !.

cooldownTickDown([], _) :- !.
cooldownTickDown([F|L], Pokemon) :-
    pokemonCurrentSkillCooldown(Pokemon, F, CD),
    CDNew is CD - 1,
    retract(pokemonCurrentSkillCooldown(Pokemon, F, _)),
    asserta(pokemonCurrentSkillCooldown(Pokemon, F, CDNew)),
    cooldownTickDown(L, Pokemon), !.

cooldownClear :-
    (retractall(pokemonCurrentSkillCooldown(_,_,0)); true), !.