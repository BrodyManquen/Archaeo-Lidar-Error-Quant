# Testing the DFM Confidence Map as a Predictor of Classification Accuracy in Cycladic Archaeological Lidar Survey

Data and scripts for the manuscript of this title, submitted to *Archaeological Prospection*.

**Zenodo:** [10.5281/zenodo.25317233](https://doi.org/10.5281/zenodo.25317233)

Every table and figure in the manuscript that derives from the models can be regenerated from the sample-point files in `Excel/SamplePoints` with the R scripts in the root folder. The Confidence Map rasters for all 23 islets are included. The lidar point clouds and the digital feature models (DFMs) are not included; see [Data not included](#data-not-included).

## Contents

| Folder or file | What it holds |
|---|---|
| `Models.R`, `Tables.R`, `Figures.R` | The analysis scripts (see [R scripts](#r-scripts)) |
| `Excel/` | Sample points, key tables and per-islet Confidence Map counts: the inputs of the analysis |
| `Tables/` | Every manuscript table, and `Text_Values.xlsx` |
| `Figures/` | The model figures |
| `R-Session-Info/` | Session records of the final run of the analysis scripts |
| `ConfidenceMap/` | Confidence Map rasters for all 23 islets, clipped rasters, zonal histograms and the Nikouria interpolation test |
| `QGIS-Parameters/` | Open LiDAR Toolbox batch files and logs |
| `DFM-Creation/` | The DFM scripts, their session record and the Nikouria logs (documentation only; not part of the replication) |
| `Version-Info.txt` | Open LiDAR Toolbox and QGIS versions |

## Download

The deposit is a split zip archive. Download all four parts (Manquen-et-al-ZenodoUpload-Dec2026.z01, .z02, .z03 and .zip) into one folder, then open the .zip part: on Windows with 7-Zip or WinRAR; on macOS or Linux with 7z x Manquen-et-al-ZenodoUpload-Dec2026.zip, or by first joining the parts with zip -s 0 Manquen-et-al-ZenodoUpload-Dec2026.zip --out full.zip and unzipping full.zip. The same deposit is on Zenodo as a single download: 10.5281/zenodo.25317233.

## How to reproduce the analyses

1. Install R (4.5.3 was used) and the packages the scripts load: brglm2, dplyr, ggplot2, here, Hmisc, lmtest, openxlsx, patchwork, pROC, readr, readxl, sandwich, sessioninfo, tibble and tidyr. The versions used are listed in `R-Session-Info`.
2. Keep the folder structure of this repository, and start R with this top folder (the one that holds `Models.R`) as the working directory, e.g. by opening R there or with `setwd()`. The scripts find their files with the here package; because the repository has no RStudio project file, `here()` uses the working directory.
3. Run `Tables.R`, then `Figures.R`. From a terminal:

   ```
   Rscript Tables.R
   Rscript Figures.R
   ```

   Both scripts source `Models.R`, which reads the sample points and fits the models, so `Models.R` does not need to be run first. The two scripts take about three minutes together.
4. `Tables.R` writes the data-derived tables to `Tables` and `Tables/Supplemental`, and `Figures.R` writes the model figures to `Figures`, replacing the files there. Each script also writes its session record (for example `tables_session_info.txt`) to the top folder.
5. Not reproducible from this repository:
   - the GIS steps (the DFMs, the slope, GPD and LVD rasters, the Confidence Maps and the sample-point extraction), which need the restricted point clouds and DFMs (see [Data not included](#data-not-included));
   - the manually compiled tables (Table 1, Supplemental Table 1, and the field, geological and GIS-derived columns of Table 6, Panel A);
   - the maps and illustrations (Figures 1, 2, 8 and 9).

## R scripts

1. **`Models.R`** reads the sample points and fits the statistical models.
2. **`Tables.R`** produces every data-derived table (see [Tables](#tables)) from `Models.R` and the sample points, including the segment-level trend test (Table 5), the islet test (Table 6, Panel B) and the ring sensitivity check (Supplemental Table 5).
3. **`Figures.R`** produces the model figures from `Models.R`, including the nine-dataset panel of Figure 3.

## Excel

The tables used for analysis.

### `Islet_CM_ZonalHistogram.csv`

Number of 0.25 m cells at each CM rank on each islet, from the zonal histograms in `ConfidenceMap/25cm/Zonal-Histograms`.

### `SamplePoints`

One row per sample point. File names give the sampling design, `SCIP2023_[BUFFER]_[SAMPLING PERCENT]_SamplePoints`:

- **`[BUFFER]`** is the buffer distance, in meters, applied to each feature line: `025m` = 0.25 m, `05m` = 0.5 m, `1m` = 1 m. The buffer applies on both sides of the line, so the feature width is twice the buffer distance.
- **`[SAMPLING PERCENT]`** is the share of 0.25 m cells sampled: `10p` = 10%, `20p` = 20%, `33p` = 33%.

Each file is given as `.xlsx` and as `_clean.csv`; the CSV was used for analysis and holds the same information. The primary dataset is `SCIP2023_1mBuffer_20p`.

There are 13 columns:

| Column | Description |
|---|---|
| `OBJECTID` | Unique identifier for each sample point (row), numbered sequentially from 1. |
| `CID` | Identifier assigned to the buffer polygon when the sample points were generated (zero-indexed). Retained for traceability only and not used in analysis, because it does not always match `SegmentID`. |
| `SegmentID` | Identifier of the feature segment (single-part vector) containing the sample point. Feature type and outcome are constant within a segment, so it is the clustering unit for the cluster-robust models. Listed in `SegmentID.xlsx`. |
| `Type` | Archaeological feature type, decoded via `Type.xlsx` (e.g., 1 = Wall, 3 = Terrace). |
| `Success_Er` | Field-verification outcome of the segment's lidar classification: 1 = False Negative, 2 = False Positive, 3 = True Positive. Decoded via `SuccessEr.xlsx`. |
| `UUID` | Numeric code (1–421) for the parent archaeological feature of the segment; decoded to the feature's GUID via `UUID.xlsx`. |
| `IslCode` | Numeric code for the islet containing the point, decoded to an islet code (e.g., 6 = Am-AN) via `IslCode.xlsx`. |
| `CM_025m` | Confidence Map rank (1 = lowest, 6 = highest) of the cell containing the point, from the 25cm CM: the expected representational quality of a 0.25 m DFM at this point (CART thresholds of Štular, Lozić and Eichert 2021). |
| `CM_05m` | Confidence Map rank (1–6) of the same cell from the 50cm CM: the expected representational quality of a 0.5 m DFM at this point. It is a value on the same 0.25 m grid, not a 0.5 m cell. |
| `Slope` | Slope, in degrees, of the 0.25 m DFM at the point (QGIS slope, 3 × 3 window). One of the three inputs to the Confidence Map. |
| `GPD` | Ground point density at the point, in points per m² (WhiteboxTools LidarPointDensity via the Open LiDAR Toolbox *Create Base Data* function: points within a 10 m radius of the cell center divided by the area of that circle). One of the three inputs to the Confidence Map. |
| `LVD` | Low vegetation point density at the point, in points per m², computed in the same way. One of the three inputs to the Confidence Map. |
| `Campaign` | Lidar acquisition campaign covering the point's islet: Campaign 1 = April 2022 flights; Campaign 2 = March 2023 flights (Table 1). |

**Point classes in the density rasters:** architectural feature points (class 19) were reclassified as ground (class 2) before the density rasters were computed, so they count toward GPD and none count toward LVD.

**Ring sample points:** `SCIP2023_2m_Ring_20p_SamplePoints.xlsx` samples a ring 1–3 m from each segment line, made by buffering each 1 m feature buffer outward by a further 2 m. The 1 m buffers of all features were removed, so no ring cell lies on a feature; rings of neighboring segments may overlap, and a shared cell is kept once for each ring. Each ring point carries the attributes of the segment it surrounds. 20% of the 0.25 m cells were sampled. Its coded columns (`UUID`, `SuccessError`, `Type`, `IsletCode`, `Segment_ID_1`; also `FID_1` and `Feature_ID`) are raster values from a separate rasterization and decode via the tables in `Rasterized_Ring_ExportTables`. `Tables.R` decodes them, re-encodes them to the feature-buffer codes and writes the result as `SCIP2023_2m_Ring_20p_SamplePoints_clean.csv` in the same folder, which the ring models then read. Used for Supplemental Table 5.

### `Rasterized_Buffer_ExportTables`

Key tables for the numeric codes in the feature-buffer sample points. Attributes were carried into the sample points through rasterized feature buffers, and the GIS software converted text attributes to numeric raster values; these files record the value–attribute pairs.

| Key table | Contents |
|---|---|
| `IslCode` | Islet codes (Am-NK, Mk-TN, etc.). The characters before the hyphen name the administrative island governing the islet (A = Andros, T = Tenos, Mk = Mykonos, Am = Amorgos); those after it abbreviate the islet name (e.g., NK = Nikouria, TN = Tragonisi). |
| `SegmentID` | ID of each segment (each separate digitized part of an archaeological feature). |
| `SuccessEr` | Outcome (True Positive, False Positive, False Negative). |
| `Type` | Feature type (terrace, wall, structure, etc.). |
| `UUID` | Feature-level ID (each segment is nested within a UUID feature). |

**Note on islet codes:** some islets were renamed during fieldwork when local residents gave our team more accurate names than those assigned before survey. Files and database entries created before the change were renamed where possible, but some retain the older code:

| Current code | Former code |
|---|---|
| Am-AA | Am-AK |
| Am-KA | Am-DR |
| Mk-ST | Mk-KT |
| Mk-VN | Mk-UR |

Two islets (Am-AN and Mk-ST) had features that retained erroneous codes, which were counted as separate codes when the feature buffers were rasterized. This was caught before analysis; all sample points with erroneous codes were re-coded in the Excel/CSV files, and the erroneous codes were removed from the key tables, hence there are no key values 7 or 22.

### `Rasterized_Ring_ExportTables`

Key tables for the coded columns of the ring sample points (SegmentID, FeatureID, Type, FID1, IslandCode, SuccessError, UUID), exported from the ring rasterization in the same way.

## Tables

Table outputs, named as in the manuscript (Tables 1 to 15). The sub-folder `Supplemental` holds Supplemental Tables 1 to 8. Tables are numbered in the order they are first cited in the manuscript.

`Tables.R` writes every table that derives from the sample points: Tables 2 to 5 and 7 to 15, Panel B of Table 6 (`Table6_PanelB_Islet_Test.xlsx`: the islet test, with its inputs by islet), and Supplemental Tables 2 to 8. `Tables.xlsx` collects the model tables as one workbook, one sheet per table.

`Text_Values.xlsx`, also written by `Tables.R`, records the numbers quoted in the manuscript text that appear in no table, one row per value with the manuscript section that quotes it. They are descriptive counts and shares from the primary 1m/20% dataset; no model is fitted. It records:

- the share of sampled pixels at 0.5 m CM ranks 5–6 in each acquisition campaign (Section 3.1);
- the composition of CM 3: its pixel count; its shares of pixels on Nikouria (Am-NK), in Area of Interest segments and in terraces; the number of Area of Interest segments contributing to it; and its false-negative segment, with that segment's pixel count (Sections 3.5 and 4.2), with Nikouria's share of all pixels for comparison;
- the number of path segments and how many reach CM 2, the share of path pixels classified successfully at each CM rank, and the share of successful pixels for each feature label at CM 2, marking the labels that are all successful or all failed there (perfect separators) (Section 4.1.2);
- the CM ranks of terrace pixels on A-MG, Mk-KR and Mk-AR, the three islets on which every lidar-mapped terrace was a false positive (Section 4.3);
- the quartiles of the segment-mean CM rank used in the segment-level trend test (Section 4.4).

The following were compiled manually: Table 1 (flight and sensor parameters), Supplemental Table 1 (CART thresholds), and Table 6 (`Table6_Islet_Characteristics_and_Islet_Test.xlsx`). Panel A of Table 6 combines field observations, published geology, period summaries and GIS-derived terrain and vegetation measures with the segment counts and Confidence Map shares written by `Tables.R`; its Panel B is copied from `Table6_PanelB_Islet_Test.xlsx`.

## Figures

Figure outputs, named as in the manuscript, produced by `Figures.R` (including both panels of Figure 3). Maps and figures that do not derive from models were made in QGIS and Adobe Illustrator.

## R-Session-Info

Session information (packages and versions) for the R scripts, produced with the [sessioninfo](https://sessioninfo.r-lib.org/) package.

`models_session_info.txt`, `tables_session_info.txt` and `figures_session_info.txt` record the final run of the scripts on 16 December 2026 (US Central time; the records give the UTC date, 17 December): `Models.R`, `Tables.R` and `Figures.R`, each in a fresh R session (Rscript, R 4.5.3, Ubuntu 24.04), on the files in this repository. That run reproduced every deposited table and figure exactly (tables cell for cell, figures pixel for pixel). The session record for the DFM scripts is in `DFM-Creation`.

## ConfidenceMap

The Confidence Maps (CMs) from which the CM values (1–6) of the sample points were extracted, made with the DFM Confidence Map function of the Open LiDAR Toolbox (version 2.3, QGIS 3.42).

There are four sub-folders: `25cm`, `50cm`, `1m` and `2m`. These refer to the Confidence Map "resolution" option described in the [Open LiDAR Toolbox documentation](https://github.com/stefaneichert/OpenLidarToolbox#dfm-confidence-map). The option selects the set of CART thresholds for a DFM of that cell size; it does not set the cell size of the output. Every CM in this folder is a 0.25 m raster computed from the same 0.25 m inputs. The `2m` CM, for example, is a 0.25 m raster showing the Confidence Map result for a hypothetical 2 m DFM. The analysis uses the 25cm CM (column `CM_025m` in the sample points) and the 50cm CM (column `CM_05m`); the 1m and 2m CMs are included for completeness.

Each sub-folder has one CM (`.tif`) per islet surveyed in the SCIP 2023 field season. Mk-PR also has separate files for two small satellite islets (isl71 and isl72). Because Mk-PR was originally three separate rasters, `25cm` also holds `Mk-PR_DFM-CM-025m-Full.tif`, which merges the three into one raster.

### `25cm/Clipped`

The 25cm CM of each islet clipped to the islet's coastline (coastline polygons dissolved per islet), with the QGIS batch file used to clip them. These are the land areas used for the per-islet Confidence Map composition.

### `25cm/Zonal-Histograms`

Zonal histograms of the clipped 25cm CMs: the number of cells at each CM rank (CM_1 to CM_6) on each islet. One GeoPackage per islet, and one (`Zonal-Histogram_All-2023-Islets.gpkg`) holding all islets with an `Islet` field. Two no-data columns produced by the tool are not used. These counts are summarized in `Excel/Islet_CM_ZonalHistogram.csv` and used for the islet test (Table 6, Panel B; `Tables.R`).

### `Am-NK_Difference-Test`

Comparison of the Nikouria k = 10 and k = 30 interpolations (December 2026): the CMs made from the k = 10 DFM at the four "resolutions", the difference raster (k = 30 minus k = 10) for the 0.25 m CM, the log of the December 2026 k = 10 run, and an HTML report of the comparison. The comparison covers the cells valid in both rasters.

## QGIS-Parameters

Batch files for the Open LiDAR Toolbox functions used to make the Confidence Maps (*Create Base Data* for the slope, GPD and LVD rasters; *DFM Confidence Map* for the CMs). Batch processing was used to run each islet's DFM–GPD–LVD combination. Each batch file is accompanied by a `.txt` processing log.

Open LiDAR Toolbox (version 2.3) was run in QGIS 3.42 (Münster); see `Version-Info.txt`.

## DFM-Creation

The R scripts that produced the digital feature models (DFMs), with their session record. They document the DFM method and are not part of the replication: they need the lidar point clouds, which are not included (see [Data not included](#data-not-included)).

1. **`dfm_Kriging_2023.R`**: the script that produced the DFMs for 22 of the 23 islets in 2023 (lidR 4.0 in R 4.2–4.3). It reads each point cloud whole and interpolates with lidR's `kriging()` at its defaults (k = 10).
2. **`dfm_Krig_ctg_2026.R`**: a 2026 version that reads each point cloud as a lidR catalog and processes it in chunks. It produced the Nikouria (Am-NK) DFM (August 2026; lidR 4.2.3 in R 4.5.2) with k = 30, 500 m chunks and a 40 m chunk buffer, because runs at k = 10 failed to interpolate the steep, sparsely sampled north-west of the islet. The Nikouria call is given at the end of the script; the run logs are in `Logs` (item 4).
3. **`dfm_session_info.txt`**: session information (packages and versions) for the DFM scripts, produced with the sessioninfo package.
4. **`Logs`**: processing logs of the three lidR runs for the Nikouria (Am-NK) DFM in August 2026: two k = 10 runs that failed to interpolate the north-west of the islet, and the complete k = 30 run used in the analysis.

**DFM scripts with different years:** each script is the one that actually produced the DFMs it covers. Both use the same interpolation: universal kriging with lidR's default spherical variogram (partial sill 0.59, range 874, no nugget), ASPRS classes 2, 6, 9 and 19, and 0.25 m resolution. The 2026 script states the variogram explicitly; the 2023 script relies on the lidR default, which has the same values. They differ only in how the point cloud is read (whole file vs. chunks) and in the k used for Nikouria. In December 2026 the package-installation lines of both scripts were changed to install only missing packages; the processing code of the 2023 script is otherwise unchanged. "OrdKrig" in the file names of their outputs and logs is a legacy label from the 2023 workflow: all DFMs were interpolated with universal kriging (Z ~ X + Y), not ordinary kriging.

## Data not included

- Lidar point clouds (`.las`), the input of the DFM scripts.
- Digital feature models (DFMs). At 0.25 m resolution they are sufficient to survey the islets for archaeological features.
- Archaeological feature vectors.

These are part of ongoing project research under the stewardship of the Ephorate of Antiquities of the Cyclades, the authority responsible for the archaeological heritage of the region, and we are not authorized to release them publicly. The Confidence Map rasters are provided in place of the DFMs. Updates on data availability may be found at the [Small Cycladic Islands Project website](https://smallcycladicislandsproject.org/).
