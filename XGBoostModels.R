library(readr)
library(xgboost)

##import data
#Datasets available in github
trainUrineReady<-read_csv("your/file/trainUrineReady.csv")
UrineDataReady<-read_csv("your/file/UrineDataReady.csv")
SemenDataReady<-read_csv("your/file/SemenDataReady.csv")
FullPatientDataReady<-read_csv("your/file/FullPatientDataReady.csv")
FullPlasmaReady<-read_csv("your/file/FullPlasmaDataReady.csv")
LongitudinalDataReady<-read_csv("your/file/LongitudinalDataReady.csv")


# MCC computed here: mltools was archived on CRAN
mcc <- function(preds, actuals) {
  # as.numeric: with integer counts, the products overflow (NA) on these data sets
  tp <- as.numeric(sum(preds == 1 & actuals == 1)); tn <- as.numeric(sum(preds == 0 & actuals == 0))
  fp <- as.numeric(sum(preds == 1 & actuals == 0)); fn <- as.numeric(sum(preds == 0 & actuals == 1))
  denominator <- sqrt((tp + fp) * (tp + fn) * (tn + fp) * (tn + fn))
  # 0 when a class is never predicted or never observed, as in mltools::mcc
  if (denominator == 0) return(0)
  (tp * tn - fp * fn) / denominator
}

##Urine specific model
train_dataset = xgb.DMatrix(data = as.matrix(trainUrineReady[, setdiff(names(trainUrineReady), c("ID", "class"))]), label = as.numeric(as.logical(trainUrineReady$class)))
test_dataset  = xgb.DMatrix(data = as.matrix(UrineDataReady [, colnames(train_dataset)]), label = as.numeric(as.logical(UrineDataReady$class)))
test_dataset2  = xgb.DMatrix(data = as.matrix(SemenDataReady [, colnames(train_dataset)]), label = as.numeric(as.logical(SemenDataReady$class)))
test_dataset3  = xgb.DMatrix(data = as.matrix(FullPatientDataReady [, colnames(train_dataset)]), label = as.numeric(as.logical(FullPatientDataReady$class)))


params <- list(booster = "gbtree", objective = "binary:logistic", eta=0.2, gamma=0, max_depth=8, min_child_weight=3, subsample=1, colsample_bytree=1)
set.seed(123)
XGB <- xgb.train(params = params, data = train_dataset, watchlist <- list(train = train_dataset, test = test_dataset), eval_metric = "aucpr", print_every_n = 10, nrounds = 100)

mcc(preds = as.numeric(predict(XGB, train_dataset) >= 0.5), actuals = as.numeric(as.logical(trainUrineReady$class)))# MCC = 0.9975928
mcc(preds = as.numeric(predict(XGB, test_dataset) >= 0.5), actuals = as.numeric(as.logical(UrineDataReady$class)))# MCC = 0.8933487
mcc(preds = as.numeric(predict(XGB, test_dataset2) >= 0.5), actuals = as.numeric(as.logical(SemenDataReady$class)))# MCC = 0.1997602
mcc(preds = as.numeric(predict(XGB, test_dataset3) >= 0.5), actuals = as.numeric(as.logical(FullPatientDataReady$class)))# MCC =  0.82519 

##Export Predictions for Patient Data
IDs<- FullPatientDataReady$ID 
predictions<- as.numeric(predict(XGB, test_dataset3) >= 0.5)
actuals<-as.numeric(as.logical(FullPatientDataReady$class))
UrineModelPredictionsonPatientData<- cbind(IDs,predictions,actuals)
write_csv(as.data.frame(UrineModelPredictionsonPatientData),"your/file/UrineModelPredictionsonPatientData.csv") 


##Generalizable model 
BigComboReady<- rbind(FullPlasmaReady,trainUrineReady,SemenDataReady)

train_dataset = xgb.DMatrix(data = as.matrix(BigComboReady[, setdiff(names(BigComboReady), c("ID", "class"))]), label = as.numeric(as.logical(BigComboReady$class)))
test_dataset  = xgb.DMatrix(data = as.matrix(UrineDataReady [, colnames(train_dataset)]), label = as.numeric(as.logical(UrineDataReady$class)))
test_dataset2  = xgb.DMatrix(data = as.matrix(LongitudinalDataReady [, colnames(train_dataset)]), label = as.numeric(as.logical(LongitudinalDataReady$class)))
test_dataset3  = xgb.DMatrix(data = as.matrix(FullPatientDataReady [, colnames(train_dataset)]), label = as.numeric(as.logical(FullPatientDataReady$class)))


params <- list(booster = "gbtree", objective = "binary:logistic", eta=0.2, gamma=0, max_depth=8, min_child_weight=3, subsample=1, colsample_bytree=1)
set.seed(123)
XGB <- xgb.train(params = params, data = train_dataset, watchlist <- list(train = train_dataset, test = test_dataset), eval_metric = "aucpr", print_every_n = 10, nrounds = 100)

mcc(preds = as.numeric(predict(XGB, train_dataset) >= 0.5), actuals = as.numeric(as.logical(BigComboReady$class)))# MCC = 0.97
mcc(preds = as.numeric(predict(XGB, test_dataset) >= 0.5), actuals = as.numeric(as.logical(UrineDataReady$class)))# MCC = 0.89
mcc(preds = as.numeric(predict(XGB, test_dataset2) >= 0.5), actuals = as.numeric(as.logical(LongitudinalDataReady$class)))# MCC = 0.88
mcc(preds = as.numeric(predict(XGB, test_dataset3) >= 0.5), actuals = as.numeric(as.logical(FullPatientDataReady$class)))# MCC =  0.83

