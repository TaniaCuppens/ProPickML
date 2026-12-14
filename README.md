# ProPickML
ProPickML is a machine-learning based tool for chromatogram analysis in label-Free targeted Proteomics

ProPickML uses XGBoost models to acurately predict peptide peaks in your data 
In order to get predictions on your dataset we recommend running the full process from mzXML to Ml input file. 
We also recommend placing all code and mzXML files in one directory for ease of execution.

1. Convert Raw files into mzXML using proteoWizard
2. Run NEW_mzXML_to_csv.R on mzXML files
3. Use Make_graphs.R on the output to create chromatograms for each peptide and sample (optional)
4. Run NEW_csv_to_ml.R on the output summary csv files
5. Run NEW_ML_final_prep.R on output of step 4 to have final input tables for Machine learning
6. Run XGBoostModel.R with the datsets from dataset.zip to run the models and verify results. Add in your own preprocessed datasets to train a personnalized model.
7. Use xgb_urine.model or xgb_general.model to try out the pre-trained Urine specific and generalizable model on your data

### Column order of the pre-trained models

The model files do not store the feature names: predict() uses the columns by position, and a matrix with its columns in another order gives wrong predictions without any error.

- xgb_general.model expects the order written by NEW_ML_final_prep.R (the order of LongitudinalDataReady.csv).
- xgb_urine.model expects the order of trainUrineReady.csv (in datasets.zip): for each point of the window, the four Proportions columns, then the four Percent columns.

Select the columns by name before predicting with xgb_urine.model:

```r
library(xgboost)
ready <- read.csv("FullDataReady.csv")
urine_order <- setdiff(names(read.csv("trainUrineReady.csv", nrows = 1)), c("ID", "class"))
probability <- predict(xgb.load("xgb_urine.model"), as.matrix(ready[, urine_order]))
```

Please read comments carefully in each code file for precise instructions

Should you use the tool in your research please cite: 

ProPickML: Advancing Clinical Diagnostics with Automated Peak Picking in Label-Free Targeted Proteomics
Elloise Coyle, Mickaël Leclercq, Clarisse Gotti, Florence Roux-Dalvai, and Arnaud Droit
Journal of Proteome Research 2025 24 (1), 244-255
DOI: 10.1021/acs.jproteome.4c00689 

https://doi.org/10.1021/acs.jproteome.4c00689
