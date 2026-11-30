# Análisis reproducible: horas semanales de práctica en R vs. puntaje en evaluación (0-20)

# 1. Importar datos con ruta relativa y manejar valores faltantes
ruta_csv <- file.path("datos", "practica.csv")
if (!file.exists(ruta_csv)) {
  stop("No se encontró el archivo datos/practica.csv en el directorio de trabajo actual.")
}

datos_raw <- read.csv(
  ruta_csv,
  na.strings = c("", "NA", "N/A", "na", "ΝΑ"),
  stringsAsFactors = FALSE
)

names(datos_raw) <- trimws(names(datos_raw))
datos_raw$id <- trimws(datos_raw$id)
datos_raw$horas <- suppressWarnings(as.numeric(datos_raw$horas))
datos_raw$puntaje <- suppressWarnings(as.numeric(datos_raw$puntaje))

# 2. Verificar columnas requeridas, identificadores y rangos
cols_esperadas <- c("id", "horas", "puntaje")
if (!all(cols_esperadas %in% names(datos_raw))) {
  stop("Faltan columnas requeridas en datos/practica.csv.")
}

if (any(is.na(datos_raw$id)) || any(datos_raw$id == "") || any(duplicated(datos_raw$id))) {
  stop("Error en los identificadores 'id': hay valores vacíos, faltantes o duplicados.")
}

if (any(!is.na(datos_raw$horas) & datos_raw$horas < 0)) {
  stop("Existen valores de 'horas' menores que 0.")
}
if (any(!is.na(datos_raw$puntaje) & (datos_raw$puntaje < 0 | datos_raw$puntaje > 20))) {
  stop("Existen valores de 'puntaje' fuera del rango [0, 20].")
}

# 3. Conteo de registros y exclusión por pares completos
n_recibidos <- nrow(datos_raw)
excluidos <- datos_raw[is.na(datos_raw$horas) | is.na(datos_raw$puntaje), ]
datos_completos <- datos_raw[complete.cases(datos_raw[, c("horas", "puntaje")]), ]
n_analizados <- nrow(datos_completos)

if (n_analizados < 3) {
  stop("Insuficientes pares completos para realizar la prueba de correlación.")
}

# 4. (desviación estándar muestral)
media_horas <- mean(datos_completos$horas)
sd_horas <- sd(datos_completos$horas)
media_puntaje <- mean(datos_completos$puntaje)
sd_puntaje <- sd(datos_completos$puntaje)

resumen_df <- data.frame(
  n_recibidos = n_recibidos,
  n_excluidos = nrow(excluidos),
  ids_excluidos = ifelse(nrow(excluidos) > 0, paste(excluidos$id, collapse = "; "), "Ninguno"),
  n_analizados = n_analizados,
  media_horas = media_horas,
  sd_horas = sd_horas,
  media_puntaje = media_puntaje,
  sd_puntaje = sd_puntaje,
  stringsAsFactors = FALSE
)

# 5. Prueba bilateral de correlación de Pearson (alfa = 0.05)
prueba_pearson <- cor.test(
  x = datos_completos$horas,
  y = datos_completos$puntaje,
  method = "pearson",
  alternative = "two.sided",
  conf.level = 0.95
)

# 6. Crear carpeta resultados/ si no existe y exportar salidas
dir.create("resultados", showWarnings = FALSE, recursive = TRUE)

write.csv(resumen_df, file.path("resultados", "resumen.csv"), row.names = FALSE)

png(file.path("resultados", "dispersion.png"), width = 800, height = 550, res = 120)
plot(
  datos_completos$horas,
  datos_completos$puntaje,
  main = "Relación entre horas semanales de práctica y puntaje",
  xlab = "Horas semanales de práctica en R",
  ylab = "Puntaje en evaluación (0 a 20)",
  pch = 19,
  col = "#F472B6",
  xlim = c(0, max(datos_completos$horas) + 1),
  ylim = c(0, 20)
)
abline(lm(puntaje ~ horas, data = datos_completos), col = "#38BDF8", lwd = 2, lty = 2)
grid()
dev.off()

lineas_corr <- c(
  "Prueba bilateral de correlación de Pearson (alfa = 0.05)",
  "----------------------------------------------------------",
  paste("Registros recibidos:", n_recibidos),
  paste("Registros excluidos por datos faltantes:", nrow(excluidos),
        ifelse(nrow(excluidos) > 0, paste0("(", paste(excluidos$id, collapse = ", "), ")"), "")),
  paste("Pares completos analizados (n):", n_analizados),
  paste("Media horas (SD):", sprintf("%.4f (%.4f)", media_horas, sd_horas)),
  paste("Media puntaje (SD):", sprintf("%.4f (%.4f)", media_puntaje, sd_puntaje)),
  paste("Coeficiente r de Pearson:", sprintf("%.4f", unname(prueba_pearson$estimate))),
  paste("Estadístico t (df =", unname(prueba_pearson$parameter), "):", sprintf("%.4f", unname(prueba_pearson$statistic))),
  paste("Valor p:", format.pval(prueba_pearson$p.value, digits = 4, eps = 0.0001)),
  paste("IC 95% para r:", sprintf("[%.4f, %.4f]", prueba_pearson$conf.int[1], prueba_pearson$conf.int[2]))
)
writeLines(lineas_corr, con = file.path("resultados", "correlacion.txt"))

writeLines(capture.output(sessionInfo()), con = file.path("resultados", "sesion.txt"))

message("Análisis completado. Archivos generados en 'resultados/'.")