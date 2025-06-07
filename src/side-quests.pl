:- dynamic(currentSideQuestActive/2). % currentSideQuestActive(SideQuest, Progress)
:- dynamic(currentSpeciesRegistered/1).

sideQuest(catchWater, common).
sideQuest(catchFire, common).
sideQuest(catchFlying, common).
sideQuest(usePotions, rare).
sideQuest(useSEffective, rare).
sideQuest(levelUp10, rare).
sideQuest(catchPikachu, epic).
sideQuest(useRest, epic).
sideQuest(completeDex, legendary).

sideQuestThreshold(catchWater, 2).
sideQuestThreshold(catchFire, 2).
sideQuestThreshold(catchFlying, 2).
sideQuestThreshold(usePotions, 3).
sideQuestThreshold(useSEffective, 5).
sideQuestThreshold(levelUp10, 10).
sideQuestThreshold(catchPikachu, 4).
sideQuestThreshold(useRest, 3).
sideQuestThreshold(completeDex, 9).

sideQuestText(catchWater, 'Tangkap 3 Pokemon bertipe Water').
sideQuestText(catchFire, 'Tangkap 3 Pokemon bertipe Fire').
sideQuestText(catchFlying, 'Tangkap 3 Pokemon bertipe Flying').
sideQuestText(usePotions, 'Gunakan 3 Potion (Biasa, Super, ataupun Hyper)').
sideQuestText(useSEffective, 'Gunakan Skill yang super-effective terhadap lawan 5 kali').
sideQuestText(levelUp10, 'Level Up Pokemon 10 kali').
sideQuestText(catchPikachu, 'Tangkap 4 Pikachu').
sideQuestText(useRest, 'Gunakan Skill Rest 3 kali').
sideQuestText(completeDex, 'Tangkap semua spesies Pokemon').

sideQuestReward(catchWater, [pokeball], [1]).
sideQuestReward(catchFlying, [pokeball], [1]).
sideQuestReward(catchFire, [pokeball], [1]).
sideQuestReward(usePotions, [potion, superPotion], [2, 1]).
sideQuestReward(useSEffective, [protein, potion], [1, 1]).
sideQuestReward(levelUp10, [rareCandy, pokeball], [1, 1]).
sideQuestReward(catchPikachu, [lightBall, pokeball], [1, 2]).
sideQuestReward(useRest, [hpMax, iron], [1, 1]).
sideQuestReward(completeDex, [masterBall, hpMax, protein, iron, hyperPotion], [1, 1, 1, 1, 2]).

sideQuestInitiate :-
    findall(X, sideQuest(X, _), ListQuest),
    findall(Z, currentSideQuestActive(Z, _), ExistingQuests),
    removeSetFromList(ListQuest, ExistingQuests, ListAvailableQuest),
    length(ListAvailableQuest, QuestCount),
    random(0, QuestCount, Y),
    QuestPickedIdx is Y + 1,
    getValFromIdx(ListAvailableQuest, 0, QuestPickedIdx, QuestPicked),
    assertz(currentSideQuestActive(QuestPicked, 0)),
    !.



fillRestQuest([], []) :- !.
fillRestQuest([F1|L1], [F2|L2]) :-
    assertz(currentSideQuestActive(F1, F2)),
    fillRestQuest(L1, L2), !.

sideQuestAddProgress(Quest) :-
    findall(X, currentSideQuestActive(X, _), QuestActiveList),
    findall(Y, currentSideQuestActive(_, Y), ProgressList),
    getIdxFromVal(QuestActiveList, 0, Quest, [QuestIdx|_]),
    addValToIdx(ProgressList, 0, QuestIdx, 1, NewProgressList),
    retractall(currentSideQuestActive(_, _)),
    fillRestQuest(QuestActiveList, NewProgressList), !.


grantQuestRewards([], []) :- !.
grantQuestRewards([FItem|LItem], [FAmount|LAmount]) :-
    capitalizeFirstLetter(FItem, ItemName),
    format('+~w ~w~n', [FAmount, ItemName]),
    insertToInventory(FItem, FAmount),
    grantQuestRewards(LItem, LAmount), !.


sideQuestFinishCheck(Quest) :-
    sideQuest(Quest, QuestRarity),
    currentSideQuestActive(Quest, QuestProgress),
    sideQuestThreshold(Quest, Threshold),
    sideQuestText(Quest, QuestString),
    %format('- ~w (~w/~w)~n', [QuestString, QuestProgress, Threshold]),
    ((QuestProgress >= Threshold, 
    format('Quest ''~w'' Selesai!~nHadiah :~n', [QuestString]),
    sideQuestReward(Quest, RewardList, AmountList),
    grantQuestRewards(RewardList, AmountList),
    rarityExpGiven(QuestRarity, ExpGiven),
    ExpGiven1 is ExpGiven * 5,
    format('+~w EXP~n', [ExpGiven1]),
    currentPokemonOut(Pokemon),
    giveExpToPokemon(Pokemon, ExpGiven1),
    retractall(currentSideQuestActive(Quest, _))
    ); true), !.


completeDexProgressCheck :-
    findall(X, currentSpeciesRegistered(X), SpeciesRegistered),
    length(SpeciesRegistered, AmountRegistered),
    currentSideQuestActive(completeDex, Progress),
    Progress < AmountRegistered,
    sideQuestAddProgress(completeDex),
    completeDexProgressCheck, !.
completeDexProgressCheck.

printBorder([]) :-
    write('+'), nl, !.
printBorder([F|L]) :-
    write('+'),
    repeatWrite('-', F),
    printBorder(L), !.

printRow([],[]) :-
    write('|'), nl, !.
printRow([F1|L1], [F2|L2]) :-
    write('| '),
    CurrSpace is F1 - 2,
    leftWrite(F2, CurrSpace),
    write(' '),
    printRow(L1, L2), !.

printRowCentered([],[]) :-
    write('|'), nl, !.
printRowCentered([F1|L1], [F2|L2]) :-
    write('|'),
    centeredWrite(F2, F1),
    printRow(L1, L2), !.

getProgressBar(X, _, X, '') :- !.
getProgressBar(N, ProgressLength, MaxProgressLength, String) :-
    Next is N + 1,
    getProgressBar(Next, ProgressLength, MaxProgressLength, CurrString),
    ((Next > ProgressLength, combineString('-', CurrString, String)); 
    combineString('=', CurrString, String)),
    !.

displayActiveSideQuests([], [], _) :- !.
displayActiveSideQuests([FSQ|LSQ], [FP|LP], [MaxLengthSQ, MaxLengthP]) :-
    sideQuestText(FSQ1, FSQ),
    sideQuestThreshold(FSQ1, SQThreshold),
    MaxBarLength is MaxLengthP - 2,
    CurrPLength is FP*MaxBarLength // SQThreshold,
    getProgressBar(0, CurrPLength, MaxBarLength, CurrPBar),
    printBorder([MaxLengthSQ, MaxLengthP]),
    printRow([MaxLengthSQ, MaxLengthP], [FSQ, CurrPBar]),
    displayActiveSideQuests(LSQ, LP, [MaxLengthSQ, MaxLengthP]),
    !.
    
 

showSideQuests :-
    currentSideQuestActive(_,_),
    findall(X, (currentSideQuestActive(Y, _), sideQuestText(Y, X)), ActiveQuestStringList),
    findall(Z, (currentSideQuestActive(_, Z)), ProgressList),
    getMaxLengthInList(ActiveQuestStringList, MaxStringLength),
    Column1Length is MaxStringLength + 2,
    Column2Length is 12, 
    printBorder([Column1Length, Column2Length]),
    printRowCentered([Column1Length, Column2Length], ['Side Quests', 'Progress']),
    displayActiveSideQuests(ActiveQuestStringList, ProgressList, [Column1Length, Column2Length]),
    printBorder([Column1Length, Column2Length]),
    !.
showSideQuests :-
    format('Kamu tidak memiliki Side Quest untuk saat ini.~n', []), !.
    


