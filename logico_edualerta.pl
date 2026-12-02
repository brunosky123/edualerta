% EduAlerta - Paradigma LOGICO (Prolog)
% Base de conocimiento (hechos) + reglas de inferencia para clasificar
% el nivel de riesgo de deserción y recomendar intervenciones.
% Ejecutar: swipl logico_edualerta.pl  y luego  ?- reporte.

% estudiante(Codigo, Nombre, Promedio, PorcAsistencia, Desaprobados, MesesDeuda, Trabaja).
estudiante(u001, 'Ana Torres',    14.0, 93.8, 0, 0, no).
estudiante(u002, 'Luis Quispe',    9.0, 62.5, 3, 2, si).
estudiante(u003, 'Maria Rojas',   11.0, 75.0, 1, 0, si).
estudiante(u004, 'Jorge Huaman',   9.3, 65.6, 2, 3, si).
estudiante(u005, 'Carla Mendoza', 16.0, 96.9, 0, 1, no).
estudiante(u006, 'Pedro Salazar', 11.0, 84.4, 1, 2, si).

% ---- Reglas de clasificación (sin cortes: permiten consultas en ambos sentidos)
condicion_alto(C) :- estudiante(C,_,P,A,_,_,_), A < 70, P < 11.
condicion_alto(C) :- estudiante(C,_,_,_,D,_,_), D >= 3.

condicion_medio(C) :- estudiante(C,_,P,_,_,_,_), P < 12.
condicion_medio(C) :- estudiante(C,_,_,A,_,_,_), A < 80.
condicion_medio(C) :- estudiante(C,_,_,_,_,M,_), M >= 2.

riesgo_alto(C)  :- estudiante(C,_,_,_,_,_,_), once(condicion_alto(C)).
riesgo_medio(C) :- estudiante(C,_,_,_,_,_,_), \+ condicion_alto(C), once(condicion_medio(C)).

riesgo(C, alto)  :- riesgo_alto(C).
riesgo(C, medio) :- riesgo_medio(C).
riesgo(C, bajo)  :- estudiante(C,_,_,_,_,_,_), \+ condicion_alto(C), \+ condicion_medio(C).

% ---- Reglas de recomendación (un estudiante puede tener varias)
recomendacion(C, tutoria_academica)   :- estudiante(C,_,P,_,_,_,_), P < 11.
recomendacion(C, consejeria_asistencia) :- estudiante(C,_,_,A,_,_,_), A < 75.
recomendacion(C, evaluacion_beca)     :- estudiante(C,_,_,_,_,M,si), M >= 2.
recomendacion(C, reforzamiento_cursos) :- estudiante(C,_,_,_,D,_,_), D >= 2.

% ---- Consultas derivadas
requiere_intervencion(C) :- riesgo(C, alto).
requiere_intervencion(C) :- riesgo(C, medio), once(recomendacion(C, _)).

reporte :-
    forall(estudiante(C, N, _, _, _, _, _),
           ( riesgo(C, R),
             findall(X, recomendacion(C, X), Rs),
             format('~w (~w): riesgo ~w -> ~w~n', [N, C, R, Rs]) )).

% Ejemplos de consultas:
% ?- riesgo(u002, R).                 R = alto.
% ?- riesgo(C, alto).                 C = u002 ; C = u004.
% ?- recomendacion(u004, X).          X = tutoria_academica ; ...
% ?- findall(C, requiere_intervencion(C), L).
