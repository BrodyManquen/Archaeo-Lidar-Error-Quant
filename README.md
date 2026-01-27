# Archaeo-Lidar-Error-Quant
Data and R code for assessing the relationship between underlying lidar data quality and archaeological feature classification accuracy.

There are three folders:
1. R-scripts: this folder houses the R scripts used to run the multinomial logistic regression models that tested statistical relationships. The naming convention is MultinomialLogit_[buffer distance on feature line]_[% of buffer area sampled with points] (e.g., MultinomialLogit_1m_33p.R)
2. results: this folder houses the analysis results as .jpg and .html files. Models name, buffer distance, and sample percentage are indicated by the file name.
3. data: this folder houses the point data used for analysis as .csv files. Each sheet is one buffer-sample pairing, for example SamplePoints_1m_33percent.csv houses all points from the 1m buffer with 33% pixel sample.

Note: original archaeological feature vectors are not available to the public at the moment, as it is sensitive cultural heritage information. Please follow the Small Cycladic Islands Project (https://smallcycladicislandsproject.org/) for more information and updates on data availability. 

The primary dataset used for analysis is the 1m buffer & 33% pixel sample dataset. 
