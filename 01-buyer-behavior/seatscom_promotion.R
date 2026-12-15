# =============================================================================
# Seatscom · ¿Qué clientes responden a una promoción online?
# Marketing in the Digital Age · Business Analytics (UAM)
#
# Regresión logística: compra (1) o no compra (0) del sofá en promoción.
# Ejecutar con la carpeta raíz del repositorio como directorio de trabajo.
# =============================================================================

load("data/U2 ex1.Rdata")        # objeto: promo_data

mean(promo_data$purchase)        # tasa de compra (evento poco frecuente)

# -----------------------------------------------------------------------------
# 1. Modelo logit
# -----------------------------------------------------------------------------
modelformula <- purchase ~ hhold_size + age + numberofads + price + income.level + gender

model_estimated <- glm(modelformula, family = "binomial", data = promo_data)
summary(model_estimated)         # significatividad (p-valor < 0.05)

# -----------------------------------------------------------------------------
# 2. Odds ratios: cambio % en las odds de compra por cada unidad adicional
# -----------------------------------------------------------------------------
as.matrix(exp(model_estimated$coefficients)) - 1

# -----------------------------------------------------------------------------
# 3. Importancia relativa: mismo modelo con las variables estandarizadas
# -----------------------------------------------------------------------------
promo_data_std <- promo_data
promo_data_std[, 2:7] <- scale(promo_data_std[, 2:7])

model_estimated_std <- glm(modelformula, family = "binomial", data = promo_data_std)
summary(model_estimated_std)

sort(abs(model_estimated_std$coefficients))
