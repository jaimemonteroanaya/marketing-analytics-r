# =============================================================================
# Outdooring y PowerYS · ¿Qué impulsa la instalación de una app?
# Marketing in the Digital Age · Business Analytics (UAM)
#
# Regresión logística sobre datos de Google Play: cada fila es un usuario que
# vio una app de la empresa; installed = 1 si la acabó instalando.
# Se aplica el mismo análisis a dos empresas para comparar sus mercados.
# Ejecutar con la carpeta raíz del repositorio como directorio de trabajo.
# =============================================================================

# Variables explicativas:
#   urban      estilo de vida urbano (1 = nada urbano ... 7 = muy urbano)
#   age        edad del usuario
#   already    número de apps de la empresa que el usuario ya utiliza
#   rating     valoración de la app en Google Play
#   reviews    número de reseñas de la app
#   ad_dynamic 1 si el anuncio era dinámico, 0 si era estático
# Nota: la columna 'app' es el identificador de la app, no una medida, así que
# no se incluye como variable numérica en el modelo.

vars_continuas <- c("urban", "age", "already", "rating", "reviews")
formula_app <- installed ~ urban + age + already + rating + reviews + ad_dynamic

analizar_instalaciones <- function(datos, empresa) {
  cat("\n==========", empresa, "==========\n")
  cat("Tasa de instalación:", round(mean(datos$installed) * 100, 2), "%\n")

  # 1. Variable dummy para el tipo de anuncio (1 = dinámico, 0 = estático)
  datos$ad_dynamic <- as.numeric(datos$ad == "dynamic")

  # 2. Modelo principal: ¿qué variables son significativas? (p-valor < 0.05)
  modelo <- glm(formula_app, family = "binomial", data = datos)
  print(summary(modelo))

  # 3. Odds ratios: efecto de cada variable sobre las odds de instalar
  print(as.matrix(exp(modelo$coefficients)))

  # 4. Importancia relativa: reestimamos con las variables estandarizadas
  datos_std <- datos
  datos_std[, vars_continuas] <- scale(datos_std[, vars_continuas])
  modelo_std <- glm(formula_app, family = "binomial", data = datos_std)
  importancia <- sort(abs(modelo_std$coefficients[-1]))
  print(importancia)

  invisible(importancia)
}

# -----------------------------------------------------------------------------
# Outdooring (apps de actividades al aire libre)
# -----------------------------------------------------------------------------
load("data/U2 ex2.Rdata")        # objeto: customer_data_augmented
importancia_outdooring <- analizar_instalaciones(customer_data_augmented, "Outdooring")

# -----------------------------------------------------------------------------
# PowerYS (apps de productividad)
# -----------------------------------------------------------------------------
load("data/U2 ex3.Rdata")        # objeto: customer_data_augmented
importancia_powerys <- analizar_instalaciones(customer_data_augmented, "PowerYS")

# -----------------------------------------------------------------------------
# Gráfico: importancia relativa de cada factor en las dos empresas
# -----------------------------------------------------------------------------
orden <- c("already", "urban", "age", "rating", "reviews", "ad_dynamic")
comparacion <- rbind(Outdooring = importancia_outdooring[orden],
                     PowerYS = importancia_powerys[orden])

barplot(comparacion, beside = TRUE,
        names.arg = c("Apps ya usadas", "Urbano", "Edad", "Valoración", "Reseñas", "Anuncio dinámico"),
        col = c("darkgreen", "steelblue"),
        main = "Importancia relativa de cada factor en la instalación",
        ylab = "|Coeficiente estandarizado|",
        legend.text = TRUE, args.legend = list(x = "topright", bty = "n"))
