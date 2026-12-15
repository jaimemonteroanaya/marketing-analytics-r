# =============================================================================
# Lynx Supermarkets · Segmentación de clientes de una cadena de descuento
# Marketing in the Digital Age · Business Analytics (UAM)
#
# Diferencias entre grupos (t-test, ANOVA, chi-cuadrado) y segmentación con
# clúster jerárquico (método de Ward).
# Ejecutar con la carpeta raíz del repositorio como directorio de trabajo.
# =============================================================================

load("data/exercises_data.Rdata")        # objeto: lynx

# =====================================================================
# 1. VARIABLES DE SEGMENTACIÓN VS DESCRIPCIÓN
# =====================================================================
# Segmentación (el "por qué" compran): avexp, purchfreq, price, assortment,
#                                      quality, willingness
# Descripción (el "quiénes son"):      habitat, gender, age, followers

# =====================================================================
# 2. GASTO MEDIO Y FRECUENCIA DE COMPRA SEGÚN GÉNERO, HÁBITAT Y EDAD
# =====================================================================
# Género y hábitat (2 grupos -> test t). Primero comparamos varianzas.
var.test(avexp ~ gender, data = lynx)
t.test(avexp ~ gender, data = lynx, var.equal = FALSE)
var.test(purchfreq ~ gender, data = lynx)
t.test(purchfreq ~ gender, data = lynx, var.equal = FALSE)

var.test(avexp ~ habitat, data = lynx)
t.test(avexp ~ habitat, data = lynx, var.equal = FALSE)
var.test(purchfreq ~ habitat, data = lynx)
t.test(purchfreq ~ habitat, data = lynx, var.equal = FALSE)

# Edad (4 grupos -> ANOVA)
summary(aov(avexp ~ age, data = lynx))
summary(aov(purchfreq ~ age, data = lynx))

# =====================================================================
# 3. IMPORTANCIA DE PRECIO, SURTIDO Y CALIDAD SEGÚN EL PERFIL
# =====================================================================
for (atributo in c("price", "assortment", "quality")) {
  cat("\n---", atributo, "---\n")
  print(t.test(lynx[[atributo]] ~ lynx$gender, var.equal = FALSE))
  print(t.test(lynx[[atributo]] ~ lynx$habitat, var.equal = FALSE))
  print(summary(aov(lynx[[atributo]] ~ lynx$age)))
}

# =====================================================================
# 4. CANAL ONLINE: ¿EN QUÉ HÁBITAT CENTRAR LA LOGÍSTICA?
# =====================================================================
table(lynx$willingness, lynx$habitat)
chisq.test(table(lynx$willingness, lynx$habitat))

# =====================================================================
# 5. PERFIL PARA UNA CAMPAÑA EN REDES SOCIALES
# =====================================================================
# ¿Tienen más seguidores los clientes dispuestos a comprar online?
var.test(followers ~ willingness, data = lynx)
t.test(followers ~ willingness, data = lynx, var.equal = FALSE)

# =====================================================================
# 6. CLÚSTER JERÁRQUICO (WARD) CON LAS VARIABLES DE SEGMENTACIÓN
# =====================================================================
# Pasamos 'willingness' a dummy (1 = Yes) y estandarizamos (media 0, desv. 1)
lynx$willingnessD <- as.numeric(lynx$willingness == "Yes")
vars_para_segmentar <- c("avexp", "purchfreq", "price", "assortment", "quality", "willingnessD")

lynx_std <- lynx
lynx_std[, vars_para_segmentar] <- scale(lynx_std[, vars_para_segmentar])

distance_matrix <- dist(lynx_std[, vars_para_segmentar], method = "euclidean")
fit <- hclust(distance_matrix, method = "ward.D")

# Dendrograma para decidir el número de segmentos
plot(fit, labels = FALSE, hang = -1, ylab = "Height", xlab = "Clientes", sub = "",
     main = "Lynx Supermarkets: dendrograma (Ward)")
ngroups <- 3
rect.hclust(fit, k = ngroups, border = c("darkorange", "steelblue", "darkgreen"))

lynx$cluster_group <- cutree(fit, k = ngroups)

# =====================================================================
# 7. PERFIL DE CADA SEGMENTO
# =====================================================================
# Medias de las variables numéricas por segmento
t_clust <- aggregate(lynx[, c("avexp", "purchfreq", "price", "assortment", "quality", "followers")],
                     by = list(segment = lynx$cluster_group), FUN = mean)

# Porcentaje de clientes dispuestos a comprar online y de hábitat urbano
t_willingness <- table(lynx$cluster_group, lynx$willingness)
percentage_willing <- t_willingness[, "Yes"] / rowSums(t_willingness) * 100

t_habitat <- table(lynx$cluster_group, lynx$habitat)
percentage_urban <- t_habitat[, "Urban"] / rowSums(t_habitat) * 100

segments <- cbind(t_clust, size = as.vector(table(lynx$cluster_group)),
                  percentage_willing, percentage_urban)
round(segments, 2)

# Distribución por edad y género de cada segmento (%)
round(prop.table(table(lynx$cluster_group, lynx$age), 1) * 100, 1)
round(prop.table(table(lynx$cluster_group, lynx$gender), 1) * 100, 1)
