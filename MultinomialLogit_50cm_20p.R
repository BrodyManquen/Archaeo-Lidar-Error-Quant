## Multinomial Logit Regress
install.packages("easypackages")
install.packages("DescTools")
library(easypackages)
# library packages. Easypackages should automatically install those that not installed on any device
libraries("here", "tidyverse", "broom", "nnet", "gtsummary", "sjPlot", "ggeffects", "lmtest", "DescTools")

#get directory pathway
path <- "C:\\Users\\bmanq\\Box\\UT_AustinCoursework\\Spring2025\\AssessingLidar\\ConfMap_ArticleManuscript\\Reanalysis"

#prepare data for analysis
#errorPoints<-read_csv("C:\\Users\\bmanq\\Box\\UT_AustinCoursework\\Spring2025\\AssessingLidar\\ConfMap_ArticleManuscript\\Reanalysis")
errorPoints <- read_csv("C:\\Users\\bmanq\\Box\\UT_AustinCoursework\\Spring2025\\AssessingLidar\\ConfMap_ArticleManuscript\\Reanalysis\\data\\SamplePoints_50cm_20percent.csv")

## make Confidence Map factor, not numerical
errorPoints$CM <- factor(errorPoints$CM)
## Factorize Success_Er category with new label names
df_Error <- errorPoints %>%
  mutate(
    Success_Er = factor(Success_Er, 
                       labels = c("True Positive",
                                  "False Negative",
                                  "False Positive")),
    Type = factor(Type,
                  labels = c("Structure",
                             "Enclosure",
                             "Terrace",
                             "Wall",
                             "Road",
                             "Path",
                             "AOI",
                             "Other",
                             "Pit",
                             "Mound",
                             "Quarry",
                             "Mine",
                             "Threshing Floor",
                             "Cave or Shelter",
                             "Cistern")),
  )

# grab some basic statistics - unneeded but still useful to keep on hand
#n_pt <- errorPoints%>%summarize(n())
#n_pt
# get counts for points by CM
#cm_count <- errorPoints %>% group_by(CM) %>% summarize(n()) ##/520897)*100)
#cm_count
# get counts for points by Feature Type
#type_count <- errorPoints %>% group_by(Type) %>% summarize(n()) ##/520897)*100)
#type_count
# pull AOI counts specifically
#cm_aoi_count <- errorPoints %>% group_by(CM) %>% case_when(filter(Type=="AOI")%>%summarize(n()))
#cm_aoi_count
# combine CM & Type for counts
#cm_type_count <- errorPoints %>% group_by(CM, Type) %>% summarize(n())
#cm_type_count
##### is there a way to determine if some features are more likely to be in a certain CM level than others?####
#####   probably ####

## GLM
#### Prepare data for GLM
#errorGLM <- errorPoints #copy data frame
#unique(errorGLM$Success_Er)
#nrow(errorGLM)
head(errorPoints)
errorGLM <- errorPoints %>%
  mutate(
    Type = factor(Type,
                  labels = c("Structure",
                             "Enclosure",
                             "Terrace",
                             "Wall",
                             "Road",
                             "Path",
                             "AOI",
                             "Other",
                             "Pit",
                             "Mound",
                             "Quarry",
                             "Mine",
                             "Threshing Floor",
                             "Cave or Shelter",
                             "Cistern")),
  )
head(errorGLM)
# make Success/Error a binary
errorGLM$Success_Er[errorGLM$Success_Er==1] <- 1
errorGLM$Success_Er[errorGLM$Success_Er==2|errorGLM$Success_Er==3] <- 0

# rename all small feature categories "Other"   
errorGLM$Type[errorGLM$Type=="AOI"|errorGLM$Type=="Cave or Shelter"|errorGLM$Type=="Cistern"
              |errorGLM$Type=="Mine"|errorGLM$Type=="Mound"|errorGLM$Type=="Path"
              |errorGLM$Type=="Pit"|errorGLM$Type=="Quarry"|errorGLM$Type=="Road"
              |errorGLM$Type=="Threshing Floor"] <- "Other"
# rename enclosure to "Wall" because they functionally appear as walls
errorGLM$Type[errorGLM$Type=="Enclosure"]<-"Wall"
# remove unused or extraneous categories
errorGLM$Type[errorGLM$Type=="Natural"|errorGLM$Type=="Cave or Shelter"|errorGLM$Type=="Cistern"|errorGLM$Type=="Road"]<-NA
# rename SlopeCombo to Slope for clarity
#colnames(errorGLM)[which(names(errorGLM) == "SlopeCombo")] <- "Slope"

#Factorize elements
errorGLM$Success_Er<-as.factor(errorGLM$Success_Er)
errorGLM$Type<-as.factor(errorGLM$Type)
#errorGLM$IslandCode<-as.factor(errorGLM$IslandCode) ##island code raster removed for analysis
#errorGLM$UUID<-as.factor(errorGLM$UUID)             ##UUID removed
#errorGLM$PosNeg<-as.factor(errorGLM$PosNeg)         ##PosNeg removed

## Logit Models using glm from {stats} base package
head(errorGLM) #review the structure of the dataset

# Null Model
null <- glm(Success_Er ~ 1, family = binomial(link="logit"), data=errorGLM)
summary(null)

# Model 1: CM Only
model_1 <- glm(Success_Er ~ CM, family = binomial(link="logit"), data=errorGLM)
summary(model_1)
tab_model(model_1, use.viewer = FALSE, dv.labels = "")
(pseudr2_lm1 <- PseudoR2(model_1, which="all") %>% tibble()%>%
    mutate(Type=c("McFadden", "McFaddenAdj", "CoxSnell", "Nagelkerke", "AldrichNelson", "VeallZimmermann", 
                  "Efron", "McKelveyZavonia", "Tjur", "AIC", "BIC", "logLikelihood", "logLikelihoodNull", "G2")) %>%
    relocate(Type))
CI_m1 <- exp(confint(model_1))[-1,]
## Forest diagram
model_1_plot <- plot_model(model_1, axis.lim=c(min(CI_m1), max(CI_m1)),
                          show.values = TRUE, value.offset = .4, value.size=4,
                          axis.labels = "", title = "Classification Success by CM",
                          dot.size=3,
                          line.size=1.25,
                          width=0.25,
                          vline.color = "red")
model_1_plot

# Model 2: Type Only
model2 <- glm(Success_Er ~ Type, family = binomial(link="logit"), data=errorGLM)
summary(model2)
tab_model(model2, use.viewer = FALSE, dv.labels = "")
(pseudr2_lm1 <- PseudoR2(model2, which="all") %>% tibble()%>%
    mutate(Type=c("McFadden", "McFaddenAdj", "CoxSnell", "Nagelkerke", "AldrichNelson", "VeallZimmermann", 
                  "Efron", "McKelveyZavonia", "Tjur", "AIC", "BIC", "logLikelihood", "logLikelihoodNull", "G2")) %>%
    relocate(Type))
CI_m2 <- exp(confint(model2))[-1,]
## Forest diagram
model2_plot <- plot_model(model2, axis.lim=c(min(CI_m2), max(CI_m2)),
                          show.values = TRUE, value.offset = .4, value.size=4,
                          axis.labels = "", title = "Classification Success by Type",
                          dot.size=3,
                          line.size=1.25,
                          width=0.25,
                          vline.color = "red")
model2_plot

# Model 3: Slope Only
model3 <- glm(Success_Er ~ Slope, family = binomial(link="logit"), data=errorGLM)
summary(model3)
tab_model(model3, use.viewer = FALSE, dv.labels = "")
(pseudr2_lm1 <- PseudoR2(model3, which="all") %>% tibble()%>%
    mutate(Type=c("McFadden", "McFaddenAdj", "CoxSnell", "Nagelkerke", "AldrichNelson", "VeallZimmermann", 
                  "Efron", "McKelveyZavonia", "Tjur", "AIC", "BIC", "logLikelihood", "logLikelihoodNull", "G2")) %>%
    relocate(Type))
CI_m3 <- exp(confint(model3))[-1,]
## Forest diagram
model3_plot <- plot_model(model3, axis.lim=c(min(CI_m3), max(CI_m3)),
                          show.values = TRUE, value.offset = .4, value.size=4,
                          axis.labels = "", title = "Classification Success by Slope",
                          dot.size=3,
                          line.size=1.25,
                          width=0.25,
                          vline.color = "red")
model3_plot

# Model 4: CM+Type+Slope
model4 <- glm(Success_Er ~ CM+Type+Slope, family = binomial(link="logit"), data=errorGLM)
summary(model4)
tab_model(model4, use.viewer = FALSE, dv.labels = "")
(pseudr2_lm1 <- PseudoR2(model4, which="all") %>% tibble()%>%
    mutate(Type=c("McFadden", "McFaddenAdj", "CoxSnell", "Nagelkerke", "AldrichNelson", "VeallZimmermann", 
                  "Efron", "McKelveyZavonia", "Tjur", "AIC", "BIC", "logLikelihood", "logLikelihoodNull", "G2")) %>%
    relocate(Type))
CI_m4 <- exp(confint(model4))[-1,]
## Forest diagram
model4_plot <- plot_model(model4, axis.lim=c(min(CI_m4), max(CI_m4)),
                          show.values = TRUE, value.offset = .4, value.size=4,
                          axis.labels = "", title = "Classification Success by CM, Feature Type, and Slope",
                          dot.size=3,
                          line.size=1.25,
                          width=0.25,
                          vline.color = "red")
model4_plot

# Model 5: CM+Type
model5 <- glm(Success_Er ~ CM+Type, family = binomial(link="logit"), data=errorGLM)
summary(model5)
tab_model(model5, use.viewer = FALSE, dv.labels = "")
(pseudr2_lm1 <- PseudoR2(model5, which="all") %>% tibble()%>%
    mutate(Type=c("McFadden", "McFaddenAdj", "CoxSnell", "Nagelkerke", "AldrichNelson", "VeallZimmermann", 
                  "Efron", "McKelveyZavonia", "Tjur", "AIC", "BIC", "logLikelihood", "logLikelihoodNull", "G2")) %>%
    relocate(Type))
CI_m5 <- exp(confint(model5))[-1,]
## Forest diagram
model5_plot <- plot_model(model5, axis.lim=c(min(CI_m5), max(CI_m5)),
                           show.values = TRUE, value.offset = .4, value.size=4,
                           axis.labels = "", title = "Classification Success by CM and Feature Type",
                           dot.size=3,
                           line.size=1.25,
                           width=0.25,
                           vline.color = "red")
model5_plot

# Model 6: CM+Slope
model6 <- glm(Success_Er ~ CM+Slope, family = binomial(link="logit"), data=errorGLM)
summary(model6)
tab_model(model6, use.viewer = FALSE, dv.labels = "")
(pseudr2_lm1 <- PseudoR2(model6, which="all") %>% tibble()%>%
    mutate(Type=c("McFadden", "McFaddenAdj", "CoxSnell", "Nagelkerke", "AldrichNelson", "VeallZimmermann", 
                  "Efron", "McKelveyZavonia", "Tjur", "AIC", "BIC", "logLikelihood", "logLikelihoodNull", "G2")) %>%
    relocate(Type))
CI_m6 <- exp(confint(model6))[-1,]
## Forest diagram
model6_plot <- plot_model(model6, axis.lim=c(min(CI_m6), max(CI_m6)),
                          show.values = TRUE, value.offset = .4, value.size=4,
                          axis.labels = "", title = "Classification Success by CM and Slope",
                          dot.size=3,
                          line.size=1.25,
                          width=0.25,
                          vline.color = "red")
model6_plot

# Model 7: Type+Slope
model7 <- glm(Success_Er ~ Type+Slope, family = binomial(link="logit"), data=errorGLM)
summary(model7)
tab_model(model7, use.viewer = FALSE, dv.labels = "")
(pseudr2_lm1 <- PseudoR2(model7, which="all") %>% tibble()%>%
    mutate(Type=c("McFadden", "McFaddenAdj", "CoxSnell", "Nagelkerke", "AldrichNelson", "VeallZimmermann", 
                  "Efron", "McKelveyZavonia", "Tjur", "AIC", "BIC", "logLikelihood", "logLikelihoodNull", "G2")) %>%
    relocate(Type))
CI_m7 <- exp(confint(model7))[-1,]
## Forest diagram
model7_plot <- plot_model(model7, axis.lim=c(min(CI_m7), max(CI_m7)),
                          show.values = TRUE, value.offset = .4, value.size=4,
                          axis.labels = "", title = "Classification Success by Feature Type and Slope",
                          dot.size=3,
                          line.size=1.25,
                          width=0.25,
                          vline.color = "red")
model7_plot

