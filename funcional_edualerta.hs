-- EduAlerta - Paradigma FUNCIONAL (Haskell)
-- Cálculo de indicadores académicos con funciones puras,
-- inmutabilidad, funciones de orden superior y composición.
-- Ejecutar: runghc funcional_edualerta.hs
module Main where

import Data.List (sortBy)
import Data.Ord (comparing, Down (..))
import Text.Printf (printf)

data Estudiante = Estudiante
  { codigo       :: String
  , nombre       :: String
  , notas        :: [Double]
  , asistidas    :: Int
  , totales      :: Int
  , desaprobados :: Int
  , mesesDeuda   :: Int
  } deriving (Show)

-- Datos de entrada (inmutables)
estudiantes :: [Estudiante]
estudiantes =
  [ Estudiante "U001" "Ana Torres"    [14,15,13] 30 32 0 0
  , Estudiante "U002" "Luis Quispe"   [9,10,8]   20 32 3 2
  , Estudiante "U003" "Maria Rojas"   [12,11,10] 24 32 1 0
  , Estudiante "U004" "Jorge Huaman"  [8,11,9]   21 32 2 3
  , Estudiante "U005" "Carla Mendoza" [16,17,15] 31 32 0 1
  , Estudiante "U006" "Pedro Salazar" [11,12,10] 27 32 1 2
  ]

-- Funciones puras: misma entrada => misma salida, sin efectos colaterales
promedio :: [Double] -> Double
promedio [] = 0
promedio xs = sum xs / fromIntegral (length xs)

porcAsistencia :: Estudiante -> Double
porcAsistencia e = 100 * fromIntegral (asistidas e) / fromIntegral (totales e)

-- Puntaje de riesgo (0-100) como suma ponderada de factores normalizados
puntajeRiesgo :: Estudiante -> Double
puntajeRiesgo e = min 100 . sum $ zipWith (*) pesos factores
  where
    pesos    = [40, 30, 20, 10]
    factores = [ max 0 ((20 - promedio (notas e)) / 20)
               , max 0 ((100 - porcAsistencia e) / 100) * 2
               , min 1 (fromIntegral (desaprobados e) / 3)
               , min 1 (fromIntegral (mesesDeuda e) / 3) ]

-- Funciones de orden superior: map, filter, foldr, sortBy
rankingRiesgo :: [Estudiante] -> [(String, Double)]
rankingRiesgo = sortBy (comparing (Down . snd))
              . map (\e -> (nombre e, puntajeRiesgo e))

enRiesgo :: Double -> [Estudiante] -> [Estudiante]
enRiesgo umbral = filter ((>= umbral) . puntajeRiesgo)

promedioGeneral :: [Estudiante] -> Double
promedioGeneral es = foldr ((+) . promedio . notas) 0 es / fromIntegral (length es)

main :: IO ()
main = do
  putStrLn "=== EduAlerta - Ranking de riesgo (paradigma funcional) ==="
  mapM_ (\(n, p) -> printf "%-15s %6.1f\n" n p) (rankingRiesgo estudiantes)
  printf "Promedio general del grupo: %.2f\n" (promedioGeneral estudiantes)
  printf "Estudiantes con puntaje >= 35: %d\n" (length (enRiesgo 35 estudiantes))
