:- include('static-facts.pl').
:- include('dynamic-facts.pl').
:- include('general-tools.pl').
:- include('core-logic.pl').
:- include('map.pl').
:- include('battle-ai.pl').
:- include('battle-logic.pl').
:- include('skill-logic.pl').
:- include('leveling.pl').
:- include('ui.pl').
:- include('side-quests.pl').
:- include('start-game.pl').

devTool(getMewtwo) :-
    generatePokemon(mewtwo, 99, Id),
    asserta(playerParty(Id)), !.
devTool(getSnorlax) :-
    generatePokemon(snorlax, 17, Id),
    asserta(playerParty(Id)), !.
devTool(getRareCandy) :-
    insertToInventory(rareCandy, 10), !.