
# ****************************************************************************************************************************************************** 
#                                                                       DATA CHARACTHERISTICS
# ****************************************************************************************************************************************************** 

# Import data
library(tidyverse)
df_Karo <- read_csv('./KaroLiver_data.csv')
head(df_Karo)

df_CM <- read_csv('./OSLO_COMET_data.csv')
head(df_CM)


# summary table
library(gtsummary)
df_Karo %>%
  tbl_summary(type = all_dichotomous() ~ "categorical")


# survival characteristics (repeat for both cohorts)
library(survival)
library(survminer)

# median follow-up in months
fit <- survfit(Surv(RFS/30.44, 1 - Recurrence_status) ~ 1, data = df_Karo)
print(fit)

# median time to recurrence in months
fit <- survfit(Surv(RFS/30.44, Recurrence_status) ~ 1, data = df_Karo[df_Karo$Recurrence_status==1,])
print(fit)

# median recurrence free survival in months
fit <- survfit(Surv(RFS/30.44, Recurrence_status) ~ 1, data = df_Karo) 
print(fit)
summary(fit, times = c(44.9)) # recurrence at median follow-up which is 44.9 in this cohort

# median recurrence free survival in years
fit <- survfit(Surv(RFS/365.25, Recurrence_status) ~ 1, data = df_Karo)
summary(fit, times = c(0.5, 1:10))

# cumulative incidence plot of recurrence-free survival
library(ggplot2)
library(ggthemes)
library(ggsurvfit)

df_CM$Cohort <- c(rep('CoMet', nrow(df_CM))) 
df_Karo$Cohort <- c(rep('KaroLiver', nrow(df_Karo))) 

cuminc_plot <- rbind(df_CM[, c('RFS','Recurrence_status', 'Cohort')], df_Karo[, c('RFS','Recurrence_status', 'Cohort')])


fit <- survfit(Surv(RFS/365.25, Recurrence_status) ~ Cohort, data = cuminc_plot) # in years
surv_pvalue(fit)
summary(fit, times = c(0.5, 1:10))

ggsurvfit(fit, type = "risk")+
  add_risktable()+
  theme_bw()+
  scale_color_manual(values=c("Cohort=CoMet" = "#56B4E9", "Cohort=KaroLiver"= "#D55E00"))+
  add_censor_mark(size = 2, alpha = 0.2, values=c("Cohort=CoMet" ="#56B4E9","Cohort=KaroLiver"= "#D55E00")) +
  add_quantile(y_value = 0.5, color = "#999999", linewidth = 0.8) +
  labs(
    y = "Cumulative incidence (RFS)",
    x = "Years"
  )+
  ylim(0,1)+
  scale_x_continuous(breaks = c(0:9), limits = c(0,9))


# compare the cohorts 

#A effect size
library(tableone)
#A effect size
vars <- c("Age", # age
          "Sex", # sex
          "KRAS_NRAS_tbl", # NRAS/KRAS mutational status
          "BRAF_cat", # BRAF mutational status
          "Right_sided", # right vs. left sided
          "pT_status", # pT stage
          "pN_status", # pN stage
          "Synchronous", # synchrnous/metachronous
          "MetCount", # number of mets
          "LargMetSize_mm", # size of the mets
          "Neoadj", # neoadj 
          "preoperative_CEA_ugL", # cea
          "ResectionMargin_mm")

fact_vars <- c("Sex", # sex
               "KRAS_NRAS_tbl", # NRAS/KRAS mutational status
               "BRAF_cat", # BRAF mutational status
               "Right_sided", # right vs. left sided
               "pT_status", # pT stage
               "pN_status", # pN stage
               "Synchronous",
               "Neoadj",
               "MetCount",
               "Cohort")

nonnormal <- c("Age","LargMetSize_mm", "preoperative_CEA_ugL", "ResectionMargin_mm")

# combine the cohort tables, inlcluding the following variables
df_cohorts <- rbind(
  df_CM[,vars],
  df_Karo[,vars]
)

# recode the variables
df_cohorts$pT_status <- ifelse(df_cohorts$pT_status==0, '0',
                               ifelse(df_cohorts$pT_status%in%c(1, 2), '1-2',
                                      ifelse(df_cohorts$pT_status==3, '3',
                                             ifelse(df_cohorts$pT_status==4, '4', NA))))
df_cohorts$pN_status <- ifelse(df_cohorts$pN_status%in%c(1,2), '1-2',
                               ifelse(df_cohorts$pN_status==0, '0',NA))
df_cohorts$MetCount <- ifelse(df_cohorts$MetCount==1, '1',
                              ifelse(df_cohorts$MetCount%in%c(2,3,4,5), '2-5',
                                     ifelse(df_cohorts$MetCount%in%c(6,7,8,9,10), '6-10',
                                            ifelse(df_cohorts$MetCount>=11, '>=11', NA))))

# stnadardized mean difference
library(tableone)
tab <- CreateTableOne(vars = vars, strata = "Cohort", data = df_cohorts, factorVars = fact_vars, test = T)
print(tab, smd = TRUE, nonnormal = nonnormal, exact = fact_vars, showAllLevels = TRUE)

# variance ratio
vr <- sapply(nonnormal, function(v) {
  var(df_cohorts[[v]][df_cohorts$Cohort == "KaroLiver"], na.rm = TRUE) /
    var(df_cohorts[[v]][df_cohorts$Cohort == "CoMet"], na.rm = TRUE)
})
round(vr, 2)


# Quality control for model re-calibration cohort

# association between RFS and OS
conc <- concordance(Surv(OS, Death_status) ~ RFS, data = df_Karo)
c_idx <- conc$concordance
se <- sqrt(conc$var)
tau <- 2*c_idx-1
tau_se <- 2*se
tau_lower  <- tau-1.96*tau_se
tau_upper  <- tau+1.96*tau_se
z <- (c_idx - 0.5) / se
p_val <- 2 * pnorm(-abs(z)) # wald test

cbind(tau, tau_se, tau_lower, tau_upper, c_idx, se, p_val)

# lost ot follow-up
df_Karo%>%
  filter(Death_status==0  & Progression_status == 0 & OS <= 3*365.25)

# death before relapse
df_Karo%>%
  filter(Death_status==1 & Progression_status == 0 & OS < 3*365.25)

# evaluate competing risks
df_Karo <- df_Karo%>%
  mutate(competing_risks=case_when(Recurrence_status==0&Death_status==0~0,
                                   Recurrence_status==1&Death_status==0~1,
                                   Recurrence_status==1&Death_status==1~1, # Recurrence before death
                                   Recurrence_status==0&Death_status==1~2))

cmprsk::timepoints(cmprsk::cuminc(df_Karo$OS/365.25, df_Karo$competing_risks == 1), c(1:10)) # not adjusting for competing events
cmprsk::timepoints(cmprsk::cuminc(df_Karo$OS/365.25, df_Karo$competing_risks), c(1:10)) # adjusting

## -------------------------------------------------------------------------------------------------------------------------------------------------
