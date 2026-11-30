# Practica-Calificada-

## 1. Propósito y origen simulado de los datos
Evaluar la relación lineal entre las horas semanales de práctica en R (`horas`) y el puntaje obtenido en evaluación (`puntaje`, escala de 0 a 20) mediante un conjunto de datos simulado de 11 registros (`E01` a `E11`) almacenado en `datos/practica.csv`.

## 2. Estructura del proyecto
- `Practica Calificada.Rproj`: proyecto de RStudio.
- `.gitignore`: excluye archivos temporales de RStudio y la carpeta de salidas `resultados/`.
- `datos/practica.csv`: datos de entrada.
- `analisis.R`: script reproducible de validación, limpieza, estadística descriptiva, correlación de Pearson y generación de salidas.
- `README.md`: documentación del flujo reproducible y trabajo colaborativo.

## 3. Manejo de valores faltantes
En `datos/practica.csv`, el registro `E11` presenta `NA` en `puntaje` y se excluye mediante pares completos (`complete.cases`) en las variables `horas` y `puntaje`, analizando `n = 10` registros completos (`E01` a `E10`).

## 4. Requisitos y reproducción
1. Abrir `Practica Calificada.Rproj` en RStudio.
2. Ejecutar `source("analisis.R")` desde la consola.
3. Revisar los archivos generados en `resultados/`: `resumen.csv`, `dispersion.png`, `correlacion.txt` y `sesion.txt`.

## 5. Interpretación estadística
Consulte `resultados/correlacion.txt` y `resultados/resumen.csv` tras ejecutar `analisis.R` para ver la media y desviación estándar en los `n = 10` pares completos, el coeficiente `r` de Pearson, el estadístico `t`, el valor `p` y el intervalo de confianza al 95 %.

## 6. Verificación de Git e integrantes
- Alumna: Andrea Elena Gamboa Flores (`gfeand` — `andrea.gamboa@upsjb.edu.pe`) 
