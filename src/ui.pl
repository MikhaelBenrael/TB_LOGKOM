getStatusesString([], String, _, String, []) :- !.
getStatusesString([F|L], String, MaxLineLength, StringNew, LNew) :-
    combineString('(', F, String1),
    combineString(String1, ')', String2),
    stringLength(String, SL),
    stringLength(String2, SLAdd),
    ((MaxLineLength < SL + SLAdd,
    LNew = [F|L],
    StringNew = String);
    (combineString(String,String2,String3),
    getStatusesString(L, String3, MaxLineLength, StringNew, LNew))), !.

displayStatus([],[],_,_) :- !.
displayStatus(List1,List2, HPBarLength, SpaceBetween) :-
    getStatusesString(List1, '', HPBarLength, StatusString1, ListNew1),
    getStatusesString(List2, '', HPBarLength, StatusString2, ListNew2),
    leftWrite(StatusString1, HPBarLength),
    repeatWrite(' ', SpaceBetween),
    rightWrite(StatusString2, HPBarLength),
    nl,
    displayStatus(ListNew1,ListNew2, HPBarLength, SpaceBetween),
    !.

% Render health bar dari 20 blok
renderHealthBar(CurrHP, MaxHP) :-
    BarLength is 20,
    Percent is CurrHP / MaxHP,
    Filled is round(Percent * BarLength),
    Empty is BarLength - Filled,
    repeatWrite('#', Filled),
    repeatWrite('-', Empty),
    format(' ~d/~d HP~n', [CurrHP, MaxHP]).
    
displayHealthBar :-
    nl,
    currentPokemonOut(PlayerPoke),
    currentOpponent(OpponentPoke),
    currentPokemonLoaded(PlayerPoke, PlayerSpecies),
    currentPokemonLoaded(OpponentPoke, OpponentSpecies),
    pokemonCurrentLevel(PlayerPoke, Lvl1, _),
    pokemonCurrentLevel(OpponentPoke, Lvl2, _),
    capitalizeFirstLetter(PlayerSpecies, PlayerName),
    capitalizeFirstLetter(OpponentSpecies, OpponentName),

    format('~w (Lv ~d) VS ~w (Lv ~d)~n', [PlayerName, Lvl1, OpponentName, Lvl2]),

    % HP Player
    pokemonCurrentStats(PlayerPoke, MaxHP1, _, _),
    pokemonCurrentHP(PlayerPoke, CurrHP1),
    write(PlayerName), write(': '), renderHealthBar(CurrHP1, MaxHP1),

    % HP Opponent
    pokemonCurrentStats(OpponentPoke, MaxHP2, _, _),
    pokemonCurrentHP(OpponentPoke, CurrHP2),
    write(OpponentName), write(': '), renderHealthBar(CurrHP2, MaxHP2),
    nl.


displayBattleActions :-
    ActionUILength1 is 22,
    ActionUILength2 is ActionUILength1 - 1,
    ActionUILength4A is ActionUILength2 - 1,
    ActionUILength4B is ActionUILength1 - ActionUILength4A - 1,
    repeatWrite('_', ActionUILength1),
    nl,
    centeredWrite('attack', ActionUILength2),
    write('/'),
    nl,
    repeatWrite('_', ActionUILength4A),
    write('/'),
    repeatWrite('_', ActionUILength4B),
    nl,
    centeredWrite('defend', ActionUILength2),
    write('/'),
    nl,
    repeatWrite('_', ActionUILength4A),
    write('/'),
    repeatWrite('_', ActionUILength4B),
    nl,
    currentPokemonOut(Pokemon),
    pokemonCurrentSkills(Pokemon, Skill1, Skill2),
    SkillUILength1A is ActionUILength1 // 4,
    SkillUILength1B is ActionUILength1 - SkillUILength1A - 1,
    SkillUILengthR1 is (ActionUILength1 // 2) - 2,
    SkillUILengthE1 is SkillUILength1B - 2,
    centeredWrite('S', SkillUILength1A),
    repeatWrite('_', SkillUILength1B),
    write('/'),
    nl,

    ((Skill2 == none, SkillUILengthD1 is SkillUILengthR1, Skill2String = 'LVL 5');
    (pokemonCurrentSkillCooldown(Pokemon, Skill2, CD2), SkillUILengthD1 is SkillUILengthR1,
    numberToString(CD2, StringCD2), combineString('(', StringCD2, SkillString2A), 
    combineString(SkillString2A, ')', Skill2String));
    (SkillUILengthD1 is SkillUILengthE1, Skill2String = Skill2)),
    SkillUILengthD2A is SkillUILengthD1 - 1,
    SkillUILengthD2B is ActionUILength1 - SkillUILengthD2A - SkillUILength1A - 3,
    ((pokemonCurrentSkillCooldown(Pokemon, Skill1, CD1), SkillUILengthC1 is SkillUILengthR1,
    numberToString(CD1, StringCD1), combineString('(', StringCD1, SkillString1A), 
    combineString(SkillString1A, ')', Skill1String));
    (SkillUILengthC1 is SkillUILengthE1, Skill1String = Skill1)),
    SkillUILengthC2A is SkillUILengthC1 - 1,
    SkillUILengthC2B is ActionUILength1 - SkillUILengthC2A - SkillUILength1A - 3 - (SkillUILengthD2B - 1),
    centeredWrite('K', SkillUILength1A),
    write('|'),
    centeredWrite(Skill1String, SkillUILengthC1),
    write('/'),
    nl,
    centeredWrite('I', SkillUILength1A),
    write('|'),
    repeatWrite('_', SkillUILengthC2A),
    write('/'),
    repeatWrite('_', SkillUILengthC2B),
    nl,
    centeredWrite('L', SkillUILength1A),
    write('|'),
    centeredWrite(Skill2String, SkillUILengthD1),
    write('/'),
    nl,
    centeredWrite('L', SkillUILength1A),
    write('|'),
    repeatWrite('_', SkillUILengthD2A),
    write('/'),
    repeatWrite('_', SkillUILengthD2B),
    nl,
    repeatWrite('_', ActionUILength4A),
    write('/'),
    nl,
    !.

displayExpBar :-
    currentPokemonOut(Pokemon),
    currentPokemonLoaded(Pokemon, Species),
    pokemonCurrentLevel(Pokemon, Lvl, Exp),
    pokemonRarity(Species, Rarity),
    rarityExpNeeded(Rarity, BaseExpNeeded),
    ExpNeeded is BaseExpNeeded * Lvl,
    FullBarLength is 18,
    FilledBarLength is Exp * FullBarLength // ExpNeeded,
    EmptyBarLength is FullBarLength - FilledBarLength,
    format('~w Lv~w', [Species, Lvl]),
    nl,
    write(' '),
    repeatWrite('_', FullBarLength),
    nl,
    write('|'),
    repeatWrite('/', FilledBarLength),
    repeatWrite(' ', EmptyBarLength),
    write('|'),
    !.

    



