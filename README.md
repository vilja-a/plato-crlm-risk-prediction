# plato-crlm-risk-prediction

## Individualised and Time-Dependent Prediction of Recurrence After Colorectal Cancer Liver Metastasis Resection

This repository contains source code for the evaluation of clinical risk scores predicting recurrence after colorectal cancer liver metastasis resection.

The folder /source_code/ contains the code for clinical risk score evaluation and description of data

1. Set-up and read-in the data
2. Data description: summary table, survival descriptions, cumulative incidence plots, competing risks
3. Missing data imputations
4. Discrimination analysis
5. Model recalibrations including net benefit and calibration with bootstrapping
6. External validation of recalibrated models in independent cohort
7. Description of data required for running all the code
8. Model coefficients of recalibrated models

#

# PLATO - Personalised Liver metastases risk AssessmenT in Oncology

The web calculator **PLATO** is available at www.plato-calc.org and https://plato-crlm-risk-prediction.serve.scilifelab.se/app/plato-crlm-risk-prediction

PLATO (Personalised Liver metastases risk AssessmenT in Oncology) is an online research tool for investigating and comparing published prognostic scores after resection of colorectal cancer liver metastases (CRLM). It maps risk categories from seven published scores to recurrence probabilities at 1, 2 and 3 years, derived from previously developed and externally validated logistic regression models.

**Research use only.** PLATO is intended exclusively for scientific research and methodological evaluation. It is not a medical device, is not CE-marked, and is not intended for diagnosis, prognosis, patient counselling or treatment decisions in individual patients. No patient data are stored or transmitted. Anyone who adapts the open-source code for clinical use is responsible for meeting applicable regulatory requirements.

## Publication

The development and validation of PLATO are described in:

> Viljamaa A, Baumgartner R, Strandberg R, et al. Individualised and Time-Dependent
> Prediction of Recurrence After Colorectal Cancer Liver Metastases Resection.
> *medRxiv* 2026. Preprint. https://doi.org/10.64898/2026.11.04.26367191

If you use PLATO or this code, please cite the publication above.

## Repository contents

  1. The code of the Shiny app at /plato_app/app.R ; the app can be run locally using RStudio.
  2. The data and images needed for running the app are located in the folder /plato_app/.

**Evaluated risk scores:**
- Fong score, Fong et al. 1999: https://doi.org/10.1097/00000658-199909000-00004
- GAME score, Margonis et al. 2018 https://doi.org/10.1002/bjs.10838
- Helsinki score, Reijoinen et al. 2023 https://doi.org/10.1111/apm.13305
- Konopke score, Konople et al. 2008: https://doi.org/10.1111/j.1478-3231.2008.01845.x
- m-CS, Brudvik et al. 2019: https://doi.org/10.1097/sla.0000000000002319
- Nagashima score, Nagashima et al. 2006: https://doi.org/10.3748/wjg.v12.i39.6305
- Nordlinger score, Nordlinger et al. 1996: http://www.ncbi.nlm.nih.gov/pubmed/8608500
