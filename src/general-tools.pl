% === FAKTA STATIS === 
:- include('static-facts').


% === FAKTA DINAMIS ===
:- include('dynamic-facts').

digitCount(Number, C) :-
    number_chars(Number, X),
    length(X, C), !.

stringLength(String, L) :-
    atom_chars(String, X),
    length(X, L), !.

numberToString(N, String) :- 
    number_chars(N, ListOfChars),
    atom_chars(String, ListOfChars), !.

repeatWrite(String, N) :-
    (N =:= 0, true, !);
    (Next is N - 1,
    repeatWrite(String, Next),
    write(String)), !.

combineString(String1, String2, StringNew) :-
    atom_chars(String1, LChar1),
    atom_chars(String2, LChar2),
    append(LChar1,LChar2,LCharNew),
    atom_chars(StringNew, LCharNew), !.

centeredWrite(String, LineLength) :-
    stringLength(String, SL),
    TotalSpace is LineLength - SL,
    LeftHalf is TotalSpace // 2,
    RightHalf is TotalSpace // 2 + (TotalSpace mod 2),
    repeatWrite(' ', LeftHalf),
    write(String),
    repeatWrite(' ', RightHalf), !.

leftWrite(String, LineLength) :-
    stringLength(String, SL),
    TotalSpace is LineLength - SL,
    write(String),
    repeatWrite(' ', TotalSpace), !.

rightWrite(String, LineLength) :-
    stringLength(String, SL),
    TotalSpace is LineLength - SL,
    repeatWrite(' ', TotalSpace),
    write(String), !.

