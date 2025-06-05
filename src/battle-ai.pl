initiateBoss:-
    asserta(bossActionPatternMemory([])),
    !.

bossRemember(UserDecision) :-
    bossActionPatternMemory(MemoryList),
    append([UserDecision], MemoryList, NewMemoryList),
    retract(bossActionPatternMemory(_)),
    asserta(bossActionPatternMemory(NewMemoryList)), !.

possibleNextAction(LatestPattern, [Prediction|Pattern], Prediction) :-
    listIsEqual(LatestPattern, Pattern), !.
patternRecognition2(_, _, NEnd, [0,0,0,0]) :-
    bossActionPatternMemory(MemoryList),
    length(MemoryList, L),
    NEnd > L, !.
patternRecognition2(LatestPattern, NStart, NEnd, PriorityList) :-
    NStartNext is NStart + 1,
    NEndNext is NEnd + 1,
    patternRecognition2(LatestPattern, NStartNext, NEndNext, PriorityListNext),
    bossActionPatternMemory(MemoryList),
    getListFromRange(MemoryList, NStart, NEnd, CurrPattern),
    (possibleNextAction(LatestPattern, CurrPattern, Prediction),
    ((Prediction == attack, addValToIdx(PriorityListNext, 0, 1, 1, PriorityList));
    (Prediction == defend, addValToIdx(PriorityListNext, 0, 2, 1, PriorityList));
    (Prediction == skill1, addValToIdx(PriorityListNext, 0, 3, 1, PriorityList));
    (Prediction == skill2, addValToIdx(PriorityListNext, 0, 4, 1, PriorityList)));
    PriorityList = PriorityListNext), !.

patternRecognition1(N, [1,1,1,1]) :- 
    N < 2, !. 
patternRecognition1(N, PriorityList) :- 
    N1 is N - 1,
    patternRecognition1(N1, PriorityList1),
    bossActionPatternMemory(MemoryList),
    getListFromRange(MemoryList, 1, N1, LatestPattern),
    patternRecognition2(LatestPattern, 1, N, PriorityList2),
    addLists(PriorityList1, PriorityList2, PriorityList), !.

    


bossPredict(Prediction) :-
    bossActionPatternMemory(MemoryList),
    currentPokemonOut(PlayerPokemon),
    pokemonCurrentSkills(PlayerPokemon,Skill1, Skill2),
    skillStrength(Skill1, SkillStrength1),
    (skillStrength(Skill2, SkillStrength2); true),
    length(MemoryList, MemoryLength), 
    patternRecognition1(MemoryLength, PriorityListRaw),
    sum_list(PriorityListRaw, MaxPriority),
    IncreasePrio is MaxPriority//4,
    ((pokemonCurrentSkillCooldown(PlayerPokemon, Skill1, _), Skill1ModA is -9999, Skill2ModA is IncreasePrio);
    (Skill1ModA is 0, Skill2ModA is 0)),
    ((Skill2 = none, Skill2ModB is -99, Skill1ModB is Skill1ModA + IncreasePrio);
    (pokemonCurrentSkillCooldown(PlayerPokemon, Skill2, _), Skill2ModB is -9999, Skill1ModB is Skill1ModA + IncreasePrio);
    (Skill2ModB is Skill2ModA, Skill1ModB is Skill1ModA)),
    ((Skill2 \= none, Skill1ModB =:= Skill2ModB,
    ((SkillStrength1 > SkillStrength2, Skill1ModC is Skill1ModB + 1, Skill2ModC is Skill2ModB);
    (SkillStrength2 > SkillStrength1, Skill2ModC is Skill2ModB + 1, Skill1ModC is Skill1ModB)));
    (Skill1ModC is Skill1ModB, Skill2ModC is Skill2ModB)),
    addLists([0,0,Skill1ModC,Skill2ModC], PriorityListRaw, PriorityList),
    write(PriorityList),
    bestOption(PriorityList, Decision),
    ((Decision =:= 1, Prediction = attack);
    (Decision =:= 2, Prediction = defend);
    (Decision =:= 3, Prediction = Skill1);
    (Prediction = Skill2)),
    !.



bestOption(PriorityList, Decision) :-
    max_list(PriorityList, MaxPriority),
    getIdxFromVal(PriorityList, 0, MaxPriority, OptionList),
    length(OptionList, L),
    random(0, L, X),
    Y is X + 1,
    getValFromIdx(OptionList, 0, Y, Decision), !.


opponentAction(Action) :-
    currentPokemonOut(Target),
    currentPokemonLoaded(Target, TargetSpecies),
    currentOpponent(Self),
    currentPokemonLoaded(Self, SelfSpecies),
    pokemonType(TargetSpecies, TargetType),
    pokemonType(SelfSpecies, SelfType),
    pokemonCurrentSkills(Self, SelfSkill1, SelfSkill2),
    pokemonCurrentSkills(Target, TargetSkill1, TargetSkill2),
    skillType(SelfSkill1, SelfSkill1Type),
    skillStrength(SelfSkill1, SelfSkillStrength1),
    skillStrength(SelfSkill2, SelfSkillStrength2),
    ((SelfSkillStrength1 > SelfSkillStrength2, Skill1Mod is 1, Skill2Mod is 0);
    (SelfSkillStrength1 < SelfSkillStrength2, Skill1Mod is 0, Skill2Mod is 1);
    (Skill1Mod is 0, Skill2Mod is 0)),
    ((pokemonCurrentSkillCooldown(Self, SelfSkill1, _), Skill1Priority is 0);
    (typeEffectiveness(SelfSkill1Type, TargetType, 1.5), Skill1Priority is 5 + Skill1Mod);
    (typeEffectiveness(SelfSkill1Type, TargetType, 0.5), Skill1Priority is 1 + Skill1Mod);
    (Skill1Priority is 3 + Skill1Mod)),
    ((SelfSkill2 \= none, skillType(SelfSkill2, SelfSkill2Type),
    ((pokemonCurrentSkillCooldown(Self, SelfSkill2, _), Skill2Priority is 0);
    (typeEffectiveness(SelfSkill2Type, TargetType, 1.5), Skill2Priority is 5 + Skill2Mod);
    (typeEffectiveness(SelfSkill2Type, TargetType, 0.5), Skill2Priority is 1 + Skill2Mod);
    (Skill2Priority is 3 + Skill2Mod))); 
    Skill2Priority is 0),
    pokemonCurrentHP(Target, TargetHP),
    pokemonCurrentStats(Target, TargetMaxHP, _,_),
    ((TargetHP < (TargetMaxHP // 2), DefendPriority is 0);
    DefendPriority is 2),
    AttackPriority is 2,
    random(0,2,RX),
    ((RX > 0, random(0,4,Decision));
    bestOption([AttackPriority, DefendPriority, Skill1Priority, Skill2Priority], Decision)),
    ((Decision =:= 1, Action = attack);
    (Decision =:= 2, Action = defend);
    (Decision =:= 3, Action = SelfSkill1);
    (Action = SelfSkill2)),
    !.

bossAction(Action) :-
    currentOpponent(Boss),
    pokemonCurrentSkills(Boss, Skill1, Skill2),
    ((pokemonCurrentSkillCooldown(Boss, Skill1, _), Skill1ModA is -9999); Skill1ModA is 0),
    ((pokemonCurrentSkillCooldown(Boss, Skill2, _), Skill2ModA is -9999); Skill2ModA is 0),
    currentPokemonOut(PlayerPokemon),
    (pokemonCurrentStatus(PlayerPokemon, asleep, _), Skill1ModB is 99, Skill2ModB is 99);
    (Skill1ModB is 0, Skill2ModB is 0),
    bossPredict(Prediction),
    ((Prediction == attack, 
    Skill1Priority is Skill1ModA + 5, 
    Skill2Priority is Skill2ModA + 4, 
    AttackPriority is 3, 
    DefendPriority is 2);
    (Prediction == defend, 
    Skill2Priority is Skill2ModA + Skill2ModB + 5, 
    AttackPriority is 4, 
    Skill1Priority is Skill1ModA + Skill1ModB, 
    DefendPriority is 0);
    (skill(Prediction), skillStrength(Prediction, PredictStrength), 
    Skill1Priority is Skill1ModA + Skill1ModB + 4, 
    Skill2Priority is Skill2ModA + Skill2ModB + 4, 
    AttackPriority is 3,
    ((PredictStrength > 0, DefendPriority is 5); DefendPriority is 0))),
    bestOption([AttackPriority, DefendPriority, Skill1Priority, Skill2Priority], Decision),
    ((Decision =:= 1, Action = attack);
    (Decision =:= 2, Action = defend);
    (Decision =:= 3, Action = Skill1);
    (Action = Skill2)),
    !.
    
