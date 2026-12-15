# =============================================================================
# Canyonero Motor Company · ¿A qué clientes dirigirse en Europa?
# Marketing in the Digital Age · Business Analytics (UAM)
#
# Segmentación con clúster jerárquico (método de Ward) sobre los suscriptores
# de una newsletter de coches, y perfil de cada segmento.
# Ejecutar con la carpeta raíz del repositorio como directorio de trabajo.
# =============================================================================

load("data/exercises_data.Rdata")        # objeto: canyonero

# =====================================================================
# 1. CLÚSTER JERÁRQUICO CON LAS VARIABLES DE SEGMENTACIÓN
# =====================================================================
# Segmentación (el "por qué" compran): disposición a pagar (wtp) e importancia
# de la seguridad, el confort de conducción, las prestaciones SUV y el diseño.
vars_seg_canyonero <- c("wtp", "safety", "driving", "suv", "design")

# Estandarizamos para que todas pesen igual (wtp está en euros)
canyonero_std <- canyonero
canyonero_std[, vars_seg_canyonero] <- scale(canyonero_std[, vars_seg_canyonero])

distance_matrix_canyonero <- dist(canyonero_std[, vars_seg_canyonero], method = "euclidean")
fit_canyonero <- hclust(distance_matrix_canyonero, method = "ward.D")

# Dendrograma: elegimos k donde está el mayor salto vertical
plot(fit_canyonero, labels = FALSE, hang = -1, ylab = "Height", xlab = "Clientes", sub = "",
     main = "Canyonero: dendrograma (Ward)")
ngroups_canyonero <- 3
rect.hclust(fit_canyonero, k = ngroups_canyonero, border = c("darkorange", "steelblue", "darkgreen"))

canyonero$cluster_group <- cutree(fit_canyonero, k = ngroups_canyonero)

# =====================================================================
# 2. PERFIL DE CADA SEGMENTO
# =====================================================================
# Medias de las variables de segmentación y de descripción
t_clust_canyonero <- aggregate(canyonero[, c("wtp", "safety", "driving", "suv", "design",
                                             "income", "hsize", "age")],
                               by = list(segment = canyonero$cluster_group), FUN = mean)

# Porcentaje de clientes urbanos y de hombres en cada segmento
t_habitat_canyonero <- table(canyonero$cluster_group, canyonero$habitat)
percentage_urban_canyonero <- t_habitat_canyonero[, "Urban"] / rowSums(t_habitat_canyonero) * 100

t_gender_canyonero <- table(canyonero$cluster_group, canyonero$gender)
percentage_male_canyonero <- t_gender_canyonero[, "Male"] / rowSums(t_gender_canyonero) * 100

segments_canyonero <- cbind(t_clust_canyonero, size = as.vector(table(canyonero$cluster_group)),
                            percentage_urban_canyonero, percentage_male_canyonero)
round(segments_canyonero, 2)
