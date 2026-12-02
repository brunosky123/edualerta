"""EduAlerta - Solución MULTIPARADIGMA (Python)

Integra:
  * POO        -> clase Estudiante (modelo de datos) y MotorReglas.
  * Funcional  -> funciones puras, map/filter/sorted, comprensiones, inmutabilidad (dataclass frozen).
  * Lógico     -> reglas declarativas (condición -> conclusión) evaluadas por un motor de inferencia simple.
  * Imperativo -> lectura del CSV y generación del reporte.
Ejecutar: python multiparadigma_edualerta.py estudiantes.csv
"""
import csv
import sys
from dataclasses import dataclass
from functools import reduce
from pathlib import Path


# ----------------------------- POO: modelo ---------------------------------
@dataclass(frozen=True)
class Estudiante:
    codigo: str
    nombre: str
    ciclo: int
    notas: tuple
    asistidas: int
    totales: int
    desaprobados: int
    meses_deuda: int
    trabaja: bool

    @property
    def promedio(self) -> float:
        return sum(self.notas) / len(self.notas)

    @property
    def asistencia(self) -> float:
        return 100 * self.asistidas / self.totales


# ------------------------ Funcional: cálculos puros -------------------------
PESOS = (40, 30, 20, 10)


def puntaje_riesgo(e: Estudiante) -> float:
    factores = (
        max(0, (20 - e.promedio) / 20),
        max(0, (100 - e.asistencia) / 100) * 2,
        min(1, e.desaprobados / 3),
        min(1, e.meses_deuda / 3),
    )
    return min(100, sum(p * f for p, f in zip(PESOS, factores)))


def ranking(estudiantes):
    return sorted(estudiantes, key=puntaje_riesgo, reverse=True)


def promedio_general(estudiantes):
    return reduce(lambda acc, e: acc + e.promedio, estudiantes, 0) / len(estudiantes)


# ------------------ Lógico: reglas declarativas + inferencia ----------------
REGLAS_RIESGO = [  # (nivel, condición) en orden de prioridad
    ("ALTO",  lambda e: e.asistencia < 70 and e.promedio < 11),
    ("ALTO",  lambda e: e.desaprobados >= 3),
    ("MEDIO", lambda e: e.promedio < 12),
    ("MEDIO", lambda e: e.asistencia < 80),
    ("MEDIO", lambda e: e.meses_deuda >= 2),
]

REGLAS_RECOMENDACION = [
    ("Tutoría académica",          lambda e: e.promedio < 11),
    ("Consejería por inasistencia", lambda e: e.asistencia < 75),
    ("Evaluación de beca/apoyo",   lambda e: e.trabaja and e.meses_deuda >= 2),
    ("Reforzamiento de cursos",    lambda e: e.desaprobados >= 2),
]


class MotorReglas:
    def __init__(self, reglas_riesgo, reglas_recomendacion):
        self.reglas_riesgo = reglas_riesgo
        self.reglas_recomendacion = reglas_recomendacion

    def nivel(self, e):
        return next((nivel for nivel, cond in self.reglas_riesgo if cond(e)), "BAJO")

    def recomendaciones(self, e):
        return [accion for accion, cond in self.reglas_recomendacion if cond(e)]


# ------------------------- Imperativo: E/S ----------------------------------
def leer_csv(ruta):
    with open(ruta, encoding="utf-8") as f:
        return [
            Estudiante(
                codigo=r["codigo"], nombre=r["nombre"], ciclo=int(r["ciclo"]),
                notas=tuple(float(r[k]) for k in ("nota1", "nota2", "nota3")),
                asistidas=int(r["clases_asistidas"]), totales=int(r["clases_totales"]),
                desaprobados=int(r["cursos_desaprobados"]), meses_deuda=int(r["meses_deuda"]),
                trabaja=r["trabaja"].strip().lower() == "si",
            )
            for r in csv.DictReader(f)
        ]


def main():
    ruta = sys.argv[1] if len(sys.argv) > 1 else Path(__file__).with_name("estudiantes.csv")
    estudiantes = leer_csv(ruta)
    motor = MotorReglas(REGLAS_RIESGO, REGLAS_RECOMENDACION)

    print("=== EduAlerta - Reporte de alerta temprana ===")
    print(f"{'Código':<6} {'Nombre':<15} {'Prom':>5} {'Asist%':>7} {'Puntaje':>8}  Nivel  Recomendaciones")
    for e in ranking(estudiantes):
        recs = ", ".join(motor.recomendaciones(e)) or "Seguimiento regular"
        print(f"{e.codigo:<6} {e.nombre:<15} {e.promedio:5.1f} {e.asistencia:7.1f} "
              f"{puntaje_riesgo(e):8.1f}  {motor.nivel(e):<5}  {recs}")

    conteo = {n: sum(1 for e in estudiantes if motor.nivel(e) == n) for n in ("ALTO", "MEDIO", "BAJO")}
    print(f"\nPromedio general: {promedio_general(estudiantes):.2f}")
    print("Distribución de riesgo:", conteo)


if __name__ == "__main__":
    main()
