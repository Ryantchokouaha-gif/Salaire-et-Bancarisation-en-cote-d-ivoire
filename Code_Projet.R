#______________________Projet Microéconométrie_____________________________


setwd("C:/Users/DELL/Desktop/MASTER ECO-APPLIQUEE FRANCE/Mon  ANNEE/2e semestre/Microéconométrie/Projet")
  

#Importation des bibliothèques

library(readxl)
library(tidyverse)
library(MASS)
library(dplyr)
library (margins)
library(pROC)
library(haven)
library(miceadds)
library(psych)
library(sandwich)
library(formattable)
library(car)
library(carData)



#Importation de la BDD

ehcvm <- read_excel("ehcvm_bancarisation.xlsx")

dim(ehcvm)   #57 variables dans la base de données de départ.
str(ehcvm)

#Vu que la variable salaire avait des valeurs manquantes, on a constitué un sous groupe de personnes ayant déclaré leur salaire.

ehcvm_final <- subset(ehcvm, ehcvm$salaire != 0)
dim(ehcvm_final)  #Notre échantillon est constitué de 4564 individus.





table(ehcvm_final$bank)# On a 3244 bancarisé VS 1320 non bancarisé.

#FAITS STYLISES AUTOUR DE MES VARIABLES D' INTERET


#VARIABLE: Bancarisation

library(ggplot2)
library(dplyr)
library(scales)

# --- Préparation des données ---
df_bank <- ehcvm_final %>%
  count(bank) %>%
  mutate(
    pct     = n / sum(n) * 100,
    label_n = paste0("n = ", format(n, big.mark = "\u202f")),
    label_p = paste0(round(pct, 1), "%"),
    bank_label = ifelse(bank == 0, "Non bancarisé", "Bancarisé")
  )

# --- Palette web soft académique ---
col_bleu   <- "#2563AF"
col_corail <- "#E6643C"
col_bg     <- "#F8F9FC"
col_grid   <- "#E2E8F0"
col_text   <- "#1E2332"
col_muted  <- "#6E7888"

# --- Graphique ---
ggplot(df_bank, aes(x = bank_label, y = n, fill = bank_label)) +
  
  # Barres
  geom_col(width = 0.52, color = NA, show.legend = FALSE) +
  
  # Pourcentage AU-DESSUS de la barre
  geom_text(
    aes(label = label_p),
    vjust = -0.7,
    fontface = "bold",
    size = 4.8,
    color = col_text
  ) +
  
  # Effectif DANS la barre (en bas)
  geom_text(
    aes(label = label_n),
    vjust = 1.6,
    size = 3.6,
    color = "white",
    fontface = "italic"
  ) +
  
  # Couleurs cohérentes avec la couverture
  scale_fill_manual(values = c(
    "Non bancarisé" = col_corail,
    "Bancarisé"     = col_bleu
  )) +
  
  # Axe Y : format milliers
  scale_y_continuous(
    expand = expansion(mult = c(0, 0.12)),
    labels = label_number(big.mark = "\u202f")
  ) +
  
  # Titres
  labs(
    title    = "Répartition de la bancarisation",
    subtitle = "Côte d'Ivoire — EHCVM 2021–2022",
    x        = NULL,
    y        = "Effectif",
    caption  = "Source : EHCVM 2021–2022 (UEMOA / Banque Mondiale)"
  ) +
  
  # Thème épuré académique
  theme_minimal(base_size = 13) +
  theme(
    # Fond
    plot.background  = element_rect(fill = col_bg,   color = NA),
    panel.background = element_rect(fill = "white",  color = NA),
    panel.border     = element_rect(fill = NA, color = col_grid, linewidth = 0.6),
    
    # Grille
    panel.grid.major.y = element_line(color = col_grid, linewidth = 0.5),
    panel.grid.major.x = element_blank(),
    panel.grid.minor   = element_blank(),
    
    # Titres
    plot.title    = element_text(face = "bold", size = 15,
                                 color = col_text,  margin = margin(b = 4)),
    plot.subtitle = element_text(size = 10.5, color = col_muted,
                                 margin = margin(b = 14)),
    plot.caption  = element_text(size = 8, color = col_muted,
                                 hjust = 0, margin = margin(t = 10)),
    plot.margin   = margin(20, 24, 16, 20),
    
    # Axes
    axis.text.x  = element_text(size = 12, face = "bold", color = col_text),
    axis.text.y  = element_text(size = 9,  color = col_muted),
    axis.title.y = element_text(size = 10, color = col_muted, margin = margin(r = 8)),
    axis.ticks   = element_blank()
  )


#DIAGRAMME CIRCULAIRE.

df_pie <- ehcvm_final %>%
  count(bank) %>%
  mutate(
    pct        = n / sum(n) * 100,
    bank_label = ifelse(bank == 0, "Non bancarisé", "Bancarisé"),
    label      = paste0(bank_label, "\n",
                        round(pct, 1), "%\n",
                        "(n = ", format(n, big.mark = "\u202f"), ")")
  )

# --- Palette ---
col_bleu   <- "#2563AF"
col_corail <- "#E6643C"
col_bg     <- "#F8F9FC"
col_text   <- "#1E2332"
col_muted  <- "#6E7888"

# --- Graphique ---
ggplot(df_pie, aes(x = "", y = pct, fill = bank_label)) +
  
  geom_col(width = 1, color = "white", linewidth = 1.2) +
  
  # Transformation en camembert
  coord_polar(theta = "y", start = 0) +
  
  # Étiquettes dans les tranches
  geom_text(
    aes(label = label),
    position = position_stack(vjust = 0.5),
    size     = 4.0,
    fontface = "bold",
    color    = "white",
    lineheight = 1.3
  ) +
  
  scale_fill_manual(values = c(
    "Non bancarisé" = col_corail,
    "Bancarisé"     = col_bleu
  )) +
  
  labs(
    title    = "Répartition de la bancarisation",
    subtitle = "Côte d'Ivoire — EHCVM 2021–2022",
    fill     = NULL,
    caption  = "Source :Auteurs"
  ) +
  
  theme_void(base_size = 13) +
  theme(
    plot.background = element_rect(fill = col_bg, color = NA),
    plot.title      = element_text(face = "bold", size = 15,
                                   color = col_text, hjust = 0.5,
                                   margin = margin(b = 4)),
    plot.subtitle   = element_text(size = 10.5, color = col_muted,
                                   hjust = 0.5, margin = margin(b = 12)),
    plot.caption    = element_text(size = 8, color = col_muted,
                                   hjust = 0.5, margin = margin(t = 10)),
    legend.position = "none",
    plot.margin     = margin(20, 20, 16, 20)
  )

#VARIABLE SALAIRE

hist(ehcvm_final$salaire,
     col="yellow",
     main=paste("Histogramme du salaire"),
     xlab="Salaire en millionx de XOF",
     ylab="Effectifs",
     ylim=c(0,5000))

library(ggplot2)
library(dplyr)
library(scales)

# --- Statistiques clés ---
moy    <- mean(ehcvm_final$salaire, na.rm = TRUE)
med    <- median(ehcvm_final$salaire, na.rm = TRUE)
ec_typ <- sd(ehcvm_final$salaire, na.rm = TRUE)
n_obs  <- sum(!is.na(ehcvm_final$salaire))

# --- Palette web soft académique ---
col_bleu   <- "#2563AF"
col_corail <- "#E6643C"
col_bg     <- "#F8F9FC"
col_grid   <- "#E2E8F0"
col_text   <- "#1E2332"
col_muted  <- "#6E7888"

# --- Graphique ---
ggplot(ehcvm_final, aes(x = salaire)) +
  
  # Histogramme (effectifs)
  geom_histogram(
    bins      = 40,
    fill      = col_bleu,
    color     = "white",
    alpha     = 0.85,
    linewidth = 0.3
  ) +
  
  # Ligne moyenne
  geom_vline(xintercept = moy,
             color     = col_corail,
             linetype  = "dashed",
             linewidth = 0.9) +
  
  # Ligne médiane
  geom_vline(xintercept = med,
             color     = col_bleu,
             linetype  = "dotted",
             linewidth = 0.9) +
  
  # Annotation moyenne
  annotate("text",
           x      = moy, y = Inf,
           label  = paste0("Moy. = ",
                           format(round(moy, 2), big.mark = "\u202f"),
                           " M FCFA"),
           vjust  = 2.2, hjust = -0.08,
           size   = 3.2, color = col_corail, fontface = "bold") +
  
  # Annotation médiane
  annotate("text",
           x      = med, y = Inf,
           label  = paste0("Méd. = ",
                           format(round(med, 2), big.mark = "\u202f"),
                           " M FCFA"),
           vjust  = 4.5, hjust = -0.08,
           size   = 3.2, color = col_bleu, fontface = "bold") +
  
  # Bloc statistiques (coin haut droit)
  annotate("label",
           x     = Inf, y = Inf,
           label = paste0(
             "n         = ", format(n_obs, big.mark = "\u202f"), "\n",
             "Moy.  = ", round(moy, 2), " M FCFA\n",
             "Méd.  = ", round(med, 2), " M FCFA\n",
             "Éc.-t.  = ", round(ec_typ, 2), " M FCFA"
           ),
           hjust        = 1.05, vjust = 1.1,
           size         = 2.9,  color = col_text,
           fill         = "white", label.size = 0.4,
           label.padding = unit(0.45, "lines"),
           family       = "mono") +
  
  # Limites axe Y
  coord_cartesian(ylim = c(0, 5000)) +
  
  # Axes
  scale_x_continuous(
    labels = label_number(big.mark = "\u202f", suffix = " M"),
    expand = expansion(mult = c(0.01, 0.02))
  ) +
  scale_y_continuous(
    labels = label_number(big.mark = "\u202f"),
    expand = expansion(mult = c(0, 0.05))
  ) +
  
  # Titres
  labs(
    title    = "Histogramme du salaire",
    subtitle = "Côte d'Ivoire — EHCVM 2021–2022",
    x        = "Salaire en millions de XOF",
    y        = "Effectifs",
    caption  = "Source : EHCVM 2021–2022 (UEMOA / Banque Mondiale)"
  ) +
  
  # Thème
  theme_minimal(base_size = 12) +
  theme(
    plot.background  = element_rect(fill = col_bg,  color = NA),
    panel.background = element_rect(fill = "white", color = NA),
    panel.border     = element_rect(fill = NA, color = col_grid,
                                    linewidth = 0.6),
    panel.grid.major = element_line(color = col_grid, linewidth = 0.45),
    panel.grid.minor = element_blank(),
    plot.title       = element_text(face = "bold", size = 14,
                                    color = col_text,
                                    margin = margin(b = 4)),
    plot.subtitle    = element_text(size = 10, color = col_muted,
                                    margin = margin(b = 12)),
    plot.caption     = element_text(size = 7.5, color = col_muted,
                                    hjust = 0, margin = margin(t = 10)),
    axis.text        = element_text(size = 9,  color = col_muted),
    axis.title       = element_text(size = 10, color = col_muted),
    axis.ticks       = element_blank(),
    plot.margin      = margin(20, 24, 16, 20)
  )




#BOXPLOT 

boxplot(ehcvm_final$salaire ~ ehcvm_final$bank,
        horizontal=TRUE)




# --- Palette ---
col_bleu   <- "#2563AF"
col_corail <- "#E6643C"
col_bg     <- "#F8F9FC"
col_grid   <- "#E2E8F0"
col_text   <- "#1E2332"
col_muted  <- "#6E7888"

# --- Préparation ---
ehcvm_final <- ehcvm_final %>%
  mutate(bank_label = ifelse(bank == 0, "Non bancarisé", "Bancarisé"))

# --- Graphique ---
ggplot(ehcvm_final, aes(x = bank_label, y = salaire, fill = bank_label)) +
  
  geom_boxplot(
    width     = 0.45,
    outlier.shape  = 16,
    outlier.size   = 1.2,
    outlier.alpha  = 0.25,
    outlier.colour = col_muted,
    color     = col_text,
    linewidth = 0.45
  ) +
  
  # Zoom sur la zone lisible (0 à 5 millions)
  coord_flip(ylim = c(0, 5000000)) +
  
  scale_fill_manual(values = c(
    "Non bancarisé" = col_corail,
    "Bancarisé"     = col_bleu
  )) +
  
  scale_y_continuous(
    labels = label_number(big.mark = "\u202f", scale = 1e-6, suffix = " M"),
    breaks = seq(0, 5000000, by = 1000000)
  ) +
  
  labs(
    title    = "Dispersion du salaire selon le statut de bancarisation",
    subtitle = "Côte d'Ivoire — EHCVM 2021–2022  |  Zoom : 0 – 5 millions FCFA",
    x        = NULL,
    y        = "Salaire annuel (FCFA)",
    caption  = "Source : Auteurs à partir des données EHCVM 2021–2022 (UEMOA / Banque Mondiale)\nNote : Les valeurs extrêmes au-delà de 5 millions FCFA sont exclues du zoom."
  ) +
  
  theme_minimal(base_size = 12) +
  theme(
    legend.position  = "none",
    plot.background  = element_rect(fill = col_bg,  color = NA),
    panel.background = element_rect(fill = "white", color = NA),
    panel.border     = element_rect(fill = NA, color = col_grid,
                                    linewidth = 0.6),
    panel.grid.major.x = element_line(color = col_grid, linewidth = 0.45),
    panel.grid.major.y = element_blank(),
    panel.grid.minor   = element_blank(),
    plot.title       = element_text(face = "bold", size = 13,
                                    color = col_text, margin = margin(b = 4)),
    plot.subtitle    = element_text(size = 9.5, color = col_muted,
                                    margin = margin(b = 12)),
    plot.caption     = element_text(size = 7.5, color = col_muted,
                                    hjust = 0, margin = margin(t = 10)),
    axis.text        = element_text(size = 10, color = col_text),
    axis.title.x     = element_text(size = 10, color = col_muted,
                                    margin = margin(t = 8)),
    axis.ticks       = element_blank(),
    plot.margin      = margin(20, 24, 16, 20)
  )



#ESTIMATION DU MODELE LOGIT

##Nous lograrithmons le salaire

ehcvm_final$log_salaire <- log(ehcvm_final$salaire)

ehcvm_final$binary_var <- as.numeric(ehcvm_final$bank == 1)


##REGRESSION PROGRESSIVES

logit_model <- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire + ehcvm_final$sexe + ehcvm_final$age
                  + ehcvm_final$arrmal + ehcvm_final$educ_hi + ehcvm_final$telpor + ehcvm_final$internet 
                   + ehcvm_final$csp, family = binomial)




# MODÈLES LOGIT — mêmes spécifications
# ============================================================

logit_model1 <- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire,
               data   = ehcvm_final,
               family = binomial)
summary(logit_model1)
logit_model2 <- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe,
               data   = ehcvm_final,
               family = binomial)
summary(logit_model2)
logit_model3 <- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe+ehcvm_final$age,
               data   = ehcvm_final,
               family = binomial)

summary(logit_model3)

logit_model4 <- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe+ehcvm_final$age+ ehcvm_final$arrmal ,
                    data   = ehcvm_final,
                    family = binomial)

summary(logit_model4)
logit_model5<- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe+ehcvm_final$age+ ehcvm_final$arrmal+ehcvm_final$educ_hi,
               data   = ehcvm_final,
               family = binomial)
summary(logit_model5)

logit_model6<- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe+ehcvm_final$age+ ehcvm_final$arrmal+ehcvm_final$educ_hi+ehcvm_final$telpor,
                   data   = ehcvm_final,
                   family = binomial)

summary(logit_model6)


logit_model7<- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe+ehcvm_final$age+ ehcvm_final$arrmal+ehcvm_final$educ_hi+ehcvm_final$telpor+ ehcvm_final$internet,
                   data   = ehcvm_final,
                   family = binomial)
summary(logit_model7)

logit_model8<- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe+ehcvm_final$age+ ehcvm_final$arrmal+ehcvm_final$educ_hi+ehcvm_final$telpor+ ehcvm_final$internet+ehcvm_final$csp,
                   data   = ehcvm_final,
                   family = binomial)

summary(logit_model8)







summary(logit_model)

# Odds ratio for interpretation
exp(coef(logit_model))




#ESTIMATION DU MODELE PROBIT

probit_model <- glm(binary_var ~log_salaire + sexe + age +arrmal +educ_hi+ telpor + internet + csp, data = ehcvm_final, family = binomial(link = "probit"))
probit_model$coefficients



# MODÈLES PROBIT — mêmes spécifications
# ============================================================

probit_model1 <- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire,
                    data   = ehcvm_final,
                    family = binomial(link = "probit"))
summary(probit_model1)
probit_model2 <- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe,
                    data   = ehcvm_final,
                    family = binomial(link = "probit"))
summary(probit_model2)
probit_model3 <- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe+ehcvm_final$age,
                    data   = ehcvm_final,
                    family = binomial(link = "probit"))

summary(probit_model3)

probit_model4 <- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe+ehcvm_final$age+ ehcvm_final$arrmal ,
                    data   = ehcvm_final,
                    family = binomial(link = "probit"))

summary(probit_model4)
probit_model5<- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe+ehcvm_final$age+ ehcvm_final$arrmal+ehcvm_final$educ_hi,
                   data   = ehcvm_final,
                   family = binomial(link = "probit"))
summary(probit_model5)

probit_model6<- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe+ehcvm_final$age+ ehcvm_final$arrmal+ehcvm_final$educ_hi+ehcvm_final$telpor,
                   data   = ehcvm_final,
                   family = binomial(link = "probit"))

summary(probit_model6)


probit_model7<- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe+ehcvm_final$age+ ehcvm_final$arrmal+ehcvm_final$educ_hi+ehcvm_final$telpor+ ehcvm_final$internet,
                   data   = ehcvm_final,
                   family = binomial(link = "probit"))
summary(probit_model7)

probit_model8<- glm(ehcvm_final$binary_var ~ ehcvm_final$log_salaire +ehcvm_final$sexe+ehcvm_final$age+ ehcvm_final$arrmal+ehcvm_final$educ_hi+ehcvm_final$telpor+ ehcvm_final$internet+ehcvm_final$csp,
                   data   = ehcvm_final,
                   family = binomial(link = "probit"))

summary(probit_model8)








#ODDS-RATIOS
exp(probit_model$coefficients)

library(margins)
#Effets marginaux du Probit

margins(probit_model) ##A INTERPRETER.





# Installer si nécessaire
install.packages("gt")

library(gt)
library(dplyr)

# Créer un data frame avec tes résultats
effets <- data.frame(
  Variable = c("Log(salaire)", "Âge", "Sexe (2)", "Arrêt maladie",
               "Educ_hi2", "Educ_hi3", "Educ_hi4", "Educ_hi5",
               "Educ_hi6", "Educ_hi7", "Educ_hi8", "Educ_hi9",
               "Téléphone portable", "Internet",
               "CSP2", "CSP3", "CSP4", "CSP5", "CSP6"),
  Effet_marginal = c(0.05231, 0.003647, -0.01948, 0.02141,
                     0.153, 0.05812, 0.09229, -0.03458,
                     0.1564, 0.2381, 0.1603, 0.1351,
                     0.3102, 0.112,
                     -0.1763, -0.2402, -0.2815, -0.3705, -0.2577)
)

# Créer le tableau
tableau_gt <- effets %>%
  gt() %>%
  fmt_number(columns = Effet_marginal, decimals = 3) %>%
  cols_label(
    Variable = "Variable explicative",
    Effet_marginal = "Effet marginal (AME)"
  ) %>%
  tab_header(
    title = "Effets marginaux moyens - Modèle Probit",
    subtitle = "Variation de la probabilité de l'événement étudié"
  )

tableau_gt











### Comparaison des modèles POUR CHOISIR LE MEILLEUR
 ##  RECOURS AUX CRITERES BIC & AIC

logit_aic <- AIC(logit_model)
logit_bic<- BIC(logit_model)

probit_aic<-AIC(probit_model)
probit_bic<-BIC(probit_model)

#Selon ce critère, le meilleur modèle est celui qui minimise leur valeur
#Donc le Probit est meilleur que le Logit.


# Calculate pseudo R-squared for both models:

 logit_pseudo_r2 <- 1- (logit_model$deviance / logit_model$null.deviance)
probit_pseudo_r2 <- 1- (probit_model$deviance / probit_model$null.deviance)

#Le pseudo_R2 du Probit est supérieur à celui du Logit: D'où le Probit est meilleur.


#ESTIMATION DES VALEURS PREDICTES DES PROBABILITES
fitted_values <- data.frame( log_salaire = ehcvm_final$log_salaire, logit_fitted = predict(logit_model, type ="response"), probit_fitted = predict(probit_model, type = "response") )

fitted_values_long <- tidyr::gather(fitted_values, model, fitted_prob, logit_fitted, probit_fitted)



ggplot(fitted_values_long,aes(x = log_salaire,y = fitted_prob,color = model))+
  geom_point() +
  geom_smooth(method = "loess", se = FALSE) +
  labs(title = "Comparaison des valeurs ajustées des régressions Logit et Probit", x = "salaire", y =
         "Fitted Probabilities") +
  facet_wrap( ~model, scales = "free_y", ncol = 1)


min(ehcvm_final$csp)
max(ehcvm_final$csp)

#COMPARAISON GRAPHIQUE: COURBE ROC

roc_logit <- roc(ehcvm_final$binary_var, predict(logit_model, type = "response"))
roc_probit <- roc(ehcvm_final$binary_var, predict(probit_model, type = "response"))
plot(roc_logit, col = "blue", main = "Courbes ROC pour les models Logit et Probit Models")
lines(roc_probit, col = "red")
legend("bottomright", legend = c("Logit", "Probit"), col = c("blue", "red"), lwd = 2)
auc_logit <- auc(roc_logit)
auc_probit <- auc(roc_probit)

#Les 02 COURBES SONT CONFONDUES: On ne peut conclure.



###D'où par conclusion, pour déterminer l'effet que peut avoir le salaire sur le fait
#D'etre bancariser, le Modèle Probit est le plus adapté.

#Calcul des odd-ratio du probit.

#Code de la variable binaire Bancariser.

# Installer (une seule fois)
install.packages("openxlsx")

# Charger et exporter
library(openxlsx)
write.xlsx(ehcvm, "ehcvm_bancarisation.xlsx")




